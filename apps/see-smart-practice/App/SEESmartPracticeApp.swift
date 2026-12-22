import SwiftUI
import GoogleMobileAds

@main
struct SEESmartPracticeApp: App {
    @StateObject private var store = StudyStore()

    init() {
        GADMobileAds.sharedInstance().start(completionHandler: nil)
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(store)
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $selectedTab) {
                HomeView(selectedTab: $selectedTab)
                    .tabItem {
                        Label("Home", systemImage: "house.fill")
                    }
                    .tag(0)

                SubjectsView()
                    .tabItem {
                        Label("Subjects", systemImage: "books.vertical.fill")
                    }
                    .tag(1)

                ModelSetsView()
                    .tabItem {
                        Label("Model Sets", systemImage: "timer")
                    }
                    .tag(2)

                StudyProgressView()
                    .tabItem {
                        Label("Progress", systemImage: "chart.bar.fill")
                    }
                    .tag(3)
            }
            .tint(AppTheme.navyMid)

            BannerAdContainer()
        }
    }
}
