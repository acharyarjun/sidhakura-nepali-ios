import SwiftUI

struct QuizSessionView: View {
    @EnvironmentObject var store: StudyStore
    @Environment(\.dismiss) private var dismiss

    let quizSet: QuizSet

    @State private var currentIndex = 0
    @State private var selectedOption: Int? = nil
    @State private var score = 0
    @State private var isFinished = false

    private var lang: AppLanguage { store.language }
    private var question: QuizQuestion { quizSet.questions[currentIndex] }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if isFinished {
                    summaryCard
                } else {
                    progressHeader
                    questionCard
                    if selectedOption != nil {
                        explanationCard
                        nextButton
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.warmBg.ignoresSafeArea())
        .navigationTitle(quizSet.level.title.value(lang))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var progressHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(
                    lang == .nepali
                    ? "प्रश्न \(currentIndex + 1) / \(quizSet.questions.count)"
                    : "Question \(currentIndex + 1) of \(quizSet.questions.count)"
                )
                .font(.subheadline.bold())
                Spacer()
                Text("\(lang == .nepali ? "अङ्क" : "Score"): \(score)")
                    .font(.subheadline.bold())
                    .foregroundColor(Theme.crimson)
            }
            ProgressView(value: Double(currentIndex + 1), total: Double(quizSet.questions.count))
                .tint(Theme.crimson)
        }
        .padding(14)
        .background(Theme.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var questionCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            PSCBadge(text: question.tag.value(lang), color: Theme.gold)

            Text(question.prompt.value(lang))
                .font(.title3.bold())
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 10) {
                ForEach(Array(question.options.enumerated()), id: \.offset) { idx, option in
                    Button {
                        guard selectedOption == nil else { return }
                        selectedOption = idx
                        if idx == question.correctIndex {
                            score += 1
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Text(["क", "ख", "ग", "घ"][idx])
                                .font(.subheadline.bold())
                                .frame(width: 28, height: 28)
                                .background(badgeBg(idx))
                                .foregroundColor(badgeFg(idx))
                                .clipShape(Circle())

                            Text(option.value(lang))
                                .font(.body)
                                .foregroundColor(.primary)
                                .multilineTextAlignment(.leading)

                            Spacer()

                            if let selected = selectedOption {
                                if idx == question.correctIndex {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(Theme.success)
                                } else if idx == selected {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(Theme.danger)
                                }
                            }
                        }
                        .padding(13)
                        .background(rowBg(idx))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(rowBorder(idx), lineWidth: 1.2)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("quizOption_\(idx)")
                }
            }
        }
        .padding(16)
        .background(Theme.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var explanationCard: some View {
        let isCorrect = (selectedOption == question.correctIndex)
        return VStack(alignment: .leading, spacing: 6) {
            Label(
                isCorrect
                ? (lang == .nepali ? "सही उत्तर!" : "Correct Answer!")
                : (lang == .nepali ? "गलत उत्तर — सही उत्तर हेर्नुहोस्" : "Incorrect — Review Explanation"),
                systemImage: isCorrect ? "checkmark.seal.fill" : "info.circle.fill"
            )
            .font(.subheadline.bold())
            .foregroundColor(isCorrect ? Theme.success : Theme.danger)

            Text(question.explanation.value(lang))
                .font(.subheadline)
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((isCorrect ? Theme.success : Theme.danger).opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var nextButton: some View {
        Button {
            if currentIndex + 1 < quizSet.questions.count {
                currentIndex += 1
                selectedOption = nil
            } else {
                store.recordQuiz(set: quizSet, score: score)
                isFinished = true
            }
        } label: {
            Text(
                currentIndex + 1 < quizSet.questions.count
                ? (lang == .nepali ? "अर्को प्रश्न →" : "Next Question →")
                : (lang == .nepali ? "नतिजा हेर्नुहोस्" : "View Summary")
            )
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.crimson)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .accessibilityIdentifier("quizNextButton")
    }

    private var summaryCard: some View {
        let percent = Int((Double(score) / Double(max(quizSet.questions.count, 1)) * 100.0).rounded())
        return VStack(spacing: 16) {
            Image(systemName: percent >= 75 ? "trophy.fill" : "star.fill")
                .font(.system(size: 52))
                .foregroundColor(Theme.gold)

            Text(lang == .nepali ? "अभ्यास सम्पन्न!" : "Quiz Completed!")
                .font(.title2.bold())

            Text("\(score) / \(quizSet.questions.count) (\(percent)%)")
                .font(.largeTitle.bold())
                .foregroundColor(Theme.crimson)

            Text(quizSet.title.value(lang))
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                Button {
                    currentIndex = 0
                    selectedOption = nil
                    score = 0
                    isFinished = false
                } label: {
                    Text(lang == .nepali ? "पुनः प्रयास" : "Retry")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Theme.crimson.opacity(0.12))
                        .foregroundColor(Theme.crimson)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Button {
                    dismiss()
                } label: {
                    Text(lang == .nepali ? "समाप्त" : "Done")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Theme.crimson)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Theme.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private func badgeBg(_ idx: Int) -> Color {
        guard let selected = selectedOption else { return Theme.crimson.opacity(0.12) }
        if idx == question.correctIndex { return Theme.success }
        if idx == selected { return Theme.danger }
        return Color.secondary.opacity(0.15)
    }

    private func badgeFg(_ idx: Int) -> Color {
        guard let selected = selectedOption else { return Theme.crimson }
        if idx == question.correctIndex || idx == selected { return .white }
        return .secondary
    }

    private func rowBg(_ idx: Int) -> Color {
        guard let selected = selectedOption else { return Theme.warmBg }
        if idx == question.correctIndex { return Theme.success.opacity(0.10) }
        if idx == selected { return Theme.danger.opacity(0.10) }
        return Theme.warmBg
    }

    private func rowBorder(_ idx: Int) -> Color {
        guard let selected = selectedOption else { return Color.secondary.opacity(0.20) }
        if idx == question.correctIndex { return Theme.success }
        if idx == selected { return Theme.danger }
        return Color.secondary.opacity(0.14)
    }
}
