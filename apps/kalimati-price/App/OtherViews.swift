import SwiftUI

struct WatchlistView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        let favs = store.items.filter { store.favorites.contains($0.id) }
        let triggered: [(PriceAlert, Commodity)] = store.alerts.compactMap { a in
            guard let c = store.byId(a.itemId), PriceLogic.alertTriggered(a, c) else { return nil }
            return (a, c)
        }
        let alertOnly = store.alerts.filter { !store.favorites.contains($0.itemId) }

        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(ne ? "मनपर्ने सूची र मूल्य सूचना" : "Watchlist & price alerts").font(.title3.weight(.bold))
                Text(ne ? "दैनिक किन्ने वस्तु (गोलभेंडा, आलु, प्याज, साग…) ★ थिचेर यहाँ राख्नुहोस् र ७ दिनको प्रवृत्ति हेर्नुहोस्।"
                     : "Pin the items you buy daily (tomato, potato, onion, greens…) with ★ and follow their 7-day trend.")
                    .font(.caption).foregroundColor(.secondary)

                if !triggered.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("🔔 " + (ne ? "अलर्ट पूरा भएका" : "Alerts triggered")).font(.subheadline.weight(.semibold))
                        ForEach(triggered, id: \.0.itemId) { pair in
                            Text("• \(pair.1.name(lang)): \(PriceLogic.formatNpr(pair.1.avg, lang)) (\(condition(pair.0, lang)))")
                                .font(.subheadline)
                        }
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(KPTheme.orange.opacity(0.18)).cornerRadius(16)
                }

                if favs.isEmpty {
                    CardBox { Text(ne ? "अहिले कुनै मनपर्ने वस्तु छैन। मूल्य बोर्डमा ★ थिच्नुहोस्।" : "No favourites yet. Tap ★ on the Price Board.") }
                }
                ForEach(favs) { c in
                    NavigationLink(value: c.id) { WatchCard(item: c) }.buttonStyle(.plain)
                }
                if !alertOnly.isEmpty {
                    Text(ne ? "अन्य अलर्ट" : "Other alerts").font(.headline)
                    ForEach(alertOnly) { a in
                        if let c = store.byId(a.itemId) {
                            NavigationLink(value: c.id) { WatchCard(item: c) }.buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(12)
            .readableWidth()
        }
        .background(KPTheme.screenBg)
    }
}

func condition(_ a: PriceAlert, _ lang: AppLanguage) -> String {
    var parts: [String] = []
    if let b = a.below { parts.append("≤ " + PriceLogic.formatNpr(b, lang)) }
    if let b = a.above { parts.append("≥ " + PriceLogic.formatNpr(b, lang)) }
    return parts.joined(separator: " / ")
}

struct WatchCard: View {
    @EnvironmentObject var store: AppStore
    let item: Commodity

    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        let alert = store.alertFor(item.id)
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                CategoryAvatar(item: item, size: 38)
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name(lang)).font(.subheadline.weight(.semibold)).foregroundColor(.primary)
                    HStack(spacing: 6) {
                        TrendBadge(pct: item.trendPct, lang: lang)
                        SeasonBadge(item: item, lang: lang)
                    }
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text(PriceLogic.formatNpr(PriceLogic.effectivePrice(item, store.priceMode, store.margin), lang))
                        .font(.headline.weight(.bold)).foregroundColor(KPTheme.green)
                    Text("/ " + item.unit.label(lang)).font(.caption).foregroundColor(.secondary)
                }
            }
            Sparkline(values: item.history, color: trendColor(item.trendPct) == .secondary ? KPTheme.green : trendColor(item.trendPct), lineWidth: 2.5, fill: true)
                .frame(height: 56)
            if let f = item.history.first, let l = item.history.last {
                HStack {
                    Text((ne ? "७ दिन अघि: " : "7 days ago: ") + PriceLogic.formatNpr(f, lang))
                    Spacer()
                    Text((ne ? "आज: " : "Today: ") + PriceLogic.formatNpr(l, lang))
                }.font(.caption).foregroundColor(.secondary)
            }
            if let a = alert {
                let hit = PriceLogic.alertTriggered(a, item)
                Text((hit ? "🔔 " : "🔕 ") + (ne ? "अलर्ट: " : "Alert: ") + condition(a, lang) + (hit ? (ne ? " — पूरा भयो" : " — reached") : ""))
                    .font(.caption.weight(hit ? .bold : .regular))
                    .foregroundColor(hit ? KPTheme.red : .secondary)
            }
        }
        .padding(12)
        .background(KPTheme.cardBg)
        .cornerRadius(16)
    }
}

