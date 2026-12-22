import SwiftUI

enum AppTab: Hashable {
    case home
    case alphabet
    case words
    case quiz
    case grownUps
}

struct ContentView: View {
    @State private var selectedTab: AppTab = .home
    @State private var preferredLetterGroup: LetterGroup = .vowels
    @State private var preferredWordsSection: WordsSection = .words

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(
                selectedTab: $selectedTab,
                preferredLetterGroup: $preferredLetterGroup,
                preferredWordsSection: $preferredWordsSection
            )
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(AppTab.home)

            AlphabetView(selectedGroup: $preferredLetterGroup)
                .tabItem {
                    Label("Alphabet", systemImage: "character.book.closed.fill")
                }
                .tag(AppTab.alphabet)

            WordsAndNumbersView(selectedSection: $preferredWordsSection)
                .tabItem {
                    Label("Words", systemImage: "photo.on.rectangle.angled")
                }
                .tag(AppTab.words)

            QuizView()
                .tabItem {
                    Label("Quiz", systemImage: "star.circle.fill")
                }
                .tag(AppTab.quiz)

            GrownUpsView()
                .tabItem {
                    Label("Grown-ups", systemImage: "shield.checkered")
                }
                .tag(AppTab.grownUps)
        }
        .tint(AppTheme.saffron)
    }
}
