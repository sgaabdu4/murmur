import CWindows
import MurmurCore

/// Mutes other apps playing through the speakers while someone talks, and unmutes the same ones afterwards, even after a crash.
@Screen
final class Quieter {
    private let store: Store

    init(store: Store) { self.store = store }

    func quieten() {
        guard store.choices.quietens ?? true, store.choices.quietened == nil, OtherSounds.windowsReaches(formFactor: mw_output_form_factor()),
            let names = taken(mw_quiet_others()), !names.isEmpty
        else { return }
        store.choices.quietened = names
    }

    func restore() {
        guard let names = store.choices.quietened else { return }
        mw_unquiet(names)
        store.choices.quietened = nil
    }
}
