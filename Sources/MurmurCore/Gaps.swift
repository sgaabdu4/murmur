import Foundation

/// Puts back a missing space after a sentence ends, as in "in the garden.why is that?", but leaves file and web names alone.
enum Gaps {
    private static let openers: Set<String> = [
        "why", "what", "when", "where", "who", "how", "can", "could", "would", "should", "does", "did", "are", "was", "will",
        "the", "and", "but", "because", "there", "they", "you", "i'm", "i've", "it's", "that's", "don't", "let's",
    ]

    static func fill(_ text: String) -> String {
        var filled = ""
        var rest = text[...]
        while let stop = rest.firstIndex(where: { ".?!".contains($0) }) {
            let after = rest.index(after: stop)
            let word = rest[after...].prefix { $0.isLetter || $0 == "'" || $0 == "’" }
            let ending = rest[after...].dropFirst(word.count).first
            let key = word.lowercased().replacingOccurrences(of: "’", with: "'")
            let before = stop > rest.startIndex ? rest[rest.index(before: stop)] : filled.last
            let splits = before?.isLetter == true && openers.contains(key) && (ending?.isWhitespace ?? false)
            filled += rest[..<after]
            rest = rest[after...]
            guard splits else { continue }
            filled += " " + rest.prefix(1).uppercased()
            rest = rest.dropFirst()
        }
        return filled + rest
    }
}
