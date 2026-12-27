import Foundation

enum Numbers {
    private static let ones: [String: Int] = [
        "zero": 0, "one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "seven": 7, "eight": 8, "nine": 9,
    ]
    private static let teens: [String: Int] = [
        "ten": 10, "eleven": 11, "twelve": 12, "thirteen": 13, "fourteen": 14, "fifteen": 15, "sixteen": 16,
        "seventeen": 17, "eighteen": 18, "nineteen": 19,
    ]
    private static let tens: [String: Int] = [
        "twenty": 20, "thirty": 30, "forty": 40, "fifty": 50, "sixty": 60, "seventy": 70, "eighty": 80, "ninety": 90,
    ]
    private static let scales: [String: Int] = ["thousand": 1000, "million": 1_000_000, "billion": 1_000_000_000]
    private static let currencies: [String: String] = [
        "pound": "£", "pounds": "£", "dollar": "$", "dollars": "$", "euro": "€", "euros": "€",
    ]
    private static let countsOne: Set<String> = [
        "percent", "pound", "dollar", "euro", "million", "billion", "gigabyte", "megabyte", "gb", "mb", "kg", "km", "am", "pm",
    ]
    private static let labels: Set<String> = [
        "version", "step", "number", "page", "chapter", "option", "phase", "level", "part", "item", "line", "gate",
        "platform", "room", "question", "opus", "sonnet", "haiku", "fable", "gpt",
    ]

    private static let models: Set<String> = ["opus", "sonnet", "haiku", "fable", "gpt", "version"]

    static func isNumber(_ token: Token) -> Bool { ones[token.key] != nil || teens[token.key] != nil || tens[token.key] != nil }

    private struct Value {
        var text: String
        var number: Int?
        var used: Int
        var isLoneOne = false
    }

    /// Parakeet can end a sentence inside a number: "four. Thirty p.m." and "Opus five. Six".
    private static func mended(_ tokens: [Token]) -> [Token] {
        var tokens = tokens
        for i in tokens.indices.dropLast() where tokens[i].after == "." {
            guard let first = ones[tokens[i].key] ?? teens[tokens[i].key], let second = small(tokens, from: i + 1)?.number else { continue }
            let end = i + 2
            if (1...12).contains(first), (10...59).contains(second), end < tokens.count, halfDays[tokens[end].key] != nil {
                tokens[i].after = ""
            } else if i > 0, models.contains(tokens[i - 1].key), first < 10, second < 10 {
                tokens[i].word = "\(first).\(second)"
                tokens[i].after = tokens[i + 1].after
                tokens.remove(at: i + 1)
                break
            }
        }
        return tokens
    }

    static func write(_ spoken: [Token]) -> [Token] {
        let tokens = mended(spoken)
        var result: [Token] = []
        var i = 0
        while i < tokens.count {
            if let (time, used) = writtenClock(tokens, at: i) {
                result.append(time)
                i += used
                continue
            }
            if let amount = writtenAmount(tokens, at: i) {
                result.append(amount)
                i += 2
                continue
            }
            guard var value = read(tokens, from: i) else {
                result.append(tokens[i])
                i += 1
                continue
            }
            var end = tokens[i + value.used - 1]
            let next = i + value.used < tokens.count && end.after.isEmpty ? tokens[i + value.used] : nil
            let previous = result.last.flatMap { $0.after.isEmpty ? $0.key : nil }

            if let time = clock(value, next: next, tokens: tokens, at: i) {
                result.append(Token(before: tokens[i].before, word: time.text, after: afterHalfDay(tokens, last: i + time.used - 1)))
                i += time.used
                continue
            }
            if value.isLoneOne, !(next.map { countsOne.contains($0.key) } ?? false), !(previous.map(labels.contains) ?? false) {
                result.append(tokens[i])
                i += 1
                continue
            }
            if let next, next.key == "percent" {
                value.text += "%"
                value.used += 1
                end = next
            } else if let next, let sign = currencies[next.key], !isWeight(tokens, at: i) {
                value.text = sign + value.text
                value.used += 1
                end = next
            }
            if let number = value.number, number < 10, let letter = result.last, letter.key == "t", letter.after.isEmpty {
                result[result.count - 1] = Token(before: letter.before, word: "T\(number)", after: end.after)
            } else {
                result.append(Token(before: tokens[i].before, word: value.text, after: end.after))
            }
            i += value.used
        }
        return result
    }

    private static let halfDays = ["am": "am", "a.m": "am", "pm": "pm", "p.m": "pm"]

    private static let dayNames: Set<String> = [
        "monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday", "i", "i'll", "i'm", "uk", "gmt", "bst",
    ]
    private static let weighing: Set<String> = [
        "weigh", "weighs", "weighed", "weighing", "weight", "lost", "lose", "gained", "gain", "lift", "lifted", "lifting", "heavy",
    ]

