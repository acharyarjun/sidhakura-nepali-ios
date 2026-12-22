import SwiftUI

struct MockTestView: View {
    @EnvironmentObject private var progress: ProgressStore
    @State private var activeExam: MockExam? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Header Info Card
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "timer")
                                .font(.title2)
                                .foregroundColor(AppTheme.gold)
                            Text("समयसहित EPS-TOPIK नमुना परीक्षा")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                        Text("वास्तविक परीक्षाजस्तै टाइमरसहित पढाइ र सुनाइ अभ्यास गर्नुहोस्। उत्तीर्ण लक्ष्य: ८०% वा बढी।\nTimed EPS-TOPIK reading & listening mock exams. Passing target: 80%+.")
                            .font(.caption)
                            .foregroundColor(Color.white.opacity(0.85))
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.navy)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    ForEach(ContentRepository.mockExams) { exam in
                        let bestAttempt = progress.mockAttempts
                            .filter { $0.examID == exam.id }
                            .max(by: { $0.percentage < $1.percentage })

                        VStack(alignment: .leading, spacing: 12) {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(exam.type.rawValue)
                                        .font(.caption2.bold())
                                        .foregroundColor(exam.type == .listening ? AppTheme.teal : AppTheme.navy)
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 4)
                                        .background((exam.type == .listening ? AppTheme.teal : AppTheme.gold).opacity(0.16))
                                        .clipShape(Capsule())

                                    Text(exam.titleNepali)
                                        .font(.headline)
                                        .foregroundColor(AppTheme.textPrimary)
                                    Text(exam.titleEnglish)
                                        .font(.subheadline)
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                                Spacer()
                                if let best = bestAttempt {
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("उत्कृष्ट")
                                            .font(.caption2)
                                            .foregroundColor(AppTheme.textSecondary)
                                        Text("\(best.percentage)%")
                                            .font(.headline.bold())
                                            .foregroundColor(best.passed ? AppTheme.success : AppTheme.gold)
                                    }
                                }
                            }

                            Text(exam.subtitle)
                                .font(.caption)
                                .foregroundColor(AppTheme.textSecondary)

                            HStack(spacing: 14) {
                                Label("\(exam.questions.count) प्रश्न", systemImage: "list.number")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(AppTheme.navy)
                                Label("\(exam.durationMinutes) मिनेट", systemImage: "clock.fill")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(AppTheme.teal)
                                Spacer()
                                Button {
                                    activeExam = exam
                                } label: {
                                    Text("सुरु गर्नुहोस् (Start)")
                                        .font(.subheadline.bold())
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 9)
                                        .background(AppTheme.navy)
                                        .foregroundColor(.white)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                        .appCard(padding: 16)
                    }

                    BannerAdView()
                }
                .padding(16)
                .adaptiveContentWidth()
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(progress.preferEnglishPrimary ? "Mock Tests" : "नमुना परीक्षा")
            .navigationBarTitleDisplayMode(.inline)
            .fullScreenCover(item: $activeExam) { exam in
                MockExamSessionView(exam: exam)
            }
        }
    }
}

