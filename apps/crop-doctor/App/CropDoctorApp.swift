import SwiftUI
import GoogleMobileAds

@main
struct CropDoctorApp: App {
    @StateObject private var store = AppStore()

    init() {
        GADMobileAds.sharedInstance().start(completionHandler: nil)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .tint(CDTheme.green)
        }
    }
}


struct ContentView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        VStack(spacing: 0) {
            TabView {
                LibraryView()
                    .tabItem { Label(store.t("पुस्तकालय", "Library"), systemImage: "book.fill") }
                DiagnoseView()
                    .tabItem { Label(store.t("लक्षण जाँच", "Diagnose"), systemImage: "magnifyingglass") }
                ToolsView()
                    .tabItem { Label(store.t("औजार", "Tools"), systemImage: "wrench.and.screwdriver.fill") }
                FieldLogView()
                    .tabItem { Label(store.t("डायरी", "Field Log"), systemImage: "square.and.pencil") }
                InfoView()
                    .tabItem { Label(store.t("जानकारी", "Info"), systemImage: "info.circle.fill") }
            }
            BannerAdContainer()
        }
    }
}
