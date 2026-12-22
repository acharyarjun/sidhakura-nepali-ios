import SwiftUI

struct SubjectsView: View {
    @EnvironmentObject private var store: StudyStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(QuestionBank.subjects) { subject in
                        NavigationLink {
                            SubjectDetailView(subject: subject)
                        } label: {
                            subjectRow(subject)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("subject_\(subject.id.rawValue)")
                    }
                }
                .padding(16)
            }
            .background(AppTheme.canvas)
            .navigationTitle("Subjects • विषयहरू")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private func subjectRow(_ subject: SubjectInfo) -> some View {
        let color = AppTheme.color(for: subject.accentKey)
        let mastery = store.mastery(for: subject.id)
        return AcademicCard {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(color.opacity(0.14))
                        .frame(width: 52, height: 52)
                    Image(systemName: subject.iconName)
                        .font(.title2.weight(.semibold))
                        .foregroundColor(color)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(subject.titleEn)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text(subject.titleNp)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    HStack(spacing: 10) {
                        Label("\(subject.chapters.count) Chapters", systemImage: "folder.fill")
                        Label("\(subject.allQuestions.count) Qs", systemImage: "questionmark.circle.fill")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }

                Spacer()

                MasteryRing(progress: mastery, color: color, lineWidth: 5, size: 46)
            }
        }
    }
}

struct SubjectDetailView: View {
    @EnvironmentObject private var store: StudyStore
    let subject: SubjectInfo

