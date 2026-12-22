import Foundation

enum AppLanguage: String { case ne = "NE", en = "EN" }

struct City: Codable, Identifiable, Hashable {
    let id: String
    let ne: String
    let en: String
    let factor: Double
    func name(_ l: AppLanguage) -> String { l == .ne ? ne : en }
}

struct Category: Codable, Identifiable, Hashable {
    let id: String
    let emoji: String
    let ne: String
    let en: String
    let color: String
    let inspect: [Int]
    let beforeNe: [String]
    let beforeEn: [String]
    let partsNe: [String]
    let partsEn: [String]
    let safetyNe: String
    let safetyEn: String

    func name(_ l: AppLanguage) -> String { l == .ne ? ne : en }
    func before(_ l: AppLanguage) -> [String] { l == .ne ? beforeNe : beforeEn }
    func parts(_ l: AppLanguage) -> [String] { l == .ne ? partsNe : partsEn }
    func safety(_ l: AppLanguage) -> String { l == .ne ? safetyNe : safetyEn }
    var inspectMin: Int { inspect.first ?? 0 }
    var inspectMax: Int { inspect.count > 1 ? inspect[1] : inspectMin }
}

struct SchemaFile: Codable {
    let cities: [City]
    let categories: [Category]
}

struct RateCard: Codable, Identifiable, Hashable {
    let id: String
    let category: String
    let nameNe: String
    let nameEn: String
    let unitNe: String
    let unitEn: String
    let min: Int
    let max: Int
    let timeNe: String
    let timeEn: String
    let partsAllowance: Int

    func name(_ l: AppLanguage) -> String { l == .ne ? nameNe : nameEn }
    func unit(_ l: AppLanguage) -> String { l == .ne ? unitNe : unitEn }
    func time(_ l: AppLanguage) -> String { l == .ne ? timeNe : timeEn }
    var isVisit: Bool { id.hasSuffix("_visit") }
    var searchText: String { (nameNe + " " + nameEn + " " + unitEn).lowercased() }
}

struct Helpline: Codable, Identifiable, Hashable {
    let id: String
    let group: String
    let number: String
    let ne: String
    let en: String
    let descNe: String
    let descEn: String
    let free: Bool
    func name(_ l: AppLanguage) -> String { l == .ne ? ne : en }
    func desc(_ l: AppLanguage) -> String { l == .ne ? descNe : descEn }
}

struct HelplineFile: Codable {
    let verifiedOn: String
    let items: [Helpline]
    let safetyTipsNe: [String]
    let safetyTipsEn: [String]
}

struct JobLog: Codable, Identifiable, Hashable {
    var id: String
    var dateMillis: Double
    var description: String
    var cost: Int
}

struct Technician: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var phone: String
    var category: String
    var city: String
    var notes: String
    var lastCost: Int
    var rating: Int
    var jobs: [JobLog]
}

struct TechnicianBackup: Codable {
    var app: String
    var type: String
    var version: Int
    var exportedAt: Double
    var technicians: [Technician]
}

enum ContentLoader {
    static func load<T: Decodable>(_ name: String, as type: T.Type) -> T? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}

enum RateMath {
    static func roundNpr(_ v: Double) -> Int {
        if v <= 0 { return 0 }
        if v < 50 { return Int(v.rounded()) }
        if v < 1000 { return Int((v / 5).rounded()) * 5 }
        return Int((v / 50).rounded()) * 50
    }

    static func cityRange(_ card: RateCard, _ city: City) -> (Int, Int) {
        let lo = roundNpr(Double(card.min) * city.factor)
        let hi = roundNpr(Double(card.max) * city.factor)
        return (lo, Swift.max(lo, hi))
    }

    static func inspectionRange(_ cat: Category, _ city: City) -> (Int, Int) {
        (roundNpr(Double(cat.inspectMin) * city.factor), roundNpr(Double(cat.inspectMax) * city.factor))
    }
}

struct Estimate {
    var labourMin: Int
    var labourMax: Int
    var inspectionMin: Int
    var inspectionMax: Int
    var parts: Int
    var urgent: Bool

    private var mult: Double { urgent ? 1.25 : 1.0 }
    var totalMin: Int { RateMath.roundNpr(Double(labourMin + inspectionMin) * mult) + parts }
    var totalMax: Int { RateMath.roundNpr(Double(labourMax + inspectionMax) * mult) + parts }
}

enum Estimator {
    static func estimate(categories: [Category], city: City, lines: [(RateCard, Int)], parts: Int, urgent: Bool) -> Estimate {
        var lo = 0, hi = 0
        var cats: [String] = []
        for (card, qty) in lines {
            let q = Swift.max(0, qty)
            let (a, b) = RateMath.cityRange(card, city)
            lo += a * q; hi += b * q
            if !card.isVisit && q > 0 && !cats.contains(card.category) { cats.append(card.category) }
        }
        var ilo = 0, ihi = 0
        for c in cats {
            if let cat = categories.first(where: { $0.id == c }) {
                let (a, b) = RateMath.inspectionRange(cat, city)
                ilo += a; ihi += b
            }
        }
        return Estimate(labourMin: lo, labourMax: hi, inspectionMin: ilo, inspectionMax: ihi, parts: Swift.max(0, parts), urgent: urgent)
    }

    static func defaultParts(_ lines: [(RateCard, Int)]) -> Int {
        lines.reduce(0) { $0 + $1.0.partsAllowance * Swift.max(0, $1.1) }
    }
}

enum Npr {
    static let neDigits: [Character] = ["०", "१", "२", "३", "४", "५", "६", "७", "८", "९"]

    static func group(_ n: Int) -> String {
        let neg = n < 0
        let s = String(abs(n))
        if s.count <= 3 { return (neg ? "-" : "") + s }
        let last3 = String(s.suffix(3))
        var rest = String(s.dropLast(3))
        var parts: [String] = []
        while rest.count > 2 { parts.insert(String(rest.suffix(2)), at: 0); rest = String(rest.dropLast(2)) }
        if !rest.isEmpty { parts.insert(rest, at: 0) }
        return (neg ? "-" : "") + parts.joined(separator: ",") + "," + last3
    }

    static func toNepaliDigits(_ s: String) -> String {
        String(s.map { ch -> Character in
            if let d = ch.wholeNumberValue, ch.isASCII, ch.isNumber { return neDigits[d] }
            return ch
        })
    }

    static func amount(_ n: Int, _ l: AppLanguage) -> String {
        l == .ne ? "रु. " + toNepaliDigits(group(n)) : "Rs. " + group(n)
    }

    static func range(_ lo: Int, _ hi: Int, _ l: AppLanguage) -> String {
        if lo == 0 && hi == 0 { return l == .ne ? "निःशुल्क / निरीक्षण अनुसार" : "Free / on inspection" }
        if lo == hi { return amount(lo, l) }
        let b = l == .ne ? toNepaliDigits(group(hi)) : group(hi)
        return amount(lo, l) + " – " + b
    }

    static func digits(_ s: String, _ l: AppLanguage) -> String { l == .ne ? toNepaliDigits(s) : s }
}
