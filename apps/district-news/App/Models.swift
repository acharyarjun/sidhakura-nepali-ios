import Foundation
import SwiftUI

enum AppLanguage: String, Codable { case ne = "NE", en = "EN" }

enum FontSize: String, CaseIterable, Codable {
    case small, medium, large, xlarge
    var scale: CGFloat {
        switch self {
        case .small: return 0.88
        case .medium: return 1.0
        case .large: return 1.16
        case .xlarge: return 1.32
        }
    }
    func label(_ lang: AppLanguage) -> String {
        let ne = lang == .ne
        switch self {
        case .small: return ne ? "सानो" : "Small"
        case .medium: return ne ? "मध्यम" : "Medium"
        case .large: return ne ? "ठूलो" : "Large"
        case .xlarge: return ne ? "धेरै ठूलो" : "Extra large"
        }
    }
}

enum ThemeMode: String, CaseIterable, Codable { case system, light, dark }

struct Province: Codable, Identifiable, Hashable {
    let id: String
    let ne: String
    let en: String
    let number: Int
    let hqNe: String
    let hqEn: String
    let districts: [String]
    enum CodingKeys: String, CodingKey {
        case id, ne, en, number, districts
        case hqNe = "hq_ne"
        case hqEn = "hq_en"
    }
    func name(_ lang: AppLanguage) -> String { lang == .ne ? ne + " प्रदेश" : en + " Province" }
    func hq(_ lang: AppLanguage) -> String { lang == .ne ? hqNe : hqEn }
}

struct District: Codable, Identifiable, Hashable {
    let id: String
    let ne: String
    let en: String
    let province: String
    let hqNe: String
    let hqEn: String
    let localLevels: Int
    let areaKm2: Int
    let keywords: [String]
    enum CodingKeys: String, CodingKey {
        case id, ne, en, province, keywords
        case hqNe = "hq_ne"
        case hqEn = "hq_en"
        case localLevels = "local_levels"
        case areaKm2 = "area_km2"
    }
    func name(_ lang: AppLanguage) -> String { lang == .ne ? ne : en }
    func hq(_ lang: AppLanguage) -> String { lang == .ne ? hqNe : hqEn }

    func matches(_ query: String) -> Bool {
        let q = TextNorm.normalize(query.trimmingCharacters(in: .whitespacesAndNewlines))
        if q.isEmpty { return true }
        let ql = q.lowercased()
        return TextNorm.normalize(ne).contains(q) || en.lowercased().contains(ql) ||
            TextNorm.normalize(hqNe).contains(q) || hqEn.lowercased().contains(ql) ||
            keywords.contains { TextNorm.normalize($0).lowercased().contains(ql) }
    }
}

struct DirectoryFile: Codable {
    let provinces: [Province]
    let districts: [District]
}

struct Directory {
    let provinces: [Province]
    let districts: [District]
    let districtById: [String: District]
    let provinceById: [String: Province]

    init(_ file: DirectoryFile) {
        provinces = file.provinces
        districts = file.districts
        districtById = Dictionary(uniqueKeysWithValues: file.districts.map { ($0.id, $0) })
        provinceById = Dictionary(uniqueKeysWithValues: file.provinces.map { ($0.id, $0) })
    }

    func districts(of provinceId: String) -> [District] { districts.filter { $0.province == provinceId } }
}

struct Story: Codable, Identifiable, Hashable {
    let id: Int
    var title: String
    var summary: String
    var body: [String]
    var url: String
    var image: String
    var category: String
    var dateBs: String
    var published: String
    var dateline: String
    var districts: [String]
    var provinces: [String]
    var scope: String
    var video: Bool

