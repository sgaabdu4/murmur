import ApplicationServices
import AppKit
import Carbon.HIToolbox

struct FocusedField {
    private let element: AXUIElement
    private static let longest = 20_000

    static func focused() -> FocusedField? { any().flatMap { $0.isSecret ? nil : $0 } }

    private static func any() -> FocusedField? {
        guard let front = frontProcess else { return nil }
        let root = AXUIElementCreateApplication(front)
        AXUIElementSetMessagingTimeout(root, 0.25)
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(root, kAXFocusedUIElementAttribute as CFString, &value) == .success,
            let value, CFGetTypeID(value) == AXUIElementGetTypeID()
        else {
            AXUIElementSetAttributeValue(root, "AXManualAccessibility" as CFString, kCFBooleanTrue)
            return nil
        }
        let field = FocusedField(element: value as! AXUIElement)
        AXUIElementSetMessagingTimeout(field.element, 0.25)
        return field
    }

    private var isSecret: Bool { [kAXRoleAttribute, kAXSubroleAttribute].contains { read($0) as? String == kAXSecureTextFieldSubrole } }

    /// macOS can report -1 for the front app when several copies of it are open, so ask the front window instead.
    static var frontProcess: pid_t? {
        if let front = NSWorkspace.shared.frontmostApplication?.processIdentifier, front > 0 { return front }
        let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]]
        let top = windows?.first { $0[kCGWindowLayer as String] as? Int == 0 }
        return (top?[kCGWindowOwnerPID as String] as? Int).map { pid_t($0) }
    }

    /// An app that is not answering may still paste late, so it must not be asked twice.
    static var frontIsBusy: Bool {
        guard let front = frontProcess else { return false }
        let root = AXUIElementCreateApplication(front)
        AXUIElementSetMessagingTimeout(root, 0.25)
        var value: CFTypeRef?
        return AXUIElementCopyAttributeValue(root, kAXRoleAttribute as CFString, &value) == .cannotComplete
    }

    /// Some apps leave password protection on by mistake, so it only counts when the field itself is not known to be an ordinary one.
    static var isPassword: Bool { any()?.isSecret ?? IsSecureEventInputEnabled() }

    private func read(_ name: String) -> CFTypeRef? {
        var value: CFTypeRef?
        return AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success ? value : nil
    }

    var text: String? {
        if let count = read(kAXNumberOfCharactersAttribute) as? Int, count > Self.longest { return nil }
        guard let text = read(kAXValueAttribute) as? String, text.utf16.count <= Self.longest else { return nil }
        return text
    }

    var characterBeforeCursor: Character? {
        guard let value = read(kAXSelectedTextRangeAttribute), CFGetTypeID(value) == AXValueGetTypeID(), let text else { return nil }
        var range = CFRange()
        guard AXValueGetValue(value as! AXValue, .cfRange, &range), range.location > 0, range.location <= text.utf16.count else { return nil }
        return String(decoding: text.utf16.prefix(range.location).suffix(2), as: UTF16.self).last
    }
}
