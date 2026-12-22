import SwiftUI

struct GuideView: View {
    @EnvironmentObject var store: WeddingStore
    @Binding var tab: Int

    private var l: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, l) }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text(t("guideTitle")).font(.title2).fontWeight(.bold)
                    Text(t("guideSub")).font(.caption).foregroundColor(.secondary)
                    ChipPicker(options: store.cities.map { ($0.id, $0.name(l)) }, selection: Binding(get: { store.profile.city }, set: { store.setCity($0) }))
                    Text("ℹ️ " + t("rateNote"))
                        .font(.caption)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.marigold.opacity(0.15)))
                    ForEach(store.categories) { c in
                        NavigationLink(destination: CategoryDetailView(categoryId: c.id, tab: $tab)) {
                            categoryRow(c)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.bg)
            .navigationTitle(t("tabGuide"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { LanguageToggle() } }
        }
        .navigationViewStyle(.stack)
    }

    private func categoryRow(_ c: VendorCategory) -> some View {
        let tier = c.tiers.first { $0.city == store.profile.city }
        let quotes = store.data.quotes.filter { $0.category == c.id }.count
        return HStack(spacing: 12) {
            Text(c.emoji).font(.system(size: 32))
            VStack(alignment: .leading, spacing: 3) {
                Text(c.name(l)).font(.headline).foregroundColor(.primary)
                Text(t("perUnit") + " " + c.unit(l)).font(.caption).foregroundColor(.secondary)
                if let tier = tier {
                    Text(Fmt.range(tier.low, tier.high, l)).font(.subheadline).fontWeight(.semibold).foregroundColor(Theme.crimson)
                }
            }
            Spacer()
            if quotes > 0 { Chip(text: Fmt.num(quotes, l) + " " + t("quotes"), color: Theme.marigoldDeep) }
            Image(systemName: "chevron.right").font(.caption).foregroundColor(.secondary)
        }
        .cardStyle()
    }
}

struct CategoryDetailView: View {
    @EnvironmentObject var store: WeddingStore
    let categoryId: String
    @Binding var tab: Int
    @State private var showAdd = false
    @State private var checked: Set<Int> = []

    private var l: AppLanguage { store.language }
    private func t(_ k: String) -> String { L.t(k, l) }

    var body: some View {
        if let c = store.category(categoryId) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(c.summary(l)).font(.subheadline)
                    HStack {
                        Button { showAdd = true } label: {
                            Label(t("addQuote"), systemImage: "plus").frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        Button { tab = 2 } label: {
                            Text(t("viewQuotes")).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                    Text(t("priceRange") + " · " + t("city")).font(.headline)
                    VStack(spacing: 0) {
                        ForEach(c.tiers, id: \.city) { tier in
                            let sel = tier.city == store.profile.city
                            HStack {
                                Text(store.cityName(tier.city)).fontWeight(sel ? .bold : .regular).foregroundColor(sel ? Theme.crimson : .primary)
                                Spacer()
                                Text(Fmt.range(tier.low, tier.high, l)).fontWeight(sel ? .bold : .medium)
                            }
                            .padding(.vertical, 8)
                            Divider()
                        }
                    }
                    .cardStyle()
                    Text(t("packages")).font(.headline)
                    ForEach(c.packages, id: \.nameEn) { p in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(p.name(l)).fontWeight(.semibold)
                            if !p.detail(l).isEmpty { Text(p.detail(l)).font(.caption).foregroundColor(.secondary) }
                            Text(Fmt.range(p.low, p.high, l)).fontWeight(.bold).foregroundColor(Theme.marigoldDeep)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.card))
                    }
                    Text("✅ " + t("questions")).font(.headline)
                    ForEach(Array(c.questions(l).enumerated()), id: \.offset) { i, q in
                        Button {
                            if checked.contains(i) { checked.remove(i) } else { checked.insert(i) }
                        } label: {
                            HStack(alignment: .top) {
                                Image(systemName: checked.contains(i) ? "checkmark.square.fill" : "square").foregroundColor(Theme.crimson)
                                Text(q).foregroundColor(.primary).multilineTextAlignment(.leading)
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    Text("💡 " + t("tips")).font(.headline)
                    ForEach(c.tips(l), id: \.self) { tip in Text("• " + tip).font(.subheadline) }
                }
                .padding(16)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.bg)
            .navigationTitle(c.emoji + " " + c.name(l))
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showAdd) { QuoteEditor(existing: nil, defaultCategory: c.id) }
        }
    }
}
