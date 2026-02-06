import SwiftUI

struct TellenView: View {
    @EnvironmentObject var progress: PlayerProgress
    @Environment(\.dismiss) private var dismiss

    @State private var correctCount = 0
    @State private var options: [Int] = []
    @State private var round = 0
    @State private var score = 0
    @State private var mistakes = 0
    @State private var showCelebration = false
    @State private var selectedAnswer: Int?
    @State private var isCorrectAnswer = false
    @State private var objectEmoji = "🍎"
    @State private var objectPositions: [CGPoint] = []
    @State private var areaSize: CGSize = .zero

    private let totalRounds = 10
    private let emojis = ["🍎", "⭐️", "🐸", "🌸", "🎈", "🍪", "🐝", "🦋", "🐠", "🍀"]
    private let emojiSize: CGFloat = 56
    private let minDistance: CGFloat = 52

    var body: some View {
        VStack(spacing: 0) {
            progressBar
                .padding(.horizontal)
                .padding(.top, 8)

            objectsArea

            Spacer()

            Text("Hoeveel \(objectName) tel je?")
                .font(.system(size: 26, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
                .padding(.bottom, 12)

            optionsRow
                .padding(.bottom, 24)
        }
        .navigationTitle("Tellen & Tikken")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if showCelebration {
                CelebrationView(stars: calculatedStars) {
                    progress.updateStars(gameId: "tellen", newStars: calculatedStars)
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

    private var objectsArea: some View {
        GeometryReader { geo in
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(.blue.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(.blue.opacity(0.1), lineWidth: 1)
                    )

                ForEach(0..<correctCount, id: \.self) { index in
                    if index < objectPositions.count {
                        Text(objectEmoji)
                            .font(.system(size: emojiSize))
                            .rotationEffect(.degrees(wiggleAngle(for: index)))
                            .position(objectPositions[index])
                            .animation(
                                .easeInOut(duration: wiggleDuration)
                                    .repeatForever(autoreverses: true),
                                value: round
                            )
                    }
                }
            }
            .id(round)
            .padding(8)
            .onAppear {
                areaSize = geo.size
                generatePositions(in: geo.size)
            }
            .onChange(of: geo.size) {
                areaSize = geo.size
                generatePositions(in: geo.size)
            }
        }
        .frame(maxHeight: .infinity)
        .layoutPriority(1)
    }

    private var optionsRow: some View {
        HStack(spacing: 16) {
            ForEach(options, id: \.self) { number in
                Button {
                    checkAnswer(number)
                } label: {
                    Text("\(number)")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundStyle(optionColor(number))
                        .frame(width: 100, height: 100)
                        .background(optionBackground(number), in: RoundedRectangle(cornerRadius: 20))
                }
                .disabled(selectedAnswer != nil)
            }
        }
    }

    private var objectName: String {
        switch objectEmoji {
        case "🍎": return "appels"
        case "⭐️": return "sterren"
        case "🐸": return "kikkers"
        case "🌸": return "bloemen"
        case "🎈": return "ballonnen"
        case "🍪": return "koekjes"
        case "🐝": return "bijtjes"
        case "🦋": return "vlinders"
        case "🐠": return "visjes"
        case "🍀": return "klavertjes"
        default: return "dingen"
        }
    }

    // Rounds 0-2: stil, 3-5: subtiel, 6-9: iets meer
    private var maxWiggle: Double {
        if round <= 2 { return 0 }
        if round <= 5 { return 3 }
        return 5
    }

    private var wiggleDuration: Double {
        if round <= 2 { return 0 }
        if round <= 5 { return 4.0 }
        return 3.0
    }

    private func wiggleAngle(for index: Int) -> Double {
        guard maxWiggle > 0 else { return 0 }
        let seed = Double(index) * 1.7
        return sin(seed) * maxWiggle
    }

    private var calculatedStars: Int {
        if mistakes == 0 { return 3 }
        if mistakes <= 3 { return 2 }
        return 1
    }

    private func optionColor(_ number: Int) -> Color {
        guard let selected = selectedAnswer else { return .primary }
        if number == selected { return .white }
        return .primary
    }

    private func optionBackground(_ number: Int) -> some ShapeStyle {
        guard let selected = selectedAnswer else {
            return AnyShapeStyle(.ultraThinMaterial)
        }
        if number == selected && isCorrectAnswer {
            return AnyShapeStyle(.green)
        }
        if number == selected && !isCorrectAnswer {
            return AnyShapeStyle(.red.opacity(0.6))
        }
        return AnyShapeStyle(.ultraThinMaterial)
    }

    private func generatePositions(in size: CGSize) {
        let padding: CGFloat = 36
        guard size.width > padding * 2, size.height > padding * 2 else {
            objectPositions = (0..<correctCount).map { _ in
                CGPoint(x: size.width / 2, y: size.height / 2)
            }
            return
        }

        var placed: [CGPoint] = []
        for _ in 0..<correctCount {
            var best = CGPoint(
                x: CGFloat.random(in: padding...(size.width - padding)),
                y: CGFloat.random(in: padding...(size.height - padding))
            )
            // Try up to 50 times to find a non-overlapping spot
            for _ in 0..<50 {
                let candidate = CGPoint(
                    x: CGFloat.random(in: padding...(size.width - padding)),
                    y: CGFloat.random(in: padding...(size.height - padding))
                )
                let tooClose = placed.contains { existing in
                    hypot(candidate.x - existing.x, candidate.y - existing.y) < minDistance
                }
                if !tooClose {
                    best = candidate
                    break
                }
                best = candidate
            }
            placed.append(best)
        }
        objectPositions = placed
    }

    private func startNewRound() {
        guard round < totalRounds else {
            showCelebration = true
            return
        }

        selectedAnswer = nil
        isCorrectAnswer = false
        objectEmoji = emojis.randomElement()!

        let maxCount = round < 5 ? 10 : 15
        correctCount = Int.random(in: 1...maxCount)

        var opts = Set<Int>()
        opts.insert(correctCount)
        while opts.count < 3 {
            let offset = Int.random(in: 1...3) * (Bool.random() ? 1 : -1)
            let opt = correctCount + offset
            if opt >= 1 { opts.insert(opt) }
        }
        options = Array(opts).sorted()

        generatePositions(in: areaSize)

        SpeechManager.shared.speak("Hoeveel \(objectName) tel je?")
    }

    private func checkAnswer(_ number: Int) {
        selectedAnswer = number
        isCorrectAnswer = number == correctCount

        if isCorrectAnswer {
            score += 1
            SoundManager.shared.playCorrect()
            HapticsManager.shared.success()
            SpeechManager.shared.speak("\(number)! Goed zo!")
            round += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                startNewRound()
            }
        } else {
            mistakes += 1
            SoundManager.shared.playWrong()
            HapticsManager.shared.error()
            SpeechManager.shared.speak("Probeer nog eens")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                selectedAnswer = nil
            }
        }
    }
}

#Preview {
    NavigationStack {
        TellenView()
            .environmentObject(PlayerProgress())
    }
}
