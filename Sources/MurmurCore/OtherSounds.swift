/// Whether sound from an output can reach the microphone. A voice playing nearby gets written down instead of the speaker's.
public enum OtherSounds {
    static func code(_ text: String) -> UInt32 { text.utf8.reduce(0) { $0 << 8 | UInt32($1) } }

    /// Mac speakers, or a screen or AirPlay speaker, but not headphones, AirPods or a USB headset.
    public static func macReaches(transport: UInt32, source: UInt32?) -> Bool {
        if transport == code("bltn") { return source == nil || source == code("ispk") }
        return [code("hdmi"), code("dprt"), code("airp")].contains(transport)
    }

    /// Windows calls them speakers, or a screen's speakers.
    public static func windowsReaches(formFactor: Int32) -> Bool { formFactor == 1 || formFactor == 9 }
}
