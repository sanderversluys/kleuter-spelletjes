import SwiftUI

struct RijmenView: View {
    @EnvironmentObject var progress: PlayerProgress
    @Environment(\.dismiss) private var dismiss

    @State private var currentQuestion = 0
    @State private var score = 0
    @State private var mistakes = 0
    @State private var showCelebration = false
    @State private var selectedAnswer: String?
    @State private var isCorrectAnswer = false

    private let totalQuestions = 10

    private let questions: [RijmQuestion] = [
        RijmQuestion(word: "kat", emoji: "🐱", rhyme: "mat", distractors: ["hond", "boom"]),
        RijmQuestion(word: "huis", emoji: "🏠", rhyme: "muis", distractors: ["boot", "vis"]),
        RijmQuestion(word: "beer", emoji: "🐻", rhyme: "peer", distractors: ["hond", "kip"]),
        RijmQuestion(word: "maan", emoji: "🌙", rhyme: "baan", distractors: ["ster", "wolk"]),
        RijmQuestion(word: "vis", emoji: "🐟", rhyme: "dis", distractors: ["boot", "zee"]),
        RijmQuestion(word: "boom", emoji: "🌳", rhyme: "room", distractors: ["blad", "tak"]),
        RijmQuestion(word: "bal", emoji: "⚽️", rhyme: "mal", distractors: ["goal", "net"]),
        RijmQuestion(word: "roos", emoji: "🌹", rhyme: "boos", distractors: ["tulp", "blad"]),
        RijmQuestion(word: "bed", emoji: "🛏️", rhyme: "red", distractors: ["kast", "lamp"]),
        RijmQuestion(word: "ring", emoji: "💍", rhyme: "ding", distractors: ["goud", "hand"]),
        RijmQuestion(word: "dak", emoji: "🏠", rhyme: "tak", distractors: ["muur", "raam"]),
        RijmQuestion(word: "zon", emoji: "☀️", rhyme: "ton", distractors: ["maan", "wolk"]),
        RijmQuestion(word: "pop", emoji: "🧸", rhyme: "kop", distractors: ["beer", "spel"]),
        RijmQuestion(word: "boot", emoji: "⛵️", rhyme: "noot", distractors: ["vis", "zee"]),
        RijmQuestion(word: "bus", emoji: "🚌", rhyme: "kus", distractors: ["auto", "wiel"]),
    ]

    @State private var shuffledQuestions: [RijmQuestion] = []

    var body: some View {
        VStack(spacing: 24) {
            progressBar

            if currentQuestion < totalQuestions, currentQuestion < shuffledQuestions.count {
                let question = shuffledQuestions[currentQuestion]

                Spacer()

                questionCard(question)

                Spacer()

                answersSection(question)

                Spacer()
            }
        }
        .padding()
        .navigationTitle("Rijm Racer")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if showCelebration {
                CelebrationView(stars: calculatedStars) {
                    progress.updateStars(gameId: "rijmracer", newStars: calculatedStars)
                    dismiss()
                }
            }
        }
        .onAppear {
            shuffledQuestions = questions.shuffled()
            speakCurrentWord()
        }
    }

    private var progressBar: some View {
        HStack(spacing: 4) {
            ForEach(0..<totalQuestions, id: \.self) { index in
                RoundedRectangle(cornerRadius: 4)
                    .fill(index < currentQuestion ? Color.green : Color.gray.opacity(0.2))
                    .frame(height: 8)
            }
        }
    }

    private func questionCard(_ question: RijmQuestion) -> some View {
        VStack(spacing: 12) {
            Text(question.emoji)
                .font(.system(size: 80))

            Text(question.word)
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)

            Button {
                SpeechManager.shared.speak(question.word)
            } label: {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.title2)
                    .foregroundStyle(.blue)
                    .padding(12)
                    .background(.blue.opacity(0.1), in: Circle())
            }
        }
    }

    private func answersSection(_ question: RijmQuestion) -> some View {
        let allAnswers = ([question.rhyme] + question.distractors).shuffled()
        return VStack(spacing: 12) {
            Text("Wat rijmt op \(question.word)?")
                .font(.system(size: 20, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)

            ForEach(allAnswers, id: \.self) { answer in
                Button {
                    checkAnswer(answer, question: question)
                } label: {
                    Text(answer)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(answerColor(answer))
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(answerBackground(answer), in: RoundedRectangle(cornerRadius: 16))
                }
                .disabled(selectedAnswer != nil)
            }
        }
    }

    private func answerColor(_ answer: String) -> Color {
        guard let selected = selectedAnswer else { return .primary }
        if answer == selected && isCorrectAnswer { return .white }
        if answer == selected && !isCorrectAnswer { return .white }
        return .primary
    }

    private func answerBackground(_ answer: String) -> some ShapeStyle {
        guard let selected = selectedAnswer else {
            return AnyShapeStyle(.ultraThinMaterial)
        }
        if answer == selected && isCorrectAnswer {
            return AnyShapeStyle(.green)
        }
        if answer == selected && !isCorrectAnswer {
            return AnyShapeStyle(.red.opacity(0.6))
        }
        return AnyShapeStyle(.ultraThinMaterial)
    }

    private var calculatedStars: Int {
        if mistakes == 0 { return 3 }
        if mistakes <= 3 { return 2 }
        return 1
    }

    private func speakCurrentWord() {
        guard currentQuestion < shuffledQuestions.count else { return }
        SpeechManager.shared.speak(shuffledQuestions[currentQuestion].word)
    }

    private func checkAnswer(_ answer: String, question: RijmQuestion) {
        selectedAnswer = answer
        isCorrectAnswer = answer == question.rhyme

        if isCorrectAnswer {
            score += 1
            SoundManager.shared.playCorrect()
            HapticsManager.shared.success()
            SpeechManager.shared.speak("\(answer)! Goed zo!")
        } else {
            mistakes += 1
            SoundManager.shared.playWrong()
            HapticsManager.shared.error()
            SpeechManager.shared.speak("Dat was \(answer). \(question.word) rijmt op \(question.rhyme)")
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            currentQuestion += 1
            selectedAnswer = nil
            if currentQuestion >= totalQuestions {
                showCelebration = true
            } else {
                speakCurrentWord()
            }
        }
    }
}

private struct RijmQuestion {
    let word: String
    let emoji: String
    let rhyme: String
    let distractors: [String]
}

#Preview {
    NavigationStack {
        RijmenView()
            .environmentObject(PlayerProgress())
    }
}
