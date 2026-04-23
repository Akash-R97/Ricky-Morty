import Foundation

public protocol FetchCharactersUseCase: Sendable {
    func callAsFunction(page: Int, query: CharacterQuery) async throws -> Page<Character>
}

public struct FetchCharactersUseCaseImpl: FetchCharactersUseCase {
    private let repository: CharacterRepository

    public init(repository: CharacterRepository) {
        self.repository = repository
    }

    public func callAsFunction(page: Int, query: CharacterQuery) async throws -> Page<Character> {
        guard page > 0 else { throw DomainError.unknown }
        return try await repository.fetchCharacters(page: page, query: query)
    }
}
