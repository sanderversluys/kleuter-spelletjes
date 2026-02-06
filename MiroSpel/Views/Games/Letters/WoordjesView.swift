import SwiftUI

struct WoordjesView: View {
    @EnvironmentObject var progress: PlayerProgress
    @Environment(\.dismiss) private var dismiss

    @State private var currentItem: WordItem = allWords[0]
    @State private var options: [String] = []
    @State private var score = 0
    @State private var round = 0
    @State private var totalRounds = 10
    @State private var mistakes = 0
    @State private var showCelebration = false
    @State private var shakeWord: String?
    @State private var correctWord: String?
    @State private var wrongWord: String?
    @State private var usedIndices: Set<Int> = []

    private struct WordItem {
        let word: String
        let emoji: String
    }

    private static let allWords: [WordItem] = [
        WordItem(word: "KAT", emoji: "🐱"),
        WordItem(word: "VIS", emoji: "🐟"),
        WordItem(word: "BUS", emoji: "🚌"),
        WordItem(word: "ZON", emoji: "☀️"),
        WordItem(word: "BAL", emoji: "⚽"),
        WordItem(word: "KIP", emoji: "🐔"),
        WordItem(word: "KOE", emoji: "🐄"),
        WordItem(word: "BIJ", emoji: "🐝"),
        WordItem(word: "OOG", emoji: "👁️"),
        WordItem(word: "MAN", emoji: "👨"),
        WordItem(word: "VOS", emoji: "🦊"),
        WordItem(word: "BOT", emoji: "🦴"),
        WordItem(word: "BOM", emoji: "💣"),
        WordItem(word: "TAS", emoji: "👜"),
        WordItem(word: "BEL", emoji: "🔔"),
        WordItem(word: "BED", emoji: "🛏️"),
        WordItem(word: "RAT", emoji: "🐀"),
    ]

    var body: some View {
        VStack(spacing: 24) {
            progressBar

            Spacer()

            emojiView

            Spacer()

            optionsList

            Spacer()
        }
        .padding()
        .navigationTitle("Woordjes Leren")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if showCelebration {
                CelebrationView(stars: calculatedStars) {
                    progress.updateStars(gameId: "woordjes", newStars: calculatedStars)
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

    private var emojiView: some View {
        Text(currentItem.emoji)
            .font(.system(size: 180))
            .onTapGesture {
                SpeechManager.shared.speak(currentItem.word)
            }
    }

    private var optionsList: some View {
        HStack(spacing: 64) {
            ForEach(options, id: \.self) { word in
                WordOptionCard(
                    word: word,
                    isShaking: shakeWord == word,
                    isCorrect: correctWord == word,
                    isWrong: wrongWord == word
                ) {
                    checkAnswer(word)
                }
            }
        }
        .padding(.horizontal)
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

        shakeWord = nil
        correctWord = nil
        wrongWord = nil

        // Pick a word we haven't used yet
        var index: Int
        repeat {
            index = Int.random(in: 0..<Self.allWords.count)
        } while usedIndices.contains(index)
        usedIndices.insert(index)

        currentItem = Self.allWords[index]

        // Build distractors with same word length
        let wordLength = currentItem.word.count
        let sameLength = Self.allWords
            .filter { $0.word != currentItem.word && $0.word.count == wordLength }
            .map(\.word)
            .shuffled()

        var distractors = Array(sameLength.prefix(2))

        // If not enough same-length words, pick any other word
        if distractors.count < 2 {
            let others = Self.allWords
                .filter { $0.word != currentItem.word && !distractors.contains($0.word) }
                .map(\.word)
                .shuffled()
            distractors.append(contentsOf: others.prefix(2 - distractors.count))
        }

        options = ([currentItem.word] + distractors).shuffled()
    }

    private func checkAnswer(_ word: String) {
        if word == currentItem.word {
            correctWord = word
            SoundManager.shared.playCorrect()
            HapticsManager.shared.success()
            round += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                startNewRound()
            }
        } else {
            wrongWord = word
            shakeWord = word
            mistakes += 1
            SoundManager.shared.playWrong()
            HapticsManager.shared.error()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                shakeWord = nil
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                wrongWord = nil
            }
        }
    }
}

private let phoneticMap: [Character: String] = [
    "A": "ah", "B": "buh", "C": "suh", "D": "duh", "E": "eh",
    "F": "fuh", "G": "guh", "H": "huh", "I": "ih", "J": "juh",
    "K": "kuh", "L": "luh", "M": "muh", "N": "nuh", "O": "oh",
    "P": "puh", "Q": "kuh", "R": "ruh", "S": "suh", "T": "tuh",
    "U": "uh", "V": "vuh", "W": "wuh", "X": "ks", "Y": "ie", "Z": "zuh",
]

private struct WordOptionCard: View {
    let word: String
    let isShaking: Bool
    let isCorrect: Bool
    let isWrong: Bool
    let action: () -> Void

    private var thumbColor: Color {
        if isCorrect { return .green }
        if isWrong { return .red }
        return .gray.opacity(0.4)
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 2) {
                ForEach(Array(word.enumerated()), id: \.offset) { _, letter in
                    Text(String(letter))
                        .font(.system(size: 140, weight: .bold, design: .rounded))
                        .foregroundStyle(isCorrect ? .green : .primary)
                        .onTapGesture {
                            SpeechManager.shared.speak(String(letter).lowercased())
                        }
                }
            }

            Button(action: action) {
                Image(systemName: "hand.thumbsup.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(thumbColor)
                    .animation(.easeInOut(duration: 0.3), value: isCorrect)
                    .animation(.easeInOut(duration: 0.3), value: isWrong)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 16)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    isCorrect ? .green : isWrong ? .red : .gray.opacity(0.3),
                    lineWidth: 2
                )
        )
        .offset(x: isShaking ? -8 : 0)
        .animation(
            isShaking ? .default.repeatCount(3, autoreverses: true).speed(6) : .default,
            value: isShaking
        )
    }
}

#Preview {
    NavigationStack {
        WoordjesView()
            .environmentObject(PlayerProgress())
    }
}
