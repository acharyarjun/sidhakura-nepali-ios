import AVFoundation
import SwiftUI

final class SpeechService: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published var isSpeaking: Bool = false
    @Published var lastSpokenText: String = ""

    private let synthesizer = AVSpeechSynthesizer()

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(nepali: String, romanized: String) {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        lastSpokenText = nepali

        let voice = bestVoice(forNepali: nepali)
        let textToSpeak: String
        if let voice = voice, voice.language.hasPrefix("ne") || voice.language.hasPrefix("hi") {
            textToSpeak = nepali
        } else {
            textToSpeak = romanized
        }

        let utterance = AVSpeechUtterance(string: textToSpeak)
        utterance.voice = voice
        utterance.rate = 0.42
        utterance.pitchMultiplier = 1.08

        isSpeaking = true
        synthesizer.speak(utterance)
    }

    private func bestVoice(forNepali _: String) -> AVSpeechSynthesisVoice? {
        if let nepali = AVSpeechSynthesisVoice(language: "ne-NP") {
            return nepali
        }
        if let hindi = AVSpeechSynthesisVoice(language: "hi-IN") {
            return hindi
        }
        return AVSpeechSynthesisVoice(language: "en-US")
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = false
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = false
        }
    }
}
