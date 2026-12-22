import Foundation

enum AppLanguage: String {
    case ne = "NE"
    case en = "EN"
}

enum PriceCategory: String, CaseIterable, Codable {
    case veg = "VEG", leafy = "LEAFY", fruit = "FRUIT", spice = "SPICE", other = "OTHER"

    var ne: String {
        switch self {
        case .veg: return "तरकारी"
        case .leafy: return "सागसब्जी"
        case .fruit: return "फलफूल"
        case .spice: return "मसला र कन्दमूल"
        case .other: return "माछा र अन्य"
        }
    }
    var en: String {
        switch self {
        case .veg: return "Vegetables"
        case .leafy: return "Leafy Greens"
        case .fruit: return "Fruits"
        case .spice: return "Spices & Roots"
        case .other: return "Fish & Other"
        }
    }
    var emoji: String {
        switch self {
        case .veg: return "🥕"
        case .leafy: return "🥬"
        case .fruit: return "🍎"
        case .spice: return "🧄"
        case .other: return "🐟"
        }
    }
    func label(_ lang: AppLanguage) -> String { lang == .ne ? ne : en }
}

enum PriceUnit: String, Codable {
    case kg = "KG", dozen = "DOZEN", piece = "PIECE"

    func label(_ lang: AppLanguage) -> String {
        switch self {
        case .kg: return lang == .ne ? "के.जी." : "kg"
        case .dozen: return lang == .ne ? "दर्जन" : "dozen"
        case .piece: return lang == .ne ? "प्रति गोटा" : "piece"
        }
    }

    static func fromText(_ u: String) -> PriceUnit {
        let l = u.lowercased()
        if l.contains("doz") || l.contains("दर्जन") { return .dozen }
        if l.contains("pc") || l.contains("गोटा") { return .piece }
        return .kg
    }
}

struct Commodity: Identifiable, Codable, Equatable {
    var id: String
    var apiId: String?
    var sourceNameEn: String
    var sourceNameNe: String
    var nameEn: String
    var nameNe: String
    var aliases: String
    var category: PriceCategory
    var unit: PriceUnit
    var min: Double
    var max: Double
    var avg: Double
    var history: [Double]
    var historyDates: [String]
    var seasonMonths: [Int]
    var yearRound: Bool
    var inSeason: Bool
    var monthlyAvg: [Double?]
    var tipNe: String
    var tipEn: String
    var liveUpdated: Bool? = nil

    func name(_ lang: AppLanguage) -> String { lang == .ne ? nameNe : nameEn }
    func tip(_ lang: AppLanguage) -> String { lang == .ne ? tipNe : tipEn }

    var trendPct: Double {
        guard history.count >= 2, let first = history.first, first > 0, let last = history.last else { return 0 }
        return (last - first) / first * 100
    }

    func matches(_ query: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty { return true }
        return nameEn.lowercased().contains(q) || nameNe.contains(q) || sourceNameEn.lowercased().contains(q)
            || sourceNameNe.contains(q) || aliases.lowercased().contains(q)
    }
}

struct PriceDataset: Codable {
    var priceDate: String
    var priceDateBs: String
    var items: [Commodity]
}

enum SortMode: String, CaseIterable {
    case `default` = "DEFAULT", priceLow = "PRICE_LOW", priceHigh = "PRICE_HIGH", gainers = "GAINERS", drops = "DROPS", name = "NAME"
}

enum PriceMode: String {
    case wholesale = "WHOLESALE", retail = "RETAIL"
}

struct BasketLine: Codable, Equatable, Identifiable {
    var itemId: String
    var qty: Double
    var id: String { itemId }
}

struct SavedList: Codable, Equatable, Identifiable {
    var name: String
    var lines: [BasketLine]
    var id: String { name }
}

struct PriceAlert: Codable, Equatable, Identifiable {
    var itemId: String
    var below: Double?
    var above: Double?
    var id: String { itemId }
}

struct LivePrice {
    var nameEn: String?
    var nameNe: String?
    var unitEn: String?
    var unitNe: String?
    var min: Double
    var max: Double
    var avg: Double
}
