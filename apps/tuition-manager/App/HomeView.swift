import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: TuitionStore
    @Binding var tab: Int

    private var lang: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, lang) }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 12) {
                    header
                    let active = store.activeStudents
                    let todayRecs = store.attendance.filter { $0.epochDay == store.today }
                    let attended = todayRecs.filter { $0.status != .absent }.count
                    let cur = store.currentMonthIndex
                    let statuses = active.map { ($0, store.feeStatus($0)) }
                    let pendingMonth = statuses.reduce(Int64(0)) { acc, pair in acc + (pair.1.months.first { $0.bsMonthIndex == cur }?.duePaisa ?? 0) }
                    let totalPending = statuses.reduce(Int64(0)) { $0 + $1.1.pendingPaisa }

                    HStack(spacing: 10) {
                        StatCard(label: t("activeStudents"), value: NepaliNumberFormatter.num(active.count, lang), color: Theme.indigoLight,
                                 sub: NepaliNumberFormatter.num(store.batches.count, lang) + " " + t("batches"))
                        StatCard(label: t("todayAttendance"),
                                 value: todayRecs.isEmpty ? "—" : NepaliNumberFormatter.percent(Double(attended) * 100 / Double(todayRecs.count), lang),
                                 color: Theme.teal,
                                 sub: todayRecs.isEmpty ? t("attendance") : "\(NepaliNumberFormatter.num(attended, lang))/\(NepaliNumberFormatter.num(todayRecs.count, lang))")
                    }
                    HStack(spacing: 10) {
                        StatCard(label: t("collected"), value: NepaliNumberFormatter.currency(store.collected(inMonth: cur), lang), color: Theme.green,
                                 sub: NepaliCalendar.formatMonthIndex(cur, lang))
                        StatCard(label: t("totalPending"), value: NepaliNumberFormatter.currency(totalPending, lang), color: Theme.red,
                                 sub: t("pendingMonth") + ": " + NepaliNumberFormatter.currency(pendingMonth, lang))
                    }

                    HStack(spacing: 10) {
                        Button { tab = 3 } label: {
                            Label(t("attendance"), systemImage: "checkmark.circle").frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("goAttendance")
                        Button { tab = 4 } label: {
                            Label(t("feesTitle"), systemImage: "banknote").frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier("goFees")
                    }

                    if store.students.isEmpty && store.batches.isEmpty {
                        VStack(spacing: 12) {
                            Text(t("noData")).foregroundColor(.secondary)
                            Button(t("loadSample")) { store.loadSampleData() }.buttonStyle(.borderedProminent)
                        }
                        .padding(24)
                    }

                    let due = statuses.filter { $0.1.pendingPaisa > 0 }.sorted { $0.1.pendingPaisa > $1.1.pendingPaisa }
                    if !due.isEmpty {
                        sectionTitle(t("dueStudents"))
                        ForEach(due.prefix(8), id: \.0.id) { pair in
                            NavigationLink(destination: StudentDetailView(studentId: pair.0.id)) {
                                HStack {
                                    AvatarView(name: pair.0.name, color: Theme.red)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(pair.0.name).fontWeight(.semibold).foregroundColor(.primary)
                                        Text(store.batchName(pair.0.batchId)).font(.caption).foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text(NepaliNumberFormatter.currency(pair.1.pendingPaisa, lang)).fontWeight(.bold).foregroundColor(Theme.red)
                                        Text(t("pending")).font(.caption2).foregroundColor(Theme.red)
                                    }
                                }
                                .cardStyle()
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    sectionTitle(t("batchesTitle"))
                    ForEach(store.batches) { b in
                        let members = store.students(in: b.id)
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(b.name).fontWeight(.semibold)
                                Text([b.subject, b.timeLabel].filter { !$0.isEmpty }.joined(separator: " • ")).font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(NepaliNumberFormatter.num(members.count, lang) + " " + t("students")).font(.subheadline)
                                Text(NepaliNumberFormatter.currency(b.defaultFeePaisa, lang)).font(.caption).foregroundColor(Theme.indigo)
                            }
                        }
                        .cardStyle()
                    }
                }
                .padding(16)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.bg)
            .navigationTitle(t("appName"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { LanguageToggle() } }
        }
        .navigationViewStyle(.stack)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(store.institute.name).font(.title2).fontWeight(.bold).foregroundColor(.white)
            Text(t("appName") + " • " + t("offline")).font(.caption).foregroundColor(.white.opacity(0.85))
            Text(NepaliCalendar.formatAdWithBs(epochDay: store.today, lang)).font(.subheadline).fontWeight(.medium).foregroundColor(.white)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22).fill(Theme.indigo))
    }

    private func sectionTitle(_ s: String) -> some View {
        HStack { Text(s).font(.headline); Spacer() }.padding(.top, 6)
    }
}
