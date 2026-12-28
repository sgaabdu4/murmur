import CWindows
import Foundation
import MurmurCore

/// Makes a recording about 13 times smaller with the MP3 encoder built into Windows.
enum Squeeze {
    static let pack: Tidy.Pack = { samples in
        var size: Int32 = 0
        guard let small = mw_squeeze(samples, Int32(samples.count), &size) else { return nil }
        defer { mw_free_sound(small) }
        return Tidy.Packed(data: Data(bytes: small, count: Int(size)), kind: "audio/mp3")
    }
}
