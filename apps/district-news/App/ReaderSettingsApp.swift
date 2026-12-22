import SwiftUI
import UIKit

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct ReaderView: View {
    @ObservedObject var store: AppStore
    let id: Int
    @State private var loadingBody = false
    @State private var showShare = false

    var body: some View {
        Group {
            if let s = store.story(id) { content(s) }
            else { Text(store.t("समाचार भेटिएन।", "Story not found.")) }
        }
        .task {
            store.markRead(id)
            if let s = store.story(id), !s.hasBody, !s.video {
                loadingBody = true
                await store.ensureBody(id)
                loadingBody = false
            }
        }
    }

    private func content(_ s: Story) -> some View {
        let scale = store.fontSize.scale
        let related = store.stories.filter { o in
            o.id != s.id && (o.districts.contains { s.districts.contains($0) } ||
                             (s.districts.isEmpty && o.provinces.contains { s.provinces.contains($0) }))
        }.prefix(5)
        return ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(s.districts, id: \.self) { d in
                            if let dd = store.district(d) {
                                NavigationLink(value: DistrictRoute(id: d)) { TagChip(text: dd.name(store.lang)) }.buttonStyle(.plain)
                            }
                        }
                        ForEach(s.provinces, id: \.self) { p in
                            if let pp = store.province(p) { TagChip(text: pp.name(store.lang), color: Color.accentColor) }
                        }
                        if s.districts.isEmpty && s.provinces.isEmpty { TagChip(text: store.t("राष्ट्रिय", "National"), color: Color.accentColor) }
                        if !s.category.isEmpty { TagChip(text: s.category, color: .secondary) }
                    }
                }
                Text(s.title).font(.system(size: 22 * scale, weight: .bold)).lineSpacing(5 * scale)
                Text([TextNorm.num(s.dateBs, store.lang), store.t("स्रोत: सिधाकुरा", "Source: Sidhakura")].filter { !$0.isEmpty }.joined(separator: "  ·  "))
                    .font(.caption).foregroundColor(.secondary)
                StoryImage(url: s.image, video: s.video)
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .cornerRadius(12)
                if loadingBody {
                    HStack { ProgressView(); Text(store.t("समाचार लोड हुँदै…", "Loading story…")).font(.caption) }
                }
                if s.body.isEmpty && !loadingBody {
                    Text(s.video
                         ? store.t("यो भिडियो समाचार हो। पूरा भिडियो sidhakura.com मा हेर्नुहोस्।", "This is a video story. Watch the full video on sidhakura.com.")
                         : store.t("पूरा समाचार अफलाइन उपलब्ध छैन। इन्टरनेट जोडेर फेरि खोल्नुहोस् वा sidhakura.com मा पढ्नुहोस्।", "The full story isn't available offline. Reconnect and reopen, or read it on sidhakura.com."))
                        .font(.system(size: 16 * scale)).lineSpacing(6 * scale)
                }
                ForEach(Array(s.body.enumerated()), id: \.offset) { _, p in
                    Text(p).font(.system(size: 16.5 * scale)).lineSpacing(7 * scale)
                }
                HStack(spacing: 10) {
                    Button(action: { store.toggleSaved(s) }) {
                        Label(store.isSaved(s.id) ? store.t("सुरक्षित गरियो", "Saved") : store.t("सुरक्षित गर्नुहोस्", "Save"),
                              systemImage: store.isSaved(s.id) ? "bookmark.fill" : "bookmark")
                    }
                    .buttonStyle(.borderedProminent)
                    Button(action: { showShare = true }) {
                        Label(store.t("सेयर", "Share"), systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.top, 6)
                if let u = URL(string: s.url) {
                    Link(destination: u) {
                        Text(store.t("sidhakura.com मा पूरा समाचार खोल्नुहोस्", "Open full story on sidhakura.com"))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
                Text(store.t("यो समाचार सिधाकुरा (sidhakura.com) बाट लिइएको हो। सर्वाधिकार सिधाकुरा मिडिया नेटवर्क प्रा.लि. मा सुरक्षित।",
                             "This story is from Sidhakura (sidhakura.com). © Sidhakura Media Network Pvt. Ltd."))
                    .font(.caption).foregroundColor(.secondary)
                if !related.isEmpty {
                    SectionHeader(title: store.t("सम्बन्धित समाचार", "Related stories"))
                    ForEach(Array(related)) { r in StoryRow(store: store, story: r) }
                }
            }
            .padding(16)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(DNTheme.background)
        .navigationTitle(store.t("समाचार", "Story"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button(action: { store.stepFont(-1) }) { Text("अ").font(.system(size: 13, weight: .bold)) }
                    .disabled(store.fontSize == .small)
                    .accessibilityLabel(store.t("अक्षर सानो", "Smaller text"))
                Button(action: { store.stepFont(1) }) { Text("अ").font(.system(size: 20, weight: .bold)) }
                    .disabled(store.fontSize == .xlarge)
                    .accessibilityLabel(store.t("अक्षर ठूलो", "Larger text"))
                Button(action: { store.toggleSaved(s) }) {
                    Image(systemName: store.isSaved(s.id) ? "star.fill" : "star")
                        .foregroundColor(store.isSaved(s.id) ? DNTheme.gold : .primary)
                }
                .accessibilityLabel(store.t("सुरक्षित गर्नुहोस्", "Save for offline"))
                Button(action: { showShare = true }) { Image(systemName: "square.and.arrow.up") }
                    .accessibilityLabel(store.t("सेयर", "Share"))
            }
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: ["\(s.title)\n\(s.url)\n\n— Sidhakura (sidhakura.com)"])
        }
    }
}

