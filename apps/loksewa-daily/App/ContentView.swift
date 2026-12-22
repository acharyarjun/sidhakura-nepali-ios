import SwiftUI

enum AppTab: Int, Hashable {
    case home = 0
    case affairs = 1
    case practice = 2
    case progress = 3
}

struct ContentView: View {
    @EnvironmentObject var store: StudyStore
    @State private var selectedTab: AppTab = .home
    @State private var practiceFilterPastOnly = false

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $selectedTab) {
                HomeView(
                    onOpenAffairs: { selectedTab = .affairs },
                    onOpenPractice: { pastOnly in
                        practiceFilterPastOnly = pastOnly
                        selectedTab = .practice
                    }
                )
                .tabItem {
                    Label(
                        store.language == .nepali ? "गृह" : "Home",
                        systemImage: "house.fill"
                    )
                }
                .tag(AppTab.home)

                CurrentAffairsView()
                    .tabItem {
                        Label(
                            store.language == .nepali ? "समसामयिक" : "Current Affairs",
                            systemImage: "newspaper.fill"
                        )
                    }
                    .tag(AppTab.affairs)

                PracticeView(pastOnlyFilter: $practiceFilterPastOnly)
                    .tabItem {
                        Label(
                            store.language == .nepali ? "अभ्यास" : "Practice",
                            systemImage: "checklist"
                        )
                    }
                    .tag(AppTab.practice)

                ProgressViewTab()
                    .tabItem {
                        Label(
                            store.language == .nepali ? "प्रगति" : "Progress",
                            systemImage: "chart.bar.fill"
                        )
                    }
                    .tag(AppTab.progress)
            }

            BannerAdContainer()
        }
    }
}
