import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var progress: ProgressStore
    @State private var showSettings = false

    let onOpenHangul: () -> Void
    let onOpenVocab: () -> Void
    let onOpenListening: () -> Void
    let onOpenMockTests: () -> Void

    private var totalVocab: Int { ContentRepository.vocabWords.count }
    private var totalHangul: Int { ContentRepository.hangulItems.count }
    private var totalListening: Int { ContentRepository.listeningQuestions.count }
    private var totalMocks: Int { ContentRepository.mockExams.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Hero Banner
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(progress.preferEnglishPrimary ? "Prepare for Work in Korea" : "कोरियामा काम गर्न जाने तयारी")
                                    .font(.title2.bold())
                                    .foregroundColor(.white)
                                Text(progress.preferEnglishPrimary ? "कोरियामा काम गर्न जाने तयारी • EPS-TOPIK" : "EPS-TOPIK Self-Study Companion")
                                    .font(.subheadline)
                                    .foregroundColor(AppTheme.gold)
                            }
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: "flame.fill")
                                    .foregroundColor(AppTheme.gold)
                                Text("\(progress.streakDays)d")
                                    .font(.subheadline.bold())
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.14))
                            .clipShape(Capsule())
                        }

                        Text("यो अनौपचारिक तयारी एप हो। HRD Korea सँग सम्बन्ध छैन। Unofficial EPS-TOPIK study aid — not affiliated with HRD Korea.")
                            .font(.caption)
                            .foregroundColor(Color.white.opacity(0.84))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        LinearGradient(
                            colors: [AppTheme.navy, AppTheme.darkNavy],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: AppTheme.navy.opacity(0.18), radius: 10, x: 0, y: 5)

                    // Two Stat Counters
                    HStack(spacing: 12) {
                        StatCounterCard(
                            title: progress.preferEnglishPrimary ? "Words Learned" : "सिकेका शब्द",
                            subtitle: progress.preferEnglishPrimary ? "सिकेका शब्द" : "Words Learned",
                            value: "\(progress.learnedWordIDs.count)/\(totalVocab)",
                            accentColor: AppTheme.navy
                        )
                        StatCounterCard(
                            title: progress.preferEnglishPrimary ? "Daily Review" : "आज दोहोर्याउने",
                            subtitle: progress.preferEnglishPrimary ? "आज दोहोर्याउने" : "Daily Review",
                            value: "\(progress.todayReviewDue)",
                            accentColor: AppTheme.gold
                        )
                    }

                    // Quick Access Cards (Matching Android Layout)
                    VStack(spacing: 12) {
                        HomeQuickCard(
                            titleNepali: "हङ्गुल आधार",
                            titleEnglish: "Hangul Basics",
                            subtitle: "व्यञ्जन र स्वर उच्चारण सहित",
                            countText: "\(totalHangul)",
                            barColor: AppTheme.teal,
                            icon: "character.book.closed.fill",
                            action: onOpenHangul
                        )
                        .accessibilityIdentifier("home_card_hangul")

                        HomeQuickCard(
                            titleNepali: "शब्दावली",
                            titleEnglish: "Vocabulary",
                            subtitle: "कार्यस्थल, सुरक्षा र दैनिक शब्द",
                            countText: "\(totalVocab)",
                            barColor: AppTheme.navy,
                            icon: "rectangle.stack.fill",
                            action: onOpenVocab
                        )
                        .accessibilityIdentifier("home_card_vocab")

                        HomeQuickCard(
                            titleNepali: "सुन्ने अभ्यास",
                            titleEnglish: "Listening Practice",
                            subtitle: "कोरियन अडियो (ko-KR) अभ्यास",
                            countText: "\(totalListening)",
                            barColor: AppTheme.teal,
                            icon: "headphones",
                            action: onOpenListening
                        )
                        .accessibilityIdentifier("home_card_listening")

                        HomeQuickCard(
                            titleNepali: "समयसहित नमुना परीक्षा",
                            titleEnglish: "Timed Mock Tests",
                            subtitle: "पढाइ, सुनाइ र मिश्रित परीक्षा",
                            countText: "\(totalMocks)",
                            barColor: AppTheme.gold,
                            icon: "timer",
                            action: onOpenMockTests
                        )
                        .accessibilityIdentifier("home_card_mock")
                    }

                    // Offline Note
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.shield.fill")
                            .foregroundColor(AppTheme.teal)
                        Text("पाठ अफलाइन चल्छ। विज्ञापनका लागि इन्टरनेट चाहिन्छ। Lessons work offline.")
                            .font(.caption)
                            .foregroundColor(AppTheme.textSecondary)
                        Spacer()
                    }
                    .padding(.horizontal, 4)

                    BannerAdView()
                }
                .padding(16)
                .adaptiveContentWidth()
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(progress.preferEnglishPrimary ? "EPS-TOPIK Prep" : "कोरियन EPS-TOPIK तयारी")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(.white)
                    }
                    .accessibilityIdentifier("home_settings_button")
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsSheetView()
            }
        }
    }
}

private struct StatCounterCard: View {
    let title: String
    let subtitle: String
    let value: String
    let accentColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary)
            Text(value)
                .font(.title.bold())
                .foregroundColor(AppTheme.textPrimary)
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(accentColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard(padding: 14)
    }
}

private struct HomeQuickCard: View {
    let titleNepali: String
    let titleEnglish: String
    let subtitle: String
    let countText: String
    let barColor: Color
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(barColor)
                    .frame(width: 6, height: 48)

                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(barColor)
                    .frame(width: 34, height: 34)
                    .background(barColor.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(titleNepali)
                        .font(.headline)
                        .foregroundColor(AppTheme.textPrimary)
                    Text("\(titleEnglish) • \(subtitle)")
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                        .lineLimit(1)
                }

                Spacer()

                Text(countText)
                    .font(.subheadline.bold())
                    .foregroundColor(AppTheme.navy)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(AppTheme.background)
                    .clipShape(Capsule())

                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundColor(AppTheme.textSecondary)
            }
            .appCard(padding: 14)
        }
        .buttonStyle(.plain)
    }
}

struct SettingsSheetView: View {
    @EnvironmentObject private var progress: ProgressStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("भाषा / Display Language") {
                    Toggle("English Labels First", isOn: $progress.preferEnglishPrimary)
                }
                Section("अस्वीकरण / Disclaimer") {
                    Text("यो अनौपचारिक EPS-TOPIK अध्ययन सहयोगी एप हो। यो HRD Korea वा कुनै सरकारी निकायसँग आबद्ध छैन।\n\nThis is an unofficial EPS-TOPIK study aid created by Sidhakura and is not affiliated with HRD Korea.")
                        .font(.footnote)
                        .foregroundColor(AppTheme.textSecondary)
                }
                Section("जानकारी / About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    HStack {
                        Text("Publisher")
                        Spacer()
                        Text("Sidhakura")
                            .foregroundColor(AppTheme.textSecondary)
                    }
                }
            }
            .navigationTitle("सेटिङ / Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("बन्द / Done") { dismiss() }
                        .foregroundColor(AppTheme.gold)
                }
            }
        }
    }
}
