import Foundation

/// What someone chose about tidying. The keys themselves are kept somewhere safer, and only their endings are here.
public struct TidyChoice: Codable, Equatable, Sendable {
    public var isOn = true
    public private(set) var maker: Maker?
    public private(set) var endings: [Maker: String] = [:]

    public private(set) var models: [Maker: String] = [:]
    private var lookedAt: [Maker: Date] = [:]

    public init() {}

    public var makers: [Maker] { Maker.allCases.filter { endings[$0] != nil } }
    public var active: Maker? { isOn ? maker : nil }

    public mutating func choose(_ maker: Maker) { if endings[maker] != nil { self.maker = maker } }

    public mutating func add(_ maker: Maker, key: String, model: String, now: Date = .now) {
        if endings.isEmpty { isOn = true }
        endings[maker] = String(key.suffix(4))
        self.maker = self.maker ?? maker
        use(model, for: maker)
        looked(for: maker, now: now)
    }

    public mutating func use(_ model: String, for maker: Maker) { if endings[maker] != nil { models[maker] = model } }

    /// A newer model is looked for once a day.
    public func shouldLook(for maker: Maker, now: Date = .now) -> Bool { lookedAt[maker].map { abs(now.timeIntervalSince($0)) > 86_400 } ?? true }
    public mutating func looked(for maker: Maker, now: Date = .now) { lookedAt[maker] = now }

    public mutating func remove(_ maker: Maker) {
        endings[maker] = nil
        models[maker] = nil
        lookedAt[maker] = nil
        if self.maker == maker { self.maker = makers.first }
    }
}
