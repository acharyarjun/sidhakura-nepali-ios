import SwiftUI

struct DiagnoseView: View {
    @EnvironmentObject var store: AppStore
    @State private var crop: String? = nil
    @State private var part: String? = nil
    @State private var selected: Set<String> = []
    @State private var showLog = false

    private var tags: [String] { DiagnosisEngine.tagsForCrop(tags: store.tags, problems: store.problems, cropId: crop, part: part) }
    private var results: [Diagnosis] { DiagnosisEngine.diagnose(tags: store.tags, problems: store.problems, cropId: crop, part: part, observed: selected) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text(store.t("🩺 लक्षण जाँच (चरणबद्ध)", "🩺 Guided Symptom Checker")).font(.title2).bold()
                    Text(store.t("१) बाली छान्नुहोस्  २) प्रभावित भाग  ३) देखिएका लक्षण छान्नुहोस्", "1) Pick crop  2) Affected part  3) Tick symptoms you see"))
                        .font(.caption).foregroundColor(.secondary)

                    Text(store.t("१. बाली", "1. Crop")).fontWeight(.bold)
                    ChipFlow(items: store.crops.filter { $0.id != "general" }.map { ChipItem(id: $0.id, label: ($0.emoji ?? "") + " " + $0.name(store.lang)) },
                             selected: Set([crop].compactMap { $0 })) { id in crop = crop == id ? nil : id; selected = [] }

                    Text(store.t("२. प्रभावित भाग", "2. Affected plant part")).fontWeight(.bold)
                    ChipFlow(items: store.parts.map { ChipItem(id: $0.id, label: $0.name(store.lang)) },
                             selected: Set([part].compactMap { $0 })) { id in part = part == id ? nil : id }

                    Text(store.t("३. देखिएका लक्षण (\(selected.count) छानिएको)", "3. Observed symptoms (\(selected.count) selected)")).fontWeight(.bold)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 6)], alignment: .leading, spacing: 6) {
                        ForEach(tags, id: \.self) { tag in
                            let on = selected.contains(tag)
                            Button(action: { if on { selected.remove(tag) } else { selected.insert(tag) } }) {
                                HStack {
                                    Image(systemName: on ? "checkmark.square.fill" : "square")
                                    Text(store.tagName(tag)).font(.caption).multilineTextAlignment(.leading)
                                    Spacer(minLength: 0)
                                }
                                .padding(8)
                                .background(on ? CDTheme.green.opacity(0.18) : Color(.tertiarySystemFill))
                                .foregroundColor(.primary)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("symptom_\(tag)")
                        }
                    }

                    HStack {
                        Button(store.t("रिसेट", "Reset")) { crop = nil; part = nil; selected = [] }.buttonStyle(.bordered)
                        Button(action: { showLog = true }) {
                            Label(store.t("📷 फोटोसहित डायरीमा राख्नुहोस्", "📷 Save to Field Log with photo"), systemImage: "camera")
                        }.buttonStyle(.borderedProminent)
                    }

                    Text(store.t("सम्भावित कारणहरू (\(results.count))", "Probable causes (\(results.count))")).font(.headline).padding(.top, 4)
                    if selected.isEmpty {
                        Text(store.t("नतिजा हेर्न कम्तीमा एउटा लक्षण छान्नुहोस्।", "Select at least one symptom to see results.")).font(.caption)
                    }
                    ForEach(results.prefix(8)) { d in
                        NavigationLink(value: d.problem) {
                            VStack(alignment: .leading, spacing: 6) {
                                ProblemRowView(problem: d.problem, trailing: "\(d.matchPercent)%")
                                ProgressView(value: Double(d.matchPercent), total: 100).tint(CDTheme.green)
                                Text(store.t("मिल्दो लक्षण: ", "Matched: ") + d.matchedTags.map { store.tagName($0) }.joined(separator: ", "))
                                    .font(.caption).foregroundColor(.secondary)
                            }
                            .padding(10)
                            .background(CDTheme.cardBg)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("diagnosis_\(d.problem.id)")
                    }
                    Text(store.t("यो जाँच सम्भावित कारण देखाउने सहायक मात्र हो। उपचारअघि कृषि प्राविधिकसँग पुष्टि गर्नुहोस्।", "This triage only shows probable causes. Confirm with an agri technician before treatment."))
                        .font(.caption).foregroundColor(.secondary)
                }
                .padding(12)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(store.t("लक्षण जाँच", "Diagnose"))
            .navigationDestination(for: Problem.self) { p in ProblemDetailView(problem: p) }
            .sheet(isPresented: $showLog) {
                LogEditorView(cropId: crop ?? "paddy", problemId: results.first?.problem.id, symptoms: Array(selected))
            }
        }
    }
}
