import SwiftUI

struct PracticeView: View {
    @Binding var selectedSubTab: PracticeSubTab
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var speech: SpeechService

    @State private var currentQuestionIndex: Int = 0
    @State private var selectedOption: Int? = nil
    @State private var showTranscript: Bool = false
    @State private var sessionCorrect: Int = 0
    @State private var sessionAnswered: Int = 0

    private let questions = ContentRepository.listeningQuestions
    private let phrases = ContentRepository.workplacePhrases

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Practice Section", selection: $selectedSubTab) {
                    Text("सुन्ने अभ्यास (Listening)").tag(PracticeSubTab.listening)
                    Text("कार्यस्थलका वाक्य (Phrases)").tag(PracticeSubTab.phrases)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(AppTheme.surface)

                ScrollView {
                    VStack(spacing: 16) {
                        if selectedSubTab == .listening {
                            listeningSection
                        } else {
                            phrasesSection
                        }
                        BannerAdView()
                    }
                    .padding(16)
                    .adaptiveContentWidth()
                }
                .background(AppTheme.background.ignoresSafeArea())
            }
            .navigationTitle(progress.preferEnglishPrimary ? "Practice" : "अभ्यास")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Listening Drill
    private var listeningSection: some View {
        let q = questions[currentQuestionIndex]
        return VStack(spacing: 14) {
            HStack {
                Text("प्रश्न \(currentQuestionIndex + 1) / \(questions.count)")
                    .font(.subheadline.bold())
                    .foregroundColor(AppTheme.navy)
                Spacer()
                Text("सही: \(sessionCorrect)/\(sessionAnswered)")
                    .font(.caption.bold())
                    .foregroundColor(AppTheme.teal)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(AppTheme.teal.opacity(0.12))
                    .clipShape(Capsule())
            }

            // Audio Player Card
            VStack(spacing: 14) {
                Image(systemName: speech.isSpeaking ? "waveform.circle.fill" : "headphones.circle.fill")
                    .font(.system(size: 52))
                    .foregroundColor(AppTheme.gold)

                Text(q.promptNepali)
                    .font(.headline)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text(q.promptEnglish)
                    .font(.caption)
                    .foregroundColor(Color.white.opacity(0.8))

                HStack(spacing: 12) {
                    Button {
                        speech.speakKorean(q.koreanAudio, slow: false)
                    } label: {
                        Label("सुन्नुहोस् (Play)", systemImage: "play.fill")
                            .font(.subheadline.bold())
                            .padding(.horizontal, 18)
                            .padding(.vertical, 11)
                            .background(AppTheme.gold)
                            .foregroundColor(AppTheme.darkNavy)
                            .clipShape(Capsule())
                    }

                    Button {
                        speech.speakKorean(q.koreanAudio, slow: true)
                    } label: {
                        Label("बिस्तारै (Slow)", systemImage: "tortoise.fill")
                            .font(.subheadline.bold())
                            .padding(.horizontal, 16)
                            .padding(.vertical, 11)
                            .background(Color.white.opacity(0.16))
                            .foregroundColor(.white)
                            .clipShape(Capsule())
                    }
                }

                Button {
                    withAnimation { showTranscript.toggle() }
                } label: {
                    Text(showTranscript ? "कोरियन पाठ लुकाउनुहोस्" : "कोरियन पाठ हेर्नुहोस् (Transcript)")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppTheme.gold)
                }

                if showTranscript || selectedOption != nil {
                    VStack(spacing: 3) {
                        Text(q.koreanAudio)
                            .font(.headline)
                            .foregroundColor(.white)
                        Text(q.romanization)
                            .font(.caption)
                            .foregroundColor(Color.white.opacity(0.8))
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(
                    colors: [AppTheme.navy, AppTheme.darkNavy],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            // 4 Options
            VStack(spacing: 10) {
                ForEach(Array(q.options.enumerated()), id: \.offset) { idx, option in
                    let isChosen = selectedOption == idx
                    let isCorrect = idx == q.correctIndex
                    let bgColor: Color = {
                        guard selectedOption != nil else { return AppTheme.surface }
                        if isCorrect { return AppTheme.success.opacity(0.14) }
                        if isChosen { return AppTheme.danger.opacity(0.14) }
                        return AppTheme.surface
                    }()
                    let borderColor: Color = {
                        guard selectedOption != nil else { return AppTheme.border }
                        if isCorrect { return AppTheme.success }
                        if isChosen { return AppTheme.danger }
                        return AppTheme.border
                    }()

                    Button {
                        guard selectedOption == nil else { return }
                        selectedOption = idx
                        sessionAnswered += 1
                        let correct = (idx == q.correctIndex)
                        if correct { sessionCorrect += 1 }
                        progress.recordListeningAnswer(correct: correct)
                    } label: {
                        HStack(spacing: 12) {
                            Text("\(idx + 1)")
                                .font(.subheadline.bold())
                                .foregroundColor(isCorrect && selectedOption != nil ? .white : AppTheme.navy)
                                .frame(width: 28, height: 28)
                                .background(
                                    isCorrect && selectedOption != nil
                                    ? AppTheme.success
                                    : (isChosen && !isCorrect ? AppTheme.danger : AppTheme.background)
                                )
                                .clipShape(Circle())

                            Text(option)
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textPrimary)
                                .multilineTextAlignment(.leading)

                            Spacer()

                            if selectedOption != nil && isCorrect {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(AppTheme.success)
                            } else if isChosen && !isCorrect {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(AppTheme.danger)
                            }
                        }
                        .padding(14)
                        .background(bgColor)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(borderColor, lineWidth: (isCorrect || isChosen) && selectedOption != nil ? 2 : 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            if selectedOption != nil {
                VStack(alignment: .leading, spacing: 8) {
                    Text("व्याख्या / Explanation")
                        .font(.caption.bold())
                        .foregroundColor(AppTheme.teal)
                    Text(q.explanation)
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textPrimary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .appCard(padding: 14)

                Button {
                    selectedOption = nil
                    showTranscript = false
                    currentQuestionIndex = (currentQuestionIndex + 1) % questions.count
                } label: {
                    Text("अर्को प्रश्न (Next Question)")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppTheme.navy)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
        }
    }

    // MARK: - Workplace Phrases
    private var phrasesSection: some View {
        LazyVStack(spacing: 12) {
            ForEach(phrases) { phrase in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(phrase.situation)
                            .font(.caption2.bold())
                            .foregroundColor(AppTheme.teal)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(AppTheme.teal.opacity(0.12))
                            .clipShape(Capsule())
                        Spacer()
                        Button {
                            speech.speakKorean(phrase.korean)
                        } label: {
                            Label("सुन्नुहोस्", systemImage: "speaker.wave.2.fill")
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(AppTheme.navy)
                                .foregroundColor(.white)
                                .clipShape(Capsule())
                        }
                    }

                    Text(phrase.korean)
                        .font(.title3.bold())
                        .foregroundColor(AppTheme.navy)
                    Text(phrase.romanization)
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                    Divider()
                    Text(phrase.nepali)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(AppTheme.textPrimary)
                    Text(phrase.english)
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                }
                .appCard(padding: 14)
            }
        }
    }
}
