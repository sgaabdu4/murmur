import Foundation

enum Wav {
    static func pack(_ samples: [Float]) -> Data {
        write(kind: 3, size: 4, count: samples.count) { data in samples.withUnsafeBytes { data.append(contentsOf: $0) } }
    }

    /// Half the size, for sending.
    static func packSmall(_ samples: [Float]) -> Data {
        write(kind: 1, size: 2, count: samples.count) { data in
            for x in samples { withUnsafeBytes(of: Int16(max(-1, min(1, x)) * 32767).littleEndian) { data.append(contentsOf: $0) } }
        }
    }

    private static func write(kind: Int, size: Int, count: Int, sound: (inout Data) -> Void) -> Data {
        var data = Data(capacity: 44 + count * size)
        func add(_ text: String) { data.append(contentsOf: text.utf8) }
        func add<N: FixedWidthInteger>(_ number: N) { withUnsafeBytes(of: number.littleEndian) { data.append(contentsOf: $0) } }
        add("RIFF"); add(UInt32(36 + count * size)); add("WAVEfmt "); add(UInt32(16))
        add(UInt16(kind)); add(UInt16(1)); add(UInt32(Sound.rate)); add(UInt32(Sound.rate * size)); add(UInt16(size)); add(UInt16(size * 8))
        add("data"); add(UInt32(count * size))
        sound(&data)
        return data
    }

    static func unpack(_ data: Data) throws -> [Float] {
        let bytes = [UInt8](data)
        func number(_ at: Int, _ size: Int) -> Int { (0..<size).reduce(0) { $0 | Int(bytes[at + $1]) << (8 * $1) } }
        func name(_ at: Int) -> String { String(decoding: bytes[at..<at + 4], as: UTF8.self) }
        guard bytes.count >= 12, name(0) == "RIFF", name(8) == "WAVE" else { throw Diary.Problem.notASound }
        var at = 12, kind = 0, bits = 0
        while at + 8 <= bytes.count {
            let size = number(at + 4, 4), start = at + 8
            if name(at) == "fmt ", size >= 16, start + size <= bytes.count {
                kind = number(start, 2)
                if kind == 0xFFFE, size >= 26 { kind = number(start + 24, 2) }
                bits = number(start + 14, 2)
                guard number(start + 2, 2) == 1, number(start + 4, 4) == Sound.rate else { throw Diary.Problem.notSixteenKilohertzMono }
            } else if name(at) == "data" {
                let end = min(bytes.count, start + size)
                switch (kind, bits) {
                case (3, 32):
                    return stride(from: start, to: end - 3, by: 4).map { Float(bitPattern: UInt32(number($0, 4))) }
                case (1, 16):
                    return stride(from: start, to: end - 1, by: 2).map { Float(Int16(bitPattern: UInt16(number($0, 2)))) / 32768 }
                default: throw Diary.Problem.notASound
                }
            }
            at = start + size + size % 2
        }
        throw Diary.Problem.notASound
    }
}
