import SwiftUI

struct GeheugenView: View {
    @EnvironmentObject var progress: PlayerProgress
    @Environment(\.dismiss) private var dismiss

    @State private var cards: [MemoryCard] = []
    @State private var flippedIndices: [Int] = []
    @State private var matchedPairs: Set<String> = []
    @State private var mistakes = 0
    @State private var level = 0
    @State private var showCelebration = false
    @State private var isChecking = false

    private let totalLevels = 4
    private let allSymbols = ["🐱", "🐶", "🐸", "🦁", "🐧", "🐝",
                               "🦋", "🐠", "🐢", "🐰", "🦊", "🐼"]

    var body: some View {
        VStack(spacing: 12) {
            progressInfo

            cardsGrid
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .navigationTitle("Memory")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if showCelebration {
                CelebrationView(stars: calculatedStars) {
                    progress.updateStars(gameId: "geheugen", newStars: calculatedStars)
                    dismiss()
                }
            }
        }
        .onAppear(perform: setupLevel)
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

            Text("\(matchedPairs.count)/\(pairCount) paren")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.purple)
        }
    }

    private var pairCount: Int {
        return 2 + level
    }

    private var columnCount: Int {
        pairCount <= 3 ? 3 : 4
    }

    private var cardsGrid: some View {
        GeometryReader { geo in
            let spacing: CGFloat = 10
            let cols = CGFloat(columnCount)
            let totalCards = cards.count
            let rows = CGFloat((totalCards + columnCount - 1) / columnCount)
            let availableWidth = geo.size.width - spacing * (cols - 1)
            let availableHeight = geo.size.height - spacing * (rows - 1)
            let tileSize = min(availableWidth / cols, availableHeight / rows)

            let columns = Array(repeating: GridItem(.fixed(tileSize), spacing: spacing), count: columnCount)

            LazyVGrid(columns: columns, spacing: spacing) {
                ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                    MemoryCardView(
                        card: card,
                        isFaceUp: flippedIndices.contains(index) || matchedPairs.contains(card.pairId),
                        isMatched: matchedPairs.contains(card.pairId),
                        size: tileSize
                    ) {
                        cardTapped(at: index)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var calculatedStars: Int {
        if mistakes <= 2 { return 3 }
        if mistakes <= 6 { return 2 }
        return 1
    }

    private func setupLevel() {
        guard level < totalLevels else {
            showCelebration = true
            return
        }

        flippedIndices = []
        matchedPairs = []

        let count = pairCount
        let symbols = Array(allSymbols.shuffled().prefix(count))

        cards = (symbols + symbols).enumerated().map { index, symbol in
            MemoryCard(symbol: symbol, pairId: symbol)
        }.shuffled()

        SpeechManager.shared.speak("Zoek \(count) paren")
    }

    private func cardTapped(at index: Int) {
        guard !isChecking else { return }
        guard !flippedIndices.contains(index) else { return }
        guard !matchedPairs.contains(cards[index].pairId) else { return }

        SoundManager.shared.playFlip()
        HapticsManager.shared.light()
        flippedIndices.append(index)

        if flippedIndices.count == 2 {
            isChecking = true
            let first = cards[flippedIndices[0]]
            let second = cards[flippedIndices[1]]

            if first.pairId == second.pairId {
                matchedPairs.insert(first.pairId)
                SoundManager.shared.playCorrect()
                HapticsManager.shared.success()

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    flippedIndices = []
                    isChecking = false

                    if matchedPairs.count == pairCount {
                        level += 1
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            setupLevel()
                        }
                    }
                }
            } else {
                mistakes += 1
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        flippedIndices = []
                    }
                    isChecking = false
                }
            }
        }
    }
}

private struct MemoryCard: Identifiable {
    let id = UUID()
    let symbol: String
    let pairId: String
}

private struct MemoryCardView: View {
    let card: MemoryCard
    let isFaceUp: Bool
    let isMatched: Bool
    let size: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(isFaceUp ? AnyShapeStyle(.white) : AnyShapeStyle(.blue.gradient))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(.blue.opacity(0.3), lineWidth: 2)
                    )
                    .shadow(color: .black.opacity(0.1), radius: 3, y: 2)

                if isFaceUp {
                    Text(card.symbol)
                        .font(.system(size: size * 0.5))
                }

                if isMatched {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(.green.opacity(0.15))
                }
            }
            .frame(width: size, height: size)
        }
        .disabled(isFaceUp || isMatched)
        .rotation3DEffect(
            .degrees(isFaceUp ? 0 : 180),
            axis: (x: 0, y: 1, z: 0)
        )
        .animation(.easeInOut(duration: 0.3), value: isFaceUp)
    }
}

#Preview {
    NavigationStack {
        GeheugenView()
            .environmentObject(PlayerProgress())
    }
}
