import SwiftUI

struct QuizCertificateView: View {
    @EnvironmentObject var store: AcademyStore
    @State private var activeQuizModule: CourseModule?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    certificateCard
                    moduleQuizzesList
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: 780)
                .frame(maxWidth: .infinity)
            }
            .background(AcademyTheme.surface.ignoresSafeArea())
            .navigationTitle(store.languageMode == .english ? "Quiz & Certificate" : "परीक्षा र प्रमाणपत्र")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    LanguagePickerPill()
                }
            }
            .sheet(item: $activeQuizModule) { module in
                ModuleQuizSheet(module: module)
            }
        }
    }

    private var certificateCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("SIDHAKURA REPORTER CREDENTIAL")
                        .font(.caption2.weight(.bold))
                        .tracking(1.1)
                        .foregroundStyle(Color.white.opacity(0.8))
                    Text(store.inlineText(en: store.reporterRankEn, ne: store.reporterRankNe))
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                }
                Spacer()
                Image(systemName: store.overallReadiness >= 0.85 ? "checkmark.seal.fill" : "rosette")
                    .font(.title)
                    .foregroundStyle(.yellow)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(store.languageMode == .english ? "Reporter Name (saved locally)" : "पत्रकारको नाम (स्थानीय रूपमा सुरक्षित)")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.85))
                TextField("Enter your name / आफ्नो नाम लेख्नुहोस्", text: $store.reporterName)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.16))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("LESSONS")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Color.white.opacity(0.75))
                    Text("\(store.completedLessonsCount)/\(store.totalLessons)")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("QUIZ SCORE")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Color.white.opacity(0.75))
                    Text("\(store.totalBestQuizScore)/\(store.totalQuizQuestions)")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("BADGES")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Color.white.opacity(0.75))
                    Text("\(store.passedModulesCount)/\(store.modules.count)")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                }

                Spacer()
            }
        }
        .padding(18)
        .background(AcademyTheme.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: AcademyTheme.slateNavy.opacity(0.22), radius: 10, x: 0, y: 4)
    }

    private var moduleQuizzesList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(store.inlineText(en: "Module Quizzes", ne: "पाठ्यक्रम परीक्षा"))
                .font(.headline)
                .foregroundStyle(AcademyTheme.slateNavy)
                .padding(.horizontal, 2)

            ForEach(store.modules) { module in
                let total = store.questions(for: module.id).count
                let best = store.bestScore(for: module.id)
                let passed = total > 0 && Double(best) / Double(total) >= 0.66
                let tint = AcademyTheme.moduleAccent(module.accentName)

                AcademyCard {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(passed ? AcademyTheme.success.opacity(0.14) : tint.opacity(0.14))
                                .frame(width: 44, height: 44)
                            Image(systemName: passed ? "checkmark.seal.fill" : module.icon)
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(passed ? AcademyTheme.success : tint)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(store.languageMode == .english ? module.titleEn : module.titleNe)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(AcademyTheme.slateNavy)
                            Text("Best: \(best)/\(total) · \(passed ? "Badge Earned" : "Pass >= 67%")")
                                .font(.caption)
                                .foregroundStyle(passed ? AcademyTheme.success : AcademyTheme.slateMuted)
                        }

                        Spacer()

                        Button {
                            activeQuizModule = module
                        } label: {
                            Text(best > 0 ? "Retake" : "Start")
                                .font(.caption.weight(.bold))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(AcademyTheme.crimson)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                        .accessibilityIdentifier("startQuizButton_\(module.number)")
                    }
                }
            }
        }
    }
}

struct ModuleQuizSheet: View {
    @EnvironmentObject var store: AcademyStore
    @Environment(\.dismiss) private var dismiss
    let module: CourseModule

    @State private var currentIndex = 0
    @State private var selectedOption: Int?
    @State private var score = 0
    @State private var finished = false

    private var questions: [QuizQuestion] {
        store.questions(for: module.id)
    }

