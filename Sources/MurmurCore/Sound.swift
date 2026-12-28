import Foundation

public enum Sound {
    public static let rate = 16_000
    static let frame = 480
    static let target: Float = 0.1
    static let mostGain: Float = 60

    public static func loudness(_ samples: some Collection<Float>) -> Float {
        guard !samples.isEmpty else { return 0 }
        return (samples.reduce(0) { $0 + $1 * $1 } / Float(samples.count)).squareRoot()
    }

    static func frames(_ samples: [Float]) -> [Float] {
        stride(from: 0, to: samples.count, by: frame).map { loudness(samples[$0..<min($0 + frame, samples.count)]) }
    }

    static func speechLine(_ samples: [Float]) -> Float? {
        let levels = frames(samples).sorted()
        guard levels.count > 10 else { return nil }
        let floor = levels[levels.count / 10]
        let loud = levels[Int(Double(levels.count - 1) * 0.95)]
        guard loud > floor * 1.6 else { return nil }
        return max(floor * 1.5, floor + (loud - floor) * 0.12)
    }

    /// Start of speech the model wrote nothing for, before its first word or after its last.
    public static func missed(in samples: [Float], from first: Double, to last: Double) -> [Range<Int>] {
        guard let line = speechLine(samples) else { return [] }
        let start = Int(first * Double(rate)), end = Int(last * Double(rate))
        return [0..<max(0, start - rate / 5), min(samples.count, end + rate / 5)..<samples.count].filter { part in
            let voiced = frames(Array(samples[part])).filter { $0 > line * 1.5 }.count
            return voiced * frame > rate * 2 / 5
        }
    }

    /// Seconds of speech in the sound, by loudness alone.
    public static func speechSeconds(in samples: [Float]) -> Double {
        guard let line = speechLine(samples) else { return 0 }
        return Double(frames(samples).filter { $0 > line * 1.5 }.count * frame) / Double(rate)
    }

    /// Longest stretch of speech between two written words that has no words of its own.
    public static func skipped(in samples: [Float], words: [ClosedRange<Double>]) -> Double {
        guard let line = speechLine(samples) else { return 0 }
        return zip(words, words.dropFirst()).map { a, b in
            let from = max(0, Int((a.upperBound + 0.1) * Double(rate))), to = min(samples.count, Int((b.lowerBound - 0.1) * Double(rate)))
            guard to > from else { return 0 }
            return Double(frames(Array(samples[from..<to])).filter { $0 > line * 1.5 }.count * frame) / Double(rate)
        }.max() ?? 0
    }

    /// Cuts a long recording at its quietest moments, so no word is split between two pieces.
    public static func pieces(_ samples: [Float], longest: Double = 32, shortest: Double = 16) -> [Range<Int>] {
        let levels = frames(samples)
        let most = Int(longest * Double(rate)) / frame, least = Int(shortest * Double(rate)) / frame, pause = rate / 2 / frame
        var cuts: [Range<Int>] = []
        var start = 0
        while levels.count - start > most {
            let quietest = ((start + least)..<(start + most - pause)).min { a, b in
                levels[a..<(a + pause)].reduce(0, +) < levels[b..<(b + pause)].reduce(0, +)
            }!
            let cut = quietest + pause / 2
            cuts.append(start * frame..<cut * frame)
            start = cut
        }
        return cuts + [start * frame..<samples.count]
    }

    public static func agree(_ first: String, _ second: String) -> Bool {
        !lettersOnly(first).isEmpty && likeness(Sayings.sound(first), Sayings.sound(second)) >= 0.7
    }

    public static func boostQuiet(_ samples: [Float]) -> [Float] {
        let levels = frames(samples).sorted()
        guard let speech = levels.isEmpty ? nil : levels[Int(Double(levels.count - 1) * 0.95)], speech > 0.00002 else {
            return samples
        }
        let gain = min(target / speech, mostGain)
        guard gain > 1 else { return samples }
        return samples.map { x in
            let y = x * gain
            return abs(y) <= 0.8 ? y : (y < 0 ? -1 : 1) * (0.8 + 0.2 * tanh((abs(y) - 0.8) / 0.2))
        }
    }
}

/// A forgotten recording must not leave the microphone on.
public let longestRecording: TimeInterval = 1800

public struct TailWatcher: Sendable {
    public var least: Double
    public var most: Double
    static let quietNeeded = 0.45, clearlyQuiet = 0.6, soonest = 0.2
    public static let looksBack = Sound.rate * 20

    public init(least: Double) {
        self.least = least
        most = least + 3
    }

    /// Quiet from before the key was let go counts too, so a finished sentence ends early. Someone who chose a longer wait always gets it.
    public func isDone(recent: [Float], sinceStop: Int) -> Bool {
        let since = Double(sinceStop) / Double(Sound.rate)
        if since >= most { return true }
        if since < min(least, least <= 1 ? Self.soonest : least) { return false }
        guard let line = Sound.speechLine(recent) else { return since >= least }
        let needed = since < least ? Self.clearlyQuiet : Self.quietNeeded
        return Sound.frames(Array(recent.suffix(Int(needed * Double(Sound.rate))))).filter { $0 > line }.count < 3
    }
}

/// How sure the speech model has to be of every piece it wrote for a recording to be left alone.
public enum Sureness {
    #if os(Windows)
        // Its smaller copy of the model is a little more confident when it is wrong.
        public static let enough: Float = 0.65
    #else
        public static let enough: Float = 0.6
    #endif
}

extension Sound {
    /// Shortens long pauses, so they take no time or money to send.
    static func withoutPauses(_ samples: [Float], longest: Double = 0.8, keeps: Double = 0.2) -> [Float] {
        let levels = frames(samples), most = Int(longest * Double(rate)) / frame, edge = Int(keeps * Double(rate)) / frame
        guard let loud = levels.isEmpty ? nil : levels.sorted()[Int(Double(levels.count - 1) * 0.95)] else { return samples }
        let line = loud / 15
        var out: [Float] = []
        out.reserveCapacity(samples.count)
        var at = 0
        while at < levels.count {
            let isQuiet = levels[at] < line
            var end = at
            while end < levels.count, (levels[end] < line) == isQuiet { end += 1 }
            let cuts = isQuiet && end - at > most ? [at..<at + edge, end - edge..<end] : [at..<end]
            for cut in cuts { out += samples[cut.lowerBound * frame..<min(samples.count, cut.upperBound * frame)] }
            at = end
        }
        return out
    }
}
