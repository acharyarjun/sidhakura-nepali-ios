import SwiftUI
import GoogleMobileAds

@main
struct TuitionManagerApp: App {
    @StateObject private var store = TuitionStore()

    init() {
        if !ProcessInfo.processInfo.arguments.contains("--uitesting") {
            GADMobileAds.sharedInstance().start(completionHandler: nil)
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(Theme.indigo)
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
    @EnvironmentObject var store: TuitionStore
    @State private var tab = 0

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $tab) {
                HomeView(tab: $tab)
                    .tabItem { Label(t("home"), systemImage: "house.fill") }.tag(0)
                BatchesView()
                    .tabItem { Label(t("batches"), systemImage: "rectangle.stack.fill") }.tag(1)
                StudentsView(batchFilter: nil)
                    .tabItem { Label(t("students"), systemImage: "person.2.fill") }.tag(2)
                AttendanceView()
                    .tabItem { Label(t("attendance"), systemImage: "checkmark.circle.fill") }.tag(3)
                FeesView()
                    .tabItem { Label(t("fees"), systemImage: "banknote.fill") }.tag(4)
                MoreView()
                    .tabItem { Label(t("more"), systemImage: "ellipsis.circle.fill") }.tag(5)
            }
            .accessibilityIdentifier("mainTabs")
            BannerAdContainer()
        }
    }

    private func t(_ k: String) -> String { L.t(k, store.language) }
}

/// Adds the bilingual toggle to a navigation bar.
struct LanguageToggle: View {
    @EnvironmentObject var store: TuitionStore
    var body: some View {
        Button(store.language == .nepali ? "EN" : "नेपाली") {
            store.language = store.language == .nepali ? .english : .nepali
        }
        .fontWeight(.bold)
        .accessibilityIdentifier("languageToggle")
    }
}
