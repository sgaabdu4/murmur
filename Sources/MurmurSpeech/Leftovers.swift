import Foundation

/// Version 1.1.11 and 1.1.12 could download a bigger model. It is no longer used and takes 4.3 GB.
public enum Leftovers {
    public static func delete(from models: URL = .applicationSupportDirectory.appending(path: "FluidAudio/Models")) throws {
        let folder = models.appending(path: "cohere-transcribe-2.0")
        guard FileManager.default.fileExists(atPath: folder.appending(path: "finished").path) else { return }
        try FileManager.default.removeItem(at: folder)
    }
}
