import Accelerate
import CoreML
import Foundation
import MurmurCore
import Synchronization

/// Splits a word into the pieces the speech model writes with.
struct Pieces: Sendable {
    private let ids: [String: Int]
    /// Pieces that carry on the word before them. A plain "s" is left out, so a name can still be a plural.
    let carryingOn: [Int]

    init(_ vocabulary: [Int: String]) {
        ids = Dictionary(vocabulary.filter { $0.key >= 512 || !$0.value.hasPrefix("<") }.map { ($0.value, $0.key) }, uniquingKeysWith: min)
        carryingOn = ids.filter { $0.key.first?.isLetter == true && $0.key != "s" }.map(\.value)
    }

    struct Piece: Sendable { var id: Int, letters: Int }

    /// Joins the pair the model learned first, again and again, until nothing more joins.
    func split(_ word: String) -> [Piece]? {
        var parts = ("\u{2581}" + word.replacingOccurrences(of: " ", with: "\u{2581}")).map(String.init)
        while let best = parts.indices.dropLast().compactMap({ i in ids[parts[i] + parts[i + 1]].map { (id: $0, at: i) } }).min(by: { ($0.id, $0.at) < ($1.id, $1.at) }) {
            parts[best.at] += parts.remove(at: best.at + 1)
        }
        let pieces = parts.compactMap { part in ids[part].map { Piece(id: $0, letters: part.filter { $0 != "\u{2581}" }.count) } }
        return pieces.count == parts.count ? pieces : nil
    }
}

/// Raises the score of a listed word's next piece while the model is choosing, so the sound still decides but a listed name wins a close call.
final class FavouringDecoder: MLModel, @unchecked Sendable {
    struct Strength: Sendable {
        var start: Float = 3, weak: Float = 4, strong: Float = 10
    }

    private let decoder: MLModel
    private let pieces: Pieces
    private let texts: [Int: String]
    private let strength: Strength
    private struct Word { var pieces: [Pieces.Piece], opens: Bool }
    private struct State {
        var words: [Word] = [], written: [ObjectIdentifier: [Int]] = [:]
        var stretches: [[Step]] = [], places: [ObjectIdentifier: Int] = [:]
    }
    private let state = Mutex(State())
    private static let sure = 3

    init(_ decoder: MLModel, vocabulary: [Int: String], strength: Strength = .init()) {
        self.decoder = decoder
        pieces = Pieces(vocabulary)
        texts = vocabulary
        self.strength = strength
        super.init()
    }

    override var modelDescription: MLModelDescription { decoder.modelDescription }
    override var configuration: MLModelConfiguration { decoder.configuration }

    func favour(_ words: [String]) {
        // "Codex" and "codecs" open with different pieces, so a small-letter spelling may finish the name too, but it never helps to start one.
        let split = words.flatMap { word in
            [pieces.split(word).map { Word(pieces: $0, opens: true) }, word.contains(" ") ? nil : pieces.split(word.lowercased()).map { Word(pieces: $0, opens: false) }].compactMap(\.self)
        }
        state.withLock { $0.words = split }
    }

    /// Everything chosen since this was last asked.
    func steps() -> [Step] {
        state.withLock { state in
            defer { (state.stretches, state.places) = ([], [:]) }
            return state.stretches.flatMap(\.self)
        }
    }

    /// The first few pieces only set the model up, so what it would have written there means nothing.
    private static let setUp = 4

    /// Sureness is read before a listed word gets any help.
    private func note(_ before: [Float], wrote after: [Float], at place: Int, in window: ObjectIdentifier) {
        let odds = vForce.exp(vDSP.add(-vDSP.maximum(before), before)), sum = vDSP.sum(odds)
        let isSure = 1 / sum >= Sureness.enough
        let choices = isSure ? [] : odds.indices.filter { odds[$0] / sum > 0.02 }.sorted { odds[$0] > odds[$1] }.prefix(5).map { texts[$0] ?? "" }
        let piece = texts[Int(vDSP.indexOfMaximum(after).0)] ?? ""
        state.withLock { state in
            let opens = place == Self.setUp || state.places[window] == nil
            if opens {
                state.stretches.append([])
                state.places[window] = state.stretches.count - 1
            }
            state.stretches[state.places[window]!].append(Step(piece: piece, sure: Double(1 / sum), choices: choices, opens: opens))
        }
    }

