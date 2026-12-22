import SwiftUI

struct ProgressViewTab: View {
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var speech: SpeechService
    @State private var showResetConfirm = false

    let onReviewWeakWords: () -> Void

    private var totalWords: Int { ContentRepository.vocabWords.count }
    private var masteryPercent: Int {
        guard totalWords > 0 else { return 0 }
        return Int((Double(progress.learnedWordIDs.count) / Double(totalWords) * 100.0).rounded())
    }

    private var weakWords: [VocabWord] {
        ContentRepository.vocabWords.filter { progress.weakWordIDs.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Mastery Summary Banner
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .stroke(Color.white.opacity(0.2), lineWidth: 9)
                            Circle()
                                .trim(from: 0, to: CGFloat(masteryPercent) / 100.0)
                                .stroke(AppTheme.gold, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            Text("\(masteryPercent)%")
                                .font(.title3.bold())
                                .foregroundColor(.white)
                        }
                        .frame(width: 78, height: 78)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("समग्र प्रगति (Overall Mastery)")
                                .font(.headline)
                                .foregroundColor(.white)
                            Text("सिकेका शब्द: \(progress.learnedWordIDs.count) / \(totalWords)")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.gold)
                            Text("निरन्तर अध्ययन: \(progress.streakDays) दिन (\(progress.streakDays)-day streak)")
                                .font(.caption)
                                .foregroundColor(Color.white.opacity(0.85))
                        }
                        Spacer()
                    }
                    .padding(18)
                    .background(AppTheme.navy)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    // Metrics Grid
                    HStack(spacing: 12) {
                        MetricTile(title: "सुनाइ सटीकता", subtitle: "Listening", value: "\(progress.listeningAccuracyPercent)%", color: AppTheme.teal)
                        MetricTile(title: "उत्कृष्ट परीक्षा", subtitle: "Best Mock", value: "\(progress.bestMockScorePercent)%", color: AppTheme.gold)
                        MetricTile(title: "कमजोर शब्द", subtitle: "To Review", value: "\(weakWords.count)", color: AppTheme.navy)
                    }

                    // Category Mastery
                    VStack(alignment: .leading, spacing: 12) {
                        Text("विषयगत प्रगति (Category Mastery)")
                            .font(.headline)
                            .foregroundColor(AppTheme.navy)

                        ForEach(VocabCategory.allCases.filter { $0 != .all }) { cat in
                            let catWords = ContentRepository.vocabWords.filter { $0.category == cat }
                            let learnedInCat = catWords.filter { progress.learnedWordIDs.contains($0.id) }.count
                            let ratio = catWords.isEmpty ? 0 : Double(learnedInCat) / Double(catWords.count)

                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(cat.rawValue)
                                        .font(.caption.weight(.semibold))
                                        .foregroundColor(AppTheme.textPrimary)
                                    Spacer()
                                    Text("\(learnedInCat)/\(catWords.count)")
                                        .font(.caption.bold())
                                        .foregroundColor(AppTheme.teal)
                                }
                                ProgressView(value: ratio)
                                    .tint(AppTheme.teal)
                            }
                        }
                    }
                    .appCard(padding: 16)

                    // Weak Words Review
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("कमजोर शब्द दोहोर्याउनुहोस् (Weak Words)")
                                .font(.headline)
                                .foregroundColor(AppTheme.navy)
                            Spacer()
                            Button("अभ्यास") {
                                onReviewWeakWords()
                            }
                            .font(.caption.bold())
                            .foregroundColor(AppTheme.teal)
                        }

                        if weakWords.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                    .font(.title2)
                                    .foregroundColor(AppTheme.gold)
                                Text("अहिले कमजोर शब्दहरू छैनन्! शब्दावली फ्ल्याशकार्डमा 'दोहोर्याउने' थिच्दा यहाँ देखिन्छ।")
                                    .font(.caption)
                                    .foregroundColor(AppTheme.textSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                        } else {
                            ForEach(weakWords) { word in
                                HStack(spacing: 10) {
                                    Button {
                                        speech.speakKorean(word.korean)
                                    } label: {
                                        Image(systemName: "speaker.wave.2.fill")
                                            .foregroundColor(AppTheme.navy)
                                            .padding(8)
                                            .background(AppTheme.background)
                                            .clipShape(Circle())
                                    }
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("\(word.korean) (\(word.romanization))")
                                            .font(.subheadline.bold())
                                            .foregroundColor(AppTheme.navy)
                                        Text("\(word.nepali) — \(word.english)")
                                            .font(.caption)
                                            .foregroundColor(AppTheme.textSecondary)
                                    }
                                    Spacer()
                                    Button {
                                        progress.markWordLearned(word.id)
                                    } label: {
                                        Text("सिकेँ")
                                            .font(.caption.bold())
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(AppTheme.success)
                                            .foregroundColor(.white)
                                            .clipShape(Capsule())
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                    .appCard(padding: 16)

                    // Recent Mock Attempts
                    if !progress.mockAttempts.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("नमुना परीक्षा इतिहास (Mock History)")
                                .font(.headline)
                                .foregroundColor(AppTheme.navy)

                            ForEach(progress.mockAttempts.prefix(5)) { attempt in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(attempt.examTitle)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundColor(AppTheme.textPrimary)
                                        Text(attempt.date, style: .date)
                                            .font(.caption2)
                                            .foregroundColor(AppTheme.textSecondary)
                                    }
                                    Spacer()
                                    Text("\(attempt.score)/\(attempt.total) (\(attempt.percentage)%)")
                                        .font(.subheadline.bold())
                                        .foregroundColor(attempt.passed ? AppTheme.success : AppTheme.gold)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .appCard(padding: 16)
                    }

                    Button(role: .destructive) {
                        showResetConfirm = true
                    } label: {
                        Text("प्रगति रिसेट गर्नुहोस् (Reset Progress)")
                            .font(.footnote.weight(.semibold))
                            .foregroundColor(AppTheme.danger)
                            .padding(.vertical, 8)
                    }

                    BannerAdView()
                }
                .padding(16)
                .adaptiveContentWidth()
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(progress.preferEnglishPrimary ? "Progress" : "प्रगति")
            .navigationBarTitleDisplayMode(.inline)
            .alert("प्रगति रिसेट गर्ने?", isPresented: $showResetConfirm) {
                Button("रद्द (Cancel)", role: .cancel) {}
                Button("रिसेट (Reset)", role: .destructive) {
                    progress.resetAllProgress()
                }
            } message: {
                Text("तपाईंका सिकेका शब्दहरू र नमुना परीक्षाको नतिजा मेटिनेछ।")
            }
        }
    }
}

private struct MetricTile: View {
    let title: String
    let subtitle: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.bold())
                .foregroundColor(color)
            Text(title)
                .font(.caption2.bold())
                .foregroundColor(AppTheme.textPrimary)
                .lineLimit(1)
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .appCard(padding: 12)
    }
}
