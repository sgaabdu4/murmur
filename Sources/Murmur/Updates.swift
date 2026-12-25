import Foundation
import Sparkle

/// Only builds made for release carry an update address, so a build from source never replaces itself.
@Observable
final class Updates {
    private let controller: SPUStandardUpdaterController?
    var isOn: Bool { controller != nil }

    var checksByItself: Bool {
        didSet { controller?.updater.automaticallyChecksForUpdates = checksByItself }
    }

    init() {
        let isRelease = Bundle.main.object(forInfoDictionaryKey: "SUFeedURL") != nil
        controller = isRelease ? SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: nil, userDriverDelegate: nil) : nil
        checksByItself = controller?.updater.automaticallyChecksForUpdates ?? false
    }

    func check() { controller?.checkForUpdates(nil) }
}
