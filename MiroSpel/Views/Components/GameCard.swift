import SwiftUI

struct GameCard: View {
    let game: GameInfo
    let stars: Int

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: game.icon)
                .font(.system(size: 44))
                .foregroundStyle(.white)
                .frame(width: 80, height: 80)
                .background(game.category.color.gradient, in: Circle())

            Text(game.name)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)

            StarRating(count: stars)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(game.category.color.opacity(0.3), lineWidth: 2)
        )
    }
}

#Preview {
    let game = GameInfo(id: "test", name: "Letter Zoeker", icon: "a.circle.fill", description: "Vind de juiste letter", category: .taal)
    GameCard(game: game, stars: 2)
        .frame(width: 180)
        .padding()
}
