import Foundation
import SwiftData

// Composition root. App holds one of these and passes it to views; tests build
// their own with mocks. Only the two factories and `imageLoader` are public --
// the rest is wiring.
@MainActor
public final class AppDependencies {
    public let imageLoader: ImageLoading

    private let networkService: NetworkService
    private let pageCache: CharacterPageCache
    private let characterRepository: CharacterRepository
    private let episodeRepository: EpisodeRepository
    private let favouritesRepository: FavouritesRepository

    private let fetchCharacters: FetchCharactersUseCase
    private let fetchCharacterDetail: FetchCharacterDetailUseCase
    private let toggleFavourite: ToggleFavouriteUseCase

    public init(
        configuration: APIConfiguration = .production,
        httpClient: HTTPClient? = nil,
        favouritesContainer: ModelContainer? = nil
    ) {
        let session: URLSession = {
            let config = URLSessionConfiguration.default
            config.timeoutIntervalForRequest = configuration.requestTimeout
            config.timeoutIntervalForResource = configuration.resourceTimeout
            config.requestCachePolicy = .useProtocolCachePolicy
            config.urlCache = URLCache(
                memoryCapacity: 8 * 1024 * 1024,
                diskCapacity: 64 * 1024 * 1024
            )
            return URLSession(configuration: config)
        }()

        let resolvedHTTPClient = httpClient ?? session
        self.networkService = DefaultNetworkService(
            baseURL: configuration.baseURL,
            httpClient: resolvedHTTPClient
        )
        self.imageLoader = RemoteImageLoader(session: session)
        self.pageCache = FileCharacterPageCache()

        let charactersRepo = CharacterRepositoryImpl(network: networkService, cache: pageCache)
        let episodesRepo = EpisodeRepositoryImpl(network: networkService)
        self.characterRepository = charactersRepo
        self.episodeRepository = episodesRepo

        let container: ModelContainer = Self.resolveFavouritesContainer(favouritesContainer)
        self.favouritesRepository = SwiftDataFavouritesRepository(container: container)

        self.fetchCharacters = FetchCharactersUseCaseImpl(repository: charactersRepo)
        self.fetchCharacterDetail = FetchCharacterDetailUseCaseImpl(
            characters: charactersRepo,
            episodes: episodesRepo
        )
        self.toggleFavourite = ToggleFavouriteUseCaseImpl(repository: favouritesRepository)
    }

    public func makeCharacterListViewModel() -> CharacterListViewModel {
        CharacterListViewModel(
            fetchCharacters: fetchCharacters,
            toggleFavourite: toggleFavourite,
            favouritesRepo: favouritesRepository
        )
    }

    public func makeCharacterDetailViewModel(for character: Character) -> CharacterDetailViewModel {
        CharacterDetailViewModel(
            character: character,
            fetchDetail: fetchCharacterDetail,
            toggleFavourite: toggleFavourite,
            favouritesRepo: favouritesRepository
        )
    }

    // If the persistent store is unavailable (corrupted, sandboxed away, etc.)
    // fall back to in-memory so the app still runs; favourites just won't
    // survive a relaunch.
    private static func resolveFavouritesContainer(_ injected: ModelContainer?) -> ModelContainer {
        if let injected { return injected }
        if let persistent = try? SwiftDataFavouritesRepository.makeDefaultContainer() {
            return persistent
        }
        AppLog.favourites.error("Persistent favourites store unavailable; falling back to in-memory.")
        do {
            return try SwiftDataFavouritesRepository.makeInMemoryContainer()
        } catch {
            fatalError("SwiftData container could not be created: \(error)")
        }
    }
}
