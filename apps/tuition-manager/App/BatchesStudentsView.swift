import SwiftUI

struct BatchesView: View {
    @EnvironmentObject var store: TuitionStore
    @State private var editing: Batch? = nil
    @State private var showAdd = false

    private var lang: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, lang) }

    var body: some View {
        NavigationView {
            List {
                if store.batches.isEmpty {
                    Text(t("noData")).foregroundColor(.secondary)
                }
                ForEach(store.batches.sorted { $0.name < $1.name }) { b in
                    let members = store.students(in: b.id)
                    let pending = members.reduce(Int64(0)) { $0 + store.feeStatus($1).pendingPaisa }
                    NavigationLink(destination: StudentsView(batchFilter: b.id, embedded: true)) {
                        HStack(spacing: 12) {
                            AvatarView(name: b.name)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(b.name).fontWeight(.bold)
                                Text([b.subject, b.timeLabel].filter { !$0.isEmpty }.joined(separator: " • ")).font(.caption).foregroundColor(.secondary)
                                HStack(spacing: 6) {
                                    StatusChip(text: NepaliNumberFormatter.num(members.count, lang) + " " + t("students"), color: Theme.indigo)
                                    if pending > 0 { StatusChip(text: t("pending") + " " + NepaliNumberFormatter.currency(pending, lang), color: Theme.red) }
                                }
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text(NepaliNumberFormatter.currency(b.defaultFeePaisa, lang)).font(.subheadline).fontWeight(.semibold).foregroundColor(Theme.indigo)
                                Button { editing = b } label: { Image(systemName: "pencil") }
                                    .buttonStyle(.borderless)
                                    .accessibilityLabel(t("edit"))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(t("batchesTitle"))
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { LanguageToggle() }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showAdd = true } label: { Label(t("addBatch"), systemImage: "plus") }
                        .accessibilityIdentifier("addBatchButton")
                }
            }
            .sheet(isPresented: $showAdd) { BatchEditor(batch: nil) }
            .sheet(item: $editing) { b in BatchEditor(batch: b) }
        }
        .navigationViewStyle(.stack)
    }
}

struct BatchEditor: View {
    @EnvironmentObject var store: TuitionStore
    @Environment(\.dismiss) private var dismiss
    let batch: Batch?
    @State private var name = ""
    @State private var subject = ""
    @State private var time = ""
    @State private var fee = ""
    @State private var confirmDelete = false

    private func t(_ k: String) -> String { L.t(k, store.language) }

    var body: some View {
        NavigationView {
            Form {
                TextField(t("batchName"), text: $name).accessibilityIdentifier("batchNameField")
                TextField(t("subject"), text: $subject)
                TextField(t("time") + " (6:00 – 7:30 AM)", text: $time)
                TextField(t("defaultFee"), text: $fee).keyboardType(.decimalPad)
                if batch != nil {
                    Button(role: .destructive) { confirmDelete = true } label: { Label(t("delete"), systemImage: "trash") }
                }
            }
            .navigationTitle(batch == nil ? t("addBatch") : t("editBatch"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(t("cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(t("save")) {
                        var b = batch ?? Batch(name: "")
                        b.name = name.trimmingCharacters(in: .whitespaces)
                        b.subject = subject.trimmingCharacters(in: .whitespaces)
                        b.timeLabel = time.trimmingCharacters(in: .whitespaces)
                        b.defaultFeePaisa = NepaliNumberFormatter.parseRupeesToPaisa(fee, allowZero: true) ?? 0
                        store.saveBatch(b)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .confirmationDialog(t("delete"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(t("delete"), role: .destructive) {
                    if let b = batch { store.deleteBatch(b) }
                    dismiss()
                }
            } message: {
                Text(store.language == .nepali ? "यो ब्याच र यसका विद्यार्थी, हाजिरी, शुल्क र नतिजा मेटिनेछ।" : "This batch and its students, attendance, fees and results will be deleted.")
            }
        }
        .navigationViewStyle(.stack)
        .onAppear {
            if let b = batch {
                name = b.name; subject = b.subject; time = b.timeLabel; fee = String(b.defaultFeePaisa / 100)
            }
        }
    }
}

struct StudentsView: View {
    @EnvironmentObject var store: TuitionStore
    var batchFilter: UUID?
    var embedded: Bool = false
    @State private var filter: UUID? = nil
    @State private var query = ""
    @State private var showAdd = false
    @State private var initialized = false

    private var lang: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, lang) }

    private var list: [Student] {
        store.students.filter { s in
            (filter == nil || s.batchId == filter) &&
            (query.isEmpty || s.name.localizedCaseInsensitiveContains(query) || s.guardianPhone.contains(query) || s.guardianName.localizedCaseInsensitiveContains(query))
        }.sorted { $0.name < $1.name }
    }

    var body: some View {
        if embedded {
            content
        } else {
            NavigationView { content }.navigationViewStyle(.stack)
        }
    }

    private var content: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    chip(t("all"), selected: filter == nil) { filter = nil }
                    ForEach(store.batches) { b in
                        chip(b.name, selected: filter == b.id) { filter = b.id }
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 8)
            }
            List {
                if list.isEmpty {
                    Text(store.batches.isEmpty ? t("noBatches") : t("noStudents")).foregroundColor(.secondary)
                }
                ForEach(list) { s in
                    NavigationLink(destination: StudentDetailView(studentId: s.id)) {
                        StudentRow(student: s)
                    }
                    .accessibilityIdentifier("studentRow_\(s.name)")
                }
            }
            .listStyle(.insetGrouped)
        }
        .background(Theme.bg)
        .searchable(text: $query, prompt: t("search"))
        .navigationTitle(batchFilter.flatMap { store.batch($0)?.name } ?? t("students"))
        .toolbar {
            if !embedded { ToolbarItem(placement: .navigationBarLeading) { LanguageToggle() } }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showAdd = true } label: { Label(t("addStudent"), systemImage: "person.badge.plus") }
                    .accessibilityIdentifier("addStudentButton")
                    .disabled(store.batches.isEmpty)
            }
        }
        .sheet(isPresented: $showAdd) { StudentEditor(student: nil, defaultBatch: filter) }
        .onAppear {
            if !initialized { filter = batchFilter; initialized = true }
        }
    }

    private func chip(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.subheadline).fontWeight(selected ? .semibold : .regular)
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(Capsule().fill(selected ? Theme.indigo : Color(UIColor.tertiarySystemFill)))
                .foregroundColor(selected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}

