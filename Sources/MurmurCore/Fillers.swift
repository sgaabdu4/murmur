import Foundation

public enum Fillers {
    private static var sounds: Regex<Substring> { /(?:u+m+|u+h+m*|e+r+m*|h+m+|m{2,}|a+h+m+)/ }
    private static let phrases: [[String]] = [["you", "know"], ["i", "mean"]]
    private static let meantTwice: Set<String> = [
        "had", "that", "very", "really", "no", "yes", "bye", "so", "many", "much", "please", "ha",
    ]

    private static let smallWords: Set<String> = [
        "i", "the", "a", "and", "but", "we", "it", "to", "in", "is", "if", "of", "you", "he", "she", "they", "my", "because",
        "maybe", "super", "can", "do", "this", "it's", "i'm", "that's", "there's", "we're", "what", "why", "how", "when", "where", "for", "on", "with",
        "at", "or", "an", "as", "are", "was", "would", "could", "should", "will", "have", "be", "by", "our", "your", "their", "just", "then", "there",
    ]

    public static func clean(_ text: String) -> String {
        var lines = Line.split(text)
        for i in lines.indices {
            lines[i].tokens = dropRepeatedPhrases(dropRepeats(dropPhrases(dropSounds(dropFalseStarts(lines[i].tokens)))))
        }
        return Line.join(lines)
    }

    private static func isSound(_ token: Token) -> Bool {
        guard !["ER", "ERR"].contains(token.word) else { return false }
        return token.key.wholeMatch(of: sounds) != nil
    }

    private static func isSound(_ tokens: [Token], _ i: Int) -> Bool {
        // "mm" inside a sentence is millimetres.
        if tokens[i].key == "mm" { return i == 0 || tokens[i - 1].endsClause }
        if isSound(tokens[i]) { return true }
        let setApart = tokens[i].after == "," && (i == 0 || tokens[i - 1].endsClause)
        return setApart && ["ah", "eh", "uhh"].contains(tokens[i].key)
    }

    private static func dropSounds(_ tokens: [Token]) -> [Token] {
        let sounds = tokens.indices.map { isSound(tokens, $0) }
        var tokens = tokens
        for i in tokens.indices.dropFirst() where sounds[i] && tokens[i - 1].after == "," && tokens[i].after == "," {
            let opens = i == 1 || tokens[i - 2].endsSentence
            if !opens || joining.contains(tokens[i - 1].key) { tokens[i - 1].after = "" }
        }
        return remove(from: tokens) { _, i in sounds[i] ? 1 : 0 }
    }

    private static func dropFalseStarts(_ tokens: [Token]) -> [Token] {
        remove(from: tokens) { tokens, i in
            let token = tokens[i]
            guard i > 0, i + 1 < tokens.count, token.word.count == 1, token.text == token.word, "bcdefghjklmnpqrstuvwxyz".contains(token.word) else { return 0 }
            let before = tokens[i - 1], next = tokens[i + 1]
            guard before.after.isEmpty, before.word.count > 1 || before.key == "i", next.word.count > 1 || next.key == "i" || next.key == "a" else { return 0 }
            guard !letterBefore.contains(before.key), !letterAfter.contains(next.key), ![before, next].contains(where: { $0.word.contains(where: \.isNumber) || Numbers.isNumber($0) }) else { return 0 }
            return 1
        }
    }

    private static let letterBefore: Set<String> = [
        "plan", "option", "vitamin", "letter", "letters", "grade", "type", "class", "size", "series", "group", "part", "section", "team", "the", "a",
        "an", "point", "step", "block", "gate", "platform", "row", "column", "drive", "key", "press", "hit", "variable", "value", "and", "or",
        "model", "version", "hepatitis", "capital", "command", "control", "shift", "by", "times", "equals", "called", "is", "of", "with",
    ]
    private static let letterAfter: Set<String> = [
        "axis", "value", "values", "coordinate", "coordinates", "test", "tests", "key", "drive", "and", "or", "is", "equals", "minus", "plus", "times", "shirt",
    ]

    private static let joining: Set<String> = ["and", "but", "or", "because", "if", "when"]

