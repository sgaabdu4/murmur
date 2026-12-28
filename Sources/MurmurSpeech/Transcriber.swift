import FluidAudio
import Foundation
import MurmurCore

public actor Transcriber {
    public private(set) var ears: Ears
    private var manager: Listener?
    private var loading: Task<Listener, Error>?
    private var idle: Task<Void, Never>?
    private let keepLoaded: Duration
    private var tuning: Tuning
    public private(set) var secondLooks = 0

    public init(ears: Ears = .parakeet, tuning: Tuning? = nil, keepLoaded: Duration = .seconds(120)) {
        Models.lock
        self.ears = ears
        self.tuning = tuning ?? .best(for: ears)
        self.keepLoaded = keepLoaded
    }

    public func load(progress: (@Sendable (Double) -> Void)? = nil) async throws {
        _ = try await ready(progress: progress)
    }

    private func ready(progress: (@Sendable (Double) -> Void)? = nil) async throws -> Listener {
        idle?.cancel()
        if let manager { return manager }
        if let loading { return try await loading.value }
        let task = Task { [ears] in try await Listener.open(ears, progress: progress) }
        loading = task
        defer { loading = nil }
        let loaded: Listener
        do {
            loaded = try await task.value
        } catch where ears != .parakeet && (ears.isDownloaded || Ears.parakeet.isDownloaded) {
            ears = .parakeet
            tuning = .best(for: .parakeet)
            loaded = try await Listener.open(.parakeet, progress: progress)
        }
        manager = loaded
        sleepLater()
        return loaded
    }

    /// Says so as early as it can when it was not sure what it heard.
    public func transcribe(_ samples: [Float], words: [String] = [], whenUnsure: (@Sendable () -> Void)? = nil) async throws -> String {
        let manager = try await ready()
        manager.favour(words)
        if let tells = manager.whenUnsure { tells(whenUnsure) } else { whenUnsure?() }
        defer {
            manager.whenUnsure?(nil)
            sleepLater()
        }
        let listening = Listening(quietAround: tuning.quietAround, ignoresNoise: ears == .cohere)
        guard let answer = try await listening.hear(samples, write: { Result(asr: try await manager.write($0)) }) else { return "" }
        secondLooks += answer.secondLooks
        return answer.text
    }

    private struct Result: Written {
        let asr: ASRResult
        var text: String { asr.text }
        var words: [ClosedRange<Double>] {
            buildWordTimings(from: asr.tokenTimings ?? []).map { $0.startTime...max($0.startTime, $0.endTime) }
        }
    }

    public func unload() async {
        idle?.cancel()
        await manager?.close()
        manager = nil
    }

    private func sleepLater() {
        idle?.cancel()
        idle = Task { [keepLoaded] in
            try? await Task.sleep(for: keepLoaded)
            if !Task.isCancelled { await self.unload() }
        }
    }
}
