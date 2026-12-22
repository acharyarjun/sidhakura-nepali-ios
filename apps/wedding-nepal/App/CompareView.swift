import SwiftUI

struct QuoteEditor: View {
    @EnvironmentObject var store: WeddingStore
    @Environment(\.dismiss) private var dismiss
    let existing: Quote?
    let defaultCategory: String

    @State private var category = ""
    @State private var name = ""
    @State private var city = "kathmandu"
    @State private var quoted = ""
    @State private var advance = ""
    @State private var includes = ""
    @State private var contact = ""
    @State private var booked = false
    @State private var loaded = false

    private var l: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, l) }

    var body: some View {
        NavigationView {
            Form {
                Section(t("category")) {
                    Picker(t("category"), selection: $category) {
                        ForEach(store.categories) { c in Text(c.emoji + " " + c.name(l)).tag(c.id) }
                    }
                }
                Section {
                    TextField(t("vendorName"), text: $name)
                    Picker(t("city"), selection: $city) {
                        ForEach(store.cities) { c in Text(c.name(l)).tag(c.id) }
                    }
                    TextField(t("quotedInput"), text: $quoted).keyboardType(.decimalPad)
                    TextField(t("advanceInput"), text: $advance).keyboardType(.decimalPad)
                    TextField(t("includes"), text: $includes)
                    TextField(t("contact"), text: $contact)
                    Toggle(t("booked"), isOn: $booked)
                }
                if existing != nil {
                    Section {
                        Button(role: .destructive) {
                            if let e = existing { store.deleteQuote(e) }
                            dismiss()
                        } label: { Text(t("delete")) }
                    }
                }
            }
            .navigationTitle(existing == nil ? t("addQuote") : t("edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(t("cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(t("save")) { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || Fmt.parseRupeesToPaisa(quoted) == nil)
                }
            }
            .onAppear {
                guard !loaded else { return }
                loaded = true
                if let e = existing {
                    category = e.category; name = e.vendorName; city = e.city
                    quoted = String(e.quotedPaisa / 100); advance = e.advancePaisa == 0 ? "" : String(e.advancePaisa / 100)
                    includes = e.includes; contact = e.contactNote; booked = e.booked
                } else {
                    category = defaultCategory
                    city = store.profile.city
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    private func save() {
        guard let qp = Fmt.parseRupeesToPaisa(quoted) else { return }
        let ap = advance.isEmpty ? 0 : (Fmt.parseRupeesToPaisa(advance, allowZero: true) ?? 0)
        var q = existing ?? Quote(category: category, vendorName: name)
        q.category = category
        q.vendorName = name.trimmingCharacters(in: .whitespaces)
        q.city = city
        q.quotedPaisa = qp
        q.advancePaisa = ap
        q.includes = includes.trimmingCharacters(in: .whitespaces)
        q.contactNote = contact.trimmingCharacters(in: .whitespaces)
        q.booked = booked
        store.saveQuote(q)
        dismiss()
    }
}

struct CompareView: View {
    @EnvironmentObject var store: WeddingStore
    @State private var selected = "all"
    @State private var showAdd = false
    @State private var editing: Quote? = nil

    private var l: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, l) }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text(t("compareTitle")).font(.title2).fontWeight(.bold)
                    Text(t("compareSub")).font(.caption).foregroundColor(.secondary)
                    ChipPicker(options: [("all", t("all"))] + store.categories.map { ($0.id, $0.emoji + " " + $0.name(l)) }, selection: $selected)
                    HStack(spacing: 10) {
                        StatCard(label: t("advancePaid"), value: Fmt.compact(store.advancePaid, l), color: Theme.emerald)
                        StatCard(label: t("balanceDue"), value: Fmt.compact(store.balanceDue, l), color: Theme.marigoldDeep)
                    }
                    let cats = store.categories.filter { c in (selected == "all" || c.id == selected) && store.data.quotes.contains { $0.category == c.id } }
                    if cats.isEmpty {
                        VStack(spacing: 10) {
                            Text(t("noQuotes")).foregroundColor(.secondary).multilineTextAlignment(.center)
                            Button { showAdd = true } label: { Label(t("addQuote"), systemImage: "plus") }.buttonStyle(.borderedProminent)
                        }
                        .frame(maxWidth: .infinity).padding(30)
                    }
                    ForEach(cats) { c in
                        categorySection(c)
                    }
                }
                .padding(16)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.bg)
            .navigationTitle(t("tabCompare"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { showAdd = true } label: { Image(systemName: "plus.circle.fill") }.accessibilityLabel(t("addQuote"))
                }
                ToolbarItem(placement: .navigationBarTrailing) { LanguageToggle() }
            }
            .sheet(isPresented: $showAdd) {
                QuoteEditor(existing: nil, defaultCategory: selected == "all" ? (store.categories.first?.id ?? "venue") : selected)
            }
            .sheet(item: $editing) { q in QuoteEditor(existing: q, defaultCategory: q.category) }
        }
        .navigationViewStyle(.stack)
    }

    @ViewBuilder
    private func categorySection(_ c: VendorCategory) -> some View {
        let qs = store.data.quotes.filter { $0.category == c.id }
            .sorted { a, b in a.booked != b.booked ? a.booked : a.quotedPaisa < b.quotedPaisa }
        let lowest = qs.min { $0.quotedPaisa < $1.quotedPaisa }
        let highest = qs.max { $0.quotedPaisa < $1.quotedPaisa }
        Text(c.emoji + " " + c.name(l)).font(.headline).padding(.top, 6)
        if qs.count > 1, let lo = lowest, let hi = highest {
            Text(t("lowest") + ": " + Fmt.currency(lo.quotedPaisa, l) + "   ·   " + t("highest") + ": " + Fmt.currency(hi.quotedPaisa, l))
                .font(.caption).foregroundColor(.secondary)
        }
        ForEach(qs) { q in
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(q.vendorName).font(.headline)
                        Text(store.cityName(q.city)).font(.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                    if q.booked { Chip(text: "✓ " + t("booked"), color: Theme.crimson) }
                    else if qs.count > 1 && lowest?.id == q.id { Chip(text: t("lowest"), color: Theme.emerald) }
                }
                HStack {
                    money(t("quoted"), q.quotedPaisa)
                    Spacer()
                    money(t("advance"), q.advancePaisa)
                    Spacer()
                    money(t("balance"), q.balancePaisa)
                }
                if !q.includes.isEmpty { Text(q.includes).font(.caption) }
                if !q.contactNote.isEmpty { Text("📝 " + q.contactNote).font(.caption).foregroundColor(.secondary) }
                HStack {
                    Button { store.toggleBooked(q) } label: {
                        Text(q.booked ? "↩ " + t("unbook") : "✓ " + t("markBooked")).font(.caption).fontWeight(.semibold)
                    }
                    Spacer()
                    Button { editing = q } label: { Image(systemName: "pencil") }
                    Button(role: .destructive) { store.deleteQuote(q) } label: { Image(systemName: "trash") }
                }
                .buttonStyle(.borderless)
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 16).fill(q.booked ? Theme.crimson.opacity(0.10) : Theme.card))
        }
    }

    private func money(_ label: String, _ v: Int64) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.caption2).foregroundColor(.secondary)
            Text(Fmt.currency(v, l)).font(.subheadline).fontWeight(.semibold).lineLimit(1).minimumScaleFactor(0.7)
        }
    }
}
