import Foundation

enum SportType: String, CaseIterable, Codable {
    case figureSkating = "Figure Skating"
    case hockey = "Hockey"
    case speedSkating = "Speed Skating"
    case curling = "Curling"

    var icon: String {
        switch self {
        case .figureSkating: return "figure.skating"
        case .hockey: return "hockey.puck.fill"
        case .speedSkating: return "figure.run"
        case .curling: return "circle"
        }
    }
}
