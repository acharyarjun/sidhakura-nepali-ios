import SwiftUI

struct ChecklistsView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14) {
                    let active = store.activeChecklistServices
                    if active.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "checklist")
                                .font(.system(size: 42))
                                .foregroundColor(SKTheme.indigo)
                            Text(store.language == .ne ? "अहिले कुनै सक्रिय चेकलिस्ट छैन" : "No Active Checklists Yet")
                                .font(.headline)
                            Text(store.language == .ne
                                 ? "कुनै सरकारी सेवा खोल्नुहोस् र आवश्यक कागजातहरूमा टिक लगाउन सुरु गर्नुहोस्।"
                                 : "Open any government service guide and start checking off your required documents.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(32)
                        .background(SKTheme.cardBg)
                        .cornerRadius(16)
                    } else {
                        ForEach(active) { svc in
                            NavigationLink(value: svc) {
                                ServiceRowCard(service: svc)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(store.language == .ne ? "मेरा चेकलिस्ट" : "My Checklists")
            .navigationDestination(for: GovService.self) { svc in
                ServiceDetailView(service: svc)
            }
        }
    }
}

struct SavedView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14) {
                    let saved = store.bookmarkedServices
                    if saved.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "bookmark")
                                .font(.system(size: 42))
                                .foregroundColor(SKTheme.crimson)
                            Text(store.language == .ne ? "कुनै सेवा सुरक्षित गरिएको छैन" : "No Saved Guides Yet")
                                .font(.headline)
                            Text(store.language == .ne
                                 ? "कुनै पनि सेवाको बुकमार्क आइकन थिचेर यहाँ सुरक्षित राख्नुहोस्।"
                                 : "Tap the bookmark icon on any guide to save it here for quick offline access.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(32)
                        .background(SKTheme.cardBg)
                        .cornerRadius(16)
                    } else {
                        ForEach(saved) { svc in
                            NavigationLink(value: svc) {
                                ServiceRowCard(service: svc)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(store.language == .ne ? "सुरक्षित सेवाहरू" : "Saved Guides")
            .navigationDestination(for: GovService.self) { svc in
                ServiceDetailView(service: svc)
            }
        }
    }
}

struct InfoView: View {
    @EnvironmentObject var store: AppStore

    private var uniquePortals: [OfficialPortal] {
        var seen = Set<String>()
        var result: [OfficialPortal] = []
        for svc in ServiceData.allServices {
            for p in svc.portals where !seen.contains(p.url) {
                seen.insert(p.url)
                result.append(p)
            }
        }
        return result
    }

    var body: some View {
        let lang = store.language
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Prominent Mandatory Disclaimer
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "info.circle.fill")
                                .foregroundColor(SKTheme.crimson)
                            Text(lang == .ne ? "महत्त्वपूर्ण अस्वीकरण (Disclaimer)" : "Important Disclaimer")
                                .font(.headline)
                                .foregroundColor(SKTheme.crimson)
                        }
                        Text(lang == .ne
                             ? "Sarkari Kaam Guide सिधाकुरा मिडिया नेटवर्क प्रा.लि. (Sidhakura Media Network Pvt. Ltd.) द्वारा तयार पारिएको स्वतन्त्र जानकारीमूलक एप हो। यो एप नेपाल सरकार वा कुनै पनि सरकारी निकायको आधिकारिक एप होइन र सरकारको प्रतिनिधित्व गर्दैन। सबै प्रक्रिया, दस्तुर र कागजात विवरणहरू सम्बन्धित .gov.np आधिकारिक वेबसाइटहरूबाट सर्वसाधारणको सहजताका लागि संकलन गरिएका हुन्।"
                             : "Sarkari Kaam Guide is an independent informational guide developed by Sidhakura Media Network Pvt. Ltd. This app is NOT affiliated with, endorsed by, or representing the Government of Nepal or any government agency. All procedures, fees, and document checklists are compiled from official .gov.np public portals for citizen convenience.")
                            .font(.subheadline)
                    }
                    .padding(16)
                    .background(SKTheme.crimson.opacity(0.10))
                    .cornerRadius(16)

                    // Official Portals Directory
                    VStack(alignment: .leading, spacing: 10) {
                        Text(lang == .ne ? "आधिकारिक सरकारी पोर्टलहरू (.gov.np)" : "Official Government Portals (.gov.np)")
                            .font(.headline)
                        ForEach(uniquePortals) { portal in
                            if let url = URL(string: portal.url) {
                                Link(destination: url) {
                                    HStack {
                                        Image(systemName: "globe")
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(portal.label.get(lang))
                                                .font(.subheadline.weight(.medium))
                                            Text(portal.url.replacingOccurrences(of: "https://", with: ""))
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: "arrow.up.right")
                                            .font(.caption)
                                    }
                                    .padding(10)
                                    .background(SKTheme.indigo.opacity(0.08))
                                    .cornerRadius(10)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(SKTheme.cardBg)
                    .cornerRadius(16)

                    // Publisher & Privacy
                    VStack(alignment: .leading, spacing: 8) {
                        Text(lang == .ne ? "प्रकाशक र गोपनीयता नीति" : "Publisher & Privacy Policy")
                            .font(.headline)
                        Text("Sidhakura Media Network Pvt. Ltd.\nsidhakura.apps@gmail.com\nVersion 1.0.0")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        if let privacyUrl = URL(string: "https://acharyarjun.github.io/sarkari-kaam/privacy-policy/") {
                            Link(lang == .ne ? "गोपनीयता नीति हेर्नुहोस्" : "View Privacy Policy", destination: privacyUrl)
                                .font(.subheadline.bold())
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(SKTheme.cardBg)
                    .cornerRadius(16)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(lang == .ne ? "जानकारी र स्रोत" : "Info & Sources")
        }
    }
}
