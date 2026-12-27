import Foundation

/// Puts right medical words that were heard almost right, such as "adoxaban" for edoxaban.
struct Medical: Sendable {
    static let standard = Medical(words: MedicalWords.general, drugs: MedicalWords.drugs, lookAlikes: MedicalWords.lookAlikes)

    /// Lists kept as plain bytes, because thousands of separate strings would take several times the memory.
    private struct Packed: Sendable {
        var bytes: [UInt8] = []
        var starts: [UInt32] = [0]
        var count: Int { starts.count - 1 }
        subscript(i: Int) -> ArraySlice<UInt8> { bytes[Int(starts[i])..<Int(starts[i + 1])] }
        mutating func add(_ new: some Collection<UInt8>) {
            bytes.append(contentsOf: new)
            starts.append(UInt32(bytes.count))
        }
        func find(_ wanted: [UInt8]) -> Int? {
            var low = 0, high = count
            while low < high {
                let middle = (low + high) / 2
                if self[middle].lexicographicallyPrecedes(wanted) { low = middle + 1 } else { high = middle }
            }
            return low < count && self[low].elementsEqual(wanted) ? low : nil
        }
    }

    private var words = Packed(), folded = Packed(), lookAlikes = Packed(), keys = Packed()
    private var keyWords: [UInt32] = [], shared: [UInt8] = [], isDrug: [Bool] = []

    init(words: [String], drugs: [String], lookAlikes: [String]) {
        let less: ([UInt8], [UInt8]) -> Bool = { $0.lexicographicallyPrecedes($1) }
        let marked = words.map { ($0, false) } + drugs.map { ($0, true) }
        let all = marked.map { (word: $0.0, isDrug: $0.1, folded: Array(Self.plain($0.0.lowercased()).utf8)) }.sorted { less($0.folded, $1.folded) }
        var sounds: [(key: [UInt8], word: UInt32)] = []
        for one in all where folded.count == 0 || !folded[folded.count - 1].elementsEqual(one.folded) {
            sounds.append((Self.key(one.word), UInt32(self.words.count)))
            self.words.add(one.word.utf8)
            folded.add(one.folded)
            isDrug.append(one.isDrug)
        }
        for word in lookAlikes.map({ Array($0.utf8) }).sorted(by: less) { self.lookAlikes.add(word) }
        // Aciclovir and acyclovir are one medicine, but Ceftil and Zeftil are two, and only the second kind must count as a tie.
        let spelledLoosely: (UInt32) -> [UInt8] = { [words = self.words] in words[Int($0)].map { $0 | 32 }.filter { $0 != Self.c("h") }.map { $0 == Self.c("y") ? Self.c("i") : $0 } }
        var last: [UInt8] = []
        for (key, word) in sounds.sorted(by: { less($0.key, $1.key) }) where key.count >= 5 {
            if key == last, spelledLoosely(word) == spelledLoosely(keyWords.last!) { continue }
            shared.append(UInt8(zip(last, key).prefix { $0 == $1 }.count))
            keys.add(key)
            keyWords.append(word)
            last = key
        }
    }

    private static let spellings: [(String, String)] = [
        ("aem", "em"), ("oed", "ed"), ("oes", "es"), ("aes", "es"), ("noea", "nea"), ("rhoea", "rhea"), ("paed", "ped"), ("coel", "cel"),
        ("leuco", "leuko"), ("sulph", "sulf"), ("gynaec", "gynec"), ("faec", "fec"), ("isation", "ization"), ("ised", "ized"), ("goitre", "goiter"),
        ("tumour", "tumor"), ("fibre", "fiber"), ("foet", "fet"), ("caec", "cec"), ("aeru", "eru"),
    ]
    private static let sounds: [(String, String)] = [
        ("ph", "f"), ("ght", "t"), ("th", "t"), ("ck", "k"), ("sch", "sk"), ("ch", "k"), ("qu", "kw"), ("q", "k"), ("x", "ks"), ("rh", "r"), ("y", "i"),
    ]
    private static func swaps(_ pairs: [(String, String)]) -> [(from: [UInt8], to: [UInt8], letters: UInt32)] {
        pairs.map { (Array($0.utf8), Array($1.utf8), letters($0.utf8)) }
    }
    private static let spellingBytes = swaps(spellings)
    private static let soundBytes = swaps(sounds)

