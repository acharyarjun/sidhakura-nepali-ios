import SwiftUI

@main
struct LocalServicesApp: App {
    @StateObject private var store = AppStore()

    init() {
        let args = ProcessInfo.processInfo.arguments
        if !args.contains("--uitesting") {
            ConsentAdsManager.shared.start()
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .tint(LSTheme.blue)
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var store: AppStore
    @State private var tab = 0

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $tab) {
                RatesView(tab: $tab)
                    .tabItem { Label(store.t("दर कार्ड", "Rates"), systemImage: "wrench.and.screwdriver.fill") }
                    .tag(0)
                EstimateView()
                    .tabItem { Label(store.t("अनुमान", "Estimate"), systemImage: "plus.forwardslash.minus") }
                    .tag(1)
                TechniciansView()
                    .tabItem { Label(store.t("मेरो मिस्त्री", "My Mistri"), systemImage: "person.crop.rectangle.stack.fill") }
                    .tag(2)
                HelpView()
                    .tabItem { Label(store.t("आपतकालीन", "Emergency"), systemImage: "phone.fill") }
                    .tag(3)
            }
            BannerAdContainer()
        }
    }
}
