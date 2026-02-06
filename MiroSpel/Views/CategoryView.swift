import SwiftUI

struct CategoryView: View {
    let category: GameCategory
    @EnvironmentObject var progress: PlayerProgress

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                ForEach(category.games) { game in
                    NavigationLink {
                        gameDestination(for: game)
                    } label: {
                        GameCard(game: game, stars: progress.starsFor(gameId: game.id))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationTitle(category.rawValue)
        .background(
            category.color.opacity(0.05).ignoresSafeArea()
        )
    }

    @ViewBuilder
    private func gameDestination(for game: GameInfo) -> some View {
        switch game.id {
        case "letterzoeker":
            LetterHerkenView()
        case "rijmracer":
            RijmenView()
        case "woordjes":
            WoordjesView()
        case "tellen":
            TellenView()
        case "grootklein":
            GrootKleinView()
        case "verschillen":
            VerschillenView()
        case "geheugen":
            GeheugenView()
        case "kleuren":
            KleurenView()
        default:
            Text("Komt binnenkort!")
        }
    }
}

#Preview {
    NavigationStack {
        CategoryView(category: .taal)
            .environmentObject(PlayerProgress())
    }
}
