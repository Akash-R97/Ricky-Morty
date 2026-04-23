import XCTest
@testable import RickAndMortyiOS

@MainActor
final class CharacterDetailViewModelTests: XCTestCase {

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

    private func episode(_ id: Int) -> Episode {
        Episode(id: id, name: "Episode \(id)", airDate: "2014", code: "S01E\(id)", url: nil)
    }

    func test_onAppear_loadsEpisodesAndMarksLoaded() async {
        let character = CharacterFixtures.rick()
        let charactersRepo = MockCharacterRepository(mode: .success(pages: [:]))
        let episodesRepo = MockEpisodeRepository(episodes: [episode(1), episode(2)])
        let favouritesRepo = MockFavouritesRepository()
        let sut = CharacterDetailViewModel(
            character: character,
            fetchDetail: FetchCharacterDetailUseCaseImpl(characters: charactersRepo, episodes: episodesRepo),
            toggleFavourite: ToggleFavouriteUseCaseImpl(repository: favouritesRepo),
            favouritesRepo: favouritesRepo
        )

        sut.onAppear()
        await waitFor { sut.state == .loaded }

        XCTAssertEqual(sut.episodes.map(\.id), [1, 2])
        XCTAssertFalse(sut.isFavourite)
    }

    func test_loadFailure_setsErrorState() async {
        let character = CharacterFixtures.rick()
        let charactersRepo = MockCharacterRepository(mode: .success(pages: [:]))
        let episodesRepo = ThrowingEpisodeRepository(error: .offline)
        let favouritesRepo = MockFavouritesRepository()
        let sut = CharacterDetailViewModel(
            character: character,
            fetchDetail: FetchCharacterDetailUseCaseImpl(characters: charactersRepo, episodes: episodesRepo),
            toggleFavourite: ToggleFavouriteUseCaseImpl(repository: favouritesRepo),
            favouritesRepo: favouritesRepo
        )

        sut.onAppear()
        await waitFor { if case .error = sut.state { return true } else { return false } }

        if case .error(let message) = sut.state {
            XCTAssertEqual(message, DomainError.offline.userMessage)
        } else {
            XCTFail("Expected error state")
        }
    }

    func test_toggleFavourite_reflectsInIsFavouriteFlag() async {
        let character = CharacterFixtures.rick()
        let charactersRepo = MockCharacterRepository(mode: .success(pages: [:]))
        let episodesRepo = MockEpisodeRepository(episodes: [])
        let favouritesRepo = MockFavouritesRepository()
        let sut = CharacterDetailViewModel(
            character: character,
            fetchDetail: FetchCharacterDetailUseCaseImpl(characters: charactersRepo, episodes: episodesRepo),
            toggleFavourite: ToggleFavouriteUseCaseImpl(repository: favouritesRepo),
            favouritesRepo: favouritesRepo
        )

        sut.onAppear()
        await waitFor { sut.state == .loaded }
        XCTAssertFalse(sut.isFavourite)

        await sut.toggleFavourite()
        await waitFor { sut.isFavourite }
        XCTAssertTrue(sut.isFavourite)

        await sut.toggleFavourite()
        await waitFor { !sut.isFavourite }
        XCTAssertFalse(sut.isFavourite)
    }

    func test_cancel_releasesFavouriteSubscription() async {
        let character = CharacterFixtures.rick()
        let charactersRepo = MockCharacterRepository(mode: .success(pages: [:]))
        let episodesRepo = MockEpisodeRepository(episodes: [])
        let favouritesRepo = MockFavouritesRepository()
        let sut = CharacterDetailViewModel(
            character: character,
            fetchDetail: FetchCharacterDetailUseCaseImpl(characters: charactersRepo, episodes: episodesRepo),
            toggleFavourite: ToggleFavouriteUseCaseImpl(repository: favouritesRepo),
            favouritesRepo: favouritesRepo
        )

        sut.onAppear()
        await waitFor { sut.state == .loaded }
        sut.cancel()

        // After cancel, further updates from the repo must not flip the flag.
        await favouritesRepo.toggleFavourite(id: character.id)
        try? await Task.sleep(nanoseconds: 50_000_000)
        XCTAssertFalse(sut.isFavourite, "Cancelled view model must not observe further favourite updates")
    }
}

private actor ThrowingEpisodeRepository: EpisodeRepository {
    let error: DomainError
    init(error: DomainError) { self.error = error }
    func fetchEpisodes(urls: [URL]) async throws -> [Episode] { throw error }
}
