import Foundation
import MurmurCore

/// Sends text to be tidied. Nothing is cached or kept on disk.
public enum Web {
    private static let session: URLSession = {
        let settings = URLSessionConfiguration.ephemeral
        settings.httpShouldSetCookies = false
        settings.urlCache = nil
        return URLSession(configuration: settings, delegate: StayPut(), delegateQueue: nil)
    }()

    public static let send: Tidy.Send = { ask in
        var request = URLRequest(url: URL(string: "https://\(ask.maker.host)\(ask.path)")!)
        request.httpMethod = ask.body == nil ? "GET" : "POST"
        request.httpBody = ask.body
        for (name, value) in ask.maker.headers(key: ask.key) { request.setValue(value, forHTTPHeaderField: name) }
        return try await withThrowingTaskGroup(of: (Int, Data).self) { [request] group in
            group.addTask {
                let (reply, answer) = try await session.data(for: request)
                return ((answer as? HTTPURLResponse)?.statusCode ?? 0, reply)
            }
            group.addTask {
                try await Task.sleep(for: .seconds(ask.seconds))
                throw URLError(.timedOut)
            }
            defer { group.cancelAll() }
            return try await group.next()!
        }
    }

    /// The key must never follow a redirect to another address.
    private final class StayPut: NSObject, URLSessionTaskDelegate {
        func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest) async -> URLRequest? { nil }
    }
}
