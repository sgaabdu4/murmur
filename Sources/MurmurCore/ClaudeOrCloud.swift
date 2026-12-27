import Foundation

enum ClaudeOrCloud {
    private static let heardAsClaude: Set<String> = ["cloud", "clawed", "clod", "claud", "klaud", "clode", "clot"]
    private static let spelledLikeClaude: Set<String> = ["claud", "klaud", "clode"]
    private static let bothHave: Set<String> = ["account", "session", "sessions", "agent", "agents"]
    private static let claudeNext: Set<String> = [
        "code", "opus", "sonnet", "haiku", "fable", "desktop", "artifact", "artifacts", "skill", "skills", "md",
        "max", "chat", "ai", "subagent", "subagents", "cli", "project", "projects",
        "subscription", "subscriptions", "reset", "resets", "limit", "limits",
    ]
    private static let cloudNext: Set<String> = [
        "storage", "run", "function", "functions", "computing", "provider", "providers", "server", "servers",
        "hosting", "hosted", "service", "services", "based", "native", "infrastructure", "sync", "backup",
        "backups", "platform", "platforms", "console", "deployment", "deployments", "cost", "costs", "bill",
        "database", "databases", "region", "regions", "cover", "formation", "front", "build", "builds", "sql",
        "security", "architecture", "engineer", "engineers", "migration", "vendor", "vendors", "account",
        "environment", "environments", "software", "network", "drive", "spend", "session", "sessions", "agent",
        "agents", "kitchen", "gaming", "save", "saves",
    ]
    private static let cloudBefore: Set<String> = [
        "google", "private", "public", "hybrid", "multi", "oracle", "ibm", "alibaba", "every", "each", "dark",
        "white", "grey", "gray", "black", "rain", "storm", "big", "single", "one", "adobe", "salesforce", "word",
        "this", "that", "another", "any", "no", "tag", "point",
    ]
    private static let articles: Set<String> = ["the", "a", "our", "their", "its", "your", "my", "some"]
    private static let places: Set<String> = ["to", "in", "on", "into", "onto", "from"]
    private static let claudeBefore: Set<String> = [
        "ask", "asked", "asking", "tell", "told", "hey", "hi", "hello", "thanks", "let", "use", "using", "used",
        "with", "like", "by", "open", "prompt", "prompting", "anthropic's", "make", "want", "have", "get", "than",
    ]
    private static let claudeVerbs: Set<String> = [
        "is", "was", "can", "could", "will", "would", "should", "has", "had", "does", "did", "doesn't", "didn't",
        "can't", "won't", "isn't", "to", "said", "says", "thinks", "thought", "keeps", "kept", "wrote", "writes",
        "made", "makes", "gave", "gives", "just", "actually", "always", "never", "understands", "knows", "needs",
        "and", "or", "in", "for", "on", "do", "how", "about", "what", "if", "when",
    ]

    private static let sky: Set<String> = ["dark", "grey", "gray", "white", "black", "thick", "thin", "low", "heavy", "fluffy", "clearing", "forming", "gathering"]

    /// The file is called CLAUDE.md, however its name was heard.
    static func nameFiles(_ text: String) -> String {
        text.replacing(/(?i)\b(?:claudes?|clouds?|clause|claws?|clawed|claud|clod)(?:['’]s)?(?:\.| dot )md\b/, with: "CLAUDE.md")
            .replacing(/(?i)\bagents(?:\.| dot )md\b/, with: "AGENTS.md")
    }

    static func fix(_ tokens: inout [Token]) {
        for i in tokens.indices {
            if let joined = tokens[i].word.wholeMatch(of: /(?i)cl(?:au|ou)de?(opus|code|sonnet|haiku)/) {
                tokens[i].word = "Claude " + joined.1.prefix(1).uppercased() + joined.1.dropFirst()
            }
        }
        for i in tokens.indices.dropFirst() where tokens[i].word == "Codes" && tokens[i - 1].word == "Claude" && tokens[i - 1].after.isEmpty {
            tokens[i].word = "Code"
        }
        for i in tokens.indices {
            let previous = i > 0 && !tokens[i - 1].endsClause ? tokens[i - 1].key : nil
            let next = i + 1 < tokens.count && !tokens[i].endsClause ? tokens[i + 1].key : nil
            defer {
                if tokens[i].word == "Claude", tokens[i].after.isEmpty, i + 1 < tokens.count, tokens[i + 1].word == "code" {
                    tokens[i + 1].word = "Code"
                }
            }
            let (base, ending) = splitPossessive(tokens[i].word)
            let key = base.lowercased()
            if spelledLikeClaude.contains(key), let next, bothHave.contains(next) {
                tokens[i].word = "Claude" + ending
            } else if heardAsClaude.contains(key), key != "cloud", key != "clot", let next, cloudNext.contains(next) {
                tokens[i].word = base.first?.isUppercase == true && i == 0 ? "Cloud" : "cloud"
            } else if heardAsClaude.contains(key), meansClaude(key, previous: previous, next: next, afterNext: i + 2 < tokens.count ? tokens[i + 2].key : nil, possessive: !ending.isEmpty) {
                tokens[i].word = "Claude" + ending
            } else if key == "claude", meansCloud(previous: previous, next: next) {
                let named = previous == "google" || (previous == nil && base.first?.isUppercase == true && i == 0)
                tokens[i].word = (named ? "Cloud" : "cloud") + ending
            }
        }
    }

    private static func meansClaude(_ key: String, previous: String?, next: String?, afterNext: String?, possessive: Bool) -> Bool {
        if let previous, cloudBefore.contains(previous) { return false }
        if let next, claudeNext.contains(next) { return true }
        if let next, cloudNext.contains(next) { return false }
        if let previous, articles.contains(previous) { return false }
        if key == "clawed" || key == "clot" { return previous.map(claudeBefore.contains) ?? false }
        if possessive { return true }
        if let previous, claudeBefore.contains(previous) { return true }
        if let previous, places.contains(previous) { return false }
        if let afterNext, sky.contains(afterNext) { return false }
        return next.map(claudeVerbs.contains) ?? false
    }

    private static func meansCloud(previous: String?, next: String?) -> Bool {
        if previous == "google" { return true }
        if let next, ["storage", "computing", "run", "functions", "hosting", "provider", "providers", "infrastructure", "native"].contains(next) {
            return true
        }
        return previous == "the" && (next == nil || ["is", "and", "or", "for", "so", "but", "because", "to"].contains(next!))
    }
}
