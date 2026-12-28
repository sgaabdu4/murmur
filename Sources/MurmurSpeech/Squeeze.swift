import AVFoundation
import MurmurCore

/// Makes a recording about 15 times smaller with the encoder built into macOS.
public enum Squeeze {
    public static let pack: Tidy.Pack = { samples in
        let rate = Double(Sound.rate)
        var small = AudioStreamBasicDescription(mSampleRate: rate, mFormatID: kAudioFormatMPEG4AAC, mFormatFlags: 0, mBytesPerPacket: 0, mFramesPerPacket: 1024, mBytesPerFrame: 0, mChannelsPerFrame: 1, mBitsPerChannel: 0, mReserved: 0)
        guard !samples.isEmpty, let from = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: rate, channels: 1, interleaved: false),
            let to = AVAudioFormat(streamDescription: &small), let converter = AVAudioConverter(from: from, to: to),
            let sound = AVAudioPCMBuffer(pcmFormat: from, frameCapacity: AVAudioFrameCount(samples.count))
        else { return nil }
        converter.bitRate = 32_000
        sound.frameLength = sound.frameCapacity
        samples.withUnsafeBufferPointer { sound.floatChannelData![0].update(from: $0.baseAddress!, count: samples.count) }
        nonisolated(unsafe) var next: AVAudioPCMBuffer? = sound
        var data = Data()
        while true {
            let piece = AVAudioCompressedBuffer(format: to, packetCapacity: 64, maximumPacketSize: converter.maximumOutputPacketSize)
            let status = converter.convert(to: piece, error: nil) { _, status in
                defer { next = nil }
                status.pointee = next == nil ? .endOfStream : .haveData
                return next
            }
            guard status != .error, let packets = piece.packetDescriptions else { return nil }
            for i in 0..<Int(piece.packetCount) {
                let size = Int(packets[i].mDataByteSize)
                data.append(contentsOf: header(size))
                data.append(Data(bytes: piece.data + Int(packets[i].mStartOffset), count: size))
            }
            if status == .endOfStream || piece.packetCount == 0 { break }
        }
        return data.isEmpty ? nil : Tidy.Packed(data: data, kind: "audio/aac")
    }

    /// What ADTS puts before every packet: plain AAC, 16 kHz, one channel, and the packet's size.
    private static func header(_ size: Int) -> [UInt8] {
        let all = size + 7
        return [0xFF, 0xF1, 0x60, UInt8(0x40 | all >> 11), UInt8(all >> 3 & 0xFF), UInt8((all & 7) << 5 | 0x1F), 0xFC]
    }
}
