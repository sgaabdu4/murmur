import AppKit

final class TalkKeyWatcher {
    var pressed: () -> Void = {}
    var released: (_ held: TimeInterval) -> Void = { _ in }
    var usedAsShortcut: () -> Void = {}
    var key: () -> TalkKey = { .rightOption }

    private var monitors: [Any] = []
    private var downAt: Date?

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
            if downAt != nil {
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
