import CWindows
import Foundation
import MurmurCore

actor Transcriber {
    private struct Open: @unchecked Sendable { var speech: UnsafeMutableRawPointer }
    private struct Result: Written {
        var text: String
        var words: [ClosedRange<Double>]
    }

    private static let name = "cohere-transcribe-2.0-nano-Q6_K.gguf"
    private static let address = "https://github.com/sgaabdu4/murmur/releases/download/models-1/" + name
    private static let fingerprint = "367ab6e7dabc0e9c439281fa65565fc47a81080bb8c7cbaafd754d6e8fd2ffaf"
    private static let file = Folder.data + "\\" + name
    private static let threads = Int32(min(4, max(2, ProcessInfo.processInfo.activeProcessorCount / 2)))

    private var open: Open?
    private var idle: Task<Void, Never>?

    static var isDownloaded: Bool { FileManager.default.fileExists(atPath: file) }

    /// A model that will not open is downloaded again only if the file is no longer the published one.
    static func discardIfDamaged() async -> Bool {
        await Task.detached {
            guard taken(mw_file_sha256(file)) != fingerprint else { return false }
            return (try? FileManager.default.removeItem(atPath: file)) != nil
        }.value
    }

    static func download(progress: @escaping @Sendable (Double) -> Void) async throws {
        try await Task.detached {
            final class Told: Sendable {
                let tell: @Sendable (Double) -> Void
                init(_ tell: @escaping @Sendable (Double) -> Void) { self.tell = tell }
            }
            let told = Told(progress)
            var problem: UnsafeMutablePointer<CChar>?
            let done = withExtendedLifetime(told) {
                mw_download(address, file, fingerprint, { context, part in
                    Unmanaged<Told>.fromOpaque(context!).takeUnretainedValue().tell(part)
                }, Unmanaged.passUnretained(told).toOpaque(), &problem)
            }
            if !done { throw Problem(text: taken(problem) ?? "The speech model could not be downloaded.") }
        }.value
    }

    func load() throws {
        _ = try ready()
        sleepLater()
    }

    func transcribe(_ samples: [Float], words: [String] = []) async throws -> Heard {
        let speech = try ready()
        defer { sleepLater() }
        var steps: [Step] = []
        let answer = try await Listening(quietAround: 0.1, ignoresNoise: true).hear(samples, write: {
            let (result, more) = try Self.write($0, words.joined(separator: "\n"), speech)
            steps += more
            return result
        })
        return answer?.heard(steps, length: Double(samples.count) / Double(Sound.rate)) ?? Heard(text: "")
    }

    private func ready() throws -> Open {
        idle?.cancel()
        if let open { return open }
        var problem: UnsafeMutablePointer<CChar>?
        guard let speech = mw_speech_open(Folder.app, Self.file, Self.threads, &problem) else {
            throw Problem(text: taken(problem) ?? "The speech model could not be opened.")
        }
        let made = Open(speech: speech)
        open = made
        return made
    }

    private static func write(_ samples: [Float], _ words: String, _ open: Open) throws -> (Result, [Step]) {
        var heard = MwHeard()
        var problem: UnsafeMutablePointer<CChar>?
        guard mw_speech_run(open.speech, samples, Int32(samples.count), words, &heard, &problem) else {
            throw Problem(text: taken(problem) ?? "The speech model stopped.")
        }
        defer { mw_heard_free(&heard) }
        let words = UnsafeBufferPointer(start: heard.words, count: Int(heard.count)).map { $0.from...$0.to }
        return (Result(text: String(cString: heard.text), words: words), Step.read(String(cString: heard.picks)))
    }

    private func sleepLater() {
        idle?.cancel()
        idle = Task {
            try? await Task.sleep(for: .seconds(120))
            if !Task.isCancelled { self.unload() }
        }
    }

    private func unload() {
        if let open { mw_speech_close(open.speech) }
        open = nil
    }
}
