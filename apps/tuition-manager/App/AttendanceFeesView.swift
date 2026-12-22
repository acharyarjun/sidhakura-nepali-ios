import SwiftUI

struct AttendanceView: View {
    @EnvironmentObject var store: TuitionStore
    @State private var batchId: UUID? = nil
    @State private var day: Int = NepaliCalendar.todayEpochDay()
    @State private var mode = 0
    @State private var month: Int = 0

    private var lang: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, lang) }
    private var selectedBatch: UUID? { batchId ?? store.batches.first?.id }

    var body: some View {
        NavigationView {
            VStack(spacing: 8) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(store.batches) { b in
                            Button { batchId = b.id } label: {
                                Text(b.name).font(.subheadline).fontWeight(selectedBatch == b.id ? .semibold : .regular)
                                    .padding(.horizontal, 12).padding(.vertical, 6)
                                    .background(Capsule().fill(selectedBatch == b.id ? Theme.indigo : Color(UIColor.tertiarySystemFill)))
                                    .foregroundColor(selectedBatch == b.id ? .white : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                }
                Picker("", selection: $mode) {
                    Text(t("attendance")).tag(0)
                    Text(t("history")).tag(1)
                    Text(t("summary")).tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)

                if let b = selectedBatch {
                    switch mode {
                    case 0: daily(b)
                    case 1: history(b)
                    default: summary(b)
                    }
                } else {
                    Spacer()
                    Text(t("noBatches")).foregroundColor(.secondary)
                    Spacer()
                }
            }
            .padding(.top, 8)
            .background(Theme.bg)
            .navigationTitle(t("attendance"))
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { LanguageToggle() } }
        }
        .navigationViewStyle(.stack)
        .onAppear { if month == 0 { month = store.currentMonthIndex } }
    }

    private func daily(_ b: UUID) -> some View {
        let members = store.students(in: b)
        let marked = members.filter { store.status(student: $0.id, day: day) != nil }.count
        return VStack(spacing: 8) {
            HStack {
                Button { day -= 1 } label: { Image(systemName: "chevron.left").padding(8) }
                Spacer()
                VStack(spacing: 2) {
                    Text(NepaliCalendar.formatBs(epochDay: day, lang)).fontWeight(.bold)
                    Text(NepaliCalendar.formatAd(epochDay: day)).font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                Button { if day < store.today { day += 1 } } label: { Image(systemName: "chevron.right").padding(8) }
                    .disabled(day >= store.today)
                Button(t("today")) { day = store.today }.font(.subheadline)
            }
            .padding(.horizontal, 16)
            HStack {
                Text("\(NepaliNumberFormatter.num(marked, lang))/\(NepaliNumberFormatter.num(members.count, lang))").foregroundColor(.secondary)
                Spacer()
                Button { store.markAllPresent(members, day: day) } label: { Label(t("markAllPresent"), systemImage: "checkmark.circle.fill") }
                    .buttonStyle(.borderedProminent)
                    .disabled(members.isEmpty)
                    .accessibilityIdentifier("markAllPresentButton")
            }
            .padding(.horizontal, 16)
            List {
                if members.isEmpty { Text(t("noStudents")).foregroundColor(.secondary) }
                ForEach(members) { s in
                    let cur = store.status(student: s.id, day: day)
                    HStack(spacing: 8) {
                        AvatarView(name: s.name)
                        Text(s.name).fontWeight(.medium).lineLimit(2)
                        Spacer()
                        attButton("P", t("present"), cur == .present, Theme.green) { store.mark(student: s, day: day, status: cur == .present ? nil : .present) }
                        attButton("A", t("absent"), cur == .absent, Theme.red) { store.mark(student: s, day: day, status: cur == .absent ? nil : .absent) }
                        attButton("L", t("late"), cur == .late, Theme.amber) { store.mark(student: s, day: day, status: cur == .late ? nil : .late) }
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
    }

    private func attButton(_ letter: String, _ label: String, _ selected: Bool, _ color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 1) {
                Text(letter).fontWeight(.bold)
                Text(label).font(.system(size: 9)).lineLimit(1)
            }
            .frame(minWidth: 44)
            .padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 10).fill(selected ? color : color.opacity(0.12)))
            .foregroundColor(selected ? .white : color)
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(label)
    }

    private func history(_ b: UUID) -> some View {
        let groups = Dictionary(grouping: store.attendance.filter { $0.batchId == b }, by: { $0.epochDay })
        let days = groups.keys.sorted(by: >)
        return List {
            if days.isEmpty { Text(t("noData")).foregroundColor(.secondary) }
            ForEach(days, id: \.self) { d in
                let st = TuitionMath.stats(groups[d] ?? [])
                Button { day = d; mode = 0 } label: {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(NepaliCalendar.formatBs(epochDay: d, lang)).fontWeight(.semibold).foregroundColor(.primary)
                            Text(NepaliCalendar.formatAd(epochDay: d)).font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        StatusChip(text: String(t("present").prefix(1)) + " " + NepaliNumberFormatter.num(st.present, lang), color: Theme.green)
                        StatusChip(text: String(t("absent").prefix(1)) + " " + NepaliNumberFormatter.num(st.absent, lang), color: Theme.red)
                        StatusChip(text: String(t("late").prefix(1)) + " " + NepaliNumberFormatter.num(st.late, lang), color: Theme.amber)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func summary(_ b: UUID) -> some View {
        let members = store.students(in: b)
        let recs = store.attendance.filter { $0.batchId == b && NepaliCalendar.monthIndex(forEpochDay: $0.epochDay) == month }
        let overall = TuitionMath.stats(recs)
        return VStack(spacing: 6) {
            HStack {
                Button { month -= 1 } label: { Image(systemName: "chevron.left").padding(8) }
                Text(NepaliCalendar.formatMonthIndex(month, lang)).font(.headline)
                Button { month += 1 } label: { Image(systemName: "chevron.right").padding(8) }
            }
            Text(t("attendancePct") + ": " + (overall.total == 0 ? "—" : NepaliNumberFormatter.percent(overall.percent, lang)))
                .font(.subheadline).foregroundColor(.secondary)
            List {
                ForEach(members) { s in
                    let st = TuitionMath.stats(recs.filter { $0.studentId == s.id })
                    HStack {
                        Text(s.name)
                        Spacer()
                        Text("\(NepaliNumberFormatter.num(st.present, lang))/\(NepaliNumberFormatter.num(st.absent, lang))/\(NepaliNumberFormatter.num(st.late, lang))")
                            .font(.caption).foregroundColor(.secondary)
                        Text(st.total == 0 ? "—" : NepaliNumberFormatter.percent(st.percent, lang))
                            .fontWeight(.bold)
                            .foregroundColor(st.total == 0 ? .secondary : (st.percent >= 80 ? Theme.green : (st.percent >= 60 ? Theme.amber : Theme.red)))
                            .frame(width: 60, alignment: .trailing)
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
    }
}

struct FeesView: View {
    @EnvironmentObject var store: TuitionStore
    @State private var month: Int = 0
    @State private var filter = 0
    @State private var payFor: Student? = nil
    @State private var receipt: FeePayment? = nil
    @State private var share: ShareItem? = nil

    private var lang: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, lang) }

    var body: some View {
        NavigationView {
            VStack(spacing: 8) {
                HStack {
                    Button { month -= 1 } label: { Image(systemName: "chevron.left").padding(8) }
                    Text(NepaliCalendar.formatMonthIndex(month, lang)).font(.title3).fontWeight(.bold)
                    Button { month += 1 } label: { Image(systemName: "chevron.right").padding(8) }
                }
                let rows = store.activeStudents.map { s -> (Student, FeeStatus, MonthDue?) in
                    let fs = store.feeStatus(s)
                    return (s, fs, fs.months.first { $0.bsMonthIndex == month })
                }
                let pendingMonth = rows.reduce(Int64(0)) { $0 + ($1.2?.duePaisa ?? 0) }
                HStack(spacing: 10) {
                    StatCard(label: t("collected"), value: NepaliNumberFormatter.currency(store.collected(inMonth: month), lang), color: Theme.green)
                    StatCard(label: t("pendingMonth"), value: NepaliNumberFormatter.currency(pendingMonth, lang), color: Theme.red)
                }
                .padding(.horizontal, 16)
                Picker("", selection: $filter) {
                    Text(t("all")).tag(0)
                    Text(t("pending")).tag(1)
                    Text(t("paid")).tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)

                let shown = rows.filter { r in
                    switch filter {
                    case 1: return (r.2?.duePaisa ?? 0) > 0 || (r.2 == nil && r.1.pendingPaisa > 0)
                    case 2: return r.2?.settled ?? false
                    default: return true
                    }
                }.sorted { $0.0.name < $1.0.name }

                List {
                    if shown.isEmpty { Text(t("noData")).foregroundColor(.secondary) }
                    ForEach(shown, id: \.0.id) { r in
                        VStack(alignment: .leading, spacing: 8) {
                            NavigationLink(destination: StudentDetailView(studentId: r.0.id)) {
                                HStack(spacing: 12) {
                                    AvatarView(name: r.0.name)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(r.0.name).fontWeight(.semibold)
                                        Text(store.batchName(r.0.batchId)).font(.caption).foregroundColor(.secondary)
                                        Text(t("totalPending") + ": " + NepaliNumberFormatter.currency(r.1.pendingPaisa, lang))
                                            .font(.caption).foregroundColor(r.1.pendingPaisa > 0 ? Theme.red : Theme.green)
                                    }
                                    Spacer()
                                    if let m = r.2 {
                                        if m.settled { StatusChip(text: t("paid"), color: Theme.green) }
                                        else if m.paidPaisa > 0 { StatusChip(text: t("partial"), color: Theme.amber) }
                                        else { StatusChip(text: t("pending"), color: Theme.red) }
                                    }
                                }
                            }
                            HStack {
                                Spacer()
                                if r.1.pendingPaisa > 0 {
                                    Button {
                                        share = ShareItem(items: [TuitionMath.feeReminder(student: r.0, pending: r.1.pendingPaisa, unpaidMonths: r.1.unpaidMonths.map { NepaliCalendar.formatMonthIndex($0.bsMonthIndex, lang) }, institute: store.institute, lang: lang)])
                                    } label: { Label(t("remind"), systemImage: "paperplane") }
                                    .buttonStyle(.borderless)
                                }
                                Button { payFor = r.0 } label: { Text(t("recordPayment")) }
                                    .buttonStyle(.bordered)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listStyle(.insetGrouped)
            }
            .padding(.top, 8)
            .background(Theme.bg)
            .navigationTitle(t("feesTitle"))
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { LanguageToggle() } }
            .sheet(item: $payFor) { s in PaymentSheet(student: s, defaultMonth: month) { p in receipt = p } }
            .sheet(item: $receipt) { p in ReceiptSheet(payment: p) }
            .sheet(item: $share) { item in ShareSheet(items: item.items) }
        }
        .navigationViewStyle(.stack)
        .onAppear { if month == 0 { month = store.currentMonthIndex } }
    }
}
