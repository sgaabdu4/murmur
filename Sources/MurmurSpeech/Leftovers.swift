import Foundation

/// Removes models that older versions downloaded and Murmur no longer uses.
public enum Leftovers {
    public static func delete(from models: URL = .applicationSupportDirectory.appending(path: "FluidAudio/Models")) throws {
        let files = FileManager.default
        let big = models.appending(path: "cohere-transcribe-2.0")
        if files.fileExists(atPath: big.appending(path: "finished").path) { try files.removeItem(at: big) }
        // Other apps can keep models in the same folder, and one of them may still use the name checker.
        let checker = "parakeet-ctc-110m-coreml", ours: Set = [checker, "cohere-transcribe-2.0-nano", "cohere-transcribe-2.0", "parakeet-tdt-0.6b-v2", "parakeet-tdt-0.6b-v2-coreml", ".DS_Store"]
        let kept = Set(try files.contentsOfDirectory(atPath: models.path))
        if kept.contains(checker), kept.contains("cohere-transcribe-2.0-nano"), kept.isSubset(of: ours) { try files.removeItem(at: models.appending(path: checker)) }
    }
}
