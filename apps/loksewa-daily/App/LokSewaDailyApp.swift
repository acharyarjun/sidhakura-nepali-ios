import SwiftUI
import GoogleMobileAds

@main
struct LokSewaDailyApp: App {
    @StateObject private var store = StudyStore()

    init() {
        if !ProcessInfo.processInfo.arguments.contains("--uitesting") {
            GADMobileAds.sharedInstance().start(completionHandler: nil)
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .tint(Theme.crimson)
        }
    }
}