struct SeasonView: View {
    @EnvironmentObject var store: AppStore
    @State private var month = 9

    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        let picks = PriceLogic.seasonalPicks(store.items, month: month)
        let yearRound = store.items.filter { $0.yearRound }.sorted { $0.avg < $1.avg }

        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(ne ? "मौसमी पात्रो र भण्डारण सुझाव" : "Seasonal calendar & storage tips").font(.title3.weight(.bold))
                Text(ne ? "महिना छान्नुहोस् — त्यो महिना सिजनमा आउने र प्रायः सस्तो हुने उपज हेर्नुहोस्।"
                     : "Pick a Nepali month to see what is in season and usually cheapest then.")
                    .font(.caption).foregroundColor(.secondary)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(1...12, id: \.self) { m in
                            ChipButton(title: PriceLogic.monthName(m, lang), selected: month == m) { month = m }
                                .accessibilityIdentifier("month_\(m)")
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(PriceLogic.monthName(month, lang) + " (" + PriceLogic.nepaliMonthsGreg[month - 1] + ")").font(.headline)
                    Text(ne ? "सिजनका \(PriceLogic.formatInt(picks.count, lang)) उपज, सस्तो पहिले (गत वर्षको मासिक औसतका आधारमा)"
                         : "\(picks.count) in-season items, cheapest first (based on last year's monthly averages)")
                        .font(.caption)
                }
                .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                .background(KPTheme.green.opacity(0.15)).cornerRadius(16)

                ForEach(picks) { c in
                    let mAvg: Double? = month - 1 < c.monthlyAvg.count ? c.monthlyAvg[month - 1] : nil
                    NavigationLink(value: c.id) {
                        seasonRow(c, price: mAvg ?? c.avg, note: mAvg != nil ? (ne ? "मासिक औसत" : "month avg") : (ne ? "हालको" : "current"), lang: lang, size: 38)
                    }.buttonStyle(.plain)
                }

                Text(ne ? "बाह्रैमास पाइने उपज" : "Available year-round").font(.headline).padding(.top, 6)
                ForEach(Array(yearRound.prefix(12))) { c in
                    NavigationLink(value: c.id) {
                        seasonRow(c, price: c.avg, note: "/ " + c.unit.label(lang), lang: lang, size: 34)
                    }.buttonStyle(.plain)
                }
            }
            .padding(12)
            .readableWidth()
        }
        .background(KPTheme.screenBg)
    }

    private func seasonRow(_ c: Commodity, price: Double, note: String, lang: AppLanguage, size: CGFloat) -> some View {
        HStack(spacing: 10) {
            CategoryAvatar(item: c, size: size)
            VStack(alignment: .leading, spacing: 2) {
                Text(c.name(lang)).font(.subheadline.weight(.semibold)).foregroundColor(.primary)
                Text("💡 " + c.tip(lang)).font(.caption).foregroundColor(.secondary).lineLimit(2)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text(PriceLogic.formatNpr(price, lang)).font(.subheadline.weight(.bold)).foregroundColor(KPTheme.green)
                Text(note).font(.caption2).foregroundColor(.secondary)
            }
        }
        .padding(12)
        .background(KPTheme.cardBg)
        .cornerRadius(14)
    }
}

