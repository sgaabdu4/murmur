import Foundation

/// One piece of a word, with everything the speech model considered there, best first.
public struct Step: Equatable, Sendable {
    public var piece: String, sure: Double, choices: [String], opens: Bool

    public init(piece: String, sure: Double, choices: [String], opens: Bool) {
        (self.piece, self.sure, self.choices, self.opens) = (piece, sure, choices, opens)
    }

    /// Reads the lines the Windows speech engine keeps: "1 or 0 for a new stretch, sureness, piece, choices", split by tabs.
    public static func read(_ lines: String) -> [Step] {
        lines.split(separator: "\n").compactMap { line in
            let parts = line.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
            guard parts.count >= 3, let sure = Double(parts[1]) else { return nil }
            return Step(piece: parts[2], sure: sure, choices: Array(parts[3...]), opens: parts[0] == "1")
        }
    }

    /// False when it only wavered over a comma, a capital or where the sentence ends.
    var isAboutAWord: Bool {
        let first = choices.prefix(2).map { $0.hasPrefix("<|") ? "" : lettersOnly($0) }
        return first.count < 2 || (first[0] != first[1] && !first.contains(""))
    }
}

/// What the speech model wrote, and where it was not sure.
public struct Heard: Equatable, Sendable {
    public struct Doubt: Equatable, Sendable {
        /// Its place among the words of the text.
        var word: Int
        var others: [String]
        var isAboutAWord: Bool
        var from: Double, to: Double
    }

    public var text: String
    /// Nothing when the speech model cannot say.
    public var doubts: [Doubt]?

    public init(text: String, doubts: [Doubt]? = []) { (self.text, self.doubts) = (text, doubts) }

    init(text: String, main: String, times: [ClosedRange<Double>], length: Double, steps: [Step]) {
        self.text = text
        let words = Self.words(text), count = Self.words(main).count
        let before = text.hasPrefix(main) ? 0 : max(0, words.count - count)
        func time(_ word: Int) -> (Double, Double) {
            guard let first = times.first, let last = times.last, count > 0 else { return (0, length) }
            if word < before { return (0, first.lowerBound) }
            if word >= before + count { return (last.upperBound, length) }
            let time = times[times.count == count ? word - before : (word - before) * times.count / count]
            return (time.lowerBound, time.upperBound)
        }
        let keys = words.map(lettersOnly)
        var found: [Int: Doubt] = [:]
        for stretch in Self.stretches(steps) where !stretch.isEmpty && !keys.isEmpty {
            let places = Dictionary(ChangeFinder.align(stretch.map { lettersOnly($0.text) }, keys), uniquingKeysWith: { first, _ in first })
            for (i, word) in stretch.enumerated() where word.isDoubtful {
                guard let place = places[i] else { continue }
                let (from, to) = time(place)
                var doubt = found[place] ?? Doubt(word: place, others: [], isAboutAWord: false, from: from, to: to)
                doubt.isAboutAWord = doubt.isAboutAWord || word.isAboutAWord
                doubt.others += word.others.filter { !doubt.others.contains($0) }
                found[place] = doubt
            }
        }
        doubts = found.values.sorted { $0.word < $1.word }
    }

    private struct Word { var text = "", others: [String] = [], isDoubtful = false, isAboutAWord = false }

    private static func stretches(_ steps: [Step]) -> [[Word]] {
        var all: [[Word]] = []
        for step in steps {
            if step.opens || all.isEmpty { all.append([]) }
            let isMark = step.piece.hasPrefix("<|"), isDoubtful = step.sure < Double(Sureness.enough), at = all.count - 1
            if !isMark, step.piece.hasPrefix("\u{2581}") || all[at].isEmpty { all[at].append(Word()) }
            guard let last = all[at].indices.last else { continue }
            if isDoubtful {
                all[at][last].isDoubtful = true
                if step.isAboutAWord, !isMark {
                    all[at][last].isAboutAWord = true
                    let start = all[at][last].text
                    all[at][last].others += step.choices.filter { $0 != step.piece && !$0.hasPrefix("<|") && (start.isEmpty || !$0.hasPrefix("\u{2581}")) }
                        .prefix(3).map { start + $0.replacingOccurrences(of: "\u{2581}", with: "") }
                }
            }
            if !isMark { all[at][last].text += step.piece.replacingOccurrences(of: "\u{2581}", with: "") }
        }
        return all
    }

    static func words(_ text: String) -> [String] { text.split(whereSeparator: \.isWhitespace).map(String.init) }

