import Foundation

/// Splits two full sentences that Parakeet joined with a comma, and starts every sentence with a capital.
enum Sentences {
    private static let starters: Set<String> = [
        "i", "it", "we", "they", "he", "she", "that's", "it's", "i'm", "we're", "they're", "he's", "she's", "you're", "i've", "we've",
        "i'll", "we'll", "there's",
    ]
    private static let joiners: Set<String> = [
        "if", "when", "because", "as", "since", "although", "though", "while", "after", "before", "once", "unless", "until", "whenever",
        "where", "wherever", "whether", "for", "in", "with", "even", "instead", "given", "based", "like", "said", "says", "say", "whatever",
        "however", "how", "what", "who", "which", "think", "guess", "hope", "suppose", "had", "should", "more", "less",
    ]
    private static let verbs: Set<String> = [
        "is", "are", "was", "were", "am", "do", "does", "did", "don't", "doesn't", "didn't", "can", "can't", "could", "couldn't", "will",
        "won't", "would", "have", "has", "it's", "i'm", "that's", "there's", "we're", "you're", "they're", "isn't", "aren't", "wasn't", "haven't",
        "need", "want", "started",
    ]

    static func tidy(_ tokens: [Token]) -> [Token] {
        var tokens = joinLeftovers(tokens)
        var start = 0
        for i in tokens.indices {
            if tokens[i].after == ",", i + 3 < tokens.count, i - start >= 3, starters.contains(tokens[i + 1].key), tokens[i + 1].before.isEmpty,
                isWhole(tokens[start...i]), tokens[(i + 1)...].prefix(4).contains(where: { verbs.contains($0.key) || $0.key.hasSuffix("s") })
            {
                tokens[i].after = "."
            }
            guard Questions.endsSentence(tokens[i]) else { continue }
            start = i + 1
            if start < tokens.count, isPlainWord(tokens[start]) { tokens[start].word = tokens[start].word.prefix(1).uppercased() + tokens[start].word.dropFirst() }
        }
        return tokens
    }

    private static func joinLeftovers(_ tokens: [Token]) -> [Token] {
        var tokens = tokens
        for i in tokens.indices.dropLast(3) where i > 0 && [".", "?"].contains(tokens[i].after) && Questions.endsSentence(tokens[i]) {
            let next = tokens[(i + 1)...(i + 3)].map(\.key)
            let isReason = next[0] == "so" && people.contains(next[1]) && ["can", "could", "don't", "won't"].contains(next[2])
            guard isReason || (next[0] == "from" && next[1] == "what"), tokens[i + 1].after.isEmpty, tokens[i + 1].before.isEmpty else { continue }
            tokens[i].after = isReason ? "," : ""
            tokens[i + 1].word = tokens[i + 1].word.lowercased()
        }
        return tokens
    }

    private static let people: Set<String> = ["i", "we", "you", "they", "he", "she", "it"]

    private static func isWhole(_ clause: ArraySlice<Token>) -> Bool {
        var keys = clause.map(\.key)
        if let i = keys.firstIndex(of: "like"), i > 0, ["feel", "feels", "felt"].contains(keys[i - 1]) { keys.remove(at: i) }
        return !clause.dropLast().contains { !$0.after.isEmpty } && !keys.contains(where: joiners.contains) && keys.contains(where: verbs.contains)
    }

    private static func isPlainWord(_ token: Token) -> Bool {
        token.word.allSatisfy { ($0.isLetter && $0.isLowercase) || $0 == "'" || $0 == "’" }
    }
}