    var body: some View {
        let accent = AppTheme.color(for: subject.accentKey)
        ScrollView {
            VStack(spacing: 14) {
                AcademicCard {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(subject.titleNp)
                                .font(.title3.weight(.bold))
                            Text("\(subject.chapters.count) Chapters • \(subject.allQuestions.count) SEE Practice Questions")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        MasteryRing(progress: store.mastery(for: subject.id), color: accent, size: 54)
                    }
                }

                ForEach(subject.chapters) { chapter in
                    AcademicCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(chapter.titleEn)
                                        .font(.headline)
                                    Text(chapter.titleNp)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                let mastered = chapter.questions.filter { store.correctIds.contains($0.id) }.count
                                Text("\(mastered)/\(chapter.questions.count)")
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(accent.opacity(0.14))
                                    .foregroundColor(accent)
                                    .clipShape(Capsule())
                            }

                            if !chapter.formulaNotes.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("KEY FORMULAS & NOTES • मुख्य सूत्र")
                                        .font(.caption2.weight(.bold))
                                        .tracking(0.8)
                                        .foregroundColor(accent)
                                    ForEach(chapter.formulaNotes) { note in
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(note.title)
                                                .font(.caption.weight(.semibold))
                                                .foregroundColor(.primary)
                                            Text(note.body)
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        .padding(10)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(AppTheme.canvas)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                }
                            }

                            NavigationLink {
                                ChapterPracticeView(
                                    titleEn: chapter.titleEn,
                                    titleNp: chapter.titleNp,
                                    questions: chapter.questions,
                                    accentColor: accent,
                                    isModal: false
                                )
                            } label: {
                                HStack {
                                    Image(systemName: "play.fill")
                                    Text("Practice Chapter (\(chapter.questions.count) Qs)")
                                        .fontWeight(.semibold)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                }
                                .font(.subheadline)
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 11)
                                .background(accent)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .accessibilityIdentifier("practice_\(chapter.id)")
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(AppTheme.canvas)
        .navigationTitle(subject.shortTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ChapterPracticeView: View {
    @EnvironmentObject private var store: StudyStore
    @Environment(\.dismiss) private var dismiss

    let titleEn: String
    let titleNp: String
    let questions: [SEEQuestion]
    let accentColor: Color
    let isModal: Bool

    @State private var currentIndex = 0
    @State private var selectedOption: Int? = nil
    @State private var sessionCorrect = 0
    @State private var isFinished = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if isFinished || questions.isEmpty {
                    completionCard
                } else {
                    questionCard(questions[currentIndex])
                }
            }
            .padding(16)
        }
        .background(AppTheme.canvas)
        .navigationTitle(titleEn)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isModal {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func questionCard(_ q: SEEQuestion) -> some View {
        VStack(spacing: 16) {
            HStack {
                Text("Question \(currentIndex + 1) of \(questions.count)")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.secondary)
                Spacer()
                Button {
                    store.toggleBookmark(questionId: q.id)
                } label: {
                    Image(systemName: store.isBookmarked(q.id) ? "bookmark.fill" : "bookmark")
                        .foregroundColor(store.isBookmarked(q.id) ? AppTheme.gold : .secondary)
                        .font(.title3)
                }
                .accessibilityIdentifier("bookmarkQuestionButton")
            }

            AcademicCard {
                VStack(alignment: .leading, spacing: 10) {
                    Text(q.promptEn)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text(q.promptNp)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            VStack(spacing: 10) {
                ForEach(Array(q.options.enumerated()), id: \.offset) { idx, option in
                    optionButton(q: q, idx: idx, text: option)
                }
            }

            if selectedOption != nil {
                AcademicCard {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Explanation • व्याख्या", systemImage: "checkmark.seal.fill")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(AppTheme.emerald)
                        Text(q.explanation)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                Button {
                    if currentIndex + 1 < questions.count {
                        currentIndex += 1
                        selectedOption = nil
                    } else {
                        isFinished = true
                    }
                } label: {
                    Text(currentIndex + 1 < questions.count ? "Next Question →" : "Finish Practice")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .accessibilityIdentifier("nextQuestionButton")
            }
        }
    }

    private func optionButton(q: SEEQuestion, idx: Int, text: String) -> some View {
        let letters = ["A", "B", "C", "D"]
        let isSelected = selectedOption == idx
        let isCorrect = idx == q.correctIndex

        let borderColor: Color = {
            guard selectedOption != nil else { return Color(.separator).opacity(0.4) }
            if isCorrect { return AppTheme.emeraldBright }
            if isSelected { return AppTheme.coral }
            return Color(.separator).opacity(0.3)
        }()

        let fillColor: Color = {
            guard selectedOption != nil else { return AppTheme.surface }
            if isCorrect { return AppTheme.emeraldBright.opacity(0.14) }
            if isSelected { return AppTheme.coral.opacity(0.12) }
            return AppTheme.surface
        }()

        return Button {
            guard selectedOption == nil else { return }
            selectedOption = idx
            let right = (idx == q.correctIndex)
            if right { sessionCorrect += 1 }
            store.recordAnswer(questionId: q.id, isCorrect: right)
        } label: {
            HStack(spacing: 12) {
                Text(idx < letters.count ? letters[idx] : "\(idx + 1)")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.white)
                    .frame(width: 28, height: 28)
                    .background(selectedOption != nil && isCorrect ? AppTheme.emeraldBright : (isSelected ? AppTheme.coral : accentColor))
                    .clipShape(Circle())
                Text(text)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                Spacer()
                if selectedOption != nil && isCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(AppTheme.emeraldBright)
                } else if isSelected && !isCorrect {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(AppTheme.coral)
                }
            }
            .padding(14)
            .background(fillColor)
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(borderColor, lineWidth: 1.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("option_\(idx)")
    }

    private var completionCard: some View {
        let ratio = questions.isEmpty ? 0 : Double(sessionCorrect) / Double(questions.count)
        return AcademicCard {
            VStack(spacing: 16) {
                MasteryRing(progress: ratio, color: AppTheme.emerald, lineWidth: 10, size: 100)
                Text("Practice Complete! • अभ्यास पूरा भयो")
                    .font(.title3.weight(.bold))
                Text("You scored \(sessionCorrect) out of \(questions.count) in \(titleEn).")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                HStack(spacing: 12) {
                    Button("Practice Again") {
                        currentIndex = 0
                        selectedOption = nil
                        sessionCorrect = 0
                        isFinished = false
                    }
                    .buttonStyle(.bordered)

                    Button("Done") { dismiss() }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.emerald)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
        }
    }
}
