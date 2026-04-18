import Foundation

struct TrainingTemplate: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var sportType: SportType
    var elements: [IceElement]
    let createdAt: Date
}
