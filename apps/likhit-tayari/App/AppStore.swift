import Foundation
import SwiftUI

final class AppStore: ObservableObject {
    @Published var lang: AppLang = .ne { didSet { save() } }
    @Published var track: VehicleTrack = .ak { didSet { save() } }
    @Published var bookmarkedIds: Set<String> = [] { didSet { save() } }
    @Published var weakIds: Set<String> = [] { didSet { save() } }
    @Published var answeredIds: Set<String> = [] { didSet { save() } }
    @Published var correctIds: Set<String> = [] { didSet { save() } }
    @Published var mockTestsTaken: Int = 0 { didSet { save() } }
    @Published var mockTestsPassed: Int = 0 { didSet { save() } }
    @Published var bestMockMarks: Int = 0 { didSet { save() } }
    @Published var streakDays: Int = 1 { didSet { save() } }

    @Published var questions: [Question] = []
    @Published var signs: [TrafficSign] = []
    @Published var trialGuide: TrialGuide?

    @Published var selectedTab: Int = 0
    @Published var practiceMode: String = "all"

    private let defaults = UserDefaults.standard
    private var isBootstrapping = true

    init() {
        loadBundledContent()
        loadProgress()
        if ProcessInfo.processInfo.arguments.contains("-English") {
            lang = .en
        }
        isBootstrapping = false
    }

    var trackQuestions: [Question] {
        questions.filter { $0.matchesTrack(track) }
    }

    var accuracyPercent: Int {
        guard !answeredIds.isEmpty else { return 0 }
        return min(100, max(0, (correctIds.count * 100) / answeredIds.count))
    }

    var readinessPercent: Int {
        let total = max(1, trackQuestions.count)
        let coverage = min(1.0, Double(answeredIds.count) / Double(total))
        let acc = Double(accuracyPercent) / 100.0
        let mockBoost = bestMockMarks >= 50 ? 0.15 : (Double(bestMockMarks) / 50.0) * 0.10
        return min(100, max(0, Int(((coverage * 0.40) + (acc * 0.45) + mockBoost) * 100.0)))
    }

    func toggleLang() {
        lang = (lang == .ne) ? .en : .ne
    }

    func recordAnswer(questionId: String, correct: Bool) {
        answeredIds.insert(questionId)
        if correct {
            correctIds.insert(questionId)
            weakIds.remove(questionId)
        } else {
            weakIds.insert(questionId)
        }
    }

    func toggleBookmark(_ id: String) {
        if bookmarkedIds.contains(id) {
            bookmarkedIds.remove(id)
        } else {
            bookmarkedIds.insert(id)
        }
    }

    func buildMockExam() -> [Question] {
        let eligible = trackQuestions
        let count = 25
        guard eligible.count > count else { return eligible.shuffled() }
        var picked: [Question] = []
        let perTopic = count / TopicType.allCases.count
        for topic in TopicType.allCases {
            let chunk = eligible.filter { $0.topicType == topic }.shuffled().prefix(perTopic)
            picked.append(contentsOf: chunk)
        }
        let pickedSet = Set(picked.map { $0.id })
        if picked.count < count {
            let extra = eligible.filter { !pickedSet.contains($0.id) }.shuffled().prefix(count - picked.count)
            picked.append(contentsOf: extra)
        }
        return Array(picked.prefix(count)).shuffled()
    }

    func recordMockResult(_ result: MockExamResult) {
        mockTestsTaken += 1
        if result.passed { mockTestsPassed += 1 }
        if result.marks > bestMockMarks { bestMockMarks = result.marks }
        for wid in result.wrongIds { weakIds.insert(wid) }
    }

    private func loadBundledContent() {
        let decoder = JSONDecoder()
        if let url = Bundle.main.url(forResource: "question_bank", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let parsed = try? decoder.decode([Question].self, from: data) {
            questions = parsed
        }
        if let url = Bundle.main.url(forResource: "traffic_signs", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let parsed = try? decoder.decode([TrafficSign].self, from: data) {
            signs = parsed
        }
        if let url = Bundle.main.url(forResource: "trial_guide", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let parsed = try? decoder.decode(TrialGuide.self, from: data) {
            trialGuide = parsed
        }
    }

    private func loadProgress() {
        if let l = defaults.string(forKey: "lt_lang"), let parsed = AppLang(rawValue: l) { lang = parsed }
        if let t = defaults.string(forKey: "lt_track"), let parsed = VehicleTrack(rawValue: t) { track = parsed }
        bookmarkedIds = Set(defaults.stringArray(forKey: "lt_bookmarks") ?? [])
        weakIds = Set(defaults.stringArray(forKey: "lt_weak") ?? [])
        answeredIds = Set(defaults.stringArray(forKey: "lt_answered") ?? [])
        correctIds = Set(defaults.stringArray(forKey: "lt_correct") ?? [])
        mockTestsTaken = defaults.integer(forKey: "lt_mock_taken")
        mockTestsPassed = defaults.integer(forKey: "lt_mock_passed")
        bestMockMarks = defaults.integer(forKey: "lt_best_mock")
        streakDays = max(1, defaults.integer(forKey: "lt_streak"))
    }

    private func save() {
        guard !isBootstrapping else { return }
        defaults.set(lang.rawValue, forKey: "lt_lang")
        defaults.set(track.rawValue, forKey: "lt_track")
        defaults.set(Array(bookmarkedIds), forKey: "lt_bookmarks")
        defaults.set(Array(weakIds), forKey: "lt_weak")
        defaults.set(Array(answeredIds), forKey: "lt_answered")
        defaults.set(Array(correctIds), forKey: "lt_correct")
        defaults.set(mockTestsTaken, forKey: "lt_mock_taken")
        defaults.set(mockTestsPassed, forKey: "lt_mock_passed")
        defaults.set(bestMockMarks, forKey: "lt_best_mock")
        defaults.set(streakDays, forKey: "lt_streak")
    }
}
