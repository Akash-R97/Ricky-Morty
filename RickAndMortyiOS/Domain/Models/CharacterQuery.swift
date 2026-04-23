import Foundation

public struct CharacterQuery: Hashable, Sendable {
    public var name: String?
    public var status: CharacterStatus?

    public init(name: String? = nil, status: CharacterStatus? = nil) {
        let trimmed = name?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.name = (trimmed?.isEmpty ?? true) ? nil : trimmed
        self.status = status
    }

    public var isEmpty: Bool { name == nil && status == nil }
}
