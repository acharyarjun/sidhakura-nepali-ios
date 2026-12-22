import SwiftUI

struct ModelSetsView: View {
    @EnvironmentObject private var store: StudyStore
    @State private var activeSet: ModelTestSet? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(spacing: 12) {
                        ForEach(QuestionBank.modelSets) { set in
                            modelSetCard(set)
                        }
                    }

                    if !store.testHistory.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Recent Score History • परीक्षा नतिजा")
                                .font(.headline)
                                .padding(.top, 6)
                            ForEach(store.testHistory.prefix(6)) { result in
                                historyRow(result)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(AppTheme.canvas)
            .navigationTitle("Model Sets • नमुना सेट")
            .navigationBarTitleDisplayMode(.large)
            .fullScreenCover(item: $activeSet) { set in
                NavigationStack {
                    ModelTestSessionView(testSet: set)
                }
            }
        }
    }

    private func modelSetCard(_ set: ModelTestSet) -> some View {
        let best = store.bestResult(for: set.id)
        return AcademicCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(set.difficulty.uppercased())
                            .font(.caption2.weight(.bold))
                            .tracking(0.8)
                            .foregroundColor(AppTheme.emerald)
                        Text(set.titleEn)
                            .font(.headline)
                        Text(set.titleNp)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    if let best {
                        VStack(spacing: 2) {
                            Text(best.seeGrade)
                                .font(.headline.weight(.heavy))
                                .foregroundColor(AppTheme.navyMid)
                            Text("\(best.score)/\(best.total)")
                                .font(.caption2.weight(.semibold))
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(AppTheme.navyMid.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }

                Text(set.subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)

                HStack(spacing: 16) {
                    Label("\(set.questionIds.count) Questions", systemImage: "list.bullet.clipboard")
                    Label("\(set.durationMinutes) min timed", systemImage: "clock.fill")
                }
                .font(.caption.weight(.medium))
                .foregroundColor(.secondary)

                Button {
                    activeSet = set
                } label: {
                    HStack {
                        Image(systemName: "play.circle.fill")
                        Text("Start Timed Model Test")
                            .fontWeight(.semibold)
                        Spacer()
                        Image(systemName: "arrow.right")
                    }
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .background(AppTheme.navyMid)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .accessibilityIdentifier("startModelSet_\(set.id)")
            }
        }
    }

    private func historyRow(_ result: ModelTestResult) -> some View {
        AcademicCard {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(result.setTitle)
                        .font(.subheadline.weight(.semibold))
                    Text(result.date, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Grade \(result.seeGrade)")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(AppTheme.emerald)
                    Text("\(result.score)/\(result.total) (\(Int((result.percentage * 100).rounded()))%)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

struct ModelTestSessionView: View {
    @EnvironmentObject private var store: StudyStore
    @Environment(\.dismiss) private var dismiss

    let testSet: ModelTestSet

    @State private var currentIndex = 0
    @State private var answers: [String: Int] = [:]
    @State private var remainingSeconds: Int
    @State private var submittedResult: ModelTestResult? = nil

    private let questions: [SEEQuestion]
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(testSet: ModelTestSet) {
        self.testSet = testSet
        self.questions = testSet.questionIds.compactMap { QuestionBank.question(byId: $0) }
        _remainingSeconds = State(initialValue: testSet.durationMinutes * 60)
    }

    var body: some View {
        Group {
            if let result = submittedResult {
                reviewView(result: result)
            } else {
                activeTestView
            }
        }
        .background(AppTheme.canvas)
        .navigationTitle(testSet.titleEn)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Close") { dismiss() }
            }
            if submittedResult == nil {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Text(formattedTime(remainingSeconds))
                        .font(.subheadline.monospacedDigit().weight(.bold))
                        .foregroundColor(remainingSeconds < 60 ? AppTheme.coral : AppTheme.navyMid)
                }
            }
        }
        .onReceive(timer) { _ in
            guard submittedResult == nil else { return }
            if remainingSeconds > 0 {
                remainingSeconds -= 1
            } else {
                submitTest()
            }
        }
    }

    private var activeTestView: some View {
        ScrollView {
            VStack(spacing: 16) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(questions.enumerated()), id: \.offset) { idx, q in
                            let answered = answers[q.id] != nil
                            Button {
                                currentIndex = idx
                            } label: {
                                Text("\(idx + 1)")
                                    .font(.caption.weight(.bold))
                                    .frame(width: 32, height: 32)
                                    .background(idx == currentIndex ? AppTheme.navyMid : (answered ? AppTheme.emerald.opacity(0.2) : AppTheme.surface))
                                    .foregroundColor(idx == currentIndex ? .white : (answered ? AppTheme.emerald : .primary))
                                    .clipShape(Circle())
                            }
                        }
                    }
                }

                if currentIndex < questions.count {
                    let q = questions[currentIndex]
                    AcademicCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Q\(currentIndex + 1) / \(questions.count)")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(AppTheme.emerald)
                                Spacer()
                                Button {
                                    store.toggleBookmark(questionId: q.id)
                                } label: {
                                    Image(systemName: store.isBookmarked(q.id) ? "bookmark.fill" : "bookmark")
                                        .foregroundColor(store.isBookmarked(q.id) ? AppTheme.gold : .secondary)
                                }
                            }
                            Text(q.promptEn)
                                .font(.headline)
                            Text(q.promptNp)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }

                    VStack(spacing: 10) {
                        ForEach(Array(q.options.enumerated()), id: \.offset) { idx, option in
                            let selected = answers[q.id] == idx
                            Button {
                                answers[q.id] = idx
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                                        .foregroundColor(selected ? AppTheme.navyMid : .secondary)
                                    Text(option)
                                        .font(.subheadline.weight(.medium))
                                        .foregroundColor(.primary)
                                        .multilineTextAlignment(.leading)
                                    Spacer()
                                }
                                .padding(14)
                                .background(selected ? AppTheme.navyMid.opacity(0.1) : AppTheme.surface)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(selected ? AppTheme.navyMid : Color(.separator).opacity(0.35), lineWidth: 1.5)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    HStack(spacing: 12) {
                        Button("Previous") {
                            if currentIndex > 0 { currentIndex -= 1 }
                        }
                        .buttonStyle(.bordered)
                        .disabled(currentIndex == 0)

                        Spacer()

                        if currentIndex + 1 < questions.count {
                            Button("Next") {
                                currentIndex += 1
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(AppTheme.navyMid)
                        } else {
                            Button("Submit Test") {
                                submitTest()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(AppTheme.emerald)
                            .accessibilityIdentifier("submitModelTestButton")
                        }
                    }
                    .padding(.top, 4)
                }
            }
            .padding(16)
        }
    }

    private func submitTest() {
        var score = 0
        for q in questions {
            let chosen = answers[q.id]
            let isCorrect = (chosen == q.correctIndex)
            if isCorrect { score += 1 }
            if chosen != nil {
                store.recordAnswer(questionId: q.id, isCorrect: isCorrect)
            }
        }
        let elapsed = max(0, testSet.durationMinutes * 60 - remainingSeconds)
        let result = ModelTestResult(
            id: UUID(),
            setId: testSet.id,
            setTitle: testSet.titleEn,
            score: score,
            total: questions.count,
            durationSeconds: elapsed,
            date: Date()
        )
        store.saveModelTestResult(result)
        submittedResult = result
    }

    private func reviewView(result: ModelTestResult) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                AcademicCard {
                    VStack(spacing: 12) {
                        MasteryRing(
                            progress: result.percentage,
                            color: AppTheme.emerald,
                            lineWidth: 10,
                            size: 104,
                            label: result.seeGrade
                        )
                        Text("SEE Model Test Result")
                            .font(.title3.weight(.bold))
                        Text("Score: \(result.score) / \(result.total) (\(Int((result.percentage * 100).rounded()))%)")
                            .font(.headline)
                            .foregroundColor(AppTheme.navyMid)
                        Button("Done") { dismiss() }
                            .buttonStyle(.borderedProminent)
                            .tint(AppTheme.emerald)
                    }
                    .frame(maxWidth: .infinity)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Answer Review • उत्तर समीक्षा")
                        .font(.headline)
                    ForEach(Array(questions.enumerated()), id: \.element.id) { idx, q in
                        let chosen = answers[q.id]
                        let isRight = chosen == q.correctIndex
                        AcademicCard {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("Q\(idx + 1)")
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Label(isRight ? "Correct" : "Review", systemImage: isRight ? "checkmark.circle.fill" : "xmark.circle.fill")
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(isRight ? AppTheme.emeraldBright : AppTheme.coral)
                                }
                                Text(q.promptEn)
                                    .font(.subheadline.weight(.semibold))
                                Text("Correct Answer: \(q.options[q.correctIndex])")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(AppTheme.emerald)
                                Text(q.explanation)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
    }

    private func formattedTime(_ totalSec: Int) -> String {
        let mins = totalSec / 60
        let secs = totalSec % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
