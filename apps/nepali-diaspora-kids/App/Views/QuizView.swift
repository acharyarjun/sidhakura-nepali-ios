import SwiftUI

enum QuizMode: String, CaseIterable, Identifiable {
    case mix = "Mix"
    case letters = "Letters"
    case words = "Words"
    case numbers = "Numbers"

    var id: String { rawValue }
}

struct QuizQuestion: Identifiable {
    let id = UUID()
    let promptTitle: String
    let emoji: String
    let primaryCue: String
    let secondaryCue: String
    let options: [String]
    let correctAnswer: String
    let speakNepali: String
    let speakRomanized: String
}

struct QuizView: View {
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var speech: SpeechService

    @State private var mode: QuizMode = .mix
    @State private var questions: [QuizQuestion] = []
    @State private var currentIndex: Int = 0
    @State private var score: Int = 0
    @State private var selectedOption: String? = nil
    @State private var isCorrectSelection: Bool = false
    @State private var finished: Bool = false

    private let totalQuestions = 5

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    Picker("Quiz Mode", selection: $mode) {
                        ForEach(QuizMode.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: mode) { _ in
                        startNewQuiz()
                    }

                    if finished {
                        completionCard
                    } else if currentIndex < questions.count {
                        questionCard(questions[currentIndex])
                    }
                }
                .padding(18)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .background(AppTheme.creamBackground.ignoresSafeArea())
            .navigationTitle("खेल • Mini Quiz")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if questions.isEmpty {
                    startNewQuiz()
                }
            }
        }
    }

    private func questionCard(_ q: QuizQuestion) -> some View {
        VStack(spacing: 18) {
            // Progress header
            HStack {
                Text("Question \(currentIndex + 1) of \(questions.count)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.inkMuted)
                Spacer()
                Label("\(score)", systemImage: "star.fill")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.saffron)
            }

            ProgressView(value: Double(currentIndex + 1), total: Double(max(1, questions.count)))
                .tint(AppTheme.saffron)

            // Prompt card
            VStack(spacing: 10) {
                Text(q.promptTitle)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.skyBlue)

                Text(q.emoji)
                    .font(.system(size: 68))

                Text(q.primaryCue)
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.inkDark)

                if !q.secondaryCue.isEmpty {
                    Text(q.secondaryCue)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(AppTheme.inkMuted)
                }

                Button {
                    speech.speak(nepali: q.speakNepali, romanized: q.speakRomanized)
                } label: {
                    Label("Hear Hint", systemImage: "speaker.wave.2.fill")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.skyBlue)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(AppTheme.skyBlue.opacity(0.12))
                        .clipShape(Capsule())
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .kidCard(borderColor: AppTheme.skyBlue.opacity(0.3))

            // Options grid
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(q.options, id: \.self) { option in
                    let isChosen = selectedOption == option
                    let isRight = option == q.correctAnswer

                    Button {
                        handleSelection(option, for: q)
                    } label: {
                        Text(option)
                            .font(.system(size: 24, weight: .heavy, design: .rounded))
                            .foregroundColor(optionTextColor(isChosen: isChosen, isRight: isRight))
                            .frame(maxWidth: .infinity, minHeight: 74)
                            .padding(.horizontal, 8)
                            .background(optionBackground(isChosen: isChosen, isRight: isRight))
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(optionBorder(isChosen: isChosen, isRight: isRight), lineWidth: 2)
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedOption != nil)
                }
            }

            if selectedOption != nil {
                VStack(spacing: 12) {
                    Text(isCorrectSelection ? "शाबाश! Great Job! ⭐" : "Nice try! The answer is \(q.correctAnswer)")
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .foregroundColor(isCorrectSelection ? AppTheme.emerald : AppTheme.saffron)

                    Button {
                        advanceQuestion()
                    } label: {
                        Text(currentIndex + 1 < questions.count ? "Next Question →" : "See My Stars 🏆")
                            .font(.system(size: 17, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(AppTheme.saffron)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
                .padding(.top, 4)
            }
        }
    }

    private var completionCard: some View {
        VStack(spacing: 16) {
            Text("🎉🏆⭐")
                .font(.system(size: 56))

            Text("बधाई छ! Well Done!")
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.inkDark)

            Text("You got \(score) out of \(questions.count) right!")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.emerald)

            Text("Total Stars Earned: \(progress.stars) ⭐")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(AppTheme.inkMuted)

            Button {
                startNewQuiz()
            } label: {
                Label("Play Again • फेरि खेलौँ", systemImage: "arrow.clockwise")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(AppTheme.saffron)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .padding(.top, 6)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .kidCard(borderColor: AppTheme.marigold.opacity(0.45))
    }

    private func optionBackground(isChosen: Bool, isRight: Bool) -> Color {
        guard selectedOption != nil else { return Color.white }
        if isRight { return AppTheme.emerald }
        if isChosen { return AppTheme.crimson.opacity(0.85) }
        return Color.white.opacity(0.75)
    }

    private func optionTextColor(isChosen: Bool, isRight: Bool) -> Color {
        guard selectedOption != nil else { return AppTheme.inkDark }
        if isRight || isChosen { return .white }
        return AppTheme.inkMuted
    }

    private func optionBorder(isChosen: Bool, isRight: Bool) -> Color {
        guard selectedOption != nil else { return AppTheme.saffron.opacity(0.28) }
        if isRight { return AppTheme.emerald }
        if isChosen { return AppTheme.crimson }
        return Color.black.opacity(0.08)
    }

    private func handleSelection(_ option: String, for question: QuizQuestion) {
        selectedOption = option
        isCorrectSelection = (option == question.correctAnswer)
        if isCorrectSelection {
            score += 1
            speech.speak(nepali: question.speakNepali, romanized: question.speakRomanized)
        }
    }

    private func advanceQuestion() {
        selectedOption = nil
        if currentIndex + 1 < questions.count {
            currentIndex += 1
        } else {
            finished = true
            progress.recordQuizResult(score: score, total: questions.count)
        }
    }

    private func startNewQuiz() {
        selectedOption = nil
        isCorrectSelection = false
        score = 0
        currentIndex = 0
        finished = false
        questions = buildQuestions(for: mode)
    }

    private func buildQuestions(for mode: QuizMode) -> [QuizQuestion] {
        var list: [QuizQuestion] = []
        switch mode {
        case .letters:
            let pool = Array(NepaliData.allLetters.shuffled().prefix(totalQuestions))
            list = pool.map { makeLetterQuestion($0) }
        case .words:
            let pool = Array(NepaliData.words.shuffled().prefix(totalQuestions))
            list = pool.map { makeWordQuestion($0) }
        case .numbers:
            let pool = Array(NepaliData.numbers.shuffled().prefix(totalQuestions))
            list = pool.map { makeNumberQuestion($0) }
        case .mix:
            let letters = Array(NepaliData.allLetters.shuffled().prefix(2)).map { makeLetterQuestion($0) }
            let words = Array(NepaliData.words.shuffled().prefix(2)).map { makeWordQuestion($0) }
            let numbers = Array(NepaliData.numbers.shuffled().prefix(1)).map { makeNumberQuestion($0) }
            list = (letters + words + numbers).shuffled()
        }
        return list
    }

    private func makeLetterQuestion(_ target: NepaliLetter) -> QuizQuestion {
        let distractors = NepaliData.allLetters
            .filter { $0.symbol != target.symbol }
            .shuffled()
            .prefix(3)
            .map { $0.symbol }
        let options = (Array(distractors) + [target.symbol]).shuffled()
        return QuizQuestion(
            promptTitle: "Find the Nepali letter!",
            emoji: target.emoji,
            primaryCue: target.exampleEnglish,
            secondaryCue: "Starts with '\(target.romanized)' (\(target.exampleRomanized))",
            options: options,
            correctAnswer: target.symbol,
            speakNepali: target.symbol,
            speakRomanized: target.romanized
        )
    }

    private func makeWordQuestion(_ target: NepaliWord) -> QuizQuestion {
        let distractors = NepaliData.words
            .filter { $0.id != target.id }
            .shuffled()
            .prefix(3)
            .map { $0.nepali }
        let options = (Array(distractors) + [target.nepali]).shuffled()
        return QuizQuestion(
            promptTitle: "Which Nepali word matches?",
            emoji: target.emoji,
            primaryCue: target.english,
            secondaryCue: "Pronounced: \(target.romanized)",
            options: options,
            correctAnswer: target.nepali,
            speakNepali: target.nepali,
            speakRomanized: target.romanized
        )
    }

    private func makeNumberQuestion(_ target: NepaliNumber) -> QuizQuestion {
        let distractors = NepaliData.numbers
            .filter { $0.id != target.id }
            .shuffled()
            .prefix(3)
            .map { $0.devanagari }
        let options = (Array(distractors) + [target.devanagari]).shuffled()
        return QuizQuestion(
            promptTitle: "Pick the Nepali number!",
            emoji: target.emoji,
            primaryCue: "\(target.value) — \(target.english)",
            secondaryCue: "Nepali: \(target.nepaliWord) (\(target.romanized))",
            options: options,
            correctAnswer: target.devanagari,
            speakNepali: target.nepaliWord,
            speakRomanized: target.romanized
        )
    }
}