    private static func letters(_ text: some Sequence<UInt8>) -> UInt32 {
        text.reduce(0) { $1 >= 97 && $1 <= 122 ? $0 | 1 << UInt32($1 - 97) : $0 }
    }

    private static func swapping(_ text: [UInt8], _ pairs: [(from: [UInt8], to: [UInt8], letters: UInt32)]) -> [UInt8] {
        var text = text, has = letters(text)
        for pair in pairs where pair.letters & ~has == 0 && text.count >= pair.from.count {
            var out: [UInt8] = [], i = 0, isChanged = false
            while i < text.count {
                if text[i] == pair.from[0], text[i...].starts(with: pair.from) {
                    if !isChanged { out = Array(text[..<i]); isChanged = true }
                    out += pair.to
                    i += pair.from.count
                } else {
                    if isChanged { out.append(text[i]) }
                    i += 1
                }
            }
            if isChanged { (text, has) = (out, letters(out)) }
        }
        return text
    }

    static func plain(_ word: String) -> String { String(decoding: swapping(Array(word.utf8), spellingBytes), as: UTF8.self) }

    static func key(_ word: String) -> [UInt8] {
        var letters = swapping(swapping(Array(word.lowercased().utf8), spellingBytes).filter { $0 >= 97 && $0 <= 122 }, soundBytes)
        for i in letters.indices {
            if letters[i] == c("c") { letters[i] = i + 1 < letters.count && (letters[i + 1] == c("e") || letters[i + 1] == c("i")) ? c("s") : c("k") }
            if letters[i] == c("z") { letters[i] = c("s") }
        }
        if letters.count > 1, (letters[0] == c("k") && letters[1] == c("n")) || (letters[0] == c("p") && (letters[1] == c("n") || letters[1] == c("s"))) { letters.removeFirst() }
        return letters.enumerated().filter { $0.offset == 0 || letters[$0.offset - 1] != $0.element }.map(\.element)
    }
    private static func c(_ s: Unicode.Scalar) -> UInt8 { UInt8(ascii: s) }

    private static let gap: [Float] = (0..<26).map { "aeiouh".utf8.map { Int($0) - 97 }.contains($0) ? 0.5 : 0.8 }
    private static let swap: [Float] = {
        var table = [Float](repeating: 1, count: 676)
        let vowels = "aeiou".utf8.map { Int($0) - 97 }
        for a in vowels { for b in vowels { table[a * 26 + b] = 0.4 } }
        for pair in ["bp", "dt", "gk", "vf", "mn", "lr", "bv", "gj", "sj", "jd"] {
            let p = pair.utf8.map { Int($0) - 97 }
            table[p[0] * 26 + p[1]] = 0.5
            table[p[1] * 26 + p[0]] = 0.5
        }
        for a in 0..<26 { table[a * 26 + a] = 0 }
        return table
    }()

    private static let small: Set<String> = ["a", "an", "the", "and", "or", "of", "to", "in", "on", "at", "for", "is", "it", "by", "be", "as", "are", "was", "i", "we", "he", "she", "this", "that", "these", "those", "my", "your", "our", "his", "her", "their", "its", "you", "they"]