    private static func writtenAmount(_ tokens: [Token], at i: Int) -> Token? {
        guard i + 1 < tokens.count, tokens[i].before.isEmpty, tokens[i].after.isEmpty,
            tokens[i].word.wholeMatch(of: /\d[\d,]*(?:\.\d+)?/) != nil
        else { return nil }
        let unit = tokens[i + 1]
        if unit.key == "percent" { return Token(before: "", word: tokens[i].word + "%", after: unit.after) }
        guard let sign = currencies[unit.key], !isWeight(tokens, at: i) else { return nil }
        return Token(before: "", word: sign + tokens[i].word, after: unit.after)
    }

    private static func isWeight(_ tokens: [Token], at i: Int) -> Bool {
        tokens[max(0, i - 4)..<i].contains { weighing.contains($0.key) }
    }

    /// The full stop in "p.m." only ends the sentence when a new one follows.
    private static func afterHalfDay(_ tokens: [Token], last i: Int) -> String {
        let last = tokens[i]
        let dotted = last.word.contains(".") && last.word.lowercased().hasSuffix("m") && last.after.hasPrefix(".")
        guard dotted, i + 1 < tokens.count else { return last.after }
        let startsSentence = tokens[i + 1].word.first?.isUppercase == true && !dayNames.contains(tokens[i + 1].key)
        return startsSentence ? last.after : String(last.after.dropFirst())
    }

    private static func writtenClock(_ tokens: [Token], at i: Int) -> (Token, Int)? {
        let key = tokens[i].key
        let joined = key.wholeMatch(of: /(\d{1,2})(?:[.:](\d{2}))?(am|pm|a\.m|p\.m)/)
        let split = key.wholeMatch(of: /(\d{1,2})(?:[.:](\d{2}))?/)
        var hour: Substring, minutes: Substring?, half: String, used = 1
        if let joined {
            (hour, minutes, half) = (joined.1, joined.2, halfDays[String(joined.3)]!)
        } else if let split, tokens[i].after.isEmpty, i + 1 < tokens.count, let word = halfDays[tokens[i + 1].key] {
            (hour, minutes, half, used) = (split.1, split.2, word, 2)
        } else {
            return nil
        }
        guard (1...12).contains(Int(hour)!), minutes.map({ Int($0)! < 60 }) ?? true else { return nil }
        let after = afterHalfDay(tokens, last: i + used - 1)
        return (Token(before: tokens[i].before, word: "\(hour)\(minutes.map { ":\($0)" } ?? "") \(half)", after: after), used)
    }

    private static func clock(_ value: Value, next: Token?, tokens: [Token], at i: Int) -> Value? {
        guard let hour = ones[tokens[i].key] ?? teens[tokens[i].key], (1...12).contains(hour) else { return nil }
        guard tokens[i].after.isEmpty || tokens[i].after == ":", i + 1 < tokens.count else { return nil }
        let isHalfDay: (Token) -> Bool = { halfDays[$0.key] != nil }
        if isHalfDay(tokens[i + 1]) { return Value(text: "\(hour) \(halfDays[tokens[i + 1].key]!)", number: nil, used: 2) }
        guard let minutes = small(tokens, from: i + 1), (10...59).contains(minutes.number!) else { return nil }
        let after = i + 1 + minutes.used
        let last = tokens[after - 1]
        guard last.after.isEmpty, after < tokens.count, isHalfDay(tokens[after]) else {
            guard i > 0, ["at", "by", "until", "till", "before", "after"].contains(tokens[i - 1].key) else { return nil }
            return Value(text: "\(hour):\(minutes.text)", number: nil, used: 1 + minutes.used)
        }
        return Value(text: "\(hour):\(minutes.text) \(halfDays[tokens[after].key]!)", number: nil, used: 2 + minutes.used)
    }

    private static func read(_ tokens: [Token], from start: Int) -> Value? {
        if let digits = digitRun(tokens, from: start) { return digits }
        guard var whole = year(tokens, from: start) ?? cardinal(tokens, from: start) else { return nil }
        var i = start + whole.used
        while i + 1 < tokens.count, tokens[i - 1].after.isEmpty, tokens[i].key == "point", tokens[i].after.isEmpty,
            let part = decimals(tokens, from: i + 1)
        {
            whole.text = whole.text.replacingOccurrences(of: ",", with: "") + "." + part.text
            whole.used += 1 + part.used
            whole.isLoneOne = false
            whole.number = nil
            i = start + whole.used
        }
        if whole.number == nil, i < tokens.count, tokens[i - 1].after.isEmpty, scales[tokens[i].key] != nil {
            whole.text += " " + tokens[i].word
            whole.used += 1
        }
        return whole
    }

