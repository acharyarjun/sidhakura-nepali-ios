import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    heroCard
                    statsRow
                    quickActions
                    bookmarksAndWeakRow
                    disclaimerCard
                }
                .padding()
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(store.lang == .ne ? "लिखित तयारी" : "Likhit Tayari")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { store.toggleLang() }) {
                        Text(store.lang == .ne ? "EN" : "नेपाली")
                            .font(.subheadline.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(LikhitTheme.roadNavy.opacity(0.12))
                            .cornerRadius(8)
                    }
                }
            }
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(store.lang == .ne ? "नेपाल लिखित परीक्षा तयारी" : "Nepal DOTM Likhit Prep")
                        .font(.caption.bold())
                        .foregroundColor(Color(red: 251/255, green: 191/255, blue: 36/255))
                    Text(store.lang == .ne ? "तयारी स्कोर: \(store.readinessPercent)%" : "Exam Readiness: \(store.readinessPercent)%")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                }
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill").foregroundColor(.orange)
                    Text(store.lang == .ne ? "\(store.streakDays) दिन" : "\(store.streakDays)d")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.16))
                .cornerRadius(12)
            }

            ProgressView(value: Double(store.readinessPercent), total: 100)
                .tint(LikhitTheme.emeraldBright)

            HStack(spacing: 10) {
                ForEach(VehicleTrack.allCases) { t in
                    let isSel = store.track == t
                    Button(action: { store.track = t }) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(t.title(store.lang))
                                .font(.subheadline.bold())
                                .foregroundColor(.white)
                            Text(t.subtitle(store.lang))
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.85))
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(isSel ? LikhitTheme.emeraldBright : Color.white.opacity(0.14))
                        .cornerRadius(12)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(18)
        .background(
            LinearGradient(colors: [LikhitTheme.roadNavy, LikhitTheme.roadNavyDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(20)
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            statBox(value: "\(store.accuracyPercent)%", label: store.lang == .ne ? "शुद्धता" : "Accuracy", color: LikhitTheme.emerald)
            statBox(value: "\(store.answeredIds.count)/\(store.trackQuestions.count)", label: store.lang == .ne ? "अभ्यास" : "Practiced", color: LikhitTheme.signBlue)
            statBox(value: "\(store.bestMockMarks)/100", label: store.lang == .ne ? "उत्कृष्ट मक" : "Best Mock", color: LikhitTheme.amber)
        }
    }

    private func statBox(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.headline.bold()).foregroundColor(color)
            Text(label).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(14)
    }

    private var quickActions: some View {
        VStack(spacing: 10) {
            actionRow(
                title: store.lang == .ne ? "आधिकारिक नमुना परीक्षा (Mock Exam)" : "Official-Format Mock Exam",
                subtitle: store.lang == .ne ? "२५ प्रश्न • ३० मिनेट • ५० अंक पास" : "25 Questions • 30 Min • 50/100 Pass Mark",
                icon: "timer",
                color: LikhitTheme.crimson
            ) { store.selectedTab = 2 }

            actionRow(
                title: store.lang == .ne ? "विषयगत प्रश्न अभ्यास (\(store.trackQuestions.count) प्रश्न)" : "Practice by Topic (\(store.trackQuestions.count) Qs)",
                subtitle: store.lang == .ne ? "नियम, चिन्ह, यान्त्रिक, सुरक्षा र जरिवाना" : "Rules, Signs, Mechanical, Safety & Fines",
                icon: "book.fill",
                color: LikhitTheme.emerald
            ) {
                store.practiceMode = "all"
                store.selectedTab = 1
            }

            actionRow(
                title: store.lang == .ne ? "ट्राफिक चिन्ह ग्यालरी र क्विज (\(store.signs.count))" : "Traffic Signs Gallery & Quiz (\(store.signs.count))",
                subtitle: store.lang == .ne ? "आदेशात्मक, सचेतक र सूचनामूलक चिन्ह" : "Regulatory, Warning & Informative signs",
                icon: "exclamationmark.triangle.fill",
                color: LikhitTheme.signBlue
            ) { store.selectedTab = 3 }

            actionRow(
                title: store.lang == .ne ? "७०-अंक ट्रायल र प्रक्रिया गाइड" : "70-Mark DOTM Trial & Process Guide",
                subtitle: store.lang == .ne ? "८-आकार, फलेक, यु-टर्न, उकालो-ओरालो" : "Figure-8, Plank, U-Turn, Ramp & Documents",
                icon: "bicycle",
                color: LikhitTheme.amber
            ) { store.selectedTab = 4 }
        }
    }

    private func actionRow(title: String, subtitle: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.title3.bold())
                    .foregroundColor(color)
                    .frame(width: 44, height: 44)
                    .background(color.opacity(0.14))
                    .cornerRadius(12)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.subheadline.bold()).foregroundColor(.primary)
                    Text(subtitle).font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundColor(.secondary)
            }
            .padding(14)
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }

    private var bookmarksAndWeakRow: some View {
        HStack(spacing: 10) {
            Button(action: {
                store.practiceMode = "bookmarks"
                store.selectedTab = 1
            }) {
                HStack(spacing: 10) {
                    Image(systemName: "bookmark.fill").foregroundColor(LikhitTheme.amber)
                    VStack(alignment: .leading) {
                        Text(store.lang == .ne ? "बुकमार्क" : "Bookmarks").font(.subheadline.bold()).foregroundColor(.primary)
                        Text("\(store.bookmarkedIds.count)").font(.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding(14)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(14)
            }
            .buttonStyle(.plain)

            Button(action: {
                store.practiceMode = "weak"
                store.selectedTab = 1
            }) {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.circle.fill").foregroundColor(LikhitTheme.crimson)
                    VStack(alignment: .leading) {
                        Text(store.lang == .ne ? "कमजोर प्रश्न" : "Weak Qs").font(.subheadline.bold()).foregroundColor(.primary)
                        Text("\(store.weakIds.count)").font(.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding(14)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(14)
            }
            .buttonStyle(.plain)
        }
    }

    private var disclaimerCard: some View {
        Text(
            store.lang == .ne
            ? "अस्वीकरण: यो सिधाकुरा मिडिया नेटवर्क प्रा.लि. द्वारा प्रकाशित स्वतन्त्र अध्ययन एप हो र यातायात व्यवस्था विभाग (DOTM) वा नेपाल सरकारसँग आबद्ध छैन। आधिकारिक स्रोत: dotm.gov.np"
            : "Disclaimer: Independent study app by Sidhakura Media Network Pvt. Ltd., NOT affiliated with the Department of Transport Management (DOTM) Nepal. Official source: dotm.gov.np"
        )
        .font(.caption2)
        .foregroundColor(.secondary)
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}
