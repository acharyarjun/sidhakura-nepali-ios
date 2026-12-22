import SwiftUI

struct StudentDetailView: View {
    @EnvironmentObject var store: TuitionStore
    @Environment(\.dismiss) private var dismiss
    let studentId: UUID
    @State private var showEdit = false
    @State private var showPay = false
    @State private var confirmDelete = false
    @State private var receipt: FeePayment? = nil
    @State private var share: ShareItem? = nil

    private var lang: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, lang) }

    var body: some View {
        Group {
            if let s = store.student(studentId) {
                content(s)
            } else {
                Text(t("noData")).foregroundColor(.secondary)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ s: Student) -> some View {
        let fs = store.feeStatus(s)
        let att = store.attendanceStats(for: s)
        let payments = store.payments.filter { $0.studentId == s.id }.sorted { $0.paidEpochDay > $1.paidEpochDay }
        return List {
            Section {
                if !s.guardianName.isEmpty { LabeledContent(t("guardianName"), value: s.guardianName) }
                if !s.guardianPhone.isEmpty {
                    HStack {
                        LabeledContent(t("guardianPhone"), value: s.guardianPhone)
                        if let url = URL(string: "tel://" + s.guardianPhone.filter { $0.isNumber }) {
                            Link(destination: url) { Image(systemName: "phone.fill") }
                        }
                    }
                }
                LabeledContent(t("batch"), value: store.batchName(s.batchId))
                LabeledContent(t("monthlyFee"), value: NepaliNumberFormatter.currency(s.monthlyFeePaisa, lang))
                LabeledContent(t("joinDate"), value: NepaliCalendar.formatAdWithBs(epochDay: s.joinEpochDay, lang))
                if !s.notes.isEmpty { LabeledContent(t("notes"), value: s.notes) }
                if !s.active { StatusChip(text: lang == .nepali ? "निष्क्रिय" : "Inactive", color: Theme.amber) }
            }
            Section {
                HStack(spacing: 10) {
                    StatCard(label: t("attendancePct"), value: att.total == 0 ? "—" : NepaliNumberFormatter.percent(att.percent, lang), color: Theme.teal,
                             sub: "\(t("present")) \(NepaliNumberFormatter.num(att.present, lang)) • \(t("late")) \(NepaliNumberFormatter.num(att.late, lang)) • \(t("absent")) \(NepaliNumberFormatter.num(att.absent, lang))")
                    StatCard(label: fs.pendingPaisa > 0 ? t("pending") : t("paid"),
                             value: NepaliNumberFormatter.currency(fs.pendingPaisa > 0 ? fs.pendingPaisa : fs.advancePaisa, lang),
                             color: fs.pendingPaisa > 0 ? Theme.red : Theme.green,
                             sub: fs.pendingPaisa == 0 && fs.advancePaisa > 0 ? t("advance") : nil)
                }
                .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                HStack(spacing: 8) {
                    Button { showPay = true } label: { Label(t("recordPayment"), systemImage: "plus.circle.fill").frame(maxWidth: .infinity) }
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("recordPaymentButton")
                    Button {
                        share = ShareItem(items: [reminder(s, fs)])
                    } label: { Label("SMS / WhatsApp", systemImage: "paperplane.fill").frame(maxWidth: .infinity) }
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier("remindButton")
                }
                .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
            }
            Section(t("ledger")) {
                ForEach(fs.months.reversed()) { m in
                    HStack {
                        Text(NepaliCalendar.formatMonthIndex(m.bsMonthIndex, lang)).fontWeight(.medium)
                        Spacer()
                        Text(NepaliNumberFormatter.currency(m.paidPaisa, lang) + " / " + NepaliNumberFormatter.currency(m.chargedPaisa, lang))
                            .font(.caption).foregroundColor(.secondary)
                        if m.settled { StatusChip(text: t("paid"), color: Theme.green) }
                        else if m.paidPaisa > 0 { StatusChip(text: t("partial"), color: Theme.amber) }
                        else { StatusChip(text: t("pending"), color: Theme.red) }
                    }
                }
            }
            Section(t("payments")) {
                if payments.isEmpty { Text(t("noData")).foregroundColor(.secondary) }
                ForEach(payments) { p in
                    Button { receipt = p } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(NepaliNumberFormatter.currency(p.amountPaisa, lang) + " • " + NepaliCalendar.formatMonthIndex(p.bsMonthIndex, lang))
                                    .fontWeight(.semibold).foregroundColor(.primary)
                                Text(p.receiptNo + " • " + TuitionMath.methodLabel(p.method, lang) + " • " + NepaliCalendar.formatBs(epochDay: p.paidEpochDay, lang))
                                    .font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            Label(t("receipt"), systemImage: "doc.text").font(.caption).labelStyle(.titleAndIcon)
                        }
                    }
                }
                .onDelete { idx in idx.map { payments[$0] }.forEach { store.deletePayment($0) } }
            }
        }
        .navigationTitle(s.name)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button { showEdit = true } label: { Image(systemName: "pencil") }.accessibilityLabel(t("edit"))
                Button(role: .destructive) { confirmDelete = true } label: { Image(systemName: "trash") }.accessibilityLabel(t("delete"))
            }
        }
        .sheet(isPresented: $showEdit) { StudentEditor(student: s, defaultBatch: s.batchId) }
        .sheet(isPresented: $showPay) {
            PaymentSheet(student: s, defaultMonth: nil) { saved in receipt = saved }
        }
        .sheet(item: $receipt) { p in ReceiptSheet(payment: p) }
        .sheet(item: $share) { item in ShareSheet(items: item.items) }
        .confirmationDialog(s.name, isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(t("delete"), role: .destructive) { store.deleteStudent(s); dismiss() }
        }
    }

    private func reminder(_ s: Student, _ fs: FeeStatus) -> String {
        TuitionMath.feeReminder(student: s, pending: fs.pendingPaisa, unpaidMonths: fs.unpaidMonths.map { NepaliCalendar.formatMonthIndex($0.bsMonthIndex, lang) }, institute: store.institute, lang: lang)
    }
}

