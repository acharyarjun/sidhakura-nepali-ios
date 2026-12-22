import SwiftUI

@main
struct SarkariKaamGuideApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .tint(SKTheme.indigo)
        }
    }
}