    var body: some View {
        NavigationStack {
            Group {
                if finished || questions.isEmpty {
                    resultView
                } else {
                    questionView(questions[currentIndex])
                }
            }
            .background(AcademyTheme.surface.ignoresSafeArea())
            .navigationTitle(store.languageMode == .english ? module.titleEn : module.titleNe)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func questionView(_ q: QuizQuestion) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Question \(currentIndex + 1) of \(questions.count)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AcademyTheme.crimson)
                    Spacer()
                    Text("Score: \(score)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AcademyTheme.slateMuted)
                }

                ProgressView(value: Double(currentIndex + 1), total: Double(max(questions.count, 1)))
                    .tint(AcademyTheme.crimson)

                AcademyCard {
                    Text(store.text(en: q.promptEn, ne: q.promptNe))
                        .font(.headline)
                        .foregroundStyle(AcademyTheme.slateNavy)
                }

                VStack(spacing: 10) {
                    ForEach(0..<q.optionsEn.count, id: \.self) { idx in
                        optionButton(q: q, idx: idx)
                    }
                }

                if selectedOption != nil {
                    AcademyCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Label(
                                selectedOption == q.correctIndex ? "Correct / सही उत्तर" : "Review Explanation / व्याख्या",
                                systemImage: selectedOption == q.correctIndex ? "checkmark.circle.fill" : "info.circle.fill"
                            )
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(selectedOption == q.correctIndex ? AcademyTheme.success : AcademyTheme.crimson)

                            Text(store.text(en: q.explanationEn, ne: q.explanationNe))
                                .font(.subheadline)
                                .foregroundStyle(AcademyTheme.slateDark)
                        }
                    }

                    Button {
                        if currentIndex + 1 < questions.count {
                            currentIndex += 1
                            selectedOption = nil
                        } else {
                            store.recordQuizScore(moduleId: module.id, score: score)
                            finished = true
                        }
                    } label: {
                        Text(currentIndex + 1 < questions.count ? "Next Question / अर्को प्रश्न" : "Finish Quiz / नतिजा हेर्नुहोस्")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(AcademyTheme.crimson)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
            }
            .padding(16)
        }
    }

    private func optionButton(q: QuizQuestion, idx: Int) -> some View {
        let isAnswered = selectedOption != nil
        let isSelected = selectedOption == idx
        let isCorrect = idx == q.correctIndex

        let borderColor: Color = {
            if !isAnswered { return AcademyTheme.cardBorder }
            if isCorrect { return AcademyTheme.success }
            if isSelected { return AcademyTheme.crimson }
            return AcademyTheme.cardBorder
        }()

        let bgColor: Color = {
            if !isAnswered { return Color(.systemBackground) }
            if isCorrect { return AcademyTheme.success.opacity(0.12) }
            if isSelected { return AcademyTheme.crimson.opacity(0.10) }
            return Color(.systemBackground)
        }()

        return Button {
            guard selectedOption == nil else { return }
            selectedOption = idx
            if idx == q.correctIndex {
                score += 1
            }
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Text(["A", "B", "C", "D"][min(idx, 3)])
                    .font(.caption.weight(.bold))
                    .frame(width: 24, height: 24)
                    .background(borderColor.opacity(0.2))
                    .foregroundStyle(AcademyTheme.slateNavy)
                    .clipShape(Circle())

                Text(store.text(en: q.optionsEn[idx], ne: q.optionsNe[idx]))
                    .font(.subheadline)
                    .foregroundStyle(AcademyTheme.slateNavy)
                    .multilineTextAlignment(.leading)

                Spacer()
            }
            .padding(14)
            .background(bgColor)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(borderColor, lineWidth: isAnswered && (isCorrect || isSelected) ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var resultView: some View {
        let total = max(questions.count, 1)
        let passed = Double(score) / Double(total) >= 0.66
        return VStack(spacing: 18) {
            Spacer()
            Image(systemName: passed ? "checkmark.seal.fill" : "arrow.triangle.2.circlepath.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(passed ? AcademyTheme.success : AcademyTheme.amber)

            Text(passed ? "Module Badge Earned!" : "Keep Practicing")
                .font(.title2.weight(.bold))
                .foregroundStyle(AcademyTheme.slateNavy)

            Text("You scored \(score) out of \(questions.count)")
                .font(.headline)
                .foregroundStyle(AcademyTheme.slateMuted)

            Button {
                dismiss()
            } label: {
                Text("Back to Quizzes")
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(AcademyTheme.crimson)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(.horizontal, 32)
            Spacer()
        }
        .padding()
    }
}
