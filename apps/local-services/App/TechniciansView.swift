import SwiftUI
import UniformTypeIdentifiers

struct TechniciansView: View {
    @EnvironmentObject var store: AppStore
    @State private var filter: String? = nil
    @State private var showForm = false
    @State private var share: ShareItem? = nil
    @State private var importing = false
    @State private var importMessage: String? = nil

    private var list: [Technician] { store.technicians.filter { filter == nil || $0.category == filter } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(store.t("📒 मेरो भरपर्दो मिस्त्री", "📒 My Trusted Technicians")).font(.title3).fontWeight(.bold)
                    Text(store.t("आफ्ना भरपर्दा मिस्त्रीका सम्पर्क आफैं सुरक्षित गर्नुहोस्। सबै डाटा यही फोनमा मात्र रहन्छ।", "Save contacts of technicians you trust. All data stays only on this phone."))
                        .font(.caption).foregroundColor(.secondary)
                    HStack {
                        Button(action: { if let u = store.exportBackupURL() { share = ShareItem(items: [u]) } }) {
                            Label(store.t("ब्याकअप", "Backup"), systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(.bordered)
                        .disabled(store.technicians.isEmpty)
                        Button(action: { importing = true }) {
                            Label(store.t("आयात", "Import"), systemImage: "square.and.arrow.down")
                        }
                        .buttonStyle(.bordered)
                    }
                    CategoryChips(selected: $filter)

                    if list.isEmpty {
                        CardBox(title: store.t("अझै कुनै सम्पर्क छैन", "No contacts yet")) {
                            Text(store.t("राम्रो काम गर्ने प्लम्बर, इलेक्ट्रिसियन वा मेकानिक भेट्दा यहाँ सुरक्षित गर्नुहोस् — अर्को पटक एक ट्यापमा कल।", "When you find a good plumber, electrician or mechanic, save them here — call with one tap next time."))
                                .font(.subheadline)
                        }
                    }
                    ForEach(list) { tech in
                        NavigationLink(value: tech.id) { TechnicianCard(tech: tech) }
                            .buttonStyle(.plain)
                    }
                }
                .padding(14)
                .modifier(ReadableWidth())
            }
            .background(LSTheme.groupedBg)
            .navigationTitle(store.t("मेरो मिस्त्री", "My Mistri"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showForm = true }) { Image(systemName: "plus") }
                        .accessibilityIdentifier("add_technician")
                }
            }
            .navigationDestination(for: String.self) { id in TechnicianDetailView(techId: id) }
            .sheet(isPresented: $showForm) { TechnicianForm(existing: nil) }
            .sheet(item: $share) { item in ShareSheet(items: item.items) }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json, .data], allowsMultipleSelection: false) { result in
                if case .success(let urls) = result, let u = urls.first {
                    if let n = store.importBackup(u) {
                        importMessage = store.t("\(n) सम्पर्क आयात भयो", "Imported \(n) contacts")
                    } else {
                        importMessage = store.t("ब्याकअप फाइल पढ्न सकिएन", "Could not read backup file")
                    }
                }
            }
            .alert(importMessage ?? "", isPresented: Binding(get: { importMessage != nil }, set: { if !$0 { importMessage = nil } })) {
                Button("OK") { importMessage = nil }
            }
        }
    }
}

struct StarsView: View {
    let rating: Int
    var body: some View {
        if rating > 0 {
            Text(String(repeating: "★", count: rating) + String(repeating: "☆", count: max(0, 5 - rating)))
                .foregroundColor(LSTheme.orange)
        }
    }
}

struct ContactButtons: View {
    @EnvironmentObject var store: AppStore
    let phone: String
    var body: some View {
        HStack {
            Button(action: { ContactActions.call(phone) }) { Label(store.t("कल", "Call"), systemImage: "phone.fill") }
                .buttonStyle(.borderedProminent)
            Button("WhatsApp") { ContactActions.whatsapp(phone, body: "") }.buttonStyle(.bordered)
            Button("SMS") { ContactActions.sms(phone) }.buttonStyle(.bordered)
        }
        .disabled(phone.isEmpty)
        .buttonStyle(.borderless)
    }
}

