import SwiftUI

struct PracticeView: View {
    @EnvironmentObject var store: StudyStore
    @Binding var pastOnlyFilter: Bool
    @State private var selectedLevel: ExamLevel? = nil
    @State private var activeQuizSet: QuizSet? = nil

    private var lang: AppLanguage { store.language }

    private var filteredSets: [QuizSet] {
        StudyData.quizSets.filter { set in
            let levelMatch = (selectedLevel == nil || set.level == selectedLevel)
            let pastMatch = (!pastOnlyFilter || set.isPastSet)
            return levelMatch && pastMatch
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    levelFilterBar

                    Toggle(isOn: $pastOnlyFilter) {
                        Text(lang == .nepali ? "विगतका PSC प्रश्न सेट मात्र देखाउनुहोस्" : "Show Past PSC Question Sets only")
                            .font(.subheadline.weight(.medium))
                    }
                    .tint(Theme.crimson)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Theme.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    LazyVStack(spacing: 12) {
                        ForEach(filteredSets) { set in
                            quizSetCard(set)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: 820)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.warmBg.ignoresSafeArea())
            .navigationTitle(lang == .nepali ? "अभ्यास र विगतका प्रश्न" : "Practice & Past Sets")
            .navigationBarTitleDisplayMode(.inline)
            .background(
                NavigationLink(
                    isActive: Binding(
                        get: { activeQuizSet != nil },
                        set: { isActive in
                            if !isActive { activeQuizSet = nil }
                        }
                    )
                ) {
                    if let quizSet = activeQuizSet {
                        QuizSessionView(quizSet: quizSet)
                    } else {
                        EmptyView()
                    }
                } label: {
                    EmptyView()
                }
                .hidden()
            )
        }
    }

    private var levelFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                levelChip(title: lang == .nepali ? "सबै तह" : "All Levels", selected: selectedLevel == nil) {
                    selectedLevel = nil
                }
                ForEach(ExamLevel.allCases) { level in
                    levelChip(title: level.title.value(lang), selected: selectedLevel == level) {
                        selectedLevel = level
                    }
                }
            }
        }
    }

    private func levelChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(selected ? Theme.crimson : Theme.cardBg)
                .foregroundColor(selected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func quizSetCard(_ set: QuizSet) -> some View {
        let best = store.bestScore(for: set.id)
        return Button {
            activeQuizSet = set
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    PSCBadge(text: set.level.title.value(lang), color: Theme.crimson)
                    PSCBadge(text: set.yearLabel.value(lang), color: Theme.gold)
                    Spacer()
                    if let best {
                        Text("\(best.score)/\(best.total)")
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Theme.success.opacity(0.14))
                            .foregroundColor(Theme.success)
                            .clipShape(Capsule())
                    }
                }

                Text(set.title.value(lang))
                    .font(.headline)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)

                Text(set.subtitle.value(lang))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)

                HStack {
                    Label(
                        "\(set.questions.count) \(lang == .nepali ? "प्रश्न" : "Questions")",
                        systemImage: "list.bullet.rectangle"
                    )
                    .font(.caption.weight(.medium))
                    .foregroundColor(.secondary)

                    Spacer()

                    Text(lang == .nepali ? "अभ्यास सुरु गर्नुहोस् →" : "Start Quiz →")
                        .font(.subheadline.bold())
                        .foregroundColor(Theme.crimson)
                }
            }
            .padding(16)
            .background(Theme.cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("quizSet_\(set.id)")
    }
}
