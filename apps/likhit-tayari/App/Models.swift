import Foundation

enum AppLang: String, Codable, CaseIterable {
    case ne = "NE"
    case en = "EN"
}

enum VehicleTrack: String, Codable, CaseIterable, Identifiable {
    case ak = "AK"
    case b = "B"

    var id: String { rawValue }

    func title(_ lang: AppLang) -> String {
        switch self {
        case .ak: return lang == .ne ? "वर्ग A / K" : "Category A / K"
        case .b: return lang == .ne ? "वर्ग B" : "Category B"
        }
    }

    func subtitle(_ lang: AppLang) -> String {
        switch self {
        case .ak: return lang == .ne ? "मोटरसाइकल / स्कुटर / मोपेड" : "Motorcycle / Scooter / Moped"
        case .b: return lang == .ne ? "कार / जीप / डेलिभरी भ्यान" : "Car / Jeep / Delivery Van"
        }
    }
}

enum TopicType: String, Codable, CaseIterable, Identifiable {
    case rules
    case signs
    case mechanical
    case safety
    case fines

    var id: String { rawValue }

    func title(_ lang: AppLang) -> String {
        switch self {
        case .rules: return lang == .ne ? "ट्राफिक नियम र कानून" : "Traffic Rules & Regulations"
        case .signs: return lang == .ne ? "ट्राफिक चिन्ह र संकेत" : "Road Signs & Signals"
        case .mechanical: return lang == .ne ? "सवारी यान्त्रिक ज्ञान" : "Vehicle Mechanical Knowledge"
        case .safety: return lang == .ne ? "सुरक्षित चालन र प्राथमिक उपचार" : "Safe Driving & First Aid"
        case .fines: return lang == .ne ? "जरिवाना, लाइसेन्स र ऐन" : "Fines, Penalties & Licensing"
        }
    }
}

struct Question: Codable, Identifiable, Hashable {
    let id: String
    let topic: String
    let category: String
    let questionNe: String
    let questionEn: String
    let optionsNe: [String]
    let optionsEn: [String]
    let correctIndex: Int
    let explanationNe: String
    let explanationEn: String

    var topicType: TopicType {
        TopicType(rawValue: topic) ?? .rules
    }

    func text(_ lang: AppLang) -> String { lang == .ne ? questionNe : questionEn }
    func options(_ lang: AppLang) -> [String] { lang == .ne ? optionsNe : optionsEn }
    func explanation(_ lang: AppLang) -> String { lang == .ne ? explanationNe : explanationEn }
    func matchesTrack(_ track: VehicleTrack) -> Bool { category == "ALL" || category == track.rawValue }
}

struct TrafficSign: Codable, Identifiable, Hashable {
    let id: String
    let category: String
    let shape: String
    let symbol: String
    let nameNe: String
    let nameEn: String
    let descNe: String
    let descEn: String

    func name(_ lang: AppLang) -> String { lang == .ne ? nameNe : nameEn }
    func desc(_ lang: AppLang) -> String { lang == .ne ? descNe : descEn }
}

struct LikhitRulesInfo: Codable {
    let totalQuestions: Int
    let marksPerQuestion: Int
    let totalMarks: Int
    let passMarks: Int
    let durationMinutes: Int
    let retrialAttempts: Int
    let retrialWindowDays: Int
    let summaryNe: String
    let summaryEn: String
}

struct BilingualItem: Codable, Identifiable {
    var id: String { en }
    let ne: String
    let en: String
    func text(_ lang: AppLang) -> String { lang == .ne ? ne : en }
}

struct TrialStage: Codable, Identifiable {
    let id: String
    let titleNe: String
    let titleEn: String
    let maxMarks: Int
    let deductionsNe: [String]
    let deductionsEn: [String]
    let tipNe: String
    let tipEn: String
}

struct TrialGuide: Codable {
    let passScore: Int
    let totalScore: Int
    let likhitRules: LikhitRulesInfo
    let documentsChecklist: [BilingualItem]
    let categoryAK: [TrialStage]
    let categoryB: [TrialStage]
}

struct MockExamResult {
    let totalQuestions: Int
    let correctCount: Int
    let marks: Int
    let maxMarks: Int
    let passed: BooleanAlias
    let wrongIds: [String]
}

typealias BooleanAlias = Bool
