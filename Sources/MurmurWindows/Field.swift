import CWindows

/// The text box being typed in. Other apps can answer slowly, so this never runs on the window thread.
actor Field {
    static let longest: Int32 = 20_000
    private let field: UnsafeMutableRawPointer

    private init(_ field: sending UnsafeMutableRawPointer) { self.field = field }
    isolated deinit { mw_field_free(field) }

    struct Look: Sendable {
        var field: Field?
        var isPassword = false
        var before: Character?
    }

    @concurrent static func focused() async -> Look {
        var isPassword = false
        guard let found = mw_field_focused(&isPassword) else { return Look(isPassword: isPassword) }
        let before = taken(mw_field_before_cursor(found))?.last
        return Look(field: Field(found), before: before)
    }

    var text: String? { taken(mw_field_text(field, Self.longest)) }
}
