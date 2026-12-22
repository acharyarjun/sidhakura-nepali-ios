import Foundation
import SwiftUI

final class ProgressStore: ObservableObject {
    @Published private(set) var stars: Int
    @Published private(set) var streakDays: Int
    @Published private(set) var practicedLetters: Set<String>
    @Published private(set) var practicedWords: Set<String>
    @Published private(set) var quizzesCompleted: Int
    @Published private(set) var bestQuizScore: Int

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let stars = "ndk_stars"
        static let streakDays = "ndk_streak_days"
        static let lastActiveDay = "ndk_last_active_day"
        static let practicedLetters = "ndk_practiced_letters"
        static let practicedWords = "ndk_practiced_words"
        static let quizzesCompleted = "ndk_quizzes_completed"
        static let bestQuizScore = "ndk_best_quiz_score"
    }

    init() {
        self.stars = defaults.integer(forKey: Keys.stars)
        self.streakDays = max(1, defaults.integer(forKey: Keys.streakDays))
        let letters = defaults.stringArray(forKey: Keys.practicedLetters) ?? []
        self.practicedLetters = Set(letters)
        let words = defaults.stringArray(forKey: Keys.practicedWords) ?? []
        self.practicedWords = Set(words)
        self.quizzesCompleted = defaults.integer(forKey: Keys.quizzesCompleted)
        self.bestQuizScore = defaults.integer(forKey: Keys.bestQuizScore)

        updateDailyStreak()
    }

    func awardStars(_ amount: Int) {
        guard amount > 0 else { return }
        stars += amount
        defaults.set(stars, forKey: Keys.stars)
        updateDailyStreak()
    }

    func markLetterPracticed(_ symbol: String, awardStar: Bool = true) {
        let inserted = practicedLetters.insert(symbol).inserted
        defaults.set(Array(practicedLetters), forKey: Keys.practicedLetters)
        if awardStar && inserted {
            awardStars(1)
        } else {
            updateDailyStreak()
        }
    }

    func markWordPracticed(_ id: String) {
        let inserted = practicedWords.insert(id).inserted
        defaults.set(Array(practicedWords), forKey: Keys.practicedWords)
        if inserted {
            awardStars(1)
        } else {
            updateDailyStreak()
        }
    }

    func recordQuizResult(score: Int, total: Int) {
        quizzesCompleted += 1
        if score > bestQuizScore {
            bestQuizScore = score
        }
        defaults.set(quizzesCompleted, forKey: Keys.quizzesCompleted)
        defaults.set(bestQuizScore, forKey: Keys.bestQuizScore)
        awardStars(max(1, score))
    }

    func resetAllProgress() {
        stars = 0
        streakDays = 1
        practicedLetters = []
        practicedWords = []
        quizzesCompleted = 0
        bestQuizScore = 0

        defaults.removeObject(forKey: Keys.stars)
        defaults.removeObject(forKey: Keys.streakDays)
        defaults.removeObject(forKey: Keys.lastActiveDay)
        defaults.removeObject(forKey: Keys.practicedLetters)
        defaults.removeObject(forKey: Keys.practicedWords)
        defaults.removeObject(forKey: Keys.quizzesCompleted)
        defaults.removeObject(forKey: Keys.bestQuizScore)
        updateDailyStreak()
    }

    private func updateDailyStreak() {
        let today = Self.dayString(from: Date())
        let last = defaults.string(forKey: Keys.lastActiveDay)

        if last == nil {
            streakDays = max(1, streakDays)
            defaults.set(streakDays, forKey: Keys.streakDays)
            defaults.set(today, forKey: Keys.lastActiveDay)
            return
        }

        if last == today {
            return
        }

        if let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date()),
           last == Self.dayString(from: yesterday) {
            streakDays += 1
        } else {
            streakDays = 1
        }

        defaults.set(streakDays, forKey: Keys.streakDays)
        defaults.set(today, forKey: Keys.lastActiveDay)
    }

    private static func dayString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
