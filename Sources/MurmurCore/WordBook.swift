import Foundation

public struct WordBook: Codable, Equatable, Sendable {
    public struct Fix: Codable, Equatable, Sendable, Identifiable {
        public var heard: String
        public var meant: String
        public var id: String { heard }
        public init(heard: String, meant: String) {
            self.heard = heard
            self.meant = meant
        }
    }

    struct Evidence: Codable, Equatable, Sendable {
        var meant: String
        var times: Int
    }

    public private(set) var words: [String]
    public private(set) var fixes: [Fix]
    private var evidence: [String: Evidence]

    /// The Mac owner's names. A dictation is far more likely to mean them than a lookalike such as Abbott.
    public var ownNames: Set<String>?

    /// Words a listening model has put right, and how often.
    private var putRight: [String: Int]?
    static let timesPutRight = 2, timesForEverydayWord = 3
    private static let unwanted = -1000

    static let fixesForEverydayWord = 2
    private static let quietWords: Set<String> = [
        "the", "a", "an", "and", "or", "but", "to", "of", "in", "on", "at", "for", "is", "it", "i", "we", "you",
        "that", "this", "was", "are", "be", "with", "as", "so", "if", "my", "your", "our",
    ]

    public init(words: [String] = []) {
        self.words = []
        fixes = []
        evidence = [:]
        words.forEach { add($0) }
    }

    /// Account names are often typed all in capitals or start with initials, and "R.M" is not a word anyone dictates.
    public static func names(in account: String) -> [String] {
        account.split(whereSeparator: \.isWhitespace).map(String.init).filter { lettersOnly($0).count > 2 }.map { name in
            guard name == name.uppercased() || name == name.lowercased() else { return name }
            var opens = true
            return name.lowercased().reduce(into: "") { out, letter in
                out += opens ? letter.uppercased() : String(letter)
                opens = !letter.isLetter
            }
        }
    }

    public mutating func add(_ word: String) {
        let word = word.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        guard !lettersOnly(word).isEmpty else { return }
        words.removeAll { $0.lowercased() == word.lowercased() }
        words.insert(word, at: 0)
    }

    public mutating func remove(word: String) {
        words.removeAll { $0 == word }
        if putRight?[word.lowercased()] != nil { putRight?[word.lowercased()] = Self.unwanted }
    }

    /// Lists a word that keeps being misheard, so the next time it is heard right and nobody has to be asked.
    public mutating func learnWords(from said: String, putRight now: String, isEverydayWord: (String) -> Bool) {
        let keys = { (text: String) in text.split(whereSeparator: \.isWhitespace).map { splitPossessive(String($0).trimmingCharacters(in: .punctuationCharacters)).base.lowercased() } }
        // A word it already gets right by itself, such as "their", needs no help.
        for key in Set(keys(said)) where (putRight?[key] ?? 0) > 0 { putRight?[key] = nil }
        for change in ChangeFinder.changes(typed: said, now: now) where !change.meant.contains(where: \.isNumber) {
            for word in change.meant.split(separator: " ").map({ splitPossessive(String($0)).base }) {
                let key = word.lowercased()
                guard lettersOnly(word).count >= 4, !keys(said).contains(key), !words.contains(where: { $0.lowercased() == key }) else { continue }
                let times = (putRight?[key] ?? 0) + 1
                guard times > 0 else { continue }
                putRight = (putRight ?? [:]).merging([key: times]) { $1 }
                if times >= (isEverydayWord(word) ? Self.timesForEverydayWord : Self.timesPutRight) { add(word) }
            }
        }
    }

    /// Lists an unusual word that was typed over a different one. A name in capitals is listed at once, and anything else may be a slip of the finger.
    public mutating func list(_ change: Change, typed: String, isEverydayWord: (String) -> Bool) -> Fix? {
        let word = splitPossessive(change.meant).base, key = word.lowercased()
        guard (4...20).contains(word.count), word.allSatisfy(\.isLetter), !isEverydayWord(word), !isEverydayWord(key),
            !words.contains(where: { $0.lowercased() == key }), !typed.lowercased().contains(key)
        else { return nil }
        let times = (putRight?[key] ?? 0) + 1
        guard times > 0 else { return nil }
        putRight = (putRight ?? [:]).merging([key: times]) { $1 }
        let isName = word != key && change.heard == change.heard.lowercased()
        guard isName || times >= Self.timesPutRight else { return nil }
        add(word)
        return Fix(heard: key, meant: word)
    }

