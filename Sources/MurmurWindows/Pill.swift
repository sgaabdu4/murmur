import CWindows
import MurmurCore

@Screen
final class Pill {
    enum State: Equatable {
        case hidden, listening, finishing, working, done, notPasted
        case learned(WordBook.Fix)
        case message(String)
    }
    var state = State.hidden { didSet { show() } }
    private var levels = [Float](repeating: 0, count: 14)
    private var loudest: Float = 0.004

    func reset() {
        levels = [Float](repeating: 0, count: 14)
        loudest = 0.004
    }

    func heard(_ level: Float) {
        loudest = max(level, loudest * 0.995, 0.0015)
        levels.removeFirst()
        levels.append(min(1, (level / loudest).squareRoot()))
        mw_pill_levels(levels, 14)
    }

    private func show() {
        switch state {
        case .hidden: mw_pill_set(MW_PILL_HIDDEN, "")
        case .listening: mw_pill_set(MW_PILL_LISTENING, "")
        case .finishing: mw_pill_set(MW_PILL_FINISHING, "")
        case .working: mw_pill_set(MW_PILL_WORKING, "")
        case .done: mw_pill_set(MW_PILL_DONE, "Done")
        case .notPasted: mw_pill_set(MW_PILL_NOT_PASTED, "Paste with")
        case .learned(let fix): mw_pill_set(MW_PILL_LEARNED, "Learned " + fix.meant)
        case .message(let text): mw_pill_set(MW_PILL_MESSAGE, text)
        }
    }
}
