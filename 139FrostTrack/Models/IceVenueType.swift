import Foundation

enum IceVenueType: String, CaseIterable, Codable {
    case indoor = "Indoor"
    case outdoor = "Outdoor"
    case synthetic = "Synthetic"
    case rental = "Rental"
}
