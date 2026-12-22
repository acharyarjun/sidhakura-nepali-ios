import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: KhataStore
    @State private var shopName = ""
    @State private var shopPhone = ""
    @State private var shopAddress = ""
    @State private var showImportSheet = false
    @State private var importJSON = ""
    @State private var showClearAlert = false

    var body: some View {
        Form {
            Section(store.strings.shopProfile) {
                TextField(store.strings.shopName, text: $shopName)
                TextField(store.strings.shopPhone, text: $shopPhone)
                    .keyboardType(.phonePad)
                TextField(store.strings.shopAddress, text: $shopAddress)
                Button(store.strings.save) {
                    store.saveShopProfile(ShopProfile(shopName: shopName, shopPhone: shopPhone, shopAddress: shopAddress))
                }
                .foregroundColor(Theme.emerald)
                .fontWeight(.bold)
            }

            Section(store.strings.language) {
                Picker(store.strings.language, selection: $store.language) {
                    Text("नेपाली").tag(AppLanguage.nepali)
                    Text("English").tag(AppLanguage.english)
                }
                .pickerStyle(.segmented)
            }

            Section(store.strings.backupAndRestore) {
                ShareLink(item: store.exportBackupJSON()) {
                    Label(store.strings.exportJsonBackup, systemImage: "square.and.arrow.up")
                }
                Button {
                    showImportSheet = true
                } label: {
                    Label(store.strings.importJsonBackup, systemImage: "square.and.arrow.down")
                }
                Button {
                    store.loadSampleKiranaData()
                } label: {
                    Label(store.strings.loadSampleData, systemImage: "sparkles")
                }
                Button(role: .destructive) {
                    showClearAlert = true
                } label: {
                    Label(store.strings.clearAllData, systemImage: "trash")
                }
            }

            Section {
                Text("\(store.strings.aboutPublisher) • v1.0.0")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle(store.strings.settingsTitle)
        .onAppear {
            shopName = store.shopProfile.shopName
            shopPhone = store.shopProfile.shopPhone
            shopAddress = store.shopProfile.shopAddress
        }
        .sheet(isPresented: $showImportSheet) {
            NavigationStack {
                VStack {
                    TextEditor(text: $importJSON)
                        .padding(12)
                }
                .navigationTitle(store.strings.importJsonBackup)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(store.strings.cancel) { showImportSheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(store.strings.save) {
                            store.importBackupJSON(importJSON)
                            importJSON = ""
                            showImportSheet = false
                        }
                        .disabled(importJSON.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
        }
        .alert(store.strings.clearAllData, isPresented: $showClearAlert) {
            Button(store.strings.delete, role: .destructive) { store.clearAllData() }
            Button(store.strings.cancel, role: .cancel) {}
        }
    }
}