struct TechnicianCard: View {
    @EnvironmentObject var store: AppStore
    let tech: Technician

    static func subtitle(category: String, city: String, phone: String) -> String {
        var parts: [String] = [category, city]
        if !phone.isEmpty { parts.append(phone) }
        return parts.joined(separator: " • ")
    }

    var body: some View {
        let cat = store.category(tech.category)
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Text(cat?.emoji ?? "🔧").font(.largeTitle)
                VStack(alignment: .leading, spacing: 3) {
                    Text(tech.name).font(.subheadline).fontWeight(.semibold).foregroundColor(.primary)
                    Text(Self.subtitle(category: cat?.name(store.lang) ?? "", city: store.city(tech.city).name(store.lang), phone: tech.phone))
                        .font(.caption).foregroundColor(.secondary)
                    StarsView(rating: tech.rating)
                    if tech.lastCost > 0 {
                        Text(store.t("पछिल्लो कामको खर्च: ", "Last job cost: ") + Npr.amount(tech.lastCost, store.lang)).font(.caption).foregroundColor(.secondary)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right").font(.caption).foregroundColor(.secondary)
            }
            ContactButtons(phone: tech.phone)
        }
        .padding(12)
        .background(LSTheme.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct TechnicianDetailView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let techId: String
    @State private var showEdit = false
    @State private var confirmDelete = false
    @State private var jobDesc = ""
    @State private var jobCost = ""

    private static let df: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; f.locale = Locale(identifier: "en_US_POSIX"); return f
    }()

    var body: some View {
        if let tech = store.technicians.first(where: { $0.id == techId }) {
            let cat = store.category(tech.category)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    CardBox(title: (cat?.emoji ?? "") + " " + (cat?.name(store.lang) ?? "")) {
                        Text(tech.name).font(.title2).fontWeight(.bold)
                        Text(store.city(tech.city).name(store.lang) + (tech.phone.isEmpty ? "" : " • " + tech.phone)).font(.subheadline)
                        StarsView(rating: tech.rating)
                        if tech.lastCost > 0 { Text(store.t("पछिल्लो कामको खर्च: ", "Last job cost: ") + Npr.amount(tech.lastCost, store.lang)).font(.subheadline) }
                        if !tech.notes.isEmpty { Text(store.t("टिप्पणी: ", "Notes: ") + tech.notes).font(.subheadline) }
                        ContactButtons(phone: tech.phone)
                    }
                    CardBox(title: store.t("🧾 कामको इतिहास", "🧾 Job history")) {
                        TextField(store.t("के काम भयो", "What was done"), text: $jobDesc).textFieldStyle(.roundedBorder)
                        TextField(store.t("खर्च (रु.)", "Cost (NPR)"), text: $jobCost).keyboardType(.numberPad).textFieldStyle(.roundedBorder)
                        Button(store.t("इतिहासमा थप्नुहोस्", "Add to history")) {
                            let cost = Int(jobCost.filter { $0.isNumber }) ?? 0
                            update(tech) { t in
                                t.jobs.insert(JobLog(id: UUID().uuidString, dateMillis: Date().timeIntervalSince1970 * 1000, description: jobDesc.trimmingCharacters(in: .whitespaces), cost: cost), at: 0)
                                if cost > 0 { t.lastCost = cost }
                            }
                            jobDesc = ""; jobCost = ""
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(jobDesc.isEmpty && jobCost.isEmpty)
                        if tech.jobs.isEmpty { Text(store.t("अहिलेसम्म कुनै काम दर्ता छैन।", "No jobs recorded yet.")).font(.caption) }
                        ForEach(tech.jobs) { j in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(j.description.isEmpty ? store.t("काम", "Job") : j.description).font(.subheadline)
                                    Text(Self.df.string(from: Date(timeIntervalSince1970: j.dateMillis / 1000))).font(.caption).foregroundColor(.secondary)
                                }
                                Spacer()
                                if j.cost > 0 { Text(Npr.amount(j.cost, store.lang)).fontWeight(.bold).foregroundColor(LSTheme.blue) }
                                Button(action: { update(tech) { t in t.jobs.removeAll { $0.id == j.id } } }) { Image(systemName: "xmark.circle").foregroundColor(.secondary) }
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                    Button(role: .destructive, action: { confirmDelete = true }) {
                        Label(store.t("सम्पर्क मेटाउनुहोस्", "Delete contact"), systemImage: "trash")
                    }
                    .buttonStyle(.bordered)
                }
                .padding(14)
                .modifier(ReadableWidth())
            }
            .background(LSTheme.groupedBg)
            .navigationTitle(tech.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button(store.t("सम्पादन", "Edit")) { showEdit = true } } }
            .sheet(isPresented: $showEdit) { TechnicianForm(existing: tech) }
            .alert(store.t("मेटाउने?", "Delete?"), isPresented: $confirmDelete) {
                Button(store.t("मेटाउनुहोस्", "Delete"), role: .destructive) {
                    store.technicians.removeAll { $0.id == techId }
                    dismiss()
                }
                Button(store.t("रद्द", "Cancel"), role: .cancel) {}
            } message: {
                Text(store.t("यो सम्पर्क र यसको इतिहास मेटिनेछ।", "This contact and its history will be deleted."))
            }
        } else {
            Text("")
        }
    }

