import CoreML
import FluidAudio
import Foundation

public enum Ears: String, Sendable, CaseIterable {
    case parakeet, cohere

    public static func chosen(_ name: String?) -> Ears {
        name.flatMap(Ears.init) ?? (Ears.cohere.isDownloaded ? .cohere : .parakeet)
    }

    public var isDownloaded: Bool {
        switch self {
        case .parakeet: AsrModels.modelsExist(at: AsrModels.defaultCacheDirectory(for: .v2), version: .v2)
        case .cohere: FileManager.default.fileExists(atPath: Listener.cohereFolder.appending(path: "cohere_encoder_v3.mlmodelc").path)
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
        case .cohere: Tuning(quietAround: 0.1, pullTowardsNames: 1, leastAlike: 0.5)
        }
    }
}

struct Listener: Sendable {
    var write: @Sendable ([Float]) async throws -> ASRResult
    var close: @Sendable () async -> Void

    static func open(_ ears: Ears, tuning: Tuning, progress: (@Sendable (Double) -> Void)?) async throws -> Listener {
        switch ears {
        case .parakeet: try await parakeet(progress: progress)
        case .cohere: try await cohere(tuning)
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

    static let cohereFolder = URL.applicationSupportDirectory.appending(path: "FluidAudio/Models/cohere-transcribe-2.0-nano/q8")

    private static func cohere(_ tuning: Tuning) async throws -> Listener {
        let folder = ProcessInfo.processInfo.environment["COHERE_FOLDER"].map { URL(filePath: $0) } ?? cohereFolder
        let hasSmallDecoder = FileManager.default.fileExists(atPath: folder.appending(path: "cohere_decoder_cache_external_v5_int8.mlmodelc").path)
        let models = try await CoherePipeline.loadModels(
            encoderDir: folder, decoderDir: folder, vocabDir: folder, model: .transcribe2Nano,
            decoderVariant: hasSmallDecoder ? .v5Int8 : .v5, computeUnits: .cpuAndNeuralEngine,
            wordTimestamps: true, alignmentComputeUnits: .cpuAndNeuralEngine)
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
