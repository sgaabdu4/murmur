/// Writes "sam at example dot com" as sam@example.com, and "example dot com" as example.com.
enum Addresses {
    private static let siteEndings: Set<String> = ["com", "org", "net", "io", "ai", "edu", "gov", "uk", "co"]
    private static let otherEndings: Set<String> = [
        "dev", "app", "info", "eu", "ie", "ae", "de", "fr", "nl", "es", "ca", "au", "nz", "pk", "za", "tv", "qa", "sa", "sg", "my",
    ]
    /// These are also words, so they only count where the address could end.
    private static let wordEndings: Set<String> = ["in", "me", "us", "it", "be", "to", "so", "shop", "store", "online"]
    private static let afterAddress: Set<String> = ["and", "or", "but", "if", "when", "because", "please", "then", "so", "with", "about", "asking"]

    private static let small: Set<String> = [
        "a", "an", "the", "this", "that", "these", "those", "my", "your", "our", "his", "her", "their", "its", "some", "any", "every", "each", "no", "one",
        "and", "or", "but", "to", "of", "in", "on", "for", "from", "with", "by", "dot", "at", "first", "last", "next", "i", "we", "you", "they", "he", "she",
    ]
    /// "Look at example dot com" is about a site, not an address for someone called Look.
    private static let notSomeone: Set<String> = [
        "look", "looks", "looked", "looking", "me", "us", "him", "them", "it", "is", "are", "am", "was", "were", "be", "been", "being", "i'm", "it's", "we're",
        "they're", "he's", "she's", "you're", "that's", "out", "up", "down", "live", "available", "here", "there", "online", "site", "website", "page", "stuff",
        "work", "works", "worked", "working", "job", "meet", "visit", "find", "found", "see", "seen", "check", "shop", "order", "ordered", "book", "booked",
        "buy", "bought", "sign", "register", "start", "started", "stay", "arrive", "stop", "more", "now", "today", "not", "just", "only", "also", "people", "everyone",
        "someone", "email", "is", "point", "aim", "read", "listed", "hosted", "log", "login", "account", "things", "all", "back",
    ]
    private static let hosts: Set<String> = ["gmail", "googlemail", "outlook", "hotmail", "live", "msn", "yahoo", "icloud", "me", "mac", "aol", "proton", "protonmail"]
    private static let mailboxes: Set<String> = [
        "info", "hello", "hi", "contact", "enquiries", "inquiries", "support", "help", "sales", "admin", "office", "team", "bookings", "reservations", "orders",
        "accounts", "billing", "invoices", "careers", "jobs", "press", "news", "feedback", "reception", "mail",
    ]
    private static let writing: Set<String> = [
        "email", "emails", "emailed", "emailing", "e-mail", "mail", "address", "addresses", "send", "sent", "sending", "write", "wrote", "contact", "reach", "message",
        "forward", "reply", "cc", "bcc", "copy", "invite", "ask",
    ]
    private static let leading: Set<String> = ["to", "is", "it's", "on", "or", "and", "from"]
    private static let joiners = ["dot": ".", "underscore": "_", "dash": "-", "hyphen": "-"]
    private static let eras: Set<String> = ["bubble", "boom", "crash", "era", "company", "companies", "business", "businesses", "days"]

    static func write(_ text: String, isEverydayWord: (String) -> Bool) -> String {
        Line.join(Line.split(text).map { line in
            let tokens = line.tokens
            var written: [Token] = []
            var i = 0
            while i < tokens.count {
                if let found = email(tokens, from: i) ?? site(tokens, from: i, isEverydayWord: isEverydayWord) {
                    written.append(Token(before: tokens[i].before, word: found.text.lowercased(), after: tokens[found.last].after))
                    i = found.last + 1
                } else {
                    written.append(tokens[i])
                    i += 1
                }
            }
            return Line(tokens: written)
        })
    }

    private typealias Found = (text: String, last: Int)