    override func prediction(from input: any MLFeatureProvider) throws -> any MLFeatureProvider {
        raise(try decoder.prediction(from: input), for: input)
    }

    override func prediction(from input: any MLFeatureProvider, options: MLPredictionOptions) throws -> any MLFeatureProvider {
        raise(try decoder.prediction(from: input, options: options), for: input)
    }

    private func raise(_ output: any MLFeatureProvider, for input: any MLFeatureProvider) -> any MLFeatureProvider {
        guard let id = input.featureValue(for: "input_id")?.multiArrayValue, let place = input.featureValue(for: "position_id")?.multiArrayValue else { return output }
        let at = place[0].intValue, window = ObjectIdentifier(id)
        let (raised, isWhole) = raises(after: remember(id[0].intValue, at: at, in: window))
        guard let scores = output.featureValue(for: "logits")?.multiArrayValue else { return output }
        let before = at < Self.setUp ? [] : MLShapedArray<Float>(converting: scores).scalars
        guard isWhole || !raised.isEmpty else {
            if !before.isEmpty { note(before, wrote: before, at: at, in: window) }
            return output
        }
        // "Hard Eng" was helped along, so it must not run on into "Hard Engine".
        if isWhole { for piece in pieces.carryingOn { scores[piece] = NSNumber(value: scores[piece].floatValue - strength.strong) } }
        for (piece, extra) in raised { scores[piece] = NSNumber(value: scores[piece].floatValue + extra) }
        if !before.isEmpty { note(before, wrote: MLShapedArray<Float>(converting: scores).scalars, at: at, in: window) }
        return Raised(base: output, scores: MLFeatureValue(multiArray: scores))
    }

    /// Long recordings are written in several windows at once, and each window has its own input array.
    private func remember(_ piece: Int, at place: Int, in window: ObjectIdentifier) -> [Int] {
        state.withLock { state in
            if place == 0 {
                if state.written.count > 32 { state.written = [:] }
                state.written[window] = []
            }
            state.written[window, default: []].append(piece)
            return state.written[window]!
        }
    }

    /// A word that opens with one or two letters gets no help to start, because "A" and "Co" open too many other words.
    private func raises(after written: [Int]) -> (raises: [Int: Float], isWhole: Bool) {
        var raises: [Int: Float] = [:], isWhole = false
        for word in state.withLock({ $0.words }) {
            let pieces = word.pieces
            if pieces.count > 1, written.suffix(pieces.count).elementsEqual(pieces.map(\.id)) { isWhole = true }
            for done in (word.opens ? 0 : 1)..<max(1, min(pieces.count, written.count + 1)) where written.suffix(done).elementsEqual(pieces.prefix(done).map(\.id)) {
                let letters = pieces.prefix(max(done, 1)).reduce(0) { $0 + $1.letters }
                let extra = done == 0 ? (letters >= Self.sure ? strength.start : 0) : (letters >= Self.sure ? strength.strong : strength.weak)
                guard extra > 0 else { continue }
                raises[pieces[done].id] = max(raises[pieces[done].id] ?? 0, extra)
            }
        }
        return (raises, isWhole)
    }

    private final class Raised: MLFeatureProvider {
        let base: any MLFeatureProvider, scores: MLFeatureValue
        init(base: any MLFeatureProvider, scores: MLFeatureValue) { (self.base, self.scores) = (base, scores) }
        var featureNames: Set<String> { base.featureNames }
        func featureValue(for name: String) -> MLFeatureValue? { name == "logits" ? scores : base.featureValue(for: name) }
    }
}
