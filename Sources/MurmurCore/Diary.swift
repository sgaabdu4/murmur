import AVFoundation

/// The last day of dictations, so a mistake can be replayed later.
public actor Diary {
    public struct Entry: Codable, Equatable, Sendable {
        public var when: Date
        public var heard: String
        public var wrote: String
        public var fixes: [Change] = []
    }

    public static let keepFor: TimeInterval = 24 * 60 * 60
    private let folder: URL

    public init(folder: URL) { self.folder = folder }

    public static func id(for date: Date) -> Int { Int(date.timeIntervalSince1970 * 1000) }

    public func save(_ samples: [Float], heard: String, wrote: String, id: Int) throws {
        try? deleteOld()
        guard !samples.isEmpty else { return }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        var place = folder
        var noBackup = URLResourceValues()
        noBackup.isExcludedFromBackup = true
        try place.setResourceValues(noBackup)
        try Self.write(samples, to: sound(id))
        try write(Entry(when: Date(timeIntervalSince1970: Double(id) / 1000), heard: heard, wrote: wrote), id)
    }

    public func add(fixes: [Change], to id: Int) throws {
        guard !fixes.isEmpty, var entry = entry(id) else { return }
        entry.fixes = fixes
        try write(entry, id)
    }

    public func entry(_ id: Int) -> Entry? {
        (try? Data(contentsOf: note(id))).flatMap { try? JSONDecoder().decode(Entry.self, from: $0) }
    }

    public func ids() -> [Int] {
        Set(files().map(\.id)).sorted()
    }

    public func sound(_ id: Int) -> URL { folder.appending(path: "\(id).wav") }

    public func deleteOld(now: Date = Date()) throws {
        let oldest = Self.id(for: now.addingTimeInterval(-Self.keepFor))
        for file in files() where file.id <= oldest { try FileManager.default.removeItem(at: file.url) }
    }

    public func deleteAll() throws {
        for file in files() { try FileManager.default.removeItem(at: file.url) }
    }

    private func files() -> [(id: Int, url: URL)] {
        let all = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        return all.compactMap { url in
            guard ["wav", "json"].contains(url.pathExtension), let id = Int(url.deletingPathExtension().lastPathComponent) else { return nil }
            return (id, url)
        }
    }

    private func note(_ id: Int) -> URL { folder.appending(path: "\(id).json") }

    private func write(_ entry: Entry, _ id: Int) throws {
        try JSONEncoder().encode(entry).write(to: note(id), options: .atomic)
    }

    public static func write(_ samples: [Float], to file: URL) throws {
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: Double(Sound.rate), channels: 1, interleaved: false)!
        guard !samples.isEmpty, let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count)) else {
            throw CocoaError(.fileWriteUnknown)
        }
        buffer.frameLength = buffer.frameCapacity
        samples.withUnsafeBufferPointer { buffer.floatChannelData![0].update(from: $0.baseAddress!, count: samples.count) }
        try AVAudioFile(forWriting: file, settings: format.settings).write(from: buffer)
    }

    public static func read(_ file: URL) throws -> [Float] {
        let file = try AVAudioFile(forReading: file, commonFormat: .pcmFormatFloat32, interleaved: false)
        precondition(file.fileFormat.sampleRate == Double(Sound.rate) && file.fileFormat.channelCount == 1, "need 16 kHz mono")
        let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 65_536)!
        var samples: [Float] = []
        // One read can stop short of the end of the file.
        while file.framePosition < file.length {
            try file.read(into: buffer)
            guard buffer.frameLength > 0 else { break }
            samples += UnsafeBufferPointer(start: buffer.floatChannelData![0], count: Int(buffer.frameLength))
        }
        return samples
    }
}
