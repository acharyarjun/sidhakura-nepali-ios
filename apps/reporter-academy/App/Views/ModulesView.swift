import SwiftUI

struct ModulesView: View {
    @EnvironmentObject var store: AcademyStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(store.modules) { module in
                        NavigationLink(value: module) {
                            moduleRow(module)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("moduleCard_\(module.number)")
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: 780)
                .frame(maxWidth: .infinity)
            }
            .background(AcademyTheme.surface.ignoresSafeArea())
            .navigationTitle(store.languageMode == .english ? "Modules" : "पाठ्यक्रम")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    LanguagePickerPill()
                }
            }
            .navigationDestination(for: CourseModule.self) { module in
                ModuleDetailView(module: module)
            }
            .navigationDestination(for: Lesson.self) { lesson in
                LessonDetailView(lesson: lesson)
            }
        }
    }

    private func moduleRow(_ module: CourseModule) -> some View {
        let completed = store.completedCount(in: module)
        let total = module.lessons.count
        let tint = AcademyTheme.moduleAccent(module.accentName)

        return AcademyCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(tint.opacity(0.14))
                            .frame(width: 48, height: 48)
                        Image(systemName: module.icon)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(tint)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("MODULE \(module.number)")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(tint)
                            Text("·")
                                .foregroundStyle(AcademyTheme.slateMuted)
                            Text(store.languageMode == .english ? module.levelEn : module.levelNe)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(AcademyTheme.slateMuted)
                        }

                        Text(store.text(en: module.titleEn, ne: module.titleNe))
                            .font(.headline)
                            .foregroundStyle(AcademyTheme.slateNavy)
                            .multilineTextAlignment(.leading)

                        Text(store.languageMode == .english ? module.subtitleEn : module.subtitleNe)
                            .font(.caption)
                            .foregroundStyle(AcademyTheme.slateMuted)
                            .multilineTextAlignment(.leading)
                    }

                    Spacer(minLength: 4)

                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AcademyTheme.slateMuted)
                        .padding(.top, 4)
                }

                HStack(spacing: 10) {
                    ProgressView(value: Double(completed), total: Double(max(total, 1)))
                        .tint(tint)
                    Text("\(completed)/\(total)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(completed == total ? AcademyTheme.success : AcademyTheme.slateMuted)
                }
            }
        }
    }
}

struct ModuleDetailView: View {
    @EnvironmentObject var store: AcademyStore
    let module: CourseModule

    var body: some View {
        let tint = AcademyTheme.moduleAccent(module.accentName)
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Label(
                        "Module \(module.number) · \(store.languageMode == .english ? module.levelEn : module.levelNe)",
                        systemImage: module.icon
                    )
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white.opacity(0.9))

                    Text(store.text(en: module.titleEn, ne: module.titleNe))
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)

                    Text(store.text(en: module.subtitleEn, ne: module.subtitleNe))
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.9))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .background(
                    LinearGradient(
                        colors: [AcademyTheme.slateNavy, tint],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                ForEach(module.lessons) { lesson in
                    NavigationLink(value: lesson) {
                        lessonCard(lesson, tint: tint)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("lessonCard_\(lesson.number)")
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: 780)
            .frame(maxWidth: .infinity)
        }
        .background(AcademyTheme.surface.ignoresSafeArea())
        .navigationTitle(store.languageMode == .english ? module.titleEn : module.titleNe)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func lessonCard(_ lesson: Lesson, tint: Color) -> some View {
        let done = store.isLessonCompleted(lesson.id)
        return AcademyCard {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(done ? AcademyTheme.success.opacity(0.16) : tint.opacity(0.14))
                        .frame(width: 36, height: 36)
                    if done {
                        Image(systemName: "checkmark")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(AcademyTheme.success)
                    } else {
                        Text("\(lesson.number)")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(tint)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(store.text(en: lesson.titleEn, ne: lesson.titleNe))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AcademyTheme.slateNavy)
                        .multilineTextAlignment(.leading)

                    Text(store.languageMode == .english ? lesson.summaryEn : lesson.summaryNe)
                        .font(.caption)
                        .foregroundStyle(AcademyTheme.slateMuted)
                        .multilineTextAlignment(.leading)

                    Label("\(lesson.durationMinutes) min read", systemImage: "clock")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(tint)
                        .padding(.top, 2)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AcademyTheme.slateMuted)
                    .padding(.top, 4)
            }
        }
    }
}

