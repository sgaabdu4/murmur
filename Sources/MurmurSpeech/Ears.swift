import CoreML
import FluidAudio
import Foundation

public enum Ears: String, Sendable, CaseIterable {
    case parakeet, cohere, medical

    public static func chosen(_ name: String?) -> Ears {
        name.flatMap(Ears.init) ?? .cohere
    }

    public var isDownloaded: Bool {
        switch self {
        case .parakeet: AsrModels.modelsExist(at: AsrModels.defaultCacheDirectory(for: .v2), version: .v2)
        case .cohere: Listener.hasCohere
        case .medical: MedicalModel.isDownloaded
        }
    }

    var spares: [Ears] {
        switch self {
        case .parakeet: []
        case .cohere: [.parakeet]
        case .medical: [.cohere, .parakeet]
        }
    }
}

public struct Tuning: Sendable {
    public var quietAround: Double
    public var pullTowardsNames: Float
    public var leastAlike: Float
    public var leavesOutRepeats = false

    public static func best(for ears: Ears) -> Tuning {
        switch ears {
        case .parakeet: Tuning(quietAround: 0.2, pullTowardsNames: 1, leastAlike: 0.5)
        case .cohere, .medical: Tuning(quietAround: 0.1, pullTowardsNames: 1, leastAlike: 0.5)
        }
    }
}

/// Fixed versions, so a change on the download site cannot reach anyone before it is tested here.
enum Models {
    static let lock: Void = {
        var versions = [
            "FluidInference/cohere-transcribe-2.0-nano-coreml": "e7abe35295a4d6e7cea3d8c81655f7223f10b31f",
            "FluidInference/cohere-transcribe-2.0-coreml": MedicalModel.revision,
            "FluidInference/parakeet-tdt-0.6b-v2-coreml": "ee09c569f73759e6d44c9bd16766f477b2b36d39",
        ]
        // An older copy has no version on it, and checking it needs the internet, which would turn names off for anyone offline.
        let names = CtcModels.defaultCacheDirectory()
        let isOlderCopy = CtcModels.modelsExist(at: names) && !FileManager.default.fileExists(atPath: names.path + "/.fluidaudio-revision")
        if !isOlderCopy { versions["FluidInference/parakeet-ctc-110m-coreml"] = "accdafd8cf8a2ff1cabe3c11e54416b405d409aa" }
        ModelRegistry.revisionOverrides = versions
    }()
}

struct Listener: Sendable {
    var write: @Sendable ([Float]) async throws -> ASRResult
    var close: @Sendable () async -> Void

    static func open(_ ears: Ears, tuning: Tuning, progress: (@Sendable (Double) -> Void)?) async throws -> Listener {
        switch ears {
        case .parakeet: try await parakeet(progress: progress)
        case .cohere: try await cohere(tuning, progress: progress)
        case .medical: try await medical(tuning, progress: progress)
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

    private static func cohere(_ tuning: Tuning, progress: (@Sendable (Double) -> Void)?) async throws -> Listener {
        if !hasCohere {
            // The library counts a finished download as half of the work.
            try await ModelHub.download(.cohereTranscribe2NanoCoreml, to: modelsFolder, progressHandler: { progress?(min(1, $0.fractionCompleted * 2)) })
            progress?(1)
        }
        let folder = cohereFolder
        let models = try await CoherePipeline.loadModels(
            encoderDir: folder, decoderDir: folder, vocabDir: folder, model: .transcribe2Nano,
            decoderVariant: has(bigDecoder) ? .v5 : .v5Int8, computeUnits: .cpuAndNeuralEngine,
            wordTimestamps: true, alignmentComputeUnits: .cpuAndNeuralEngine)
        return listener(models, tuning)
    }

    private static func medical(_ tuning: Tuning, progress: (@Sendable (Double) -> Void)?) async throws -> Listener {
        try await MedicalModel.download { progress?($0) }
        let models = try await CoherePipeline.loadModels(
            encoderDir: MedicalModel.parts, decoderDir: MedicalModel.parts, vocabDir: MedicalModel.parts, model: .transcribe2,
            decoderVariant: .v5, computeUnits: .cpuAndNeuralEngine, wordTimestamps: true, alignmentComputeUnits: .cpuAndNeuralEngine)
        return listener(models, tuning)
    }

    private static func listener(_ models: CoherePipeline.LoadedModels, _ tuning: Tuning) -> Listener {
        let pipeline = CoherePipeline()
        return Listener(
            write: { audio in
                let heard = try await pipeline.transcribeLong(audio: audio, models: models, language: .english, transcriptMode: tuning.leavesOutRepeats ? .clean : .verbatim)
                return ASRResult(
                    text: heard.text, confidence: 1, duration: Double(audio.count) / 16_000, processingTime: heard.totalSeconds,
                    tokenTimings: heard.tokenTimings)
            },
            close: {})
    }
}