    /// The words are in order of sound, so those that begin alike share one calculation, and a beginning that cannot match is skipped whole.
    func best(_ heard: String, least: Float) -> (word: Int, score: Float, next: Float)? {
        let key = Self.key(heard).map { Int($0) - 97 }
        guard key.count >= 5 else { return nil }
        let width = key.count + 1, longest = key.count + 4, room = 1 - least + 0.06, most = room * Float(longest)
        var word = -1, score: Float = 0, next: Float = 0
        return withUnsafeTemporaryAllocation(of: Float.self, capacity: width * (longest + 1)) { rows in
            keys.bytes.withUnsafeBufferPointer { bytes in
                Self.gap.withUnsafeBufferPointer { gap in
                    Self.swap.withUnsafeBufferPointer { swap in
                        rows[0] = 0
                        for j in 1..<width { rows[j] = rows[j - 1] + gap[key[j - 1]] }
                        var ready = 0, dead = Int.max
                        for i in 0..<keys.count {
                            let same = Int(shared[i])
                            if same >= dead { continue }
                            dead = .max
                            ready = min(ready, same)
                            let start = Int(keys.starts[i]), count = Int(keys.starts[i + 1]) - start
                            let size = Float(max(count, key.count)), limit = room * size
                            guard count <= longest, Float(abs(count - key.count)) * 0.5 <= limit else { continue }
                            while ready < count {
                                let x = Int(bytes[start + ready]) - 97, above = ready * width, here = above + width
                                var low = rows[above] + gap[x]
                                rows[here] = low
                                for j in 1..<width {
                                    let y = key[j - 1]
                                    let value = min(rows[above + j] + gap[x], rows[here + j - 1] + gap[y], rows[above + j - 1] + swap[x * 26 + y])
                                    rows[here + j] = value
                                    low = min(low, value)
                                }
                                ready += 1
                                if low > most { dead = ready; break }
                            }
                            let far = rows[ready * width + width - 1]
                            guard ready == count, dead == .max, far <= limit else { continue }
                            let likeness = 1 - far / size
                            if likeness > score { (word, score, next) = (Int(keyWords[i]), likeness, score) } else if likeness > next { next = likeness }
                        }
                        return score > 0 ? (word, score, next) : nil
                    }
                }
            }
        }
    }

    private func index(_ word: String) -> Int? { folded.find(Array(Self.plain(word).utf8)) }
    private func spelling(_ i: Int) -> String { String(decoding: words[i], as: UTF8.self) }

    func knows(_ word: String) -> Bool {
        let word = word.lowercased()
        return index(word) != nil || lookAlikes.find(Array(word.utf8)) != nil || index(word + "s") != nil
            || (word.hasSuffix("s") && index(String(word.dropLast())) != nil) || Self.isBuilt(word)
    }

    private static let starts = [
        "abdomino", "adeno", "angio", "ante", "anti", "arthro", "bi", "brady", "broncho", "cardio", "cephalo", "cerebro", "cervico", "chole", "cholecysto", "chondro", "colo", "colpo",
        "costo", "cranio", "cysto", "dermato", "dys", "electro", "encephalo", "endo", "entero", "epi", "extra", "gastro", "gynaeco", "gyneco", "hemi", "hepato", "histo", "hyper", "hypo", "hystero",
        "ileo", "infra", "inter", "intra", "iso", "jejuno", "laparo", "laryngo", "lipo", "lympho", "macro", "masto", "medio", "mega", "meta", "micro", "mono", "multi", "myelo", "myo", "naso",
        "nephro", "neuro", "normo", "oculo", "oro", "orchio", "osteo", "oto", "pan", "para", "patho", "peri", "phlebo", "pneumo", "poly", "post", "pre", "procto", "pyelo", "pyo", "radio",
        "recto", "retro", "rhino", "sclero", "semi", "spondylo", "steno", "sub", "supra", "tachy", "thoraco", "thrombo", "thyro", "tracheo", "trans", "tri", "ultra", "uni", "uretero", "urethro",
        "uro", "utero", "vaso", "ventriculo", "vesico", "lamino", "hemo", "haemo", "hemato", "haemato", "leuko", "leuco", "immuno", "psycho", "pharyngo", "tympano", "antero", "postero", "tendo", "teno",
    ]
    private static let ends = [
        "algia", "cele", "centesis", "clysis", "cyte", "cytes", "cytosis", "desis", "ectasis", "ectomy", "emia", "aemia", "echoic", "enteric", "genic", "gram", "graph", "graphy", "itis", "lithiasis",
        "logy", "lysis", "malacia", "megaly", "metry", "oma", "opathy", "pathy", "pathic", "penia", "pexy", "phagia", "phasia", "philia", "plasia", "plastic", "plasty", "plegia", "pnea", "pnoea", "ptosis",
        "rrhagia", "rrhaphy", "rrhea", "rrhoea", "sclerosis", "scope", "scopy", "scopic", "spasm", "stenosis", "stomy", "thorax", "tomy", "trophy", "trophic", "uria", "vertebral", "vascular", "lateral",
        "abdominal", "thoracic", "cranial", "muscular", "venous", "dermal", "cutaneous", "gastric", "intestinal", "nasal", "ocular", "oral", "renal", "spinal", "uterine", "vaginal", "articular", "arterial",
        "cardiac", "cellular", "medullary", "nuclear", "orbital", "osseous", "pubic", "rectal", "tubular", "vesical", "esophageal", "oesophageal", "pharyngeal", "laryngeal", "tracheal", "bronchial", "scapular", "clavicular", "costal", "phrenic", "hepatic", "splenic", "colic", "cecal", "ureteral", "vesicular", "mandibular", "maxillary", "occipital", "temporal", "parietal", "frontal", "sacral", "lumbar", "ovarian", "tubal", "fetal", "natal", "operative", "partum", "prandial", "menopausal", "menstrual", "bacterial", "viral", "fungal", "logist", "logists", "logical", "tonic", "tonia", "tension", "tensive", "dense", "intense", "calcified",
    ]
    private static let tails = ends + ends.filter { $0.hasPrefix("o") }.map { String($0.dropFirst()) }
    private static func isBuilt(_ word: String) -> Bool {
        guard word.utf8.count > 4, tails.contains(where: word.hasSuffix) else { return false }
        func rest(_ left: Substring, _ depth: Int) -> Bool {
            if depth > 0, ends.contains(String(left)) || ends.contains("o" + left) { return true }
            guard depth < 3 else { return false }
            return starts.contains { left.hasPrefix($0) && rest(left.dropFirst($0.count), depth + 1) || ($0.hasSuffix("o") && left.hasPrefix($0.dropLast()) && depth < 3 && ends.contains(String(left.dropFirst($0.count - 1)))) }
        }
        return rest(word[...], 0)
    }

