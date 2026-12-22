import SwiftUI

struct BoardView: View {
    @EnvironmentObject var store: AppStore
    @State private var query = ""
    @State private var category: PriceCategory? = nil
    @State private var sort: SortMode = .`default`

    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        let list = PriceLogic.filterAndSort(store.items, query: query, category: category, sort: sort, mode: store.priceMode, margin: store.margin, lang: lang)
        ScrollView {
            LazyVStack(spacing: 10) {
                StatusCard()
                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField(ne ? "खोज्नुहोस्: गोलभेंडा, आलु, tomato…" : "Search: tomato, आलु, onion…", text: $query)
                        .autocorrectionDisabled(true)
                        .accessibilityIdentifier("search_field")
                    if !query.isEmpty {
                        Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundColor(.secondary) }
                    }
                }
                .padding(10)
                .background(KPTheme.cardBg)
                .cornerRadius(12)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ChipButton(title: (ne ? "सबै" : "All") + " (\(PriceLogic.formatInt(store.items.count, lang)))", selected: category == nil) { category = nil }
                        ForEach(PriceCategory.allCases, id: \.self) { c in
                            let count = store.items.filter { $0.category == c }.count
                            ChipButton(title: "\(c.emoji) \(c.label(lang)) (\(PriceLogic.formatInt(count, lang)))", selected: category == c) {
                                category = category == c ? nil : c
                            }
                        }
                    }
                }

                Picker("", selection: Binding(get: { store.priceMode }, set: { store.priceMode = $0 })) {
                    Text(ne ? "थोक मूल्य" : "Wholesale").tag(PriceMode.wholesale)
                    Text((ne ? "खुद्रा अनुमान +" : "Est. retail +") + PriceLogic.formatInt(store.margin, lang) + "%").tag(PriceMode.retail)
                }
                .pickerStyle(.segmented)

                if store.priceMode == .retail {
                    VStack(alignment: .leading, spacing: 2) {
                        Text((ne ? "खुद्रा मार्जिन: " : "Retail margin: ") + PriceLogic.formatInt(store.margin, lang) + "%")
                            .font(.caption)
                        Slider(value: Binding(get: { Double(store.margin) }, set: { store.updateMargin(Int($0.rounded())) }), in: 10...40, step: 1)
                    }
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        Text(ne ? "क्रम:" : "Sort:").font(.caption.weight(.semibold))
                        let sorts: [(SortMode, String)] = [
                            (.`default`, ne ? "बोर्ड क्रम" : "Board order"),
                            (.priceLow, ne ? "सस्तो पहिले" : "Price: low"),
                            (.priceHigh, ne ? "महँगो पहिले" : "Price: high"),
                            (.gainers, ne ? "▲ धेरै बढेको" : "▲ Biggest rise"),
                            (.drops, ne ? "▼ धेरै घटेको" : "▼ Biggest drop"),
                            (.name, ne ? "नाम" : "Name")
                        ]
                        ForEach(sorts, id: \.0) { s in
                            ChipButton(title: s.1, selected: sort == s.0) { sort = s.0 }
                        }
                    }
                }

                if list.isEmpty {
                    Text(ne ? "कुनै उपज भेटिएन" : "No commodities found").foregroundColor(.secondary).padding(30)
                }

                ForEach(list) { item in
                    NavigationLink(value: item.id) {
                        CommodityRow(item: item)
                            .padding(.horizontal, 10)
                            .background(KPTheme.cardBg)
                            .cornerRadius(16)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("row_\(item.id)")
                }

                Text(ne ? "स्रोत: कालीमाटी फलफूल तथा तरकारी बजार विकास समिति। मूल्य थोक बजारको हो; खुद्रा मूल्य फरक हुन सक्छ।"
                     : "Source: Kalimati Fruits and Vegetable Market Development Board. Prices are wholesale; retail prices may differ.")
                    .font(.caption).foregroundColor(.secondary).padding(8)
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .readableWidth()
        }
        .background(KPTheme.screenBg)
        .refreshable { await store.refresh() }
    }
}

struct StatusCard: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        let statusText: String = {
            switch store.status {
            case .loading: return ne ? "ताजा मूल्य ल्याउँदै…" : "Fetching latest prices…"
            case .live: return ne ? "● प्रत्यक्ष अपडेट" : "● Live update"
            case .cached: return ne ? "अफलाइन — पछिल्लो सुरक्षित अपडेट" : "Offline — last saved update"
            case .offline: return ne ? "अफलाइन — बन्डल गरिएको आधार मूल्य" : "Offline — bundled baseline prices"
            case .idle: return ne ? "अफलाइन आधार मूल्य" : "Offline baseline"
            }
        }()
        let dateLabel = (ne && store.priceDate == store.baseline.priceDate) ? "\(store.baseline.priceDateBs) (\(store.priceDate))" : store.priceDate
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(ne ? "कालीमाटी दैनिक थोक मूल्य" : "Kalimati Daily Wholesale Prices").font(.headline)
                Text((ne ? "मिति: " : "Date: ") + (ne ? PriceLogic.toNepaliDigits(dateLabel) : dateLabel) + "  ·  " + statusText)
                    .font(.caption)
            }
            Spacer()
            if store.status == .loading {
                ProgressView()
            } else {
                Button { Task { await store.refresh() } } label: {
                    Image(systemName: "arrow.clockwise").font(.title3)
                }
                .accessibilityIdentifier("refresh_button")
            }
        }
        .padding(14)
        .background(KPTheme.green.opacity(0.15))
        .cornerRadius(16)
    }
}
