import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: StudyStore
    let onOpenAffairs: () -> Void
    let onOpenPractice: (Bool) -> Void

    private var lang: AppLanguage { store.language }
    private var dailyQ: QuizQuestion { StudyData.dailyFeaturedQuestion }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    heroHeader
                    quickStatsRow
                    dailyQuestionCard
                    quickStartSection
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: 820)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.warmBg.ignoresSafeArea())
            .navigationTitle(lang == .nepali ? "लोक सेवा डेली" : "Lok Sewa Daily")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: store.toggleLanguage) {
                        HStack(spacing: 4) {
                            Image(systemName: "globe")
                            Text(lang.toggleLabel)
                                .fontWeight(.semibold)
                        }
                        .font(.subheadline)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Theme.crimson.opacity(0.12))
                        .foregroundColor(Theme.crimson)
                        .clipShape(Capsule())
                    }
                    .accessibilityIdentifier("languageToggleButton")
                }
            }
        }
    }

    private var heroHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(lang == .nepali ? "नमस्ते, परीक्षार्थी!" : "Namaste, Aspirant!")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    Text(
                        lang == .nepali
                        ? "खरिदार, ना.सु. र शाखा अधिकृतको दैनिक तयारी"
                        : "Daily prep for Kharidar, Nayab Subba & Section Officer"
                    )
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.88))
                }
                Spacer()
                HStack(spacing: 5) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(Theme.gold)
                    Text("\(store.streakDays) \(lang == .nepali ? "दिन" : "d")")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.16))
                .clipShape(Capsule())
            }
        }
        .padding(18)
        .background(Theme.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var quickStatsRow: some View {
        HStack(spacing: 10) {
            statTile(
                icon: "flame.fill",
                color: Theme.gold,
                value: "\(store.streakDays)",
                label: lang == .nepali ? "दैनिक स्ट्रीक" : "Day Streak"
            )
            statTile(
                icon: "target",
                color: Theme.success,
                value: "\(store.accuracyPercent)%",
                label: lang == .nepali ? "शुद्धता" : "Accuracy"
            )
            statTile(
                icon: "checkmark.seal.fill",
                color: Theme.crimson,
                value: "\(store.completedSetCount)/\(StudyData.quizSets.count)",
                label: lang == .nepali ? "पूरा सेट" : "Sets Done"
            )
        }
    }

    private func statTile(icon: String, color: Color, value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundColor(color)
            Text(value)
                .font(.title3.bold())
                .foregroundColor(.primary)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Theme.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var dailyQuestionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(
                    lang == .nepali ? "आजको विशेष GK प्रश्न" : "Daily Featured GK Question",
                    systemImage: "sparkles"
                )
                .font(.subheadline.bold())
                .foregroundColor(Theme.crimson)
                Spacer()
                PSCBadge(text: dailyQ.tag.value(lang), color: Theme.gold)
            }

            Text(dailyQ.prompt.value(lang))
                .font(.headline)
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 8) {
                ForEach(Array(dailyQ.options.enumerated()), id: \.offset) { idx, option in
                    Button {
                        if store.dailySelectedOption == nil {
                            store.dailySelectedOption = idx
                            store.recordStudyActivity()
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Text(["क", "ख", "ग", "घ"][idx])
                                .font(.caption.bold())
                                .frame(width: 24, height: 24)
                                .background(optionBadgeBg(idx))
                                .foregroundColor(optionBadgeFg(idx))
                                .clipShape(Circle())
                            Text(option.value(lang))
                                .font(.subheadline)
                                .foregroundColor(.primary)
                                .multilineTextAlignment(.leading)
                            Spacer()
                            if let selected = store.dailySelectedOption {
                                if idx == dailyQ.correctIndex {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(Theme.success)
                                } else if idx == selected {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(Theme.danger)
                                }
                            }
                        }
                        .padding(11)
                        .background(optionRowBg(idx))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(optionBorder(idx), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }

            if store.dailySelectedOption != nil {
                VStack(alignment: .leading, spacing: 4) {
                    Text(lang == .nepali ? "व्याख्या:" : "Explanation:")
                        .font(.caption.bold())
                        .foregroundColor(Theme.crimson)
                    Text(dailyQ.explanation.value(lang))
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.crimson.opacity(0.07))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(16)
        .background(Theme.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func optionBadgeBg(_ idx: Int) -> Color {
        guard let selected = store.dailySelectedOption else { return Theme.crimson.opacity(0.12) }
        if idx == dailyQ.correctIndex { return Theme.success }
        if idx == selected { return Theme.danger }
        return Color.secondary.opacity(0.15)
    }

    private func optionBadgeFg(_ idx: Int) -> Color {
        guard let selected = store.dailySelectedOption else { return Theme.crimson }
        if idx == dailyQ.correctIndex || idx == selected { return .white }
        return .secondary
    }

    private func optionRowBg(_ idx: Int) -> Color {
        guard let selected = store.dailySelectedOption else { return Theme.warmBg }
        if idx == dailyQ.correctIndex { return Theme.success.opacity(0.10) }
        if idx == selected { return Theme.danger.opacity(0.10) }
        return Theme.warmBg
    }

    private func optionBorder(_ idx: Int) -> Color {
        guard let selected = store.dailySelectedOption else { return Color.secondary.opacity(0.18) }
        if idx == dailyQ.correctIndex { return Theme.success }
        if idx == selected { return Theme.danger }
        return Color.secondary.opacity(0.15)
    }

    private var quickStartSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(lang == .nepali ? "द्रुत सुरुवात" : "Quick Start")
                .font(.headline)
                .padding(.horizontal, 2)

            quickStartCard(
                title: lang == .nepali ? "समसामयिक घटनाक्रम" : "Current Affairs",
                subtitle: lang == .nepali
                    ? "नेपाल, अर्थतन्त्र, संविधान र अन्तर्राष्ट्रिय बुँदाहरू"
                    : "Nepal, Economy, Constitution & International notes",
                icon: "newspaper.fill",
                accent: Theme.crimson,
                action: onOpenAffairs
            )

            quickStartCard(
                title: lang == .nepali ? "दैनिक GK अभ्यास क्विज" : "Practice GK Quizzes",
                subtitle: lang == .nepali
                    ? "खरिदार, ना.सु. र शाखा अधिकृत नमुना प्रश्नोत्तर"
                    : "Interactive MCQs with instant explanations",
                icon: "bolt.fill",
                accent: Theme.gold,
                action: { onOpenPractice(false) }
            )

            quickStartCard(
                title: lang == .nepali ? "विगतका PSC प्रश्न सेट" : "Past PSC Question Sets",
                subtitle: lang == .nepali
                    ? "लोक सेवा आयोगका विगतका प्रश्नहरूको सङ्ग्रह"
                    : "Curated previous-year PSC exam question sets",
                icon: "doc.text.magnifyingglass",
                accent: Theme.deepCrimson,
                action: { onOpenPractice(true) }
            )
        }
    }

    private func quickStartCard(
        title: String,
        subtitle: String,
        icon: String,
        accent: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(accent)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.bold())
                    .foregroundColor(.secondary)
            }
            .padding(14)
            .background(Theme.cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