struct SettingsView: View {
    @ObservedObject var store: AppStore
    @Binding var tab: Int
    @ObservedObject private var consent = ConsentAdsManager.shared

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HeaderBar(store: store, title: store.t("थप र सेटिङ", "More & Settings"), subtitle: "District News Digest · Sidhakura")
                List {
                    Section(store.t("भाषा", "Language")) {
                        Picker(store.t("भाषा", "Language"), selection: Binding(get: { store.lang }, set: { store.setLanguage($0) })) {
                            Text("नेपाली").tag(AppLanguage.ne)
                            Text("English").tag(AppLanguage.en)
                        }
                        .pickerStyle(.segmented)
                    }
                    Section(store.t("अक्षरको आकार", "Reading text size")) {
                        Picker(store.t("अक्षरको आकार", "Reading text size"), selection: Binding(get: { store.fontSize }, set: { store.setFont($0) })) {
                            ForEach(FontSize.allCases, id: \.self) { f in Text(f.label(store.lang)).tag(f) }
                        }
                        .pickerStyle(.segmented)
                        Text(store.t("नमूना: जिल्लाको समाचार, तपाईंकै भाषामा।", "Sample: your district's news, in your language."))
                            .font(.system(size: 16 * store.fontSize.scale))
                    }
                    Section(store.t("रूप (थिम)", "Appearance")) {
                        Picker(store.t("रूप", "Appearance"), selection: Binding(get: { store.theme }, set: { store.setTheme($0) })) {
                            Text(store.t("सिस्टम", "System")).tag(ThemeMode.system)
                            Text(store.t("उज्यालो", "Light")).tag(ThemeMode.light)
                            Text(store.t("अँध्यारो", "Dark")).tag(ThemeMode.dark)
                        }
                        .pickerStyle(.segmented)
                    }
                    Section(store.t("मेरो जिल्ला", "My Home Districts") + " (" + TextNorm.num(store.homeDistricts.count, store.lang) + "/" + TextNorm.num(5, store.lang) + ")") {
                        if store.homeDistricts.isEmpty {
                            Text(store.t("अहिले कुनै जिल्ला छानिएको छैन।", "No districts pinned yet.")).foregroundColor(.secondary)
                        } else {
                            ForEach(store.homeDistricts, id: \.self) { id in
                                if let d = store.district(id) {
                                    NavigationLink(value: DistrictRoute(id: id)) { Text("📌 " + d.name(store.lang)) }
                                }
                            }
                        }
                        Button(store.t("जिल्ला सूचीबाट छान्नुहोस् ›", "Choose from district list ›")) { tab = 2 }
                    }
                    Section(store.t("आपतकालीन हटलाइन", "Emergency helplines")) {
                        ForEach(helplines) { h in
                            Button(action: {
                                if let u = URL(string: "tel://\(h.number)") { UIApplication.shared.open(u) }
                            }) {
                                HStack {
                                    Text(store.ne ? h.ne : h.en).foregroundColor(.primary)
                                    Spacer()
                                    Text(TextNorm.num(h.number, store.lang)).font(.headline).foregroundColor(DNTheme.crimson)
                                    Image(systemName: "phone.fill").foregroundColor(DNTheme.crimson)
                                }
                            }
                        }
                    }
                    Section(store.t("बारेमा", "About")) {
                        Text(store.t("नेपालका ७ प्रदेश र ७७ जिल्लाका समाचार एकै ठाउँमा। समाचार सिधाकुरा (sidhakura.com) बाट आउँछन् र फोनमै सुरक्षित रहन्छन्, त्यसैले इन्टरनेट नहुँदा पनि पढ्न सकिन्छ।",
                                     "News from Nepal's 7 provinces and 77 districts in one place. Stories come from Sidhakura (sidhakura.com) and are cached on your phone for offline reading."))
                            .font(.subheadline)
                        Text(store.t("प्रकाशक: सिधाकुरा मिडिया नेटवर्क प्रा.लि.", "Publisher: Sidhakura Media Network Pvt. Ltd."))
                            .font(.caption).foregroundColor(.secondary)
                        Link("sidhakura.com", destination: URL(string: "https://www.sidhakura.com/")!)
                        Link(store.t("गोपनीयता नीति", "Privacy policy"), destination: URL(string: "https://acharyarjun.github.io/district-news/privacy-policy/")!)
                        if consent.privacyOptionsRequired {
                            Button(store.t("विज्ञापन गोपनीयता विकल्प", "Ad privacy options")) { consent.showPrivacyOptions() }
                        }
                        Text(store.t("जिल्लाका तथ्य (सदरमुकाम, स्थानीय तह, क्षेत्रफल) सार्वजनिक सरकारी तथ्यांकमा आधारित सन्दर्भ जानकारी हुन्।",
                                     "District facts (headquarters, local levels, area) are reference information based on public government data."))
                            .font(.caption).foregroundColor(.secondary)
                    }
                }
                BannerAdContainer()
            }
            .toolbar(.hidden, for: .navigationBar)
            .dnDestinations(store)
        }
    }
}