    private static func decimals(_ tokens: [Token], from start: Int) -> Value? {
        if let written = Int(tokens[start].word) { return Value(text: tokens[start].word, number: written, used: 1) }
        var text = ""
        var i = start
        while i < tokens.count, let digit = tokens[i].key == "oh" ? 0 : ones[tokens[i].key] {
            text += String(digit)
            i += 1
            if !tokens[i - 1].after.isEmpty { break }
        }
        if !text.isEmpty { return Value(text: text, number: nil, used: i - start) }
        return small(tokens, from: start)
    }

    private static func digitRun(_ tokens: [Token], from start: Int) -> Value? {
        var text = ""
        var i = start
        while i < tokens.count {
            let times = ["double": 2, "triple": 3][tokens[i].key], at = times == nil ? i : i + 1
            guard at < tokens.count, at == i || tokens[i].after.isEmpty, let digit = tokens[at].key == "oh" ? 0 : ones[tokens[at].key] else { break }
            text += String(repeating: String(digit), count: times ?? 1)
            i = at + 1
            if !tokens[at].after.isEmpty { break }
        }
        // "Oh" and "double" are also ordinary words, so a number that opens with one must be longer.
        guard text.count >= (ones[tokens[start].key] == nil ? 5 : 3), i - start >= 3 else { return nil }
        return Value(text: text, number: nil, used: i - start)
    }

    private static func small(_ tokens: [Token], from i: Int) -> Value? {
        let key = tokens[i].key
        if let n = ones[key] ?? teens[key] { return Value(text: String(n), number: n, used: 1) }
        if let n = tens[key] {
            if tokens[i].after.isEmpty, i + 1 < tokens.count, let one = ones[tokens[i + 1].key], one > 0 {
                return Value(text: String(n + one), number: n + one, used: 2)
            }
            return Value(text: String(n), number: n, used: 1)
        }
        let parts = key.split(separator: "-").map(String.init)
        if parts.count == 2, let n = tens[parts[0]], let one = ones[parts[1]], one > 0 {
            return Value(text: String(n + one), number: n + one, used: 1)
        }
        return nil
    }

    private static func year(_ tokens: [Token], from i: Int) -> Value? {
        guard let first = small(tokens, from: i), let century = first.number, [18, 19, 20].contains(century),
            tokens[i + first.used - 1].after.isEmpty, i + first.used < tokens.count,
            let second = small(tokens, from: i + first.used), let rest = second.number, (10...99).contains(rest)
        else { return nil }
        return Value(text: "\(century)\(rest)", number: century * 100 + rest, used: first.used + second.used)
    }

    private static func cardinal(_ tokens: [Token], from start: Int) -> Value? {
        var total = 0
        var group = 0
        var i = start
        var hasGroup = false
        var lastScale = Int.max
        func open(_ i: Int) -> Bool { i < tokens.count && (i == start || tokens[i - 1].after.isEmpty) }
        while open(i) {
            if !hasGroup || (group >= 100 && group % 100 == 0), let part = small(tokens, from: i) {
                if hasGroup, group % 100 != 0 { break }
                group += part.number!
                hasGroup = true
                i += part.used
            } else if tokens[i].key == "hundred", hasGroup, (1...99).contains(group) {
                group *= 100
                i += 1
            } else if let scale = scales[tokens[i].key], hasGroup, group > 0, scale < lastScale {
                total += group * scale
                group = 0
                hasGroup = false
                lastScale = scale
                i += 1
            } else if tokens[i].key == "and", i > start, tokens[i].after.isEmpty, i + 1 < tokens.count,
                (hasGroup && group >= 100 && group % 100 == 0) || (!hasGroup && total > 0),
                small(tokens, from: i + 1) != nil
            {
                i += 1
            } else {
                break
            }
        }
        guard i > start else { return nil }
        let number = total + group
        let used = i - start
        if total >= 1_000_000, group == 0, used == 2, let scale = scales[tokens[i - 1].key], total % scale == 0 {
            return Value(text: "\(total / scale) \(tokens[i - 1].word)", number: number, used: used)
        }
        return Value(text: grouped(number), number: number, used: used, isLoneOne: number == 1 && used == 1)
    }

    private static func grouped(_ n: Int) -> String {
        guard n >= 1000 else { return String(n) }
        var digits = String(n)
        var parts: [String] = []
        while digits.count > 3 {
            parts.insert(String(digits.suffix(3)), at: 0)
            digits = String(digits.dropLast(3))
        }
        return ([digits] + parts).joined(separator: ",")
    }
}
