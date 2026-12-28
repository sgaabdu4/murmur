import CWindows
import Dispatch
import Foundation
import MurmurCore

/// Sends text to be tidied, away from the windows, and stops waiting on time even when Windows does not.
enum Web {
    static let send: Tidy.Send = { ask in
        let headers = ask.maker.headers(key: ask.key).map { "\($0): \($1)" }.joined(separator: "\r\n")
        let answer = Answer()
        return try await withCheckedThrowingContinuation { waiting in
            DispatchQueue.global().asyncAfter(deadline: .now() + ask.seconds) {
                answer.give(.failure(Problem(text: "Too slow")), to: waiting)
            }
            DispatchQueue.global().async {
                var reply: UnsafeMutablePointer<CChar>?
                let status = mw_ask(ask.maker.host, ask.path, headers, ask.body.map { String(decoding: $0, as: UTF8.self) }, ask.seconds, &reply)
                let said = Data((taken(reply) ?? "").utf8)
                answer.give(status == 0 ? .failure(Problem(text: "No answer")) : .success((Int(status), said)), to: waiting)
            }
        }
    }

    private final class Answer: @unchecked Sendable {
        private let lock = NSLock()
        private var isGiven = false

        func give(_ result: sending Result<(status: Int, reply: Data), any Error>, to waiting: CheckedContinuation<(status: Int, reply: Data), any Error>) {
            let isFirst = lock.withLock {
                defer { isGiven = true }
                return !isGiven
            }
            if isFirst { waiting.resume(with: result) }
        }
    }
}
