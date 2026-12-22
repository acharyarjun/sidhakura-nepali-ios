import Foundation
import SwiftUI

final class AcademyStore: ObservableObject {
    private enum Keys {
        static let languageMode = "sra_language_mode"
        static let completedLessons = "sra_completed_lessons"
        static let checkedChecklist = "sra_checked_checklist"
        static let quizBestScores = "sra_quiz_best_scores"
        static let storyDrafts = "sra_story_drafts"
        static let reporterName = "sra_reporter_name"
    }

    let modules: [CourseModule] = CurriculumData.modules
    let tips: [DailyTip] = CurriculumData.dailyTips
    let checklistCategories: [ChecklistCategory] = CurriculumData.checklistCategories
    let quizQuestions: [QuizQuestion] = CurriculumData.quizQuestions

    @Published var selectedTab: AppTab = .home
    @Published var tipOffset: Int = 0

    @Published var languageMode: LanguageMode {
        didSet {
            UserDefaults.standard.set(languageMode.rawValue, forKey: Keys.languageMode)
        }
    }

    @Published var completedLessonIDs: Set<String> {
        didSet {
            UserDefaults.standard.set(Array(completedLessonIDs), forKey: Keys.completedLessons)
        }
    }

    @Published var checkedChecklistIDs: Set<String> {
        didSet {
            UserDefaults.standard.set(Array(checkedChecklistIDs), forKey: Keys.checkedChecklist)
        }
    }

    @Published var quizBestScores: [String: Int] {
        didSet {
            UserDefaults.standard.set(quizBestScores, forKey: Keys.quizBestScores)
        }
    }

    @Published var drafts: [StoryDraft] {
        didSet {
            if let encoded = try? JSONEncoder().encode(drafts) {
                UserDefaults.standard.set(encoded, forKey: Keys.storyDrafts)
            }
        }
    }

    @Published var reporterName: String {
        didSet {
            UserDefaults.standard.set(reporterName, forKey: Keys.reporterName)
        }
    }

    init() {
        let savedLang = UserDefaults.standard.string(forKey: Keys.languageMode)
        self.languageMode = LanguageMode(rawValue: savedLang ?? "") ?? .bilingual

        let savedLessons = UserDefaults.standard.stringArray(forKey: Keys.completedLessons) ?? []
        self.completedLessonIDs = Set(savedLessons)

        let savedChecklist = UserDefaults.standard.stringArray(forKey: Keys.checkedChecklist) ?? []
        self.checkedChecklistIDs = Set(savedChecklist)

        let savedScores = UserDefaults.standard.dictionary(forKey: Keys.quizBestScores) as? [String: Int] ?? [:]
        self.quizBestScores = savedScores

        self.reporterName = UserDefaults.standard.string(forKey: Keys.reporterName) ?? ""

        if let data = UserDefaults.standard.data(forKey: Keys.storyDrafts),
           let decoded = try? JSONDecoder().decode([StoryDraft].self, from: data),
           !decoded.isEmpty {
            self.drafts = decoded
        } else {
            self.drafts = [
                StoryDraft(
                    headline: "स्थानीय खानेपानी आयोजना मर्मतमा ढिलाइ / Local Drinking Water Repair Delayed",
                    location: "पोखरा–१७, कास्की / Pokhara-17, Kaski",
                    fiveWOneH: "Who: वडा कार्यालय र उपभोक्ता समिति | What: पाइप मर्मत ४ दिनदेखि रोकिएको | When: मंसिर २८ देखि | Why: बजेट निकासा र सामग्री अभाव",
                    sources: "१. उपभोक्ता समिति अध्यक्ष (अन-रेकर्ड)\n२. वडा सचिवको आधिकारिक प्रतिक्रिया",
                    body: "वडा नं. १७ का करिब २२० घरधुरी चार दिनदेखि नियमित खानेपानीबाट वञ्चित छन्। दुवै पक्षको भनाइ र स्थलगत फोटो प्रमाण संकलन गरी समाचार तयार गरिँदैछ।"
                )
            ]
        }
    }

    // MARK: - Lesson Progress
    var totalLessons: Int {
        modules.reduce(0) { $0 + $1.lessons.count }
    }

    var completedLessonsCount: Int {
        completedLessonIDs.count
    }

    var lessonProgress: Double {
        guard totalLessons > 0 else { return 0 }
        return Double(completedLessonsCount) / Double(totalLessons)
    }

    func isLessonCompleted(_ lessonId: String) -> Bool {
        completedLessonIDs.contains(lessonId)
    }

