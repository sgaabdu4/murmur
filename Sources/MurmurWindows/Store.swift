import CWindows
import Foundation
import MurmurCore

@Screen
final class Store {
    struct Choices: Codable {
        var key: Int32 = 0xA3
        var microphone = ""
        var tail = 1.0
        var keepsDay = true
        var tidying: TidyChoice?
        var quietens: Bool?
        var quietened: String?
    }

    private(set) var book: WordBook
    var choices: Choices {
        didSet {
            save(choices, "settings.json")
            showTidyingInMenu()
        }
    }
    var download: Double? { didSet { show() } }
    var problem: String? { didSet { show() } }
    var hasUpdates = false
    var tidying: TidyChoice { choices.tidying ?? TidyChoice() }
    private var tidyProblem: String? { didSet { show() } }
    private var checksKey = false { didSet { show() } }
    private lazy var tidy = Tidy(send: Web.send) { [weak self] maker, dollars in
        Task { @Screen in self?.spend(dollars, on: maker) }
    }
    let diary = Diary(folder: Folder.url("last-day"))
    var tryAgain: () -> Void = {}

    init() {
        let saved = try? Data(contentsOf: Folder.url("settings.json"))
        choices = saved.flatMap { try? JSONDecoder().decode(Choices.self, from: $0) } ?? Choices()
        let isFirstTime = saved == nil
        let names = WordBook.names(in: taken(mw_user_name()) ?? "")
        let first = WordBook(words: ["Codex", "Claude"] + names)
        book = first
        if let data = try? Data(contentsOf: Folder.url("words.json")) {
            if let read = try? JSONDecoder().decode(WordBook.self, from: data) {
                book = read
            } else {
                try? data.write(to: Folder.url("words-unreadable.json"))
                problem = "Your word list could not be read. A copy was kept as words-unreadable.json."
            }
        }
        book.ownNames = Set(names)
        if isFirstTime {
            save(choices, "settings.json")
            save(book, "words.json")
            mw_set_opens_at_start(true)
        }
    }

    func change(_ edit: (inout WordBook) -> Void) {
        let old = book
        edit(&book)
        guard book != old else { return }
        save(book, "words.json")
        show()
    }

    private func save(_ thing: some Encodable, _ name: String) {
        do {
            try JSONEncoder().encode(thing).write(to: Folder.url(name), options: .atomic)
        } catch {
            problem = "Your settings could not be saved: \(error.localizedDescription)"
        }
    }

    static func isEveryday(_ word: String) -> Bool { mw_is_everyday(word) }

    func openSettings() {
        settings {
            mw_settings_show($0) { @Sendable edit, text, number in
                let kind = edit.rawValue, text = text.map { String(cString: $0) } ?? ""
                Task { @Screen in App.shared.store.edited(kind, text, number) }
            }
        }
    }

    private func addKey(_ key: String) async {
        guard !checksKey else { return }
        guard let maker = Maker(key: key) else { return tidyProblem = "That does not look like an Anthropic, OpenAI or Gemini key." }
        checksKey = true
        defer { checksKey = false }
        let model: String
        switch await tidy.newest(for: maker, key: key) {
        case .model(let newest): model = newest
        case .problem(let why): return tidyProblem = why
        }
        guard mw_secret_save(maker.name, key) else { return tidyProblem = "The key could not be saved in Windows Credential Manager." }
        changeTidying { $0.add(maker, key: key, model: model) }
    }

    func showTidyingInMenu() { mw_tray_set_tidying(tidying.menu.map { ($0.isUsed ? "+" : "-") + $0.title + "\t" + $0.cost }.joined(separator: "\n")) }
    func pickTidying(_ place: Int) { if tidying.menu.indices.contains(place) { changeTidying { $0.pick($0.menu[place].maker) } } }

    private func spend(_ dollars: Double, on maker: Maker) {
        var new = tidying
        new.spend(dollars, on: maker)
        choices.tidying = new
    }

    private func changeTidying(_ edit: (inout TidyChoice) -> Void) {
        var new = tidying
        edit(&new)
        choices.tidying = new
        tidyProblem = nil
    }

    func tidied(_ text: String, heard: Heard, _ samples: [Float]) async -> Tidy.Outcome {
        guard let maker = tidying.active, !text.isEmpty else { return .kept }
        let heard = heard.unsettled(by: book)
        guard maker.listens ? heard.doubts?.isEmpty != true : Tidy.isWorthwhile(text) else {
            if maker.listens { learnWords(from: text, putRight: text) }
            return .kept
        }
        guard let key = taken(mw_secret_read(maker.name)) else { return noted(.refused(Self.noKey(maker)), by: maker) }
        let model = tidying.models[maker] ?? ""
        guard maker.listens else { return noted(await tidy.tidy(text, with: maker, model: model, key: key, names: book.words), by: maker) }
        let outcome = noted(await tidy.hear(samples, heard: heard, with: maker, model: model, key: key, names: book.words, everyday: heard.everydayWords(Self.isEveryday), pack: Squeeze.pack), by: maker)
        let settled = outcome.text.map { Tidy.settle(.tidied(Cleaner.clean($0, book: book, isEverydayWord: Self.isEveryday)), for: text) } ?? outcome
        learnWords(from: text, putRight: settled.text ?? text)
        return settled
    }

