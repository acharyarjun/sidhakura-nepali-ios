import SwiftUI

struct ProgressViewTab: View {
    @EnvironmentObject var store: StudyStore
    @State private var showResetConfirm = false

    private var lang: AppLanguage { store.language }

    private var bookmarkedAffairs: [CurrentAffairItem] {
        StudyData.currentAffairs.filter { store.isBookmarked($0.id) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    overviewCard
                    recentQuizzesSection
                    bookmarksSection
                    disclaimerCard
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: 820)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.warmBg.ignoresSafeArea())
            .navigationTitle(lang == .nepali ? "मेरो प्रगति" : "My Progress")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(lang == .nepali ? "रिसेट" : "Reset") {
                        showResetConfirm = true
                    }
                    .foregroundColor(Theme.crimson)
                }
            }
            .confirmationDialog(
                lang == .nepali ? "प्रगति रिसेट गर्ने?" : "Reset all study progress?",
                isPresented: $showResetConfirm,
                titleVisibility: .visible
            ) {
                Button(lang == .nepali ? "हो, रिसेट गर्नुहोस्" : "Reset Progress", role: .destructive) {
                    store.resetProgress()
                }
                Button(lang == .nepali ? "रद्द गर्नुहोस्" : "Cancel", role: .cancel) {}
            }
        }
    }

    private var overviewCard: some View {
        VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(lang == .nepali ? "समग्र शुद्धता" : "Overall Accuracy")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("\(store.accuracyPercent)%")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(Theme.crimson)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Label(
                        "\(store.streakDays) \(lang == .nepali ? "दिन स्ट्रीक" : "Day Streak")",
                        systemImage: "flame.fill"
                    )
                    .font(.subheadline.bold())
                    .foregroundColor(Theme.gold)
                    Text(
                        lang == .nepali
                        ? "\(store.totalCorrectAnswers)/\(store.totalQuestionsAnswered) सही उत्तर"
                        : "\(store.totalCorrectAnswers)/\(store.totalQuestionsAnswered) correct"
                    )
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
            }

            Divider()

            HStack {
                miniMetric(
                    value: "\(store.quizResults.count)",
                    label: lang == .nepali ? "प्रयास गरिएका क्विज" : "Quizzes Taken"
                )
                Spacer()
                miniMetric(
                    value: "\(store.completedSetCount)/\(StudyData.quizSets.count)",
                    label: lang == .nepali ? "पूरा गरिएका सेट" : "Unique Sets"
                )
                Spacer()
                miniMetric(
                    value: "\(bookmarkedAffairs.count)",
                    label: lang == .nepali ? "बुकमार्क" : "Bookmarks"
                )
            }
        }
        .padding(16)
        .background(Theme.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func miniMetric(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline.bold())
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var recentQuizzesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(lang == .nepali ? "हालैका क्विज नतिजा" : "Recent Quiz Results")
                .font(.headline)

            if store.quizResults.isEmpty {
                Text(
                    lang == .nepali
                    ? "अहिलेसम्म कुनै क्विज पूरा गरिएको छैन। अभ्यास ट्याबबाट सुरु गर्नुहोस्!"
                    : "No completed quizzes yet. Start one from the Practice tab!"
                )
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            } else {
                ForEach(store.quizResults.prefix(5)) { res in
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(lang == .nepali ? res.setTitleNe : res.setTitleEn)
                                .font(.subheadline.weight(.semibold))
                            Text(res.date.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Text("\(res.score)/\(res.total) (\(res.percent)%)")
                            .font(.subheadline.bold())
                            .foregroundColor(res.percent >= 70 ? Theme.success : Theme.crimson)
                    }
                    .padding(13)
                    .background(Theme.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private var bookmarksSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(lang == .nepali ? "बुकमार्क गरिएका समसामयिक" : "Bookmarked Current Affairs")
                .font(.headline)

            if bookmarkedAffairs.isEmpty {
                Text(
                    lang == .nepali
                    ? "महत्वपूर्ण समसामयिक बुँदाहरू बुकमार्क गरेर यहाँ छिटो पुनरावलोकन गर्नुहोस्।"
                    : "Bookmark important current affairs items to review them quickly here."
                )
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            } else {
                ForEach(bookmarkedAffairs) { item in
                    HStack(alignment: .top, spacing: 10) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.title.value(lang))
                                .font(.subheadline.weight(.semibold))
                            Text(item.examTip.value(lang))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Button {
                            store.toggleBookmark(item.id)
                        } label: {
                            Image(systemName: "bookmark.fill")
                                .foregroundColor(Theme.gold)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(13)
                    .background(Theme.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private var disclaimerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(
                lang == .nepali ? "महत्वपूर्ण जानकारी (अस्वीकरण)" : "Unofficial Study Aid Disclaimer",
                systemImage: "exclamationmark.shield.fill"
            )
            .font(.subheadline.bold())
            .foregroundColor(Theme.crimson)

            Text(
                lang == .nepali
                ? "लोक सेवा डेली (Lok Sewa Daily) सिधाकुराद्वारा तयार गरिएको स्वतन्त्र, अनौपचारिक अध्ययन सहयोगी एप हो। यो एप लोक सेवा आयोग (Public Service Commission, Nepal) सँग आबद्ध, समर्थित वा आधिकारिक रूपमा जोडिएको छैन। आधिकारिक सूचना र पाठ्यक्रमका लागि psc.gov.np हेर्नुहोस्।"
                : "Lok Sewa Daily is an independent, unofficial study aid published by Sidhakura. It is not affiliated with, endorsed by, or officially connected to the Public Service Commission (लोक सेवा आयोग, Nepal). Always verify official notices and syllabi at psc.gov.np."
            )
            .font(.caption)
            .foregroundColor(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.crimson.opacity(0.06))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Theme.crimson.opacity(0.20), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
