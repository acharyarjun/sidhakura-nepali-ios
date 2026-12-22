import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: AcademyStore
    @State private var selectedRecommendedLesson: Lesson?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    heroHeader
                    roadmapCard
                    tipOfTheDayCard
                    quickAccessGrid
                    if let next = store.nextRecommendedLesson {
                        nextLessonCard(module: next.0, lesson: next.1)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: 780)
                .frame(maxWidth: .infinity)
            }
            .background(AcademyTheme.surface.ignoresSafeArea())
            .navigationTitle("Reporter Academy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    HStack(spacing: 6) {
                        Image(systemName: "newspaper.fill")
                            .foregroundStyle(AcademyTheme.crimson)
                        Text("सिधाकुरा")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(AcademyTheme.slateNavy)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    LanguagePickerPill()
                }
            }
            .navigationDestination(item: $selectedRecommendedLesson) { lesson in
                LessonDetailView(lesson: lesson)
            }
        }
    }

    private var heroHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("SIDHAKURA REPORTER ACADEMY")
                        .font(.caption.weight(.bold))
                        .tracking(1.0)
                        .foregroundStyle(Color.white.opacity(0.82))
                    Text(store.languageMode == .english ? "Mobile Journalism Training" : "सिधाकुरा पत्रकारिता प्रशिक्षण")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                    if store.languageMode == .bilingual {
                        Text("Mobile Journalism & Fact-Checking Training")
                            .font(.subheadline)
                            .foregroundStyle(Color.white.opacity(0.9))
                    }
                }
                Spacer()
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.16))
                        .frame(width: 48, height: 48)
                    Image(systemName: "mic.badge.plus")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                }
            }

            HStack(spacing: 10) {
                Label(
                    store.inlineText(en: store.reporterRankEn, ne: store.reporterRankNe),
                    systemImage: "rosette"
                )
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.18))
                .foregroundStyle(.white)
                .clipShape(Capsule())

                Spacer()

                Text("\(Int(store.overallReadiness * 100))%")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
            }
        }
        .padding(18)
        .background(AcademyTheme.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: AcademyTheme.slateNavy.opacity(0.22), radius: 10, x: 0, y: 4)
    }

    private var roadmapCard: some View {
        AcademyCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Label(
                        store.inlineText(en: "Training Roadmap", ne: "प्रशिक्षण प्रगति"),
                        systemImage: "chart.bar.doc.horizontal.fill"
                    )
                    .font(.headline)
                    .foregroundStyle(AcademyTheme.slateNavy)
                    Spacer()
                    Text("\(store.completedLessonsCount)/\(store.totalLessons)")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AcademyTheme.crimson)
                }

                ProgressView(value: store.lessonProgress)
                    .tint(AcademyTheme.crimson)
                    .scaleEffect(x: 1, y: 1.6, anchor: .center)

                HStack(spacing: 10) {
                    statBadge(
                        value: "\(store.completedLessonsCount)/\(store.totalLessons)",
                        label: store.languageMode == .english ? "Lessons" : "पाठ पूरा",
                        icon: "book.closed.fill",
                        tint: AcademyTheme.crimson
                    )
                    statBadge(
                        value: "\(store.totalBestQuizScore)/\(store.totalQuizQuestions)",
                        label: store.languageMode == .english ? "Quiz Score" : "परीक्षा अंक",
                        icon: "checkmark.seal.fill",
                        tint: AcademyTheme.success
                    )
                    statBadge(
                        value: "\(store.checkedChecklistCount)/\(store.totalChecklistItems)",
                        label: store.languageMode == .english ? "Field Ready" : "फिल्ड जाँच",
                        icon: "checklist",
                        tint: AcademyTheme.amber
                    )
                }
            }
        }
    }

    private func statBadge(value: String, label: String, icon: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(tint)
                Text(value)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AcademyTheme.slateNavy)
            }
            Text(label)
                .font(.caption2.weight(.medium))
                .foregroundStyle(AcademyTheme.slateMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(AcademyTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var tipOfTheDayCard: some View {
        let tip = store.currentTip
        return AcademyCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label(
                        store.inlineText(en: "Tip of the Day", ne: "आजको पत्रकारिता टिप"),
                        systemImage: "lightbulb.fill"
                    )
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AcademyTheme.amber)

                    Spacer()

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            store.showNextTip()
                        }
                    } label: {
                        Label(
                            store.languageMode == .english ? "Next" : "अर्को",
                            systemImage: "arrow.triangle.2.circlepath"
                        )
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AcademyTheme.crimson)
                    }
                    .buttonStyle(.plain)
                }

                Text(store.inlineText(en: tip.categoryEn, ne: tip.categoryNe))
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(AcademyTheme.amber.opacity(0.14))
                    .foregroundStyle(AcademyTheme.amber)
                    .clipShape(Capsule())

                Text(store.text(en: tip.textEn, ne: tip.textNe))
                    .font(.subheadline)
                    .foregroundStyle(AcademyTheme.slateNavy)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var quickAccessGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(store.inlineText(en: "Quick Access", ne: "तुरुन्त पहुँच"))
                .font(.headline)
                .foregroundStyle(AcademyTheme.slateNavy)
                .padding(.horizontal, 2)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                quickActionTile(
                    icon: "books.vertical.fill",
                    tint: AcademyTheme.crimson,
                    titleEn: "6 Core Modules",
                    titleNe: "६ मुख्य पाठ्यक्रम",
                    subtitleEn: "18 offline lessons",
                    subtitleNe: "१८ अफलाइन पाठ"
                ) {
                    store.selectedTab = .modules
                }

                quickActionTile(
                    icon: "checklist.checked",
                    tint: Color(red: 15/255, green: 118/255, blue: 110/255),
                    titleEn: "Field Checklists",
                    titleNe: "फिल्ड चेकलिस्ट",
                    subtitleEn: "5W1H & verification",
                    subtitleNe: "प्रकाशनपूर्व जाँच"
                ) {
                    store.selectedTab = .fieldKit
                }

                quickActionTile(
                    icon: "note.text",
                    tint: Color(red: 30/255, green: 58/255, blue: 138/255),
                    titleEn: "Story Notepad",
                    titleNe: "समाचार नोटप्याड",
                    subtitleEn: "\(store.drafts.count) saved draft(s)",
                    subtitleNe: "\(store.drafts.count) ड्राफ्ट सुरक्षित"
                ) {
                    store.selectedTab = .fieldKit
                }

                quickActionTile(
                    icon: "rosette",
                    tint: Color(red: 109/255, green: 40/255, blue: 217/255),
                    titleEn: "Quizzes & Badge",
                    titleNe: "परीक्षा र प्रमाणपत्र",
                    subtitleEn: "\(store.passedModulesCount)/\(store.modules.count) passed",
                    subtitleNe: "\(store.passedModulesCount)/\(store.modules.count) उत्तीर्ण"
                ) {
                    store.selectedTab = .quiz
                }
            }
        }
    }

    private func quickActionTile(
        icon: String,
        tint: Color,
        titleEn: String,
        titleNe: String,
        subtitleEn: String,
        subtitleNe: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(tint.opacity(0.14))
                        .frame(width: 38, height: 38)
                    Image(systemName: icon)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(tint)
                }

                Text(store.languageMode == .english ? titleEn : titleNe)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AcademyTheme.slateNavy)
                    .lineLimit(1)

                Text(store.languageMode == .english ? subtitleEn : subtitleNe)
                    .font(.caption)
                    .foregroundStyle(AcademyTheme.slateMuted)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(AcademyTheme.cardBorder, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func nextLessonCard(module: CourseModule, lesson: Lesson) -> some View {
        Button {
            selectedRecommendedLesson = lesson
        } label: {
            AcademyCard {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(AcademyTheme.moduleAccent(module.accentName).opacity(0.14))
                            .frame(width: 52, height: 52)
                        Image(systemName: module.icon)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(AcademyTheme.moduleAccent(module.accentName))
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(store.inlineText(en: "Continue Learning", ne: "अध्ययन जारी राख्नुहोस्"))
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AcademyTheme.crimson)
                        Text(store.languageMode == .english ? lesson.titleEn : lesson.titleNe)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(AcademyTheme.slateNavy)
                            .multilineTextAlignment(.leading)
                        Text("\(lesson.durationMinutes) min · \(store.languageMode == .english ? module.titleEn : module.titleNe)")
                            .font(.caption)
                            .foregroundStyle(AcademyTheme.slateMuted)
                            .lineLimit(1)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AcademyTheme.slateMuted)
                }
            }
        }
        .buttonStyle(.plain)
    }
}
