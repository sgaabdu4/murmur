/// A long recording is written in overlapping pieces, and joining them can lose or repeat a sentence.
/// A second writing, cut at pauses instead, shows where that happened.
public enum Seams {
    private static let fewestLost = 4
    private static let nearby = 15

    public static func mend(_ joined: String, with cut: String) -> String {
        let old = joined.split(whereSeparator: \.isWhitespace).map { Token(String($0)) }
        let new = cut.split(whereSeparator: \.isWhitespace).map { Token(String($0)) }
        guard !old.isEmpty, !new.isEmpty else { return joined.isEmpty ? cut : joined }
        let pairs = ChangeFinder.align(old.map(\.key), new.map(\.key))
        guard Double(pairs.count) >= Double(old.count) * 0.6 else { return joined }
        var result: [Token] = []
        var last = (-1, -1)
        for pair in pairs + [(old.count, new.count)] {
            let was = Array(old[(last.0 + 1)..<pair.0]), now = Array(new[(last.1 + 1)..<pair.1])
            let isInside = last.0 >= 0 && pair.0 < old.count
            if isInside, now.count >= was.count + fewestLost {
                if was.isEmpty, let end = result.last, let first = now.first, end.endsSentence, first.word.first?.isLowercase == true {
                    result[result.count - 1].after = ","
                }
                result += now
            } else if isInside, was.count >= now.count + fewestLost, repeats(was, in: old, from: last.0 + 1) {
                result += now
            } else {
                result += was
            }
            if pair.0 < old.count { result.append(old[pair.0]) }
            last = pair
        }
        return result.map(\.text).joined(separator: " ")
    }

    private static func repeats(_ words: [Token], in all: [Token], from start: Int) -> Bool {
        let end = start + words.count
        let around = Set((all[max(0, start - nearby)..<start] + all[end..<min(all.count, end + nearby)]).map(\.key))
        return words.filter { around.contains($0.key) }.count * 3 >= words.count * 2
    }
}
