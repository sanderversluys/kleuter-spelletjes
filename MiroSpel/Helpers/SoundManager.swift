import AVFoundation

class SoundManager {
    static let shared = SoundManager()
    private var player: AVAudioPlayer?

    private init() {}

    func playCorrect() {
        playSystemSound(id: 1025)
    }

    func playWrong() {
        playSystemSound(id: 1053)
    }

    func playCelebration() {
        playSystemSound(id: 1335)
    }

    func playFlip() {
        playSystemSound(id: 1104)
    }

    func playTap() {
        playSystemSound(id: 1057)
    }

    private func playSystemSound(id: SystemSoundID) {
        AudioServicesPlaySystemSound(id)
    }
}
