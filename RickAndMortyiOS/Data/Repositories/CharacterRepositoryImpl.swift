import Foundation

public actor CharacterRepositoryImpl: CharacterRepository {
    private let network: NetworkService
    private let cache: CharacterPageCache?

    public init(network: NetworkService, cache: CharacterPageCache? = nil) {
        self.network = network
        self.cache = cache
    }

    public func fetchCharacters(page: Int, query: CharacterQuery) async throws -> Page<Character> {
        do {
            let dto: PagedResponseDTO<CharacterDTO> = try await network.request(
                .characters(page: page, query: query),
                as: PagedResponseDTO<CharacterDTO>.self
            )
            let mapped = CharacterMapper.mapPage(dto, page: page)
            await cache?.store(page: mapped, query: query)
            return mapped
        } catch let error as DomainError {
            // Offline fallback: only for page 1 / no filters, otherwise we'd
            // need a per-query cache.
            if case .offline = error,
               page == 1, query.isEmpty,
               let cached = await cache?.load(query: query) {
                return cached
            }
            throw error
        }
    }

    public func fetchCharacter(id: Int) async throws -> Character {
        let dto: CharacterDTO = try await network.request(.character(id: id), as: CharacterDTO.self)
        return CharacterMapper.map(dto)
    }
}
