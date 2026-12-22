import Foundation

enum AppLanguage: String, Codable { case ne = "NE", en = "EN" }

struct Lookup: Decodable, Identifiable, Hashable {
    let id: String
    let en: String
    let ne: String
    let emoji: String?
    func name(_ lang: AppLanguage) -> String { lang == .ne ? ne : en }
}

struct SchemaFile: Decodable {
    let crops: [Lookup]
    let parts: [Lookup]
    let types: [Lookup]
    let tags: [Lookup]
}

struct Problem: Decodable, Identifiable, Hashable {
    let id: String
    let crop: String
    let type: String
    let nameNe: String
    let nameEn: String
    let scientific: String
    let parts: [String]
    let tags: [String]
    let severity: String
    let symptomsNe: [String]
    let symptomsEn: [String]
    let lookAlikeNe: String
    let lookAlikeEn: String
    let organicNe: [String]
    let organicEn: [String]
    let chemNe: String
    let chemEn: String
    let dose: Double
    let doseUnit: String
    let phiDays: Int
    let altNe: String
    let altEn: String
    let prevTeraiNe: String
    let prevTeraiEn: String
    let prevHillsNe: String
    let prevHillsEn: String
    let prevHighNe: String
    let prevHighEn: String

    func name(_ lang: AppLanguage) -> String { lang == .ne ? nameNe : nameEn }
    func symptoms(_ lang: AppLanguage) -> [String] { lang == .ne ? symptomsNe : symptomsEn }
    func lookAlike(_ lang: AppLanguage) -> String { lang == .ne ? lookAlikeNe : lookAlikeEn }
    func organic(_ lang: AppLanguage) -> [String] { lang == .ne ? organicNe : organicEn }
    func chem(_ lang: AppLanguage) -> String { lang == .ne ? chemNe : chemEn }
    func alt(_ lang: AppLanguage) -> String { lang == .ne ? altNe : altEn }

    var searchText: String {
        ([nameNe, nameEn, scientific] + symptomsNe + symptomsEn).joined(separator: " ").lowercased()
    }
}

struct MonthInfo: Decodable, Hashable {
    let ne: String
    let en: String
    let approx: String?
}

struct CalendarEntry: Decodable, Hashable {
    let crop: String
    let zone: String
    let monthsNe: String
    let monthsEn: String
    let activityNe: String
    let activityEn: String
}

struct CalendarFile: Decodable {
    let months: [MonthInfo]
    let entries: [CalendarEntry]
}

struct Remedy: Decodable, Identifiable, Hashable {
    let id: String
    let nameNe: String
    let nameEn: String
    let stepsNe: [String]
    let stepsEn: [String]
    let useNe: String
    let useEn: String
}

struct LandUnit: Decodable, Identifiable, Hashable {
    let id: String
    let ne: String
    let en: String
    let m2: Double
}

struct GuidesFile: Decodable {
    let remedies: [Remedy]
    let ppeNe: [String]
    let ppeEn: [String]
    let units: [LandUnit]
    let disclaimerNe: String
    let disclaimerEn: String
}

struct Diagnosis: Identifiable {
    let problem: Problem
    let matchPercent: Int
    let matchedTags: [String]
    var id: String { problem.id }
}

struct FieldLogEntry: Codable, Identifiable, Hashable {
    var id: String = UUID().uuidString
    var date: Date = Date()
    var cropId: String
    var problemId: String?
    var symptoms: [String] = []
    var notes: String = ""
    var treatment: String = ""
    var photoFile: String?
}

enum DiagnosisEngine {
    static func forCrop(_ problems: [Problem], cropId: String?) -> [Problem] {
        guard let c = cropId else { return problems }
        return problems.filter { $0.crop == c || $0.crop == "general" }
    }

    static func tagsForCrop(tags: [Lookup], problems: [Problem], cropId: String?, part: String?) -> [String] {
        let probs = forCrop(problems, cropId: cropId).filter { p in
            guard let part = part, part != "whole" else { return true }
            return p.parts.contains(part) || p.parts.contains("whole")
        }
        let used = Set(probs.flatMap { $0.tags })
        return tags.map { $0.id }.filter { used.contains($0) }
    }

    static func diagnose(tags: [Lookup], problems: [Problem], cropId: String?, part: String?, observed: Set<String>) -> [Diagnosis] {
        if observed.isEmpty { return [] }
        var out: [Diagnosis] = []
        for p in forCrop(problems, cropId: cropId) {
            let known = Set(p.tags)
            let matched = observed.intersection(known)
            if matched.isEmpty { continue }
            let precision = Double(matched.count) / Double(observed.count)
            let recall = Double(matched.count) / Double(known.count)
            let f1 = 2 * precision * recall / (precision + recall)
            var partScore = 0.5
            if let part = part, part != "whole" {
                if p.parts.contains(part) { partScore = 1.0 }
                else if p.parts.contains("whole") { partScore = 0.6 }
                else { partScore = 0.0 }
            }
            var score = 0.8 * f1 + 0.2 * partScore
            if let c = cropId, p.crop == "general", c != "paddy" { score *= 0.9 }
            let pct = min(99, max(1, Int((score * 100).rounded())))
            let ordered = tags.map { $0.id }.filter { matched.contains($0) }
            out.append(Diagnosis(problem: p, matchPercent: pct, matchedTags: ordered))
        }
        return out.sorted {
            if $0.matchPercent != $1.matchPercent { return $0.matchPercent > $1.matchPercent }
            return $0.matchedTags.count > $1.matchedTags.count
        }
    }

    static func search(_ problems: [Problem], query: String, cropId: String?, type: String?) -> [Problem] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return problems.filter { p in
            (cropId == nil || p.crop == cropId) && (type == nil || p.type == type) && (q.isEmpty || p.searchText.contains(q))
        }
    }
}

enum SprayCalculator {
    static func fromArea(area: Double, unit: LandUnit, waterPerRopani: Double, dosePerLitre: Double, tankL: Double) -> (m2: Double, water: Double, tanks: Double, product: Double) {
        let m2 = max(0, area) * unit.m2
        let water = m2 / 508.72 * max(0, waterPerRopani)
        let t = tankL > 0 ? water / tankL : 0
        return (m2, water, t, water * max(0, dosePerLitre))
    }

    static func fromTanks(tanks: Double, tankL: Double, dosePerLitre: Double) -> (water: Double, product: Double) {
        let water = max(0, tanks) * max(0, tankL)
        return (water, water * max(0, dosePerLitre))
    }

    static func jholmol(total: Double, waterParts: Double) -> (jholmol: Double, water: Double) {
        let ratio = max(0, waterParts) + 1
        let j = max(0, total) / ratio
        return (j, max(0, total) - j)
    }
}

func parseNum(_ s: String) -> Double {
    let map: [Character: Character] = ["०":"0","१":"1","२":"2","३":"3","४":"4","५":"5","६":"6","७":"7","८":"8","९":"9", ",": "."]
    let converted = String(s.map { map[$0] ?? $0 })
    return Double(converted.trimmingCharacters(in: .whitespaces)) ?? 0
}

func fmt(_ v: Double) -> String {
    if v == v.rounded() && abs(v) < 1e15 { return String(Int(v)) }
    return String(format: "%.2f", v)
}
