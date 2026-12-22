import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: WeddingStore
    @Binding var tab: Int

    private var l: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, l) }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 12) {
                    hero
                    budgetCard
                    HStack(spacing: 12) {
                        let rows = store.taskRows()
                        StatCard(label: t("checklistProgress"), value: Fmt.num(rows.filter { $0.task.done }.count, l) + "/" + Fmt.num(rows.count, l), color: Theme.crimson)
                        let booked = store.data.quotes.filter { $0.booked }.count
                        StatCard(label: t("bookedVendors"), value: Fmt.num(booked, l), color: Theme.marigoldDeep, sub: Fmt.num(store.data.quotes.count, l) + " " + t("quotes"))
                    }
                    HStack(spacing: 12) {
                        StatCard(label: t("advancePaid"), value: Fmt.compact(store.advancePaid, l), color: Theme.emerald)
                        StatCard(label: t("balanceDue"), value: Fmt.compact(store.balanceDue, l), color: Theme.indigo)
                    }
                    HStack(spacing: 12) {
                        let gs = store.guestStats
                        StatCard(label: t("guests"), value: Fmt.num(gs.people, l), color: Theme.rose, sub: Fmt.num(gs.families, l) + " " + t("families"))
                        StatCard(label: t("confirmed"), value: Fmt.num(gs.confirmedPeople, l), color: Color(red: 0.06, green: 0.46, blue: 0.43))
                    }
                    quickActions
                    nextTasks
                }
                .padding(16)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.bg)
            .navigationTitle("💍 " + t("appName"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { LanguageToggle() } }
        }
        .navigationViewStyle(.stack)
    }

    private var hero: some View {
        let p = store.profile
        let names = [p.brideName, p.groomName].filter { !$0.isEmpty }
        return VStack(alignment: .leading, spacing: 6) {
            Text(names.isEmpty ? t("heroTitle") : names.joined(separator: " ❤ "))
                .font(.title2).fontWeight(.bold).foregroundColor(.white)
            Text(t("heroSub")).font(.footnote).foregroundColor(.white.opacity(0.9))
            HStack(alignment: .lastTextBaseline, spacing: 8) {
                if let d = store.daysToWedding {
                    if d > 0 {
                        Text(Fmt.num(d, l)).font(.system(size: 40, weight: .heavy)).foregroundColor(Theme.marigold)
                        Text(t("daysToGo")).foregroundColor(.white)
                    } else if d == 0 {
                        Text("🎉 " + t("today")).font(.title3).fontWeight(.bold).foregroundColor(Theme.marigold)
                    } else {
                        Text(Fmt.num(-d, l) + " " + t("daysAgo")).fontWeight(.bold).foregroundColor(Theme.marigold)
                    }
                } else {
                    Text("📅 " + t("setDate")).fontWeight(.bold).foregroundColor(Theme.marigold)
                }
            }
            .padding(.top, 8)
            if p.weddingEpochDay >= 0 {
                Text(Fmt.formatDay(p.weddingEpochDay) + " · " + store.cityName(p.city)).font(.caption).foregroundColor(.white.opacity(0.85))
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [Theme.crimsonDeep, Theme.crimson, Theme.rose], startPoint: .topLeading, endPoint: .bottomTrailing))
        .cornerRadius(24)
    }

    private var budgetCard: some View {
        let b = store.budget
        return Button { tab = 3 } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(t("budgetLeft")).fontWeight(.semibold).foregroundColor(.primary)
                    Spacer()
                    Text(Fmt.currency(b.remainingPaisa, l)).fontWeight(.bold).foregroundColor(b.overBudget ? Theme.red : Theme.emerald)
                }
                ProgressLine(fraction: b.usedFraction, color: b.overBudget ? Theme.red : Theme.marigoldDeep)
                HStack {
                    Text(t("spent") + ": " + Fmt.compact(b.spentPaisa, l)).font(.caption).foregroundColor(.secondary)
                    Spacer()
                    Text(t("totalBudget") + ": " + Fmt.compact(b.totalBudgetPaisa, l)).font(.caption).foregroundColor(.secondary)
                }
            }
            .cardStyle()
        }
        .buttonStyle(.plain)
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(t("quickActions")).font(.headline)
            HStack(spacing: 8) {
                quick("🏛️ " + t("tabGuide"), 1)
                quick("⚖️ " + t("tabCompare"), 2)
                quick("💰 " + t("tabBudget"), 3)
                quick("📋 " + t("tabPlan"), 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func quick(_ label: String, _ target: Int) -> some View {
        Button { tab = target } label: {
            Text(label).font(.caption).fontWeight(.semibold).lineLimit(1).minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity).padding(.vertical, 10)
                .background(RoundedRectangle(cornerRadius: 12).stroke(Theme.crimson.opacity(0.5)))
                .foregroundColor(Theme.crimson)
        }
    }

    private var nextTasks: some View {
        let upcoming = store.taskRows().filter { !$0.task.done }
            .sorted { ($0.daysBefore ?? -999) > ($1.daysBefore ?? -999) }
            .prefix(5)
        return VStack(alignment: .leading, spacing: 8) {
            Text(t("nextTasks")).font(.headline)
            if upcoming.isEmpty { Text("🎉 " + t("done")).foregroundColor(Theme.emerald) }
            ForEach(Array(upcoming)) { r in
                HStack {
                    Button { store.setTaskDone(r.task, true) } label: {
                        Image(systemName: "circle").foregroundColor(Theme.crimson)
                    }
                    .buttonStyle(.plain)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(r.title).font(.subheadline)
                        if let db = r.daysBefore {
                            Text(db >= 0 ? Fmt.num(db, l) + " " + t("daysBefore") : Fmt.num(-db, l) + " " + t("afterWedding"))
                                .font(.caption2).foregroundColor(.secondary)
                        }
                    }
                    Spacer()
                }
                .cardStyle()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
