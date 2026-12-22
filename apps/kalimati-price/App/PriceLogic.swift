import Foundation

enum PriceLogic {
    static let nepaliMonthsNe = ["बैशाख", "जेठ", "असार", "साउन", "भदौ", "असोज", "कात्तिक", "मंसिर", "पुस", "माघ", "फागुन", "चैत"]
    static let nepaliMonthsEn = ["Baisakh", "Jestha", "Ashadh", "Shrawan", "Bhadra", "Ashwin", "Kartik", "Mangsir", "Poush", "Magh", "Falgun", "Chaitra"]
    static let nepaliMonthsGreg = ["Apr–May", "May–Jun", "Jun–Jul", "Jul–Aug", "Aug–Sep", "Sep–Oct", "Oct–Nov", "Nov–Dec", "Dec–Jan", "Jan–Feb", "Feb–Mar", "Mar–Apr"]

    static func monthName(_ m: Int, _ lang: AppLanguage) -> String {
        guard m >= 1 && m <= 12 else { return "" }
        return lang == .ne ? nepaliMonthsNe[m - 1] : nepaliMonthsEn[m - 1]
    }

    static func retailPrice(_ wholesale: Double, _ marginPct: Int) -> Double {
        wholesale * (1.0 + Double(marginPct) / 100.0)
    }

    static func effectivePrice(_ c: Commodity, _ mode: PriceMode, _ marginPct: Int) -> Double {
        mode == .retail ? retailPrice(c.avg, marginPct) : c.avg
    }

    static func filterAndSort(_ items: [Commodity], query: String, category: PriceCategory?, sort: SortMode, mode: PriceMode, margin: Int, lang: AppLanguage) -> [Commodity] {
        let filtered = items.filter { (category == nil || $0.category == category) && $0.matches(query) }
        switch sort {
        case .`default`: return filtered
        case .priceLow: return filtered.sorted { effectivePrice($0, mode, margin) < effectivePrice($1, mode, margin) }
        case .priceHigh: return filtered.sorted { effectivePrice($0, mode, margin) > effectivePrice($1, mode, margin) }
        case .gainers: return filtered.sorted { $0.trendPct > $1.trendPct }
        case .drops: return filtered.sorted { $0.trendPct < $1.trendPct }
        case .name:
            return lang == .ne ? filtered.sorted { $0.nameNe < $1.nameNe } : filtered.sorted { $0.nameEn.lowercased() < $1.nameEn.lowercased() }
        }
    }

    static func lineCost(_ c: Commodity, _ qty: Double, _ mode: PriceMode, _ margin: Int) -> Double {
        effectivePrice(c, mode, margin) * qty
    }

    static func basketTotal(_ lines: [BasketLine], _ map: [String: Commodity], _ mode: PriceMode, _ margin: Int) -> Double {
        lines.reduce(0.0) { acc, line in
            guard let c = map[line.itemId] else { return acc }
            return acc + lineCost(c, line.qty, mode, margin)
        }
    }

    static func alertTriggered(_ alert: PriceAlert, _ c: Commodity) -> Bool {
        if let b = alert.below, c.avg <= b { return true }
        if let a = alert.above, c.avg >= a { return true }
        return false
    }

    static func seasonalPicks(_ items: [Commodity], month: Int) -> [Commodity] {
        items.filter { !$0.yearRound && $0.seasonMonths.contains(month) }
            .sorted { a, b in
                let av = (month - 1 < a.monthlyAvg.count ? a.monthlyAvg[month - 1] : nil) ?? a.avg
                let bv = (month - 1 < b.monthlyAvg.count ? b.monthlyAvg[month - 1] : nil) ?? b.avg
                return av < bv
            }
    }

    static func normalize(_ s: String) -> String {
        s.replacingOccurrences(of: "\u{200d}", with: "")
            .components(separatedBy: .whitespacesAndNewlines).joined()
            .lowercased()
    }

    static func mergeLive(_ baseline: [Commodity], _ live: [LivePrice]) -> (items: [Commodity], matched: Int) {
        if live.isEmpty { return (baseline, 0) }
        var byEn: [String: LivePrice] = [:]
        var byNe: [String: LivePrice] = [:]
        for lp in live {
            if let e = lp.nameEn { byEn[normalize(e)] = lp }
            if let n = lp.nameNe { byNe[normalize(n)] = lp }
        }
        var matched = 0
        var merged: [Commodity] = baseline.map { c in
            let lp = byEn[normalize(c.sourceNameEn)] ?? byNe[normalize(c.sourceNameNe)]
            guard let p = lp, p.avg > 0 else { return c }
            matched += 1
            var copy = c
            copy.min = p.min; copy.max = p.max; copy.avg = p.avg
            if let last = c.history.last, abs(last - p.avg) < 0.005 {
                // unchanged
            } else {
                copy.history = Array((c.history + [p.avg]).suffix(7))
            }
            copy.liveUpdated = true
            return copy
        }
        let knownEn = Set(baseline.map { normalize($0.sourceNameEn) })
        let knownNe = Set(baseline.map { normalize($0.sourceNameNe) })
        for lp in live where lp.avg > 0 {
            let e = normalize(lp.nameEn ?? "")
            let n = normalize(lp.nameNe ?? "")
            if knownEn.contains(e) || knownNe.contains(n) { continue }
            if !e.isEmpty && baseline.contains(where: { normalize($0.sourceNameEn) == e }) { continue }
            let en = lp.nameEn ?? lp.nameNe ?? ""
            let neName = lp.nameNe ?? lp.nameEn ?? ""
            let slug = en.lowercased().map { ($0.isLetter && $0.isASCII) || $0.isNumber ? String($0) : "-" }.joined()
            var extra = Commodity(
                id: "live-" + slug, apiId: nil, sourceNameEn: en, sourceNameNe: neName, nameEn: en, nameNe: neName, aliases: "",
                category: .other, unit: PriceUnit.fromText(lp.unitEn ?? lp.unitNe ?? ""), min: lp.min, max: lp.max, avg: lp.avg,
                history: [lp.avg], historyDates: [], seasonMonths: Array(1...12), yearRound: true, inSeason: true,
                monthlyAvg: Array(repeating: nil, count: 12),
                tipNe: "फ्रिजमा राख्नुहोस् र छिट्टै प्रयोग गर्नुहोस्।", tipEn: "Refrigerate and use soon.")
            extra.liveUpdated = true
            merged.append(extra)
        }
        return (merged, matched)
    }

