import Foundation
import SwiftUI

final class StudyStore: ObservableObject {
    @Published var language: AppLanguage {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: Keys.language) }
    }
    @Published var streakDays: Int {
        didSet { UserDefaults.standard.set(streakDays, forKey: Keys.streakDays) }
    }
    @Published var bookmarkedAffairIDs: Set<String> {
        didSet {
            UserDefaults.standard.set(Array(bookmarkedAffairIDs), forKey: Keys.bookmarks)
        }
    }
    @Published var quizResults: [QuizResult] {
        didSet {
            if let data = try? JSONEncoder().encode(quizResults) {
                UserDefaults.standard.set(data, forKey: Keys.quizResults)
            }
        }
    }
    @Published var dailySelectedOption: Int? {
        didSet {
            if let idx = dailySelectedOption {
                UserDefaults.standard.set(idx, forKey: Keys.dailyOption)
                UserDefaults.standard.set(Self.todayKey(), forKey: Keys.dailyDate)
            } else {
                UserDefaults.standard.removeObject(forKey: Keys.dailyOption)
            }
        }
    }

    private enum Keys {
        static let language = "loksewa.language"
        static let streakDays = "loksewa.streakDays"
        static let lastStudyDate = "loksewa.lastStudyDate"
        static let bookmarks = "loksewa.bookmarks"
        static let quizResults = "loksewa.quizResults"
        static let dailyOption = "loksewa.dailyOption"
        static let dailyDate = "loksewa.dailyDate"
    }

    init() {
        let savedLang = UserDefaults.standard.string(forKey: Keys.language) ?? AppLanguage.nepali.rawValue
        self.language = AppLanguage(rawValue: savedLang) ?? .nepali

        let savedStreak = UserDefaults.standard.integer(forKey: Keys.streakDays)
        self.streakDays = max(savedStreak, 1)

        let savedBookmarks = UserDefaults.standard.stringArray(forKey: Keys.bookmarks) ?? []
        self.bookmarkedAffairIDs = Set(savedBookmarks)

        if let data = UserDefaults.standard.data(forKey: Keys.quizResults),
           let decoded = try? JSONDecoder().decode([QuizResult].self, from: data) {
            self.quizResults = decoded
        } else {
            self.quizResults = []
        }

        let savedDailyDate = UserDefaults.standard.string(forKey: Keys.dailyDate)
        if savedDailyDate == Self.todayKey(),
           UserDefaults.standard.object(forKey: Keys.dailyOption) != nil {
            self.dailySelectedOption = UserDefaults.standard.integer(forKey: Keys.dailyOption)
        } else {
            self.dailySelectedOption = nil
        }

        recordStudyActivity()
    }

    func toggleLanguage() {
        language = (language == .nepali) ? .english : .nepali
    }

    func toggleBookmark(_ id: String) {
        if bookmarkedAffairIDs.contains(id) {
            bookmarkedAffairIDs.remove(id)
        } else {
            bookmarkedAffairIDs.insert(id)
        }
    }

    func isBookmarked(_ id: String) -> Bool {
        bookmarkedAffairIDs.contains(id)
    }

    func recordQuiz(set: QuizSet, score: Int) {
        let result = QuizResult(
            id: UUID().uuidString,
            setID: set.id,
            setTitleNe: set.title.ne,
            setTitleEn: set.title.en,
            score: score,
            total: set.questions.count,
            date: Date()
        )
        quizResults.insert(result, at: 0)
        recordStudyActivity()
    }

    func bestScore(for setID: String) -> QuizResult? {
        quizResults
            .filter { $0.setID == setID }
            .max(by: { $0.score < $1.score })
    }

    var totalQuestionsAnswered: Int {
        quizResults.reduce(0) { $0 + $1.total } + (dailySelectedOption == nil ? 0 : 1)
    }

    var totalCorrectAnswers: Int {
        let dailyCorrect = (dailySelectedOption == StudyData.dailyFeaturedQuestion.correctIndex) ? 1 : 0
        return quizResults.reduce(0) { $0 + $1.score } + dailyCorrect
    }

    var accuracyPercent: Int {
        guard totalQuestionsAnswered > 0 else { return 0 }
        return Int((Double(totalCorrectAnswers) / Double(totalQuestionsAnswered) * 100.0).rounded())
    }

    var completedSetCount: Int {
        Set(quizResults.map(\.setID)).count
    }

    func resetProgress() {
        quizResults = []
        bookmarkedAffairIDs = []
        dailySelectedOption = nil
        streakDays = 1
    }

    func recordStudyActivity() {
        let today = Self.todayKey()
        let last = UserDefaults.standard.string(forKey: Keys.lastStudyDate)
        if last == today { return }
        if let last, let lastDate = Self.dateFormatter.date(from: last),
           let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date()),
           Self.dateFormatter.string(from: yesterday) == Self.dateFormatter.string(from: lastDate) {
            streakDays += 1
        } else if last == nil {
            streakDays = max(streakDays, 1)
        } else {
            streakDays = 1
        }
        UserDefaults.standard.set(today, forKey: Keys.lastStudyDate)
    }

    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.calendar = Calendar(identifier: .gregorian)
        df.dateFormat = "yyyy-MM-dd"
        return df
    }()

    private static func todayKey() -> String {
        dateFormatter.string(from: Date())
    }
}