struct MockExamSessionView: View {
    let exam: MockExam
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.dismiss) private var dismiss

    @State private var currentIndex: Int = 0
    @State private var answers: [String: Int] = [:]
    @State private var remainingSeconds: Int
    @State private var isSubmitted: Bool = false
    @State private var startDate: Date = Date()

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(exam: MockExam) {
        self.exam = exam
        _remainingSeconds = State(initialValue: exam.durationMinutes * 60)
    }

    private var formattedTime: String {
        let mins = remainingSeconds / 60
        let secs = remainingSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    private var scoreCount: Int {
        exam.questions.reduce(0) { count, q in
            count + (answers[q.id] == q.correctIndex ? 1 : 0)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isSubmitted {
                    resultView
                } else {
                    examQuestionView
                }
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(exam.titleNepali)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("बन्द (Close)") {
                        speech.stop()
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
                if !isSubmitted {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        HStack(spacing: 4) {
                            Image(systemName: "clock.fill")
                            Text(formattedTime)
                                .monospacedDigit()
                        }
                        .font(.subheadline.bold())
                        .foregroundColor(remainingSeconds < 60 ? .red : AppTheme.gold)
                    }
                }
            }
            .onReceive(timer) { _ in
                guard !isSubmitted else { return }
                if remainingSeconds > 0 {
                    remainingSeconds -= 1
                } else {
                    submitExam()
                }
            }
        }
    }

    private var examQuestionView: some View {
        let q = exam.questions[currentIndex]
        return ScrollView {
            VStack(spacing: 16) {
                ProgressView(value: Double(currentIndex + 1), total: Double(exam.questions.count))
                    .tint(AppTheme.gold)

                HStack {
                    Text("प्रश्न \(currentIndex + 1) / \(exam.questions.count)")
                        .font(.subheadline.bold())
                        .foregroundColor(AppTheme.navy)
                    Spacer()
                    Text("उत्तर दिइएको: \(answers.count)/\(exam.questions.count)")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppTheme.textSecondary)
                }

                VStack(alignment: .leading, spacing: 12) {
                    if q.isListening, let audio = q.audioText {
                        Button {
                            speech.speakKorean(audio)
                        } label: {
                            HStack {
                                Image(systemName: "speaker.wave.2.fill")
                                Text("कोरियन अडियो सुन्नुहोस् (Play Audio)")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(AppTheme.teal)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    } else {
                        Text(q.koreanPrompt)
                            .font(.title3.bold())
                            .foregroundColor(AppTheme.navy)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Text(q.nepaliPrompt)
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .appCard(padding: 16)

                VStack(spacing: 10) {
                    ForEach(Array(q.options.enumerated()), id: \.offset) { idx, option in
                        let isSelected = answers[q.id] == idx
                        Button {
                            answers[q.id] = idx
                        } label: {
                            HStack(spacing: 12) {
                                Text("\(idx + 1)")
                                    .font(.subheadline.bold())
                                    .foregroundColor(isSelected ? .white : AppTheme.navy)
                                    .frame(width: 28, height: 28)
                                    .background(isSelected ? AppTheme.navy : AppTheme.background)
                                    .clipShape(Circle())
                                Text(option)
                                    .font(.subheadline)
                                    .foregroundColor(AppTheme.textPrimary)
                                    .multilineTextAlignment(.leading)
                                Spacer()
                            }
                            .padding(14)
                            .background(isSelected ? AppTheme.navy.opacity(0.08) : AppTheme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(isSelected ? AppTheme.navy : AppTheme.border, lineWidth: isSelected ? 2 : 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                HStack(spacing: 12) {
                    if currentIndex > 0 {
                        Button {
                            currentIndex -= 1
                        } label: {
                            Text("अघिल्लो")
                                .font(.headline)
                                .foregroundColor(AppTheme.navy)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(AppTheme.surface)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.border, lineWidth: 1))
                        }
                    }

                    if currentIndex < exam.questions.count - 1 {
                        Button {
                            currentIndex += 1
                        } label: {
                            Text("अर्को प्रश्न (Next)")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(AppTheme.navy)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    } else {
                        Button {
                            submitExam()
                        } label: {
                            Text("परीक्षा बुझाउनुहोस् (Submit)")
                                .font(.headline)
                                .foregroundColor(AppTheme.darkNavy)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(AppTheme.gold)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }
            }
            .padding(16)
            .adaptiveContentWidth()
        }
    }

    private var resultView: some View {
        let total = exam.questions.count
        let pct = total > 0 ? Int((Double(scoreCount) / Double(total) * 100.0).rounded()) : 0
        let passed = pct >= 80

        return ScrollView {
            VStack(spacing: 16) {
                VStack(spacing: 10) {
                    Image(systemName: passed ? "checkmark.seal.fill" : "chart.line.uptrend.xyaxis.circle.fill")
                        .font(.system(size: 54))
                        .foregroundColor(passed ? AppTheme.success : AppTheme.gold)

                    Text(passed ? "उत्तीर्ण! (Passed)" : "थप अभ्यास आवश्यक (Keep Practicing)")
                        .font(.title2.bold())
                        .foregroundColor(.white)

                    Text("\(scoreCount) / \(total)  (\(pct)%)")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(AppTheme.gold)

                    Text("EPS-TOPIK लक्ष्य: ८०% वा बढी")
                        .font(.caption)
                        .foregroundColor(Color.white.opacity(0.8))
                }
                .padding(22)
                .frame(maxWidth: .infinity)
                .background(AppTheme.navy)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    Text("उत्तर समीक्षा / Answer Breakdown")
                        .font(.headline)
                        .foregroundColor(AppTheme.navy)

                    ForEach(Array(exam.questions.enumerated()), id: \.element.id) { idx, q in
                        let chosen = answers[q.id]
                        let correct = chosen == q.correctIndex
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Q\(idx + 1). \(q.nepaliPrompt)")
                                    .font(.subheadline.bold())
                                    .foregroundColor(AppTheme.textPrimary)
                                Spacer()
                                Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundColor(correct ? AppTheme.success : AppTheme.danger)
                            }
                            if let audio = q.audioText {
                                Text("अडियो: \(audio)")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(AppTheme.navy)
                            }
                            Text("सही उत्तर: \(q.options[q.correctIndex])")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(AppTheme.success)
                            Text(q.explanation)
                                .font(.caption)
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        .appCard(padding: 12)
                    }
                }

                Button {
                    dismiss()
                } label: {
                    Text("परीक्षा सूचीमा फर्कनुहोस् (Done)")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppTheme.navy)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
            .padding(16)
            .adaptiveContentWidth()
        }
    }

    private func submitExam() {
        guard !isSubmitted else { return }
        speech.stop()
        isSubmitted = true
        let elapsed = Int(Date().timeIntervalSince(startDate))
        let attempt = MockAttempt(
            id: UUID().uuidString,
            examID: exam.id,
            examTitle: exam.titleNepali,
            score: scoreCount,
            total: exam.questions.count,
            durationSeconds: max(1, elapsed),
            date: Date()
        )
        progress.recordMockAttempt(attempt)
    }
}
