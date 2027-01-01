import CWindows
import Foundation
import MurmurCore

@Screen
final class App {
    static let shared = App()

    let store = Store()
    private let pill = Pill()
    private let transcriber = Transcriber()
    private lazy var learner = Learner(store: store)
    private lazy var quieter = Quieter(store: store)
    private lazy var recorder: Recorder = Recorder(pretend: Main.value(after: "--pretend-microphone")) { level in
        Task { @Screen in App.shared.pill.heard(level) }
    }
    private var waitingToShow: WordBook.Fix?

    private enum Phase { case idle, recording, finishing }
    private var phase = Phase.idle
    private var starting: Task<Bool, Never>?
    private var startedByThisPress = false
    private var hideLater: Task<Void, Never>?
    private var stopLater: Task<Void, Never>?
    private static let longest = Main.value(after: "--longest-recording").flatMap(Double.init) ?? longestRecording
    private var last: (samples: [Float], heard: String, wrote: String)?
    private static let holdToTalk = 0.6

    func start() {
        quieter.restore()
        mw_pill_create { @Sendable button in
            let kind = button.rawValue
            Task { @Screen in App.shared.clicked(kind) }
        }
        if let version = Main.version, let key = Main.updateKey {
            store.hasUpdates = mw_updates_start("https://github.com/sgaabdu4/murmur/releases/latest/download/appcast-windows.xml", key, version) { @Sendable in
                Task { @Screen in App.shared.quit() }
            }
        }
        mw_tray_create(store.hasUpdates) { @Sendable item in
            let kind = item.rawValue
            Task { @Screen in App.shared.chose(kind) }
        }
        store.showTidyingInMenu()
        mw_when_locked { @Sendable in Task { @Screen in App.shared.stopByItself() } }
        store.tryAgain = { [weak self] in Task { await self?.loadSpeech() } }
        learner.learned = { [weak self] fix in self?.showLearned(fix) }
        mw_keys_start(store.choices.key) { @Sendable event, held in
            let kind = event.rawValue
            Task { @Screen in App.shared.key(kind, held) }
        }
        if !Transcriber.isDownloaded || !Main.has("--at-start") { store.openSettings() }
        Task { await loadSpeech() }
        Task { [store] in
            while !Task.isCancelled {
                try? await store.diary.deleteOld()
                try? await Task.sleep(for: .seconds(600))
            }
        }
    }

    private func loadSpeech() async {
        guard store.download == nil else { return }
        store.problem = nil
        for attempt in 0..<2 {
            do {
                if !Transcriber.isDownloaded {
                    store.download = 0
                    try await Transcriber.download { part in Task { @Screen in if App.shared.store.download != nil { App.shared.store.download = part } } }
                }
                try await transcriber.load()
                break
            } catch {
                store.download = nil
                if attempt == 0, Transcriber.isDownloaded, await Transcriber.discardIfDamaged() { continue }
                store.problem = (error as? Problem)?.text ?? error.localizedDescription
                break
            }
        }
        store.download = nil
    }

    /// Quitting or updating must not lose what is being said.
    private func quit() {
        Task {
            await finish()
            while phase != .idle { try? await Task.sleep(for: .milliseconds(50)) }
            if last != nil { try? await Task.sleep(for: .seconds(1)) }
            mw_quit()
        }
    }

    private func chose(_ kind: MwMenu.RawValue) {
        switch MwMenu(rawValue: kind) {
        case MW_MENU_SETTINGS: store.openSettings()
        case MW_MENU_TIDY, MW_MENU_TIDY_SECOND, MW_MENU_TIDY_THIRD: store.pickTidying(Int(kind) - Int(MW_MENU_TIDY.rawValue))
        case MW_MENU_UPDATES: mw_updates_check()
        case MW_MENU_MISTAKE: saveMistake()
        case MW_MENU_RECORDINGS: mw_show_folder(Folder.data)
        case MW_MENU_QUIT: quit()
        default: break
        }
    }

    private func clicked(_ kind: MwPillButton.RawValue) {
        if MwPillButton(rawValue: kind) == MW_PILL_SETTINGS { return store.openSettings() }
        guard case .learned(let fix) = pill.state else { return }
        store.change { $0.undo(fix) }
        hide()
    }

    private func key(_ kind: MwKeyEvent.RawValue, _ held: Double) {
        switch MwKeyEvent(rawValue: kind) {
        case MW_KEY_PRESSED: keyPressed()
        case MW_KEY_RELEASED: if startedByThisPress, held >= Self.holdToTalk { Task { await finish() } }
        case MW_KEY_USED_AS_SHORTCUT: cancelIfJustStarted()
        default: break
        }
    }

    private func keyPressed() {
        switch phase {
        case .idle:
            guard Transcriber.isDownloaded else { return store.openSettings() }
            startedByThisPress = true
            begin()
        case .recording:
            startedByThisPress = false
            Task { await finish() }
        case .finishing:
            startedByThisPress = false
        }
    }

    /// Nobody asked for the text now, so it waits on the clipboard instead of going into whatever is in front.
    private func stopByItself() {
        Task { await finish(pastes: false) }
    }

