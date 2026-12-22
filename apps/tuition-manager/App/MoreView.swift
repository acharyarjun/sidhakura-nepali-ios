import SwiftUI
import UniformTypeIdentifiers

struct MoreView: View {
    @EnvironmentObject var store: TuitionStore
    @State private var section = 0

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                Picker("", selection: $section) {
                    Text(L.t("exams", store.language)).tag(0)
                    Text(L.t("settings", store.language)).tag(1)
                }
                .pickerStyle(.segmented)
                .padding(12)
                if section == 0 { ExamsList() } else { SettingsPane() }
            }
            .background(Theme.bg)
            .navigationTitle(L.t("more", store.language))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { LanguageToggle() } }
        }
        .navigationViewStyle(.stack)
    }
}

struct ExamsList: View {
    @EnvironmentObject var store: TuitionStore
    @State private var batchId: UUID? = nil
    @State private var showAdd = false

    private var lang: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, lang) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    chip(t("all"), batchId == nil) { batchId = nil }
                    ForEach(store.batches) { b in chip(b.name, batchId == b.id) { batchId = b.id } }
                }
                .padding(.horizontal, 16).padding(.bottom, 8)
            }
            let exams = store.exams.filter { batchId == nil || $0.batchId == batchId }.sorted { $0.epochDay > $1.epochDay }
            List {
                if exams.isEmpty { Text(t("noData")).foregroundColor(.secondary) }
                ForEach(exams) { e in
                    let ranked = TuitionMath.rank(store.marks.filter { $0.examId == e.id }, fullMarks: e.fullMarks)
                    let avg = ranked.isEmpty ? 0 : ranked.map { $0.percent }.reduce(0, +) / Double(ranked.count)
                    NavigationLink(destination: ExamResultView(examId: e.id)) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(e.title).fontWeight(.bold)
                                Text(store.batchName(e.batchId) + (e.subject.isEmpty ? "" : " • " + e.subject)).font(.caption).foregroundColor(.secondary)
                                Text(NepaliCalendar.formatAdWithBs(epochDay: e.epochDay, lang)).font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(t("fullMarks") + " " + NepaliNumberFormatter.num(Int(e.fullMarks), lang)).font(.caption)
                                Text(t("average") + " " + (ranked.isEmpty ? "—" : NepaliNumberFormatter.percent(avg, lang, decimals: 1)))
                                    .fontWeight(.semibold).foregroundColor(Theme.indigo)
                                Text(NepaliNumberFormatter.num(ranked.count, lang) + " " + t("students")).font(.caption)
                            }
                        }
                    }
                }
                .onDelete { idx in idx.map { exams[$0] }.forEach { store.deleteExam($0) } }
            }
            .listStyle(.insetGrouped)
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button { showAdd = true } label: { Label(t("addExam"), systemImage: "plus") }
                    .disabled(store.batches.isEmpty)
                    .accessibilityIdentifier("addExamButton")
            }
        }
        .sheet(isPresented: $showAdd) { ExamEditor(defaultBatch: batchId) }
    }

    private func chip(_ title: String, _ selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.subheadline)
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(Capsule().fill(selected ? Theme.indigo : Color(UIColor.tertiarySystemFill)))
                .foregroundColor(selected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}

struct ExamEditor: View {
    @EnvironmentObject var store: TuitionStore
    @Environment(\.dismiss) private var dismiss
    var defaultBatch: UUID?
    @State private var title = ""
    @State private var subject = ""
    @State private var full = "100"
    @State private var batchId: UUID? = nil
    @State private var date = Date()

    private func t(_ k: String) -> String { L.t(k, store.language) }

