import SwiftUI

struct ToolsView: View {
    @EnvironmentObject var store: AppStore
    @State private var tab = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("", selection: $tab) {
                    Text(store.t("🧮 क्यालकुलेटर", "🧮 Calculator")).tag(0)
                    Text(store.t("📅 पात्रो", "📅 Calendar")).tag(1)
                    Text(store.t("🌿 झोलमल", "🌿 Jholmol")).tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 12).padding(.vertical, 8)
                Group {
                    if tab == 0 { CalculatorView() }
                    else if tab == 1 { CalendarView() }
                    else { RemediesView() }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(store.t("औजार", "Tools"))
        }
    }
}

struct CalculatorView: View {
    @EnvironmentObject var store: AppStore
    @State private var mode = 0
    @State private var area = "1"
    @State private var unitId = "ropani"
    @State private var waterRate = "25"
    @State private var tanks = "1"
    @State private var tankSize = "16"
    @State private var dose = "2"
    @State private var doseUnit = "g"
    @State private var jholTotal = "16"
    @State private var jholParts = "3"

    private var units: [LandUnit] { store.guides?.units ?? [] }
    private var unit: LandUnit { units.first { $0.id == unitId } ?? LandUnit(id: "ropani", ne: "रोपनी", en: "Ropani", m2: 508.72) }
    private var tankL: Double { let v = parseNum(tankSize); return v > 0 ? v : 16 }

    var body: some View {
        Form {
            Section {
                Picker("", selection: $mode) {
                    Text(store.t("जग्गाको क्षेत्रफल", "Land area")).tag(0)
                    Text(store.t("स्प्रे ट्यांकी", "Sprayer tank")).tag(1)
                    Text(store.t("झोलमल घोल", "Jholmol mix")).tag(2)
                }.pickerStyle(.segmented)
            }
            if mode == 0 {
                Section(store.t("क्षेत्रफल", "Area")) {
                    TextField(store.t("क्षेत्रफल", "Area"), text: $area).keyboardType(.decimalPad)
                    ChipFlow(items: units.map { ChipItem(id: $0.id, label: store.lang == .ne ? $0.ne : $0.en) }, selected: [unitId]) { unitId = $0 }
                    TextField(store.t("प्रति रोपनी पानी (लिटर)", "Water per ropani (litres)"), text: $waterRate).keyboardType(.decimalPad)
                    Text(store.t("सामान्य: खेतबाली ~२५ लि/रोपनी (≈५०० लि/हे.)", "Typical: field crops ~25 L/ropani (≈500 L/ha)")).font(.caption).foregroundColor(.secondary)
                }
            }
            if mode == 1 {
                Section(store.t("ट्यांकी", "Tank")) {
                    TextField(store.t("ट्यांकी संख्या", "Number of tanks"), text: $tanks).keyboardType(.decimalPad)
                    TextField(store.t("ट्यांकी साइज (लि.)", "Tank size (L)"), text: $tankSize).keyboardType(.decimalPad)
                }
            }
            if mode != 2 {
                Section(store.t("विषादी मात्रा", "Product dose")) {
                    HStack {
                        TextField(store.t("मात्रा प्रति लिटर", "Dose per litre"), text: $dose).keyboardType(.decimalPad)
                        Picker("", selection: $doseUnit) {
                            Text(store.t("ग्राम", "g")).tag("g")
                            Text(store.t("मिलि", "ml")).tag("ml")
                        }.pickerStyle(.segmented).frame(width: 130)
                    }
                }
                Section(store.t("नतिजा", "Result")) {
                    let d = parseNum(dose)
                    let water: Double = mode == 0
                        ? SprayCalculator.fromArea(area: parseNum(area), unit: unit, waterPerRopani: parseNum(waterRate), dosePerLitre: d, tankL: tankL).water
                        : SprayCalculator.fromTanks(tanks: parseNum(tanks), tankL: tankL, dosePerLitre: d).water
                    let tankCount = water / tankL
                    let product = water * max(0, d)
                    let uNe = doseUnit == "ml" ? "मिलि" : "ग्राम"
                    if mode == 0 {
                        Text(store.t("क्षेत्रफल: \(fmt(parseNum(area) * unit.m2)) वर्ग मिटर", "Area: \(fmt(parseNum(area) * unit.m2)) m²"))
                    }
                    Text(store.t("चाहिने पानी: \(fmt(water)) लिटर", "Water needed: \(fmt(water)) litres")).bold()
                    Text(store.t("≈ \(fmt(tankCount)) ट्यांकी", "≈ \(fmt(tankCount)) tanks"))
                    Text(store.t("चाहिने विषादी: \(fmt(product)) \(uNe)", "Product needed: \(fmt(product)) \(doseUnit)"))
                        .font(.title3).bold().foregroundColor(CDTheme.green)
                    Text(store.t("प्रति ट्यांकी (\(fmt(tankL)) लि.): \(fmt(tankL * d)) \(uNe)", "Per tank (\(fmt(tankL)) L): \(fmt(tankL * d)) \(doseUnit)"))
                }
            } else {
                Section(store.t("झोलमल घोल", "Jholmol mix")) {
                    TextField(store.t("जम्मा घोल (लिटर)", "Total mix (litres)"), text: $jholTotal).keyboardType(.decimalPad)
                    TextField(store.t("पानीको भाग (१:x)", "Water parts (1:x)"), text: $jholParts).keyboardType(.decimalPad)
                }
                Section(store.t("नतिजा", "Result")) {
                    let r = SprayCalculator.jholmol(total: parseNum(jholTotal), waterParts: parseNum(jholParts))
                    Text(store.t("झोलमल: \(fmt(r.jholmol)) लिटर", "Jholmol: \(fmt(r.jholmol)) litres")).font(.title3).bold().foregroundColor(CDTheme.green)
                    Text(store.t("पानी: \(fmt(r.water)) लिटर", "Water: \(fmt(r.water)) litres")).font(.title3)
                    Text(store.t("साँझमा छर्कनुहोस्; पहिले सानो भागमा परीक्षण गर्नुहोस्।", "Spray in the evening; test on a small patch first.")).font(.caption)
                }
            }
            if let g = store.guides {
                Section(store.t("🦺 सुरक्षा नियम", "🦺 Safety rules")) {
                    BulletList(items: Array((store.lang == .ne ? g.ppeNe : g.ppeEn).prefix(5)))
                }
            }
        }
        .scrollContentBackground(.hidden)
    }
}

