import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        TabView {
            GuidesView()
                .tabItem {
                    Label(store.language == .ne ? "गाइडहरू" : "Guides", systemImage: "book.closed.fill")
                }

            ChecklistsView()
                .tabItem {
                    Label(store.language == .ne ? "चेकलिस्ट" : "Checklists", systemImage: "checklist")
                }

            SavedView()
                .tabItem {
                    Label(store.language == .ne ? "सुरक्षित" : "Saved", systemImage: "bookmark.fill")
                }

            InfoView()
                .tabItem {
                    Label(store.language == .ne ? "जानकारी" : "Info", systemImage: "info.circle.fill")
                }
        }
    }
}