struct PaymentSheet: View {
    @EnvironmentObject var store: TuitionStore
    @Environment(\.dismiss) private var dismiss
    let student: Student
    var defaultMonth: Int?
    var onSaved: (FeePayment) -> Void

    @State private var month: Int = 0
    @State private var amount = ""
    @State private var method: PayMethod = .cash
    @State private var note = ""

    private var lang: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, lang) }

    var body: some View {
        let fs = store.feeStatus(student)
        let options = Array((min(month, store.currentMonthIndex) - 6)...(store.currentMonthIndex + 2))
        NavigationView {
            Form {
                Section {
                    Text(student.name + " • " + store.batchName(student.batchId)).fontWeight(.semibold)
                    Text(t("totalPending") + ": " + NepaliNumberFormatter.currency(fs.pendingPaisa, lang))
                        .foregroundColor(fs.pendingPaisa > 0 ? Theme.red : Theme.green)
                }
                Picker(t("feeMonth"), selection: $month) {
                    ForEach(options, id: \.self) { m in Text(NepaliCalendar.formatMonthIndex(m, lang)).tag(m) }
                }
                .onChange(of: month) { m in amount = suggested(m) }
                TextField(t("amount"), text: $amount).keyboardType(.decimalPad).accessibilityIdentifier("amountField")
                Picker(t("method"), selection: $method) {
                    ForEach(PayMethod.allCases, id: \.self) { m in Text(TuitionMath.methodLabel(m, lang)).tag(m) }
                }
                .pickerStyle(.segmented)
                TextField(t("notes"), text: $note)
            }
            .navigationTitle(t("recordPayment"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(t("cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(t("save")) {
                        if let paisa = NepaliNumberFormatter.parseRupeesToPaisa(amount) {
                            let p = store.recordPayment(studentId: student.id, month: month, amount: paisa, method: method, note: note)
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onSaved(p) }
                        }
                    }
                    .disabled(NepaliNumberFormatter.parseRupeesToPaisa(amount) == nil)
                    .accessibilityIdentifier("savePaymentButton")
                }
            }
        }
        .navigationViewStyle(.stack)
        .onAppear {
            let fs = store.feeStatus(student)
            month = defaultMonth ?? fs.unpaidMonths.first?.bsMonthIndex ?? store.currentMonthIndex
            amount = suggested(month)
        }
    }

    private func suggested(_ m: Int) -> String {
        let fs = store.feeStatus(student)
        let due = fs.months.first { $0.bsMonthIndex == m }?.duePaisa ?? student.monthlyFeePaisa
        return String((due > 0 ? due : student.monthlyFeePaisa) / 100)
    }
}

