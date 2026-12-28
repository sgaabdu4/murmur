import CWindows
import Foundation
import MurmurCore

@main
enum Main {
    static func has(_ word: String) -> Bool { CommandLine.arguments.contains(word) }

    static func value(after word: String) -> String? {
        CommandLine.arguments.firstIndex(of: word).flatMap { $0 + 1 < CommandLine.arguments.count ? CommandLine.arguments[$0 + 1] : nil }
    }

    /// Only release builds carry these files, so a build from source never replaces itself.
    static let version = line("version.txt")
    static let updateKey = line("update-key.txt")

    private static func line(_ name: String) -> String? {
        (try? String(contentsOf: URL(filePath: Folder.app + "\\" + name), encoding: .utf8))?.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func main() {
        if let folder = value(after: "--read") {
            Task { await read(folder, to: value(after: "--write") ?? "heard.json"); exit(0) }
            dispatchMain()
        }
        if has("--forget-keys") { return Maker.allCases.forEach { mw_secret_remove($0.name) } }
        guard mw_only_copy() else { return }
        Task { @Screen in App.shared.start() }
        Screen.run()
    }

    /// Writes down a folder of sound files, to compare one computer with another. "--small" is a folder for the sound as it would be sent.
    private static func read(_ folder: String, to file: String) async {
        do {
            if !Transcriber.isDownloaded { try await Transcriber.download { _ in } }
            let transcriber = Transcriber()
            let book = WordBook(words: (value(after: "--words") ?? "").split(separator: ",").map(String.init))
            var all: [String: [String]] = [:]
            for sound in try FileManager.default.contentsOfDirectory(at: URL(filePath: folder), includingPropertiesForKeys: nil) where sound.pathExtension == "wav" {
                let samples = try Diary.read(sound)
                let from = ContinuousClock.now
                let hearing = Hearing { .kept }
                let heard = try await transcriber.transcribe(samples, words: book.words, whenUnsure: hearing.start)
                let took = ContinuousClock.now - from
                if let folder = value(after: "--small"), let small = Squeeze.pack(samples) {
                    try small.data.write(to: URL(filePath: folder + "\\" + sound.deletingPathExtension().lastPathComponent + ".mp3"))
                }
                all[sound.lastPathComponent] = [heard, Cleaner.clean(heard, book: book, isEverydayWord: { mw_is_everyday($0) }), "\(took)", await hearing.outcome() == nil ? "sure" : "unsure"]
            }
            let writer = JSONEncoder()
            writer.outputFormatting = [.prettyPrinted, .sortedKeys]
            try writer.encode(all).write(to: URL(filePath: file))
        } catch {
            try? "\((error as? Problem)?.text ?? "\(error)")".write(toFile: file, atomically: true, encoding: .utf8)
            exit(1)
        }
    }
}
