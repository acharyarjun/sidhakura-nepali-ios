import Foundation

enum LanguageMode: String, CaseIterable, Identifiable, Codable {
    case bilingual
    case nepali
    case english

    var id: String { rawValue }

    var shortLabel: String {
        switch self {
        case .bilingual: return "नेपाली + EN"
        case .nepali: return "नेपाली"
        case .english: return "English"
        }
    }
}

enum AppTab: Int, CaseIterable, Hashable {
    case home = 0
    case modules = 1
    case fieldKit = 2
    case quiz = 3
}

struct LessonSection: Identifiable, Hashable {
    let id: String
    let headingEn: String
    let headingNe: String
    let bodyEn: String
    let bodyNe: String
}

struct Lesson: Identifiable, Hashable {
    let id: String
    let moduleId: String
    let number: Int
    let titleEn: String
    let titleNe: String
    let durationMinutes: Int
    let summaryEn: String
    let summaryNe: String
    let sections: [LessonSection]
    let doItemEn: String
    let doItemNe: String
    let dontItemEn: String
    let dontItemNe: String
}

struct CourseModule: Identifiable, Hashable {
    let id: String
    let number: Int
    let icon: String
    let accentName: String
    let titleEn: String
    let titleNe: String
    let subtitleEn: String
    let subtitleNe: String
    let levelEn: String
    let levelNe: String
    let lessons: [Lesson]
}

struct DailyTip: Identifiable, Hashable {
    let id: String
    let categoryEn: String
    let categoryNe: String
    let textEn: String
    let textNe: String
}

struct ChecklistItem: Identifiable, Hashable {
    let id: String
    let titleEn: String
    let titleNe: String
    let detailEn: String
    let detailNe: String
}

struct ChecklistCategory: Identifiable, Hashable {
    let id: String
    let titleEn: String
    let titleNe: String
    let icon: String
    let items: [ChecklistItem]
}

struct StoryDraft: Identifiable, Codable, Equatable {
    let id: UUID
    var headline: String
    var location: String
    var fiveWOneH: String
    var sources: String
    var body: String
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        headline: String,
        location: String,
        fiveWOneH: String,
        sources: String,
        body: String,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.headline = headline
        self.location = location
        self.fiveWOneH = fiveWOneH
        self.sources = sources
        self.body = body
        self.updatedAt = updatedAt
    }
}

struct QuizQuestion: Identifiable, Hashable {
    let id: String
    let moduleId: String
    let promptEn: String
    let promptNe: String
    let optionsEn: [String]
    let optionsNe: [String]
    let correctIndex: Int
    let explanationEn: String
    let explanationNe: String
}
