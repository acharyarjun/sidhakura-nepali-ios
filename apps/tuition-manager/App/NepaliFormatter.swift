import Foundation

struct BsDate: Equatable {
    var year: Int
    var month: Int
    var day: Int
    var monthIndex: Int { year * 12 + (month - 1) }
}

/// AD <-> BS conversion using published Nepali calendar month lengths (2080–2085 BS),
/// anchored at 1 Baisakh 2080 BS = 14 April 2023 AD. Mirrors the Android implementation.
enum NepaliCalendar {
    static let firstYear = 2080
    static let lastYear = 2085

    static var utcCalendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }()

    static let anchorDay: Int = epochDay(year: 2023, month: 4, day: 14)

    static let monthLengths: [Int: [Int]] = [
        2080: [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30],
        2081: [31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31],
        2082: [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30],
        2083: [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30],
        2084: [31, 31, 32, 31, 31, 30, 30, 30, 29, 30, 30, 30],
        2085: [31, 32, 31, 32, 30, 31, 30, 30, 29, 30, 30, 30]
    ]

    static let monthsNe = ["बैशाख", "जेठ", "असार", "साउन", "भदौ", "असोज", "कात्तिक", "मंसिर", "पुस", "माघ", "फागुन", "चैत"]
    static let monthsEn = ["Baisakh", "Jestha", "Ashadh", "Shrawan", "Bhadra", "Ashwin", "Kartik", "Mangsir", "Poush", "Magh", "Falgun", "Chaitra"]

    static func epochDay(year: Int, month: Int, day: Int) -> Int {
        let d = utcCalendar.date(from: DateComponents(year: year, month: month, day: day))!
        return Int((d.timeIntervalSince1970 / 86400).rounded())
    }

    /// Local calendar day number for a Date (uses the device calendar/time zone).
    static func localEpochDay(_ date: Date) -> Int {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return epochDay(year: c.year ?? 2026, month: c.month ?? 1, day: c.day ?? 1)
    }

    static func todayEpochDay() -> Int { localEpochDay(Date()) }

    static func date(fromEpochDay day: Int) -> Date {
        Date(timeIntervalSince1970: Double(day) * 86400 + 43200)
    }

    static func daysInMonth(year: Int, month: Int) -> Int {
        let y = min(max(year, firstYear), lastYear)
        return monthLengths[y]![min(max(month - 1, 0), 11)]
    }

    static func adToBs(epochDay: Int) -> BsDate {
        var remaining = epochDay - anchorDay
        if remaining < 0 {
            var year = firstYear, month = 1, day = 1
            while remaining < 0 {
                day -= 1
                if day < 1 {
                    month -= 1
                    if month < 1 { month = 12; year -= 1 }
                    day = daysInMonth(year: year, month: month)
                }
                remaining += 1
            }
            return BsDate(year: year, month: month, day: day)
        }
        var year = firstYear
        while true {
            for m in 1...12 {
                let len = daysInMonth(year: year, month: m)
                if remaining < len { return BsDate(year: year, month: m, day: remaining + 1) }
                remaining -= len
            }
            year += 1
        }
    }

    static func bsToEpochDay(_ bs: BsDate) -> Int {
        var days = 0
        if bs.year >= firstYear {
            for y in firstYear..<max(bs.year, firstYear) { for m in 1...12 { days += daysInMonth(year: y, month: m) } }
        } else {
            for y in bs.year..<firstYear { for m in 1...12 { days -= daysInMonth(year: y, month: m) } }
        }
        if bs.month > 1 { for m in 1..<bs.month { days += daysInMonth(year: bs.year, month: m) } }
        days += bs.day - 1
        return anchorDay + days
    }

    static func monthIndex(forEpochDay day: Int) -> Int { adToBs(epochDay: day).monthIndex }
    static func yearOf(monthIndex: Int) -> Int { Int(floor(Double(monthIndex) / 12.0)) }
    static func monthOf(monthIndex: Int) -> Int { ((monthIndex % 12) + 12) % 12 + 1 }

    static func monthName(_ m: Int, _ lang: AppLanguage) -> String {
        lang == .nepali ? monthsNe[m - 1] : monthsEn[m - 1]
    }

    static func digits(_ s: String, _ lang: AppLanguage) -> String {
        guard lang == .nepali else { return s }
        let ne: [Character] = ["०", "१", "२", "३", "४", "५", "६", "७", "८", "९"]
        return String(s.map { ch -> Character in
            if let v = ch.wholeNumberValue, ch.isASCII, v >= 0, v <= 9 { return ne[v] }
            return ch
        })
    }

    static func formatMonthIndex(_ index: Int, _ lang: AppLanguage) -> String {
        monthName(monthOf(monthIndex: index), lang) + " " + digits(String(yearOf(monthIndex: index)), lang)
    }

    static func formatBs(epochDay: Int, _ lang: AppLanguage) -> String {
        let bs = adToBs(epochDay: epochDay)
        return digits(String(bs.day), lang) + " " + monthName(bs.month, lang) + " " + digits(String(bs.year), lang)
    }

    static func formatAd(epochDay: Int) -> String {
        let f = DateFormatter()
        f.calendar = utcCalendar
        f.timeZone = TimeZone(identifier: "UTC")
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "d MMM yyyy"
        return f.string(from: date(fromEpochDay: epochDay))
    }

    static func formatAdWithBs(epochDay: Int, _ lang: AppLanguage) -> String {
        formatAd(epochDay: epochDay) + " · " + formatBs(epochDay: epochDay, lang)
    }
}

enum NepaliNumberFormatter {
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

    static func currency(_ paisa: Int64, _ lang: AppLanguage) -> String {
        let negative = paisa < 0
        let a = abs(paisa)
        let whole = a / 100
        let frac = a % 100
        var numeric = groupNepali(whole)
        if frac != 0 { numeric += "." + String(format: "%02d", frac) }
        let prefix = lang == .nepali ? "रु." : "Rs."
        return (negative ? "-" : "") + prefix + " " + NepaliCalendar.digits(numeric, lang)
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

    static func percent(_ value: Double, _ lang: AppLanguage, decimals: Int = 0) -> String {
        let s = decimals == 0 ? String(Int(value.rounded())) : String(format: "%.(decimals)f", value)
        return NepaliCalendar.digits(s, lang) + "%"
    }

    static func num(_ n: Int, _ lang: AppLanguage) -> String {
        NepaliCalendar.digits(String(n), lang)
    }
}
