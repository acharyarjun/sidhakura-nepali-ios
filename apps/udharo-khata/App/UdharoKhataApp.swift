import SwiftUI
import GoogleMobileAds

@main
struct UdharoKhataApp: App {
    @StateObject private var store = KhataStore()

    init() {
        if !ProcessInfo.processInfo.arguments.contains("--uitesting") {
            GADMobileAds.sharedInstance().start(completionHandler: nil)
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
