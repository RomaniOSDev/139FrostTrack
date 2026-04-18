import Foundation

struct IceElement: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var type: ElementType
    var difficulty: ElementDifficulty
    var successRate: Int
    var attempts: Int
    var successful: Int
    var notes: String?
    var isFavorite: Bool
    /// Figure skating jump family — only meaningful when `type == .jump`
    var jumpType: JumpType?

    var successPercentage: Double {
        guard attempts > 0 else { return 0 }
        return Double(successful) / Double(attempts) * 100
    }
}
