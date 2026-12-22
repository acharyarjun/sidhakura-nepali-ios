import Foundation

enum SubjectID: String, CaseIterable, Codable, Identifiable {
    case math
    case science
    case english
    case social
    case nepali
    case optMath

    var id: String { rawValue }
}

struct FormulaNote: Identifiable, Hashable {
    let id: String
    let title: String
    let body: String
}

struct SEEQuestion: Identifiable, Hashable {
    let id: String
    let subjectId: SubjectID
    let chapterId: String
    let promptEn: String
    let promptNp: String
    let options: [String]
    let correctIndex: Int
    let explanation: String
}

struct Chapter: Identifiable, Hashable {
    let id: String
    let subjectId: SubjectID
    let titleEn: String
    let titleNp: String
    let formulaNotes: [FormulaNote]
    let questions: [SEEQuestion]
}

struct SubjectInfo: Identifiable, Hashable {
    let id: SubjectID
    let titleEn: String
    let titleNp: String
    let shortTitle: String
    let iconName: String
    let accentKey: String
    let chapters: [Chapter]

    var allQuestions: [SEEQuestion] {
        chapters.flatMap { $0.questions }
    }
}

struct ModelTestSet: Identifiable, Hashable {
    let id: String
    let titleEn: String
    let titleNp: String
    let subtitle: String
    let durationMinutes: Int
    let difficulty: String
    let questionIds: [String]
}

struct ModelTestResult: Identifiable, Codable, Hashable {
    let id: UUID
    let setId: String
    let setTitle: String
    let score: Int
    let total: Int
    let durationSeconds: Int
    let date: Date

    var percentage: Double {
        guard total > 0 else { return 0 }
        return Double(score) / Double(total)
    }

    var seeGrade: String {
        let pct = percentage * 100
        switch pct {
        case 90...100: return "A+"
        case 80..<90: return "A"
        case 70..<80: return "B+"
        case 60..<70: return "B"
        case 50..<60: return "C+"
        case 40..<50: return "C"
        case 35..<40: return "D"
        default: return "NG"
        }
    }
}