    private func cancelIfJustStarted() {
        guard startedByThisPress, phase == .recording else { return }
        phase = .finishing
        stopLater?.cancel()
        hide()
        Task {
            _ = await starting?.value
            _ = await recorder.stop()
            quieter.restore()
            phase = .idle
        }
    }

    private func begin() {
        phase = .recording
        hideLater?.cancel()
        stopLater?.cancel()
        stopLater = Task {
            try? await Task.sleep(for: .seconds(Self.longest))
            if !Task.isCancelled { stopByItself() }
        }
        pill.reset()
        pill.state = .listening
        quieter.quieten()
        Task { try? await transcriber.load() }
        Task { await store.getReady() }
        starting = Task { await recorder.start(microphone: store.choices.microphone) }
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
        let app = mw_front_app()
        stopLater?.cancel()
        defer {
            quieter.restore()
            phase = .idle
        }
        guard await starting?.value == true else { return }
        pill.state = .finishing
        let tail = TailWatcher(least: store.choices.tail)
        let stoppedAt = recorder.count
        let limit = Date().addingTimeInterval(tail.most + 1)
        while pastes, !tail.isDone(recent: recorder.recent, sinceStop: recorder.count - stoppedAt), Date() < limit {
            try? await Task.sleep(for: .milliseconds(60))
        }
        let samples = await recorder.stop()
        quieter.restore()
        pill.state = .working
        let look = await Field.focused()
        do {
            let heard = try await transcriber.transcribe(samples, words: store.book.words)
            let plain = Cleaner.clean(heard.text, book: store.book, isEverydayWord: Store.isEveryday)
            let outcome = pastes && !look.isPassword ? await store.tidied(plain, heard: heard, samples) : .kept
            let text = outcome.text ?? plain
            last = (samples, heard.text, text)
            let clip = look.isPassword ? nil : keep(samples, heard: heard.text, wrote: plain, tidied: outcome.text)
            guard !text.isEmpty else { return showBriefly(.message("I didn't hear anything"), for: 2) }
            guard pastes else {
                return showBriefly(mw_leave_on_clipboard(text) ? .notPasted : Self.notCopied, for: 60)
            }
            write(text, into: app, after: look.before, clip: clip, learns: !look.isPassword, wasRefused: outcome.wasRefused)
        } catch {
            if !look.isPassword { _ = keep(samples, heard: "", wrote: "", tidied: nil) }
            showBriefly(.message("That didn't work. Please try again."), for: 4)
        }
    }

    private func keep(_ samples: [Float], heard: String, wrote: String, tidied: String?) -> Int? {
        guard store.choices.keepsDay else { return nil }
        let id = Diary.id(for: Date())
        Task { [store] in try? await store.diary.save(samples, heard: heard, wrote: wrote, tidied: tidied, id: id) }
        return id
    }

    private static let notCopied = Pill.State.message("That could not be pasted. Please try again.")

    private func write(_ text: String, into app: UInt32, after before: Character?, clip: Int?, learns: Bool, wasRefused: Bool) {
        let needsSpace = before.map { !$0.isWhitespace && !"([{\"'“‘/@#".contains($0) } ?? false
        if mw_paste(needsSpace ? " " + text : text, app) {
            if learns { learner.watch(text, clip: clip) }
            if let fix = waitingToShow {
                waitingToShow = nil
                showBriefly(.learned(fix), for: 5)
            } else {
                wasRefused ? showBriefly(.message("Not tidied. See settings."), for: 3) : showBriefly(.done, for: 1)
            }
        } else {
            showBriefly(mw_leave_on_clipboard(text) ? .notPasted : Self.notCopied, for: 5)
        }
    }

    private func showLearned(_ fix: WordBook.Fix) {
        guard phase == .idle else { return waitingToShow = fix }
        waitingToShow = nil
        showBriefly(.learned(fix), for: 5)
    }

    private func showBriefly(_ state: Pill.State, for seconds: Double) {
        guard phase != .recording else { return }
        hideLater?.cancel()
        pill.state = state
        hideLater = Task {
            try? await Task.sleep(for: .seconds(seconds))
            if !Task.isCancelled { hide() }
        }
    }

    private func hide() {
        hideLater?.cancel()
        pill.state = .hidden
    }

    private func saveMistake() {
        guard let last else { return showBriefly(.message("Nothing to save yet"), for: 2) }
        let name = Date().formatted(.verbatim("\(year: .defaultDigits)-\(month: .twoDigits)-\(day: .twoDigits) \(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)).\(minute: .twoDigits).\(second: .twoDigits)", timeZone: .current, calendar: .current))
        do {
            try Diary.write(last.samples, to: Folder.url("mistakes\\\(name).wav"))
            try "heard: \(last.heard)\nwrote: \(last.wrote)\n".write(to: Folder.url("mistakes\\\(name).txt"), atomically: true, encoding: .utf8)
            showBriefly(.message("Saved. Only on this PC."), for: 2)
        } catch {
            showBriefly(.message("That could not be saved"), for: 3)
        }
    }
}
