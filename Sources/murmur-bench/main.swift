import AVFoundation
import AppKit
import Darwin
import MurmurCore
import MurmurSpeech
import Synchronization

func memoryMB() -> Int {
    var info = rusage_info_v4()
    let result = withUnsafeMutablePointer(to: &info) {
        $0.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { proc_pid_rusage(getpid(), RUSAGE_INFO_V4, $0) }
    }
    return result == 0 ? Int(info.ri_phys_footprint / 1_048_576) : -1
}

struct Case { var kind, split, wanted: String }

func plainWords(_ text: String) -> [String] {
    text.lowercased().split(whereSeparator: \.isWhitespace)
        .map { $0.trimmingCharacters(in: CharacterSet(charactersIn: ",.;:!?…،")) }.filter { !$0.isEmpty }
}

func wrongWords(_ wanted: [String], _ got: [String]) -> Int {
    var row = Array(0...got.count)
    for (i, x) in wanted.enumerated() {
        var next = [i + 1]
        for (j, y) in got.enumerated() { next.append(min(row[j + 1] + 1, next[j] + 1, row[j] + (x == y ? 0 : 1))) }
        row = next
    }
    return row[got.count]
}

var everyday: [String: Bool] = [:]

@MainActor func isEveryday(_ word: String) -> Bool {
    if let known = everyday[word] { return known }
    let isKnown = NSSpellChecker.shared
        .checkSpelling(of: word, startingAt: 0, language: "en_GB", wrap: false, inSpellDocumentWithTag: 0, wordCount: nil).location == NSNotFound
    everyday[word] = isKnown
    return isKnown
}

let args = Array(CommandLine.arguments.dropFirst())
if args.first?.hasPrefix("corrections") == true {
    try await correctionsCommand(args)
    exit(0)
}
let ears = Ears.chosen(ProcessInfo.processInfo.environment["EARS"])
var tuning = Tuning.best(for: ears)
let settings = ProcessInfo.processInfo.environment
if let quiet = settings["QUIET"].flatMap(Double.init) { tuning.quietAround = quiet }
let names = settings["WORDS"]?.components(separatedBy: ",") ?? ["Claude", "Codex", "Abid", "Abdul", "Gafoor"]
guard args.count >= 3 else {
    print("murmur-bench hear AUDIO_FOLDER HEARD.json [gain] [silence seconds around it]\nmurmur-bench write HEARD.json WRITTEN.json\nmurmur-bench scan TEXT.txt WORD,WORD\nmurmur-bench replay DAY_FOLDER WORDS.json\nmurmur-bench tidy anthropic|openAI SAID.json WROTE.json (the key comes from the environment)\nmurmur-bench listen AUDIO_FOLDER HEARD.json (the key comes from GEMINI_API_KEY)\nmurmur-bench score CASES.tsv HEARD.json [show]")
    exit(2)
}

