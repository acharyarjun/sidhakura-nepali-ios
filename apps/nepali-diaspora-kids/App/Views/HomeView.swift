import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var speech: SpeechService
    @Binding var selectedTab: AppTab
    @Binding var preferredLetterGroup: LetterGroup
    @Binding var preferredWordsSection: WordsSection

    @State private var wordBounce = false

    private let wordOfDay = NepaliData.wordOfTheDay

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    welcomeBanner
                    progressCard
                    wordOfTheDayCard
                    quickLessonsSection
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 28)
                .frame(maxWidth: 820)
                .frame(maxWidth: .infinity)
            }
            .background(AppTheme.creamBackground.ignoresSafeArea())
            .navigationTitle("Nepali Kids")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var welcomeBanner: some View {
        ZStack(alignment: .leading) {
            LinearGradient(
                colors: [AppTheme.saffron, AppTheme.crimson],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))

            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("नमस्ते! Namaste!")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)

                    Text("Let's learn Nepali letters, words & numbers together.")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.95))
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 8) {
                        Label("100% Offline", systemImage: "checkmark.shield.fill")
                        Label("Kid-Safe", systemImage: "heart.fill")
                    }
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.92))
                    .padding(.top, 4)
                }

                Spacer(minLength: 4)

                VStack(spacing: 4) {
                    Text("🏔️")
                        .font(.system(size: 46))
                    Text("🇳🇵")
                        .font(.system(size: 28))
                }
                .padding(10)
                .background(Color.white.opacity(0.18))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .padding(20)
        }
        .shadow(color: AppTheme.saffron.opacity(0.28), radius: 12, x: 0, y: 6)
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("My Learning Journey")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.inkDark)
                Spacer()
                Text("मेरो प्रगति")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.saffron)
            }

            HStack(spacing: 12) {
                statPill(
                    emoji: "⭐",
                    value: "\(progress.stars)",
                    label: "Stars",
                    color: AppTheme.marigold
                )
                statPill(
                    emoji: "🔥",
                    value: "\(progress.streakDays)d",
                    label: "Streak",
                    color: AppTheme.saffron
                )
                statPill(
                    emoji: "🔤",
                    value: "\(progress.practicedLetters.count)/\(NepaliData.allLetters.count)",
                    label: "Letters",
                    color: AppTheme.skyBlue
                )
                statPill(
                    emoji: "🧩",
                    value: "\(progress.practicedWords.count)/\(NepaliData.words.count)",
                    label: "Words",
                    color: AppTheme.emerald
                )
            }
        }
        .padding(18)
        .kidCard(borderColor: AppTheme.marigold.opacity(0.35))
    }

    private func statPill(emoji: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(emoji)
                .font(.system(size: 22))
            Text(value)
                .font(.system(size: 17, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.inkDark)
                .minimumScaleFactor(0.75)
                .lineLimit(1)
            Text(label)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundColor(AppTheme.inkMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var wordOfTheDayCard: some View {
        Button {
            speech.speak(nepali: wordOfDay.nepali, romanized: wordOfDay.romanized)
            progress.markWordPracticed(wordOfDay.id)
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                wordBounce = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                wordBounce = false
            }
        } label: {
            HStack(spacing: 16) {
                Text(wordOfDay.emoji)
                    .font(.system(size: 50))
                    .frame(width: 74, height: 74)
                    .background(AppTheme.skyBlue.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .scaleEffect(wordBounce ? 1.12 : 1.0)

                VStack(alignment: .leading, spacing: 4) {
                    Text("WORD OF THE DAY • आजको शब्द")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.skyBlue)
                    Text(wordOfDay.nepali)
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.inkDark)
                    Text("\(wordOfDay.romanized) — \(wordOfDay.english)")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(AppTheme.inkMuted)
                }

                Spacer()

                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.white)
                    .frame(width: 46, height: 46)
                    .background(AppTheme.skyBlue)
                    .clipShape(Circle())
            }
            .padding(16)
            .kidCard(borderColor: AppTheme.skyBlue.opacity(0.3))
        }
        .buttonStyle(.plain)
    }

    private var quickLessonsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Start Playing • खेल्दै सिकौँ")
                .font(.system(size: 19, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.inkDark)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 14)], spacing: 14) {
                lessonTile(
                    title: "Vowels",
                    nepali: "स्वर (अ–अः)",
                    subtitle: "13 letters + trace",
                    emoji: "🌈",
                    color: AppTheme.saffron
                ) {
                    preferredLetterGroup = .vowels
                    selectedTab = .alphabet
                }

                lessonTile(
                    title: "Consonants",
                    nepali: "व्यञ्जन (क–ज्ञ)",
                    subtitle: "36 letters + trace",
                    emoji: "🪷",
                    color: AppTheme.berry
                ) {
                    preferredLetterGroup = .consonants
                    selectedTab = .alphabet
                }

                lessonTile(
                    title: "Picture Words",
                    nepali: "चित्र र शब्द",
                    subtitle: "5 fun themes",
                    emoji: "🐘",
                    color: AppTheme.emerald
                ) {
                    preferredWordsSection = .words
                    selectedTab = .words
                }

                lessonTile(
                    title: "Numbers १–२०",
                    nepali: "संख्या सिकौँ",
                    subtitle: "Count 1 to 20",
                    emoji: "🔢",
                    color: AppTheme.skyBlue
                ) {
                    preferredWordsSection = .numbers
                    selectedTab = .words
                }

                lessonTile(
                    title: "Mini Quiz",
                    nepali: "रमाइलो खेल",
                    subtitle: "Win shiny stars!",
                    emoji: "🏆",
                    color: AppTheme.crimson
                ) {
                    selectedTab = .quiz
                }
            }
        }
    }

    private func lessonTile(
        title: String,
        nepali: String,
        subtitle: String,
        emoji: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(emoji)
                        .font(.system(size: 34))
                    Spacer()
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(color.opacity(0.85))
                }

                Text(title)
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.inkDark)

                Text(nepali)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(color)

                Text(subtitle)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.inkMuted)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(color.opacity(0.28), lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}
