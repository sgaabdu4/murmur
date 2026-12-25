/// Follows a text box after a dictation and decides when what it holds is a finished edit.
public struct EditWatch: Sendable {
    public enum Step: Equatable, Sendable {
        case wait
        case compare(String)
        case finish(String)
    }

    public static let looksPerSecond = 4
    private static let settledAfter = 8
    private static let goneAfter = 4

    private let typed: String
    private var last: String
    private var steady: String
    private var same = 0
    private var gone = 0

    public init(typed: String) {
        self.typed = typed
        last = typed
        steady = typed
    }

    public var ending: String { steady }

    /// After a message is sent, the box can hold its grey hint or the next message, so only text that is still the dictation counts.
    public mutating func saw(_ now: String?) -> Step {
        guard let now, now == last || ChangeFinder.holds(typed, in: now) else {
            gone += 1
            return gone == Self.goneAfter ? .finish(steady) : .wait
        }
        gone = 0
        same = now == last ? same + 1 : 0
        last = now
        if same > 0 { steady = now }
        return same == Self.settledAfter ? .compare(now) : .wait
    }
}
