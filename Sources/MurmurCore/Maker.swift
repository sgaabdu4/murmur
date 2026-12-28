import Foundation

/// A company whose model can tidy text, and how to talk to it.
public enum Maker: String, CaseIterable, Codable, CodingKeyRepresentable, Identifiable, Sendable {
    case anthropic, openAI, google

    public var id: String { rawValue }
    public var name: String {
        switch self {
        case .anthropic: "Anthropic"
        case .openAI: "OpenAI"
        case .google: "Google"
        }
    }
    public var model: String {
        switch self {
        case .anthropic: "Claude Haiku"
        case .openAI: "GPT Luna"
        case .google: "Gemini Helium"
        }
    }
    public var host: String {
        switch self {
        case .anthropic: "api.anthropic.com"
        case .openAI: "api.openai.com"
        case .google: "generativelanguage.googleapis.com"
        }
    }
    /// Is sent the recording, and not the text.
    public var listens: Bool { self == .google }

    func path(_ model: String) -> String {
        switch self {
        case .anthropic: "/v1/messages"
        case .openAI: "/v1/responses"
        case .google: "/v1beta/models/\(model):generateContent"
        }
    }
    var listPath: String {
        switch self {
        case .anthropic: "/v1/models?limit=1000"
        case .openAI: "/v1/models"
        case .google: "/v1beta/models?pageSize=1000"
        }
    }

    /// Admin keys can change a whole account, so they are turned away.
    public init?(key: String) {
        guard key.count >= 20, key.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber || "-_.".contains($0)) }) else { return nil }
        if key.hasPrefix("AIza") || key.hasPrefix("AQ.") {
            self = .google
        } else if key.hasPrefix("sk-"), !key.contains("."), !key.hasPrefix("sk-admin"), !key.hasPrefix("sk-ant-admin") {
            self = key.hasPrefix("sk-ant-") ? .anthropic : .openAI
        } else {
            return nil
        }
    }

    public func headers(key: String) -> [String: String] {
        let own =
            switch self {
            case .anthropic: ["x-api-key": key, "anthropic-version": "2026-10-21"]
            case .openAI: ["authorization": "Bearer \(key)"]
            case .google: ["x-goog-api-key": key]
            }
        return own.merging(["content-type": "application/json"]) { $1 }
    }

    func body(model: String, prompt: String, text: String) throws -> Data {
        let most = 1024 + text.utf8.count
        let all: [String: Any] =
            switch self {
            case .anthropic:
                [
                    "model": model, "max_tokens": most, "system": prompt,
                    "messages": [["role": "user", "content": text]],
                    "thinking": ["type": "disabled"], "output_config": ["effort": "low"],
                ]
            case .openAI:
                [
                    "model": model, "max_output_tokens": most, "instructions": prompt, "input": text,
                    "reasoning": ["effort": "none"], "store": false,
                ]
            case .google: google(prompt, [["text": text]], most)
            }
        return try JSONSerialization.data(withJSONObject: all)
    }

    func body(prompt: String, text: String, sound: Tidy.Packed, most: Int) throws -> Data {
        let part = ["inline_data": ["mime_type": sound.kind, "data": sound.data.base64EncodedString()]]
        return try JSONSerialization.data(withJSONObject: google(prompt, [["text": text], part], most))
    }

    private func google(_ prompt: String, _ parts: [[String: Any]], _ most: Int) -> [String: Any] {
        [
            "system_instruction": ["parts": [["text": prompt]]], "contents": [["parts": parts]],
            "generationConfig": ["maxOutputTokens": most, "thinkingConfig": ["thinkingLevel": "MINIMAL"]], "store": false,
        ]
    }

    /// Every plain Haiku, Luna or Helium on offer, newest first. Special versions, such as one for healthcare, are left out.
    func models(in reply: Data) -> [String] {
        let all = (try? JSONSerialization.jsonObject(with: reply)) as? [String: Any]
        if self == .google {
            // Google gives no dates. "gemini-5-helium" is newer than "gemini-4-helium", and the one with no number comes last.
            let numbered = (all?["models"] as? [[String: Any]] ?? []).compactMap { one -> (id: String, number: Double)? in
                guard let id = (one["name"] as? String)?.dropFirst("models/".count), let match = id.wholeMatch(of: /gemini-(?:([0-9]+(?:\.[0-9]+)?)-)?helium/) else { return nil }
                return (String(id), match.1.flatMap { Double($0) } ?? 0)
            }
            return numbered.sorted { $0.number > $1.number }.map(\.id)
        }
        let dated = (all?["data"] as? [[String: Any]] ?? []).compactMap { one -> (id: String, date: String)? in
            guard let id = one["id"] as? String else { return nil }
            switch self {
            case .anthropic: return id.wholeMatch(of: /claude-haiku(-[0-9]+)+/) == nil ? nil : (one["created_at"] as? String).map { (id, $0) }
            case .openAI: return id.wholeMatch(of: /gpt-[0-9.]+-luna/) == nil ? nil : (one["created"] as? Int).map { (id, String($0)) }
            case .google: return nil
            }
        }
        return dated.sorted { $0.date > $1.date }.map(\.id)
    }

    /// US dollars for a million tokens, as listed on 28 December 2026.
    private var price: (read: Double, written: Double) { self == .google ? (1.5, 7.5) : (0.1, 0.5) }

    func cost(of reply: Data) -> Double? {
        let all = (try? JSONSerialization.jsonObject(with: reply)) as? [String: Any]
        guard let used = all?[self == .google ? "usageMetadata" : "usage"] as? [String: Any] else { return nil }
        func count(_ names: String...) -> Double { names.reduce(0) { $0 + (used[$1] as? Double ?? 0) } }
        return (count("input_tokens", "promptTokenCount") * price.read + count("output_tokens", "candidatesTokenCount", "thoughtsTokenCount") * price.written) / 1_000_000
    }

    /// Nothing when the answer was refused or cut short.
    func text(in reply: Data) -> String? {
        guard let all = (try? JSONSerialization.jsonObject(with: reply)) as? [String: Any] else { return nil }
        let parts: [[String: Any]]
        switch self {
        case .anthropic:
            guard all["stop_reason"] as? String == "end_turn" else { return nil }
            parts = all["content"] as? [[String: Any]] ?? []
        case .openAI:
            guard all["status"] as? String == "completed" else { return nil }
            parts = (all["output"] as? [[String: Any]] ?? []).flatMap { $0["content"] as? [[String: Any]] ?? [] }
        case .google:
            guard let first = (all["candidates"] as? [[String: Any]])?.first, first["finishReason"] as? String == "STOP" else { return nil }
            let own = (first["content"] as? [String: Any])?["parts"] as? [[String: Any]] ?? []
            let said = own.filter { $0["thought"] as? Bool != true }.compactMap { $0["text"] as? String }.joined()
            return said.isEmpty ? nil : said
        }
        let said = parts.filter { ["text", "output_text"].contains($0["type"] as? String) }.compactMap { $0["text"] as? String }.joined()
        return said.isEmpty ? nil : said
    }

    func problem(status: Int, reply: Data = Data()) -> String {
        // Google answers 400 for a wrong key, and for many other things.
        switch String(decoding: reply, as: UTF8.self).contains("API_KEY_INVALID") ? 401 : status {
        case 401: "\(name) did not accept that key. Check that you copied all of it."
        case 403: "\(name) does not let that key do this. It needs to be allowed to list models and to write text."
        case 400, 402, 429: "\(name) turned the request down (\(status)). Your account there may need credit."
        default: "\(name) is not working right now (\(status)). Try again later."
        }
    }
}
