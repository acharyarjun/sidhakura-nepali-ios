import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: KhataStore

    var body: some View {
        VStack(spacing: 0) {
            TabView {
                NavigationStack {
                    HomeView()
                }
                .tabItem {
                    Label(store.strings.tabKhata, systemImage: "book.closed.fill")
                }

                NavigationStack {
                    ReportsView()
                }
                .tabItem {
                    Label(store.strings.tabReports, systemImage: "chart.bar.fill")
                }

                NavigationStack {
                    SettingsView()
                }
                .tabItem {
                    Label(store.strings.tabSettings, systemImage: "gearshape.fill")
                }
            }
            .tint(Theme.emerald)

            BannerAdContainer()
        }
    }
}
