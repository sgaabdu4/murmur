import AppKit
import Carbon.HIToolbox

enum Paster {
    static func paste(_ text: String) -> Bool {
        let board = NSPasteboard.general
        let saved = (board.pasteboardItems ?? []).map { item in
            let copy = NSPasteboardItem()
            for type in item.types { if let data = item.data(forType: type) { copy.setData(data, forType: type) } }
            return copy
        }
        board.clearContents()
        board.setString(text, forType: .string)
        guard AXIsProcessTrusted(), !IsSecureEventInputEnabled() else { return false }
        board.setString("", forType: NSPasteboard.PasteboardType("org.nspasteboard.TransientType"))
        let mine = board.changeCount

        let source = CGEventSource(stateID: .privateState)
        for down in [true, false] {
            let event = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_ANSI_V), keyDown: down)
            event?.flags = .maskCommand
            event?.post(tap: .cghidEventTap)
        }
        Task {
            try? await Task.sleep(for: .milliseconds(600))
            guard board.changeCount == mine else { return }
            board.clearContents()
            board.writeObjects(saved)
        }
        return true
    }
}
