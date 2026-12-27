import ActivityKit
import Foundation

/// The running trip, as the web app hands it over. Everything is checked before it is used.
struct Trip: Codable, Equatable {
    struct Leg: Codable, Equatable { var line: String; var color: String; var stops: [String]; var at: [Int] }
    var on: Bool
    var n: Int
    var legs: [Leg]
    var lifts: [String]

    static func read(_ text: String) -> Trip? {
        guard text.utf8.count < 60_000, let t = try? JSONDecoder().decode(Trip.self, from: Data(text.utf8)), (1...8).contains(t.legs.count), t.legs.indices.contains(t.n), t.lifts.count <= 30 else { return nil }
        let now = Int(Date().timeIntervalSince1970)
        for l in t.legs where l.stops.count < 2 || l.stops.count > 120 || l.stops.count != l.at.count || l.line.count > 12 || l.stops.contains(where: { $0.count > 80 }) || l.at.contains(where: { abs($0 - now) > 172_800 }) { return nil }
        return t
    }
    var leg: Leg { legs[n] }
    var last: Bool { n == legs.count - 1 }
}

struct TripAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var line: String
        var color: String
        var getOff: String
        var start: Date
        var arrive: Date
        var stops: Int
        var change: Bool
        var final: Date
    }
    var to: String
}
