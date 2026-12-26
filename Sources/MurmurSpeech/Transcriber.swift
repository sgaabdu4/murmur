import FluidAudio
import Foundation
import MurmurCore

public struct Heard: Sendable {
    public var text: String
    /// Names from the word list that the sound itself matches better than what Parakeet wrote.
    public var soundsLike: [WordBook.Fix] = []
}

public actor Transcriber {
    private var checker: (words: [String], session: VocabularyBoostingSession)?
    private var checkerModel: CtcModels?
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

    public func load(words: [String] = [], progress: (@Sendable (Double) -> Void)? = nil) async throws {
        _ = try await ready(progress: progress)
        if !words.isEmpty { _ = try? await nameChecker(for: words) }
    }

    private func ready(progress: (@Sendable (Double) -> Void)? = nil) async throws -> Listener {
        idle?.cancel()
        if let manager { return manager }
        if let loading { return try await loading.value }
        let task = Task { [ears, tuning] in try await Listener.open(ears, tuning: tuning, progress: progress) }
        loading = task
        defer { loading = nil }
        let loaded: Listener
        do {
            loaded = try await task.value
        } catch where ears != .parakeet && (ears.isDownloaded || Ears.parakeet.isDownloaded) {
            ears = .parakeet
            tuning = .best(for: .parakeet)
            loaded = try await Listener.open(.parakeet, tuning: tuning, progress: progress)
        }
        manager = loaded
        sleepLater()
        return loaded
    }

    public func transcribe(_ samples: [Float], words: [String] = []) async throws -> Heard {
        let manager = try await ready()
        defer { sleepLater() }
        let listening = Listening(quietAround: tuning.quietAround, ignoresNoise: ears == .cohere)
        guard let answer = try await listening.hear(samples, write: { Result(asr: try await manager.write($0)) }) else { return Heard(text: "") }
        secondLooks += answer.secondLooks
        return Heard(text: answer.text, soundsLike: await checkNames(answer.main.asr, in: answer.sound, words: words))
    }

    private struct Result: Written {
        let asr: ASRResult
        var text: String { asr.text }
        var words: [ClosedRange<Double>] {
            buildWordTimings(from: asr.tokenTimings ?? []).map { $0.startTime...max($0.startTime, $0.endTime) }
        }
    }

    private func checkNames(_ result: ASRResult, in audio: [Float], words: [String]) async -> [WordBook.Fix] {
        guard !words.isEmpty, let session = try? await nameChecker(for: words),
            let checked = await session.rescore(text: result.text, tokenTimings: result.tokenTimings ?? [], audioSamples: audio)
        else { return [] }
        return checked.replacements.compactMap { found in
            found.shouldReplace ? found.replacementWord.map { WordBook.Fix(heard: found.originalWord, meant: $0) } : nil
        }
    }

    private func nameChecker(for words: [String]) async throws -> VocabularyBoostingSession {
        if let checker, checker.words == words { return checker.session }
        let model: CtcModels
        if let checkerModel { model = checkerModel } else { model = try await CtcModels.downloadAndLoad() }
        checkerModel = model
        let session = try await VocabularyBoostingSession(
            vocabulary: CustomVocabularyContext(terms: words.map { CustomVocabularyTerm(text: $0) }), ctcModels: model,
            thresholds: .init(cbw: tuning.pullTowardsNames, minSimilarity: tuning.leastAlike))
        checker = (words, session)
        return session
    }

    public func unload() async {
        idle?.cancel()
        await manager?.close()
        manager = nil
        checker = nil
        checkerModel = nil
    }

    private func sleepLater() {
        idle?.cancel()
        idle = Task { [keepLoaded] in
            try? await Task.sleep(for: keepLoaded)
            if !Task.isCancelled { await self.unload() }
        }
    }
}
