import Foundation

enum AppLanguage: String, CaseIterable {
    case ne = "NE"
    case en = "EN"
}

enum ServiceCategory: String, CaseIterable, Identifiable {
    case all = "ALL"
    case identity = "IDENTITY"
    case travel = "TRAVEL"
    case taxBiz = "TAX_BIZ"
    case wardLand = "WARD_LAND"

    var id: String { rawValue }

    func label(_ lang: AppLanguage) -> String {
        switch self {
        case .all: return lang == .ne ? "सबै" : "All"
        case .identity: return lang == .ne ? "परिचय र नागरिकता" : "Identity"
        case .travel: return lang == .ne ? "राहदानी र विदेश" : "Travel & Abroad"
        case .taxBiz: return lang == .ne ? "कर र यातायात" : "Tax & Transport"
        case .wardLand: return lang == .ne ? "वडा र जग्गा" : "Ward & Land"
        }
    }
}

struct BiText: Hashable {
    let en: String
    let ne: String
    func get(_ lang: AppLanguage) -> String { lang == .ne ? ne : en }
}

struct ChecklistDocument: Identifiable, Hashable {
    let id: String
    let title: BiText
    let note: BiText
}

struct OfficialPortal: Identifiable, Hashable {
    var id: String { url }
    let label: BiText
    let url: String
}

struct GovService: Identifiable, Hashable {
    let id: String
    let category: ServiceCategory
    let iconKey: String
    let popular: Bool
    let title: BiText
    let subtitle: BiText
    let summary: BiText
    let office: BiText
    let fee: BiText
    let timeline: BiText
    let documents: [ChecklistDocument]
    let steps: [BiText]
    let mistakes: [BiText]
    let portals: [OfficialPortal]

    var sfSymbol: String {
        switch iconKey {
        case "badge": return "person.text.rectangle.fill"
        case "copy": return "doc.on.doc.fill"
        case "family": return "person.2.fill"
        case "fingerprint": return "touchid"
        case "passport": return "globe.asia.australia.fill"
        case "tax": return "creditcard.fill"
        case "car": return "car.fill"
        case "vital": return "doc.badge.plus"
        case "land": return "map.fill"
        case "ward": return "building.columns.fill"
        case "shield": return "checkmark.shield.fill"
        case "work": return "briefcase.fill"
        case "school": return "graduationcap.fill"
        case "business": return "building.2.fill"
        case "vote": return "checkmark.seal.fill"
        case "heart": return "heart.text.square.fill"
        default: return "doc.text.fill"
        }
    }
}
