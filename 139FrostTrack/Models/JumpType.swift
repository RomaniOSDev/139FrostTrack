import Foundation

enum JumpType: String, CaseIterable, Codable {
    case toeLoop = "Toe Loop"
    case salchow = "Salchow"
    case loop = "Loop"
    case flip = "Flip"
    case lutz = "Lutz"
    case axel = "Axel"

    var icon: String {
        switch self {
        case .toeLoop: return "arrow.right"
        case .salchow: return "arrow.left"
        case .loop: return "arrow.up.arrow.down"
        case .flip: return "arrow.up"
        case .lutz: return "arrow.down"
        case .axel: return "star"
        }
    }
}
