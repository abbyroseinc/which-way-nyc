import BackgroundTasks
import SwiftUI
import UserNotifications

@main
struct WhichWayApp: App {
    @UIApplicationDelegateAdaptor(Delegate.self) private var delegate
    @Environment(\.scenePhase) private var phase
    var body: some Scene {
        WindowGroup {
            WebScreen().ignoresSafeArea().background(Color(red: 0.06, green: 0.09, blue: 0.11))
        }
        .onChange(of: phase) { _, p in if p == .background { LiftWatch.schedule() } }
    }
}

final class Delegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ app: UIApplication, didFinishLaunchingWithOptions o: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        LiftWatch.register()
        return true
    }
    // the web page already beeps while the app is open
    func userNotificationCenter(_ c: UNUserNotificationCenter, willPresent n: UNNotification) async -> UNNotificationPresentationOptions { [.banner] }
}