    private static let opposites: [[String]] = [["hyper", "hypo"], ["hypo", "iso"], ["hyper", "iso"], ["pre", "post"], ["inter", "intra"], ["tachy", "brady"], ["macro", "micro"], ["supra", "infra"], ["hemi", "haemo"], ["hemi", "hemo"], ["ante", "anti"], ["poly", "oligo"], ["ab", "ad"]]
    private static let operations = ["ectomy", "ostomy", "otomy", "oscopy", "ography", "ogram", "oplasty", "opexy", "desis", "centesis", "itis", "osis", "oma", "emia", "aemia", "uria", "penia", "pathy", "algia"]
    static func meansOther(_ heard: String, _ term: String) -> Bool {
        let heard = heard.lowercased(), term = term.lowercased()
        for pair in opposites where (heard.hasPrefix(pair[0]) && term.hasPrefix(pair[1])) || (heard.hasPrefix(pair[1]) && term.hasPrefix(pair[0])) { return true }
        func ending(_ word: String) -> String? { operations.first { word.hasSuffix($0) }.map { $0 == "aemia" ? "emia" : $0 } }
        if heard.hasSuffix("ic") != term.hasSuffix("ic"), heard.hasSuffix("ia") || term.hasSuffix("ia") { return true }
        if let a = ending(heard), a != ending(term) { return true }
        if term.hasPrefix(heard), term.count > heard.count + 1 { return true }
        if heard.hasSuffix(term), heard.count > term.count + 1 { return true }
        return false
    }

    private static func isName(_ token: Token) -> Bool { token.word.first?.isUppercase == true && OtherNames.all.contains(token.key) }

