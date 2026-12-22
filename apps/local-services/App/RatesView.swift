import SwiftUI

struct RatesView: View {
    @EnvironmentObject var store: AppStore
    @Binding var tab: Int
    @State private var query = ""
    @State private var category: String? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(store.t("🔧 नेपाल घर सेवा दर कार्ड", "🔧 Nepal Home Services Rate Card")).font(.title3).fontWeight(.bold)
                        Text(store.t("\(Npr.digits(String(store.rates.count), store.lang)) मानक काम • \(Npr.digits("10", store.lang)) सेवा • \(Npr.digits("8", store.lang)) शहर • १००% अफलाइन",
                                     "\(store.rates.count) standard jobs • \(store.categories.count) services • \(store.cities.count) cities • 100% offline"))
                            .font(.subheadline)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(LSTheme.blue.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    HStack {
                        Text(store.t("शहर अनुसार दर", "Rates for your city")).font(.subheadline).fontWeight(.semibold)
                        Spacer()
                        CityMenu()
                    }

                    HStack {
                        Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                        TextField(store.t("धारा, फ्यान, एसी ग्यास, ट्याङ्की…", "Tap, fan, AC gas, tank…"), text: $query)
                            .autocorrectionDisabled(true)
                        if !query.isEmpty {
                            Button(action: { query = "" }) { Image(systemName: "xmark.circle.fill").foregroundColor(.secondary) }
                        }
                    }
                    .padding(10)
                    .background(LSTheme.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    CategoryChips(selected: $category)

                    if let c = category, let cat = store.category(c) {
                        CardBox(title: store.t("कल गर्नुअघि: ", "Before you call: ") + cat.name(store.lang), tint: LSTheme.green) {
                            BulletList(items: cat.before(store.lang))
                            Text("⚠️ " + cat.safety(store.lang)).font(.caption)
                        }
                    }

                    let results = store.search(query, category: category)
                    Text(store.t("\(Npr.digits(String(results.count), store.lang)) दर कार्ड", "\(results.count) rate cards"))
                        .font(.subheadline).fontWeight(.semibold)

                    LazyVStack(spacing: 8) {
                        ForEach(results) { r in
                            NavigationLink(value: r.id) {
                                RateRowView(rate: r)
                                    .padding(12)
                                    .background(LSTheme.cardBg)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("rate_row_" + r.id)
                        }
                    }

                    Text(store.t("दरहरू काठमाडौं बजार सन्दर्भमा आधारित अनुमानित दायरा हुन्; शहर अनुसार समायोजन गरिएको छ। पार्टपुर्जा प्रायः छुट्टै लाग्छ। काम सुरु गर्नुअघि मूल्य तय गर्नुहोस्।",
                                 "Rates are indicative ranges based on Kathmandu market references, adjusted per city. Parts are usually extra. Agree the price before work starts."))
                        .font(.caption).foregroundColor(.secondary).padding(.top, 6)
                }
                .padding(14)
                .modifier(ReadableWidth())
            }
            .background(LSTheme.groupedBg)
            .navigationTitle(store.t("स्थानीय सेवा", "Local Services"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(store.lang == .ne ? "EN" : "नेपाली") { store.toggleLang() }
                        .fontWeight(.bold)
                        .accessibilityIdentifier("lang_toggle")
                }
            }
            .navigationDestination(for: String.self) { id in
                if let r = store.rate(id) { RateDetailView(rate: r, tab: $tab) }
            }
        }
    }
}

struct RateDetailView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let rate: RateCard
    @Binding var tab: Int

    var body: some View {
        let cat = store.category(rate.category)
        let (lo, hi) = RateMath.cityRange(rate, store.city)
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Text(cat?.emoji ?? "🔧").font(.system(size: 42))
                    VStack(alignment: .leading) {
                        Text(rate.name(store.lang)).font(.title2).fontWeight(.bold)
                        Text(rate.unit(store.lang)).font(.subheadline).foregroundColor(.secondary)
                    }
                }
                CardBox(title: store.t("अनुमानित ज्याला (", "Estimated labour (") + store.city.name(store.lang) + ")") {
                    Text(Npr.range(lo, hi, store.lang)).font(.title).fontWeight(.bold).foregroundColor(LSTheme.blue)
                    Text(store.t("एकाइ: ", "Unit: ") + rate.unit(store.lang) + "   •   " + store.t("समय: ", "Time: ") + rate.time(store.lang)).font(.subheadline)
                    if let c = cat, !rate.isVisit {
                        let (ilo, ihi) = RateMath.inspectionRange(c, store.city)
                        if ihi > 0 {
                            Text(store.t("निरीक्षण/भिजिट शुल्क: ", "Inspection / visit fee: ") + Npr.range(ilo, ihi, store.lang)).font(.subheadline)
                        }
                    }
                    if rate.partsAllowance > 0 {
                        Text(store.t("पार्टपुर्जा भत्ता (अनुमान): करिब ", "Typical parts allowance: about ") + Npr.amount(rate.partsAllowance, store.lang) + store.t(" प्रति एकाइ", " per unit")).font(.subheadline)
                    }
                    CityMenu()
                }
                CardBox(title: store.t("शहर अनुसार दर तुलना", "Compare rates across cities")) {
                    ForEach(store.cities) { c in
                        let (a, b) = RateMath.cityRange(rate, c)
                        let sel = c.id == store.cityId
                        HStack {
                            Text(c.name(store.lang)).fontWeight(sel ? .bold : .regular)
                            Spacer()
                            Text(Npr.range(a, b, store.lang)).fontWeight(sel ? .bold : .regular).foregroundColor(sel ? LSTheme.blue : .primary)
                        }
                        .font(.subheadline)
                    }
                }
                if let c = cat {
                    CardBox(title: store.t("✅ कल गर्नुअघि जाँच सूची", "✅ Before you call checklist"), tint: LSTheme.green) {
                        BulletList(items: c.before(store.lang), numbered: true)
                    }
                    CardBox(title: store.t("🧰 पार्टपुर्जा / सामग्री सूची", "🧰 Parts & materials checklist")) {
                        BulletList(items: c.parts(store.lang))
                    }
                    CardBox(title: store.t("⚠️ सुरक्षा र मूल्य सुझाव", "⚠️ Safety & price tip"), tint: LSTheme.orange) {
                        Text(c.safety(store.lang)).font(.subheadline)
                        Text(store.t("काम सुरुअघि ज्याला, पार्टपुर्जा र वारेन्टीबारे स्पष्ट सोध्नुहोस् र बिल माग्नुहोस्।", "Before work starts, confirm labour, parts and warranty clearly, and ask for a bill.")).font(.caption)
                    }
                }
                Button(action: {
                    store.addToCart(rate.id)
                    tab = 1
                    dismiss()
                }) {
                    Label(store.t("अनुमान / कोट बिल्डरमा थप्नुहोस्", "Add to estimate / quote builder"), systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("add_to_estimate")
            }
            .padding(14)
            .modifier(ReadableWidth())
        }
        .background(LSTheme.groupedBg)
        .navigationTitle(cat?.name(store.lang) ?? "")
        .navigationBarTitleDisplayMode(.inline)
    }
}
