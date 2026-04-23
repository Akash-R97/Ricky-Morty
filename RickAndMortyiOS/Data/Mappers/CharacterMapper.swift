import Foundation

enum CharacterMapper {
    static func map(_ dto: CharacterDTO) -> Character {
        Character(
            id: dto.id,
            name: dto.name,
            status: CharacterStatus(rawAPIValue: dto.status),
            species: dto.species,
            type: dto.type,
            gender: CharacterGender(rawAPIValue: dto.gender),
            origin: Location(name: dto.origin.name, url: URL(string: dto.origin.url)),
            location: Location(name: dto.location.name, url: URL(string: dto.location.url)),
            imageURL: URL(string: dto.image),
            episodeURLs: dto.episode.compactMap(URL.init(string:))
        )
    }

    static func mapPage(_ dto: PagedResponseDTO<CharacterDTO>, page: Int) -> Page<Character> {
        Page(
            items: dto.results.map(map),
            pageNumber: page,
            totalPages: dto.info.pages,
            totalItems: dto.info.count
        )
    }
}

enum EpisodeMapper {
    static func map(_ dto: EpisodeDTO) -> Episode {
        Episode(
            id: dto.id,
            name: dto.name,
            airDate: dto.airDate,
            code: dto.episode,
            url: URL(string: dto.url)
        )
    }
}