    var body: some View {
        NavigationView {
            Form {
                TextField(t("examTitle"), text: $title)
                TextField(t("subject"), text: $subject)
                TextField(t("fullMarks"), text: $full).keyboardType(.decimalPad)
                Picker(t("batch"), selection: $batchId) {
                    ForEach(store.batches) { b in Text(b.name).tag(Optional(b.id)) }
                }
                DatePicker(t("date"), selection: $date, displayedComponents: .date)
            }
            .navigationTitle(t("addExam"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(t("cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(t("save")) {
                        guard let b = batchId, let fm = Double(full), fm > 0 else { return }
                        store.saveExam(Exam(batchId: b, title: title.trimmingCharacters(in: .whitespaces), subject: subject, fullMarks: fm, epochDay: NepaliCalendar.localEpochDay(date)))
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty || batchId == nil || (Double(full) ?? 0) <= 0)
                }
            }
        }
        .navigationViewStyle(.stack)
        .onAppear { batchId = defaultBatch ?? store.batches.first?.id }
    }
}

struct ExamResultView: View {
    @EnvironmentObject var store: TuitionStore
    let examId: UUID
    @State private var share: ShareItem? = nil

    private var lang: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, lang) }

    var body: some View {
        Group {
            if let e = store.exams.first(where: { $0.id == examId }) {
                let members = store.students(in: e.batchId)
                let ranked = Dictionary(uniqueKeysWithValues: TuitionMath.rank(store.marks.filter { $0.examId == e.id }, fullMarks: e.fullMarks).map { ($0.studentId, $0) })
                let ordered = members.sorted { (ranked[$0.id]?.rank ?? 9999, $0.name) < (ranked[$1.id]?.rank ?? 9999, $1.name) }
                List {
                    Section {
                        HStack {
                            Text("#").frame(width: 30, alignment: .leading)
                            Text(t("studentName"))
                            Spacer()
                            Text(t("marks")).frame(width: 70)
                            Text("%").frame(width: 50)
                            Text(t("grade")).frame(width: 40)
                        }
                        .font(.caption).fontWeight(.bold).foregroundColor(.secondary)
                        ForEach(ordered) { s in
                            MarkRow(exam: e, student: s, ranked: ranked[s.id])
                        }
                    } header: {
                        Text(store.batchName(e.batchId) + " • " + t("fullMarks") + " " + NepaliNumberFormatter.num(Int(e.fullMarks), lang) + " • " + NepaliCalendar.formatBs(epochDay: e.epochDay, lang))
                    }
                }
                .navigationTitle(e.title)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            share = ShareItem(items: [resultsText(e, ordered, ranked)])
                        } label: { Image(systemName: "square.and.arrow.up") }
                        .accessibilityLabel(t("shareResults"))
                    }
                }
                .sheet(item: $share) { item in ShareSheet(items: item.items) }
            } else {
                Text(t("noData"))
            }
        }
    }

    private func resultsText(_ e: Exam, _ ordered: [Student], _ ranked: [UUID: RankedMark]) -> String {
        var lines = ["\(e.title) — \(store.batchName(e.batchId))", "\(store.institute.name)", ""]
        for s in ordered {
            if let r = ranked[s.id] {
                lines.append("\(r.rank). \(s.name) — \(r.marks.clean) / \(e.fullMarks.clean) (\(Int(r.percent.rounded()))%) \(r.grade)")
            }
        }
        return lines.joined(separator: "\n")
    }
}

extension Double {
    var clean: String { self == rounded() ? String(Int(self)) : String(format: "%.1f", self) }
}

struct MarkRow: View {
    @EnvironmentObject var store: TuitionStore
    let exam: Exam
    let student: Student
    let ranked: RankedMark?
    @State private var text = ""

