import AppKit
import AVFoundation
import MurmurCore
import MurmurSpeech
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, NSMenuDelegate {
    private let store = Store()
    private let pill = PillModel()
    private static let ears = Ears.chosen(UserDefaults.standard.string(forKey: "ears"))
    private let transcriber = Transcriber(ears: ears)
    private let watcher = TalkKeyWatcher()
    private var panel: PillPanel?
    private var waitingToShow: WordBook.Fix?
    private lazy var learner = Learner(store: store)
    private let quieter = Quieter()
    private lazy var recorder = Recorder { [pill] level in Task { @MainActor in pill.heard(level) } }
    private var menuBarItem: NSStatusItem?
    private var tidyItems: [NSMenuItem] = []
    private var settingsWindow: NSWindow?
    private var voiceTestWindow: NSWindow?

    private enum Phase { case idle, recording, finishing }
    private var phase = Phase.idle
    private var loadingSpeech = false
    private var starting: Task<Bool, Never>?
    private var startedByThisPress = false
    private var startsAgain = false
    private var hideLater: Task<Void, Never>?
    private var stopLater: Task<Void, Never>?
    private var last: (samples: [Float], heard: String, wrote: String)?
    private static let holdToTalk: TimeInterval = 0.6

    func applicationDidFinishLaunching(_ notification: Notification) {
        Quieter.restoreLeftover()
        addMenuBarItem()
        pill.openSettings = { [weak self] in self?.openSettings() }
        pill.undo = { [weak self] fix in
            self?.store.change { $0.undo(fix) }
            self?.hide()
        }
        store.tryAgain = { [weak self] in Task { await self?.loadSpeech() } }
        learner.learned = { [weak self] fix in self?.showLearned(fix) }
        watcher.key = { [store] in store.key }
        watcher.pressed = { [weak self] in self?.keyPressed() }
        watcher.released = { [weak self] held in self?.keyReleased(held: held) }
        watcher.usedAsShortcut = { [weak self] in self?.cancelIfJustStarted() }
        stopWhenLocked()
        Task { await prepare() }
        Task.detached { try? Leftovers.delete() }
        Task { [store] in
            while !Task.isCancelled {
                try? await store.diary.deleteOld()
                try? await Task.sleep(for: .seconds(600))
            }
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        openSettings()
        return false
    }

    private func prepare() async {
        let mayListen = AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
        if !Self.ears.isDownloaded || !mayListen || !AXIsProcessTrusted() { openSettings() }
        async let loaded: Void = loadSpeech()
        _ = await AVCaptureDevice.requestAccess(for: .audio)
        if !AXIsProcessTrusted() {
            AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
            while !AXIsProcessTrusted() { try? await Task.sleep(for: .seconds(1)) }
        }
        await loaded
        watcher.start()
        recorder.prepare(microphone: store.microphone)
    }

    private func loadSpeech() async {
        let needsDownload = !Self.ears.isDownloaded
        guard !loadingSpeech else { return }
        loadingSpeech = true
        defer { loadingSpeech = false }
        store.problem = nil
        store.speech = needsDownload ? .downloading(0) : .preparing
        do {
            // Only a download reports progress, including a fresh copy of a model that would not load.
            try await transcriber.load { part in
                Task { @MainActor [store = self.store] in
                    guard store.speech != .ready, store.speech != .failed else { return }
                    store.speech = part < 1 ? .downloading(part) : .preparing
                }
            }
            store.speech = .ready
        } catch {
            store.problem = "The speech model could not be loaded: \(error.localizedDescription)"
            store.speech = .failed
        }
    }

    /// Quitting or updating must not lose what is being said.
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard phase != .idle else { return .terminateNow }
        Task {
            await finish()
            while phase != .idle { try? await Task.sleep(for: .milliseconds(50)) }
            try? await Task.sleep(for: .seconds(1))
            sender.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }

    func applicationWillTerminate(_ notification: Notification) { quieter.restore() }

    private func stopWhenLocked() {
        let own = NSWorkspace.shared.notificationCenter
        let away: [(NotificationCenter, Notification.Name)] = [
            (DistributedNotificationCenter.default(), Notification.Name("com.apple.screenIsLocked")),
            (own, NSWorkspace.sessionDidResignActiveNotification), (own, NSWorkspace.willSleepNotification),
        ]
        for (center, name) in away {
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.stopByItself() }
            }
        }
    }

    /// Nobody asked for the text now, so it waits on the clipboard instead of going into whatever is in front.
    private func stopByItself() {
        startsAgain = false
        Task { await finish(pastes: false) }
    }

    private func keyPressed() {
        switch phase {
        case .idle:
            startedByThisPress = true
            begin()
        case .recording:
            startedByThisPress = false
            Task { await finish() }
        case .finishing:
            startedByThisPress = true
            startsAgain.toggle()
        }
    }

    private func keyReleased(held: TimeInterval) {
        guard startedByThisPress, held >= Self.holdToTalk else { return }
        startsAgain = false
        Task { await finish() }
    }

    private func cancelIfJustStarted() {
        startsAgain = false
        guard startedByThisPress, phase == .recording else { return }
        phase = .finishing
        stopLater?.cancel()
        hide()
        Task {
            _ = await starting?.value
            _ = await recorder.stop()
            quieter.restore()
            phase = .idle
            if startsAgain {
                startsAgain = false
                begin()
            }
        }
    }

    private func begin() {
        phase = .recording
        hideLater?.cancel()
        stopLater?.cancel()
        stopLater = Task {
            try? await Task.sleep(for: .seconds(longestRecording))
            if !Task.isCancelled { stopByItself() }
        }
        pill.reset()
        pill.state = .listening
        showPill()
        if store.quietens { quieter.quieten() }
        Task { try? await transcriber.load() }
        Task { await store.getReady() }
        starting = Task {
            do {
                try await recorder.start(microphone: store.microphone)
                return true
            } catch {
                return false
            }
        }
        Task {
            guard await starting?.value == false else { return }
            stopLater?.cancel()
            quieter.restore()
            phase = .idle
            showBriefly(.message("No microphone. Check Privacy settings."), for: 4)
        }
    }

    private func finish(pastes: Bool = true) async {
        guard phase == .recording else { return }
        phase = .finishing
        let app = FocusedField.frontProcess
        stopLater?.cancel()
        defer {
            quieter.restore()
            phase = .idle
            if startsAgain {
                startsAgain = false
                begin()
            }
        }
        guard await starting?.value == true else { return }
        pill.state = .finishing
        let tail = TailWatcher(least: store.tail)
        let stoppedAt = await recorder.count()
        let limit = Date().addingTimeInterval(tail.most + 1)
        while pastes, !tail.isDone(recent: await recorder.recent(), sinceStop: await recorder.count() - stoppedAt), Date() < limit {
            try? await Task.sleep(for: .milliseconds(60))
        }
        let samples = await recorder.stop()
        quieter.restore()
        recorder.prepare(microphone: store.microphone)
        pill.state = .working
        do {
            let heard = try await transcriber.transcribe(samples, words: store.book.words)
            let plain = Cleaner.clean(heard.text, book: store.book, isEverydayWord: Store.isEveryday)
            let outcome = pastes && !FocusedField.isPassword ? await store.tidied(plain, heard: heard, samples) : .kept
            let text = outcome.text ?? plain
            last = (samples, heard.text, text)
            let clip = keep(samples, heard: heard.text, wrote: plain, tidied: outcome.text)
            guard !text.isEmpty else { return showBriefly(.message("I didn't hear anything"), for: 2) }
            guard pastes else {
                Paster.leave(text)
                return showBriefly(.notPasted, for: 60)
            }
            await write(text, into: app, clip: clip, wasRefused: outcome.wasRefused)
        } catch {
            _ = keep(samples, heard: "", wrote: "", tidied: nil)
            showBriefly(.message("That didn't work. Please try again."), for: 4)
        }
    }

    private func keep(_ samples: [Float], heard: String, wrote: String, tidied: String?) -> Int? {
        guard store.keepsDay, !FocusedField.isPassword else { return nil }
        let id = Diary.id(for: Date())
        Task { [store] in try? await store.diary.save(samples, heard: heard, wrote: wrote, tidied: tidied, id: id) }
        return id
    }

    private func write(_ text: String, into app: pid_t?, clip: Int?, wasRefused: Bool) async {
        let before = FocusedField.focused()?.characterBeforeCursor
        let needsSpace = before.map { !$0.isWhitespace && !"([{\"'“‘/@#".contains($0) } ?? false
        if await Paster.paste(needsSpace ? " " + text : text, into: app) {
            learner.watch(text, clip: clip)
            if let fix = waitingToShow {
                waitingToShow = nil
                showBriefly(.learned(fix), for: 5)
            } else {
                wasRefused ? showBriefly(.message("Not tidied. See settings."), for: 3) : showBriefly(.done, for: 1)
            }
        } else {
            showBriefly(.notPasted, for: 5)
        }
    }

    private func showLearned(_ fix: WordBook.Fix) {
        guard phase == .idle else { return waitingToShow = fix }
        waitingToShow = nil
        showBriefly(.learned(fix), for: 5)
    }

    private func showBriefly(_ state: PillModel.State, for seconds: Double) {
        guard phase != .recording else { return }
        hideLater?.cancel()
        pill.state = state
        showPill()
        hideLater = Task {
            try? await Task.sleep(for: .seconds(seconds))
            if !Task.isCancelled { hide() }
        }
    }

    private func hide() {
        hideLater?.cancel()
        pill.state = .hidden
        hideLater = Task {
            try? await Task.sleep(for: .milliseconds(350))
            if !Task.isCancelled { panel?.orderOut(nil) }
        }
    }

    /// macOS can drop a used window from full-screen desktops for good, but a new one joins them all.
    private func showPill() {
        if panel?.isVisible != true || panel?.isOnActiveSpace != true {
            panel?.orderOut(nil)
            panel = PillPanel(model: pill)
        }
        panel?.show()
    }

    private func addMenuBarItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "waveform", accessibilityDescription: "Murmur")
        let menu = NSMenu()
        menu.addItem(withTitle: "Words and settings…", action: #selector(openSettings), keyEquivalent: ",").target = self
        menu.delegate = self
        menu.addItem(withTitle: "Save last dictation as a mistake", action: #selector(saveMistake), keyEquivalent: "").target = self
        menu.addItem(withTitle: "Record test sentences…", action: #selector(openVoiceTest), keyEquivalent: "").target = self
        menu.addItem(withTitle: "Show saved recordings", action: #selector(showRecordings), keyEquivalent: "").target = self
        if store.updates.isOn {
            menu.addItem(withTitle: "Check for updates…", action: #selector(checkForUpdates), keyEquivalent: "").target = self
        }
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Murmur", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        item.menu = menu
        menuBarItem = item
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        tidyItems.forEach(menu.removeItem)
        let choices = store.tidying.menu
        tidyItems = choices.map { choice in
            let item = NSMenuItem(title: choice.title, action: #selector(pickTidying), keyEquivalent: "")
            item.target = self
            item.representedObject = choice.maker
            item.state = choice.isUsed ? .on : .off
            item.badge = NSMenuItemBadge(string: choice.cost)
            return item
        }
        if choices.count > 1 { tidyItems = [.separator()] + tidyItems + [.separator()] }
        for (place, item) in tidyItems.enumerated() { menu.insertItem(item, at: place + 1) }
    }

    @objc private func pickTidying(_ item: NSMenuItem) {
        if let maker = item.representedObject as? Maker { store.tidying.pick(maker) }
    }

    @objc private func saveMistake() {
        guard let last else { return showBriefly(.message("Nothing to save yet"), for: 2) }
        let name = Date().formatted(.verbatim("\(year: .defaultDigits)-\(month: .twoDigits)-\(day: .twoDigits) \(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)).\(minute: .twoDigits).\(second: .twoDigits)", timeZone: .current, calendar: .current))
        let file = Store.folder.appending(path: "mistakes/\(name).wav")
        do {
            try Diary.write(last.samples, to: file)
            try "heard: \(last.heard)\nwrote: \(last.wrote)\n".write(to: file.deletingPathExtension().appendingPathExtension("txt"), atomically: true, encoding: .utf8)
            showBriefly(.message("Saved. Only on this Mac."), for: 2)
        } catch {
            showBriefly(.message("That could not be saved"), for: 3)
        }
    }

    @objc private func showRecordings() { NSWorkspace.shared.open(Store.folder) }

    @objc private func checkForUpdates() {
        NSApp.activate()
        store.updates.check()
    }

    @objc private func openSettings() {
        settingsWindow = settingsWindow ?? makeWindow(title: "Murmur", view: SettingsView(store: store))
        present(settingsWindow!)
    }

    @objc private func openVoiceTest() {
        voiceTestWindow = voiceTestWindow ?? makeWindow(title: "Test sentences", view: VoiceTestView(store: store))
        present(voiceTestWindow!)
    }

    private func makeWindow(title: String, view: some View) -> NSWindow {
        let window = NSWindow(contentViewController: NSHostingController(rootView: view))
        window.title = title
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.center()
        return window
    }

    private func present(_ window: NSWindow) {
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }
}

@main
enum Main {
    static func main() {
        let delegate = AppDelegate()
        NSApplication.shared.delegate = delegate
        NSApplication.shared.setActivationPolicy(.accessory)
        NSApplication.shared.mainMenu = EditMenu.make()
        withExtendedLifetime(delegate) { NSApplication.shared.run() }
    }
}
