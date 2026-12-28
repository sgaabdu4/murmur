/// What someone chose about tidying. The keys themselves are kept somewhere safer, and only their endings are here.
public struct TidyChoice: Codable, Equatable, Sendable {
    public var isOn = true
    public private(set) var maker: Maker?
    public private(set) var endings: [Maker: String] = [:]

    public init() {}

    public var makers: [Maker] { Maker.allCases.filter { endings[$0] != nil } }
    public var active: Maker? { isOn ? maker : nil }

    public mutating func choose(_ maker: Maker) { if endings[maker] != nil { self.maker = maker } }

    public mutating func add(_ maker: Maker, key: String) {
        if endings.isEmpty { isOn = true }
        endings[maker] = String(key.suffix(4))
        self.maker = self.maker ?? maker
    }

    public mutating func remove(_ maker: Maker) {
        endings[maker] = nil
        if self.maker == maker { self.maker = makers.first }
    }
}
