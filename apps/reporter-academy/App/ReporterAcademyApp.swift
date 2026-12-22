import SwiftUI
import GoogleMobileAds

@main
struct ReporterAcademyApp: App {
    @StateObject private var store = AcademyStore()

    init() {
        GADMobileAds.sharedInstance().start(completionHandler: nil)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
