import CryptoKit
import Foundation

/// Fetches the speech model from Murmur's own release on GitHub, and uses it only if it is exactly the published copy.
enum ModelDownload {
    static let address = URL(string: "https://github.com/sgaabdu4/murmur/releases/download/models-1/cohere-transcribe-2.0-nano-mac.zip")!
    static let fingerprint = "196fb5bbc49b8528e66e6a29c034baa643912e5c9c0a20009dd85acc0cbe17a7"

    enum Problem: LocalizedError {
        case unreachable(Int), damaged, unpacking

        var errorDescription: String? {
            switch self {
            case .unreachable(let status): "Could not download the speech model from github.com (\(status)). Check your internet, then try again."
            case .damaged: "The speech model download was damaged. Please try again."
            case .unpacking: "The speech model could not be unpacked. Please try again."
            }
        }
    }

    static func fetch(into folder: URL, progress: (@Sendable (Double) -> Void)?) async throws {
        let (zip, response) = try await Watcher.download(address, progress: progress)
        defer { try? FileManager.default.removeItem(at: zip) }
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard status == 200 else { throw Problem.unreachable(status) }
        guard try sha256(of: zip) == fingerprint else { throw Problem.damaged }
        let unpacked = FileManager.default.temporaryDirectory.appending(path: "murmur-model-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: unpacked) }
        let ditto = Process()
        ditto.executableURL = URL(filePath: "/usr/bin/ditto")
        ditto.arguments = ["-x", "-k", zip.path, unpacked.path]
        try ditto.run()
        ditto.waitUntilExit()
        guard ditto.terminationStatus == 0 else { throw Problem.unpacking }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for item in try FileManager.default.contentsOfDirectory(atPath: unpacked.path) {
            let target = folder.appending(path: item)
            try? FileManager.default.removeItem(at: target)
            try FileManager.default.moveItem(at: unpacked.appending(path: item), to: target)
        }
        progress?(1)
    }

    static func sha256(of file: URL) throws -> String {
        let handle = try FileHandle(forReadingFrom: file)
        defer { try? handle.close() }
        var hash = SHA256()
        while let chunk = try handle.read(upToCount: 1 << 20), !chunk.isEmpty { hash.update(data: chunk) }
        return hash.finalize().map { String(format: "%02x", $0) }.joined()
    }

    /// A session of its own, because progress only reaches the session's delegate.
    private final class Watcher: NSObject, URLSessionDownloadDelegate, @unchecked Sendable {
        private let progress: (@Sendable (Double) -> Void)?
        private let lock = NSLock()
        private var done: CheckedContinuation<(URL, URLResponse), Error>?
        private var file: URL?

        private init(_ progress: (@Sendable (Double) -> Void)?) { self.progress = progress }

        static func download(_ address: URL, progress: (@Sendable (Double) -> Void)?) async throws -> (URL, URLResponse) {
            let watcher = Watcher(progress)
            let session = URLSession(configuration: .ephemeral, delegate: watcher, delegateQueue: nil)
            defer { session.finishTasksAndInvalidate() }
            let task = session.downloadTask(with: address)
            return try await withTaskCancellationHandler {
                try await withCheckedThrowingContinuation { continuation in
                    watcher.lock.withLock { watcher.done = continuation }
                    task.resume()
                }
            } onCancel: {
                task.cancel()
            }
        }

        func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData _: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
            guard totalBytesExpectedToWrite > 0 else { return }
            // Checking and unpacking take the last moment.
            progress?(0.97 * Double(totalBytesWritten) / Double(totalBytesExpectedToWrite))
        }

        func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
            // The file is gone once this returns, so it is moved somewhere that lasts.
            let kept = FileManager.default.temporaryDirectory.appending(path: "murmur-model-\(UUID().uuidString).zip")
            let moved = (try? FileManager.default.moveItem(at: location, to: kept)) != nil
            lock.withLock { file = moved ? kept : nil }
        }

        func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
            let (continuation, file) = lock.withLock { () -> (CheckedContinuation<(URL, URLResponse), Error>?, URL?) in
                defer { done = nil }
                return (done, self.file)
            }
            if let error { return continuation?.resume(throwing: error) ?? () }
            guard let file, let response = task.response else { return continuation?.resume(throwing: Problem.unreachable(0)) ?? () }
            continuation?.resume(returning: (file, response))
        }
    }
}
