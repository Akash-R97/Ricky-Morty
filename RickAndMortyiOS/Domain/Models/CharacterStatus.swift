import Foundation

public enum CharacterStatus: String, Sendable, CaseIterable, Codable {
    case alive
    case dead
    case unknown

    public init(rawAPIValue: String) {
        switch rawAPIValue.lowercased() {
        case "alive": self = .alive
        case "dead": self = .dead
        default: self = .unknown
        }
    }
}

public enum CharacterGender: String, Sendable, Codable {
    case female
    case male
    case genderless
    case unknown

    public init(rawAPIValue: String) {
        switch rawAPIValue.lowercased() {
        case "female": self = .female
        case "male": self = .male
        case "genderless": self = .genderless
        default: self = .unknown
        }
    }
}
