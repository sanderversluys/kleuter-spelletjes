import SwiftUI

struct VerschillenView: View {
    @EnvironmentObject var progress: PlayerProgress
    @Environment(\.dismiss) private var dismiss

    @State private var level = 0
    @State private var foundDifferences: Set<Int> = []
    @State private var mistakes = 0
    @State private var showCelebration = false
    @State private var wrongTapPosition: CGPoint?
    @State private var currentPuzzle: DifferencePuzzle?

    private let totalLevels = 5

    var body: some View {
        VStack(spacing: 12) {
            progressInfo

            if let puzzle = currentPuzzle {
                GeometryReader { geo in
                    let isWide = geo.size.width > geo.size.height
                    if isWide {
                        HStack(spacing: 8) {
                            puzzleImage(puzzle: puzzle, showDifferences: false, size: geo.size.width / 2 - 12)
                            puzzleImage(puzzle: puzzle, showDifferences: true, size: geo.size.width / 2 - 12)
                        }
                    } else {
                        VStack(spacing: 8) {
                            puzzleImage(puzzle: puzzle, showDifferences: false, size: min(geo.size.width, geo.size.height / 2 - 12))
                            puzzleImage(puzzle: puzzle, showDifferences: true, size: min(geo.size.width, geo.size.height / 2 - 12))
                        }
                    }
                }
            }
        }
        .padding()
        .navigationTitle("Zoek het Verschil")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if showCelebration {
                CelebrationView(stars: calculatedStars) {
                    progress.updateStars(gameId: "verschillen", newStars: calculatedStars)
                    dismiss()
                }
            }
        }
        .onAppear(perform: generatePuzzle)
    }

    private var progressInfo: some View {
        HStack {
            HStack(spacing: 4) {
                ForEach(0..<totalLevels, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(index < level ? Color.green : Color.gray.opacity(0.2))
                        .frame(height: 8)
                }
            }

            Spacer()

            if let puzzle = currentPuzzle {
                Text("\(foundDifferences.count)/\(puzzle.differences.count)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.purple)
            }
        }
    }

    private func puzzleImage(puzzle: DifferencePuzzle, showDifferences: Bool, size: CGFloat) -> some View {
        let itemSize = size / 6

        return ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(.gray.opacity(0.2), lineWidth: 1)
                )

            ForEach(puzzle.baseItems) { item in
                Image(systemName: item.symbol)
                    .font(.system(size: itemSize * 0.6))
                    .foregroundStyle(item.color)
                    .position(
                        x: item.x * size,
                        y: item.y * size
                    )
            }

            if showDifferences {
                ForEach(Array(puzzle.differences.enumerated()), id: \.offset) { index, diff in
                    let isFound = foundDifferences.contains(index)
                    Image(systemName: diff.symbol)
                        .font(.system(size: itemSize * 0.6))
                        .foregroundStyle(diff.color)
                        .position(x: diff.x * size, y: diff.y * size)
                        .overlay {
                            if isFound {
                                Circle()
                                    .stroke(.green, lineWidth: 3)
                                    .frame(width: itemSize, height: itemSize)
                                    .position(x: diff.x * size, y: diff.y * size)
                            }
                        }
                }
            }
        }
        .frame(width: size, height: size)
        .contentShape(Rectangle())
        .onTapGesture { location in
            if showDifferences {
                checkTap(at: location, in: size, puzzle: puzzle)
            }
        }
    }

    private var calculatedStars: Int {
        if mistakes == 0 { return 3 }
        if mistakes <= 3 { return 2 }
        return 1
    }

    private func checkTap(at location: CGPoint, in size: CGFloat, puzzle: DifferencePuzzle) {
        let tapRadius: CGFloat = size / 8

        for (index, diff) in puzzle.differences.enumerated() {
            if foundDifferences.contains(index) { continue }

            let diffPoint = CGPoint(x: diff.x * size, y: diff.y * size)
            let distance = hypot(location.x - diffPoint.x, location.y - diffPoint.y)

            if distance < tapRadius {
                foundDifferences.insert(index)
                SoundManager.shared.playCorrect()
                HapticsManager.shared.success()

                if foundDifferences.count == puzzle.differences.count {
                    level += 1
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        if level >= totalLevels {
                            showCelebration = true
                        } else {
                            generatePuzzle()
                        }
                    }
                }
                return
            }
        }

        mistakes += 1
        SoundManager.shared.playWrong()
        HapticsManager.shared.error()
    }

    private func generatePuzzle() {
        foundDifferences = []

        let symbols = ["circle.fill", "triangle.fill", "square.fill", "star.fill",
                       "heart.fill", "diamond.fill", "hexagon.fill", "pentagon.fill"]
        let colors: [Color] = [.red, .blue, .green, .orange, .purple, .pink]

        let baseCount = 6 + level
        var baseItems: [PuzzleItem] = []
        for _ in 0..<baseCount {
            baseItems.append(PuzzleItem(
                symbol: symbols.randomElement()!,
                color: colors.randomElement()!,
                x: CGFloat.random(in: 0.15...0.85),
                y: CGFloat.random(in: 0.15...0.85)
            ))
        }

        let diffCount = min(3 + level / 2, 5)
        var differences: [PuzzleItem] = []
        for _ in 0..<diffCount {
            let altSymbol = symbols.randomElement()!
            let altColor = colors.randomElement()!
            differences.append(PuzzleItem(
                symbol: altSymbol,
                color: altColor,
                x: CGFloat.random(in: 0.15...0.85),
                y: CGFloat.random(in: 0.15...0.85)
            ))
        }

        currentPuzzle = DifferencePuzzle(baseItems: baseItems, differences: differences)
        SpeechManager.shared.speak("Zoek \(diffCount) verschillen")
    }
}

private struct PuzzleItem: Identifiable {
    let id = UUID()
    let symbol: String
    let color: Color
    let x: CGFloat
    let y: CGFloat
}

private struct DifferencePuzzle {
    let baseItems: [PuzzleItem]
    let differences: [PuzzleItem]
}

#Preview {
    NavigationStack {
        VerschillenView()
            .environmentObject(PlayerProgress())
    }
}