    public mutating func undo(_ fix: Fix) { fixes.contains(fix) ? remove(fix: fix) : remove(word: fix.meant) }

    public mutating func remove(fix: Fix) {
        fixes.removeAll { $0 == fix }
        evidence[fix.heard] = nil
    }

    public mutating func learn(_ change: Change, isEverydayWord: (String) -> Bool) -> Fix? {
        guard !Self.changesNumber(change.heard, change.meant) else { return nil }
        let heard = change.heard.lowercased()
        let everyday = heard.split(separator: " ").allSatisfy { isEverydayWord(String($0)) }
        guard everyday else { return save(Fix(heard: heard, meant: change.meant)) }

        if !(heard == "cloud" || heard == "claude") {
            var seen = evidence[heard] ?? Evidence(meant: change.meant, times: 0)
            seen = seen.meant == change.meant ? seen : Evidence(meant: change.meant, times: 0)
            seen.times += 1
            evidence[heard] = seen
            if seen.times >= Self.fixesForEverydayWord { return save(Fix(heard: heard, meant: change.meant)) }
        }
        if let next = change.next, !Self.quietWords.contains(next.lowercased()) {
            return save(Fix(heard: heard + " " + next.lowercased(), meant: change.meant + " " + next))
        }
        if let previous = change.previous, !Self.quietWords.contains(previous.lowercased()) {
            return save(Fix(heard: previous.lowercased() + " " + heard, meant: previous + " " + change.meant))
        }
        return nil
    }

    /// Changing 10 to 20 is a change of mind, not a misheard word.
    private static func changesNumber(_ heard: String, _ meant: String) -> Bool {
        let digits = { (text: String) in text.split { !$0.isNumber }.map(String.init) }
        return !digits(heard).isEmpty && !digits(meant).isEmpty && digits(heard) != digits(meant)
    }

    public mutating func keptAsTyped(_ word: String) { evidence[word.lowercased()] = nil }

    private mutating func save(_ fix: Fix) -> Fix? {
        guard !fixes.contains(fix) else { return nil }
        fixes.removeAll { $0.heard == fix.heard || ($0.heard == fix.meant.lowercased() && $0.meant.lowercased() == fix.heard) }
        fixes.insert(fix, at: 0)
        return fix
    }

    public func apply(to text: String, isEverydayWord: (String) -> Bool) -> String {
        let knowsClaude = words.contains { $0.lowercased() == "claude" }
        var lines = Line.split(knowsClaude ? ClaudeOrCloud.nameFiles(text) : text)
        for i in lines.indices {
            if knowsClaude { ClaudeOrCloud.fix(&lines[i].tokens) }
            lines[i].tokens = swapAddresses(lines[i].tokens)
            lines[i].tokens = swapWords(lines[i].tokens, isEverydayWord: isEverydayWord)
            lines[i].tokens = Sayings.write(lines[i].tokens, isEverydayWord: isEverydayWord)
            lines[i].tokens = Numbers.write(lines[i].tokens)
            lines[i].tokens = swapFixes(lines[i].tokens)
        }
        return Line.join(lines)
    }

    /// "sam@greedmotion.com" for Green Motion.
    private func swapAddresses(_ tokens: [Token]) -> [Token] {
        let names = words.map { (key: lettersOnly($0), parts: $0.lowercased().split(separator: " ").map { lettersOnly(String($0)) }) }.filter { $0.key.count >= 8 }
        guard !names.isEmpty else { return tokens }
        return tokens.map { token in
            let start = token.word.lastIndex(of: "@").map { token.word.index(after: $0) } ?? token.word.startIndex
            let site = token.word[start...]
            guard let dot = site.firstIndex(of: "."), site.index(after: dot) < site.endIndex else { return token }
            let heard = String(site[..<dot])
            guard heard.count >= 8, heard.allSatisfy(\.isLetter), !names.contains(where: { $0.key == heard }) else { return token }
            let meant = names.first { name in
                guard heard.first == name.key.first, !heard.hasPrefix(name.key), !name.key.hasPrefix(heard) else { return false }
                let sharesEnd = name.parts.count == 2 && name.parts[1].count >= 5 && heard.hasSuffix(name.parts[1])
                return likeness(heard, name.key) >= (sharesEnd ? 0.6 : 0.85)
            }
            guard let meant else { return token }
            return Token(before: token.before, word: token.word[..<start] + meant.key + site[dot...], after: token.after)
        }
    }

