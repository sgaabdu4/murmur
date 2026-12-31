/// Follows a text box after a dictation and decides when what it holds is a finished edit.
public struct EditWatch: Sendable {
    public enum Step: Equatable, Sendable {
        case wait
        case compare(String)
        case finish(String)
    }

    private static let settledAfter = 2.0
    private static let goneAfter = 1.0
    private static let slowly = 0.25
    private static let quickly = 0.05
    private static let longestForQuick = 2000
    private static let typedOut = 0.15

    private let typed: String
    private var last: String
    private var steady: String
    private var sameFor = 0.0
    private var goneFor = 0.0
    private var changed = false
    private var shrank = false

    public init(typed: String) {
        self.typed = typed
        last = typed
        steady = typed
    }

    /// Text that changed a moment ago may still be missing its last key, and a half-typed word must not be learned.
    public var ending: String { !shrank && sameFor >= Self.typedOut ? last : steady }

    /// Looks more often while the text is changing, so an edit is seen even when it is sent at once.
    public var untilNextLook: Double {
        changed && goneFor == 0 && sameFor < Self.settledAfter && last.utf16.count <= Self.longestForQuick ? Self.quickly : Self.slowly
    }

    /// After a message is sent, the box can hold its grey hint or the next message, so only text that is still the dictation counts.
    public mutating func saw(_ now: String?, after seconds: Double = 0.25) -> Step {
        guard let now, now == last || ChangeFinder.holds(typed, in: now) else {
            goneFor += min(seconds, Self.slowly)
            return goneFor >= Self.goneAfter ? .finish(ending) : .wait
        }
        goneFor = 0
        guard now == last else {
            changed = true
            shrank = now.count < last.count
            sameFor = 0
            last = now
            return .wait
        }
        let before = sameFor
        sameFor += seconds
        if sameFor >= Self.slowly { (steady, shrank) = (now, false) }
        return before < Self.settledAfter && sameFor >= Self.settledAfter ? .compare(now) : .wait
    }
}
