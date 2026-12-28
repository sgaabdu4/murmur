/// "etc" is heard as "ETC", "Etc" or "et cetera".
enum Etc {
    static func spell(_ text: String) -> String {
        Line.join(Line.split(text).map { line in
            var tokens: [Token] = []
            for token in line.tokens {
                if token.key == "cetera", let last = tokens.last, last.key == "et", last.after.isEmpty {
                    tokens[tokens.count - 1] = Token(before: last.before, word: "etc", after: dotted(token.after))
                } else if ["etc", "e.t.c", "etcetera"].contains(token.key), !token.before.contains("/") {
                    tokens.append(Token(before: token.before, word: "etc", after: dotted(token.after)))
                } else {
                    tokens.append(token)
                }
            }
            return Line(tokens: tokens)
        })
    }

    private static func dotted(_ after: String) -> String { after.hasPrefix(".") ? after : "." + after }
}
