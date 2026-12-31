import Foundation
import MurmurCore
#if canImport(NaturalLanguage)
import NaturalLanguage
#endif

struct Pair: Codable { var said: String; var clean: String }

func readPairs(_ path: String) throws -> [Pair] {
    try JSONDecoder().decode([Pair].self, from: Data(contentsOf: URL(filePath: path))).map { pair in
        let tidy = { (text: String) in text.replacingOccurrences(of: " ([.,?!;:])", with: "$1", options: .regularExpression) }
        return Pair(said: tidy(pair.said), clean: tidy(pair.clean))
    }
}

func plainKeys(_ text: String) -> [String] {
    text.lowercased().replacingOccurrences(of: "’", with: "'").split { !$0.isLetter && !$0.isNumber && $0 != "'" }.map(String.init)
}

func editDistance(_ a: [String], _ b: [String]) -> Int {
    var row = Array(0...b.count)
    for (i, x) in a.enumerated() {
        var previous = row[0]
        row[0] = i + 1
        for (j, y) in b.enumerated() {
            let here = row[j + 1]
            row[j + 1] = min(row[j] + 1, row[j + 1] + 1, previous + (x == y ? 0 : 1))
            previous = here
        }
    }
    return row[b.count]
}

#if canImport(NaturalLanguage)
/// The word kinds Apple's tagger gives most often, so that other computers can use them without it.
func writeKinds(to path: String, from sets: [String]) throws {
    let codes: [NLTag: UInt8] = [.noun: 1, .verb: 2, .adjective: 3, .adverb: 4, .pronoun: 5, .determiner: 6, .preposition: 7, .conjunction: 8,
        .number: 9, .particle: 11, .interjection: 12]
    var counts: [String: [UInt8: Int]] = [:]
    let tagger = NLTagger(tagSchemes: [.lexicalClass])
    for set in sets {
        for pair in try readPairs(set) {
            for text in [pair.said, pair.clean] {
                tagger.string = text
                tagger.enumerateTags(in: text.startIndex..<text.endIndex, unit: .word, scheme: .lexicalClass, options: [.omitWhitespace, .omitPunctuation, .joinContractions]) { tag, range in
                    let key = text[range].lowercased().replacingOccurrences(of: "’", with: "'")
                    if let tag, let code = codes[tag], key.contains(where: \.isLetter) { counts[key, default: [:]][code, default: 0] += 1 }
                    return true
                }
            }
        }
    }
    let lines = counts.filter { $0.value.values.reduce(0, +) >= 2 }.sorted { $0.key < $1.key }.map { key, kinds in
        "\(key) \(kinds.max { $0.value < $1.value || ($0.value == $1.value && $0.key > $1.key) }!.key)"
    }
    try lines.joined(separator: "\n").write(toFile: path, atomically: true, encoding: .utf8)
    print("\(lines.count) words")
}

#else
func writeKinds(to path: String, from sets: [String]) throws { print("Needs Apple's tagger.") }
#endif

func correctionsCommand(_ args: [String]) async throws {
    switch args[0] {
    case "corrections-kinds":
        try writeKinds(to: args[1], from: Array(args.dropFirst(2)))
    default:
        let mode = args[1]
        let show = ProcessInfo.processInfo.environment["SHOW"].flatMap(Int.init) ?? 0
        var outputs: [String: [String]] = [:]
        for set in args.dropFirst(2) {
            let pairs = try readPairs(set)
            var fixed = 0, changed = 0, worse = 0, better = 0, errors = 0, base = 0, words = 0, normal = 0, damaged = 0, shown = 0
            var written: [String] = []
            for pair in pairs {
                let input = Fillers.clean(pair.said), wanted = plainKeys(Fillers.clean(pair.clean))
                let output = mode == "none" ? input : Corrections.clean(input)
                written.append(output)
                let e = editDistance(plainKeys(output), wanted), b = editDistance(plainKeys(input), wanted)
                words += wanted.count
                errors += e
                base += b
                fixed += e == 0 ? 1 : 0
                worse += e > b ? 1 : 0
                better += e < b ? 1 : 0
                let isChanged = plainKeys(output) != plainKeys(input)
                changed += isChanged ? 1 : 0
                if b == 0 {
                    normal += 1
                    damaged += isChanged ? 1 : 0
                }
                if show > shown, e > b || (e > 0 && ProcessInfo.processInfo.environment["MISSES"] != nil) {
                    shown += 1
                    print("   said  \(input)\n   wrote \(output)\n   want  \(pair.clean)")
                }
            }
            outputs[set] = written
            let percent = { (n: Int) in String(format: "%.1f%%", 100 * Double(n) / Double(max(words, 1))) }
            let name = URL(filePath: set).deletingPathExtension().lastPathComponent.padding(toLength: 20, withPad: " ", startingAt: 0)
            print("\(name) \(pairs.count) said: fully right \(fixed), better \(better), worse \(worse) | wrong words \(percent(errors)) from \(percent(base)) | normal ones changed \(damaged) of \(normal)")
        }
        if let out = ProcessInfo.processInfo.environment["OUT"] {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys]
            try encoder.encode(outputs.mapKeys { URL(filePath: $0).lastPathComponent }).write(to: URL(filePath: out))
        }
    }
}

extension Dictionary {
    func mapKeys<T: Hashable>(_ transform: (Key) -> T) -> [T: Value] { Dictionary<T, Value>(uniqueKeysWithValues: map { (transform($0.key), $0.value) }) }
}
