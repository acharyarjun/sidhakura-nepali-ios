import SwiftUI

struct BasketView: View {
    @EnvironmentObject var store: AppStore
    @State private var showSave = false
    @State private var listName = ""
    @State private var showShare = false

    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        let lines: [(BasketLine, Commodity)] = store.basket.compactMap { l in store.byId(l.itemId).map { (l, $0) } }
        let total = PriceLogic.basketTotal(store.basket, store.itemMap, store.priceMode, store.margin)
        let wholesale = PriceLogic.basketTotal(store.basket, store.itemMap, .wholesale, store.margin)
        let retail = PriceLogic.basketTotal(store.basket, store.itemMap, .retail, store.margin)

        ScrollView {
            VStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(ne ? "स्मार्ट बजार झोला" : "Smart Bazaar Basket").font(.headline)
                    Text((ne ? "अनुमानित जम्मा बिल" : "Estimated total bill") + " · " +
                         (store.priceMode == .retail ? (ne ? "खुद्रा +" : "retail +") + PriceLogic.formatInt(store.margin, lang) + "%" : (ne ? "थोक मूल्यमा" : "at wholesale")))
                        .font(.caption)
                    Text(PriceLogic.formatNpr(total, lang)).font(.system(size: 34, weight: .bold)).foregroundColor(KPTheme.green)
                    Text((ne ? "थोक: " : "Wholesale: ") + PriceLogic.formatNpr(wholesale, lang) + "   ·   " +
                         (ne ? "खुद्रा अनुमान: " : "Est. retail: ") + PriceLogic.formatNpr(retail, lang)).font(.caption)
                    Picker("", selection: Binding(get: { store.priceMode }, set: { store.priceMode = $0 })) {
                        Text(ne ? "थोक" : "Wholesale").tag(PriceMode.wholesale)
                        Text(ne ? "खुद्रा" : "Retail").tag(PriceMode.retail)
                    }.pickerStyle(.segmented)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(KPTheme.green.opacity(0.15))
                .cornerRadius(18)

                if lines.isEmpty {
                    CardBox {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("🧺 " + (ne ? "झोला खाली छ" : "Your basket is empty")).font(.subheadline.weight(.semibold))
                            Text(ne ? "मूल्य बोर्डमा कुनै पनि उपजको 🛒 बटन थिचेर झोलामा राख्नुहोस्, अनि बजार जानुअघि अनुमानित बिल हेर्नुहोस्।"
                                 : "Tap the 🛒 button on any item in the Price Board to add it, then see your estimated bill before going to the bazaar.")
                        }
                    }
                }

                ForEach(lines, id: \.0.itemId) { pair in
                    BasketRow(line: pair.0, item: pair.1)
                }

                if !lines.isEmpty {
                    HStack(spacing: 8) {
                        Button(ne ? "सूची सुरक्षित" : "Save list") { showSave = true }
                            .buttonStyle(.borderedProminent).tint(KPTheme.green)
                        Button { showShare = true } label: { Label(ne ? "सेयर" : "Share", systemImage: "square.and.arrow.up") }
                            .buttonStyle(.bordered)
                        Spacer()
                        Button(ne ? "खाली" : "Clear") { store.clearBasket() }
                    }
                }

                if !store.savedLists.isEmpty {
                    Text(ne ? "सुरक्षित सूचीहरू" : "Saved lists").font(.headline).frame(maxWidth: .infinity, alignment: .leading).padding(.top, 6)
                    ForEach(store.savedLists) { sl in
                        CardBox {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(sl.name).font(.subheadline.weight(.semibold))
                                    Text(PriceLogic.formatInt(sl.lines.count, lang) + (ne ? " वस्तु · ≈ " : " items · ≈ ") +
                                         PriceLogic.formatNpr(PriceLogic.basketTotal(sl.lines, store.itemMap, store.priceMode, store.margin), lang))
                                        .font(.caption).foregroundColor(.secondary)
                                }
                                Spacer()
                                Button(ne ? "लोड" : "Load") { store.loadSavedList(sl) }.buttonStyle(.borderless)
                                Button { store.deleteSavedList(sl.name) } label: { Image(systemName: "trash") }
                                    .buttonStyle(.borderless).foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .padding(12)
            .readableWidth()
        }
        .background(KPTheme.screenBg)
        .alert(ne ? "सूचीको नाम" : "List name", isPresented: $showSave) {
            TextField(ne ? "जस्तै: साप्ताहिक तरकारी" : "e.g. Weekly vegetables", text: $listName)
            Button(ne ? "सुरक्षित" : "Save") {
                store.saveCurrentList(listName.isEmpty ? (ne ? "मेरो सूची" : "My list") : listName)
                listName = ""
            }
            Button(ne ? "रद्द" : "Cancel", role: .cancel) { }
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: [shareText(lines: lines, total: total)])
        }
    }

    private func shareText(lines: [(BasketLine, Commodity)], total: Double) -> String {
        let lang = store.language
        let ne = lang == .ne
        var s = ne ? "🧺 मेरो बजार झोला (कालीमाटी तरकारी मूल्य)\n" : "🧺 My bazaar basket (Kalimati Tarkari Price)\n"
        for (l, c) in lines {
            s += "• \(c.name(lang)) — \(PriceLogic.formatQty(l, c.unit, lang)) ≈ \(PriceLogic.formatNpr(PriceLogic.lineCost(c, l.qty, store.priceMode, store.margin), lang))\n"
        }
        s += (ne ? "जम्मा: " : "Total: ") + PriceLogic.formatNpr(total, lang)
        return s
    }
}

struct BasketRow: View {
    @EnvironmentObject var store: AppStore
    let line: BasketLine
    let item: Commodity

    var body: some View {
        let lang = store.language
        let step: Double = item.unit == .kg ? 0.25 : (item.unit == .dozen ? 0.5 : 1)
        HStack(spacing: 10) {
            CategoryAvatar(item: item, size: 38)
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name(lang)).font(.subheadline.weight(.semibold))
                Text(PriceLogic.formatNpr(PriceLogic.effectivePrice(item, store.priceMode, store.margin), lang) + " / " + item.unit.label(lang))
                    .font(.caption).foregroundColor(.secondary)
                HStack(spacing: 10) {
                    Button { store.setBasketQty(item.id, ((line.qty - step) * 1000).rounded() / 1000) } label: {
                        Image(systemName: "minus.circle.fill").font(.title3)
                    }.buttonStyle(.borderless)
                    Text(PriceLogic.formatQty(line, item.unit, lang)).font(.subheadline.weight(.semibold))
                    Button { store.setBasketQty(item.id, ((line.qty + step) * 1000).rounded() / 1000) } label: {
                        Image(systemName: "plus.circle.fill").font(.title3)
                    }.buttonStyle(.borderless)
                }
                .foregroundColor(KPTheme.green)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                Text(PriceLogic.formatNpr(PriceLogic.lineCost(item, line.qty, store.priceMode, store.margin), lang))
                    .font(.headline.weight(.bold))
                Button { store.setBasketQty(item.id, 0) } label: { Image(systemName: "trash") }
                    .buttonStyle(.borderless).foregroundColor(.secondary)
            }
        }
        .padding(10)
        .background(KPTheme.cardBg)
        .cornerRadius(16)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) { }
}