struct InfoView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(ne ? "जानकारी" : "About").font(.title3.weight(.bold))
                VStack(alignment: .leading, spacing: 4) {
                    Text(ne ? "गैर-आबद्धता सूचना" : "Non-affiliation disclaimer").font(.subheadline.weight(.bold))
                    Text(ne ? "कालीमाटी तरकारी मूल्य Sidhakura Media Network Pvt. Ltd. द्वारा प्रकाशित स्वतन्त्र उपभोक्ता मूल्य सन्दर्भ एप हो। यो सरकारी एप होइन र कालीमाटी फलफूल तथा तरकारी बजार विकास समिति वा नेपाल सरकारसँग आबद्ध, समर्थित वा प्रतिनिधित्व गर्ने होइन। सन्दर्भ मूल्य समितिले सार्वजनिक गरेको दैनिक थोक मूल्य (kalimatimarket.gov.np) बाट लिइएको हो।"
                         : "Kalimati Tarkari Price is an independent consumer price reference app published by Sidhakura Media Network Pvt. Ltd. It is not a government app and is not affiliated with, endorsed by, or representing the Kalimati Fruits and Vegetable Market Development Board or the Government of Nepal. Reference data comes from the Board's publicly published daily wholesale prices (kalimatimarket.gov.np).")
                        .font(.subheadline)
                }
                .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                .background(KPTheme.orange.opacity(0.18)).cornerRadius(16)

                CardBox {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(ne ? "एप कसरी काम गर्छ" : "How the app works").font(.subheadline.weight(.semibold))
                        let lines = ne ? [
                            "• ११५+ कालीमाटी उपजको आधार मूल्य एपभित्रै छ — इन्टरनेट नभए पनि चल्छ।",
                            "• इन्टरनेट हुँदा ⟳ थिचेर वा एप खोल्दा नवीनतम दैनिक मूल्य ल्याइन्छ; असफल भए पुरानै मूल्य देखिन्छ।",
                            "• थोक मूल्य कालीमाटी बजारको हो; खुद्रा अनुमान तपाईंले छानेको मार्जिन (पूर्वनिर्धारित २०%) थपेर निकालिन्छ।",
                            "• मनपर्ने, झोला, सुरक्षित सूची र अलर्ट तपाईंको फोनमै सुरक्षित रहन्छ।"
                        ] : [
                            "• Baseline prices for 115+ Kalimati commodities are bundled — works without internet.",
                            "• When online, the latest daily prices are fetched on launch or with ⟳; if that fails, the saved prices stay.",
                            "• Wholesale prices are Kalimati market prices; the retail estimate adds your chosen margin (default 20%).",
                            "• Favourites, basket, saved lists and alerts stay on your phone."
                        ]
                        ForEach(lines, id: \.self) { Text($0).font(.subheadline) }
                    }
                }

                CardBox {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(ne ? "भाषा" : "Language").font(.subheadline.weight(.semibold))
                        HStack {
                            Text(ne ? "हाल: नेपाली" : "Current: English")
                            Spacer()
                            Button(ne ? "Switch to English" : "नेपालीमा बदल्नुहोस्") { store.toggleLanguage() }.buttonStyle(.bordered)
                        }
                        Text(ne ? "खुद्रा मार्जिन" : "Retail margin").font(.subheadline.weight(.semibold))
                        HStack {
                            ForEach([15, 20, 25], id: \.self) { m in
                                ChipButton(title: PriceLogic.formatInt(m, lang) + "%", selected: store.margin == m) { store.updateMargin(m) }
                            }
                        }
                    }
                }

                CardBox {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(ne ? "सम्पर्क" : "Contact").font(.subheadline.weight(.semibold))
                        Text("Sidhakura Media Network Pvt. Ltd.")
                        Text("sidhakura.apps@gmail.com · https://sidhakura.com").font(.caption)
                        if let url = URL(string: "https://acharyarjun.github.io/kalimati-price/privacy-policy/") {
                            Link((ne ? "गोपनीयता नीति" : "Privacy policy"), destination: url).font(.caption)
                        }
                        Text((ne ? "संस्करण " : "Version ") + (ne ? "१.०.०" : "1.0.0")).font(.caption)
                    }
                }
            }
            .padding(12)
            .readableWidth()
        }
        .background(KPTheme.screenBg)
    }
}
