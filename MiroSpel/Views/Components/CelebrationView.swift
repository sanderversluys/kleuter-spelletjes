import SwiftUI

struct CelebrationView: View {
    let stars: Int
    let onDismiss: () -> Void

    @State private var showStars = false
    @State private var confettiPieces: [ConfettiPiece] = []
    @State private var animateConfetti = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: 24) {
                Text("Goed gedaan!")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                HStack(spacing: 12) {
                    ForEach(0..<3, id: \.self) { index in
                        Image(systemName: index < stars ? "star.fill" : "star")
                            .font(.system(size: 50))
                            .foregroundStyle(index < stars ? .yellow : .white.opacity(0.3))
                            .scaleEffect(showStars ? 1.0 : 0.1)
                            .animation(
                                .spring(response: 0.5, dampingFraction: 0.5)
                                    .delay(Double(index) * 0.2),
                                value: showStars
                            )
                    }
                }

                Button(action: onDismiss) {
                    Text("Verder")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 200, height: 60)
                        .background(.green, in: RoundedRectangle(cornerRadius: 20))
                }
                .padding(.top, 8)
            }

            ForEach(confettiPieces) { piece in
                Circle()
                    .fill(piece.color)
                    .frame(width: piece.size, height: piece.size)
                    .offset(
                        x: animateConfetti ? piece.endX : piece.startX,
                        y: animateConfetti ? piece.endY : piece.startY
                    )
                    .opacity(animateConfetti ? 0 : 1)
            }
        }
        .onAppear {
            confettiPieces = (0..<30).map { _ in ConfettiPiece() }
            withAnimation(.spring(response: 0.6)) {
                showStars = true
            }
            withAnimation(.easeOut(duration: 1.5)) {
                animateConfetti = true
            }
            SoundManager.shared.playCelebration()
            HapticsManager.shared.success()
        }
    }
}

private struct ConfettiPiece: Identifiable {
    let id = UUID()
    let color: Color
    let size: CGFloat
    let startX: CGFloat
    let startY: CGFloat
    let endX: CGFloat
    let endY: CGFloat

    init() {
        let colors: [Color] = [.red, .blue, .green, .yellow, .orange, .pink, .purple]
        self.color = colors.randomElement()!
        self.size = CGFloat.random(in: 6...12)
        self.startX = CGFloat.random(in: -20...20)
        self.startY = -50
        self.endX = CGFloat.random(in: -200...200)
        self.endY = CGFloat.random(in: 200...500)
    }
}

#Preview {
    CelebrationView(stars: 3, onDismiss: {})
}