    private func learnWords(from said: String, putRight now: String) {
        var learned = book
        learned.learnWords(from: said, putRight: now, isEverydayWord: Self.isEveryday)
        if learned != book { change { $0 = learned } }
    }

    func getReady() async {
        guard let maker = tidying.active, maker.listens, let model = tidying.models[maker], let key = taken(mw_secret_read(maker.name)) else { return }
        await tidy.getReady(for: maker, model: model, key: key)
    }

    private nonisolated static func noKey(_ maker: Maker) -> String { "The \(maker.name) key is missing from Windows Credential Manager. Please add it again." }

    private func noted(_ outcome: Tidy.Outcome, by maker: Maker) -> Tidy.Outcome {
        if outcome == .gone || tidying.shouldLook(for: maker) { Task { await look(for: maker, isGone: outcome == .gone) } }
        switch outcome {
        case .tidied: if tidyProblem != nil { tidyProblem = nil }
        case .kept, .gone: break
        case .refused(let why): tidyProblem = why
        }
        return outcome
    }

    private func look(for maker: Maker, isGone: Bool) async {
        choices.tidying?.looked(for: maker)
        guard let key = taken(mw_secret_read(maker.name)) else { return }
        switch await tidy.newest(for: maker, key: key, using: isGone ? nil : tidying.models[maker]) {
        case .model(let newest): choices.tidying?.use(newest, for: maker)
        case .problem(let why): if isGone { tidyProblem = why }
        }
    }

    private func show() { settings { mw_settings_update($0) } }

    private func settings(_ use: (UnsafePointer<MwSettings>) -> Void) {
        let words = book.words.joined(separator: "\n")
        let fixes = book.fixes.map { $0.meant + "\t" + $0.heard }.joined(separator: "\n")
        choices.microphone.withCString { microphone in
            (problem ?? "").withCString { problem in
                words.withCString { words in
                    fixes.withCString { fixes in
                        var all = MwSettings()
                        all.key = choices.key
                        all.microphone = microphone
                        all.tail = choices.tail
                        all.opens_at_start = mw_opens_at_start()
                        all.has_updates = hasUpdates
                        all.checks_updates = mw_updates_checks()
                        all.keeps_day = choices.keepsDay
                        all.quietens = choices.quietens ?? true
                        all.download = download ?? -1
                        all.problem = problem
                        all.words = words
                        all.fixes = fixes
                        all.tidies = tidying.isOn
                        all.checks_key = checksKey
                        all.maker = tidying.maker.flatMap { Maker.allCases.firstIndex(of: $0) }.map(Int32.init) ?? -1
                        (tidying.endings[.anthropic] ?? "").withCString { first in
                            (tidying.endings[.openAI] ?? "").withCString { second in
                                (tidying.endings[.google] ?? "").withCString { third in
                                    (tidyProblem ?? "").withCString { wrong in
                                        all.endings = (first, second, third)
                                        all.tidy_problem = wrong
                                        use(&all)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private func edited(_ kind: MwEdit.RawValue, _ text: String, _ number: Double) {
        switch MwEdit(rawValue: kind) {
        case MW_SET_KEY:
            choices.key = Int32(number)
            mw_keys_choose(choices.key)
        case MW_SET_MICROPHONE: choices.microphone = text
        case MW_SET_TAIL: choices.tail = number
        case MW_SET_START: mw_set_opens_at_start(number != 0)
        case MW_SET_UPDATES: mw_updates_set_checks(number != 0)
        case MW_SET_QUIETENS: choices.quietens = number != 0
        case MW_SET_KEEPS_DAY:
            choices.keepsDay = number != 0
            if !choices.keepsDay { Task { [diary] in try? await diary.deleteAll() } }
        case MW_ADD_WORD: change { $0.add(text) }
        case MW_REMOVE_WORD: change { $0.remove(word: text) }
        case MW_REMOVE_FIX: if let fix = book.fixes.first(where: { $0.heard == text }) { change { $0.remove(fix: fix) } }
        case MW_TRY_AGAIN: tryAgain()
        case MW_SET_TIDIES: changeTidying { $0.isOn = number != 0 }
        case MW_SET_MAKER: changeTidying { $0.choose(Maker.allCases[Int(number)]) }
        case MW_ADD_KEY: Task { await addKey(text.trimmingCharacters(in: .whitespacesAndNewlines)) }
        case MW_REMOVE_KEY:
            let maker = Maker.allCases[Int(number)]
            mw_secret_remove(maker.name)
            changeTidying { $0.remove(maker) }
        default: break
        }
    }
}
