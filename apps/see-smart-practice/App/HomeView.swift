import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: StudyStore
    @State private var showDailyPractice = false
    @Binding var selectedTab: Int

    private let columns = [
        GridItem(.adaptive(minimum: 155), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    heroCard
                    quickActionsRow
                    masterySection
                    formulaSpotlightCard
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .background(AppTheme.canvas)
            .navigationTitle("SEE Smart Practice")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showDailyPractice) {
                NavigationStack {
                    ChapterPracticeView(
                        titleEn: "Daily SEE Practice",
                        titleNp: "दैनिक SEE अभ्यास",
                        questions: store.dailyPracticeQuestions,
                        accentColor: AppTheme.emerald,
                        isModal: true
                    )
                }
            }
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("CLASS 10 • SEE तयारी")
                        .font(.caption.weight(.bold))
                        .tracking(1.1)
                        .foregroundColor(AppTheme.gold)
                    Text("Namaste, Future A+ Scholar")
                        .font(.title2.weight(.bold))
                        .foregroundColor(.white)
                    Text("दैनिक अभ्यासले आत्मविश्वास र नतिजा दुवै बढाउँछ।")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.86))
                }
                Spacer()
                VStack(spacing: 2) {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .foregroundColor(AppTheme.gold)
                        Text("\(store.streakDays)")
                            .font(.title3.weight(.heavy))
                            .foregroundColor(.white)
                    }
                    Text("Day Streak")
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.white.opacity(0.82))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.14))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Today's Daily Set")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white.opacity(0.9))
                    Spacer()
                    Text("\(min(store.dailyCompletedCount, store.dailyGoal))/\(store.dailyGoal) Questions")
                        .font(.caption.weight(.bold))
                        .foregroundColor(AppTheme.gold)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 8)
                        Capsule()
                            .fill(AppTheme.emeraldBright)
                            .frame(
                                width: geo.size.width * min(Double(store.dailyCompletedCount) / Double(max(store.dailyGoal, 1)), 1.0),
                                height: 8
                            )
                    }
                }
                .frame(height: 8)
            }

            Button {
                showDailyPractice = true
            } label: {
                HStack {
                    Image(systemName: "bolt.fill")
                    Text("Start Daily Practice (दैनिक अभ्यास)")
                        .fontWeight(.semibold)
                    Spacer()
                    Image(systemName: "arrow.right")
                }
                .font(.subheadline)
                .foregroundColor(AppTheme.navyDeep)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .accessibilityIdentifier("startDailyPracticeButton")
        }
        .padding(18)
        .background(AppTheme.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: AppTheme.navyDeep.opacity(0.22), radius: 10, x: 0, y: 5)
    }

    private var quickActionsRow: some View {
        HStack(spacing: 12) {
            Button {
                selectedTab = 1
            } label: {
                AcademicCard {
                    HStack(spacing: 10) {
                        Image(systemName: "books.vertical.fill")
                            .font(.title3)
                            .foregroundColor(AppTheme.navyMid)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("6 Subjects")
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(.primary)
                            Text("पाठ अनुसार अभ्यास")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                }
            }
            .buttonStyle(.plain)

            Button {
                selectedTab = 2
            } label: {
                AcademicCard {
                    HStack(spacing: 10) {
                        Image(systemName: "timer")
                            .font(.title3)
                            .foregroundColor(AppTheme.emerald)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Model Sets")
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(.primary)
                            Text("नमुना परीक्षा")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var masterySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Subject Mastery")
                        .font(.headline)
                    Text("विषयगत दक्षता")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text("\(store.correctIds.count)/\(QuestionBank.allQuestions.count) mastered")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppTheme.emerald)
            }

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(QuestionBank.subjects) { subject in
                    NavigationLink {
                        SubjectDetailView(subject: subject)
                    } label: {
                        AcademicCard {
                            HStack(spacing: 12) {
                                MasteryRing(
                                    progress: store.mastery(for: subject.id),
                                    color: AppTheme.color(for: subject.accentKey),
                                    lineWidth: 6,
                                    size: 50
                                )
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(subject.shortTitle)
                                        .font(.subheadline.weight(.bold))
                                        .foregroundColor(.primary)
                                        .lineLimit(1)
                                    Text(subject.titleNp)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                    Text("\(subject.chapters.count) chapters")
                                        .font(.caption2.weight(.medium))
                                        .foregroundColor(AppTheme.color(for: subject.accentKey))
                                }
                                Spacer(minLength: 0)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var formulaSpotlightCard: some View {
        AcademicCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("SEE Formula Spotlight • मुख्य सूत्र", systemImage: "lightbulb.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(AppTheme.navyMid)
                    Spacer()
                }
                Divider()
                VStack(alignment: .leading, spacing: 6) {
                    Text("Compound Amount (चक्रिय मिश्रधन)")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                    Text("CA = P (1 + R/100)^T   |   Semi-annual: CA = P (1 + R/200)^(2T)")
                        .font(.callout.monospaced().weight(.semibold))
                        .foregroundColor(.primary)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Newton's Gravitation (गुरुत्वाकर्षण)")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                    Text("F = G (m₁m₂) / d²   •   g = GM / R²")
                        .font(.callout.monospaced().weight(.semibold))
                        .foregroundColor(.primary)
                }
            }
        }
    }
}
