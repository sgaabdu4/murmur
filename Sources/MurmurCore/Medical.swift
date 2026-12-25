import Foundation

/// Puts right medical words that were heard almost right, such as "adoxaban" for edoxaban.
struct Medical: Sendable {
    static let standard = Medical(words: MedicalWords.general, drugs: MedicalWords.drugs, lookAlikes: MedicalWords.lookAlikes)

    private struct Term: Sendable { var word: String; var key: [UInt8] }
    private let terms: [Term]
    private let listed: Set<String>
    private let lookAlikes: Set<String>
    private let drugs: Set<String>
    private let british: [String: String]

    init(words: [String], drugs: [String], lookAlikes: [String]) {
        let all = words + drugs, folded = all.map { Self.plain($0.lowercased()) }
        var seen: Set<[UInt8]> = []
        self.lookAlikes = Set(lookAlikes)
        self.drugs = Set(drugs)
        terms = all.map { Term(word: $0, key: Self.key($0)) }.filter { $0.key.count >= 5 && seen.insert($0.key).inserted }
        british = Dictionary(zip(folded, all), uniquingKeysWith: { first, _ in first })
        listed = Set(all.map { $0.lowercased() } + folded)
    }

    private static let spellings: [(String, String)] = [
        ("aem", "em"), ("oed", "ed"), ("oes", "es"), ("aes", "es"), ("noea", "nea"), ("rhoea", "rhea"), ("paed", "ped"), ("coel", "cel"),
        ("leuco", "leuko"), ("sulph", "sulf"), ("gynaec", "gynec"), ("faec", "fec"), ("isation", "ization"), ("ised", "ized"), ("goitre", "goiter"),
        ("tumour", "tumor"), ("fibre", "fiber"), ("foet", "fet"), ("caec", "cec"), ("aeru", "eru"),
    ]
    private static let sounds: [(String, String)] = [
        ("ph", "f"), ("ght", "t"), ("th", "t"), ("ck", "k"), ("sch", "sk"), ("ch", "k"), ("qu", "kw"), ("q", "k"), ("x", "ks"), ("rh", "r"), ("y", "i"),
    ]
    static func plain(_ word: String) -> String { spellings.reduce(word) { $0.contains($1.0) ? $0.replacingOccurrences(of: $1.0, with: $1.1) : $0 } }

    static func key(_ word: String) -> [UInt8] {
        let text = sounds.reduce(String(plain(word.lowercased()).filter { $0.isASCII && $0.isLetter })) { $0.contains($1.0) ? $0.replacingOccurrences(of: $1.0, with: $1.1) : $0 }
        var letters = Array(text.utf8)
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

    static func distance(_ a: [UInt8], _ b: [UInt8], limit: Float) -> Float? {
        var row = [Float](repeating: 0, count: b.count + 1)
        for j in b.indices { row[j + 1] = row[j] + gap[Int(b[j]) - 97] }
        for x in a {
            let x = Int(x) - 97
            var corner = row[0], low = corner + gap[x]
            row[0] = low
            for j in b.indices {
                let y = Int(b[j]) - 97, up = row[j + 1]
                let value = min(up + gap[x], row[j] + gap[y], corner + swap[x * 26 + y])
                corner = up
                row[j + 1] = value
                low = min(low, value)
            }
            if low > limit { return nil }
        }
        return row[b.count] <= limit ? row[b.count] : nil
    }

    private static let small: Set<String> = ["a", "an", "the", "and", "or", "of", "to", "in", "on", "at", "for", "is", "it", "by", "be", "as", "are", "was", "i", "we", "he", "she"]

    func best(_ heard: String, least: Float) -> (word: String, score: Float, next: Float)? {
        let key = Self.key(heard)
        guard key.count >= 5 else { return nil }
        var word = "", score: Float = 0, next: Float = 0
        for term in terms where abs(term.key.count - key.count) <= 4 {
            let longest = Float(max(term.key.count, key.count))
            guard let far = Self.distance(key, term.key, limit: (1 - least + 0.06) * longest) else { continue }
            let here = 1 - far / longest
            if here > score { (word, score, next) = (term.word, here, score) } else if here > next { next = here }
        }
        return score > 0 ? (word, score, next) : nil
    }

    func knows(_ word: String) -> Bool {
        let word = word.lowercased()
        return listed.contains(word) || british[Self.plain(word)] != nil || lookAlikes.contains(word) || listed.contains(word + "s")
            || (word.hasSuffix("s") && listed.contains(String(word.dropLast()))) || Self.isBuilt(word)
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
    private static func isBuilt(_ word: String) -> Bool {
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

    func fix(_ text: String, leaving own: [String] = [], isEverydayWord: (String) -> Bool) -> String {
        let own = Set(own.flatMap { $0.lowercased().split(separator: " ").map(String.init) })
        return Line.join(Line.split(text).map { line in
            let tokens = line.tokens
            var found: [(rank: Float, start: Int, count: Int, word: String, score: Float)] = []
            let isKnown = tokens.map { $0.word.count < 2 || $0.word.contains(where: \.isNumber) || own.contains(splitPossessive($0.key).base) || knows($0.word) || isEverydayWord($0.word.lowercased()) || isEverydayWord($0.word) }
            for start in tokens.indices {
                for count in 1...3 where start + count <= tokens.count {
                    let span = tokens[start..<(start + count)]
                    if span.dropLast().contains(where: { !$0.after.isEmpty }) || span.dropFirst().contains(where: { !$0.before.isEmpty }) || span.contains(where: { $0.word.isEmpty || $0.word.contains(where: { $0.isNumber || $0 == "." || $0 == "@" || $0 == "/" }) }) { break }
                    let allKnown = isKnown[start..<(start + count)].allSatisfy { $0 }
                    if (count == 1 && allKnown) || (count > 1 && span.contains { knows($0.word) || own.contains($0.key) }) { continue }
                    let joined = span.map(\.word).joined()
                    let least: Float = allKnown ? 0.94 : count == 1 ? 0.85 : 0.90
                    if allKnown, joined.count < 8 || Self.small.contains(span.first!.key) { continue }
                    if count > 1, Self.small.contains(span.last!.key) || (Self.small.contains(span.first!.key) && !["a", "an"].contains(span.first!.key)) { continue }
                    guard let best = best(joined, least: least), best.score >= max(least, drugs.contains(best.word) ? 0.88 : 0), best.score - best.next >= 0.06, !Self.meansOther(joined, best.word) else { continue }
                    let isNamed = count == 1 && span.first!.word.first?.isUppercase == true && !(start == 0 || tokens[start - 1].endsSentence)
                    if isNamed, best.score < 0.90 { continue }
                    if allKnown, Self.key(best.word).count < 8 { continue }
                    if best.score < 0.90, min(Self.key(joined).count, Self.key(best.word).count) <= 8 { continue }
                    found.append((best.score, start, count, best.word, best.score))
                }
            }
            var taken = Set<Int>(), picks: [Int: (count: Int, word: String, score: Float)] = [:]
            for one in found.sorted(by: { ($0.rank, -$0.count, -$0.start) > ($1.rank, -$1.count, -$1.start) }) where taken.isDisjoint(with: one.start..<(one.start + one.count)) {
                taken.formUnion(one.start..<(one.start + one.count))
                picks[one.start] = (one.count, one.word, one.score)
            }
            for i in tokens.indices where picks[i] == nil && !taken.contains(i) && tokens[i].word.count > 4 {
                let word = tokens[i].word.lowercased()
                if !listed.contains(word), !own.contains(word), let same = british[Self.plain(word)] { picks[i] = (1, same, 1) }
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
