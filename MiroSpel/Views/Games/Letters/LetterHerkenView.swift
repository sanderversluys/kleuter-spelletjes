import SwiftUI

struct LetterHerkenView: View {
    @EnvironmentObject var progress: PlayerProgress
    @Environment(\.dismiss) private var dismiss

    @State private var targetLetter = ""
    @State private var options: [String] = []
    @State private var score = 0
    @State private var round = 0
    @State private var totalRounds = 10
    @State private var mistakes = 0
    @State private var showCelebration = false
    @State private var shakeLetter: String?
    @State private var correctLetter: String?
    @State private var difficulty: GameDifficulty = .makkelijk

    private let allLetters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ").map(String.init)
    private let confusableLetters: [String: [String]] = [
        "B": ["D", "P"],
        "D": ["B", "P"],
        "P": ["B", "D", "Q"],
        "Q": ["P", "D"],
        "M": ["N", "W"],
        "N": ["M"],
        "W": ["M"],
    ]

    var body: some View {
        VStack(spacing: 24) {
            progressBar

            Spacer()

            targetLetterView

            Spacer()

            optionsGrid

            Spacer()
        }
        .padding()
        .navigationTitle("Letter Zoeker")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if showCelebration {
                CelebrationView(stars: calculatedStars) {
                    progress.updateStars(gameId: "letterzoeker", newStars: calculatedStars)
                    dismiss()
                }
            }
        }
        .onAppear(perform: startNewRound)
    }

    private var progressBar: some View {
        HStack(spacing: 4) {
            ForEach(0..<totalRounds, id: \.self) { index in
                RoundedRectangle(cornerRadius: 4)
                    .fill(index < round ? Color.green : Color.gray.opacity(0.2))
                    .frame(height: 8)
            }
        }
    }

    private var targetLetterView: some View {
        Button {
            SpeechManager.shared.speak(targetLetter.lowercased())
        } label: {
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .buttonStyle(.plain)
    }

    private var optionsGrid: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 16), count: optionCount > 4 ? 3 : 2)
        return LazyVGrid(columns: columns, spacing: 16) {
            ForEach(options, id: \.self) { letter in
                LetterButton(
                    letter: letter,
                    isShaking: shakeLetter == letter,
                    isCorrect: correctLetter == letter
                ) {
                    checkAnswer(letter)
                }
            }
        }
        .padding(.horizontal)
    }

    private var optionCount: Int {
        switch difficulty {
        case .makkelijk: return 4
        case .gemiddeld: return 5
        case .moeilijk: return 6
        }
    }

    private var calculatedStars: Int {
        if mistakes == 0 { return 3 }
        if mistakes <= 3 { return 2 }
        return 1
    }

    private func startNewRound() {
        guard round < totalRounds else {
            showCelebration = true
            return
        }

        shakeLetter = nil
        correctLetter = nil
        targetLetter = allLetters.randomElement()!

        var letterOptions = Set<String>()
        letterOptions.insert(targetLetter)

        if difficulty >= .gemiddeld, let confusable = confusableLetters[targetLetter] {
            for c in confusable.prefix(2) {
                letterOptions.insert(c)
            }
        }

        while letterOptions.count < optionCount {
            if let random = allLetters.randomElement(), random != targetLetter {
                letterOptions.insert(random)
            }
        }

        options = Array(letterOptions).shuffled()
        SpeechManager.shared.speak(targetLetter.lowercased())
    }

    private func checkAnswer(_ letter: String) {
        if letter == targetLetter {
            correctLetter = letter
            SoundManager.shared.playCorrect()
            HapticsManager.shared.success()
            round += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                startNewRound()
            }
        } else {
            shakeLetter = letter
            mistakes += 1
            SoundManager.shared.playWrong()
            HapticsManager.shared.error()
            SpeechManager.shared.speak("Probeer nog eens")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                shakeLetter = nil
            }
        }
    }
}

private struct LetterButton: View {
    let letter: String
    let isShaking: Bool
    let isCorrect: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(letter)
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .foregroundStyle(isCorrect ? .white : .primary)
                .frame(width: 110, height: 110)
                .background(
                    isCorrect ? AnyShapeStyle(.green) : AnyShapeStyle(.ultraThinMaterial),
                    in: RoundedRectangle(cornerRadius: 16)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isCorrect ? .green : .gray.opacity(0.3), lineWidth: 2)
                )
        }
        .offset(x: isShaking ? -8 : 0)
        .animation(
            isShaking ? .default.repeatCount(3, autoreverses: true).speed(6) : .default,
            value: isShaking
        )
    }
}

#Preview {
    NavigationStack {
        LetterHerkenView()
            .environmentObject(PlayerProgress())
    }
}
