import GoogleMobileAds
import SwiftUI

@main
struct KoreanEPSTOPIKPrepApp: App {
    @StateObject private var progressStore = ProgressStore()
    @StateObject private var speechService = SpeechService.shared

    init() {
        GADMobileAds.sharedInstance().start(completionHandler: nil)

        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = UIColor(red: 11/255, green: 41/255, blue: 66/255, alpha: 1)
        navAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance
        UINavigationBar.appearance().tintColor = UIColor(red: 228/255, green: 168/255, blue: 41/255, alpha: 1)

        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = .white
        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(progressStore)
                .environmentObject(speechService)
                .tint(AppTheme.navy)
        }
    }
}
