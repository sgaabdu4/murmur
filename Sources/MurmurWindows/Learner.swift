import Foundation
import MurmurCore

@Screen
final class Learner {
    var learned: (WordBook.Fix) -> Void = { _ in }
    private let store: Store
    private var watches: [Task<Void, Never>] = []
    private static let lookEvery = Duration.milliseconds(300)
    private static let settledAfter = 7
    private static let watchFor = 1000
    private static let mostAtOnce = 4

    init(store: Store) { self.store = store }

    func watch(_ typed: String, clip: Int?) {
        if watches.count >= Self.mostAtOnce { watches.removeFirst().cancel() }
        watches.append(Task { [weak self] in
            guard let field = await Self.field(holding: typed) else { return }
            var last = typed
            var same = 0
            var counted: Set<String> = []
            for _ in 0..<Self.watchFor {
                try? await Task.sleep(for: Self.lookEvery)
                guard let self, !Task.isCancelled else { break }
                guard let now = await field.text, !now.isEmpty else { break }
                same = now == last ? same + 1 : 0
                last = now
                if same == Self.settledAfter { self.compare(typed, last, &counted, clip) }
            }
            self?.finish(typed, last, &counted, clip)
        })
    }

    /// Some apps only let their text be read a moment after the first ask, so keep trying for a few seconds.
    private static func field(holding typed: String) async -> Field? {
        for _ in 0..<8 {
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else { return nil }
            if let field = await Field.focused().field, let text = await field.text, squeezed(text).contains(squeezed(typed)) { return field }
        }
        return nil
    }

    private static func squeezed(_ text: String) -> String { text.split(whereSeparator: \.isWhitespace).joined(separator: " ") }

    private func compare(_ typed: String, _ now: String, _ counted: inout Set<String>, _ clip: Int?) {
        let changes = ChangeFinder.changes(typed: typed, now: now)
        if let clip { Task { [store] in try? await store.diary.add(fixes: changes, to: clip) } }
        for change in changes {
            guard counted.insert(change.heard + "\n" + change.meant).inserted else { continue }
            var fix: WordBook.Fix?
            store.change { fix = $0.learn(change, isEverydayWord: Store.isEveryday) }
            if let fix { learned(fix) }
        }
    }

    private func finish(_ typed: String, _ now: String, _ counted: inout Set<String>, _ clip: Int?) {
        compare(typed, now, &counted, clip)
        let changed = Set(counted.map { $0.components(separatedBy: "\n")[0].lowercased() })
        let kept = Set(typed.lowercased().split { !$0.isLetter && $0 != "'" }.map(String.init)).subtracting(changed)
        store.change { book in kept.forEach { book.keptAsTyped($0) } }
    }
}
