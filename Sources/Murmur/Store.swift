import AppKit
import AVFoundation
import MurmurCore
import MurmurSpeech
import Observation
import ServiceManagement

enum TalkKey: String, CaseIterable, Identifiable {
    case rightOption, rightCommand, rightControl

    var id: String { rawValue }
    var name: String {
        switch self {
        case .rightOption: "Right Option"
        case .rightCommand: "Right Command"
        case .rightControl: "Right Control"
        }
    }
    var code: UInt16 {
        switch self {
        case .rightOption: 61
        case .rightCommand: 54
        case .rightControl: 62
        }
    }
    var mask: UInt {
        switch self {
        case .rightOption: 0x40
        case .rightCommand: 0x10
        case .rightControl: 0x2000
        }
    }
}

@Observable
final class Store {
    private(set) var book: WordBook
    var key: TalkKey { didSet { UserDefaults.standard.set(key.rawValue, forKey: "key") } }
    var microphone: String { didSet { UserDefaults.standard.set(microphone, forKey: "microphone") } }
    var tail: Double { didSet { UserDefaults.standard.set(tail, forKey: "tail") } }
    var quietens: Bool { didSet { UserDefaults.standard.set(quietens, forKey: "quietens") } }
    var keepsDay: Bool {
        didSet {
            UserDefaults.standard.set(keepsDay, forKey: "keepsDay")
            if !keepsDay { Task { try? await diary.deleteAll() } }
        }
    }
    var tidying: TidyChoice {
        didSet {
            UserDefaults.standard.set(try? JSONEncoder().encode(tidying), forKey: "tidying")
            if tidying != oldValue { tidyProblem = nil }
        }
    }
    var tidyProblem: String?
    @ObservationIgnored private lazy var tidy = Tidy(send: Web.send) { [weak self] maker, dollars in
        Task { @MainActor in self?.tidying.spend(dollars, on: maker) }
    }
    let diary = Diary(folder: Store.folder.appending(path: "last-day"))
    var opensAtLogin: Bool {
        didSet {
            guard opensAtLogin != oldValue else { return }
            try? opensAtLogin ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister()
        }
    }
    enum Speech: Equatable { case downloading(Double), preparing, ready, failed }
    var speech = Speech.preparing
    var problem: String?
    var tryAgain: () -> Void = {}
    var updates = Updates()

    static let folder = URL.applicationSupportDirectory.appending(path: "Murmur")
    private static let file = folder.appending(path: "words.json")

    init() {
        let defaults = UserDefaults.standard
        key = defaults.string(forKey: "key").flatMap(TalkKey.init) ?? .rightOption
        microphone = defaults.string(forKey: "microphone") ?? ""
        tail = defaults.object(forKey: "tail") as? Double ?? 1
        quietens = defaults.object(forKey: "quietens") as? Bool ?? true
        keepsDay = defaults.object(forKey: "keepsDay") as? Bool ?? true
        tidying = defaults.data(forKey: "tidying").flatMap { try? JSONDecoder().decode(TidyChoice.self, from: $0) } ?? TidyChoice()
        if !defaults.bool(forKey: "openedBefore") {
            try? SMAppService.mainApp.register()
            defaults.set(true, forKey: "openedBefore")
        }
        opensAtLogin = SMAppService.mainApp.status == .enabled
        if let data = try? Data(contentsOf: Self.file) {
            if let saved = try? JSONDecoder().decode(WordBook.self, from: data) {
                book = saved
            } else {
                try? data.write(to: Self.folder.appending(path: "words-unreadable.json"))
                book = WordBook(words: Self.firstWords())
                problem = "Your word list could not be read. A copy was kept as words-unreadable.json."
            }
        } else {
            book = WordBook(words: Self.firstWords())
            save()
        }
        book.ownNames = Set(Self.names)
    }

    private static let names = WordBook.names(in: NSFullUserName())

    func change(_ edit: (inout WordBook) -> Void) {
        edit(&book)
        save()
    }

    /// Says what is wrong, or nothing when the key works and is kept.
    func addKey(_ key: String) async -> String? {
        guard let maker = Maker(key: key) else { return "That does not look like an Anthropic, OpenAI or Gemini key." }
        let model: String
        switch await tidy.newest(for: maker, key: key) {
        case .model(let newest): model = newest
        case .problem(let why): return why
        }
        guard KeyBox.save(key, for: maker) else { return "The key could not be saved in your Keychain." }
        tidying.add(maker, key: key, model: model)
        return nil
    }

    func removeKey(_ maker: Maker) {
        KeyBox.remove(maker)
        tidying.remove(maker)
    }

    func tidied(_ text: String, heard: Heard, _ samples: [Float]) async -> Tidy.Outcome {
        guard let maker = tidying.active, !text.isEmpty else { return .kept }
        let heard = heard.unsettled(by: book)
        guard maker.listens ? heard.doubts?.isEmpty != true : Tidy.isWorthwhile(text) else {
            if maker.listens { learnWords(from: text, putRight: text) }
            return .kept
        }
        guard let key = await KeyBox.read(maker) else { return noted(.refused(Self.noKey(maker)), by: maker) }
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
        guard let maker = tidying.active, maker.listens, let model = tidying.models[maker], let key = await KeyBox.read(maker) else { return }
        await tidy.getReady(for: maker, model: model, key: key)
    }

    private nonisolated static func noKey(_ maker: Maker) -> String { "The \(maker.name) key is missing from your Keychain. Please add it again." }

    private func noted(_ outcome: Tidy.Outcome, by maker: Maker) -> Tidy.Outcome {
        if outcome == .gone || tidying.shouldLook(for: maker) { Task { await look(for: maker, isGone: outcome == .gone) } }
        switch outcome {
        case .tidied: tidyProblem = nil
        case .kept, .gone: break
        case .refused(let why): tidyProblem = why
        }
        return outcome
    }

    private func look(for maker: Maker, isGone: Bool) async {
        let problem = tidyProblem
        tidying.looked(for: maker)
        tidyProblem = problem
        guard let key = await KeyBox.read(maker) else { return }
        switch await tidy.newest(for: maker, key: key, using: isGone ? nil : tidying.models[maker]) {
        case .model(let newest): tidying.use(newest, for: maker)
        case .problem(let why): if isGone { tidyProblem = why }
        }
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
            try JSONEncoder().encode(book).write(to: Self.file, options: .atomic)
        } catch {
            problem = "Your word list could not be saved: \(error.localizedDescription)"
        }
    }

    private static func firstWords() -> [String] {
        let handy = URL.applicationSupportDirectory.appending(path: "com.pais.handy/settings_store.json")
        var words: [String] = []
        if let data = try? Data(contentsOf: handy), let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            words = ((json["settings"] as? [String: Any]) ?? json)["custom_words"] as? [String] ?? []
        }
        return (["Codex", "Claude"] + names + words).map { $0 == $0.lowercased() ? $0.prefix(1).uppercased() + $0.dropFirst() : $0 }
    }

    static func isEveryday(_ word: String) -> Bool {
        NSSpellChecker.shared.checkSpelling(
            of: word, startingAt: 0, language: "en_GB", wrap: false, inSpellDocumentWithTag: 0, wordCount: nil
        ).location == NSNotFound
    }

    static var microphones: [AVCaptureDevice] {
        AVCaptureDevice.DiscoverySession(deviceTypes: [.microphone], mediaType: .audio, position: .unspecified).devices
    }
}
