import SwiftUI

struct StudyProgressView: View {
    @EnvironmentObject private var store: StudyStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    summaryCard
                    subjectAccuracySection
                    weakChaptersSection
                    bookmarksSection
                    disclaimerCard
                }
                .padding(16)
            }
            .background(AppTheme.canvas)
            .navigationTitle("Progress • प्रगति")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var summaryCard: some View {
        AcademicCard {
            HStack(spacing: 16) {
                MasteryRing(
                    progress: store.overallAccuracy,
                    color: AppTheme.emerald,
                    lineWidth: 9,
                    size: 82
                )
                VStack(alignment: .leading, spacing: 6) {
                    Text("Overall Accuracy")
                        .font(.headline)
                    Text("\(store.correctIds.count) correct out of \(store.totalAttempted) attempted")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    HStack(spacing: 12) {
                        Label("\(store.streakDays)d streak", systemImage: "flame.fill")
                            .foregroundColor(AppTheme.gold)
                        Label("\(store.testHistory.count) tests", systemImage: "checkmark.shield.fill")
                            .foregroundColor(AppTheme.navyMid)
                    }
                    .font(.caption.weight(.semibold))
                }
                Spacer()
            }
        }
    }

    private var subjectAccuracySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Subject-Wise Accuracy • विषयगत शुद्धता")
                .font(.headline)
            AcademicCard {
                VStack(spacing: 12) {
                    ForEach(QuestionBank.subjects) { subject in
                        let acc = store.accuracy(for: subject.id)
                        let attempted = store.attemptedCount(for: subject.id)
                        let color = AppTheme.color(for: subject.accentKey)
                        VStack(alignment: .leading, spacing: 5) {
                            HStack {
                                Text(subject.titleEn)
                                    .font(.subheadline.weight(.medium))
                                Spacer()
                                Text(attempted > 0 ? "\(Int((acc * 100).rounded()))%" : "Not started")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(attempted > 0 ? color : .secondary)
                            }
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(color.opacity(0.15))
                                        .frame(height: 8)
                                    Capsule()
                                        .fill(color)
                                        .frame(width: geo.size.width * acc, height: 8)
                                }
                            }
                            .frame(height: 8)
                        }
                    }
                }
            }
        }
    }

    private var weakChaptersSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Focus Chapters • सुधार गर्नुपर्ने पाठहरू")
                .font(.headline)
            VStack(spacing: 10) {
                ForEach(store.weakChapters.prefix(4), id: \.1.id) { item in
                    let (subject, chapter, ratio) = item
                    let color = AppTheme.color(for: subject.accentKey)
                    NavigationLink {
                        ChapterPracticeView(
                            titleEn: chapter.titleEn,
                            titleNp: chapter.titleNp,
                            questions: chapter.questions,
                            accentColor: color,
                            isModal: false
                        )
                    } label: {
                        AcademicCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(subject.shortTitle.uppercased())
                                        .font(.caption2.weight(.bold))
                                        .foregroundColor(color)
                                    Text(chapter.titleEn)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundColor(.primary)
                                    Text("\(Int((ratio * 100).rounded()))% mastered")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text("Practice")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(color)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var bookmarksSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Bookmarked Questions • बुकमार्क (\(store.bookmarkedQuestions.count))")
                .font(.headline)
            if store.bookmarkedQuestions.isEmpty {
                AcademicCard {
                    HStack(spacing: 12) {
                        Image(systemName: "bookmark")
                            .font(.title3)
                            .foregroundColor(AppTheme.gold)
                        Text("Tap the bookmark icon during any chapter or model test to save tricky SEE questions here for quick revision.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            } else {
                ForEach(store.bookmarkedQuestions) { q in
                    AcademicCard {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(q.promptEn)
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                                Button {
                                    store.toggleBookmark(questionId: q.id)
                                } label: {
                                    Image(systemName: "bookmark.fill")
                                        .foregroundColor(AppTheme.gold)
                                }
                            }
                            Text("Answer: \(q.options[q.correctIndex])")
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
    }

    private var disclaimerCard: some View {
        AcademicCard {
            VStack(alignment: .leading, spacing: 8) {
                Label("Unofficial Study-Aid Disclaimer", systemImage: "info.circle.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(AppTheme.navyMid)
                Text("SEE Smart Practice is an independent educational study aid published by Sidhakura for Class 10 students in Nepal. This app is NOT affiliated with, endorsed by, or officially connected to the National Examinations Board (NEB / राष्ट्रिय परीक्षा बोर्ड) or the Curriculum Development Centre (CDC), Nepal.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("यो एप विद्यार्थीहरूको अभ्यासका लागि तयार पारिएको स्वतन्त्र शैक्षिक सामग्री हो र राष्ट्रिय परीक्षा बोर्ड (NEB) सँग आबद्ध छैन।")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityIdentifier("disclaimerCard")
    }
}
