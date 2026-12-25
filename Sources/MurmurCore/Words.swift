import Foundation

struct Token: Equatable {
    var before: String
    var word: String
    var after: String

    var key: String { word.lowercased().replacingOccurrences(of: "’", with: "'") }
    var text: String { before + word + after }
    var endsClause: Bool { after.contains { ",.;:!?…".contains($0) } }
    var endsSentence: Bool { after.contains { ".!?…".contains($0) } }
}

struct Line {
    var tokens: [Token]

    static func split(_ text: String) -> [Line] {
        text.components(separatedBy: "\n").map { line in
            Line(tokens: line.split(whereSeparator: \.isWhitespace).map { Token(String($0)) })
        }
    }

    static func join(_ lines: [Line]) -> String {
        lines.map { $0.tokens.map(\.text).joined(separator: " ") }.joined(separator: "\n")
    }
}

extension Token {
    init(_ raw: String) {
        let isCore: (Character) -> Bool = { $0.isLetter || $0.isNumber }
        guard let first = raw.firstIndex(where: isCore), let last = raw.lastIndex(where: isCore) else {
            self.init(before: "", word: "", after: raw)
            return
        }
        self.init(
            before: String(raw[..<first]),
            word: String(raw[first...last]),
            after: String(raw[raw.index(after: last)...]))
    }
}

func editDistance(_ a: String, _ b: String) -> Int {
    let a = Array(a), b = Array(b)
    var row = Array(0...b.count)
    for (i, x) in a.enumerated() {
        var next = [i + 1]
        for (j, y) in b.enumerated() {
            next.append(min(row[j + 1] + 1, next[j] + 1, row[j] + (x == y ? 0 : 1)))
        }
        row = next
    }
    return row[b.count]
}

func likeness(_ a: String, _ b: String) -> Double {
    let longest = max(a.count, b.count)
    return longest == 0 ? 1 : 1 - Double(editDistance(a, b)) / Double(longest)
}

func lettersOnly(_ text: String) -> String {
    text.lowercased().filter { $0.isLetter || $0.isNumber }
}

func splitPossessive(_ word: String) -> (base: String, ending: String) {
    for ending in ["'s", "’s"] where word.lowercased().hasSuffix(ending) {
        return (String(word.dropLast(2)), String(word.suffix(2)))
    }
    return (word, "")
}
