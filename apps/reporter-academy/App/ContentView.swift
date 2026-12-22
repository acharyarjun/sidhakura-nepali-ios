import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: AcademyStore

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $store.selectedTab) {
                HomeView()
                    .tabItem {
                        Label("गृह · Home", systemImage: "house.fill")
                    }
                    .tag(AppTab.home)

                ModulesView()
                    .tabItem {
                        Label("पाठ्यक्रम", systemImage: "books.vertical.fill")
                    }
                    .tag(AppTab.modules)

                FieldKitView()
                    .tabItem {
                        Label("फिल्ड किट", systemImage: "checklist")
                    }
                    .tag(AppTab.fieldKit)

                QuizCertificateView()
                    .tabItem {
                        Label("परीक्षा", systemImage: "rosette")
                    }
                    .tag(AppTab.quiz)
            }
            .tint(AcademyTheme.crimson)

            BannerAdContainer()
        }
    }
}
