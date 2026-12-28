import Foundation

/// A company whose model can tidy text, and how to talk to it.
public enum Maker: String, CaseIterable, Codable, CodingKeyRepresentable, Identifiable, Sendable {
    case anthropic, openAI

    public var id: String { rawValue }
    public var name: String { self == .anthropic ? "Anthropic" : "OpenAI" }
    public var model: String { self == .anthropic ? "Claude Haiku" : "GPT Luna" }
    public var host: String { self == .anthropic ? "api.anthropic.com" : "api.openai.com" }
    public var path: String { self == .anthropic ? "/v1/messages" : "/v1/responses" }
    var listPath: String { self == .anthropic ? "/v1/models?limit=1000" : "/v1/models" }

    /// Admin keys can change a whole account, so they are turned away.
    public init?(key: String) {
        guard key.count >= 20, key.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-" || $0 == "_") }),
            key.hasPrefix("sk-"), !key.hasPrefix("sk-admin"), !key.hasPrefix("sk-ant-admin")
        else { return nil }
        self = key.hasPrefix("sk-ant-") ? .anthropic : .openAI
    }

    public func headers(key: String) -> [String: String] {
        let own = self == .anthropic ? ["x-api-key": key, "anthropic-version": "2026-10-21"] : ["authorization": "Bearer \(key)"]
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
            }
        return try JSONSerialization.data(withJSONObject: all)
    }

    /// Every plain Haiku or Luna on offer, newest first. Special versions, such as one for healthcare, are left out.
    func models(in reply: Data) -> [String] {
        let all = (try? JSONSerialization.jsonObject(with: reply)) as? [String: Any]
        let dated = (all?["data"] as? [[String: Any]] ?? []).compactMap { one -> (id: String, date: String)? in
            guard let id = one["id"] as? String else { return nil }
            switch self {
            case .anthropic: return id.wholeMatch(of: /claude-haiku(-[0-9]+)+/) == nil ? nil : (one["created_at"] as? String).map { (id, $0) }
            case .openAI: return id.wholeMatch(of: /gpt-[0-9.]+-luna/) == nil ? nil : (one["created"] as? Int).map { (id, String($0)) }
            }
        }
        return dated.sorted { $0.date > $1.date }.map(\.id)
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
        }
        let said = parts.filter { ["text", "output_text"].contains($0["type"] as? String) }.compactMap { $0["text"] as? String }.joined()
        return said.isEmpty ? nil : said
    }

    func problem(status: Int) -> String {
        switch status {
        case 401: "\(name) did not accept that key. Check that you copied all of it."
        case 403: "\(name) does not let that key do this. It needs to be allowed to list models and to write text."
        case 400, 402, 429: "\(name) turned the request down (\(status)). Your account there may need credit."
        default: "\(name) is not working right now (\(status)). Try again later."
        }
    }
}