if args[0] == "hear" {
    let clock = ContinuousClock()
    let gain = args.count > 3 ? Float(args[3])! : 1
    let silence = [Float](repeating: 0, count: args.count > 4 ? Int(Double(args[4])! * Double(Sound.rate)) : 0)
    let transcriber = Transcriber(ears: ears, tuning: tuning)
    print("before loading: \(memoryMB()) MB")
    print("loading took \(try await clock.measure { try await transcriber.load() }), now \(memoryMB()) MB")
    var heard: [String: String] = [:]
    var times: [Duration] = []
    let files = try FileManager.default.contentsOfDirectory(at: URL(filePath: args[1]), includingPropertiesForKeys: nil)
    for file in files.filter({ $0.pathExtension == "wav" }).sorted(by: { $0.path < $1.path }) {
        let audio = silence + (try Diary.read(file).map { $0 * gain }) + silence
        times.append(
            try await clock.measure {
                heard[file.lastPathComponent] = try await transcriber.transcribe(audio, words: names).text
            })
    }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    try encoder.encode(heard).write(to: URL(filePath: args[2]))
    times.sort()
    print("second looks: \(await transcriber.secondLooks)")
    print("\(heard.count) clips, middle time \(times[times.count / 2]), slowest \(times.last!), now \(memoryMB()) MB")
    await transcriber.unload()
    try await Task.sleep(for: .seconds(2))
    print("after unloading: \(memoryMB()) MB")
} else if args[0] == "listen" {
    let key = settings["GEMINI_API_KEY"]!
    let spent = Mutex(0.0)
    let tidy = Tidy(send: Web.send, spent: { _, dollars in spent.withLock { $0 += dollars } }), transcriber = Transcriber(ears: ears, tuning: tuning)
    guard case .model(let model) = await tidy.newest(for: .google, key: key) else { exit(1) }
    try await transcriber.load()
    var book = WordBook(words: names)
    book.ownNames = Set(NSFullUserName().split(separator: " ").map(String.init))
    var all: [String: [String]] = [:]
    var sent: [Duration] = [], kept: [Duration] = []
    let files = try FileManager.default.contentsOfDirectory(at: URL(filePath: args[1]), includingPropertiesForKeys: nil)
    for file in files.filter({ $0.pathExtension == "wav" }).sorted(by: { $0.path < $1.path }) {
        let audio = try Diary.read(file), from = ContinuousClock.now
        let heard = try await transcriber.transcribe(audio, words: names).unsettled(by: book)
        let clean = { (text: String) in Cleaner.clean(text, book: book, isEverydayWord: { word in MainActor.assumeIsolated { isEveryday(word) } }) }
        let plain = clean(heard.text)
        let raw = heard.doubts?.isEmpty == true ? nil : await tidy.hear(audio, heard: heard, with: .google, model: model, key: key, names: names, everyday: heard.everydayWords { word in MainActor.assumeIsolated { isEveryday(word) } }, pack: Squeeze.pack)
        let outcome = raw.map { one in one.text.map { Tidy.settle(.tidied(clean($0)), for: plain) } ?? one }
        if raw == nil { kept.append(ContinuousClock.now - from) } else { sent.append(ContinuousClock.now - from) }
        all[file.lastPathComponent] = [plain, outcome?.text ?? plain, raw.map { "\($0)" } ?? "not sent"]
    }
    try JSONEncoder().encode(all).write(to: URL(filePath: args[2]))
    sent.sort()
    kept.sort()
    print("spent \(spent.withLock { $0 }) dollars")
    var taught = book
    for _ in 1...3 { for pair in all.values { taught.learnWords(from: pair[0], putRight: pair[1], isEverydayWord: isEveryday) } }
    print("would learn: \(taught.words.filter { !book.words.contains($0) })")
    print("\(model): sent \(sent.count) of \(all.count), middle time \(sent[sent.count / 2]), slowest \(sent.last!); not sent, middle time \(kept[kept.count / 2])")
} else if args[0] == "replay" {
    var book = try JSONDecoder().decode(WordBook.self, from: Data(contentsOf: URL(filePath: args[2])))
    book.ownNames = Set(NSFullUserName().split(separator: " ").map(String.init))
    let diary = Diary(folder: URL(filePath: args[1]))
    let transcriber = Transcriber(ears: ears, tuning: tuning)
    var clips = 0, same = 0, fixes = 0, fixed = 0
    for id in await diary.ids() {
        guard let entry = await diary.entry(id) else { continue }
        let heard = try await transcriber.transcribe(Diary.read(await diary.sound(id)), words: book.words)
        let writes = Cleaner.clean(heard.text, book: book, isEverydayWord: { word in MainActor.assumeIsolated { isEveryday(word) } })
        clips += 1
        same += writes == entry.wrote ? 1 : 0
        if writes != entry.wrote { print("\(id)\n  wrote then  \(entry.wrote)\n  writes now  \(writes)") }
        let now = " " + plainWords(writes).joined(separator: " ") + " "
        for fix in entry.fixes {
            let isRight = now.contains(" " + plainWords(fix.meant).joined(separator: " ") + " ")
            fixes += 1
            fixed += isRight ? 1 : 0
            print("\(id)  you changed \(fix.heard) to \(fix.meant): \(isRight ? "right now" : "still wrong")")
        }
    }
    print("\(clips) clips, \(same) written the same as before, \(fixed) of \(fixes) of your fixes now right")
} else if args[0] == "write" {
    let heard = try JSONDecoder().decode([String: String].self, from: Data(contentsOf: URL(filePath: args[1])))
    var book = WordBook(words: names)
    book.ownNames = Set(NSFullUserName().split(separator: " ").map(String.init))
    let written = heard.mapValues { Cleaner.clean($0, book: book, isEverydayWord: { word in MainActor.assumeIsolated { isEveryday(word) } }) }
    try JSONEncoder().encode(written).write(to: URL(filePath: args[2]))
} else if args[0] == "tidy" {
    let maker = Maker(rawValue: args[1])!
    let key = settings[maker == .anthropic ? "ANTHROPIC_API_KEY" : "OPENAI_API_KEY"]!
    let said = try JSONDecoder().decode([String].self, from: Data(contentsOf: URL(filePath: args[2])))
    let tidy = Tidy(send: Web.send)
    guard case .model(let model) = await tidy.newest(for: maker, key: key) else { exit(1) }
    var all: [[String]] = []
    var times: [Duration] = []
    for text in said {
        let from = ContinuousClock.now
        switch await tidy.tidy(text, with: maker, model: model, key: key, names: names) {
        case .tidied(let better): all.append([text, better, "tidied"])
        case .kept: all.append([text, text, "kept"])
        case .refused(let why): all.append([text, text, why])
        case .gone: all.append([text, text, "gone"])
        }
        times.append(ContinuousClock.now - from)
    }
    try JSONEncoder().encode(all).write(to: URL(filePath: args[3]))
    times.sort()
    print("\(model): \(all.count) texts, \(all.count { $0[2] == "tidied" }) tidied, middle time \(times[times.count / 2]), slowest \(times.last!)")
} else if args[0] == "scan" {
    let book = WordBook(words: args[2].components(separatedBy: ","))
    let lines = try String(contentsOfFile: args[1], encoding: .utf8).split(separator: "\n").map(String.init)
    var changed = 0
    for line in lines {
        let got = Cleaner.clean(line, book: book, isEverydayWord: { word in MainActor.assumeIsolated { isEveryday(word) } })
        guard plainWords(got) != plainWords(line) else { continue }
        changed += 1
        print("- \(line)\n+ \(got)")
    }
    print("\(changed) of \(lines.count) lines changed")
} else {
    let cases = try String(contentsOfFile: args[1], encoding: .utf8).split(separator: "\n").map { line in
        let parts = line.components(separatedBy: "\t")
        return Case(kind: parts[0], split: parts[1], wanted: parts[3])
    }
    let heard = try JSONDecoder().decode([String: String].self, from: Data(contentsOf: URL(filePath: args[2])))
    let show = args.count > 3 ? args[3] : ""
    var book = WordBook(words: names)
    book.ownNames = ["Abid", "Abdul", "Gafoor"]
    struct Tally { var clips = 0, right = 0, words = 0, wrong = 0, rawWrong = 0 }
    var tallies: [String: Tally] = [:]
    for (name, raw) in heard.sorted(by: { $0.key < $1.key }) {
        let test = cases[Int(name.prefix(3))!]
        let got = Cleaner.clean(raw, book: book, isEverydayWord: { word in MainActor.assumeIsolated { isEveryday(word) } })
        let wanted = plainWords(test.wanted)
        let wrong = wrongWords(wanted, plainWords(got))
        for key in ["\(test.split) \(test.kind)", "\(test.split) ALL"] {
            tallies[key, default: Tally()].clips += 1
            tallies[key]!.right += wrong == 0 ? 1 : 0
            tallies[key]!.words += wanted.count
            tallies[key]!.wrong += wrong
            tallies[key]!.rawWrong += wrongWords(wanted, plainWords(raw))
        }
        if wrong > 0, show == test.split { print("\(name)\n  heard  \(raw)\n  wrote  \(got)\n  wanted \(test.wanted)") }
    }
    for (key, t) in tallies.sorted(by: { $0.key < $1.key }) {
        let percent = { (n: Int) in String(format: "%5.1f%%", 100 * Double(n) / Double(t.words)) }
        print(key.padding(toLength: 22, withPad: " ", startingAt: 0), "right \(t.right)/\(t.clips)", " wrong words: model \(percent(t.rawWrong)), murmur \(percent(t.wrong))")
    }
}
