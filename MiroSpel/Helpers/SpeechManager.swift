import AVFoundation
import SwiftUI
import os

class SpeechManager: ObservableObject {
    static let shared = SpeechManager()
    private let synthesizer = AVSpeechSynthesizer()

    @Published var needsVoiceDownload = false

    private var bestVoice: AVSpeechSynthesisVoice?

    private var isSimulator: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }

    private init() {
        bestVoice = findBestVoice()
        // Only show download banner on real devices — simulator can't download voices
        needsVoiceDownload = !isSimulator && (bestVoice == nil || score(for: bestVoice!) < 12)
    }

    func speak(_ text: String) {
        synthesizer.stopSpeaking(at: .immediate)
        // Re-check for better voices each time (user may have downloaded one)
        let current = findBestVoice()
        if let current, bestVoice == nil || current.identifier != bestVoice?.identifier {
            bestVoice = current
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = bestVoice ?? AVSpeechSynthesisVoice(language: "nl-BE")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.85
        utterance.pitchMultiplier = 1.15
        synthesizer.speak(utterance)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }

    func refreshVoice() {
        bestVoice = findBestVoice()
        needsVoiceDownload = !isSimulator && (bestVoice == nil || score(for: bestVoice!) < 12)
    }

    private func findBestVoice() -> AVSpeechSynthesisVoice? {
        let dutchVoices = AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language.hasPrefix("nl") }

        let log = Logger(subsystem: "com.sanderv.mirospel", category: "speech")
        for voice in dutchVoices {
            log.notice("voice: \(voice.name) lang=\(voice.language) quality=\(voice.quality.rawValue) id=\(voice.identifier)")
        }

        // Prefer nl-BE premium/enhanced, then nl-NL premium/enhanced, then any nl-BE
        let ranked = dutchVoices.sorted { a, b in
            score(for: a) > score(for: b)
        }

        if let best = ranked.first {
            log.notice("selected: \(best.name) quality=\(best.quality.rawValue)")
        }

        return ranked.first
    }

    private func score(for voice: AVSpeechSynthesisVoice) -> Int {
        var s = 0
        if voice.language == "nl-BE" { s += 10 }
        // quality.rawValue: 0=default, 1=enhanced, 2=premium
        s += voice.quality.rawValue * 2
        return s
    }
}
