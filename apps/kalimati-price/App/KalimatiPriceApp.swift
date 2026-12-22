import SwiftUI
import GoogleMobileAds

@main
struct KalimatiPriceApp: App {
    @StateObject private var store = AppStore()

    init() {
        if !ProcessInfo.processInfo.arguments.contains("-UITesting") {
            GADMobileAds.sharedInstance().start(completionHandler: nil)
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(KPTheme.green)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: AppStore
    @State private var tab = 0

    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        TabView(selection: $tab) {
            tabScreen(BoardView(), title: ne ? "मूल्य" : "Prices")
                .tabItem { Label(ne ? "मूल्य" : "Prices", systemImage: "storefront") }.tag(0)
            tabScreen(BasketView(), title: ne ? "झोला" : "Basket")
                .tabItem { Label(ne ? "झोला" : "Basket", systemImage: "basket") }
                .badge(store.basket.count)
                .tag(1)
            tabScreen(WatchlistView(), title: ne ? "मनपर्ने" : "Watchlist")
                .tabItem { Label(ne ? "मनपर्ने" : "Watchlist", systemImage: "star") }.tag(2)
            tabScreen(SeasonView(), title: ne ? "मौसम" : "Season")
                .tabItem { Label(ne ? "मौसम" : "Season", systemImage: "calendar") }.tag(3)
            tabScreen(InfoView(), title: ne ? "जानकारी" : "Info")
                .tabItem { Label(ne ? "जानकारी" : "Info", systemImage: "info.circle") }.tag(4)
        }
        .task { await store.refresh() }
    }

    private func tabScreen<V: View>(_ content: V, title: String) -> some View {
        NavigationStack {
            content
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .navigationBarTrailing) { LanguageButton() } }
                .navigationDestination(for: String.self) { id in DetailView(id: id) }
                .safeAreaInset(edge: .bottom) { BannerAdContainer() }
        }
    }
}
