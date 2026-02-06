import Foundation

enum GameDifficulty: Int, CaseIterable, Comparable {
    case makkelijk = 1
    case gemiddeld = 2
    case moeilijk = 3

    static func < (lhs: GameDifficulty, rhs: GameDifficulty) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
