import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        TabView(selection: $store.selectedTab) {
            HomeView()
                .tabItem {
                    Label(store.lang == .ne ? "गृह" : "Home", systemImage: "house.fill")
                }
                .tag(0)

            PracticeView()
                .tabItem {
                    Label(store.lang == .ne ? "अभ्यास" : "Practice", systemImage: "book.fill")
                }
                .tag(1)

            MockExamView()
                .tabItem {
                    Label(store.lang == .ne ? "परीक्षा" : "Mock", systemImage: "timer")
                }
                .tag(2)

            SignsView()
                .tabItem {
                    Label(store.lang == .ne ? "चिन्ह" : "Signs", systemImage: "exclamationmark.triangle.fill")
                }
                .tag(3)

            TrialGuideView()
                .tabItem {
                    Label(store.lang == .ne ? "ट्रायल" : "Trial", systemImage: "bicycle")
                }
                .tag(4)
        }
        .tint(LikhitTheme.roadNavy)
    }
}