    // MARK: Formatting

    private static let neDigits: [Character] = ["०", "१", "२", "३", "४", "५", "६", "७", "८", "९"]

    static func toNepaliDigits(_ s: String) -> String {
        String(s.map { ch -> Character in
            if let v = ch.wholeNumberValue, ch.isASCII, ch.isNumber { return neDigits[v] }
            return ch
        })
    }

    static func fromNepaliDigits(_ s: String) -> String {
        String(s.map { ch -> Character in
            if let i = neDigits.firstIndex(of: ch) { return Character(String(i)) }
            return ch
        })
    }

    static func parseNumber(_ raw: Any?) -> Double {
        if let n = raw as? NSNumber { return n.doubleValue }
        guard let s = raw as? String else { return 0 }
        let cleaned = fromNepaliDigits(s).filter { $0.isNumber && $0.isASCII || $0 == "." }
        return Double(cleaned) ?? 0
    }

    static func formatAmount(_ value: Double, _ lang: AppLanguage, decimals: Int? = nil) -> String {
        let d = decimals ?? (value.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 2)
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US")
        f.numberStyle = .decimal
        f.minimumFractionDigits = d
        f.maximumFractionDigits = d
        let s = f.string(from: NSNumber(value: value)) ?? String(value)
        return lang == .ne ? toNepaliDigits(s) : s
    }

    static func formatNpr(_ value: Double, _ lang: AppLanguage) -> String {
        (lang == .ne ? "रु. " : "Rs. ") + formatAmount(value, lang)
    }

    static func formatInt(_ value: Int, _ lang: AppLanguage) -> String {
        lang == .ne ? toNepaliDigits(String(value)) : String(value)
    }

    static func formatPct(_ value: Double, _ lang: AppLanguage) -> String {
        let sign = value > 0 ? "+" : (value < 0 ? "−" : "")
        let s = String(format: "%.1f", abs(value))
        return sign + (lang == .ne ? toNepaliDigits(s) : s) + "%"
    }

    static func formatQty(_ line: BasketLine, _ unit: PriceUnit, _ lang: AppLanguage) -> String {
        let whole = line.qty.truncatingRemainder(dividingBy: 1) == 0
        switch unit {
        case .kg:
            if line.qty < 1 {
                let g = Int((line.qty * 1000).rounded())
                return formatInt(g, lang) + (lang == .ne ? " ग्राम" : " g")
            }
            return formatAmount(line.qty, lang, decimals: whole ? 0 : 2) + (lang == .ne ? " के.जी." : " kg")
        case .dozen:
            return formatAmount(line.qty, lang, decimals: whole ? 0 : 1) + (lang == .ne ? " दर्जन" : " dozen")
        case .piece:
            return formatAmount(line.qty, lang, decimals: 0) + (lang == .ne ? " गोटा" : " pc")
        }
    }

    // MARK: Parsing

    static func loadBaseline() -> PriceDataset {
        guard let url = Bundle.main.url(forResource: "kalimati_baseline", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let ds = try? JSONDecoder().decode(PriceDataset.self, from: data) else {
            return PriceDataset(priceDate: "", priceDateBs: "", items: [])
        }
        return ds
    }

    static func parseLive(en: Data?, np: Data?) -> (date: String?, prices: [LivePrice]) {
        let enObj = en.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] } ?? nil
        let npObj = np.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] } ?? nil
        let enArr = enObj?["prices"] as? [[String: Any]] ?? []
        let npArr = npObj?["prices"] as? [[String: Any]] ?? []
        let date = (enObj?["date"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        let n = max(enArr.count, npArr.count)
        var out: [LivePrice] = []
        for i in 0..<n {
            let e: [String: Any]? = i < enArr.count ? enArr[i] : nil
            let p: [String: Any]? = i < npArr.count ? npArr[i] : nil
            guard let src = e ?? p else { continue }
            out.append(LivePrice(
                nameEn: e?["commodityname"] as? String,
                nameNe: p?["commodityname"] as? String,
                unitEn: e?["commodityunit"] as? String,
                unitNe: p?["commodityunit"] as? String,
                min: parseNumber(src["minprice"]),
                max: parseNumber(src["maxprice"]),
                avg: parseNumber(src["avgprice"])
            ))
        }
        return (date, out)
    }
}
