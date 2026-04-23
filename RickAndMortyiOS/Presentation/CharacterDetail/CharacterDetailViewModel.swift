import Foundation
import Observation

@MainActor
@Observable
public final class CharacterDetailViewModel {

    public enum LoadState: Equatable {
        case loading
        case loaded
        case error(String)
    }

    public let character: Character
    public private(set) var episodes: [Episode] = []
    public private(set) var state: LoadState = .loading
    public private(set) var isFavourite: Bool = false

    private let fetchDetail: FetchCharacterDetailUseCase
    private let toggleFavouriteUseCase: ToggleFavouriteUseCase
    private let favouritesRepo: FavouritesRepository
    private var favouritesTask: Task<Void, Never>?
    private var loadTask: Task<Void, Never>?

    public init(
        character: Character,
        fetchDetail: FetchCharacterDetailUseCase,
        toggleFavourite: ToggleFavouriteUseCase,
        favouritesRepo: FavouritesRepository
    ) {
        self.character = character
        self.fetchDetail = fetchDetail
        self.toggleFavouriteUseCase = toggleFavourite
        self.favouritesRepo = favouritesRepo
    }

    public func onAppear() {
        if favouritesTask == nil {
            favouritesTask = Task { [weak self] in
                guard let self else { return }
                let id = self.character.id
                for await ids in await self.favouritesRepo.favouriteIDs() {
                    if Task.isCancelled { return }
                    self.isFavourite = ids.contains(id)
                }
            }
        }
        if episodes.isEmpty, state == .loading {
            loadTask = Task { [weak self] in await self?.load() }
        }
    }

    // Call from .onDisappear -- otherwise the AsyncStream subscription held by
    // the favourites repo keeps the view model alive forever.
    public func cancel() {
        favouritesTask?.cancel(); favouritesTask = nil
        loadTask?.cancel(); loadTask = nil
    }

    public func load() async {
        state = .loading
        do {
            let detail = try await fetchDetail(character: character)
            try Task.checkCancellation()
            episodes = detail.episodes
            state = .loaded
        } catch is CancellationError {
            return
        } catch let error as DomainError {
            state = .error(error.userMessage)
        } catch {
            state = .error(DomainError.unknown.userMessage)
        }
    }

    public func toggleFavourite() async {
        await toggleFavouriteUseCase(id: character.id)
    }
}
