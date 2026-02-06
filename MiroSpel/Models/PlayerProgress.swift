import SwiftUI

class PlayerProgress: ObservableObject {
    private let defaults = UserDefaults.standard
    private let starsKey = "gameStars"

    @Published private(set) var stars: [String: Int] {
        didSet {
            if let data = try? JSONEncoder().encode(stars) {
                defaults.set(data, forKey: starsKey)
            }
        }
    }

    init() {
        if let data = defaults.data(forKey: starsKey),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            self.stars = decoded
        } else {
            self.stars = [:]
        }
    }

    func starsFor(gameId: String) -> Int {
        stars[gameId] ?? 0
    }

    func updateStars(gameId: String, newStars: Int) {
        let current = starsFor(gameId: gameId)
        if newStars > current {
            stars[gameId] = min(newStars, 3)
        }
    }

    func totalStars() -> Int {
        stars.values.reduce(0, +)
    }
}
