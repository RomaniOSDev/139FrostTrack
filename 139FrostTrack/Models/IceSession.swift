import Foundation

struct IceSession: Identifiable, Codable, Hashable {
    static func == (lhs: IceSession, rhs: IceSession) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    let id: UUID
    let date: Date
    var sportType: SportType
    var duration: Int
    var intensity: Int
    var moodBefore: Int?
    var moodAfter: Int?
    var elements: [IceElement]
    var notes: String?
    var isFavorite: Bool
    let createdAt: Date
    /// Indoor / outdoor / synthetic / rental — optional for older saved data
    var venueType: IceVenueType?
    /// Free-text rink or arena name
    var rinkName: String?
}
