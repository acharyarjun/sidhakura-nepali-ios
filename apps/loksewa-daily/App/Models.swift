import Foundation

enum AppLanguage: String, CaseIterable, Codable {
    case nepali = "ne"
    case english = "en"

    var shortLabel: String {
        switch self {
        case .nepali: return "नेपाली"
        case .english: return "EN"
        }
    }

    var toggleLabel: String {
        switch self {
        case .nepali: return "EN"
        case .english: return "नेपाली"
        }
    }
}

struct BilingualText: Codable, Hashable {
    let ne: String
    let en: String

    func value(_ lang: AppLanguage) -> String {
        lang == .nepali ? ne : en
    }
}

enum AffairCategory: String, CaseIterable, Identifiable, Codable {
    case nepal
    case economy
    case constitution
    case international

    var id: String { rawValue }

    var title: BilingualText {
        switch self {
        case .nepal:
            return BilingualText(ne: "नेपाल", en: "Nepal")
        case .economy:
            return BilingualText(ne: "अर्थतन्त्र", en: "Economy")
        case .constitution:
            return BilingualText(ne: "संविधान/प्रशासन", en: "Constitution & Admin")
        case .international:
            return BilingualText(ne: "अन्तर्राष्ट्रिय", en: "International")
        }
    }

    var icon: String {
        switch self {
        case .nepal: return "mountain.2.fill"
        case .economy: return "chart.line.uptrend.xyaxis"
        case .constitution: return "building.columns.fill"
        case .international: return "globe.asia.australia.fill"
        }
    }
}

struct CurrentAffairItem: Identifiable, Hashable {
    let id: String
    let category: AffairCategory
    let date: BilingualText
    let title: BilingualText
    let summary: BilingualText
    let examTip: BilingualText
}

enum ExamLevel: String, CaseIterable, Identifiable, Codable {
    case kharidar
    case nayabSubba
    case sectionOfficer

    var id: String { rawValue }

    var title: BilingualText {
        switch self {
        case .kharidar:
            return BilingualText(ne: "खरिदार", en: "Kharidar")
        case .nayabSubba:
            return BilingualText(ne: "नायब सुब्बा", en: "Nayab Subba")
        case .sectionOfficer:
            return BilingualText(ne: "शाखा अधिकृत", en: "Section Officer")
        }
    }

    var subtitle: BilingualText {
        switch self {
        case .kharidar:
            return BilingualText(ne: "राजपत्र अनङ्कित द्वितीय श्रेणी", en: "Non-Gazetted 2nd Class")
        case .nayabSubba:
            return BilingualText(ne: "राजपत्र अनङ्कित प्रथम श्रेणी", en: "Non-Gazetted 1st Class")
        case .sectionOfficer:
            return BilingualText(ne: "राजपत्राङ्कित तृतीय श्रेणी", en: "Gazetted 3rd Class")
        }
    }
}

struct QuizQuestion: Identifiable, Hashable {
    let id: String
    let prompt: BilingualText
    let options: [BilingualText]
    let correctIndex: Int
    let explanation: BilingualText
    let tag: BilingualText
}

struct QuizSet: Identifiable, Hashable {
    let id: String
    let level: ExamLevel
    let isPastSet: Bool
    let title: BilingualText
    let subtitle: BilingualText
    let yearLabel: BilingualText
    let questions: [QuizQuestion]
}

struct QuizResult: Identifiable, Codable, Hashable {
    let id: String
    let setID: String
    let setTitleNe: String
    let setTitleEn: String
    let score: Int
    let total: Int
    let date: Date

    var percent: Int {
        guard total > 0 else { return 0 }
        return Int((Double(score) / Double(total) * 100.0).rounded())
    }
}