    private func update(_ tech: Technician, _ f: (inout Technician) -> Void) {
        var t = tech
        f(&t)
        if let i = store.technicians.firstIndex(where: { $0.id == t.id }) { store.technicians[i] = t }
    }
}

struct TechnicianForm: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let existing: Technician?
    @State private var name = ""
    @State private var phone = ""
    @State private var category = "plumbing"
    @State private var city = "ktm"
    @State private var notes = ""
    @State private var lastCost = ""
    @State private var rating = 0

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(store.t("नाम *", "Name *"), text: $name)
                    TextField(store.t("फोन नम्बर", "Phone number"), text: $phone).keyboardType(.phonePad)
                }
                Section(store.t("सेवा", "Service")) {
                    Picker(store.t("सेवा", "Service"), selection: $category) {
                        ForEach(store.categories) { c in Text(c.emoji + " " + c.name(store.lang)).tag(c.id) }
                    }
                }
                Section(store.t("शहर", "City")) {
                    Picker(store.t("शहर", "City"), selection: $city) {
                        ForEach(store.cities) { c in Text(c.name(store.lang)).tag(c.id) }
                    }
                }
                Section(store.t("मूल्याङ्कन", "Rating")) {
                    HStack {
                        ForEach(1...5, id: \.self) { i in
                            Image(systemName: i <= rating ? "star.fill" : "star")
                                .foregroundColor(LSTheme.orange).font(.title2)
                                .onTapGesture { rating = (rating == i) ? 0 : i }
                        }
                    }
                }
                Section {
                    TextField(store.t("पछिल्लो कामको खर्च (रु.)", "Last job cost (NPR)"), text: $lastCost).keyboardType(.numberPad)
                    TextField(store.t("टिप्पणी", "Notes"), text: $notes, axis: .vertical)
                }
            }
            .navigationTitle(existing == nil ? store.t("मिस्त्री थप्नुहोस्", "Add technician") : store.t("सम्पादन", "Edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(store.t("रद्द", "Cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(store.t("सुरक्षित", "Save")) { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                if let e = existing {
                    name = e.name; phone = e.phone; category = e.category; city = e.city; notes = e.notes
                    lastCost = e.lastCost > 0 ? String(e.lastCost) : ""; rating = e.rating
                } else {
                    city = store.cityId
                }
            }
        }
    }

    private func save() {
        let t = Technician(id: existing?.id ?? UUID().uuidString, name: name.trimmingCharacters(in: .whitespaces),
                           phone: phone.trimmingCharacters(in: .whitespaces), category: category, city: city,
                           notes: notes, lastCost: Int(lastCost.filter { $0.isNumber }) ?? 0, rating: rating, jobs: existing?.jobs ?? [])
        if let i = store.technicians.firstIndex(where: { $0.id == t.id }) { store.technicians[i] = t } else { store.technicians.append(t) }
        dismiss()
    }
}