    private func swapFixes(_ tokens: [Token]) -> [Token] {
        let table = Dictionary(fixes.filter { !Self.changesNumber($0.heard, $0.meant) }.map { ($0.heard, $0.meant) }, uniquingKeysWith: { first, _ in first })
        guard !table.isEmpty else { return tokens }
        let longest = min(4, table.keys.map { $0.split(separator: " ").count }.max() ?? 1)
        return replace(tokens, longest: longest) { span in
            if let meant = table[span.map(\.key).joined(separator: " ")] { return Self.sameStart(meant, as: span, in: tokens) }
            let (last, ending) = splitPossessive(span.last!.word)
            guard !ending.isEmpty else { return nil }
            return table[(span.dropLast().map(\.key) + [last.lowercased()]).joined(separator: " ")].map { Self.sameStart($0, as: span, in: tokens) + ending }
        }
    }

    /// A word listed in small letters still takes a capital at the start of a sentence.
    private static func sameStart(_ word: String, as span: ArraySlice<Token>, in tokens: [Token]) -> String {
        let opens = span.startIndex == 0 || tokens[span.startIndex - 1].endsSentence
        guard opens, span.first!.word.first?.isUppercase == true else { return word }
        return word.prefix(1).uppercased() + word.dropFirst()
    }

    private func swapWords(_ tokens: [Token], isEverydayWord: (String) -> Bool) -> [Token] {
        let keys = words.map { (word: $0, key: lettersOnly($0), sound: Sayings.sound($0)) }
        guard !keys.isEmpty else { return tokens }
        let titles: Set<String> = ["mr", "mrs", "ms", "miss", "dr", "brother", "sister"]
        return replace(tokens, longest: 3) { span in
            let before = span.startIndex > 0 ? tokens[span.startIndex - 1] : nil
            let followsName = before.map { titles.contains($0.key) || keys.map(\.key).contains($0.key) } ?? false
            let isCapital = span.first!.word.first?.isUppercase == true
            let (last, ending) = splitPossessive(span.last!.word)
            let heard = lettersOnly(span.dropLast().map(\.word).joined() + last)
            let opensWithSmallWord = span.count > 1 && Self.quietWords.contains(span.first!.key)
            if !opensWithSmallWord, let exact = keys.first(where: { $0.key == heard }) { return Self.sameStart(exact.word, as: span, in: tokens) + ending }
            if span.count == 2, span.first!.key == "a", !isEverydayWord(last.lowercased()) {
                let stem = Self.stem(Sayings.sound(heard))
                return stem.count < 5 ? nil : keys.first { Self.stem($0.sound) == stem }.map { $0.word + ending }
            }
            let areCapitals = span.allSatisfy { $0.word.first?.isUppercase == true }
            if span.count == 2, areCapitals, !(isEverydayWord(span.first!.key) && isEverydayWord(last.lowercased())) {
                let next = span.endIndex < tokens.count ? tokens[span.endIndex].key : ""
                if next.hasPrefix("al-") || next.hasPrefix("as-") || ["al", "as", "siddiq", "siddique"].contains(next) { return nil }
                let root = Self.root(Sayings.sound(heard))
                return root.count < 5 ? nil : keys.first { Self.root($0.sound) == root }.map { $0.word + ending }
            }
            guard span.count == 1, heard.count >= 4 else { return nil }
            let sound = Sayings.sound(heard)
            let after = span.endIndex < tokens.count && span.last!.after.isEmpty ? Sayings.sound(tokens[span.endIndex].word) : nil
            if isCapital, let after, after.count >= 4, keys.contains(where: { likeness($0.sound, after) >= 0.8 }) {
                let shape = consonants(sound)
                if shape.count >= 2, let name = keys.first(where: { consonants($0.sound) == shape && $0.sound.first == sound.first }) {
                    return name.word + ending
                }
            }
            let isNameHere = before.map { !$0.endsSentence && !["the", "a", "an"].contains($0.key) } ?? false
            if isCapital, isNameHere || !isEverydayWord(last.lowercased()) {
                let shape = consonants(sound)
                let own = keys.filter { ownNames?.contains($0.word) ?? false && !OtherNames.isSomeoneElse(last, than: $0.word) }
                if shape.count >= 2, let name = own.first(where: { consonants($0.sound) == shape && $0.sound.first == sound.first }) {
                    return name.word + ending
                }
                if let before, own.contains(where: { $0.key == before.key }),
                    let name = own.first(where: { $0.key != before.key && likeness($0.sound, sound) >= 0.6 })
                {
                    return name.word + ending
                }
            }
            if isEverydayWord(last.lowercased()) {
                guard followsName, isCapital, sound.count >= 5 else { return nil }
                return keys.first { $0.sound.count == sound.count && likeness($0.sound, sound) >= 0.8 }.map { $0.word + ending }
            }
            let keys = keys.filter { !OtherNames.isSomeoneElse(last, than: $0.word) }
            if isCapital, isNameHere, before?.word.first?.isUppercase != true,
                let name = keys.first(where: { $0.word.contains(" ") && Self.opensAlike(heard, $0.key) && likeness($0.key, heard) >= 0.4 })
            {
                return name.word + ending
            }
            let shape = consonants(sound)
            if isCapital, shape.count >= 3, let name = keys.first(where: { consonants($0.sound) == shape && $0.sound.first == sound.first && likeness($0.sound, sound) >= 0.6 }) {
                return name.word + ending
            }
            let stem = Self.stem(sound)
            if stem.count >= 6, let name = keys.first(where: { likeness(Self.stem($0.sound), stem) >= 0.83 }) { return name.word + ending }
            return keys.map { ($0.word, heard.count >= 5 ? max(likeness($0.key, heard), likeness($0.sound, sound)) : likeness($0.sound, sound)) }
                .filter { $0.1 >= 0.8 }.max { $0.1 < $1.1 }.map { $0.0 + ending }
        }
    }

