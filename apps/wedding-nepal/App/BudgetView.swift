import SwiftUI

struct BudgetView: View {
    @EnvironmentObject var store: WeddingStore
    @State private var pendingTemplate: BudgetTemplate? = nil
    @State private var scaleText = ""
    @State private var showAddLine = false
    @State private var newLineName = ""
    @State private var newLinePlanned = ""
    @State private var expenseLine: BudgetLine? = nil
    @State private var expenseTitle = ""
    @State private var expenseAmount = ""
    @State private var expanded: Set<UUID> = []
    @State private var share: ShareItem? = nil

    private var l: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, l) }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text("💰 " + t("budgetTitle")).font(.title2).fontWeight(.bold)
                    summaryCard
                    Text(t("chooseTemplate")).font(.headline).padding(.top, 4)
                    ForEach(store.templates) { tpl in templateRow(tpl) }
                    if store.data.budgetLines.isEmpty {
                        Text(t("noBudget")).foregroundColor(.secondary).frame(maxWidth: .infinity).padding(24)
                    } else {
                        exportRow
                        ForEach(store.budget.lines) { ls in lineCard(ls) }
                    }
                }
                .padding(16)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.bg)
            .navigationTitle(t("tabBudget"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { LanguageToggle() } }
            .sheet(item: $share) { item in ShareSheet(items: item.items) }
            .alert(pendingTemplate?.name(l) ?? "", isPresented: Binding(get: { pendingTemplate != nil }, set: { if !$0 { pendingTemplate = nil } })) {
                TextField(t("scaleTo"), text: $scaleText).keyboardType(.numberPad)
                Button(t("applyTemplate")) {
                    if let tpl = pendingTemplate {
                        let v = scaleText.isEmpty ? nil : Fmt.parseRupeesToPaisa(scaleText).map { $0 / 100 }
                        store.applyTemplate(tpl, totalRupees: v)
                    }
                    scaleText = ""
                    pendingTemplate = nil
                }
                Button(t("cancel"), role: .cancel) { scaleText = ""; pendingTemplate = nil }
            } message: {
                Text(store.data.budgetLines.isEmpty ? t("scaleTo") : "⚠ " + t("templateWarn"))
            }
            .alert(t("addLine"), isPresented: $showAddLine) {
                TextField(t("lineName"), text: $newLineName)
                TextField(t("planned") + " (Rs.)", text: $newLinePlanned).keyboardType(.numberPad)
                Button(t("save")) {
                    if !newLineName.trimmingCharacters(in: .whitespaces).isEmpty {
                        let p = newLinePlanned.isEmpty ? 0 : (Fmt.parseRupeesToPaisa(newLinePlanned, allowZero: true) ?? 0)
                        store.addLine(name: newLineName.trimmingCharacters(in: .whitespaces), plannedPaisa: p)
                    }
                    newLineName = ""; newLinePlanned = ""
                }
                Button(t("cancel"), role: .cancel) { newLineName = ""; newLinePlanned = "" }
            }
            .alert(t("addExpense"), isPresented: Binding(get: { expenseLine != nil }, set: { if !$0 { expenseLine = nil } })) {
                TextField(t("expenseTitle"), text: $expenseTitle)
                TextField(t("amount"), text: $expenseAmount).keyboardType(.numberPad)
                Button(t("save")) {
                    if let line = expenseLine, let a = Fmt.parseRupeesToPaisa(expenseAmount) {
                        let title = expenseTitle.trimmingCharacters(in: .whitespaces)
                        store.addExpense(lineId: line.id, title: title.isEmpty ? line.name(l) : title, amountPaisa: a)
                    }
                    expenseTitle = ""; expenseAmount = ""; expenseLine = nil
                }
                Button(t("cancel"), role: .cancel) { expenseTitle = ""; expenseAmount = ""; expenseLine = nil }
            } message: {
                Text(expenseLine?.name(l) ?? "")
            }
        }
        .navigationViewStyle(.stack)
    }

    private var summaryCard: some View {
        let b = store.budget
        return VStack(alignment: .leading, spacing: 6) {
            Text(t("budgetLeft")).font(.caption).foregroundColor(.white.opacity(0.9))
            Text(Fmt.currency(b.remainingPaisa, l)).font(.system(size: 28, weight: .heavy)).foregroundColor(b.overBudget ? Theme.marigold : .white)
            ProgressLine(fraction: b.usedFraction, color: b.overBudget ? Theme.red : Theme.marigold, track: Color.white.opacity(0.25))
            HStack {
                Text(t("spent") + ": " + Fmt.currency(b.spentPaisa, l)).font(.caption).foregroundColor(.white)
                Spacer()
                Text(t("totalBudget") + ": " + Fmt.currency(b.totalBudgetPaisa, l)).font(.caption).foregroundColor(.white)
            }
            if b.overBudget { Text("⚠ " + t("over")).font(.caption).fontWeight(.bold).foregroundColor(Theme.marigold) }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20).fill(Theme.crimson))
    }

    private func templateRow(_ tpl: BudgetTemplate) -> some View {
        let active = store.profile.templateId == tpl.id && !store.data.budgetLines.isEmpty
        return Button { pendingTemplate = tpl } label: {
            HStack(spacing: 10) {
                Text(tpl.guests <= 100 ? "🌿" : (tpl.guests <= 300 ? "🌼" : "👑")).font(.system(size: 26))
                VStack(alignment: .leading, spacing: 2) {
                    Text(tpl.name(l)).fontWeight(.semibold).foregroundColor(.primary)
                    Text(Fmt.rupees(tpl.total, l) + " · " + Fmt.num(tpl.lines.count, l) + " " + t("lineName")).font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                if active { Chip(text: "✓", color: Theme.emerald) }
                else { Text(t("applyTemplate")).font(.caption).fontWeight(.bold).foregroundColor(Theme.crimson) }
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 14).fill(active ? Theme.marigold.opacity(0.18) : Theme.card))
        }
        .buttonStyle(.plain)
    }

    private var exportRow: some View {
        HStack(spacing: 8) {
            Button {
                if let url = store.pdfSummaryFile() { share = ShareItem(items: [url]) }
            } label: { Text("📄 " + t("exportPdf")).font(.caption).frame(maxWidth: .infinity) }
            .buttonStyle(.bordered)
            Button { share = ShareItem(items: [store.textSummary()]) } label: {
                Text("📝 " + t("exportText")).font(.caption).frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            Button { showAddLine = true } label: { Image(systemName: "plus") }
                .buttonStyle(.bordered)
                .accessibilityLabel(t("addLine"))
        }
    }

    private func lineCard(_ ls: LineStatus) -> some View {
        let line = ls.line
        let isOpen = expanded.contains(line.id)
        return VStack(alignment: .leading, spacing: 6) {
            Button {
                if isOpen { expanded.remove(line.id) } else { expanded.insert(line.id) }
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(line.name(l)).fontWeight(.semibold).foregroundColor(.primary)
                        Spacer()
                        if ls.over { Chip(text: "⚠ " + t("over"), color: Theme.red) }
                        Image(systemName: isOpen ? "chevron.up" : "chevron.down").font(.caption).foregroundColor(.secondary)
                    }
                    ProgressLine(fraction: ls.fraction, color: ls.over ? Theme.red : (ls.fraction > 0.85 ? Theme.marigoldDeep : Theme.emerald))
                    HStack {
                        Text(t("planned") + ": " + Fmt.currency(line.plannedPaisa, l))
                        Spacer()
                        Text(t("spent") + ": " + Fmt.currency(ls.spentPaisa, l))
                        Spacer()
                        Text(t("remaining") + ": " + Fmt.currency(ls.remainingPaisa, l)).foregroundColor(ls.over ? Theme.red : Theme.emerald)
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
            }
            .buttonStyle(.plain)
            if isOpen {
                Divider()
                let exps = store.data.expenses.filter { $0.lineId == line.id }
                if exps.isEmpty { Text("—").foregroundColor(.secondary) }
                ForEach(exps) { e in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(e.title).font(.subheadline)
                            Text(Fmt.formatDay(e.epochDay)).font(.caption2).foregroundColor(.secondary)
                        }
                        Spacer()
                        Text(Fmt.currency(e.amountPaisa, l)).font(.subheadline)
                        Button(role: .destructive) { store.deleteExpense(e) } label: { Image(systemName: "trash") }
                            .buttonStyle(.borderless)
                    }
                }
                HStack {
                    Button { expenseLine = line } label: { Label(t("addExpense"), systemImage: "plus").font(.subheadline) }
                    Spacer()
                    Button(role: .destructive) { store.deleteLine(line) } label: { Text(t("delete")).font(.subheadline) }
                }
                .buttonStyle(.borderless)
            }
        }
        .cardStyle()
    }
}
