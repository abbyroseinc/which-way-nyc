import BackgroundTasks
import Foundation
import UserNotifications

/// Checks the MTA's public elevator list for the elevators on your trip. iOS decides when, usually no more than every 15 minutes, so this can be late.
enum LiftWatch {
    static let id = "io.github.abbyroseinc.whichway.lifts"
    private static let store = UserDefaults.standard

    static func keep(_ lifts: [String]) { store.set(lifts, forKey: "lifts"); store.set(Date().timeIntervalSince1970, forKey: "liftsAt"); if lifts.isEmpty { store.removeObject(forKey: "told") } else { schedule() } }
    static func register() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: id, using: nil) { task in
            schedule()
            let work = Task { await check(); task.setTaskCompleted(success: true) }
            task.expirationHandler = { work.cancel() }
        }
    }
    static func schedule() {
        guard let l = store.stringArray(forKey: "lifts"), !l.isEmpty, Date().timeIntervalSince1970 - store.double(forKey: "liftsAt") < 6 * 3600 else { return }
        let r = BGAppRefreshTaskRequest(identifier: id)
        r.earliestBeginDate = Date(timeIntervalSinceNow: 600)
        try? BGTaskScheduler.shared.submit(r)
    }
    struct Outage: Decodable { let equipment: String; let isupcomingoutage: String; let serving: String? }
    static func check() async {
        guard let url = URL(string: "https://api-endpoint.mta.info/Dataservice/mtagtfsfeeds/nyct%2Fnyct_ene.json"), let (data, r) = try? await URLSession.shared.data(from: url), (r as? HTTPURLResponse)?.statusCode == 200, data.count < 4_000_000, let list = try? JSONDecoder().decode([Outage].self, from: data) else { return }
        let mine = Dictionary((store.stringArray(forKey: "lifts") ?? []).compactMap { s -> (String, String)? in let p = s.split(separator: "|", maxSplits: 1).map(String.init); return p.count == 2 ? (p[0], p[1]) : nil }, uniquingKeysWith: { a, _ in a })
        let out = list.filter { $0.isupcomingoutage != "Y" && mine[$0.equipment] != nil }, first = store.object(forKey: "told") == nil
        var told = Set(store.stringArray(forKey: "told") ?? [])
        for o in out where !told.contains(o.equipment) {
            told.insert(o.equipment)
            if first { continue }        // already broken when the trip was planned
            let c = UNMutableNotificationContent()
            c.title = "Elevator out at \(mine[o.equipment] ?? "your station")"
            c.body = String((o.serving ?? "").prefix(120)) + ". Open Which way and tap Plan B."
            c.sound = .default
            try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "lift-" + o.equipment, content: c, trigger: nil))
        }
        store.set(Array(told), forKey: "told")
    }
}
