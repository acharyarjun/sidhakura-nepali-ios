import SwiftUI

struct EstimateView: View {
    @EnvironmentObject var store: AppStore
    @State private var partsText = ""
    @State private var partsEdited = false
    @State private var urgent = false
    @State private var whereText = ""
    @State private var problem = ""
    @State private var showPicker = false
    @State private var share: ShareItem? = nil

    private var lines: [(RateCard, Int)] { store.cartLines }
    private var autoParts: Int { Estimator.defaultParts(lines) }
    private var parts: Int { partsEdited ? (Int(partsText) ?? 0) : autoParts }
    private var estimate: Estimate {
        Estimator.estimate(categories: store.categories, city: store.city, lines: lines, parts: parts, urgent: urgent)
    }

    private func requestText() -> String {
        let e = estimate
        var s = ""
        let names = lines.map { $0.0.name(store.lang) }.joined(separator: ", ")
        if store.lang == .ne {
            s += "नमस्ते, मलाई सेवा चाहियो।\n"
            s += "कहाँ: " + (whereText.isEmpty ? store.city.ne : whereText) + "\n"
            s += "के समस्या: " + (problem.isEmpty ? names : problem) + "\n"
            if !lines.isEmpty {
                s += "काम:\n"
                for (c, q) in lines { s += "• " + c.nameNe + " × " + Npr.toNepaliDigits(String(q)) + "\n" }
            }
            s += "अनुमानित बजेट: " + Npr.range(e.totalMin, e.totalMax, .ne) + "\n"
        } else {
            s += "Hello, I need a service.\n"
            s += "Where: " + (whereText.isEmpty ? store.city.en : whereText) + "\n"
            s += "Problem: " + (problem.isEmpty ? names : problem) + "\n"
            if !lines.isEmpty {
                s += "Jobs:\n"
                for (c, q) in lines { s += "• " + c.nameEn + " x " + String(q) + "\n" }
            }
            s += "Estimated budget: " + Npr.range(e.totalMin, e.totalMax, .en) + "\n"
        }
        s += "(Local Services Near Me – Sidhakura)"
        return s
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(store.t("🧮 काम लागत अनुमान", "🧮 Job Cost Estimator")).font(.title3).fontWeight(.bold)
                        Spacer()
                        CityMenu()
                    }
                    Text(store.t("शहर र काम छान्नुहोस् — उचित रु. दायरा पाउनुहोस् र कोट अनुरोध पठाउनुहोस्।", "Pick city and jobs — get a fair NPR range and send a quote request."))
                        .font(.caption).foregroundColor(.secondary)

                    if lines.isEmpty {
                        CardBox(title: store.t("अहिले कुनै काम छानिएको छैन", "No jobs selected yet")) {
                            Text(store.t("तलको बटनबाट काम थप्नुहोस्, वा दर कार्ड खोलेर ‘अनुमानमा थप्नुहोस्’ थिच्नुहोस्।", "Add jobs with the button below, or open a rate card and tap ‘Add to estimate’."))
                                .font(.subheadline)
                        }
                    }

                    ForEach(lines, id: \.0.id) { line in
                        let (lo, hi) = RateMath.cityRange(line.0, store.city)
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(line.0.name(store.lang)).font(.subheadline).fontWeight(.semibold)
                                Text(line.0.unit(store.lang) + " • " + Npr.range(lo, hi, store.lang)).font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            Button(action: { store.setQty(line.0.id, line.1 - 1) }) { Image(systemName: "minus.circle") }
                            Text(Npr.digits(String(line.1), store.lang)).font(.headline).frame(minWidth: 24)
                            Button(action: { store.setQty(line.0.id, line.1 + 1) }) { Image(systemName: "plus.circle") }
                            Button(action: { store.removeFromCart(line.0.id) }) { Image(systemName: "trash").foregroundColor(LSTheme.red) }
                        }
                        .buttonStyle(.borderless)
                        .padding(12)
                        .background(LSTheme.cardBg)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    Button(action: { showPicker = true }) {
                        Label(store.t("काम थप्नुहोस्", "Add a job"), systemImage: "plus")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("add_job")

                    CardBox(title: store.t("पार्टपुर्जा र अवस्था", "Parts & conditions")) {
                        HStack {
                            Text(store.t("पार्टपुर्जा भत्ता (रु.)", "Parts allowance (NPR)")).font(.subheadline)
                            Spacer()
                            TextField("0", text: Binding(get: { partsEdited ? partsText : String(autoParts) },
                                                         set: { partsText = $0.filter { $0.isNumber }; partsEdited = true }))
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 110)
                                .textFieldStyle(.roundedBorder)
                        }
                        if partsEdited {
                            Button(store.t("स्वतः अनुमान प्रयोग गर्नुहोस्", "Use automatic estimate")) { partsEdited = false; partsText = "" }
                                .font(.caption)
                        }
                        Toggle(store.t("जरुरी / राति / बिदाको दिन (+२५% ज्याला)", "Urgent / night / holiday (+25% labour)"), isOn: $urgent)
                            .font(.subheadline)
                    }