@main
struct DistrictNewsApp: App {
    @StateObject private var store = AppStore()
    @State private var tab = 0

    private var colorScheme: ColorScheme? {
        switch store.theme {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var body: some Scene {
        WindowGroup {
            TabView(selection: $tab) {
                DigestView(store: store, tab: $tab)
                    .tabItem { Label(store.t("डाइजेस्ट", "Digest"), systemImage: "sun.max.fill") }.tag(0)
                LatestView(store: store)
                    .tabItem { Label(store.t("ताजा", "Latest"), systemImage: "newspaper.fill") }.tag(1)
                DistrictsView(store: store)
                    .tabItem { Label(store.t("जिल्ला", "Districts"), systemImage: "map.fill") }.tag(2)
                SavedView(store: store)
                    .tabItem { Label(store.t("सुरक्षित", "Saved"), systemImage: "star.fill") }.tag(3)
                SettingsView(store: store, tab: $tab)
                    .tabItem { Label(store.t("थप", "More"), systemImage: "gearshape.fill") }.tag(4)
            }
            .tint(DNTheme.crimson)
            .preferredColorScheme(colorScheme)
            .task {
                await store.loadOffline()
                if !store.isUITesting { ConsentAdsManager.shared.start() }
                await store.refresh()
            }
        }
    }
}
