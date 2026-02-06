import SwiftUI

struct GrootKleinView: View {
    @EnvironmentObject var progress: PlayerProgress
    @Environment(\.dismiss) private var dismiss

    @State private var items: [SizeItem] = []
    @State private var orderedItems: [SizeItem] = []
    @State private var round = 0
    @State private var mistakes = 0
    @State private var showCelebration = false
    @State private var isAscending = true
    @State private var nextExpectedIndex = 0
    @State private var completedItems: Set<UUID> = []
    @State private var wrongItem: UUID?

    private let totalRounds = 8

    var body: some View {
        VStack(spacing: 24) {
            progressBar

            instructionText

            Spacer()

            targetArea

            Spacer()

            sourceArea

            Spacer()
        }
        .padding()
        .navigationTitle("Op een Rijtje")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if showCelebration {
                CelebrationView(stars: calculatedStars) {
                    progress.updateStars(gameId: "grootklein", newStars: calculatedStars)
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

    private var instructionText: some View {
        Text(isAscending ? "Zet van klein naar groot" : "Zet van groot naar klein")
            .font(.system(size: 28, weight: .bold, design: .rounded))
            .foregroundStyle(.primary)
    }

    private var targetArea: some View {
        HStack(spacing: 12) {
            ForEach(0..<orderedItems.count, id: \.self) { index in
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(style: StrokeStyle(lineWidth: 2, dash: [6]))
                        .foregroundStyle(.gray.opacity(0.3))
                        .frame(width: 100, height: 100)

                    if index < nextExpectedIndex {
                        Text(orderedItems[index].emoji)
                            .font(.system(size: CGFloat(orderedItems[index].displaySize)))
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
        }
        .animation(.spring(response: 0.4), value: nextExpectedIndex)
    }

    private var sourceArea: some View {
        HStack(spacing: 16) {
            ForEach(items) { item in
                if !completedItems.contains(item.id) {
                    Button {
                        selectItem(item)
                    } label: {
                        Text(item.emoji)
                            .font(.system(size: CGFloat(item.displaySize)))
                            .frame(width: 100, height: 100)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(wrongItem == item.id ? .red : .clear, lineWidth: 3)
                            )
                    }
                    .offset(x: wrongItem == item.id ? -5 : 0)
                    .animation(
                        wrongItem == item.id
                            ? .default.repeatCount(3, autoreverses: true).speed(6)
                            : .default,
                        value: wrongItem
                    )
                }
            }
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

        isAscending = Bool.random()
        completedItems = []
        nextExpectedIndex = 0
        wrongItem = nil

        let count = min(3 + round / 3, 5)
        let emojis = ["🌳", "🏠", "⭐️", "🐱", "🎈", "🚗", "🌸", "🍎"]
        let emoji = emojis.randomElement()!

        let sizes = (0..<count).map { i in
            36 + i * 11
        }

        orderedItems = sizes.enumerated().map { index, size in
            SizeItem(emoji: emoji, size: size, displaySize: size, order: index)
        }

        if !isAscending {
            orderedItems.reverse()
        }

        items = orderedItems.shuffled()

        let direction = isAscending ? "klein naar groot" : "groot naar klein"
        SpeechManager.shared.speak("Zet van \(direction)")
    }

    private func selectItem(_ item: SizeItem) {
        let expected = orderedItems[nextExpectedIndex]
        if item.id == expected.id {
            completedItems.insert(item.id)
            nextExpectedIndex += 1
            SoundManager.shared.playCorrect()
            HapticsManager.shared.light()

            if nextExpectedIndex >= orderedItems.count {
                round += 1
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    startNewRound()
                }
            }
        } else {
            mistakes += 1
            wrongItem = item.id
            SoundManager.shared.playWrong()
            HapticsManager.shared.error()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                wrongItem = nil
            }
        }
    }
}

private struct SizeItem: Identifiable {
    let id = UUID()
    let emoji: String
    let size: Int
    let displaySize: Int
    let order: Int
}

#Preview {
    NavigationStack {
        GrootKleinView()
            .environmentObject(PlayerProgress())
    }
}
