import Foundation

enum AppLanguage: String, Codable {
    case nepali = "ne"
    case english = "en"
}

enum ThemePreference: String, Codable, CaseIterable {
    case system, light, dark
}

// MARK: Bundled offline content

struct City: Codable, Identifiable, Hashable {
    var id: String
    var ne: String
    var en: String
    func name(_ l: AppLanguage) -> String { l == .nepali ? ne : en }
}

struct PriceTier: Codable, Hashable {
    var city: String
    var low: Int64
    var high: Int64
}

struct VendorPackage: Codable, Hashable {
    var nameNe: String
    var nameEn: String
    var detailNe: String?
    var detailEn: String?
    var low: Int64
    var high: Int64
    func name(_ l: AppLanguage) -> String { l == .nepali ? nameNe : nameEn }
    func detail(_ l: AppLanguage) -> String { (l == .nepali ? detailNe : detailEn) ?? "" }
}

struct VendorCategory: Codable, Identifiable, Hashable {
    var id: String
    var icon: String?
    var nameNe: String
    var nameEn: String
    var unitNe: String?
    var unitEn: String?
    var summaryNe: String?
    var summaryEn: String?
    var tiers: [PriceTier]
    var packages: [VendorPackage]
    var questionsNe: [String]
    var questionsEn: [String]
    var tipsNe: [String]
    var tipsEn: [String]

    var emoji: String { icon ?? "💍" }
    func name(_ l: AppLanguage) -> String { l == .nepali ? nameNe : nameEn }
    func unit(_ l: AppLanguage) -> String { (l == .nepali ? unitNe : unitEn) ?? "" }
    func summary(_ l: AppLanguage) -> String { (l == .nepali ? summaryNe : summaryEn) ?? "" }
    func questions(_ l: AppLanguage) -> [String] { l == .nepali ? questionsNe : questionsEn }
    func tips(_ l: AppLanguage) -> [String] { l == .nepali ? tipsNe : tipsEn }
}

struct BudgetTemplateLine: Codable, Hashable {
    var key: String
    var nameNe: String
    var nameEn: String
    var category: String?
    var planned: Int64
}

struct BudgetTemplate: Codable, Identifiable, Hashable {
    var id: String
    var nameNe: String
    var nameEn: String
    var guests: Int
    var total: Int64
    var lines: [BudgetTemplateLine]
    func name(_ l: AppLanguage) -> String { l == .nepali ? nameNe : nameEn }
}

struct RitualStage: Codable, Identifiable, Hashable {
    var id: String
    var ne: String
    var en: String
    func name(_ l: AppLanguage) -> String { l == .nepali ? ne : en }
}

struct RitualTask: Codable, Identifiable, Hashable {
    var id: String
    var stage: String
    var titleNe: String
    var titleEn: String
    var daysBefore: Int
}

struct RitualContent: Codable {
    var stages: [RitualStage]
    var tasks: [RitualTask]
}

enum ContentLoader {
    static func load<T: Decodable>(_ name: String, as type: T.Type) -> T? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}

// MARK: User data

struct Quote: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var category: String
    var vendorName: String
    var city: String = "kathmandu"
    var quotedPaisa: Int64 = 0
    var advancePaisa: Int64 = 0
    var contactNote: String = ""
    var includes: String = ""
    var booked: Bool = false
    var balancePaisa: Int64 { max(0, quotedPaisa - advancePaisa) }
}

struct BudgetLine: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var key: String = ""
    var nameNe: String
    var nameEn: String = ""
    var category: String = "other"
    var plannedPaisa: Int64 = 0
    var sortOrder: Int = 0
    func name(_ l: AppLanguage) -> String {
        if l == .nepali { return nameNe.isEmpty ? nameEn : nameNe }
        return nameEn.isEmpty ? nameNe : nameEn
    }
}

struct Expense: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var lineId: UUID
    var title: String
    var amountPaisa: Int64
    var epochDay: Int
}

struct ChecklistTask: Codable, Identifiable, Hashable {
    var id: String
    var stage: String
    var custom: Bool = false
    var titleNe: String = ""
    var titleEn: String = ""
    var done: Bool = false
    var sortOrder: Int = 0
}

enum GuestSide {
    static let bride = "bride"
    static let groom = "groom"
}

enum Rsvp {
    static let pending = "pending"
    static let yes = "yes"
    static let no = "no"
}

struct Guest: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var side: String = GuestSide.bride
    var headcount: Int = 1
    var invited: Bool = false
    var rsvp: String = Rsvp.pending
    var note: String = ""
}

struct WeddingProfile: Codable, Hashable {
    var brideName: String = ""
    var groomName: String = ""
    /// Days since 1970-01-01, or -1 if not set.
    var weddingEpochDay: Int = -1
    var city: String = "kathmandu"
    var guests: Int = 300
    var templateId: String = ""
}

struct WeddingData: Codable {
    var schemaVersion: Int = 1
    var appId: String = "com.sidhakura.weddingnepal"
    var exportedAtMillis: Int64 = 0
    var profile: WeddingProfile = WeddingProfile()
    var totalBudgetPaisa: Int64 = 0
    var quotes: [Quote] = []
    var budgetLines: [BudgetLine] = []
    var expenses: [Expense] = []
    var tasks: [ChecklistTask] = []
    var guests: [Guest] = []
}
