import Foundation

struct IceGoal: Identifiable, Codable, Hashable {
    static func == (lhs: IceGoal, rhs: IceGoal) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    let id: UUID
    var title: String
    var description: String
    var targetDate: Date?
    var targetElement: String?
    var targetDifficulty: ElementDifficulty?
    var isCompleted: Bool
    let createdAt: Date
}
