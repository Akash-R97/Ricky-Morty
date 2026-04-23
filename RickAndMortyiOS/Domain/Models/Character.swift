import Foundation

public struct Character: Identifiable, Hashable, Sendable {
    public let id: Int
    public let name: String
    public let status: CharacterStatus
    public let species: String
    public let type: String
    public let gender: CharacterGender
    public let origin: Location
    public let location: Location
    public let imageURL: URL?
    public let episodeURLs: [URL]

    public init(
        id: Int,
        name: String,
        status: CharacterStatus,
        species: String,
        type: String,
        gender: CharacterGender,
        origin: Location,
        location: Location,
        imageURL: URL?,
        episodeURLs: [URL]
    ) {
        self.id = id
        self.name = name
        self.status = status
        self.species = species
        self.type = type
        self.gender = gender
        self.origin = origin
        self.location = location
        self.imageURL = imageURL
        self.episodeURLs = episodeURLs
    }

    // Identity-only Hashable: avoids hashing the episode URL array every time
    // a Character ends up in a dictionary or a NavigationPath.
    public static func == (lhs: Character, rhs: Character) -> Bool { lhs.id == rhs.id }
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

public struct Location: Hashable, Sendable {
    public let name: String
    public let url: URL?

    public init(name: String, url: URL?) {
        self.name = name
        self.url = url
    }
}
