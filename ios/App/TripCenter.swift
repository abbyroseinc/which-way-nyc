import ActivityKit
import Foundation
import UserNotifications

/// Turns the running trip into alerts that work with the phone locked, and a live trip on the Lock Screen.
/// Alerts are set ahead of time from the predicted times, so they fire in a tunnel. The Apple Watch buzzes with them when the phone is locked.
actor TripCenter {
    static let shared = TripCenter()
    private let box = UNUserNotificationCenter.current()
    private var last: Trip?

    func update(_ t: Trip?) async {
        guard t != last else { return }
        last = t
        box.removePendingNotificationRequests(withIdentifiers: ["next", "off"])
        LiftWatch.keep(t?.lifts ?? [])
        guard let t, t.on else { if t == nil { await endLive() }; return }
        if await box.notificationSettings().authorizationStatus == .notDetermined { _ = try? await box.requestAuthorization(options: [.alert, .sound]) }
        for a in Self.alerts(t, now: Date()) { await add(a) }
        await live(t)
    }

    struct Alert: Equatable { var id: String; var title: String; var body: String; var at: Date }
    /// Pure, so it can be tested: one alert when the train leaves the stop before yours, one as it arrives.
    static func alerts(_ t: Trip, now: Date) -> [Alert] {
        let l = t.leg, end = l.stops.last!, k = l.at.count
        let arrive = Date(timeIntervalSince1970: TimeInterval(l.at[k - 1])), before = Date(timeIntervalSince1970: TimeInterval(l.at[k - 2]))
        let next = max(before, arrive.addingTimeInterval(-240)), then = t.last ? "Get off there." : "Change there to the \(t.legs[t.n + 1].line)."
        return [Alert(id: "next", title: "Next stop: \(end)", body: then, at: next), Alert(id: "off", title: "Get off here: \(end)", body: t.last ? "You have arrived." : "Change to the \(t.legs[t.n + 1].line).", at: arrive.addingTimeInterval(-15))].filter { $0.at > now.addingTimeInterval(3) }
    }
    private func add(_ a: Alert) async {
        let c = UNMutableNotificationContent()
        c.title = a.title; c.body = a.body; c.sound = .default; c.threadIdentifier = "trip"
        try? await box.add(UNNotificationRequest(identifier: a.id, content: c, trigger: UNTimeIntervalNotificationTrigger(timeInterval: max(1, a.at.timeIntervalSinceNow), repeats: false)))
    }

    private func live(_ t: Trip) async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let l = t.leg, d = { (s: Int) in Date(timeIntervalSince1970: TimeInterval(s)) }
        let start = d(l.at[0]), arrive = max(d(l.at.last!), start.addingTimeInterval(30))
        let s = TripAttributes.ContentState(line: l.line, color: l.color, getOff: l.stops.last!, start: start, arrive: arrive, stops: l.stops.count - 1, change: !t.last, final: d(t.legs.last!.at.last!))
        let c = ActivityContent(state: s, staleDate: arrive.addingTimeInterval(120))
        let to = t.legs.last!.stops.last!
        if let a = Activity<TripAttributes>.activities.first(where: { $0.attributes.to == to }) { await a.update(c) } else {
            await endLive()
            _ = try? Activity.request(attributes: TripAttributes(to: to), content: c)
        }
    }
    private func endLive() async { for a in Activity<TripAttributes>.activities { await a.end(nil, dismissalPolicy: .immediate) } }
}
