import SwiftUI

struct InfoView: View {
    @EnvironmentObject var store: AppStore
    private let privacyURL = URL(string: "https://acharyarjun.github.io/crop-doctor/privacy-policy/")!

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    CardBox(title: store.t("ℹ️ कृषि सल्लाह सम्बन्धी सूचना", "ℹ️ Agricultural Advisory Disclaimer")) {
                        Text(store.lang == .ne ? (store.guides?.disclaimerNe ?? "") : (store.guides?.disclaimerEn ?? "")).font(.subheadline)
                    }
                    CardBox(title: store.t("🦺 विषादी प्रयोग सुरक्षा", "🦺 Pesticide Safety")) {
                        BulletList(items: store.lang == .ne ? (store.guides?.ppeNe ?? []) : (store.guides?.ppeEn ?? []), numbered: true)
                    }
                    CardBox(title: store.t("📚 स्रोत र सन्दर्भ", "📚 Sources & References")) {
                        BulletList(items: [
                            store.t("नेपाल कृषि अनुसन्धान परिषद् (NARC) का बाली संरक्षण सिफारिसहरू", "Nepal Agricultural Research Council (NARC) crop protection recommendations"),
                            store.t("कृषि तथा पशुपन्छी विकास मन्त्रालय (MoALD) / कृषि ज्ञान केन्द्र", "Ministry of Agriculture and Livestock Development (MoALD) / Krishi Gyan Kendra"),
                            store.t("ICIMOD / CEAPRED झोलमल तयारी पुस्तिका", "ICIMOD / CEAPRED Jholmal preparation guide"),
                            store.t("दर्ता भएका विषादीको लेबल", "Labels of registered pesticides")
                        ])
                    }
                    CardBox(title: store.t("🔒 गोपनीयता", "🔒 Privacy")) {
                        Text(store.t("बारी डायरीका फोटो र टिपोट फोनमै रहन्छन्।", "Field Log photos and notes stay on the phone.")).font(.subheadline)
                        Link(store.t("गोपनीयता नीति हेर्नुहोस्", "View privacy policy"), destination: privacyURL)
                    }
                    if !store.bookmarks.isEmpty {
                        CardBox(title: store.t("🔖 सुरक्षित सूची", "🔖 Saved")) {
                            ForEach(store.problems.filter { store.bookmarks.contains($0.id) }) { p in
                                NavigationLink(value: p) { ProblemRowView(problem: p) }.buttonStyle(.plain)
                            }
                        }
                    }
                    Text("Crop Doctor Photo Guide v1.0.0 • Sidhakura Media Network Pvt. Ltd.").font(.caption).foregroundColor(.secondary)
                }
                .padding(12)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(store.t("जानकारी", "Info"))
            .navigationDestination(for: Problem.self) { p in ProblemDetailView(problem: p) }
        }
    }
}
