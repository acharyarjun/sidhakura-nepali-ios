import SwiftUI
import UniformTypeIdentifiers

struct MoreView: View {
    @EnvironmentObject var store: WeddingStore
    @ObservedObject private var consent = ConsentAdsManager.shared
    @State private var bride = ""
    @State private var groom = ""
    @State private var guests = 300
    @State private var hasDate = false
    @State private var date = Date()
    @State private var loaded = false
    @State private var share: ShareItem? = nil
    @State private var showImporter = false
    @State private var showClear = false
    @State private var message: String? = nil

    private var l: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, l) }

    var body: some View {
        NavigationView {
            Form {
                Section(t("settings")) {
                    Picker(t("language"), selection: $store.language) {
                        Text("नेपाली").tag(AppLanguage.nepali)
                        Text("English").tag(AppLanguage.english)
                    }
                    .pickerStyle(.segmented)
                    Picker(t("theme"), selection: $store.theme) {
                        Text(t("system")).tag(ThemePreference.system)
                        Text(t("light")).tag(ThemePreference.light)
                        Text(t("dark")).tag(ThemePreference.dark)
                    }
                    .pickerStyle(.segmented)
                }

                Section("💍 " + t("weddingDetails")) {
                    TextField(t("bride"), text: $bride)
                    TextField(t("groom"), text: $groom)
                    Stepper(t("expectedGuests") + ": " + Fmt.num(guests, l), value: $guests, in: 10...5000, step: 10)
                    Picker(t("city"), selection: Binding(get: { store.profile.city }, set: { store.setCity($0) })) {
                        ForEach(store.cities) { c in Text(c.name(l)).tag(c.id) }
                    }
                    Toggle(t("weddingDate"), isOn: $hasDate)
                    if hasDate {
                        DatePicker(t("weddingDate"), selection: $date, displayedComponents: .date)
                            .environment(\.locale, Locale(identifier: "en_GB"))
                    }
                    Button(t("save")) {
                        var p = store.profile
                        p.brideName = bride.trimmingCharacters(in: .whitespaces)
                        p.groomName = groom.trimmingCharacters(in: .whitespaces)
                        p.guests = guests
                        p.weddingEpochDay = hasDate ? Fmt.epochDay(of: date) : -1
                        store.saveProfile(p)
                        message = t("save") + " ✓"
                    }
                    .fontWeight(.semibold)
                }

                Section("💾 " + t("backup")) {
                    Button(t("exportBackup")) {
                        if let url = store.backupFile() { share = ShareItem(items: [url]) }
                    }
                    Button(t("importBackup")) { showImporter = true }
                    Button(t("sample")) { store.loadSample(); syncFields(); message = t("sample") + " ✓" }
                    Button(role: .destructive) { showClear = true } label: { Text(t("clearAll")) }
                }

                Section(t("about")) {
                    Text(t("aboutText")).font(.footnote)
                    if let url = URL(string: "https://acharyarjun.github.io/wedding-nepal/privacy-policy/") {
                        Link(t("privacy"), destination: url)
                    }
                    if consent.privacyOptionsRequired {
                        Button(l == .nepali ? "गोपनीयता विकल्प (विज्ञापन)" : "Ad privacy options") { consent.showPrivacyOptions() }
                    }
                    Text("v1.0.0 · © 2026 Sidhakura Media Network Pvt. Ltd.").font(.caption).foregroundColor(.secondary)
                    if let m = message { Text(m).foregroundColor(Theme.crimson).fontWeight(.semibold) }
                }
            }
            .navigationTitle("⚙️ " + t("settings"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { LanguageToggle() } }
            .sheet(item: $share) { item in ShareSheet(items: item.items) }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json, .plainText, .data]) { result in
                if case .success(let url) = result {
                    let ok = url.startAccessingSecurityScopedResource()
                    defer { if ok { url.stopAccessingSecurityScopedResource() } }
                    if let d = try? Data(contentsOf: url), store.importBackup(d) {
                        syncFields(); message = t("imported")
                    } else {
                        message = t("importFailed")
                    }
                }
            }
            .confirmationDialog(t("confirmClear"), isPresented: $showClear, titleVisibility: .visible) {
                Button(t("clearAll"), role: .destructive) { store.clearAll(); syncFields() }
                Button(t("cancel"), role: .cancel) {}
            }
            .onAppear { if !loaded { loaded = true; syncFields() } }
        }
        .navigationViewStyle(.stack)
    }

    private func syncFields() {
        let p = store.profile
        bride = p.brideName
        groom = p.groomName
        guests = max(10, p.guests)
        hasDate = p.weddingEpochDay >= 0
        date = p.weddingEpochDay >= 0 ? Fmt.date(fromEpochDay: p.weddingEpochDay) : Calendar.current.date(byAdding: .month, value: 2, to: Date()) ?? Date()
    }
}
