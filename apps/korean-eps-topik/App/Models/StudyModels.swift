import Foundation

enum AppTab: Int, CaseIterable, Hashable {
    case home = 0
    case learn = 1
    case practice = 2
    case mock = 3
    case progress = 4

    var nepaliTitle: String {
        switch self {
        case .home: return "गृह"
        case .learn: return "सिक्नुहोस्"
        case .practice: return "अभ्यास"
        case .mock: return "परीक्षा"
        case .progress: return "प्रगति"
        }
    }

    var englishTitle: String {
        switch self {
        case .home: return "Home"
        case .learn: return "Learn"
        case .practice: return "Practice"
        case .mock: return "Mock Test"
        case .progress: return "Progress"
        }
    }

    var iconName: String {
        switch self {
        case .home: return "house.fill"
        case .learn: return "book.fill"
        case .practice: return "headphones"
        case .mock: return "timer"
        case .progress: return "chart.bar.fill"
        }
    }

    var accessibilityID: String {
        switch self {
        case .home: return "tab_home"
        case .learn: return "tab_learn"
        case .practice: return "tab_practice"
        case .mock: return "tab_mock"
        case .progress: return "tab_progress"
        }
    }
}

enum HangulCategory: String, CaseIterable, Identifiable {
    case basicConsonants = "मूल व्यञ्जन (Consonants)"
    case doubleConsonants = "द्वित्व व्यञ्जन (Double)"
    case basicVowels = "मूल स्वर (Vowels)"
    case compoundVowels = "संयुक्त स्वर (Compound)"

    var id: String { rawValue }
}

struct HangulItem: Identifiable, Hashable {
    let id: String
    let character: String
    let nameKorean: String
    let romanization: String
    let nepaliSound: String
    let category: HangulCategory
    let exampleKorean: String
    let exampleRomanization: String
    let exampleNepali: String
    let exampleEnglish: String
}

enum VocabCategory: String, CaseIterable, Identifiable {
    case all = "सबै (All)"
    case workplace = "कार्यस्थल (Workplace)"
    case safety = "सुरक्षा (Safety)"
    case factory = "कारखाना (Factory)"
    case daily = "दैनिक (Daily)"
    case numbers = "अङ्क र समय (Time)"
    case greetings = "अभिवादन (Greetings)"

    var id: String { rawValue }
}

struct VocabWord: Identifiable, Hashable {
    let id: String
    let korean: String
    let romanization: String
    let nepali: String
    let english: String
    let category: VocabCategory
    let exampleKorean: String
    let exampleNepali: String
}

struct WorkplacePhrase: Identifiable, Hashable {
    let id: String
    let situation: String
    let korean: String
    let romanization: String
    let nepali: String
    let english: String
}

struct ListeningQuestion: Identifiable, Hashable {
    let id: String
    let koreanAudio: String
    let romanization: String
    let promptNepali: String
    let promptEnglish: String
    let options: [String]
    let correctIndex: Int
    let explanation: String
}

enum MockExamType: String, Codable, Hashable {
    case reading = "पढाइ (Reading)"
    case listening = "सुनाइ (Listening)"
    case mixed = "मिश्रित (Mixed)"
}

struct MockQuestion: Identifiable, Hashable {
    let id: String
    let isListening: Bool
    let audioText: String?
    let koreanPrompt: String
    let nepaliPrompt: String
    let options: [String]
    let correctIndex: Int
    let explanation: String
}

struct MockExam: Identifiable, Hashable {
    let id: String
    let titleNepali: String
    let titleEnglish: String
    let subtitle: String
    let type: MockExamType
    let durationMinutes: Int
    let questions: [MockQuestion]
}

struct MockAttempt: Identifiable, Codable, Hashable {
    let id: String
    let examID: String
    let examTitle: String
    let score: Int
    let total: Int
    let durationSeconds: Int
    let date: Date

    var percentage: Int {
        guard total > 0 else { return 0 }
        return Int((Double(score) / Double(total) * 100.0).rounded())
    }

    var passed: Bool {
        percentage >= 80
    }
}