    var body: some View {
        let lang = store.language
        HStack {
            Text(ranked.map { NepaliNumberFormatter.num($0.rank, lang) } ?? "—")
                .frame(width: 30, alignment: .leading).fontWeight(.bold)
                .foregroundColor(ranked?.rank == 1 ? Theme.amber : .primary)
            Text(student.name).lineLimit(2)
            Spacer()
            TextField("—", text: $text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.center)
                .textFieldStyle(.roundedBorder)
                .frame(width: 70)
                .onChange(of: text) { v in
                    let normalized = String(v.map { ch -> Character in
                        if let sc = ch.unicodeScalars.first, sc.value >= 0x0966, sc.value <= 0x096F { return Character(String(sc.value - 0x0966)) }
                        return ch
                    }).trimmingCharacters(in: .whitespaces)
                    if normalized.isEmpty { store.setMark(exam: exam.id, student: student.id, value: nil) }
                    else if let d = Double(normalized), d >= 0, d <= exam.fullMarks { store.setMark(exam: exam.id, student: student.id, value: d) }
                }
            Text(ranked.map { NepaliNumberFormatter.percent($0.percent, lang) } ?? "—").font(.caption).frame(width: 50)
            Text(ranked?.grade ?? "—").fontWeight(.bold).frame(width: 40)
                .foregroundColor(ranked?.grade == "NG" ? Theme.red : Theme.green)
        }
        .onAppear { text = ranked?.marks.clean ?? "" }
    }
}

struct SettingsPane: View {
    @EnvironmentObject var store: TuitionStore
    @State private var name = ""
    @State private var phone = ""
    @State private var address = ""
    @State private var share: ShareItem? = nil
    @State private var showImporter = false
    @State private var confirmClear = false
    @State private var message: String? = nil

    private var lang: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, lang) }

    var body: some View {
        Form {
            Section(t("language")) {
                Picker(t("language"), selection: $store.language) {
                    Text("नेपाली").tag(AppLanguage.nepali)
                    Text("English").tag(AppLanguage.english)
                }
                .pickerStyle(.segmented)
            }
            Section(t("theme")) {
                Picker(t("theme"), selection: $store.theme) {
                    Text(t("system")).tag(ThemePreference.system)
                    Text(t("light")).tag(ThemePreference.light)
                    Text(t("dark")).tag(ThemePreference.dark)
                }
                .pickerStyle(.segmented)
            }
            Section(t("institute")) {
                TextField(t("instituteName"), text: $name)
                TextField(t("phone"), text: $phone).keyboardType(.phonePad)
                TextField(t("address"), text: $address)
                Button(t("save")) {
                    store.institute = InstituteProfile(name: name.isEmpty ? "मेरो ट्युसन सेन्टर" : name, phone: phone, address: address)
                    store.persist()
                    message = t("save") + " ✓"
                }
            }
            Section("JSON Backup") {
                Button { if let url = store.exportBackupFile() { share = ShareItem(items: [url]) } } label: {
                    Label(t("exportBackup"), systemImage: "square.and.arrow.up")
                }
                .accessibilityIdentifier("exportBackupButton")
                Button { showImporter = true } label: { Label(t("importBackup"), systemImage: "square.and.arrow.down") }
            }
            Section {
                Button(t("loadSample")) { store.loadSampleData(); loadProfile() }
                    .accessibilityIdentifier("loadSampleButton")
                Button(role: .destructive) { confirmClear = true } label: { Text(t("clearAll")) }
            }
            Section {
                Text(t("about")).font(.footnote).foregroundColor(.secondary)
                Text("v1.0.0 • " + t("offline")).font(.footnote).foregroundColor(.secondary)
            }
        }
        .onAppear(perform: loadProfile)
        .sheet(item: $share) { item in ShareSheet(items: item.items) }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json, .plainText, .data]) { result in
            if case .success(let url) = result {
                let access = url.startAccessingSecurityScopedResource()
                defer { if access { url.stopAccessingSecurityScopedResource() } }
                if let data = try? Data(contentsOf: url), store.importBackup(data: data) {
                    message = t("importOk"); loadProfile()
                } else {
                    message = t("importBad")
                }
            }
        }
        .confirmationDialog(t("clearConfirm"), isPresented: $confirmClear, titleVisibility: .visible) {
            Button(t("clearAll"), role: .destructive) { store.clearAll() }
        }
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button("OK") { message = nil }
        }
    }

    private func loadProfile() {
        name = store.institute.name
        phone = store.institute.phone
        address = store.institute.address
    }
}
