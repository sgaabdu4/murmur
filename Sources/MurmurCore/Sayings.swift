import Foundation

enum Sayings {
    private static let table: [(arabic: String, spoken: [String])] = [
        ("إن شاء الله", ["inshallah", "in sha allah", "insha allah", "inshaallah", "in shaa allah", "enshallah", "in shallah", "and shaallah", "and sha allah", "in nasha allah", "nasha allah"]),
        ("ما شاء الله", ["mashallah", "ma sha allah", "masha allah", "mashaallah", "maa shaa allah", "ma shallah"]),
        ("تبارك الله", ["tabarakallah", "tabarak allah", "tabaraka allah"]),
        ("الحمد لله", ["alhamdulillah", "al hamdulillah", "alhamdulilah", "hamdulillah", "alhamdu lillah", "elhamdulillah", "i lambdrillya", "i lamdulillah"]),
        ("الحمد لله رب العالمين", ["alhamdulillahi rabbil alamin", "alhamdulillah rabbil alameen"]),
        ("سبحان الله", ["subhanallah", "subhan allah", "subhana allah", "subhanalla", "subanella"]),
        ("سبحانه وتعالى", ["subhanahu wa taala", "subhana wa taala", "subhanahu wataala"]),
        ("الله أكبر", ["allahu akbar", "allah akbar", "allahuakbar", "allah hu akbar"]),
        ("أستغفر الله", ["astaghfirullah", "astagfirullah", "astaghfiru allah", "astagh firullah", "estaghfirullah", "estarfirullah"]),
        ("بسم الله", ["bismillah", "bismilla", "bismi allah"]),
        ("بسم الله الرحمن الرحيم", ["bismillah ir rahman ir rahim", "bismillahir rahmanir rahim", "bismillah al rahman al rahim"]),
        ("السلام عليكم", ["assalamu alaikum", "asalamu alaikum", "as salamu alaykum", "salam alaikum", "assalam alaikum", "salamu alaikum", "asalam alaikum"]),
        ("السلام عليكم ورحمة الله", ["assalamu alaikum wa rahmatullah", "as salamu alaykum wa rahmatullahi"]),
        ("السلام عليكم ورحمة الله وبركاته", ["assalamu alaikum wa rahmatullahi wa barakatuh", "as salamu alaykum warahmatullahi wabarakatuh"]),
        ("وعليكم السلام", ["wa alaikum assalam", "walaikum assalam", "wa alaikum salam", "walaikum salam", "wa alaykum as salam"]),
        ("وعليكم السلام ورحمة الله وبركاته", ["wa alaikum assalam wa rahmatullahi wa barakatuh"]),
        ("جزاك الله خيرا", ["jazakallah khair", "jazakallahu khairan", "jazak allah khair", "jazakallah khayran", "jazakallah kheir", "jazakalahan", "jazakulair"]),
        ("جزاك الله", ["jazakallah", "jazakullah", "jazak allah"]),
        ("بارك الله فيك", ["barakallahu feek", "barakallah feek", "barak allah fik", "barakallahu fik", "barakallah fi"]),
        ("بارك الله", ["barakallah", "barak allah"]),
        ("إنا لله وإنا إليه راجعون", ["inna lillahi wa inna ilayhi rajiun", "inna lillah wa inna ilaihi rajioon", "innalillahi wa inna ilaihi rajiun"]),
        ("لا إله إلا الله", ["la ilaha illallah", "la ilaha illa allah", "lailaha illallah"]),
        ("لا حول ولا قوة إلا بالله", ["la hawla wa la quwwata illa billah", "la hawla wala quwata illa billah"]),
        ("حسبنا الله ونعم الوكيل", ["hasbunallahu wa nimal wakeel", "hasbunallah wa nimal wakil"]),
        ("صلى الله عليه وسلم", ["sallallahu alayhi wasallam", "sallallahu alaihi wa sallam", "salallahu alayhi wa salam"]),
        ("عليه السلام", ["alayhi salam", "alayhis salam", "alaihi assalam"]),
        ("رضي الله عنه", ["radiallahu anhu", "radhiallahu anhu", "radi allahu anhu"]),
        ("رحمه الله", ["rahimahullah", "rahimahu allah"]),
        ("أعوذ بالله", ["audhu billah", "authu billah", "auzu billah", "auzubillah", "audhubillah"]),
        ("في سبيل الله", ["fi sabilillah", "fisabilillah", "fee sabeelillah"]),
        ("في أمان الله", ["fi amanillah", "fee amanillah", "fi aman allah"]),
        ("توكلت على الله", ["tawakkaltu ala allah", "tawakkaltu alallah", "tawakaltu ala allah"]),
        ("والله", ["wallahi", "wallah"]),
        ("يا الله", ["ya allah"]),
        ("يا رب", ["ya rabb"]),
        ("آمين", ["ameen", "aameen"]),
        ("عيد مبارك", ["eid mubarak", "eed mubarak"]),
        ("رمضان مبارك", ["ramadan mubarak", "ramadhan mubarak"]),
        ("رمضان كريم", ["ramadan kareem", "ramadan karim"]),
        ("جمعة مباركة", ["jummah mubarak", "jumma mubarak", "jumuah mubarak"]),
    ]

    private static let known: [(key: String, arabic: String)] = table.flatMap { entry in
        entry.spoken.map { (sound($0), entry.arabic) }
    }
    private static let longest = 9

