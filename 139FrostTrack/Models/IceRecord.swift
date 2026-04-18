import Foundation

struct IceRecord: Identifiable, Codable, Hashable {
    static func == (lhs: IceRecord, rhs: IceRecord) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    let id: UUID
    var elementName: String
    var difficulty: ElementDifficulty
    var achievedDate: Date
    var notes: String?
}