    /// Leaves out doubts about words it has learned, because leaning and fixing already settle those.
    public func unsettled(by book: WordBook) -> Heard {
        guard let doubts, !doubts.isEmpty else { return self }
        let words = Self.words(text).map(lettersOnly)
        var settled: Set<Int> = []
        for known in book.words + book.fixes.map(\.heard) {
            let parts = known.split(separator: " ").map { lettersOnly(String($0)) }.filter { !$0.isEmpty }
            guard !parts.isEmpty, parts.count <= words.count else { continue }
            for start in 0...(words.count - parts.count) where words[start..<start + parts.count].elementsEqual(parts) { settled.formUnion(start..<start + parts.count) }
        }
        return Heard(text: text, doubts: doubts.filter { !($0.isAboutAWord && settled.contains($0.word)) })
    }

    /// The doubts worth asking about. Commas only matter when there is nothing else.
    private var asked: [Doubt] {
        let doubts = doubts ?? [], aboutWords = doubts.filter(\.isAboutAWord)
        return aboutWords.isEmpty ? doubts : aboutWords
    }

    /// "Ask [Astro/last] about it."
    var marked: String {
        var words = Self.words(text)
        for doubt in asked where words.indices.contains(doubt.word) && !doubt.others.isEmpty {
            words[doubt.word] = "[" + ([words[doubt.word]] + doubt.others.prefix(3)).joined(separator: "/") + "]"
        }
        return words.joined(separator: " ")
    }

    /// Only the sound around each doubt.
    func clips(of samples: [Float], around: Double = 2) -> [Float] {
        guard doubts != nil else { return samples }
        var cuts: [Range<Int>] = []
        for doubt in asked.sorted(by: { $0.from < $1.from }) {
            let from = max(0, Int((doubt.from - around) * Double(Sound.rate))), to = min(samples.count, Int((doubt.to + around) * Double(Sound.rate)))
            guard from < to else { continue }
            if let last = cuts.last, from <= last.upperBound + Sound.rate / 2 {
                cuts[cuts.count - 1] = last.lowerBound..<max(last.upperBound, to)
            } else {
                cuts.append(from..<to)
            }
        }
        guard !cuts.isEmpty else { return samples }
        return Array(cuts.map { Array(samples[$0]) }.joined(separator: [Float](repeating: 0, count: Sound.rate / 3)))
    }

    /// Puts in corrections written as "wrong => right", one on each line.
    func corrected(by reply: String, everyday: Set<String> = []) -> String {
        var words = Self.words(text), doubtful = Set((doubts ?? []).map(\.word))
        for line in reply.split(whereSeparator: \.isNewline) {
            let sides = line.components(separatedBy: "=>").map { $0.trimmingCharacters(in: CharacterSet(charactersIn: " \t\"'[]")) }
            guard sides.count == 2, sides[0] != sides[1] else { continue }
            let wrong = Self.words(sides[0]).map(lettersOnly).filter { !$0.isEmpty }, right = lettersOnly(sides[1])
            // It was only asked about misheard words, so it may not cut a sentence short.
            guard !wrong.isEmpty, wrong.count <= words.count, !right.isEmpty, wrong.joined().count - right.count <= Self.mostLost else { continue }
            var start = words.count - wrong.count
            while start >= 0 {
                let place = start..<start + wrong.count
                start -= 1
                // An everyday or short word such as "there" is only wrong where it was in doubt.
                let unusual = wrong.joined().count >= Self.telling && !wrong.allSatisfy(everyday.contains)
                guard words[place].map(lettersOnly) == wrong, unusual || !doubtful.isDisjoint(with: place) else { continue }
                let opens = words[place.lowerBound].prefix { !$0.isLetter && !$0.isNumber }
                let ends = String(words[place.upperBound - 1].reversed().prefix { !$0.isLetter && !$0.isNumber && !sides[1].hasSuffix(String($0)) }.reversed())
                let better = Self.words(opens + sides[1] + ends)
                words.replaceSubrange(place, with: better)
                doubtful = Set(doubtful.filter { !place.contains($0) }.map { $0 < place.lowerBound ? $0 : $0 + better.count - place.count })
                start -= wrong.count - 1
            }
        }
        return words.joined(separator: " ")
    }

    /// The everyday words of the text, worked out where the spell checker may be used.
    public func everydayWords(_ isEveryday: (String) -> Bool) -> Set<String> {
        Set(Self.words(text).map(lettersOnly).filter { !$0.isEmpty && isEveryday($0) })
    }

    private static let mostLost = 8, telling = 5
}