    func fix(_ text: String, leaving own: [String] = [], isEverydayWord: (String) -> Bool) -> String {
        let own = Set(own.flatMap { $0.lowercased().split(separator: " ").map(String.init) })
        return Line.join(Line.split(text).map { line in
            let tokens = line.tokens
            var found: [(start: Int, count: Int, word: String, score: Float)] = []
            let isMedical = tokens.map { own.contains($0.key) || knows($0.word) }
            let isKnown = zip(tokens, isMedical).map { $1 || $0.word.count < 2 || $0.word.contains(where: \.isNumber) || isEverydayWord($0.word.lowercased()) || own.contains(splitPossessive($0.key).base) || isEverydayWord($0.word) || Self.isName($0) }
            for start in tokens.indices {
                for count in 1...3 where start + count <= tokens.count {
                    let span = tokens[start..<(start + count)]
                    if span.dropLast().contains(where: { !$0.after.isEmpty }) || span.dropFirst().contains(where: { !$0.before.isEmpty }) || span.contains(where: { $0.word.isEmpty || $0.word.contains(where: { $0.isNumber || $0 == "." || $0 == "@" || $0 == "/" }) }) { break }
                    let allKnown = isKnown[start..<(start + count)].allSatisfy { $0 }, hasMedical = isMedical[start..<(start + count)].contains(true)
                    if (count == 1 && allKnown) || (count > 1 && hasMedical && (allKnown || span.contains { own.contains($0.key) })) { continue }
                    let joined = span.map(\.word).joined()
                    let least: Float = allKnown ? 0.94 : count == 1 ? 0.85 : 0.86
                    if allKnown, joined.count < 8 || Self.small.contains(span.first!.key) { continue }
                    if count > 1, Self.small.contains(span.last!.key) { continue }
                    guard let best = best(joined, least: least), best.score >= max(least, isDrug[best.word] ? 0.86 : 0), best.score - best.next >= 0.06 else { continue }
                    let word = spelling(best.word)
                    if count > 1, hasMedical, best.score < 0.99 { continue }
                    if count > 1, word.first!.isUppercase, best.score < 0.94 { continue }
                    if count > 1, Self.small.contains(span.first!.key), !["a", "an"].contains(span.first!.key) {
                        let alone = self.best(span.dropFirst().map(\.word).joined(), least: 0.80)?.score ?? 0
                        if best.score < 0.90 || best.score - alone < 0.08 { continue }
                    }
                    if Self.meansOther(joined, word) { continue }
                    if start > 0, span.first!.word.first!.isUppercase, tokens[start - 1].after.isEmpty, tokens[start - 1].word.first?.isUppercase == true, !isMedical[start - 1],
                        Self.isName(tokens[start - 1]) || (start > 1 && !tokens[start - 2].endsSentence)
                    { continue }
                    let isNamed = count == 1 && span.first!.word.first?.isUppercase == true && !(start == 0 || tokens[start - 1].endsSentence)
                    if isNamed, best.score < 0.90 { continue }
                    if allKnown, Self.key(word).count < 8 { continue }
                    if best.score < 0.90, min(Self.key(joined).count, Self.key(word).count) <= 8 { continue }
                    found.append((start, count, word, best.score))
                }
            }
            var taken = Set<Int>(), picks: [Int: (count: Int, word: String)] = [:]
            for one in found.sorted(by: { ($0.score, -$0.count, -$0.start) > ($1.score, -$1.count, -$1.start) }) where taken.isDisjoint(with: one.start..<(one.start + one.count)) {
                taken.formUnion(one.start..<(one.start + one.count))
                picks[one.start] = (one.count, one.word)
            }
            for i in tokens.indices where picks[i] == nil && !taken.contains(i) && tokens[i].word.count > 4 {
                let word = tokens[i].word.lowercased()
                if !own.contains(word), let same = index(word).map(spelling), same.lowercased() != word { picks[i] = (1, tokens[i].word.first!.isUppercase ? same.prefix(1).uppercased() + same.dropFirst() : same) }
            }
            var written: [Token] = []
            var i = 0
            while i < tokens.count {
                guard let pick = picks[i] else { written.append(tokens[i]); i += 1; continue }
                let opens = (i == 0 || tokens[i - 1].endsSentence) && tokens[i].word.first?.isUppercase == true
                written.append(Token(before: tokens[i].before, word: opens ? pick.word.prefix(1).uppercased() + pick.word.dropFirst() : pick.word, after: tokens[i + pick.count - 1].after))
                i += pick.count
            }
            return Line(tokens: written)
        })
    }
}