    /// Some speech models write the sayings in Arabic themselves, with small spelling differences.
    static func sameLetters(_ text: String) -> String {
        guard text.unicodeScalars.contains(where: { (0x0600...0x06FF).contains($0.value) }) else { return text }
        var text = text.replacingOccurrences(of: "ٱ", with: "ا")
        text = text.replacing(/(?i)\bma شاء الله/, with: "ما شاء الله")
        text = text.replacing(/(^|\s)استغفر الله/) { "\($0.1)أستغفر الله" }
        text = text.replacing(/(?i)السلام عليكم،? (?:أبا|oppa|upper|uppa)(?=$|[.,!?،])/, with: "السلام عليكم uppa")
        return text.replacing(/جزاك الله خير(?=$|[\s.,!?])/, with: "جزاك الله خيرا")
    }

    static func sound(_ text: String) -> String {
        var s = lettersOnly(text)
        for (from, to) in [("ck", "k"), ("kh", "x"), ("gh", "g"), ("dh", "d"), ("th", "t"), ("sh", "š"), ("q", "k"), ("ph", "f"), ("ee", "i"), ("oo", "u"), ("ou", "u"), ("ay", "ai"), ("ey", "ai"), ("e", "i"), ("o", "u"), ("y", "i")] {
            s = s.replacingOccurrences(of: from, with: to)
        }
        var result = ""
        for c in s where result.last != c { result.append(c) }
        if result.count > 4, result.hasSuffix("h") { result.removeLast() }
        return result
    }

    static func write(_ tokens: [Token], isEverydayWord: (String) -> Bool) -> [Token] {
        if ["this mill yeah", "this mill"].contains(tokens.map(\.key).joined(separator: " ")) {
            return [Token(before: tokens[0].before, word: "بسم الله", after: tokens.last!.after)]
        }
        var result: [Token] = []
        var i = 0
        if let used = misheardGreeting(tokens, isEverydayWord: isEverydayWord) {
            result.append(Token(before: tokens[0].before, word: "السلام عليكم uppa", after: tokens[used - 1].after))
            i = used
        }
        while i < tokens.count {
            if let used = misheardInshallah(tokens, at: i) {
                result.append(Token(before: tokens[i].before, word: "إن شاء الله", after: tokens[i + used - 1].after))
                i += used
                continue
            }
            if let (arabic, used) = match(tokens, at: i, isEverydayWord: isEverydayWord), !(arabic == "آمين" && used > 1) {
                result.append(Token(before: tokens[i].before, word: arabic, after: tokens[i + used - 1].after))
                i += used
            } else {
                result.append(tokens[i])
                i += 1
            }
        }
        return result
    }

    /// "Assalamu alaikum uppa" said fast is heard as names such as "Sri Ramakopa" or "Saramar Kupa".
    private static func misheardGreeting(_ tokens: [Token], isEverydayWord: (String) -> Bool) -> Int? {
        guard let end = tokens.prefix(3).firstIndex(where: \.endsClause), !tokens[0...end].allSatisfy({ isEverydayWord($0.word) }) else { return nil }
        let consonants = lettersOnly(tokens[0...end].map(\.word).joined()).replacingOccurrences(of: "r", with: "l").filter { !"aeiouyh".contains($0) }
        return consonants.wholeMatch(of: /s+l+ml*km*p+/) == nil ? nil : end + 1
    }

    private static func misheardInshallah(_ tokens: [Token], at i: Int) -> Int? {
        guard tokens[i].key == "in" else { return nil }
        let next = tokens[(i + 1)...].prefix(3).map { lettersOnly($0.word) }
        if next.first == "the" {
            let rest = Array(next.dropFirst())
            if let word = rest.first, ["shaallah", "shaaallah"].contains(word) { return 3 }
            return rest.count == 2 && ["sha", "shaa", "share"].contains(rest[0]) && rest[1] == "allah" ? 4 : nil
        }
        guard next.count > 1, next[0] == "shallow" else { return nil }
        return ["i", "we", "it", "you", "he", "she", "they", "i'll", "we'll", "it'll"].contains(tokens[i + 2].key) ? 2 : nil
    }

    private static func match(_ tokens: [Token], at i: Int, isEverydayWord: (String) -> Bool) -> (String, Int)? {
        var best: (arabic: String, used: Int, score: Double)?
        for n in 1...min(longest, tokens.count - i) {
            let span = tokens[i..<(i + n)]
            guard span.dropLast().allSatisfy({ !$0.endsSentence }), span.allSatisfy({ !$0.word.isEmpty }) else { break }
            if n == 1, ["amen", "amin"].contains(tokens[i].key) { continue }
            let heard = sound(span.map(\.word).joined())
            let allEveryday = span.allSatisfy { isEverydayWord($0.word) }
            for (key, arabic) in known where abs(key.count - heard.count) <= 3 {
                let needed = key.count <= 5 || (key.count == 6 && allEveryday) ? 1 : (allEveryday ? 0.9 : (key.count <= 9 ? 0.83 : 0.78))
                let close = likeness(key, heard)
                guard close >= needed else { continue }
                let withoutFirst = sound(span.dropFirst().map(\.word).joined())
                guard n == 1 || likeness(key, withoutFirst) < close else { continue }
                let withoutLast = sound(span.dropLast().map(\.word).joined())
                guard n == 1 || likeness(key, withoutLast) < close else { continue }
                let score = close * Double(key.count)
                if best == nil || score > best!.score { best = (arabic, n, score) }
            }
        }
        return best.map { ($0.arabic, $0.used) }
    }
}
