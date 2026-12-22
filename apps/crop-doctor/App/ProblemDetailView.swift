import SwiftUI

struct ProblemDetailView: View {
    @EnvironmentObject var store: AppStore
    let problem: Problem
    @State private var zone = 0
    @State private var showLog = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(store.cropEmoji(problem.crop) + " " + problem.name(store.lang)).font(.title2).bold()
                Text(problem.scientific).italic().foregroundColor(.secondary)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        Pill(text: store.typeName(problem.type), color: CDTheme.brown)
                        Pill(text: problem.severity.uppercased(), color: CDTheme.severityColor(problem.severity))
                        ForEach(problem.parts, id: \.self) { Pill(text: store.partName($0), color: CDTheme.gold) }
                    }
                }

                CardBox(title: store.t("🔍 लक्षण", "🔍 Symptoms")) { BulletList(items: problem.symptoms(store.lang)) }

                CardBox(title: store.t("🏷️ लक्षण संकेत", "🏷️ Symptom tags")) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack { ForEach(problem.tags, id: \.self) { Pill(text: store.tagName($0), color: CDTheme.green) } }
                    }
                }

                CardBox(title: store.t("⚠️ मिल्दोजुल्दो समस्याबाट छुट्याउने", "⚠️ Look-alike warning"), tint: CDTheme.gold) {
                    Text(problem.lookAlike(store.lang)).font(.subheadline)
                }

                CardBox(title: store.t("🌿 जैविक तथा घरेलु उपचार", "🌿 Organic / Cultural Control")) {
                    BulletList(items: problem.organic(store.lang), numbered: true)
                }

                CardBox(title: store.t("🧪 दर्ता भएको सुरक्षित उपचार (सन्दर्भ)", "🧪 Safe Registered Treatment (reference)")) {
                    Text(problem.chem(store.lang)).fontWeight(.semibold)
                    Text(store.t("मात्रा: ", "Dose: ") + doseText).font(.subheadline)
                    if problem.phiDays > 0 {
                        Text(store.t("टिप्नुअघि कुर्ने दिन (PHI): \(problem.phiDays) दिन", "Pre-harvest interval (waiting days): \(problem.phiDays) days")).font(.subheadline)
                    }
                    Text(store.t("वैकल्पिक: ", "Alternative: ") + problem.alt(store.lang)).font(.caption)
                    Text(store.t("लेबल र स्थानीय कृषि प्राविधिकसँग मात्रा पुष्टि गर्नुहोस्। सुरक्षा पोसाक अनिवार्य।", "Verify dose with the label and local agri technician. Protective gear is mandatory."))
                        .font(.caption).foregroundColor(CDTheme.red)
                }

                CardBox(title: store.t("🛡️ रोकथाम", "🛡️ Prevention")) {
                    Picker("", selection: $zone) {
                        Text(store.t("तराई", "Terai")).tag(0)
                        Text(store.t("पहाड", "Mid-Hills")).tag(1)
                        Text(store.t("हिमाल", "High-Hills")).tag(2)
                    }
                    .pickerStyle(.segmented)
                    Text(zoneText).font(.subheadline)
                }

                Button(action: { showLog = true }) {
                    Label(store.t("📔 मेरो बारी डायरीमा फोटोसहित टिप्नुहोस्", "📔 Log in My Field Log with photo"), systemImage: "camera")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(14)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(store.cropName(problem.crop))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { store.toggleBookmark(problem.id) }) {
                    Image(systemName: store.bookmarks.contains(problem.id) ? "bookmark.fill" : "bookmark")
                }
            }
        }
        .sheet(isPresented: $showLog) {
            LogEditorView(cropId: problem.crop == "general" ? "paddy" : problem.crop, problemId: problem.id, symptoms: problem.tags)
        }
    }

    private var doseText: String {
        if problem.dose <= 0 { return store.t("प्रति लिटर मात्रा लागू हुँदैन", "No per-litre spray dose") }
        let unitNe = problem.doseUnit == "ml" ? "मिलि" : "ग्राम"
        return store.t("\(fmt(problem.dose)) \(unitNe) प्रति लिटर पानी", "\(fmt(problem.dose)) \(problem.doseUnit) per litre of water")
    }

    private var zoneText: String {
        let ne = store.lang == .ne
        switch zone {
        case 0: return ne ? problem.prevTeraiNe : problem.prevTeraiEn
        case 1: return ne ? problem.prevHillsNe : problem.prevHillsEn
        default: return ne ? problem.prevHighNe : problem.prevHighEn
        }
    }
}