                    let e = estimate
                    CardBox(title: store.t("अनुमानित जम्मा", "Estimated total")) {
                        Text(Npr.range(e.totalMin, e.totalMax, store.lang)).font(.title).fontWeight(.bold).foregroundColor(LSTheme.blue)
                            .accessibilityIdentifier("estimate_total")
                        Text(store.t("ज्याला: ", "Labour: ") + Npr.range(e.labourMin, e.labourMax, store.lang)).font(.subheadline)
                        Text(store.t("निरीक्षण/भिजिट: ", "Inspection/visit: ") + Npr.range(e.inspectionMin, e.inspectionMax, store.lang)).font(.subheadline)
                        Text(store.t("पार्टपुर्जा: ", "Parts: ") + Npr.amount(e.parts, store.lang)).font(.subheadline)
                        if urgent { Text(store.t("जरुरी शुल्क समावेश (+२५%)", "Includes urgent surcharge (+25%)")).font(.caption) }
                        Text(store.t("यो बजार सन्दर्भमा आधारित अनुमान हो; अन्तिम मूल्य साइट अवस्था अनुसार फरक हुन सक्छ।", "This is an estimate based on market references; the final price can vary with site conditions."))
                            .font(.caption).foregroundColor(.secondary)
                    }

                    CardBox(title: store.t("📨 कोट / काम अनुरोध बनाउनुहोस्", "📨 Build a quote / job request")) {
                        TextField(store.t("कहाँ (ठाउँ, वडा)", "Where (place, ward)"), text: $whereText).textFieldStyle(.roundedBorder)
                        TextField(store.t("के समस्या", "What is the problem"), text: $problem, axis: .vertical).lineLimit(2...4).textFieldStyle(.roundedBorder)
                        Text(requestText()).font(.caption).padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(LSTheme.groupedBg)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        HStack {
                            Button("WhatsApp") { ContactActions.whatsapp("", body: requestText()) }.buttonStyle(.borderedProminent)
                            Button("Viber") { ContactActions.viber(body: requestText()) }.buttonStyle(.bordered)
                            Button("SMS") { ContactActions.sms("", body: requestText()) }.buttonStyle(.bordered)
                        }
                        Button(action: { share = ShareItem(items: [requestText()]) }) {
                            Label(store.t("अन्य एपमा सेयर", "Share via other apps"), systemImage: "square.and.arrow.up").frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding(14)
                .modifier(ReadableWidth())
            }
            .background(LSTheme.groupedBg)
            .navigationTitle(store.t("अनुमान", "Estimate"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(store.lang == .ne ? "EN" : "नेपाली") { store.toggleLang() }.fontWeight(.bold)
                }
            }
            .sheet(isPresented: $showPicker) { JobPickerView() }
            .sheet(item: $share) { item in ShareSheet(items: item.items) }
        }
    }
}

struct JobPickerView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var category: String? = nil

    var body: some View {
        NavigationStack {
            List {
                Section { CategoryChips(selected: $category).listRowInsets(EdgeInsets()) }
                ForEach(store.search(query, category: category)) { r in
                    Button(action: { store.addToCart(r.id) }) {
                        HStack {
                            RateRowView(rate: r)
                            if let q = store.cart[r.id] {
                                Text("×" + String(q)).font(.caption).fontWeight(.bold).foregroundColor(LSTheme.blue)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .searchable(text: $query, prompt: store.t("काम खोज्नुहोस्", "Search jobs"))
            .navigationTitle(store.t("काम थप्नुहोस्", "Add a job"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(store.t("सकियो", "Done")) { dismiss() }
                }
            }
        }
    }
}
