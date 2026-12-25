import CWindows
import Foundation

/// Takes over text made by the Windows code, and frees it.
func taken(_ text: UnsafeMutablePointer<CChar>?) -> String? {
    guard let text else { return nil }
    defer { mw_free(text) }
    return String(cString: text)
}

struct Problem: Error { var text: String }

enum Folder {
    static let app = taken(mw_app_folder()) ?? "."
    static let data = taken(mw_data_folder()) ?? app
    static func url(_ path: String) -> URL { URL(filePath: data + "\\" + path) }
}
