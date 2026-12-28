/// What a speech model wrote for one piece of sound, with the time of each word in seconds.
public protocol Written: Sendable {
    var text: String { get }
    var words: [ClosedRange<Double>] { get }
}

/// Checks a speech model's work: guards against noise, listens again when words seem missing, and adds what was skipped.
public struct Listening: Sendable {
    public struct Answer<W: Written>: Sendable {
        public var main: W
        public var sound: [Float]
        public var text: String
        public var secondLooks: Int
        public var quiet: Double

        /// Joins the answer with what the model was choosing between.
        public func heard(_ steps: [Step], length: Double) -> Heard {
            Heard(text: text, main: main.text, times: main.words.map { max(0, $0.lowerBound - quiet)...max(0, $0.upperBound - quiet) }, length: length, steps: steps)
        }
    }

    public var quietAround: Double
    public var ignoresNoise: Bool
    private static let fewestWordsPerSecond = 1.3
    private static let longestSkip = 0.5
    private static let leastSpeech = 0.15

    public init(quietAround: Double, ignoresNoise: Bool) {
        self.quietAround = quietAround
        self.ignoresNoise = ignoresNoise
    }

    public func hear<W: Written>(
        _ samples: [Float], isolation: isolated (any Actor)? = #isolation, write: ([Float]) async throws -> W
    ) async throws -> Answer<W>? {
        let audio = Sound.boostQuiet(samples)
        // Cohere can make up a sentence when it is given only noise.
        if ignoresNoise, Sound.speechSeconds(in: audio) < Self.leastSpeech { return nil }
        var best = try await listen(to: audio, quiet: quietAround, write: write), quiet = quietAround
        let isShort = looksShort(best.main, for: audio)
        if isShort {
            var answers = [best]
            let quiets = [quietAround, 0.5, 1, 0]
            for quiet in quiets.dropFirst() { answers.append(try await listen(to: audio, quiet: quiet, write: write)) }
            let agreed = answers.indices.filter { i in
                answers.indices.contains { $0 != i && Sound.agree(answers[i].main.text, answers[$0].main.text) }
            }
            if let longest = agreed.max(by: { count(answers[$0].main) < count(answers[$1].main) }), count(answers[longest].main) > count(best.main) { (best, quiet) = (answers[longest], quiets[longest]) }
        }
        var text = best.main.text
        if let first = best.main.words.first, let last = best.main.words.last {
            for part in Sound.missed(in: audio, from: first.lowerBound - quiet, to: last.upperBound - quiet) {
                let extra = try await listen(to: Array(audio[part]), quiet: quietAround, write: write).main.text
                let silence = [Float](repeating: 0, count: Sound.rate / 2)
                let again = try await listen(to: silence + audio[part] + silence, quiet: quietAround, write: write).main.text
                guard Sound.agree(extra, again) else { continue }
                text = part.lowerBound == 0 ? extra + " " + text : text + " " + extra
            }
        }
        return Answer(main: best.main, sound: best.sound, text: text, secondLooks: isShort ? 1 : 0, quiet: quiet)
    }

    private func listen<W: Written>(
        to samples: [Float], quiet: Double, isolation: isolated (any Actor)? = #isolation, write: ([Float]) async throws -> W
    ) async throws -> (main: W, sound: [Float]) {
        let silence = [Float](repeating: 0, count: Int(quiet * Double(Sound.rate)))
        var audio = silence + samples + silence
        if audio.count < Sound.rate * 3 / 2 { audio += [Float](repeating: 0, count: Sound.rate * 3 / 2 - audio.count) }
        return (try await write(audio), audio)
    }

    private func count(_ written: some Written) -> Int { written.text.split(separator: " ").count }

    private func looksShort(_ written: some Written, for audio: [Float]) -> Bool {
        let speech = Sound.speechSeconds(in: audio)
        guard speech >= 0.6 else { return false }
        if speech >= 1.2, Double(count(written)) / speech < Self.fewestWordsPerSecond { return true }
        let words = written.words.map { ($0.lowerBound - quietAround)...($0.upperBound - quietAround) }
        return Sound.skipped(in: audio, words: words) > Self.longestSkip
    }
}