    enum CodingKeys: String, CodingKey {
        case id, title, summary, body, url, image, category, published, dateline, districts, provinces, scope, video
        case dateBs = "date_bs"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(Int.self, forKey: .id)
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
        summary = try c.decodeIfPresent(String.self, forKey: .summary) ?? ""
        body = try c.decodeIfPresent([String].self, forKey: .body) ?? []
        url = try c.decodeIfPresent(String.self, forKey: .url) ?? "https://www.sidhakura.com/detail/\(id)"
        image = try c.decodeIfPresent(String.self, forKey: .image) ?? ""
        category = try c.decodeIfPresent(String.self, forKey: .category) ?? ""
        dateBs = try c.decodeIfPresent(String.self, forKey: .dateBs) ?? ""
        published = try c.decodeIfPresent(String.self, forKey: .published) ?? ""
        dateline = try c.decodeIfPresent(String.self, forKey: .dateline) ?? ""
        districts = try c.decodeIfPresent([String].self, forKey: .districts) ?? []
        provinces = try c.decodeIfPresent([String].self, forKey: .provinces) ?? []
        scope = try c.decodeIfPresent(String.self, forKey: .scope) ?? "local"
        video = try c.decodeIfPresent(Bool.self, forKey: .video) ?? false
    }

    init(id: Int, title: String, summary: String, body: [String], url: String, image: String, category: String,
         dateBs: String, published: String, dateline: String, districts: [String], provinces: [String], national: Bool, video: Bool) {
        self.id = id; self.title = title; self.summary = summary; self.body = body; self.url = url; self.image = image
        self.category = category; self.dateBs = dateBs; self.published = published; self.dateline = dateline
        self.districts = districts; self.provinces = provinces; self.scope = national ? "national" : "local"; self.video = video
    }

    var national: Bool { scope == "national" }
    var hasBody: Bool { !body.isEmpty }
}

struct SnapshotFile: Codable { let stories: [Story] }

enum TextNorm {
    static func normalize(_ s: String) -> String {
        s.replacingOccurrences(of: "\u{200d}", with: "")
            .replacingOccurrences(of: "\u{200c}", with: "")
            .replacingOccurrences(of: "\u{00a0}", with: " ")
    }

    static let neDigits: [Character] = ["०", "१", "२", "३", "४", "५", "६", "७", "८", "९"]

    static func toNepaliDigits(_ s: String) -> String {
        String(s.map { c -> Character in
            if let d = c.wholeNumberValue, c.isASCII, c.isNumber { return neDigits[d] }
            return c
        })
    }

    static func num(_ n: Int, _ lang: AppLanguage) -> String { num(String(n), lang) }
    static func num(_ s: String, _ lang: AppLanguage) -> String { lang == .ne ? toNepaliDigits(s) : s }

    static func grouped(_ n: Int) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale(identifier: "en_US")
        return f.string(from: NSNumber(value: n)) ?? String(n)
    }
}

enum DNTheme {
    static let navy = Color(red: 15 / 255, green: 31 / 255, blue: 61 / 255)
    static let crimson = Color(red: 200 / 255, green: 16 / 255, blue: 46 / 255)
    static let gold = Color(red: 224 / 255, green: 165 / 255, blue: 38 / 255)
    static var card: Color { Color(UIColor.secondarySystemGroupedBackground) }
    static var background: Color { Color(UIColor.systemGroupedBackground) }
}

struct Helpline: Identifiable {
    let ne: String
    let en: String
    let number: String
    var id: String { number }
}

let helplines: [Helpline] = [
    Helpline(ne: "नेपाल प्रहरी", en: "Nepal Police", number: "100"),
    Helpline(ne: "दमकल (आगलागी)", en: "Fire brigade", number: "101"),
    Helpline(ne: "एम्बुलेन्स", en: "Ambulance", number: "102"),
    Helpline(ne: "ट्राफिक प्रहरी", en: "Traffic Police", number: "103"),
    Helpline(ne: "बाल हेल्पलाइन", en: "Child Helpline", number: "1098"),
    Helpline(ne: "महिला हिंसाविरुद्ध हेल्पलाइन", en: "Women's helpline", number: "1145"),
    Helpline(ne: "पर्यटक प्रहरी", en: "Tourist Police", number: "1144"),
    Helpline(ne: "विपद् हटलाइन (राष्ट्रिय विपद् जोखिम न्यूनीकरण)", en: "Disaster hotline (NDRRMA)", number: "1234")
]
