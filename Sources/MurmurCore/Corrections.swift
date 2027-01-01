import Foundation

/// Drops what a speaker took back: "Thursday, no, Friday" becomes "Friday", and "parts of the, of the truth" becomes "parts of the truth".
public enum Corrections {
    public static func clean(_ text: String) -> String {
        var lines = Line.split(text)
        for i in lines.indices { lines[i].tokens = clean(lines[i].tokens) }
        return Line.join(lines)
    }

    static func clean(_ tokens: [Token]) -> [Token] {
        guard tokens.count > 2 else { return tokens }
        var drop = [Bool](repeating: false, count: tokens.count)
        let words = Words(tokens, kinds: kinds)
        Rules.mark(words, &drop)
        Rules.markRestarts(words, tokens, &drop)
        // Taking back nearly everything said is far more likely a mistake than a correction.
        guard drop.contains(true), drop.filter({ !$0 }).count * 3 >= tokens.count else { return tokens }
        return removing(tokens, drop)
    }

    /// The kind each word most often is, so that "Thursday, no, Friday" can be seen as two of a kind on any computer.
    static let kinds: [String: Kind] = {
        var kinds: [String: Kind] = [:]
        for line in CorrectionData.kinds.split(separator: "\n") {
            let parts = line.split(separator: " ")
            if parts.count == 2, let raw = UInt8(parts[1]), let kind = Kind(rawValue: raw) { kinds[String(parts[0])] = kind }
        }
        return kinds
    }()

    static func removing(_ tokens: [Token], _ drop: [Bool]) -> [Token] {
        var kept: [Token] = []
        var capitalise = false
        for (i, token) in tokens.enumerated() {
            if drop[i] {
                let opens = kept.last?.endsSentence ?? true
                if opens { capitalise = capitalise || token.word.first?.isUppercase == true }
                continue
            }
            var token = token
            if capitalise, token.word.first?.isLowercase == true { token.word = token.word.prefix(1).uppercased() + token.word.dropFirst() }
            capitalise = false
            kept.append(token)
        }
        return kept
    }
}

/// The words of one line with what the tagger and the rules look at.
struct Words {
    var keys: [String]
    var kinds: [Kind]
    var pause: [Bool]
    var comma: [Bool]
    var ends: [Bool]

    init(_ tokens: [Token], kinds lexicon: [String: Kind]) {
        keys = tokens.map(\.key)
        kinds = tokens.map { Kind.of($0, lexicon) }
        pause = tokens.map { $0.after.contains { ",;:—–-".contains($0) } }
        comma = tokens.map { $0.after == "," }
        ends = tokens.map { $0.after.contains { ".!?…".contains($0) } }
    }

    var count: Int { keys.count }

    func starts(_ i: Int, _ phrase: [String]) -> Bool {
        i >= 0 && i + phrase.count <= keys.count && zip(keys[i...], phrase).allSatisfy { $0 == $1 }
    }
}

enum Kind: UInt8, Sendable {
    case other, noun, verb, adjective, adverb, pronoun, determiner, preposition, conjunction, number, name, particle, interjection

    static func of(_ token: Token, _ lexicon: [String: Kind]) -> Kind {
        if token.word.first?.isNumber == true || Numbers.isNumber(token) { return .number }
        if let known = lexicon[token.key] { return known == .noun && token.word.first?.isUppercase == true ? .name : known }
        return token.word.first?.isUppercase == true ? .name : .other
    }

    var isContent: Bool { [.noun, .name, .number, .adjective].contains(self) }
    func sameGroup(_ other: Kind) -> Bool { self == other || ([.noun, .name].contains(self) && [.noun, .name].contains(other)) }
}

/// Spoken signs of taking something back, and the words a correction is checked against.
enum Rules {
    static let strong: [[String]] = [
        ["or", "no", "make", "that"], ["no", "make", "that"], ["or", "make", "that"], ["make", "that"], ["or", "rather"], ["no", "wait"], ["wait", "no"],
        ["no", "sorry"], ["sorry", "i", "mean"], ["no", "i", "mean"], ["scratch", "that"], ["i", "meant"],
    ]
    static let weak: [[String]] = [["i", "mean"], ["sorry"], ["actually"], ["no"], ["rather"], ["wait"]]
    static let lead: Set<String> = ["um", "uh", "er", "erm", "uhm", "oh", "oops", "whoa", "ah"]
    static let needsPauseAfter: Set<String> = ["no", "wait"]
    static let asks: Set<String> = ["what", "how", "who", "why", "when", "where", "which", "whose", "whom"]

    static func marker(_ w: Words, at i: Int) -> (length: Int, strong: Bool)? {
        if let p = strong.first(where: { w.starts(i, $0) }) { return (p.count, true) }
        if let p = weak.first(where: { w.starts(i, $0) }) { return (p.count, false) }
        return nil
    }

