import CoreAudio
import Foundation
import MurmurCore

/// Turns the speakers off while someone talks, and back on afterwards.
final class Quieter {
    private static let leftover = "quietenedOutput"
    private var muted: AudioObjectID?

    func quieten() {
        guard muted == nil, let device = Self.defaultOutput(), Self.number(device, kAudioDevicePropertyDeviceIsRunningSomewhere) == 1,
            OtherSounds.macReaches(
                transport: Self.number(device, kAudioDevicePropertyTransportType) ?? 0,
                source: Self.number(device, kAudioDevicePropertyDataSource, kAudioObjectPropertyScopeOutput)),
            Self.number(device, kAudioDevicePropertyMute, kAudioObjectPropertyScopeOutput) == 0, Self.setMute(device, true)
        else { return }
        muted = device
        UserDefaults.standard.set(Self.uid(device), forKey: Self.leftover)
    }

    func restore() {
        guard let device = muted else { return }
        muted = nil
        _ = Self.setMute(device, false)
        UserDefaults.standard.removeObject(forKey: Self.leftover)
    }

    /// Murmur may have stopped while the speakers were off.
    static func restoreLeftover() {
        guard let uid = UserDefaults.standard.string(forKey: leftover) else { return }
        UserDefaults.standard.removeObject(forKey: leftover)
        if let device = devices().first(where: { Self.uid($0) == uid }) { _ = setMute(device, false) }
    }

    private static func address(_ selector: AudioObjectPropertySelector, _ scope: AudioObjectPropertyScope) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
    }

    private static func number(_ device: AudioObjectID, _ selector: AudioObjectPropertySelector, _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal) -> UInt32? {
        var place = address(selector, scope), value: UInt32 = 0, size = UInt32(MemoryLayout<UInt32>.size)
        guard AudioObjectHasProperty(device, &place), AudioObjectGetPropertyData(device, &place, 0, nil, &size, &value) == noErr else { return nil }
        return value
    }

    private static func setMute(_ device: AudioObjectID, _ on: Bool) -> Bool {
        var place = address(kAudioDevicePropertyMute, kAudioObjectPropertyScopeOutput), settable: DarwinBoolean = false, value: UInt32 = on ? 1 : 0
        guard AudioObjectIsPropertySettable(device, &place, &settable) == noErr, settable.boolValue else { return false }
        return AudioObjectSetPropertyData(device, &place, 0, nil, UInt32(MemoryLayout<UInt32>.size), &value) == noErr
    }

    private static func defaultOutput() -> AudioObjectID? {
        var place = address(kAudioHardwarePropertyDefaultOutputDevice, kAudioObjectPropertyScopeGlobal)
        var device = AudioObjectID(kAudioObjectUnknown), size = UInt32(MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &place, 0, nil, &size, &device) == noErr, device != kAudioObjectUnknown else { return nil }
        return device
    }

    private static func devices() -> [AudioObjectID] {
        var place = address(kAudioHardwarePropertyDevices, kAudioObjectPropertyScopeGlobal), size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject), &place, 0, nil, &size) == noErr else { return [] }
        var all = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &place, 0, nil, &size, &all) == noErr else { return [] }
        return all
    }

    private static func uid(_ device: AudioObjectID) -> String? {
        var place = address(kAudioDevicePropertyDeviceUID, kAudioObjectPropertyScopeGlobal)
        var value: Unmanaged<CFString>?, size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        guard AudioObjectGetPropertyData(device, &place, 0, nil, &size, &value) == noErr, let value else { return nil }
        return value.takeRetainedValue() as String
    }
}
