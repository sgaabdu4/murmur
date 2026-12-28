import CWindows
import Foundation
import MurmurCore

final class Recorder: @unchecked Sendable {
    private let lock = NSLock()
    private let queue = DispatchQueue(label: "murmur.recorder", qos: .userInteractive)
    private var samples: [Float] = []
    private var chunk: [Float] = []
    private var microphone: UnsafeMutableRawPointer?
    private let heard: @Sendable (Float) -> Void
    private let pretend: String?

    init(pretend: String?, heard: @escaping @Sendable (Float) -> Void) {
        self.pretend = pretend
        self.heard = heard
    }

    func start(microphone id: String) async -> Bool {
        await withCheckedContinuation { done in
            queue.async {
                self.lock.withLock { self.samples = []; self.chunk = [] }
                if let file = self.pretend {
                    self.add((try? Diary.read(URL(filePath: file))) ?? [])
                    return done.resume(returning: true)
                }
                self.microphone = mw_microphone_start(id, { context, samples, count in
                    Unmanaged<Recorder>.fromOpaque(context!).takeUnretainedValue().add(Array(UnsafeBufferPointer(start: samples, count: Int(count))))
                }, Unmanaged.passUnretained(self).toOpaque())
                done.resume(returning: self.microphone != nil)
            }
        }
    }

    var count: Int { lock.withLock { samples.count } }
    var recent: [Float] { lock.withLock { Array(samples.suffix(TailWatcher.looksBack)) } }

    func stop() async -> [Float] {
        await withCheckedContinuation { done in
            queue.async {
                if let microphone = self.microphone { mw_microphone_stop(microphone) }
                self.microphone = nil
                done.resume(returning: self.lock.withLock { self.samples })
            }
        }
    }

    private func add(_ new: [Float]) {
        var levels: [Float] = []
        lock.withLock {
            samples += new
            chunk += new
            while chunk.count >= 512 {
                levels.append(Sound.loudness(chunk.prefix(512)))
                chunk.removeFirst(512)
            }
        }
        levels.suffix(14).forEach(heard)
    }
}
