import SwiftUI

enum ElementDifficulty: String, CaseIterable, Codable {
    case single = "Single"
    case double = "Double"
    case triple = "Triple"
    case quadruple = "Quadruple"

    var value: Int {
        switch self {
        case .single: return 1
        case .double: return 2
        case .triple: return 3
        case .quadruple: return 4
        }
    }

    var color: Color {
        switch self {
        case .single: return .frostPrimary
        case .double: return .frostPrimary
        case .triple: return .frostAccent
        case .quadruple: return .frostTextPrimary
        }
    }
}