    private static func email(_ tokens: [Token], from start: Int) -> Found? {
        guard isPart(tokens[start].word), !small.contains(tokens[start].key) else { return nil }
        var name = tokens[start].word
        var i = start
        while tokens[i].after.isEmpty, i + 2 < tokens.count, let joiner = joiners[tokens[i + 1].key], tokens[i + 1].text == tokens[i + 1].word, tokens[i + 2].before.isEmpty,
            isPart(tokens[i + 2].word)
        {
            name += joiner + tokens[i + 2].word
            i += 2
        }
        if i + 1 < tokens.count, tokens[i].after.isEmpty, tokens[i + 1].text.allSatisfy(\.isNumber) {
            name += tokens[i + 1].word
            i += 1
        }
        guard tokens[i].after.isEmpty, i + 2 < tokens.count, tokens[i + 1].key == "at", tokens[i + 1].text == tokens[i + 1].word else { return nil }
        let next = tokens[(i + 2)...].prefix(3).map(\.text)
        var domain = i + 2
        if next.first == "sign" { domain += 1 }
        if next.starts(with: ["the", "rate"]) { domain += next.last == "of" ? 3 : 2 }
        guard domain > i + 2 || !notSomeone.contains(tokens[i].key) || i > start else { return nil }

        var words = ""
        for at in domain..<min(domain + 3, tokens.count) {
            guard tokens[at].before.isEmpty, !small.contains(tokens[at].key) else { return nil }
            if let found = ended(tokens, from: at) {
                let host = (words + found.text).lowercased()
                let isCertain = i > start || domain > start + 2 || start == 0 || hosts.contains(String(host.prefix { $0 != "." }))
                guard isCertain || isAddressed(tokens, start) else { return nil }
                return (name + "@" + host, found.last)
            }
            guard tokens[at].after.isEmpty, isPart(tokens[at].word) else { return nil }
            words += tokens[at].word
        }
        return nil
    }

    /// "The video at example dot com" is on that site, but "write to Sam at example dot com" gives an address.
    private static func isAddressed(_ tokens: [Token], _ start: Int) -> Bool {
        if mailboxes.contains(tokens[start].key) { return true }
        let last = tokens[start - 1].key
        return leading.contains(last) || !small.contains(last) && tokens[..<start].suffix(4).contains { writing.contains($0.key) }
    }

    private static func site(_ tokens: [Token], from i: Int, isEverydayWord: (String) -> Bool) -> Found? {
        guard !small.contains(tokens[i].key), i + 2 < tokens.count, tokens[i + 1].key == "dot", let found = ended(tokens, from: i), found.last > i else { return nil }
        if found.last + 1 < tokens.count, eras.contains(tokens[found.last + 1].key) { return nil }
        guard siteEndings.contains(tokens[found.last].key) || tokens[i].word.contains("@") || !isEverydayWord(tokens[i].key) else { return nil }
        return found
    }

    /// Reads "example dot co dot uk", or a name that is already written with its ending.
    private static func ended(_ tokens: [Token], from start: Int) -> Found? {
        guard isPart(tokens[start].word) else { return nil }
        var text = tokens[start].word
        var found: Found? = isEnding(text.split(separator: ".").dropFirst().last.map(String.init), at: start, in: tokens) ? (text, start) : nil
        var i = start
        while tokens[i].after.isEmpty, i + 2 < tokens.count, tokens[i + 1].key == "dot", tokens[i + 1].text == tokens[i + 1].word, tokens[i + 2].before.isEmpty,
            isPart(tokens[i + 2].word)
        {
            text += "." + tokens[i + 2].word
            i += 2
            if isEnding(tokens[i].word, at: i, in: tokens) { found = (text, i) }
        }
        return found
    }

    private static func isEnding(_ word: String?, at i: Int, in tokens: [Token]) -> Bool {
        guard let key = word?.lowercased() else { return false }
        if siteEndings.contains(key) || otherEndings.contains(key) { return true }
        return wordEndings.contains(key) && (i + 1 == tokens.count || !tokens[i].after.isEmpty || afterAddress.contains(tokens[i + 1].key))
    }

    private static func isPart(_ word: String) -> Bool {
        !word.isEmpty && word.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || ".-_@".contains($0)) }
    }
}
