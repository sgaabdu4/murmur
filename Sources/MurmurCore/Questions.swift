/// Parakeet sometimes leaves the question mark off, mostly in long questions.
enum Questions {
    private static let leadIns: Set<String> = ["okay", "ok", "so", "and", "but", "hey", "also", "well", "right", "please"]
    private static let askers: Set<String> = ["what", "why", "how", "when", "where", "who"]
    private static let pronouns: Set<String> = ["i", "you", "we", "they", "he", "she", "it", "there"]
    private static let openers: Set<String> = ["the", "my", "your", "our", "their", "his", "her", "this", "that", "these", "those", "any", "anyone", "everything"]
    private static let withAnySubject: Set<String> = ["is", "are", "does", "did", "can", "could", "would", "will", "isn't", "aren't", "doesn't", "didn't", "can't", "couldn't", "wouldn't"]
    private static let withPronoun: Set<String> = ["do", "have", "am", "was", "were", "has", "should", "shall", "haven't", "wasn't", "shouldn't"]
    private static let shortForms: Set<String> = ["mr", "mrs", "ms", "dr", "vs", "etc"]

    /// "i.e." and "Dr." end in a full stop without ending the sentence.
    static func endsSentence(_ token: Token) -> Bool { token.endsSentence && !isShortForm(token) }

    private static func isShortForm(_ token: Token) -> Bool {
        token.word.contains { $0 == "." } && token.word.contains(where: \.isLetter) || shortForms.contains(token.key)
    }

    static func mark(_ tokens: [Token]) -> [Token] {
        var tokens = tokens
        // "Why is going on" has no subject, so it can only be a misheard "what".
        for i in tokens.indices.dropLast(2) where tokens[i].key == "why" && tokens[i + 1].key == "is" {
            let next = tokens[i + 2].key
            guard next == "happening" || (next == "going" && i + 3 < tokens.count && tokens[i + 3].key == "on" && (i + 4 == tokens.count || tokens[i + 3].endsClause || ["here", "there", "with", "now"].contains(tokens[i + 4].key))) else { continue }
            tokens[i].word = tokens[i].word == "Why" ? "What" : "what"
        }
        var start = 0
        for i in tokens.indices {
            let isLast = i == tokens.count - 1
            let isShortForm = isShortForm(tokens[i])
            guard isLast || endsSentence(tokens[i]) else { continue }
            let after = tokens[i].after
            if after.isEmpty || after == ".", !(isShortForm && after == "."), isQuestion(tokens[start...i]) { tokens[i].after = "?" }
            start = i + 1
        }
        return tokens
    }

    private static func isQuestion(_ sentence: ArraySlice<Token>) -> Bool {
        let keys = sentence.map(\.key)
        if keys.starts(with: ["what", "is", "going", "on"]) || keys.starts(with: ["what", "is", "happening"]) { return true }
        let words = Array(sentence.drop { leadIns.contains($0.key) }.prefix(3))
        guard sentence.count >= 3, words.count >= 3 else { return false }
        if asks(words[0], words[1]) { return true }
        return askers.contains(words[0].key) && asks(words[1], words[2])
    }

    private static func asks(_ verb: Token, _ subject: Token) -> Bool {
        guard verb.after.isEmpty, subject.before.isEmpty else { return false }
        if verb.key == "should", subject.key == "you" { return false }
        if pronouns.contains(subject.key) { return withAnySubject.contains(verb.key) || withPronoun.contains(verb.key) }
        guard withAnySubject.contains(verb.key) else { return false }
        return openers.contains(subject.key) || subject.word.first?.isUppercase == true
    }
}