struct LessonDetailView: View {
    @EnvironmentObject var store: AcademyStore
    let lesson: Lesson

    var body: some View {
        let completed = store.isLessonCompleted(lesson.id)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                AcademyCard {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("LESSON \(lesson.number) · \(lesson.durationMinutes) MIN")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AcademyTheme.crimson)
                            Spacer()
                            if completed {
                                Label(
                                    store.languageMode == .english ? "Completed" : "पूरा भयो",
                                    systemImage: "checkmark.circle.fill"
                                )
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AcademyTheme.success)
                            }
                        }

                        Text(store.text(en: lesson.titleEn, ne: lesson.titleNe))
                            .font(.title3.weight(.bold))
                            .foregroundStyle(AcademyTheme.slateNavy)

                        Text(store.text(en: lesson.summaryEn, ne: lesson.summaryNe))
                            .font(.subheadline)
                            .foregroundStyle(AcademyTheme.slateMuted)
                    }
                }

                ForEach(lesson.sections) { section in
                    AcademyCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(store.text(en: section.headingEn, ne: section.headingNe))
                                .font(.headline)
                                .foregroundStyle(AcademyTheme.slateNavy)

                            Text(store.text(en: section.bodyEn, ne: section.bodyNe))
                                .font(.body)
                                .foregroundStyle(AcademyTheme.slateDark)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }

                AcademyCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(store.inlineText(en: "Newsroom Standard", ne: "न्युजरूम मापदण्ड"))
                            .font(.headline)
                            .foregroundStyle(AcademyTheme.slateNavy)

                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(AcademyTheme.success)
                                .padding(.top, 2)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(store.languageMode == .english ? "DO" : "गर्नुहोस् (DO)")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(AcademyTheme.success)
                                Text(store.text(en: lesson.doItemEn, ne: lesson.doItemNe))
                                    .font(.subheadline)
                                    .foregroundStyle(AcademyTheme.slateNavy)
                            }
                        }

                        Divider()

                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "xmark.octagon.fill")
                                .foregroundStyle(AcademyTheme.crimson)
                                .padding(.top, 2)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(store.languageMode == .english ? "DON'T" : "नगर्नुहोस् (DON'T)")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(AcademyTheme.crimson)
                                Text(store.text(en: lesson.dontItemEn, ne: lesson.dontItemNe))
                                    .font(.subheadline)
                                    .foregroundStyle(AcademyTheme.slateNavy)
                            }
                        }
                    }
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        store.toggleLessonCompleted(lesson.id)
                    }
                } label: {
                    HStack {
                        Image(systemName: completed ? "checkmark.circle.fill" : "circle")
                        Text(
                            completed
                                ? store.inlineText(en: "Marked as Completed", ne: "पाठ पूरा भयो")
                                : store.inlineText(en: "Mark Lesson Complete", ne: "पाठ पूरा भएको चिह्न लगाउनुहोस्")
                        )
                        .fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(completed ? AcademyTheme.success : AcademyTheme.crimson)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .accessibilityIdentifier("markLessonCompleteButton")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: 780)
            .frame(maxWidth: .infinity)
        }
        .background(AcademyTheme.surface.ignoresSafeArea())
        .navigationTitle(store.languageMode == .english ? "Lesson \(lesson.number)" : "पाठ \(lesson.number)")
        .navigationBarTitleDisplayMode(.inline)
    }
}
