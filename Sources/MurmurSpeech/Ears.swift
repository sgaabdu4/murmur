import CoreML
import FluidAudio
import Foundation
import MurmurCore

public enum Ears: String, Sendable, CaseIterable {
    case parakeet, cohere

    public static func chosen(_ name: String?) -> Ears {
        name.flatMap(Ears.init) ?? .cohere
    }

    public var isDownloaded: Bool {
        switch self {
        case .parakeet: AsrModels.modelsExist(at: AsrModels.defaultCacheDirectory(for: .v2), version: .v2)
        case .cohere: Listener.hasCohere
        }
    }
}

public struct Tuning: Sendable {
    public var quietAround: Double

    public static func best(for ears: Ears) -> Tuning {
        switch ears {
        case .parakeet: Tuning(quietAround: 0.2)
        case .cohere: Tuning(quietAround: 0.1)
        }
    }
}

/// Fixed versions, so a change on the download site cannot reach anyone before it is tested here.
enum Models {
    static let lock: Void = {
        let versions = [
            "FluidInference/cohere-transcribe-2.0-nano-coreml": "e7abe35295a4d6e7cea3d8c81655f7223f10b31f",
            "FluidInference/parakeet-tdt-0.6b-v2-coreml": "ee09c569f73759e6d44c9bd16766f477b2b36d39",
        ]
        ModelRegistry.revisionOverrides = versions
    }()
}

struct Listener: Sendable {
    var write: @Sendable ([Float]) async throws -> ASRResult
    var close: @Sendable () async -> Void
    var favour: @Sendable ([String]) -> Void = { _ in }
    /// Nothing when the model cannot say how sure it is.
    var whenUnsure: (@Sendable ((@Sendable () -> Void)?) -> Void)?

    static func open(_ ears: Ears, progress: (@Sendable (Double) -> Void)?) async throws -> Listener {
        switch ears {
        case .parakeet: try await parakeet(progress: progress)
        case .cohere: try await cohere(progress: progress)
        }
    }

    private static func parakeet(progress: (@Sendable (Double) -> Void)?) async throws -> Listener {
        let models = try await AsrModels.downloadAndLoad(version: .v2, progressHandler: { progress?($0.fractionCompleted) })
        let manager = AsrManager(config: .default)
        try await manager.loadModels(models)
        return Listener(
            write: { audio in
                var state = try TdtDecoderState()
                return try await manager.transcribe(audio, decoderState: &state)
            },
            close: { await manager.cleanup() })
    }

    private static let modelsFolder = URL.applicationSupportDirectory.appending(path: "FluidAudio/Models")
    private static let cohereFolder = ProcessInfo.processInfo.environment["COHERE_FOLDER"].map { URL(filePath: $0) }
        ?? modelsFolder.appending(path: "cohere-transcribe-2.0-nano/q8")
    private static let bigDecoder = "cohere_decoder_cache_external_v5.mlmodelc", smallDecoder = "cohere_decoder_cache_external_v5_int8.mlmodelc"

    private static func has(_ part: String) -> Bool {
        let inside = part.hasSuffix(".mlmodelc") ? ["/coremldata.bin", "/weights/weight.bin"] : [""]
        return inside.allSatisfy { FileManager.default.fileExists(atPath: cohereFolder.path + "/" + part + $0) }
    }

    static var hasCohere: Bool {
        ["cohere_encoder_v3.mlmodelc", "cohere_cross_kv.mlmodelc", "cohere_alignment_head.mlmodelc", "vocab.json", "alignment_tokenizer.json"].allSatisfy(has)
            && (has(bigDecoder) || has(smallDecoder))
    }

    private static func cohere(progress: (@Sendable (Double) -> Void)?) async throws -> Listener {
        if !hasCohere {
            // The library counts a finished download as half of the work.
            try await ModelHub.download(.cohereTranscribe2NanoCoreml, to: modelsFolder, progressHandler: { progress?(min(1, $0.fractionCompleted * 2)) })
            progress?(1)
        }
        let folder = cohereFolder
        let plain = try await CoherePipeline.loadModels(
            encoderDir: folder, decoderDir: folder, vocabDir: folder, model: .transcribe2Nano,
            decoderVariant: has(bigDecoder) ? .v5 : .v5Int8, computeUnits: .cpuAndNeuralEngine,
            wordTimestamps: true, alignmentComputeUnits: .cpuAndNeuralEngine)
        let decoder = FavouringDecoder(plain.decoder, vocabulary: plain.vocabulary)
        let models = CoherePipeline.LoadedModels(
            encoder: plain.encoder, decoder: decoder, vocabulary: plain.vocabulary, decoderVariant: plain.decoderVariant, cacheLength: plain.cacheLength,
            cacheDataType: plain.cacheDataType, encoderComputeUnits: plain.encoderComputeUnits, decoderComputeUnits: plain.decoderComputeUnits, model: plain.model,
            numDecoderLayers: plain.numDecoderLayers, numKVHeads: plain.numKVHeads, headDim: plain.headDim, alignment: plain.alignment, crossKV: plain.crossKV)
        let pipeline = CoherePipeline()
        return Listener(
            write: { audio in
                let heard = try await steadily(audio, pipeline, models)
                var text = heard.text, timings = heard.tokenTimings, seconds = heard.totalSeconds
                if audio.count > 35 * Sound.rate {
                    var texts: [String] = [], cutTimings: [TokenTiming] = []
                    for piece in Sound.pieces(audio) {
                        let part = try await steadily(Array(audio[piece]), pipeline, models)
                        let start = Double(piece.lowerBound) / Double(Sound.rate)
                        texts.append(part.text)
                        cutTimings += (part.tokenTimings ?? []).map {
                            TokenTiming(token: $0.token, tokenId: $0.tokenId, startTime: $0.startTime + start, endTime: $0.endTime + start, confidence: $0.confidence)
                        }
                        seconds += part.totalSeconds
                    }
                    let mended = Seams.mend(text, with: texts.joined(separator: " "))
                    if mended != text { (text, timings) = (mended, cutTimings) }
                }
                return ASRResult(
                    text: text, confidence: 1, duration: Double(audio.count) / Double(Sound.rate), processingTime: seconds, tokenTimings: timings)
            },
            close: {},
            favour: { decoder.favour($0) },
            whenUnsure: { decoder.whenUnsure($0) })
    }

    /// The model can get stuck repeating a word until it runs out of room, and now and then does in clean mode. Another way of writing the same sound gets it out.
    private static func steadily(
        _ audio: [Float], _ pipeline: CoherePipeline, _ models: CoherePipeline.LoadedModels
    ) async throws -> CoherePipeline.TranscriptionResult {
        let room = audio.count <= 35 * Sound.rate ? 30 + 10 * audio.count / Sound.rate : nil
        for mode in [CohereAsrConfig.TranscriptMode.clean, .verbatim] {
            let heard = try await pipeline.transcribeLong(audio: audio, models: models, language: .english, transcriptMode: mode, maxNewTokens: room)
            if heard.cappedWindows == 0 { return heard }
        }
        return try await pipeline.transcribeLong(audio: audio, models: models, language: .english, transcriptMode: .verbatim, noRepeatNgram: 4)
    }
}
