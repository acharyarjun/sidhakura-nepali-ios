import SwiftUI
import GoogleMobileAds

@main
struct WeddingNepalApp: App {
    @StateObject private var store = WeddingStore()

    init() {
        if !ProcessInfo.processInfo.arguments.contains("--uitesting") {
            ConsentAdsManager.shared.start()
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(Theme.crimson)
                .preferredColorScheme(colorScheme)
        }
    }

    private var colorScheme: ColorScheme? {
        switch store.theme {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: WeddingStore
    @State private var tab = 0

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $tab) {
                HomeView(tab: $tab)
                    .tabItem { Label(t("tabHome"), systemImage: "house.fill") }.tag(0)
                GuideView(tab: $tab)
                    .tabItem { Label(t("tabGuide"), systemImage: "building.2.fill") }.tag(1)
                CompareView()
                    .tabItem { Label(t("tabCompare"), systemImage: "rectangle.split.2x1.fill") }.tag(2)
                BudgetView()
                    .tabItem { Label(t("tabBudget"), systemImage: "banknote.fill") }.tag(3)
                PlanView()
                    .tabItem { Label(t("tabPlan"), systemImage: "checklist") }.tag(4)
                MoreView()
                    .tabItem { Label(t("tabMore"), systemImage: "ellipsis.circle.fill") }.tag(5)
            }
            .accessibilityIdentifier("mainTabs")
            BannerAdContainer()
        }
    }

    private func t(_ k: String) -> String { L.t(k, store.language) }
}

/// Adds the bilingual toggle to a navigation bar.
struct LanguageToggle: View {
    @EnvironmentObject var store: WeddingStore
    var body: some View {
        Button(store.language == .nepali ? "EN" : "नेपाली") {
            store.language = store.language == .nepali ? .english : .nepali
        }
        .fontWeight(.bold)
        .accessibilityIdentifier("languageToggle")
    }
}
