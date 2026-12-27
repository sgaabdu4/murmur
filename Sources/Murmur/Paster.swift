import AppKit
import Carbon.HIToolbox
import Synchronization

enum Paster {
    /// False means nobody took the text, so it is left on the clipboard.
    static func paste(_ text: String, into app: pid_t?) async -> Bool {
        let board = NSPasteboard.general
        let saved = (board.pasteboardItems ?? []).map { item in
            let copy = NSPasteboardItem()
            for type in item.types { if let data = item.data(forType: type) { copy.setData(data, forType: type) } }
            return copy
        }
        guard AXIsProcessTrusted() else {
            leave(text)
            return false
        }
        await modifiersReleased()
        guard isInFront(app) else {
            leave(text)
            return false
        }
        let offer = Offer(text)
        let item = NSPasteboardItem()
        item.setDataProvider(offer, forTypes: [.string])
        item.setString("", forType: NSPasteboard.PasteboardType("org.nspasteboard.TransientType"))
        board.clearContents()
        board.writeObjects([item])
        let mine = board.changeCount

        for patience in [500, 1000] {
            await pressCommandV()
            for _ in 0..<(patience / 20) {
                if offer.isTaken {
                    putBack(saved, on: board, unlessChangedFrom: mine)
                    return true
                }
                try? await Task.sleep(for: .milliseconds(20))
            }
            guard board.changeCount == mine, isInFront(app), !FocusedField.frontIsBusy else { break }
        }
        if offer.isTaken {
            putBack(saved, on: board, unlessChangedFrom: mine)
            return true
        }
        leave(text)
        return false
    }

    private static func isInFront(_ app: pid_t?) -> Bool {
        guard let app, let front = FocusedField.frontProcess else { return true }
        return app == front
    }

    static func leave(_ text: String) {
        let board = NSPasteboard.general
        board.clearContents()
        board.setString(text, forType: .string)
    }

    private static func putBack(_ saved: [NSPasteboardItem], on board: NSPasteboard, unlessChangedFrom mine: Int) {
        Task {
            try? await Task.sleep(for: .milliseconds(600))
            guard board.changeCount == mine else { return }
            board.clearContents()
            board.writeObjects(saved)
        }
    }

    /// A key still held down would turn the paste into another shortcut.
    private static func modifiersReleased() async {
        let held: CGEventFlags = [.maskAlternate, .maskShift, .maskControl, .maskCommand]
        for _ in 0..<50 {
            if CGEventSource.flagsState(.hidSystemState).isDisjoint(with: held) { return }
            try? await Task.sleep(for: .milliseconds(20))
        }
    }

    private static func pressCommandV() async {
        let source = CGEventSource(stateID: .privateState)
        let keys: [(Int, Bool, CGEventFlags)] = [
            (kVK_Command, true, .maskCommand), (kVK_ANSI_V, true, .maskCommand),
            (kVK_ANSI_V, false, .maskCommand), (kVK_Command, false, []),
        ]
        for (key, down, flags) in keys {
            let event = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(key), keyDown: down)
            event?.flags = flags
            event?.post(tap: .cghidEventTap)
            try? await Task.sleep(for: .milliseconds(8))
        }
    }
}

private nonisolated final class Offer: NSObject, NSPasteboardItemDataProvider {
    private let text: String
    private let taken = Mutex(false)

    init(_ text: String) { self.text = text }

    var isTaken: Bool { taken.withLock { $0 } }

    func pasteboard(_ pasteboard: NSPasteboard?, item: NSPasteboardItem, provideDataForType type: NSPasteboard.PasteboardType) {
        item.setString(text, forType: type)
        taken.withLock { $0 = true }
    }
}
