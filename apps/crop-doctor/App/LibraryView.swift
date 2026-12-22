import SwiftUI

struct LibraryView: View {
    @EnvironmentObject var store: AppStore
    @State private var query = ""
    @State private var crop: String? = nil
    @State private var type: String? = nil

    private var results: [Problem] {
        DiagnosisEngine.search(store.problems, query: query, cropId: crop, type: type)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(store.t("🌾 बाली डाक्टर फोटो गाइड", "🌾 Crop Doctor Photo Guide")).font(.title2).bold()
                        Text(store.t("\(store.problems.count) रोग, कीरा र पोषण कमी • \(store.majorCropCount) मुख्य बाली • १००% अफलाइन",
                                     "\(store.problems.count) diseases, pests & deficiencies • \(store.majorCropCount) major crops • 100% offline"))
                            .font(.subheadline)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(LinearGradient(colors: [CDTheme.leaf, CDTheme.green], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    HStack {
                        Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                        TextField(store.t("रोग, कीरा वा लक्षण खोज्नुहोस्", "Search disease, pest or symptom"), text: $query)
                            .accessibilityIdentifier("library_search")
                    }
                    .padding(10)
                    .background(Color(.tertiarySystemFill))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    ChipFlow(items: [ChipItem(id: "all", label: store.t("सबै बाली", "All crops"))] + store.crops.map { ChipItem(id: $0.id, label: ($0.emoji ?? "") + " " + $0.name(store.lang)) },
                             selected: [crop ?? "all"]) { id in crop = (id == "all" || crop == id) ? nil : id }
                    ChipFlow(items: [ChipItem(id: "all", label: store.t("सबै प्रकार", "All types"))] + store.types.map { ChipItem(id: $0.id, label: $0.name(store.lang)) },
                             selected: [type ?? "all"]) { id in type = (id == "all" || type == id) ? nil : id }

                    Text(store.t("\(results.count) नतिजा", "\(results.count) results")).font(.caption).bold()

                    LazyVStack(spacing: 8) {
                        ForEach(results) { p in
                            NavigationLink(value: p) {
                                ProblemRowView(problem: p)
                                    .padding(.horizontal, 10)
                                    .background(CDTheme.cardBg)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("problem_row_\(p.id)")
                        }
                    }
                }
                .padding(12)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(store.t("बाली डाक्टर", "Crop Doctor"))
            .navigationDestination(for: Problem.self) { p in ProblemDetailView(problem: p) }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(store.lang == .ne ? "EN" : "नेपाली") { store.lang = store.lang == .ne ? .en : .ne }
                        .fontWeight(.bold)
                        .accessibilityIdentifier("lang_toggle")
                }
            }
        }
    }
}
