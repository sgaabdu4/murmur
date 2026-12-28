import Foundation

/// What someone chose about tidying. The keys themselves are kept somewhere safer, and only their endings are here.
public struct TidyChoice: Codable, Equatable, Sendable {
    public var isOn = true
    public private(set) var maker: Maker?
    public private(set) var endings: [Maker: String] = [:]

    public private(set) var models: [Maker: String] = [:]
    private var lookedAt: [Maker: Date] = [:]
    private var costs: [Maker: Double]?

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

    public mutating func spend(_ dollars: Double, on maker: Maker) { costs = (costs ?? [:]).merging([maker: dollars], uniquingKeysWith: +) }

    public struct MenuItem: Equatable, Sendable {
        public let maker: Maker
        public let title: String
        public let cost: String
        public let isUsed: Bool
    }
    public var menu: [MenuItem] {
        makers.map { maker in
            let spent = costs?[maker] ?? 0
            let cost = spent > 0 && spent < 0.01 ? "<$0.01" : String(format: "$%.2f", spent)
            return MenuItem(maker: maker, title: makers.count == 1 ? "Tidy with AI" : maker.model, cost: cost, isUsed: active == maker)
        }
    }
    /// Choosing the one in use turns tidying off.
    public mutating func pick(_ maker: Maker) {
        isOn = active != maker
        choose(maker)
    }

    public mutating func remove(_ maker: Maker) {
        endings[maker] = nil
        models[maker] = nil
        lookedAt[maker] = nil
        if self.maker == maker { self.maker = makers.first }
    }
}
