import SwiftUI

struct GrownUpsView: View {
    @EnvironmentObject private var progress: ProgressStore
    @State private var showResetConfirm = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    // Header
                    VStack(spacing: 8) {
                        Text("🏔️")
                            .font(.system(size: 48))
                        Text("Nepali for Diaspora Kids")
                            .font(.system(size: 24, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.inkDark)
                        Text("Designed for young Nepali learners around the world.")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundColor(AppTheme.inkMuted)
                            .multilineTextAlignment(.center)
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity)
                    .kidCard(borderColor: AppTheme.saffron.opacity(0.3))

                    // Safety Promise
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Kid-Safe Promise")
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.inkDark)

                        safetyRow(icon: "hand.raised.fill", color: AppTheme.emerald, title: "No Ads & No Tracking", detail: "Zero advertisements, zero analytics, and zero data collection.")
                        safetyRow(icon: "wifi.slash", color: AppTheme.skyBlue, title: "100% Offline", detail: "All letters, picture words, numbers, and quizzes work without internet.")
                        safetyRow(icon: "person.crop.circle.badge.xmark", color: AppTheme.berry, title: "No Accounts Needed", detail: "Learning stars and streaks are stored only on this device.")
                        safetyRow(icon: "lock.shield.fill", color: AppTheme.saffron, title: "No External Links", detail: "Children stay safely inside the app at all times.")
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .kidCard(borderColor: AppTheme.emerald.opacity(0.28))

                    // Learning Summary
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Progress Summary")
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.inkDark)

                        summaryRow("Total Stars Earned", value: "\(progress.stars) ⭐")
                        summaryRow("Current Streak", value: "\(progress.streakDays) day(s)")
                        summaryRow("Letters Practiced", value: "\(progress.practicedLetters.count) of \(NepaliData.allLetters.count)")
                        summaryRow("Picture Words Explored", value: "\(progress.practicedWords.count) of \(NepaliData.words.count)")
                        summaryRow("Quizzes Completed", value: "\(progress.quizzesCompleted)")
                        summaryRow("Best Quiz Score", value: "\(progress.bestQuizScore) / 5")

                        Button(role: .destructive) {
                            showResetConfirm = true
                        } label: {
                            Label("Reset Learning Progress", systemImage: "trash")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 11)
                                .background(AppTheme.crimson.opacity(0.1))
                                .foregroundColor(AppTheme.crimson)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .padding(.top, 4)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .kidCard()

                    // Offline Publisher Info (Plain text only — no clickable URLs)
                    VStack(spacing: 6) {
                        Text("Published by Sidhakura")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.inkDark)
                        Text("Version 1.0.0 • Offline Educational Edition")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(AppTheme.inkMuted)
                    }
                    .padding(.vertical, 10)
                }
                .padding(18)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .background(AppTheme.creamBackground.ignoresSafeArea())
            .navigationTitle("Grown-ups")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Reset Progress?", isPresented: $showResetConfirm) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    progress.resetAllProgress()
                }
            } message: {
                Text("This clears stars, streak, and practiced letters on this device.")
            }
        }
    }

    private func safetyRow(icon: String, color: Color, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.white)
                .frame(width: 36, height: 36)
                .background(color)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.inkDark)
                Text(detail)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(AppTheme.inkMuted)
            }
        }
    }

    private func summaryRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(AppTheme.inkMuted)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.inkDark)
        }
    }
}