    func toggleLessonCompleted(_ lessonId: String) {
        if completedLessonIDs.contains(lessonId) {
            completedLessonIDs.remove(lessonId)
        } else {
            completedLessonIDs.insert(lessonId)
        }
    }

    func completedCount(in module: CourseModule) -> Int {
        module.lessons.filter { completedLessonIDs.contains($0.id) }.count
    }

    var nextRecommendedLesson: (CourseModule, Lesson)? {
        for module in modules {
            for lesson in module.lessons {
                if !completedLessonIDs.contains(lesson.id) {
                    return (module, lesson)
                }
            }
        }
        if let firstModule = modules.first, let firstLesson = firstModule.lessons.first {
            return (firstModule, firstLesson)
        }
        return nil
    }

    // MARK: - Daily Tip
    var currentTip: DailyTip {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let idx = (dayOfYear + tipOffset) % max(tips.count, 1)
        return tips[idx]
    }

    func showNextTip() {
        tipOffset = (tipOffset + 1) % max(tips.count, 1)
    }

    // MARK: - Checklist
    var totalChecklistItems: Int {
        checklistCategories.reduce(0) { $0 + $1.items.count }
    }

    var checkedChecklistCount: Int {
        checkedChecklistIDs.count
    }

    var checklistProgress: Double {
        guard totalChecklistItems > 0 else { return 0 }
        return Double(checkedChecklistCount) / Double(totalChecklistItems)
    }

    func toggleChecklistItem(_ itemId: String) {
        if checkedChecklistIDs.contains(itemId) {
            checkedChecklistIDs.remove(itemId)
        } else {
            checkedChecklistIDs.insert(itemId)
        }
    }

    func resetChecklist() {
        checkedChecklistIDs.removeAll()
    }

    // MARK: - Drafts
    func upsertDraft(_ draft: StoryDraft) {
        var updated = draft
        updated.updatedAt = Date()
        if let idx = drafts.firstIndex(where: { $0.id == draft.id }) {
            drafts[idx] = updated
        } else {
            drafts.insert(updated, at: 0)
        }
    }

    func deleteDraft(_ draft: StoryDraft) {
        drafts.removeAll { $0.id == draft.id }
    }

    // MARK: - Quizzes & Certificate
    func questions(for moduleId: String) -> [QuizQuestion] {
        quizQuestions.filter { $0.moduleId == moduleId }
    }

    func bestScore(for moduleId: String) -> Int {
        quizBestScores[moduleId] ?? 0
    }

    func recordQuizScore(moduleId: String, score: Int) {
        let previous = quizBestScores[moduleId] ?? 0
        if score >= previous {
            quizBestScores[moduleId] = score
        }
    }

    var totalQuizQuestions: Int {
        quizQuestions.count
    }

    var totalBestQuizScore: Int {
        modules.reduce(0) { $0 + (quizBestScores[$1.id] ?? 0) }
    }

    var quizMasteryProgress: Double {
        guard totalQuizQuestions > 0 else { return 0 }
        return Double(totalBestQuizScore) / Double(totalQuizQuestions)
    }

    var passedModulesCount: Int {
        modules.filter { module in
            let total = questions(for: module.id).count
            guard total > 0 else { return false }
            let best = bestScore(for: module.id)
            return Double(best) / Double(total) >= 0.66
        }.count
    }

    var overallReadiness: Double {
        (lessonProgress * 0.5) + (quizMasteryProgress * 0.5)
    }

    var reporterRankEn: String {
        switch overallReadiness {
        case 0.85...: return "Sidhakura Certified Reporter"
        case 0.55..<0.85: return "Senior Field Correspondent"
        case 0.25..<0.55: return "Field Correspondent"
        default: return "Trainee Reporter"
        }
    }

    var reporterRankNe: String {
        switch overallReadiness {
        case 0.85...: return "सिधाकुरा प्रमाणित पत्रकार"
        case 0.55..<0.85: return "वरिष्ठ फिल्ड संवाददाता"
        case 0.25..<0.55: return "फिल्ड संवाददाता"
        default: return "प्रशिक्षार्थी पत्रकार"
        }
    }

    // MARK: - Bilingual Text Helper
    func text(en: String, ne: String) -> String {
        switch languageMode {
        case .bilingual:
            return "\(ne)\n\(en)"
        case .nepali:
            return ne
        case .english:
            return en
        }
    }

    func inlineText(en: String, ne: String) -> String {
        switch languageMode {
        case .bilingual:
            return "\(ne) · \(en)"
        case .nepali:
            return ne
        case .english:
            return en
        }
    }
}