struct StudentRow: View {
    @EnvironmentObject var store: TuitionStore
    let student: Student

    var body: some View {
        let lang = store.language
        let fs = store.feeStatus(student)
        let att = store.attendanceStats(for: student)
        HStack(spacing: 12) {
            AvatarView(name: student.name)
            VStack(alignment: .leading, spacing: 2) {
                Text(student.name).fontWeight(.semibold)
                Text(store.batchName(student.batchId) + (student.guardianPhone.isEmpty ? "" : " • " + student.guardianPhone)).font(.caption).foregroundColor(.secondary)
                Text(L.t("attendancePct", lang) + " " + (att.total == 0 ? "—" : NepaliNumberFormatter.percent(att.percent, lang)) + " • " + NepaliNumberFormatter.currency(student.monthlyFeePaisa, lang))
                    .font(.caption).foregroundColor(.secondary)
            }
            Spacer()
            if fs.pendingPaisa > 0 {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(NepaliNumberFormatter.currency(fs.pendingPaisa, lang)).fontWeight(.bold).foregroundColor(Theme.red)
                    StatusChip(text: L.t("pending", lang), color: Theme.red)
                }
            } else {
                StatusChip(text: L.t("paid", lang), color: Theme.green)
            }
        }
        .padding(.vertical, 2)
    }
}

struct StudentEditor: View {
    @EnvironmentObject var store: TuitionStore
    @Environment(\.dismiss) private var dismiss
    let student: Student?
    var defaultBatch: UUID?
    @State private var name = ""
    @State private var guardian = ""
    @State private var phone = ""
    @State private var batchId: UUID? = nil
    @State private var fee = ""
    @State private var notes = ""
    @State private var active = true
    @State private var joinDate = Date()

    private var lang: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, lang) }

    var body: some View {
        NavigationView {
            Form {
                TextField(t("studentName"), text: $name).accessibilityIdentifier("studentNameField")
                TextField(t("guardianName"), text: $guardian)
                TextField(t("guardianPhone"), text: $phone).keyboardType(.phonePad)
                Picker(t("batch"), selection: $batchId) {
                    ForEach(store.batches) { b in Text(b.name).tag(Optional(b.id)) }
                }
                .onChange(of: batchId) { newValue in
                    if student == nil, let b = newValue.flatMap({ store.batch($0) }) { fee = String(b.defaultFeePaisa / 100) }
                }
                TextField(t("monthlyFee") + " (Rs.)", text: $fee).keyboardType(.decimalPad)
                DatePicker(t("joinDate"), selection: $joinDate, displayedComponents: .date)
                Text(NepaliCalendar.formatBs(epochDay: NepaliCalendar.localEpochDay(joinDate), lang)).font(.caption).foregroundColor(.secondary)
                TextField(t("notes"), text: $notes, axis: .vertical)
                Toggle(t("active"), isOn: $active)
            }
            .navigationTitle(student == nil ? t("addStudent") : t("editStudent"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(t("cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(t("save")) {
                        guard let b = batchId else { return }
                        var s = student ?? Student(name: "", batchId: b, joinEpochDay: store.today)
                        s.name = name.trimmingCharacters(in: .whitespaces)
                        s.guardianName = guardian.trimmingCharacters(in: .whitespaces)
                        s.guardianPhone = phone.trimmingCharacters(in: .whitespaces)
                        s.batchId = b
                        s.monthlyFeePaisa = NepaliNumberFormatter.parseRupeesToPaisa(fee, allowZero: true) ?? 0
                        s.joinEpochDay = NepaliCalendar.localEpochDay(joinDate)
                        s.notes = notes.trimmingCharacters(in: .whitespaces)
                        s.active = active
                        store.saveStudent(s)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || batchId == nil)
                }
            }
        }
        .navigationViewStyle(.stack)
        .onAppear {
            if let s = student {
                name = s.name; guardian = s.guardianName; phone = s.guardianPhone; batchId = s.batchId
                fee = String(s.monthlyFeePaisa / 100); notes = s.notes; active = s.active
                joinDate = NepaliCalendar.date(fromEpochDay: s.joinEpochDay)
            } else {
                let b = defaultBatch ?? store.batches.first?.id
                batchId = b
                if let bb = b.flatMap({ store.batch($0) }) { fee = String(bb.defaultFeePaisa / 100) }
            }
        }
    }
}
