import AppKit

final class TalkKeyWatcher {
    var pressed: () -> Void = {}
    var released: (_ held: TimeInterval) -> Void = { _ in }
    var usedAsShortcut: () -> Void = {}
    var key: () -> TalkKey = { .rightOption }

    private var monitors: [Any] = []
    private var downAt: Date?
    /// After this long the key is being held to talk, so a click or key press must not throw the words away.
    private static let shortcutWithin: TimeInterval = 0.6

    func start() {
        guard monitors.isEmpty else { return }
        let events: NSEvent.EventTypeMask = [.flagsChanged, .keyDown, .leftMouseDown, .rightMouseDown]
        if let global = NSEvent.addGlobalMonitorForEvents(matching: events, handler: { [weak self] in self?.handle($0) }) {
            monitors.append(global)
        }
        if let local = NSEvent.addLocalMonitorForEvents(matching: events, handler: { [weak self] in self?.handle($0); return $0 }) {
            monitors.append(local)
        }
    }

    private func handle(_ event: NSEvent) {
        let key = key()
        guard event.type == .flagsChanged, event.keyCode == key.code else {
            if let start = downAt, Date().timeIntervalSince(start) < Self.shortcutWithin {
                downAt = nil
                usedAsShortcut()
            }
            return
        }
        if event.modifierFlags.rawValue & key.mask != 0 {
            let others = event.modifierFlags.intersection([.shift, .control, .option, .command])
            guard others.rawValue.nonzeroBitCount == 1 else { return }
            downAt = Date()
            pressed()
        } else if let start = downAt {
            downAt = nil
            released(Date().timeIntervalSince(start))
        }
    }
}
