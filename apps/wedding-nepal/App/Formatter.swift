import Foundation

enum Fmt {
    static func digits(_ s: String, _ lang: AppLanguage) -> String {
        guard lang == .nepali else { return s }
        let ne: [Character] = ["०", "१", "२", "३", "४", "५", "६", "७", "८", "९"]
        return String(s.map { ch -> Character in
            if let d = ch.wholeNumberValue, ch.isASCII, d >= 0, d <= 9 { return ne[d] }
            return ch
        })
    }

    static func num(_ n: Int, _ lang: AppLanguage) -> String { digits(String(n), lang) }

    /// 1250000 -> "12,50,000"
    static func groupNepali(_ n: Int64) -> String {
        let negative = n < 0
        let digits = String(abs(n))
        if digits.count <= 3 { return (negative ? "-" : "") + digits }
        let lastThree = String(digits.suffix(3))
        var rest = Array(digits.dropLast(3))
        var groups: [String] = []
        while !rest.isEmpty {
            let take = min(2, rest.count)
            groups.insert(String(rest.suffix(take)), at: 0)
            rest.removeLast(take)
        }
        return (negative ? "-" : "") + groups.joined(separator: ",") + "," + lastThree
    }

    /// Paisa -> "रु. १२,५०,०००" / "Rs. 12,50,000"
    static func currency(_ paisa: Int64, _ lang: AppLanguage) -> String {
        let negative = paisa < 0
        let a = abs(paisa)
        let whole = a / 100
        let frac = a % 100
        var numeric = groupNepali(whole)
        if frac != 0 { numeric += "." + String(format: "%02d", frac) }
        let prefix = lang == .nepali ? "रु." : "Rs."
        return (negative ? "-" : "") + prefix + " " + digits(numeric, lang)
    }

    static func rupees(_ r: Int64, _ lang: AppLanguage) -> String { currency(r * 100, lang) }

    static func compact(_ paisa: Int64, _ lang: AppLanguage) -> String {
        let r = abs(paisa) / 100
        if r < 100_000 { return currency(paisa, lang) }
        let lakh = Double(r) / 100_000.0
        let s = (lakh >= 100 || lakh == lakh.rounded()) ? String(format: "%.0f", lakh) : String(format: "%.1f", lakh)
        let prefix = lang == .nepali ? "रु." : "Rs."
        let unit = lang == .nepali ? "लाख" : "lakh"
        return (paisa < 0 ? "-" : "") + prefix + " " + digits(s, lang) + " " + unit
    }

    static func range(_ low: Int64, _ high: Int64, _ lang: AppLanguage) -> String {
        rupees(low, lang) + " – " + rupees(high, lang)
    }

    static func parseRupeesToPaisa(_ raw: String, allowZero: Bool = false) -> Int64? {
        var s = ""
        for ch in raw.trimmingCharacters(in: .whitespaces) {
            if let scalar = ch.unicodeScalars.first, scalar.value >= 0x0966, scalar.value <= 0x096F {
                s.append(String(scalar.value - 0x0966))
            } else if ch != "," && ch != " " {
                s.append(ch)
            }
        }
        s = s.replacingOccurrences(of: "रु.", with: "").replacingOccurrences(of: "Rs.", with: "")
        guard let v = Double(s), v >= 0, (allowZero || v > 0), v <= 9_999_999_999 else { return nil }
        return Int64((v * 100).rounded())
    }

    static func percent(_ value: Double, _ lang: AppLanguage) -> String {
        digits(String(Int(value.rounded())), lang) + "%"
    }

    private static var utcCalendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        return c
    }()

    static func todayEpochDay() -> Int { epochDay(of: Date()) }

    /// Local calendar day -> days since 1970-01-01.
    static func epochDay(of date: Date) -> Int {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        guard let d = utcCalendar.date(from: c) else { return 0 }
        return Int((d.timeIntervalSince1970 / 86400).rounded())
    }

    /// Days since 1970-01-01 -> local noon-safe date of that calendar day.
    static func date(fromEpochDay day: Int) -> Date {
        let utc = Date(timeIntervalSince1970: Double(day) * 86400 + 12 * 3600)
        let c = utcCalendar.dateComponents([.year, .month, .day], from: utc)
        return Calendar.current.date(from: c) ?? utc
    }

    static func formatDay(_ d: Int) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "d MMM yyyy"
        return f.string(from: date(fromEpochDay: d))
    }
}
