import ActivityKit
import SwiftUI
import WidgetKit

private extension Color {
    init(hex: String) { let v = UInt32(hex, radix: 16) ?? 0x6E7277; self.init(red: Double(v >> 16 & 255) / 255, green: Double(v >> 8 & 255) / 255, blue: Double(v & 255) / 255) }
}
private struct Bullet: View {
    let s: TripAttributes.ContentState
    var body: some View {
        let bright = ["FCCC0A", "F6BC26", "FFD411", "65C100", "FF9900"].contains(s.color.uppercased())
        Text(s.line).font(.system(size: 16, weight: .bold)).lineLimit(1).minimumScaleFactor(0.6).foregroundStyle(bright ? .black : .white).padding(.horizontal, s.line.count > 1 ? 9 : 0).frame(minWidth: 32, minHeight: 32).background(Color(hex: s.color), in: Capsule())
    }
}
private struct Countdown: View {
    let to: Date
    var body: some View { Text(timerInterval: Date.now...max(to, Date.now.addingTimeInterval(1)), countsDown: true).monospacedDigit().multilineTextAlignment(.trailing) }
}
struct TripLive: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TripAttributes.self) { c in
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Bullet(s: c.state)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(c.state.change ? "Change at" : "Get off at").font(.subheadline).foregroundStyle(.secondary)
                        Text(c.state.getOff).font(.headline).lineLimit(1).minimumScaleFactor(0.8)
                    }
                    Spacer(minLength: 8)
                    Countdown(to: c.state.arrive).font(.title2.weight(.semibold)).frame(width: 84, alignment: .trailing)
                }
                ProgressView(timerInterval: c.state.start...c.state.arrive, countsDown: false, label: { EmptyView() }, currentValueLabel: { EmptyView() }).tint(Color(hex: c.state.color))
                HStack {
                    Text("\(c.state.stops) stop\(c.state.stops == 1 ? "" : "s")")
                    Spacer()
                    Text("\(c.attributes.to) \(c.state.final.formatted(date: .omitted, time: .shortened))").lineLimit(1)
                }.font(.footnote).foregroundStyle(.secondary)
            }.padding(16)
        } dynamicIsland: { c in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { Bullet(s: c.state) }
                DynamicIslandExpandedRegion(.trailing) { Countdown(to: c.state.arrive).font(.title3.weight(.semibold)).frame(width: 70) }
                DynamicIslandExpandedRegion(.bottom) { Text("\(c.state.change ? "Change at" : "Get off at") \(c.state.getOff)").font(.headline).lineLimit(1) }
            } compactLeading: { Text(c.state.line).font(.caption.bold()).lineLimit(1) } compactTrailing: { Countdown(to: c.state.arrive).font(.caption).frame(width: 44) } minimal: { Image(systemName: "tram.fill") }
        }
    }
}
@main
struct LiveBundle: WidgetBundle { var body: some Widget { TripLive() } }
