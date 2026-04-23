import XCTest
@testable import RickAndMortyiOS

@MainActor
final class CharacterListViewModelTests: XCTestCase {

    private func makeSUT(
        pages: [Int: Page<Character>] = [:],
        favourites: Set<Int> = []
    ) -> (CharacterListViewModel, MockCharacterRepository, MockFavouritesRepository) {
        let charactersRepo = MockCharacterRepository(mode: .success(pages: pages))
        let favouritesRepo = MockFavouritesRepository(initial: favourites)
        let sut = CharacterListViewModel(
            fetchCharacters: FetchCharactersUseCaseImpl(repository: charactersRepo),
            toggleFavourite: ToggleFavouriteUseCaseImpl(repository: favouritesRepo),
            favouritesRepo: favouritesRepo,
            searchDebounce: .milliseconds(10)
        )
        return (sut, charactersRepo, favouritesRepo)
    }

    private func waitFor(
        timeout: TimeInterval = 1.0,
        _ condition: @MainActor () -> Bool
    ) async {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return }
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
    }

    // MARK: - Initial load

    func test_onAppear_loadsFirstPage() async {
        let firstPage = CharacterFixtures.page(
            [CharacterFixtures.rick(), CharacterFixtures.morty()],
            page: 1,
            totalPages: 3
        )
        let (sut, repo, _) = makeSUT(pages: [1: firstPage])

        sut.onAppear()
        await waitFor { sut.state == .loaded }

        XCTAssertEqual(sut.characters.count, 2)
        let receivedPages = await repo.receivedPages
        XCTAssertEqual(receivedPages, [1])
    }

    func test_initialLoadFailure_setsErrorState() async {
        let charactersRepo = MockCharacterRepository(mode: .failure(.offline))
        let favouritesRepo = MockFavouritesRepository()
        let sut = CharacterListViewModel(
            fetchCharacters: FetchCharactersUseCaseImpl(repository: charactersRepo),
            toggleFavourite: ToggleFavouriteUseCaseImpl(repository: favouritesRepo),
            favouritesRepo: favouritesRepo,
            searchDebounce: .milliseconds(10)
        )

        sut.onAppear()
        await waitFor { if case .error = sut.state { return true } else { return false } }

        if case .error(let message) = sut.state {
            XCTAssertEqual(message, DomainError.offline.userMessage)
        } else {
            XCTFail("Expected error state, got \(sut.state)")
        }
    }

    // MARK: - Pagination

    func test_loadNextPageIfNeeded_appendsResults() async {
        let page1 = CharacterFixtures.page(
            (0..<10).map { CharacterFixtures.rick(id: $0 + 1) },
            page: 1,
            totalPages: 2
        )
        let page2 = CharacterFixtures.page(
            (10..<14).map { CharacterFixtures.rick(id: $0 + 1) },
            page: 2,
            totalPages: 2
        )
        let (sut, repo, _) = makeSUT(pages: [1: page1, 2: page2])

        sut.onAppear()
        await waitFor { sut.state == .loaded }
        XCTAssertEqual(sut.characters.count, 10)

        // Trigger near the end of the list (last 5 items qualify)
        await sut.loadNextPageIfNeeded(currentItem: sut.characters[7])
        await waitFor { sut.characters.count == 14 }

        let received = await repo.receivedPages
        XCTAssertEqual(received, [1, 2])
        XCTAssertEqual(sut.characters.count, 14)
    }

    func test_loadNextPageIfNeeded_doesNothingPastLastPage() async {
        let page1 = CharacterFixtures.page(
            [CharacterFixtures.rick()],
            page: 1,
            totalPages: 1
        )
        let (sut, repo, _) = makeSUT(pages: [1: page1])

        sut.onAppear()
        await waitFor { sut.state == .loaded }

        await sut.loadNextPageIfNeeded(currentItem: sut.characters[0])

        let received = await repo.receivedPages
        XCTAssertEqual(received, [1])
    }

    // MARK: - Search

    func test_search_debouncesAndReloads() async {
        let pageA = CharacterFixtures.page([CharacterFixtures.rick()], page: 1, totalPages: 1)
        let (sut, repo, _) = makeSUT(pages: [1: pageA])

        sut.onAppear()
        await waitFor { sut.state == .loaded }

        sut.searchText = "ri"
        sut.searchText = "ric"
        sut.searchText = "rick"

        // Wait long enough for the debounced search to fire.
        try? await Task.sleep(nanoseconds: 80_000_000)
        await waitFor { sut.state == .loaded }

        let queries = await repo.receivedQueries
        XCTAssertTrue(queries.contains { $0.name == "rick" }, "Expected a query for 'rick', got \(queries.map { $0.name ?? "nil" })")
        XCTAssertLessThan(queries.count, 4, "Search should have been debounced — got \(queries.count) requests")
    }

    func test_search_noMatchesProducesEmptyState() async {
        let charactersRepo = MockCharacterRepository(mode: .failure(.notFound))
        let favouritesRepo = MockFavouritesRepository()
        let sut = CharacterListViewModel(
            fetchCharacters: FetchCharactersUseCaseImpl(repository: charactersRepo),
            toggleFavourite: ToggleFavouriteUseCaseImpl(repository: favouritesRepo),
            favouritesRepo: favouritesRepo,
            searchDebounce: .milliseconds(10)
        )

        sut.onAppear()
        await waitFor { sut.state == .empty }
        XCTAssertEqual(sut.state, .empty)
        XCTAssertTrue(sut.characters.isEmpty)
    }

    // MARK: - Favourites

    func test_toggleFavourite_updatesFavouriteIDs() async {
        let firstPage = CharacterFixtures.page([CharacterFixtures.rick()], page: 1, totalPages: 1)
        let (sut, _, favs) = makeSUT(pages: [1: firstPage])

        sut.onAppear()
        await waitFor { sut.state == .loaded }
        XCTAssertFalse(sut.isFavourite(sut.characters[0]))

        await sut.toggleFavourite(sut.characters[0])
        await waitFor { sut.favouriteIDs.contains(1) }

        XCTAssertTrue(sut.isFavourite(sut.characters[0]))
        let stored = await favs.currentFavouriteIDs()
        XCTAssertEqual(stored, [1])
    }
}
