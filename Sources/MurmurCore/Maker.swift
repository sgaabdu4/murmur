import Foundation

/// A company whose model can tidy text, and how to talk to it.
public enum Maker: String, CaseIterable, Codable, CodingKeyRepresentable, Identifiable, Sendable {
    case anthropic, openAI

    public var id: String { rawValue }
    public var name: String { self == .anthropic ? "Anthropic" : "OpenAI" }
    public var model: String { self == .anthropic ? "Claude Haiku 5.5" : "GPT-6 Luna" }
    public var host: String { self == .anthropic ? "api.anthropic.com" : "api.openai.com" }
    public var path: String { self == .anthropic ? "/v1/messages" : "/v1/responses" }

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

    func body(prompt: String, text: String) throws -> Data {
        let most = 1024 + text.utf8.count
        let all: [String: Any] =
            switch self {
            case .anthropic:
                [
                    "model": "claude-haiku-5-5", "max_tokens": most, "system": prompt,
                    "messages": [["role": "user", "content": text]],
                    "thinking": ["type": "disabled"], "output_config": ["effort": "low"],
                ]
            case .openAI:
                [
                    "model": "gpt-6-luna", "max_output_tokens": most, "instructions": prompt, "input": text,
                    "reasoning": ["effort": "none"], "store": false,
                ]
            }
        return try JSONSerialization.data(withJSONObject: all)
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
        case 400, 402, 403, 429: "\(name) turned the request down (\(status)). Your account there may need credit."
        default: "\(name) is not working right now (\(status)). Try again later."
        }
    }
}
