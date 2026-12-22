import SwiftUI

struct DetailView: View {
    @EnvironmentObject var store: AppStore
    let id: String

    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        Group {
            if let c = store.byId(id) {
                ScrollView {
                    VStack(spacing: 12) {
                        HeaderCard(item: c)
                        ChartCard(item: c)
                        BasketAddCard(item: c)
                        AlertCard(item: c)
                        SeasonCard(item: c)
                        CardBox {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(ne ? "भण्डारण र ताजापन सुझाव" : "Storage & freshness tip").font(.subheadline.weight(.semibold))
                                Text(c.tip(lang)).font(.body)
                            }
                        }
                    }
                    .padding(14)
                    .readableWidth()
                }
                .background(KPTheme.screenBg)
                .navigationTitle(c.name(lang))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItemGroup(placement: .navigationBarTrailing) {
                        Button { store.toggleFavorite(c.id) } label: {
                            Image(systemName: store.favorites.contains(c.id) ? "star.fill" : "star")
                                .foregroundColor(store.favorites.contains(c.id) ? KPTheme.gold : .secondary)
                        }
                        LanguageButton()
                    }
                }
            } else {
                Text(ne ? "भेटिएन" : "Not found")
            }
        }
    }
}

struct HeaderCard: View {
    @EnvironmentObject var store: AppStore
    let item: Commodity
    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                CategoryAvatar(item: item, size: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name(lang)).font(.title3.weight(.bold))
                    Text(ne ? item.nameEn : item.nameNe).font(.subheadline)
                    Text("\(item.category.emoji) \(item.category.label(lang)) · \(item.unit.label(lang))").font(.caption)
                }
                Spacer()
            }
            HStack {
                stat(ne ? "न्यूनतम" : "Min", PriceLogic.formatNpr(item.min, lang), big: false)
                Spacer()
                stat(ne ? "औसत थोक" : "Avg wholesale", PriceLogic.formatNpr(item.avg, lang), big: true)
                Spacer()
                stat(ne ? "अधिकतम" : "Max", PriceLogic.formatNpr(item.max, lang), big: false)
            }
            HStack(spacing: 8) {
                TrendBadge(pct: item.trendPct, lang: lang)
                SeasonBadge(item: item, lang: lang)
                Text((ne ? "खुद्रा अनुमान: " : "Est. retail: ") + PriceLogic.formatNpr(PriceLogic.retailPrice(item.avg, store.margin), lang))
                    .font(.caption)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(KPTheme.green.opacity(0.15))
        .cornerRadius(18)
    }

    private func stat(_ label: String, _ value: String, big: Bool) -> some View {
        VStack(spacing: 2) {
            Text(label).font(.caption)
            Text(value).font(big ? .title2.weight(.bold) : .headline).foregroundColor(KPTheme.green)
        }
    }
}

struct ChartCard: View {
    @EnvironmentObject var store: AppStore
    let item: Commodity
    @State private var longHistory: [(String, Double)]? = nil
    @State private var showLong = false

    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        let current = store.byId(item.id) ?? item
        let useLong = showLong && longHistory != nil
        let values = useLong ? longHistory!.map { $0.1 } : current.history
        let dates = useLong ? longHistory!.map { $0.0 } : current.historyDates
        CardBox {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(useLong ? (ne ? "३० दिनको मूल्य प्रवृत्ति" : "30-day price trend") : (ne ? "७ दिनको मूल्य प्रवृत्ति" : "7-day price trend"))
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                    if longHistory != nil {
                        ChipButton(title: ne ? "७ दिन" : "7 days", selected: !showLong) { showLong = false }
                        ChipButton(title: ne ? "३० दिन" : "30 days", selected: showLong) { showLong = true }
                    }
                }
                Sparkline(values: values, color: trendColor(current.trendPct) == .secondary ? KPTheme.green : trendColor(current.trendPct), lineWidth: 3, fill: true)
                    .frame(height: 140)
                if let f = dates.first, let l = dates.last {
                    HStack {
                        Text(ne ? PriceLogic.toNepaliDigits(f) : f)
                        Spacer()
                        Text(ne ? PriceLogic.toNepaliDigits(l) : l)
                    }.font(.caption).foregroundColor(.secondary)
                }
                if let lo = values.min(), let hi = values.max() {
                    HStack {
                        Text((ne ? "न्यून: " : "Low: ") + PriceLogic.formatNpr(lo, lang))
                        Spacer()
                        Text((ne ? "उच्च: " : "High: ") + PriceLogic.formatNpr(hi, lang))
                        Spacer()
                        Text((ne ? "परिवर्तन: " : "Change: ") + PriceLogic.formatPct(current.trendPct, lang))
                    }.font(.caption)
                }
            }
        }
        .task(id: item.id) {
            longHistory = await store.loadLongHistory(item)
        }
    }
}

