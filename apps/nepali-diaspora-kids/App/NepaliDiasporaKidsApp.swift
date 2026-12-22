import SwiftUI

@main
struct NepaliDiasporaKidsApp: App {
    @StateObject private var progress = ProgressStore()
    @StateObject private var speech = SpeechService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(progress)
                .environmentObject(speech)
        }
    }
}