struct CalendarView: View {
    @EnvironmentObject var store: AppStore
    @State private var crop = "paddy"
    @State private var zone = "terai"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                ChipFlow(items: store.crops.filter { $0.id != "general" }.map { ChipItem(id: $0.id, label: ($0.emoji ?? "") + " " + $0.name(store.lang)) },
                         selected: [crop]) { crop = $0 }
                Picker("", selection: $zone) {
                    Text(store.t("तराई", "Terai")).tag("terai")
                    Text(store.t("पहाड", "Hills")).tag("hills")
                }.pickerStyle(.segmented)
                let entries = store.calendar.filter { $0.crop == crop && $0.zone == zone }
                if entries.isEmpty { Text(store.t("यो क्षेत्रका लागि यो बाली सिफारिस गरिँदैन।", "This crop is not typical for this zone.")) }
                ForEach(Array(entries.enumerated()), id: \.offset) { _, e in
                    HStack(alignment: .top, spacing: 12) {
                        Text(store.lang == .ne ? e.monthsNe : e.monthsEn).fontWeight(.bold).foregroundColor(CDTheme.green)
                            .frame(minWidth: 90, alignment: .leading)
                        Text(store.lang == .ne ? e.activityNe : e.activityEn).font(.subheadline)
                        Spacer(minLength: 0)
                    }
                    .padding(12)
                    .background(CDTheme.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                CardBox(title: store.t("🗓️ नेपाली महिना", "🗓️ Nepali months")) {
                    ForEach(store.months, id: \.ne) { m in
                        Text("\(m.ne) / \(m.en) — \(m.approx ?? "")").font(.caption)
                    }
                }
            }
            .padding(12)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
    }
}

struct RemediesView: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                ForEach(store.guides?.remedies ?? []) { r in
                    CardBox(title: "🌿 " + (store.lang == .ne ? r.nameNe : r.nameEn)) {
                        BulletList(items: store.lang == .ne ? r.stepsNe : r.stepsEn, numbered: true)
                        Text(store.t("प्रयोग: ", "Use: ") + (store.lang == .ne ? r.useNe : r.useEn)).font(.caption).fontWeight(.semibold)
                    }
                }
            }
            .padding(12)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
    }
}