struct BasketAddCard: View {
    @EnvironmentObject var store: AppStore
    let item: Commodity
    @State private var selected: Double = 1
    @State private var custom: String = ""

    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        let options: [(Double, String)] = {
            switch item.unit {
            case .kg: return [(0.25, ne ? "२५० ग्राम" : "250 g"), (0.5, ne ? "५०० ग्राम" : "500 g"), (1, ne ? "१ के.जी." : "1 kg"), (2, ne ? "२ के.जी." : "2 kg")]
            case .dozen: return [(0.5, ne ? "½ दर्जन" : "½ dozen"), (1, ne ? "१ दर्जन" : "1 dozen"), (2, ne ? "२ दर्जन" : "2 dozen")]
            case .piece: return [(1, ne ? "१ गोटा" : "1 pc"), (2, ne ? "२ गोटा" : "2 pc"), (3, ne ? "३ गोटा" : "3 pc")]
            }
        }()
        CardBox {
            VStack(alignment: .leading, spacing: 8) {
                Text(ne ? "बजार झोलामा थप्नुहोस्" : "Add to bazaar basket").font(.subheadline.weight(.semibold))
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(options, id: \.0) { o in
                            ChipButton(title: o.1, selected: custom.isEmpty && selected == o.0) { selected = o.0; custom = "" }
                        }
                    }
                }
                HStack {
                    TextField(item.unit == .kg ? (ne ? "अन्य (ग्राम)" : "Custom (grams)") : (ne ? "अन्य परिमाण" : "Custom quantity"), text: $custom)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                    Button(ne ? "थप्नुहोस्" : "Add") {
                        let cv = Double(PriceLogic.fromNepaliDigits(custom))
                        let qty: Double = (cv != nil && cv! > 0) ? (item.unit == .kg ? cv! / 1000 : cv!) : selected
                        store.addToBasket(item.id, qty)
                        custom = ""
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(KPTheme.green)
                }
                if let line = store.basket.first(where: { $0.itemId == item.id }) {
                    Text((ne ? "झोलामा: " : "In basket: ") + PriceLogic.formatQty(line, item.unit, lang) + " ≈ " +
                         PriceLogic.formatNpr(PriceLogic.lineCost(item, line.qty, store.priceMode, store.margin), lang))
                        .font(.caption).foregroundColor(KPTheme.green)
                }
            }
        }
    }
}

struct AlertCard: View {
    @EnvironmentObject var store: AppStore
    let item: Commodity
    @State private var below = ""
    @State private var above = ""

    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        let existing = store.alertFor(item.id)
        CardBox {
            VStack(alignment: .leading, spacing: 8) {
                Text(ne ? "मूल्य सूचना (अलर्ट)" : "Price alert").font(.subheadline.weight(.semibold))
                Text(ne ? "मूल्य तोकिएको सीमामा पुगेपछि मनपर्ने सूचीमा संकेत देखिन्छ।" : "Your watchlist highlights this item when the price reaches your limit.")
                    .font(.caption).foregroundColor(.secondary)
                HStack {
                    TextField(ne ? "यति वा कम (रु.)" : "At/below (Rs.)", text: $below)
                        .keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                    TextField(ne ? "यति वा बढी (रु.)" : "At/above (Rs.)", text: $above)
                        .keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                }
                HStack {
                    Button(ne ? "अलर्ट सुरक्षित" : "Save alert") {
                        store.setAlert(PriceAlert(itemId: item.id, below: Double(below), above: Double(above)))
                        if !store.favorites.contains(item.id) { store.toggleFavorite(item.id) }
                    }
                    .buttonStyle(.borderedProminent).tint(KPTheme.green)
                    if existing != nil {
                        Button(ne ? "हटाउनुहोस्" : "Remove") {
                            store.removeAlert(item.id); below = ""; above = ""
                        }.buttonStyle(.bordered)
                    }
                }
                if let e = existing, PriceLogic.alertTriggered(e, item) {
                    Text(ne ? "🔔 तपाईंको अलर्ट सीमा पूरा भयो!" : "🔔 Your alert threshold is reached!")
                        .font(.subheadline.weight(.bold)).foregroundColor(KPTheme.red)
                }
            }
        }
        .onAppear {
            if let e = existing {
                below = e.below.map { String(format: $0.truncatingRemainder(dividingBy: 1) == 0 ? "%.0f" : "%.2f", $0) } ?? ""
                above = e.above.map { String(format: $0.truncatingRemainder(dividingBy: 1) == 0 ? "%.0f" : "%.2f", $0) } ?? ""
            }
        }
    }
}

struct SeasonCard: View {
    let item: Commodity
    @EnvironmentObject var store: AppStore
    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        CardBox {
            VStack(alignment: .leading, spacing: 8) {
                Text(ne ? "मौसमी उपलब्धता (नेपाली महिना)" : "Seasonal availability (Nepali months)").font(.subheadline.weight(.semibold))
                MonthlyBars(item: item)
                Text(item.yearRound ? (ne ? "यो उपज वर्षभरि उपलब्ध हुन्छ।" : "This item is available all year round.")
                     : (ne ? "सिजन: " : "Season: ") + item.seasonMonths.map { PriceLogic.monthName($0, lang) }.joined(separator: ", "))
                    .font(.caption)
            }
        }
    }
}

struct MonthlyBars: View {
    let item: Commodity
    var body: some View {
        let present = item.monthlyAvg.compactMap { $0 }
        let maxV = max(present.max() ?? item.avg, 1)
        VStack(spacing: 3) {
            GeometryReader { geo in
                let gap = geo.size.width * 0.02
                let barW = (geo.size.width - gap * 11) / 12
                HStack(alignment: .bottom, spacing: gap) {
                    ForEach(0..<12, id: \.self) { i in
                        let v = i < item.monthlyAvg.count ? item.monthlyAvg[i] : nil
                        let inSeason = item.yearRound || item.seasonMonths.contains(i + 1)
                        let h: CGFloat = v != nil ? CGFloat(v! / maxV) * geo.size.height * 0.95 : geo.size.height * 0.08
                        RoundedRectangle(cornerRadius: 2)
                            .fill(v == nil ? Color.secondary.opacity(0.3) : (inSeason ? KPTheme.green : KPTheme.green.opacity(0.4)))
                            .frame(width: barW, height: max(h, 2))
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .bottom)
            }
            .frame(height: 70)
            HStack(spacing: 0) {
                ForEach(0..<12, id: \.self) { i in
                    Text(String(PriceLogic.nepaliMonthsNe[i].prefix(2)))
                        .font(.system(size: 9)).foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }
}
