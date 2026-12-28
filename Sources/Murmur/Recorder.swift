import AVFoundation
import MurmurCore

nonisolated final class Recorder: NSObject, AVCaptureAudioDataOutputSampleBufferDelegate, @unchecked Sendable {
    private let queue = DispatchQueue(label: "murmur.recorder", qos: .userInteractive)
    private var session: AVCaptureSession?
    private var ready: (microphone: String, session: AVCaptureSession)?
    private var samples: [Float] = []
    private let heard: @Sendable (Float) -> Void

    init(heard: @escaping @Sendable (Float) -> Void) { self.heard = heard }

    enum Problem: Error { case noMicrophone }

    func start(microphone: String) async throws {
        try await withCheckedThrowingContinuation { (done: CheckedContinuation<Void, Error>) in
            queue.async {
                do {
                    try self.open(microphone: microphone)
                    done.resume()
                } catch {
                    done.resume(throwing: error)
                }
            }
        }
    }

    /// Sets the microphone up without turning it on, so the first word isn't lost to setup time.
    func prepare(microphone: String) {
        queue.async {
            guard self.session == nil else { return }
            self.ready = try? self.build(microphone: microphone)
        }
    }

    private static func device(_ microphone: String) -> AVCaptureDevice? {
        AVCaptureDevice(uniqueID: microphone) ?? AVCaptureDevice.default(for: .audio)
    }

    private func open(microphone: String) throws {
        session?.stopRunning()
        samples = []
        let isSame = ready != nil && ready?.microphone == Self.device(microphone)?.uniqueID
        let session = isSame ? ready!.session : try build(microphone: microphone).session
        ready = nil
        session.startRunning()
        guard session.isRunning else { throw Problem.noMicrophone }
        self.session = session
    }

    private func build(microphone: String) throws -> (microphone: String, session: AVCaptureSession) {
        guard let device = Self.device(microphone) else { throw Problem.noMicrophone }
        let session = AVCaptureSession()
        let input = try AVCaptureDeviceInput(device: device)
        let output = AVCaptureAudioDataOutput()
        output.audioSettings = [
            AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: Sound.rate, AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 32, AVLinearPCMIsFloatKey: true, AVLinearPCMIsNonInterleaved: false,
        ]
        output.setSampleBufferDelegate(self, queue: queue)
        guard session.canAddInput(input), session.canAddOutput(output) else { throw Problem.noMicrophone }
        session.addInput(input)
        session.addOutput(output)
        return (device.uniqueID, session)
    }

    func count() async -> Int {
        await withCheckedContinuation { done in queue.async { done.resume(returning: self.samples.count) } }
    }

    func recent() async -> [Float] {
        await withCheckedContinuation { done in queue.async { done.resume(returning: Array(self.samples.suffix(TailWatcher.looksBack))) } }
    }

    func stop() async -> [Float] {
        await withCheckedContinuation { done in
            queue.async {
                self.session?.stopRunning()
                self.session = nil
                done.resume(returning: self.samples)
                self.samples = []
            }
        }
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput buffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let block = CMSampleBufferGetDataBuffer(buffer) else { return }
        let bytes = CMBlockBufferGetDataLength(block)
        var chunk = [Float](repeating: 0, count: bytes / MemoryLayout<Float>.size)
        let status = chunk.withUnsafeMutableBytes {
            CMBlockBufferCopyDataBytes(block, atOffset: 0, dataLength: $0.count, destination: $0.baseAddress!)
        }
        guard status == noErr else { return }
        samples += chunk
        heard(Sound.loudness(chunk))
    }
}
