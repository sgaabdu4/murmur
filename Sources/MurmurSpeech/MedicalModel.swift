import FluidAudio
import Foundation

/// The full-size speech model, which knows more medical words than the everyday one.
public enum MedicalModel {
    public static let megabytes = 4_300
    static let revision = "3f6bb6d6f043ce1b3f642a1e879f3aea01ece01c"

    static let folder = URL.applicationSupportDirectory.appending(path: "FluidAudio/Models/cohere-transcribe-2.0")
    static var parts: URL { folder.appending(path: "f16") }

    public enum Problem: LocalizedError {
        case notEnoughSpace

        public var errorDescription: String? {
            "There is not enough space. Medical needs 10 GB free while it is set up."
        }
    }

    private static var finished: URL { folder.appending(path: "finished") }
    public static var isDownloaded: Bool { FileManager.default.fileExists(atPath: finished.path) }

    public static var hasFiles: Bool { FileManager.default.fileExists(atPath: folder.path) }

    public static func delete() throws {
        guard hasFiles else { return }
        try FileManager.default.removeItem(at: folder)
    }

    public static func download(progress: @escaping @Sendable (Double) -> Void) async throws {
        guard !isDownloaded else { return }
        Models.lock
        let files = FileManager.default
        let isNew = !files.fileExists(atPath: folder.path)
        try files.createDirectory(at: folder, withIntermediateDirectories: true)
        let free = try folder.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]).volumeAvailableCapacityForImportantUsage
        if isNew, let free, free < 10_000_000_000 {
            try files.removeItem(at: folder)
            throw Problem.notEnoughSpace
        }
        // The library counts a finished download as half of the work.
        try await ModelHub.download(.cohereTranscribe2Coreml, to: folder.deletingLastPathComponent()) { progress(min(1, $0.fractionCompleted * 2)) }
        try Task.checkCancellation()
        try Data().write(to: finished)
        progress(1)
    }
}
