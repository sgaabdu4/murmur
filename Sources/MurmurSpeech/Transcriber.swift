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
    private static let fewestWordsPerSecond = 1.3
    private static let longestSkip = 0.5
    private static let leastSpeech = 0.15
    private var tuning: Tuning
    public private(set) var secondLooks = 0

    public init(ears: Ears = .parakeet, tuning: Tuning? = nil, keepLoaded: Duration = .seconds(120)) {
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
        let audio = Sound.boostQuiet(samples)
        // Cohere can make up a sentence when it is given only noise.
        if ears == .cohere, Sound.speechSeconds(in: audio) < Self.leastSpeech { return Heard(text: "") }
        let (main, listened) = try await secondLook(try await write(audio, with: manager), at: audio, with: manager)
        guard let first = main.tokenTimings?.first, let last = main.tokenTimings?.last else { return Heard(text: main.text) }
        let names = await checkNames(main, in: listened, words: words)
        var text = main.text
        let shift = tuning.quietAround
        for part in Sound.missed(in: audio, from: first.startTime - shift, to: last.endTime - shift) {
            let extra = try await write(Array(audio[part]), with: manager).result.text
            let silence = [Float](repeating: 0, count: Sound.rate / 2)
            let again = try await write(silence + audio[part] + silence, with: manager).result.text
            guard Sound.agree(extra, again) else { continue }
            text = part.lowerBound == 0 ? extra + " " + text : text + " " + extra
        }
        return Heard(text: text, soundsLike: names)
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

    /// Listens again when the text looks too short for the speech, and trusts a longer answer only if two listens agree.
    private func secondLook(_ first: (result: ASRResult, audio: [Float]), at audio: [Float], with manager: Listener) async throws -> (result: ASRResult, audio: [Float]) {
        guard looksShort(first.result, for: audio) else { return first }
        secondLooks += 1
        var answers = [first]
        for quiet in [Sound.rate / 2, Sound.rate, 0] { answers.append(try await write(audio, with: manager, quietAround: quiet)) }
        let agreed = answers.indices.filter { i in
            answers.indices.contains { $0 != i && Sound.agree(answers[i].result.text, answers[$0].result.text) }
        }
        let best = agreed.map { answers[$0] }.max { count($0.result) < count($1.result) }
        return best.map { count($0.result) > count(first.result) ? $0 : first } ?? first
    }

    private func count(_ result: ASRResult) -> Int { result.text.split(separator: " ").count }

    private func looksShort(_ result: ASRResult, for audio: [Float]) -> Bool {
        let speech = Sound.speechSeconds(in: audio)
        guard speech >= 0.6 else { return false }
        if speech >= 1.2, Double(count(result)) / speech < Self.fewestWordsPerSecond { return true }
        let shift = tuning.quietAround
        let words = buildWordTimings(from: result.tokenTimings ?? []).map { word in
            (word.startTime - shift)...max(word.startTime, word.endTime) - shift
        }
        return Sound.skipped(in: audio, words: words) > Self.longestSkip
    }

    private func write(_ samples: [Float], with manager: Listener, quietAround: Int? = nil) async throws -> (result: ASRResult, audio: [Float]) {
        let quiet = [Float](repeating: 0, count: quietAround ?? Int(tuning.quietAround * Double(Sound.rate)))
        var audio = quiet + samples + quiet
        if audio.count < Sound.rate * 3 / 2 { audio += [Float](repeating: 0, count: Sound.rate * 3 / 2 - audio.count) }
        return (try await manager.write(audio), audio)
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
