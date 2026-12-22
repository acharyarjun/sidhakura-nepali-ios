import Foundation
import SwiftUI

@MainActor
final class StudyStore: ObservableObject {
    private enum Keys {
        static let correctIds = "see_correct_ids_v1"
        static let wrongIds = "see_wrong_ids_v1"
        static let bookmarkedIds = "see_bookmarked_ids_v1"
        static let testHistory = "see_test_history_v1"
        static let streakDays = "see_streak_days_v1"
        static let lastPracticeDate = "see_last_practice_date_v1"
        static let dailyCount = "see_daily_count_v1"
    }

    @Published var correctIds: Set<String> = []
    @Published var wrongIds: Set<String> = []
    @Published var bookmarkedIds: Set<String> = []
    @Published var testHistory: [ModelTestResult] = []
    @Published var streakDays: Int = 1
    @Published var dailyCompletedCount: Int = 0

    let dailyGoal: Int = 6

    init() {
        load()
    }

    private func todayKey() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    private func load() {
        let ud = UserDefaults.standard
        if let arr = ud.stringArray(forKey: Keys.correctIds) {
            correctIds = Set(arr)
        }
        if let arr = ud.stringArray(forKey: Keys.wrongIds) {
            wrongIds = Set(arr)
        }
        if let arr = ud.stringArray(forKey: Keys.bookmarkedIds) {
            bookmarkedIds = Set(arr)
        }
        if let data = ud.data(forKey: Keys.testHistory),
           let decoded = try? JSONDecoder().decode([ModelTestResult].self, from: data) {
            testHistory = decoded
        }
        let savedStreak = ud.integer(forKey: Keys.streakDays)
        streakDays = max(savedStreak, 1)

        let lastDate = ud.string(forKey: Keys.lastPracticeDate)
        if lastDate == todayKey() {
            dailyCompletedCount = ud.integer(forKey: Keys.dailyCount)
        } else {
            dailyCompletedCount = 0
        }
    }

    private func save() {
        let ud = UserDefaults.standard
        ud.set(Array(correctIds), forKey: Keys.correctIds)
        ud.set(Array(wrongIds), forKey: Keys.wrongIds)
        ud.set(Array(bookmarkedIds), forKey: Keys.bookmarkedIds)
        if let data = try? JSONEncoder().encode(testHistory) {
            ud.set(data, forKey: Keys.testHistory)
        }
        ud.set(streakDays, forKey: Keys.streakDays)
        ud.set(dailyCompletedCount, forKey: Keys.dailyCount)
    }

    func recordAnswer(questionId: String, isCorrect: Bool) {
        if isCorrect {
            correctIds.insert(questionId)
            wrongIds.remove(questionId)
        } else {
            wrongIds.insert(questionId)
            correctIds.remove(questionId)
        }
        registerPracticeActivity()
        save()
    }

    func toggleBookmark(questionId: String) {
        if bookmarkedIds.contains(questionId) {
            bookmarkedIds.remove(questionId)
        } else {
            bookmarkedIds.insert(questionId)
        }
        save()
    }

    func isBookmarked(_ questionId: String) -> Bool {
        bookmarkedIds.contains(questionId)
    }

    func saveModelTestResult(_ result: ModelTestResult) {
        testHistory.insert(result, at: 0)
        if testHistory.count > 30 {
            testHistory = Array(testHistory.prefix(30))
        }
        registerPracticeActivity()
        save()
    }

    private func registerPracticeActivity() {
        let ud = UserDefaults.standard
        let today = todayKey()
        let last = ud.string(forKey: Keys.lastPracticeDate)
        if last != today {
            if let lastStr = last, !lastStr.isEmpty {
                streakDays += 1
            }
            ud.set(today, forKey: Keys.lastPracticeDate)
            dailyCompletedCount = 1
        } else {
            dailyCompletedCount += 1
        }
    }

    func mastery(for subjectId: SubjectID) -> Double {
        guard let subject = QuestionBank.subject(for: subjectId) else { return 0 }
        let total = subject.allQuestions.count
        guard total > 0 else { return 0 }
        let mastered = subject.allQuestions.filter { correctIds.contains($0.id) }.count
        return Double(mastered) / Double(total)
    }

    func accuracy(for subjectId: SubjectID) -> Double {
        guard let subject = QuestionBank.subject(for: subjectId) else { return 0 }
        let ids = Set(subject.allQuestions.map(\.id))
        let right = ids.intersection(correctIds).count
        let wrong = ids.intersection(wrongIds).count
        let attempted = right + wrong
        guard attempted > 0 else { return 0 }
        return Double(right) / Double(attempted)
    }

    func attemptedCount(for subjectId: SubjectID) -> Int {
        guard let subject = QuestionBank.subject(for: subjectId) else { return 0 }
        let ids = Set(subject.allQuestions.map(\.id))
        return ids.intersection(correctIds).count + ids.intersection(wrongIds).count
    }

    var overallAccuracy: Double {
        let total = correctIds.count + wrongIds.count
        guard total > 0 else { return 0 }
        return Double(correctIds.count) / Double(total)
    }

    var totalAttempted: Int {
        correctIds.count + wrongIds.count
    }

    var weakChapters: [(SubjectInfo, Chapter, Double)] {
        var rows: [(SubjectInfo, Chapter, Double)] = []
        for subject in QuestionBank.subjects {
            for chapter in subject.chapters {
                let total = chapter.questions.count
                guard total > 0 else { continue }
                let mastered = chapter.questions.filter { correctIds.contains($0.id) }.count
                let ratio = Double(mastered) / Double(total)
                if ratio < 0.75 {
                    rows.append((subject, chapter, ratio))
                }
            }
        }
        return rows.sorted { $0.2 < $1.2 }
    }

    var bookmarkedQuestions: [SEEQuestion] {
        QuestionBank.allQuestions.filter { bookmarkedIds.contains($0.id) }
    }

    var dailyPracticeQuestions: [SEEQuestion] {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        var result: [SEEQuestion] = []
        for subject in QuestionBank.subjects {
            let qs = subject.allQuestions
            if !qs.isEmpty {
                let idx = dayOfYear % qs.count
                result.append(qs[idx])
            }
        }
        return result
    }

    func bestResult(for setId: String) -> ModelTestResult? {
        testHistory
            .filter { $0.setId == setId }
            .max(by: { $0.percentage < $1.percentage })
    }
}