    /// "Hodensh" for Hard Eng. British speech drops the r.
    private static func opensAlike(_ heard: String, _ name: String) -> Bool {
        let (a, b) = (consonants(heard).filter { !"reoy".contains($0) }, consonants(name).filter { !"reoy".contains($0) })
        return name.count >= 7 && abs(heard.count - name.count) <= 2 && a.count >= 3 && a.prefix(3) == b.prefix(3)
    }

    /// Drops a soft ending, which British speech and Parakeet both blur: Abubakar, Abubaka.
    private static func stem(_ sound: String) -> String {
        var s = Substring(sound)
        if s.last == "r" { s = s.dropLast() }
        if let last = s.last, "aiu".contains(last) { s = s.dropLast() }
        return String(s)
    }

    /// Drops every soft sound at the end: Abu Bakaya, Abu Bakr, Abubakar.
    private static func root(_ sound: String) -> String {
        let isSoft: (Character) -> Bool = { "aiu".contains($0) }
        var s = Substring(sound)
        if s.last == "r" { s = s.dropLast() }
        while let last = s.last, isSoft(last) { s = s.dropLast() }
        return String(s)
    }

    private func consonants(_ sound: String) -> String { Self.consonants(sound) }

    static func consonants(_ sound: String) -> String {
        sound.filter { !"aiu".contains($0) }.replacingOccurrences(of: "t", with: "d")
    }

    private func replace(_ tokens: [Token], longest: Int, with lookup: (ArraySlice<Token>) -> String?) -> [Token] {
        var result: [Token] = []
        var i = 0
        outer: while i < tokens.count {
            for n in stride(from: min(longest, tokens.count - i), through: 1, by: -1) {
                let span = tokens[i..<(i + n)]
                guard !span.contains(where: { $0.word.isEmpty }), span.dropLast().allSatisfy({ $0.after.isEmpty }),
                    span.dropFirst().allSatisfy({ $0.before.isEmpty })
                else { continue }
                if let word = lookup(span) {
                    result.append(Token(before: span.first!.before, word: word, after: span.last!.after))
                    i += n
                    continue outer
                }
            }
            result.append(tokens[i])
            i += 1
        }
        return result
    }
}