struct ReceiptSheet: View {
    @EnvironmentObject var store: TuitionStore
    @Environment(\.dismiss) private var dismiss
    let payment: FeePayment
    @State private var share: ShareItem? = nil

    private var lang: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, lang) }

    var body: some View {
        let student = store.student(payment.studentId)
        NavigationView {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(store.institute.name).font(.title3).fontWeight(.bold).foregroundColor(.white)
                    Text(lang == .nepali ? "शुल्क रसिद / FEE RECEIPT" : "FEE RECEIPT / शुल्क रसिद").font(.caption).foregroundColor(.white.opacity(0.9))
                }
                .padding(18).frame(maxWidth: .infinity, alignment: .leading).background(Theme.indigo)

                List {
                    LabeledContent(lang == .nepali ? "रसिद नं." : "Receipt No.", value: payment.receiptNo)
                    LabeledContent(t("studentName"), value: student?.name ?? "—")
                    LabeledContent(t("feeMonth"), value: NepaliCalendar.formatMonthIndex(payment.bsMonthIndex, lang))
                    LabeledContent(t("date"), value: NepaliCalendar.formatAdWithBs(epochDay: payment.paidEpochDay, lang))
                    LabeledContent(t("method"), value: TuitionMath.methodLabel(payment.method, lang))
                    HStack {
                        Text(lang == .nepali ? "प्राप्त रकम" : "Amount Received")
                        Spacer()
                        Text(NepaliNumberFormatter.currency(payment.amountPaisa, lang)).font(.title2).fontWeight(.bold).foregroundColor(Theme.green)
                    }
                    if let s = student {
                        let pending = store.feeStatus(s).pendingPaisa
                        Text(pending > 0 ? t("totalPending") + ": " + NepaliNumberFormatter.currency(pending, lang) : (lang == .nepali ? "सबै शुल्क तिरेको ✓" : "All fees paid ✓"))
                            .foregroundColor(pending > 0 ? Theme.red : Theme.green).fontWeight(.semibold)
                    }
                }
                VStack(spacing: 8) {
                    Button {
                        if let s = student, let url = ReceiptPDF.make(payment: payment, student: s, batchName: store.batchName(s.batchId), pending: store.feeStatus(s).pendingPaisa, institute: store.institute, lang: lang) {
                            share = ShareItem(items: [url])
                        }
                    } label: { Label(t("pdfReceipt"), systemImage: "square.and.arrow.up").frame(maxWidth: .infinity) }
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("pdfReceiptButton")
                    Button {
                        share = ShareItem(items: [TuitionMath.receiptMessage(payment, studentName: student?.name ?? "", institute: store.institute.name, lang: lang)])
                    } label: { Label(t("shareReceipt"), systemImage: "text.bubble").frame(maxWidth: .infinity) }
                        .buttonStyle(.bordered)
                }
                .padding(16)
            }
            .navigationTitle(t("receipt"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(t("done")) { dismiss() } } }
            .sheet(item: $share) { item in ShareSheet(items: item.items) }
        }
        .navigationViewStyle(.stack)
    }
}
