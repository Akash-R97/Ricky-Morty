import Foundation
@testable import RickAndMortyiOS

enum CharacterFixtures {
    static func rick(id: Int = 1) -> Character {
        Character(
            id: id,
            name: "Rick Sanchez",
            status: .alive,
            species: "Human",
            type: "",
            gender: .male,
            origin: Location(name: "Earth (C-137)", url: URL(string: "https://rickandmortyapi.com/api/location/1")),
            location: Location(name: "Citadel of Ricks", url: URL(string: "https://rickandmortyapi.com/api/location/3")),
            imageURL: URL(string: "https://rickandmortyapi.com/api/character/avatar/1.jpeg"),
            episodeURLs: [URL(string: "https://rickandmortyapi.com/api/episode/1")!]
        )
    }

    static func morty(id: Int = 2) -> Character {
        Character(
            id: id,
            name: "Morty Smith",
            status: .alive,
            species: "Human",
            type: "",
            gender: .male,
            origin: Location(name: "Earth (C-137)", url: nil),
            location: Location(name: "Earth (Replacement Dimension)", url: nil),
            imageURL: URL(string: "https://rickandmortyapi.com/api/character/avatar/2.jpeg"),
            episodeURLs: []
        )
    }

    static func page(_ items: [Character], page: Int = 1, totalPages: Int = 1) -> Page<Character> {
        Page(items: items, pageNumber: page, totalPages: totalPages, totalItems: items.count)
    }
}
