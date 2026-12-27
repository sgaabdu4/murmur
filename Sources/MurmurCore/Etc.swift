/// "etc" is heard as "ETC", "Etc" or "et cetera", and "ELI5" as "Eli five".
enum Etc {
    static func spell(_ text: String) -> String {
        Line.join(Line.split(text).map { line in
            var tokens: [Token] = []
            for (i, token) in line.tokens.enumerated() {
                if token.key == "cetera", let last = tokens.last, last.key == "et", last.after.isEmpty {
                    tokens[tokens.count - 1] = Token(before: last.before, word: "etc", after: dotted(token.after))
                } else if ["five", "5"].contains(token.key), let last = tokens.last, last.key == "eli", last.after.isEmpty, isELI5(line.tokens, five: i) {
                    tokens[tokens.count - 1] = Token(before: last.before, word: "ELI5", after: token.after)
                } else if ["etc", "e.t.c", "etcetera"].contains(token.key), !token.before.contains("/") {
                    tokens.append(Token(before: token.before, word: "etc", after: dotted(token.after)))
                } else {
                    tokens.append(token)
                }
            }
            return Line(tokens: tokens)
        })
    }

    private static func isELI5(_ tokens: [Token], five: Int) -> Bool {
        let before = five > 1 ? tokens[five - 2].key : ""
        let next = tokens[five].after.isEmpty && five + 1 < tokens.count ? tokens[five + 1].key : ""
        return ["a", "an", "the"].contains(before) || ["version", "message", "explanation", "summary", "style", "answer", "me", "it", "this", "that"].contains(next)
    }

    private static func dotted(_ after: String) -> String { after.hasPrefix(".") ? after : "." + after }
}
