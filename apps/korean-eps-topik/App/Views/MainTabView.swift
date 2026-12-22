import SwiftUI

enum LearnSubTab: Int, CaseIterable {
    case hangul = 0
    case vocab = 1
}

enum PracticeSubTab: Int, CaseIterable {
    case listening = 0
    case phrases = 1
}

struct MainTabView: View {
    @EnvironmentObject private var progress: ProgressStore
    @State private var selectedTab: AppTab = .home
    @State private var learnSubTab: LearnSubTab = .hangul
    @State private var practiceSubTab: PracticeSubTab = .listening

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(
                onOpenHangul: {
                    learnSubTab = .hangul
                    selectedTab = .learn
                },
                onOpenVocab: {
                    learnSubTab = .vocab
                    selectedTab = .learn
                },
                onOpenListening: {
                    practiceSubTab = .listening
                    selectedTab = .practice
                },
                onOpenMockTests: {
                    selectedTab = .mock
                }
            )
            .tabItem {
                Label(
                    progress.preferEnglishPrimary ? AppTab.home.englishTitle : AppTab.home.nepaliTitle,
                    systemImage: AppTab.home.iconName
                )
            }
            .tag(AppTab.home)

            LearnView(selectedSubTab: $learnSubTab)
                .tabItem {
                    Label(
                        progress.preferEnglishPrimary ? AppTab.learn.englishTitle : AppTab.learn.nepaliTitle,
                        systemImage: AppTab.learn.iconName
                    )
                }
                .tag(AppTab.learn)

            PracticeView(selectedSubTab: $practiceSubTab)
                .tabItem {
                    Label(
                        progress.preferEnglishPrimary ? AppTab.practice.englishTitle : AppTab.practice.nepaliTitle,
                        systemImage: AppTab.practice.iconName
                    )
                }
                .tag(AppTab.practice)

            MockTestView()
                .tabItem {
                    Label(
                        progress.preferEnglishPrimary ? AppTab.mock.englishTitle : AppTab.mock.nepaliTitle,
                        systemImage: AppTab.mock.iconName
                    )
                }
                .tag(AppTab.mock)

            ProgressViewTab(onReviewWeakWords: {
                learnSubTab = .vocab
                selectedTab = .learn
            })
            .tabItem {
                Label(
                    progress.preferEnglishPrimary ? AppTab.progress.englishTitle : AppTab.progress.nepaliTitle,
                    systemImage: AppTab.progress.iconName
                )
            }
            .tag(AppTab.progress)
        }
        .tint(AppTheme.navy)
    }
}
