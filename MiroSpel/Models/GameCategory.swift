import SwiftUI

enum GameCategory: String, CaseIterable, Identifiable {
    case taal = "Taal"
    case rekenen = "Rekenen"
    case waarnemen = "Waarnemen"
    case motoriek = "Motoriek"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .taal: return "textformat.abc"
        case .rekenen: return "number.circle.fill"
        case .waarnemen: return "eye.fill"
        case .motoriek: return "hand.draw.fill"
        }
    }

    var color: Color {
        switch self {
        case .taal: return .blue
        case .rekenen: return .orange
        case .waarnemen: return .purple
        case .motoriek: return .green
        }
    }

    var games: [GameInfo] {
        switch self {
        case .taal:
            return [
                GameInfo(id: "letterzoeker", name: "Letter Zoeker", icon: "a.circle.fill", description: "Vind de juiste letter", category: self),
                GameInfo(id: "rijmracer", name: "Rijm Racer", icon: "music.note.list", description: "Welk woord rijmt?", category: self),
                GameInfo(id: "woordjes", name: "Woordjes Leren", icon: "book.fill", description: "Welk woord hoort erbij?", category: self),
            ]
        case .rekenen:
            return [
                GameInfo(id: "tellen", name: "Tellen & Tikken", icon: "hand.tap.fill", description: "Tel de dingen", category: self),
                GameInfo(id: "grootklein", name: "Op een Rijtje", icon: "arrow.up.arrow.down", description: "Zet op volgorde", category: self),
            ]
        case .waarnemen:
            return [
                GameInfo(id: "verschillen", name: "Zoek het Verschil", icon: "sparkle.magnifyingglass", description: "Wat is anders?", category: self),
                GameInfo(id: "geheugen", name: "Memory", icon: "square.grid.2x2.fill", description: "Onthoud de kaartjes", category: self),
            ]
        case .motoriek:
            return [
                GameInfo(id: "kleuren", name: "Kleur het Plaatje", icon: "paintbrush.fill", description: "Kleur netjes in", category: self),
            ]
        }
    }
}

struct GameInfo: Identifiable {
    let id: String
    let name: String
    let icon: String
    let description: String
    let category: GameCategory
}
