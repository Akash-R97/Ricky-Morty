import Foundation

public struct CharacterDetail: Sendable, Equatable {
    public let character: Character
    public let episodes: [Episode]

    public init(character: Character, episodes: [Episode]) {
        self.character = character
        self.episodes = episodes
    }
}

public protocol FetchCharacterDetailUseCase: Sendable {
    func callAsFunction(character: Character) async throws -> CharacterDetail
    func callAsFunction(id: Int) async throws -> CharacterDetail
}

public struct FetchCharacterDetailUseCaseImpl: FetchCharacterDetailUseCase {
    private let characters: CharacterRepository
    private let episodes: EpisodeRepository

    public init(characters: CharacterRepository, episodes: EpisodeRepository) {
        self.characters = characters
        self.episodes = episodes
    }

    public func callAsFunction(character: Character) async throws -> CharacterDetail {
        let eps = try await episodes.fetchEpisodes(urls: character.episodeURLs)
        return CharacterDetail(character: character, episodes: eps)
    }

    public func callAsFunction(id: Int) async throws -> CharacterDetail {
        let character = try await characters.fetchCharacter(id: id)
        return try await callAsFunction(character: character)
    }
}
