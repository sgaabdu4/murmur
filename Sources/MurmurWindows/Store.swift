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
    }

    private(set) var book: WordBook
    var choices: Choices { didSet { save(choices, "settings.json") } }
    var download: Double? { didSet { show() } }
    var problem: String? { didSet { show() } }
    var hasUpdates = false
    let diary = Diary(folder: Folder.url("last-day"))
    var tryAgain: () -> Void = {}

    init() {
        let saved = try? Data(contentsOf: Folder.url("settings.json"))
        choices = saved.flatMap { try? JSONDecoder().decode(Choices.self, from: $0) } ?? Choices()
        let isFirstTime = saved == nil
        let names = (taken(mw_user_name()) ?? "").split(separator: " ").map(String.init)
        let first = WordBook(words: ["Codex", "Claude"] + names.map { $0 == $0.lowercased() ? $0.prefix(1).uppercased() + $0.dropFirst() : $0 })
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
                        all.download = download ?? -1
                        all.problem = problem
                        all.words = words
                        all.fixes = fixes
                        use(&all)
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
        case MW_SET_KEEPS_DAY:
            choices.keepsDay = number != 0
            if !choices.keepsDay { Task { [diary] in try? await diary.deleteAll() } }
        case MW_ADD_WORD: change { $0.add(text) }
        case MW_REMOVE_WORD: change { $0.remove(word: text) }
        case MW_REMOVE_FIX: if let fix = book.fixes.first(where: { $0.heard == text }) { change { $0.remove(fix: fix) } }
        case MW_TRY_AGAIN: tryAgain()
        default: break
        }
    }
}
