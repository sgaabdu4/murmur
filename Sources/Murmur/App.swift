import AppKit
import AVFoundation
import MurmurCore
import MurmurSpeech
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let store = Store()
    private let pill = PillModel()
    private static let wantedEars = Ears.chosen(UserDefaults.standard.string(forKey: "ears"))
    private static let ears = wantedEars == .medical && !wantedEars.isDownloaded ? .cohere : wantedEars
    private let transcriber = Transcriber(ears: ears)
    private let watcher = TalkKeyWatcher()
    private var panel: PillPanel?
    private var waitingToShow: WordBook.Fix?
    private lazy var learner = Learner(store: store)
    private lazy var recorder = Recorder { [pill] level in Task { @MainActor in pill.heard(level) } }
    private var menuBarItem: NSStatusItem?
    private var settingsWindow: NSWindow?
    private var voiceTestWindow: NSWindow?

    private enum Phase { case idle, recording, finishing }
    private var phase = Phase.idle
    private var loadingSpeech = false
    private var changingModel: Task<Void, Never>?
    private var starting: Task<Bool, Never>?
    private var startedByThisPress = false
    private var startsAgain = false
    private var hideLater: Task<Void, Never>?
    private var stopLater: Task<Void, Never>?
    private var last: (samples: [Float], heard: String, wrote: String)?
    private static let holdToTalk: TimeInterval = 0.6

    func applicationDidFinishLaunching(_ notification: Notification) {
        addMenuBarItem()
        pill.openSettings = { [weak self] in self?.openSettings() }
        pill.undo = { [weak self] fix in
            self?.store.change { $0.remove(fix: fix) }
            self?.hide()
        }
        store.tryAgain = { [weak self] in Task { await self?.loadSpeech() } }
        store.useMedical = { [weak self] in self?.useMedical($0) }
        if Self.ears == .medical { store.medical = .on }
        learner.learned = { [weak self] fix in self?.showLearned(fix) }
        watcher.key = { [store] in store.key }
        watcher.pressed = { [weak self] in self?.keyPressed() }
        watcher.released = { [weak self] held in self?.keyReleased(held: held) }
        watcher.usedAsShortcut = { [weak self] in self?.cancelIfJustStarted() }
        stopWhenLocked()
        Task { await prepare() }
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
        if Self.wantedEars == .medical, Self.ears != .medical { useMedical(true) }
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
            try await transcriber.load(words: store.book.words) { part in
                guard needsDownload else { return }
                Task { @MainActor [store = self.store] in
                    guard case .downloading = store.speech else { return }
                    store.speech = part < 1 ? .downloading(part) : .preparing
                }
            }
            store.speech = .ready
        } catch {
            store.problem = "The speech model could not be loaded: \(error.localizedDescription)"
            store.speech = .failed
        }
    }

    private func useMedical(_ wanted: Bool) {
        UserDefaults.standard.set((wanted ? Ears.medical : .cohere).rawValue, forKey: "ears")
        store.medical = wanted ? (MedicalModel.isDownloaded ? .preparing : .downloading(0)) : .off
        let before = changingModel
        before?.cancel()
        changingModel = Task {
            await before?.value
            do {
                if wanted {
                    try await MedicalModel.download { part in
                        Task { @MainActor [store = self.store] in
                            guard case .downloading = store.medical else { return }
                            store.medical = part < 1 ? .downloading(part) : .preparing
                        }
                    }
                }
                store.hasMedicalFiles = MedicalModel.hasFiles
                try Task.checkCancellation()
                try await transcriber.change(to: wanted ? .medical : .cohere)
                if wanted, !Task.isCancelled { store.medical = .on }
            } catch {
                guard !Task.isCancelled else { return }
                if wanted { store.medical = .failed(error.localizedDescription) } else { store.problem = "The speech model could not be changed: \(error.localizedDescription)" }
            }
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
            phase = .idle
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
        Task { try? await transcriber.load(words: store.book.words) }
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
            phase = .idle
            showBriefly(.message("No microphone. Check Privacy settings."), for: 4)
        }
    }

    private func finish(pastes: Bool = true) async {
        guard phase == .recording else { return }
        phase = .finishing
        stopLater?.cancel()
        defer {
            phase = .idle
            if startsAgain {
                startsAgain = false
                begin()
            }
        }
        guard await starting?.value == true else { return }
        pill.state = .finishing
        let tail = TailWatcher(least: store.tail)
        let stoppedAt = await recorder.soFar().count
        let limit = Date().addingTimeInterval(tail.most + 1)
        while pastes, !tail.isDone(samples: await recorder.soFar(), stoppedAt: stoppedAt), Date() < limit {
            try? await Task.sleep(for: .milliseconds(60))
        }
        let samples = await recorder.stop()
        recorder.prepare(microphone: store.microphone)
        pill.state = .working
        do {
            let heard = try await transcriber.transcribe(samples, words: store.book.words)
            let text = Cleaner.clean(heard.text, book: store.book, soundsLike: heard.soundsLike, isEverydayWord: Store.isEveryday)
            last = (samples, heard.text, text)
            let clip = keep(samples, heard: heard.text, wrote: text)
            guard !text.isEmpty else { return showBriefly(.message("I didn't hear anything"), for: 2) }
            guard pastes else {
                Paster.leave(text)
                return showBriefly(.notPasted, for: 60)
            }
            await write(text, clip: clip)
        } catch {
            _ = keep(samples, heard: "", wrote: "")
            showBriefly(.message("That didn't work. Please try again."), for: 4)
        }
    }

    private func keep(_ samples: [Float], heard: String, wrote: String) -> Int? {
        guard store.keepsDay, !FocusedField.isPassword else { return nil }
        let id = Diary.id(for: Date())
        Task { [store] in try? await store.diary.save(samples, heard: heard, wrote: wrote, id: id) }
        return id
    }

    private func write(_ text: String, clip: Int?) async {
        let before = FocusedField.focused()?.characterBeforeCursor
        let needsSpace = before.map { !$0.isWhitespace && !"([{\"'“‘/@#".contains($0) } ?? false
        if await Paster.paste(needsSpace ? " " + text : text) {
            learner.watch(text, clip: clip)
            if let fix = waitingToShow {
                waitingToShow = nil
                showBriefly(.learned(fix), for: 5)
            } else {
                showBriefly(.done, for: 1)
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
        withExtendedLifetime(delegate) { NSApplication.shared.run() }
    }
}
