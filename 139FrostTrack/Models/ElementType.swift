import Foundation

enum ElementType: String, CaseIterable, Codable {
    case jump = "Jump"
    case spin = "Spin"
    case stepSequence = "Step Sequence"
    case choreography = "Choreography"
    case lift = "Lift"
    case throwJump = "Throw Jump"
    case twist = "Twist"

    var icon: String {
        switch self {
        case .jump: return "arrow.up.circle"
        case .spin: return "arrow.triangle.2.circlepath"
        case .stepSequence: return "figure.walk"
        case .choreography: return "music.note"
        case .lift: return "arrow.up.square"
        case .throwJump: return "arrow.up.forward"
        case .twist: return "arrow.left.arrow.right"
        }
    }
}