    private static func dropPhrases(_ tokens: [Token]) -> [Token] {
        var tokens = tokens
        var loosened: Set<Int> = []
        for i in tokens.indices.dropFirst().dropLast() where tokens[i - 1].after == "," && joining.contains(tokens[i - 1].key) && tokens[i].after.isEmpty && tokens[i + 1].after == "," {
            guard phrases.contains([tokens[i].key, tokens[i + 1].key]) else { continue }
            tokens[i - 1].after = ""
            loosened.insert(i)
        }
        let dropped = tokens
        return remove(from: dropped) { tokens, i in
            let opens = i == 0 || tokens[i - 1].endsClause || loosened.contains(i)
            guard opens else { return 0 }
            for phrase in phrases where i + phrase.count <= tokens.count {
                let span = tokens[i..<(i + phrase.count)]
                if span.map(\.key) == phrase, span.last!.after == ",", span.dropLast().allSatisfy({ $0.after.isEmpty }) {
                    return phrase.count
                }
            }
            return 0
        }
    }

    private static let people: Set<String> = [
        "i", "we", "you", "it", "they", "he", "she", "it's", "i'm", "we're", "you're", "they're", "he's", "she's", "that's", "there's",
        "i've", "we've", "you've", "they've", "i'll", "we'll", "you'll", "it'll", "they'll", "i'd", "we'd",
    ]

    private static func dropRepeatedPhrases(_ tokens: [Token]) -> [Token] {
        remove(from: tokens) { tokens, i in
            guard people.contains(tokens[i].key) else { return 0 }
            for n in [3, 2] where i + 2 * n <= tokens.count {
                let first = tokens[i..<(i + n)], second = tokens[(i + n)..<(i + 2 * n)]
                guard first.map(\.key) == second.map(\.key), first.dropLast().allSatisfy({ $0.after.isEmpty }), ["", ",", "."].contains(tokens[i + n - 1].after),
                    Set(first.map(\.key)).count == n, second.dropLast().allSatisfy({ $0.after.isEmpty }), !first.contains(where: { $0.word.contains(where: \.isNumber) })
                else { continue }
                return n
            }
            return 0
        }
    }

    private static func isNamePart(_ first: Token, _ second: Token) -> Bool {
        first.after.isEmpty && !smallWords.contains(first.key) && first.word.first?.isUppercase == true && second.word.first?.isUppercase == true
    }

    /// "When you change it, it works" says the word twice on purpose.
    private static let endsAndOpens: Set<String> = ["it", "you", "this"]

    private static func dropRepeats(_ tokens: [Token]) -> [Token] {
        var kept: [Token] = []
        for token in tokens {
            if let last = kept.last, !token.key.isEmpty, last.key == token.key, last.after.isEmpty || (last.after == "," && smallWords.contains(token.key) && !(endsAndOpens.contains(token.key) && kept.count > 1 && !kept[kept.count - 2].endsClause)),
                token.before.isEmpty, !meantTwice.contains(token.key), !token.word.contains(where: \.isNumber), !Numbers.isNumber(token), !isNamePart(last, token)
            {
                kept[kept.count - 1].after = token.after
            } else {
                kept.append(token)
            }
        }
        return kept
    }

    private static func remove(from tokens: [Token], count: ([Token], Int) -> Int) -> [Token] {
        var kept: [Token] = []
        var i = 0
        var capitalizeNext = false
        while i < tokens.count {
            let n = count(tokens, i)
            guard n > 0 else {
                var token = tokens[i]
                if capitalizeNext { token.word = token.word.prefix(1).uppercased() + token.word.dropFirst() }
                capitalizeNext = false
                kept.append(token)
                i += 1
                continue
            }
            let startsSentence = kept.last?.endsSentence ?? true
            let wasCapital = tokens[i].word.first?.isUppercase == true
            let end = tokens[i + n - 1]
            if startsSentence {
                capitalizeNext = capitalizeNext || wasCapital
            } else if end.endsSentence, !kept.isEmpty {
                kept[kept.count - 1].after = end.after
            }
            i += n
        }
        return kept
    }
}