    /// "Keeps pe-, that keeps people" and "parts of the, of the truth": a cut-off word, or a few words said again after a pause.
    static func markRestarts(_ w: Words, _ tokens: [Token], _ drop: inout [Bool]) {
        let opens: Set<Kind> = [.pronoun, .determiner, .preposition, .conjunction]
        for i in tokens.indices where i + 1 < tokens.count && tokens[i].after.hasPrefix("-,") && tokens[i].word.count <= 6 && tokens[i].word.allSatisfy(\.isLetter) {
            drop[i] = true
        }
        var i = 0
        while i < w.count {
            var found = false
            for n in stride(from: 5, through: 1, by: -1) where i + 2 * n <= w.count {
                let first = i..<i + n, again = (i + n)..<(i + 2 * n), last = i + n - 1
                // "That keeps pe-, that keeps people": the first try can end in a cut-off word.
                let cut = tokens[last].after.hasPrefix("-,") && w.keys[i + 2 * n - 1].hasPrefix(w.keys[last]) && w.keys[last] != w.keys[i + 2 * n - 1]
                guard w.comma[last] || cut, !first.dropLast().contains(where: { w.pause[$0] || w.ends[$0] }), !isList(w, from: i + n),
                    zip(first.dropLast(), again).allSatisfy({ w.keys[$0] == w.keys[$1] }), cut || w.keys[last] == w.keys[i + 2 * n - 1],
                    !first.dropLast().contains(where: { drop[$0] })
                else { continue }
                // "Parts of the, of the truth" breaks off, and "Can I, can I use" starts again. "Call the core, the core knows" is two clauses.
                let breaksOff = cut || [.determiner, .preposition, .conjunction].contains(w.kinds[last])
                let startsAgain = i == 0 || w.ends[i - 1] || w.comma[i - 1] || ["and", "but", "so", "because", "or", "then"].contains(w.keys[i - 1])
                guard breaksOff || startsAgain else { continue }
                let one = n == 1 && opens.contains(w.kinds[i]) && !Fillers.meantTwice.contains(w.keys[i]) && !["no", "not"].contains(w.keys[i])
                guard n > 1 ? !first.allSatisfy({ w.kinds[$0] == .number }) && Set(first.map { w.keys[$0] }).count > 1 : one else { continue }
                for k in first { drop[k] = true }
                i += n
                found = true
                break
            }
            if !found { i += 1 }
        }
    }

    /// "The trainer, the client, or anyone": a third item, or "and" or "or" before the last, makes it a list.
    static func isList(_ w: Words, from start: Int) -> Bool {
        guard start < w.count, let c = (start..<min(w.count, start + 6)).first(where: { w.pause[$0] || w.ends[$0] }), w.comma[c], c + 1 < w.count else { return false }
        return ["and", "or", "etc"].contains(w.keys[c + 1]) || w.kinds[c + 1] == w.kinds[start]
    }

    static func mark(_ w: Words, _ drop: inout [Bool]) {
        var i = 1
        while i < w.count - 1 {
            var lead = 0
            while i + lead < w.count - 1, Self.lead.contains(w.keys[i + lead]) { lead += 1 }
            guard let (length, isStrong) = marker(w, at: i + lead) else { i += 1; continue }
            let tail = i + lead + length - 1
            // The speech model often writes a correction as a sentence of its own: "Thursday? No. Friday".
            let alone = w.ends[i - 1] && (w.ends[tail] || w.pause[tail])
            guard !w.ends[tail] || alone, !w.ends[i - 1] || alone else { i += 1; continue }
            if !isStrong {
                let nextIsMarker = marker(w, at: tail + 1) != nil
                let paused = w.pause[i - 1] || lead > 0 || w.pause[tail] || nextIsMarker
                guard paused, !needsPauseAfter.contains(w.keys[tail]) || w.pause[tail] || nextIsMarker else { i += 1; continue }
            }
            var r = tail + 1
            while r < w.count, Self.lead.contains(w.keys[r]) { r += 1 }
            guard r < w.count, let from = takenBack(w, before: i, repair: r, strong: isStrong) else { i += 1; continue }
            let start = from > 0 && w.keys[from - 1] == "or" ? from - 1 : from
            for k in start..<r { drop[k] = true }
            i = r
        }
    }

    /// Where the words being taken back start, or nil when nothing before the marker is being corrected.
    static func takenBack(_ w: Words, before i: Int, repair r: Int, strong: Bool) -> Int? {
        let near = max(0, i - 6)
        // A repeated word: "the old one, no, the new one".
        if let j = (near..<i).reversed().first(where: { w.keys[$0] == w.keys[r] }) {
            let length = i - j, pair = r + length - 1
            let prefix = zip(j..<i, r..<w.count).prefix { w.keys[$0] == w.keys[$1] }.count
            let differ = pair < w.count ? zip(j..<i, r...pair).filter { w.keys[$0] != w.keys[$1] } : []
            let parallel = !differ.isEmpty && differ.allSatisfy { w.kinds[$0].isContent && w.kinds[$0].sameGroup(w.kinds[$1]) }
            if strong || (prefix >= 2 && length <= 4) || parallel { return j }
        }
        // Two words of the same kind side by side: "Thursday, no, Friday".
        let allowed = strong ? w.kinds[r].isContent || w.kinds[r] == .verb : w.kinds[r].isContent
        if allowed, w.kinds[i - 1].sameGroup(w.kinds[r]), w.keys[i - 1] != w.keys[r] {
            // "Brick Lane, sorry, Chocolate Lane" and "the kitchen table, no, dining table" end alike, so as many words go as come before the shared end.
            if let k = (1...3).first(where: { r + $0 < w.count && w.keys[r + $0] == w.keys[i - 1] }), i - 1 - k >= near,
                !(i - 1 - k..<i - 1).contains(where: { w.pause[$0] || w.ends[$0] })
            {
                return i - 1 - k
            }
            var j = i - 1
            // A name of several words, such as "New York, no, San Francisco", goes as a whole.
            while j > near, !w.pause[j - 1], w.kinds[j - 1] == .adjective || (w.kinds[r] == .name && w.kinds[j - 1] == .name) { j -= 1 }
            return j
        }
        // A question started again: "What acts, or rather, how do you".
        if strong, asks.contains(w.keys[r]), let s = (0..<i).reversed().first(where: { $0 == 0 || w.ends[$0 - 1] }),
            asks.contains(w.keys[s]) || ["is", "are", "do", "does", "did", "can"].contains(w.keys[s])
        {
            return s
        }
        return nil
    }
}
