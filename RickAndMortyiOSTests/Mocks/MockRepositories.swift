import Foundation
@testable import RickAndMortyiOS

actor MockCharacterRepository: CharacterRepository {
    enum Mode {
        case success(pages: [Int: Page<Character>])
        case failure(DomainError)
    }

    private(set) var receivedPages: [Int] = []
    private(set) var receivedQueries: [CharacterQuery] = []
    var mode: Mode

    init(mode: Mode) { self.mode = mode }

    func setMode(_ mode: Mode) { self.mode = mode }

    func fetchCharacters(page: Int, query: CharacterQuery) async throws -> Page<Character> {
        receivedPages.append(page)
        receivedQueries.append(query)
        switch mode {
        case .success(let pages):
            if let result = pages[page] { return result }
            return Page(items: [], pageNumber: page, totalPages: page, totalItems: 0)
        case .failure(let error):
            throw error
        }
    }

    func fetchCharacter(id: Int) async throws -> Character {
        switch mode {
        case .success:
            return CharacterFixtures.rick(id: id)
        case .failure(let error):
            throw error
        }
    }
}

actor MockEpisodeRepository: EpisodeRepository {
    var episodes: [Episode]
    init(episodes: [Episode] = []) { self.episodes = episodes }

    func fetchEpisodes(urls: [URL]) async throws -> [Episode] {
        episodes
    }
}

actor MockFavouritesRepository: FavouritesRepository {
    private var ids: Set<Int>
    private var continuations: [UUID: AsyncStream<Set<Int>>.Continuation] = [:]

    init(initial: Set<Int> = []) { self.ids = initial }

    func favouriteIDs() -> AsyncStream<Set<Int>> {
        AsyncStream { continuation in
            let id = UUID()
            continuations[id] = continuation
            continuation.yield(ids)
            continuation.onTermination = { [weak self] _ in
                Task { await self?.remove(id) }
            }
        }
    }

    private func remove(_ id: UUID) {
        continuations[id] = nil
    }

    func currentFavouriteIDs() async -> Set<Int> { ids }

    func isFavourite(id: Int) async -> Bool { ids.contains(id) }

    func toggleFavourite(id: Int) async {
        if ids.contains(id) { ids.remove(id) } else { ids.insert(id) }
        for continuation in continuations.values { continuation.yield(ids) }
    }
}
