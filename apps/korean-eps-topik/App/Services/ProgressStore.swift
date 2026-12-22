import Foundation
import SwiftUI

final class ProgressStore: ObservableObject {
    private let defaults = UserDefaults.standard

    private enum Keys {
        static let learnedWords = "eps_learned_word_ids_v1"
        static let weakWords = "eps_weak_word_ids_v1"
        static let dailyReviewCount = "eps_daily_review_count_v1"
        static let lastStudyDate = "eps_last_study_date_v1"
        static let streakDays = "eps_streak_days_v1"
        static let listeningCorrect = "eps_listening_correct_v1"
        static let listeningTotal = "eps_listening_total_v1"
        static let mockAttempts = "eps_mock_attempts_v1"
        static let preferEnglish = "eps_prefer_english_v1"
    }

    @Published var learnedWordIDs: Set<String> {
        didSet { saveStringSet(learnedWordIDs, forKey: Keys.learnedWords) }
    }

    @Published var weakWordIDs: Set<String> {
        didSet { saveStringSet(weakWordIDs, forKey: Keys.weakWords) }
    }

    @Published var dailyReviewCount: Int {
        didSet { defaults.set(dailyReviewCount, forKey: Keys.dailyReviewCount) }
    }

    @Published var streakDays: Int {
        didSet { defaults.set(streakDays, forKey: Keys.streakDays) }
    }

    @Published var listeningCorrect: Int {
        didSet { defaults.set(listeningCorrect, forKey: Keys.listeningCorrect) }
    }

    @Published var listeningTotal: Int {
        didSet { defaults.set(listeningTotal, forKey: Keys.listeningTotal) }
    }

    @Published var mockAttempts: [MockAttempt] {
        didSet { saveAttempts() }
    }

    @Published var preferEnglishPrimary: Bool {
        didSet { defaults.set(preferEnglishPrimary, forKey: Keys.preferEnglish) }
    }

    init() {
        let savedLearned = UserDefaults.standard.stringArray(forKey: Keys.learnedWords) ?? []
        let savedWeak = UserDefaults.standard.stringArray(forKey: Keys.weakWords) ?? []
        self.learnedWordIDs = Set(savedLearned)
        self.weakWordIDs = Set(savedWeak)
        self.dailyReviewCount = UserDefaults.standard.integer(forKey: Keys.dailyReviewCount)
        self.streakDays = max(1, UserDefaults.standard.integer(forKey: Keys.streakDays))
        self.listeningCorrect = UserDefaults.standard.integer(forKey: Keys.listeningCorrect)
        self.listeningTotal = UserDefaults.standard.integer(forKey: Keys.listeningTotal)
        self.preferEnglishPrimary = UserDefaults.standard.bool(forKey: Keys.preferEnglish)

        if let data = UserDefaults.standard.data(forKey: Keys.mockAttempts),
           let decoded = try? JSONDecoder().decode([MockAttempt].self, from: data) {
            self.mockAttempts = decoded
        } else {
            self.mockAttempts = []
        }

        refreshDailyStateIfNeeded()
    }

    var todayReviewDue: Int {
        max(weakWordIDs.count, dailyReviewCount)
    }

    var listeningAccuracyPercent: Int {
        guard listeningTotal > 0 else { return 0 }
        return Int((Double(listeningCorrect) / Double(listeningTotal) * 100.0).rounded())
    }

    var bestMockScorePercent: Int {
        mockAttempts.map(\.percentage).max() ?? 0
    }

    func markWordLearned(_ wordID: String) {
        learnedWordIDs.insert(wordID)
        weakWordIDs.remove(wordID)
        recordStudyActivity()
    }

    func markWordForReview(_ wordID: String) {
        weakWordIDs.insert(wordID)
        learnedWordIDs.remove(wordID)
        recordStudyActivity()
    }

    func recordListeningAnswer(correct: Bool) {
        listeningTotal += 1
        if correct {
            listeningCorrect += 1
        }
        recordStudyActivity()
    }

    func recordMockAttempt(_ attempt: MockAttempt) {
        mockAttempts.insert(attempt, at: 0)
        if mockAttempts.count > 30 {
            mockAttempts = Array(mockAttempts.prefix(30))
        }
        recordStudyActivity()
    }

    func resetAllProgress() {
        learnedWordIDs = []
        weakWordIDs = []
        dailyReviewCount = 0
        streakDays = 1
        listeningCorrect = 0
        listeningTotal = 0
        mockAttempts = []
        defaults.removeObject(forKey: Keys.lastStudyDate)
    }

    private func recordStudyActivity() {
        let today = Self.dayString(from: Date())
        let last = defaults.string(forKey: Keys.lastStudyDate)

        if last != today {
            if let last, let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date()),
               Self.dayString(from: yesterday) == last {
                streakDays += 1
            } else if last == nil {
                streakDays = max(1, streakDays)
            } else {
                streakDays = 1
            }
            dailyReviewCount = 1
            defaults.set(today, forKey: Keys.lastStudyDate)
        } else {
            dailyReviewCount += 1
        }
    }

    private func refreshDailyStateIfNeeded() {
        let today = Self.dayString(from: Date())
        if let last = defaults.string(forKey: Keys.lastStudyDate), last != today {
            dailyReviewCount = 0
        }
    }

    private func saveStringSet(_ set: Set<String>, forKey key: String) {
        defaults.set(Array(set), forKey: key)
    }

    private func saveAttempts() {
        if let data = try? JSONEncoder().encode(mockAttempts) {
            defaults.set(data, forKey: Keys.mockAttempts)
        }
    }

    private static func dayString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
