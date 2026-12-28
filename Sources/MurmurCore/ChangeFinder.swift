import Foundation

public struct Change: Codable, Equatable, Sendable {
    public var heard: String
    public var meant: String
    public var previous: String?
    public var next: String?

    public init(heard: String, meant: String, previous: String? = nil, next: String? = nil) {
        self.heard = heard
        self.meant = meant
        self.previous = previous
        self.next = next
    }
}

public enum ChangeFinder {
    static let longestChange = 3
    static let fewestKept = 0.6
    static let closeEnough = 0.4

    /// True when the text still holds most of what was typed, even with a word changed.
    public static func holds(_ typed: String, in now: String) -> Bool {
        let old = words(typed), new = words(now)
        guard (1...300).contains(old.count), !new.isEmpty, new.count <= 6000 else { return false }
        let pairs = align(old.map(\.word), new.map(\.word))
        return !pairs.isEmpty && Double(pairs.count) >= Double(old.count) * fewestKept
    }

    private static func words(_ text: String) -> [Token] { Line.split(text).flatMap(\.tokens).filter { !$0.word.isEmpty } }

    public static func changes(typed: String, now: String) -> [Change] { replaced(typed, now).filter(\.alike).map(\.change) }

    /// Words swapped for something that neither looks nor sounds like them.
    public static func unlike(typed: String, now: String) -> [Change] { replaced(typed, now).filter { !$0.alike }.map(\.change) }

    private static func replaced(_ typed: String, _ now: String) -> [(change: Change, alike: Bool)] {
        let old = words(typed), new = words(now)
        guard (1...300).contains(old.count), !new.isEmpty, new.count <= 6000 else { return [] }
        let pairs = align(old.map(\.word), new.map(\.word))
        guard pairs.count >= 2, Double(pairs.count) >= Double(old.count) * fewestKept else { return [] }

        let kept = Set(pairs.map { old[$0.0].key })
        var found: [(change: Change, alike: Bool)] = []
        var last = (-1, pairs[0].1 - pairs[0].0 - 1)
        for pair in pairs + [(old.count, pairs.last!.1 + old.count - pairs.last!.0)] {
            let from = (last.0 + 1)..<pair.0
            let toEnd = min(pair.1, new.count)
            let toStart = max(last.1 + 1, 0)
            if !from.isEmpty, toStart < toEnd, from.count <= longestChange, toEnd - toStart <= longestChange {
                let heard = old[from].map(\.word).joined(separator: " ")
                let meant = new[toStart..<toEnd].map(\.word).joined(separator: " ")
                let onlyCase = heard.lowercased() == meant.lowercased()
                let startsSentence = from.lowerBound == 0 || old[from.lowerBound - 1].endsSentence
                let similar = likeness(lettersOnly(heard), lettersOnly(meant)) >= closeEnough || soundsAlike(heard, meant)
                // "From Kunafa to Kunafa" with only one changed says nothing about the word itself.
                let staysElsewhere = from.count == 1 && kept.contains(old[from.lowerBound].key)
                if !staysElsewhere, !(onlyCase && (startsSentence || meant == meant.lowercased())) {
                    let change = Change(
                        heard: heard, meant: meant,
                        previous: from.lowerBound > 0 ? old[from.lowerBound - 1].word : nil,
                        next: from.upperBound < old.count ? old[from.upperBound].word : nil)
                    found.append((change, similar))
                }
            }
            last = pair
        }
        return found
    }

    /// "Right and" and "writing" share few letters but nearly the same consonants.
    private static func soundsAlike(_ heard: String, _ meant: String) -> Bool {
        func shape(_ text: String) -> String {
            let words = text.lowercased().split(separator: " ").map { word in
                (word.hasPrefix("wr") ? String(word.dropFirst()) : String(word)).replacingOccurrences(of: "ght", with: "t")
            }
            return WordBook.consonants(Sayings.sound(words.joined()))
        }
        let a = shape(heard), b = shape(meant)
        return min(a.count, b.count) >= 3 && a.prefix(3) == b.prefix(3) && likeness(a, b) >= 0.6
    }

    static func align(_ old: [String], _ new: [String]) -> [(Int, Int)] {
        let width = new.count + 1
        var score = [Int32](repeating: 0, count: (old.count + 1) * width)
        for i in 1...old.count {
            score[i * width] = Int32(-i)
            for j in 1...new.count {
                let same = old[i - 1] == new[j - 1]
                score[i * width + j] = max(
                    score[(i - 1) * width + j - 1] + (same ? 3 : -1),
                    score[(i - 1) * width + j] - 1,
                    score[i * width + j - 1] - 1)
            }
        }
        var i = old.count
        var j = (0...new.count).max { score[i * width + $0] < score[i * width + $1] }!
        var pairs: [(Int, Int)] = []
        while i > 0, j > 0 {
            let same = old[i - 1] == new[j - 1]
            let here = score[i * width + j]
            if here == score[(i - 1) * width + j - 1] + (same ? 3 : -1) {
                if same { pairs.append((i - 1, j - 1)) }
                i -= 1
                j -= 1
            } else if here == score[(i - 1) * width + j] - 1 {
                i -= 1
            } else {
                j -= 1
            }
        }
        return pairs.reversed()
    }
}
