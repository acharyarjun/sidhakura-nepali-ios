import SwiftUI

struct LanguageToggleButton: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        Button {
            store.toggleLanguage()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "globe")
                    .font(.caption.bold())
                Text(store.language.toggleLabel)
                    .font(.caption.bold())
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(AppTheme.emerald.opacity(0.14))
            .foregroundColor(AppTheme.emerald)
            .clipShape(Capsule())
        }
        .accessibilityIdentifier("language_toggle_button")
    }
}

struct ContentView: View {
    @EnvironmentObject private var store: AppStore

    private var lang: AppLanguage { store.language }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $store.selectedTab) {
                CheckContractView()
                    .tabItem {
                        Label(
                            lang == .nepali ? "जाँच" : "Check",
                            systemImage: "checkmark.shield.fill"
                        )
                    }
                    .tag(MainTab.check)

                ScanContractView()
                    .tabItem {
                        Label(
                            lang == .nepali ? "स्क्यान" : "Scan",
                            systemImage: "doc.text.viewfinder"
                        )
                    }
                    .tag(MainTab.scan)

                CountriesView()
                    .tabItem {
                        Label(
                            lang == .nepali ? "देशहरू" : "Countries",
                            systemImage: "globe.asia.australia.fill"
                        )
                    }
                    .tag(MainTab.countries)

                SavedAndInfoView()
                    .tabItem {
                        Label(
                            lang == .nepali ? "सुरक्षित" : "Saved",
                            systemImage: "bookmark.fill"
                        )
                    }
                    .tag(MainTab.saved)
            }
            .tint(AppTheme.emerald)

            if let toast = store.toastMessage {
                Text(toast.text(lang))
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(AppTheme.navy.opacity(0.95))
                    .clipShape(Capsule())
                    .shadow(radius: 6)
                    .padding(.bottom, 68)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }
}
