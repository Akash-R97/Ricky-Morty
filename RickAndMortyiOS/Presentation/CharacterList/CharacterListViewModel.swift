import Foundation
import Observation

@MainActor
@Observable
public final class CharacterListViewModel {

    public enum LoadState: Equatable {
        case idle
        case loading
        case loaded
        case loadingMore
        case empty
        case error(String)
    }

    // MARK: - Public state (driven by the View)
    public private(set) var characters: [Character] = []
    public private(set) var state: LoadState = .idle
    public private(set) var favouriteIDs: Set<Int> = []

    public var searchText: String = "" {
        didSet { scheduleSearch() }
    }

    public var statusFilter: CharacterStatus? {
        didSet {
            guard oldValue != statusFilter else { return }
            Task { await reload() }
        }
    }

    // MARK: - Dependencies
    private let fetchCharactersUseCase: FetchCharactersUseCase
    private let toggleFavouriteUseCase: ToggleFavouriteUseCase
    private let favouritesRepo: FavouritesRepository
    private let searchDebounce: Duration

    // MARK: - Pagination state
    private var currentPage = 0
    private var totalPages = 1
    private var isLoadingPage = false
    private var loadTask: Task<Void, Never>?
    private var searchTask: Task<Void, Never>?
    private var favouritesTask: Task<Void, Never>?

    public init(
        fetchCharacters: FetchCharactersUseCase,
        toggleFavourite: ToggleFavouriteUseCase,
        favouritesRepo: FavouritesRepository,
        searchDebounce: Duration = .milliseconds(350)
    ) {
        self.fetchCharactersUseCase = fetchCharacters
        self.toggleFavouriteUseCase = toggleFavourite
        self.favouritesRepo = favouritesRepo
        self.searchDebounce = searchDebounce
    }

    // MARK: - Lifecycle

    public func onAppear() {
        if favouritesTask == nil {
            favouritesTask = Task { [weak self] in
                guard let self else { return }
                for await ids in await self.favouritesRepo.favouriteIDs() {
                    if Task.isCancelled { return }
                    self.favouriteIDs = ids
                }
            }
        }
        if characters.isEmpty, state == .idle {
            Task { await loadFirstPage() }
        }
    }

    // Cancel observation + in-flight load. Safe to call multiple times.
    public func cancel() {
        favouritesTask?.cancel(); favouritesTask = nil
        loadTask?.cancel(); loadTask = nil
        searchTask?.cancel(); searchTask = nil
    }

    // MARK: - Public intents

    public func refresh() async {
        await reload()
    }

    public func loadNextPageIfNeeded(currentItem: Character) async {
        guard !isLoadingPage else { return }
        guard currentPage < totalPages else { return }
        let triggerIndex = max(0, characters.count - 5) // last 5 rows
        guard let index = characters.firstIndex(of: currentItem), index >= triggerIndex else { return }
        await loadNextPage()
    }

    public func toggleFavourite(_ character: Character) async {
        await toggleFavouriteUseCase(id: character.id)
    }

    public func isFavourite(_ character: Character) -> Bool {
        favouriteIDs.contains(character.id)
    }

    // MARK: - Internals

    private func scheduleSearch() {
        searchTask?.cancel()
        let debounce = searchDebounce
        searchTask = Task { [weak self] in
            try? await Task.sleep(for: debounce)
            guard !Task.isCancelled, let self else { return }
            await self.reload()
        }
    }

    private func reload() async {
        loadTask?.cancel()
        currentPage = 0
        totalPages = 1
        characters = []
        isLoadingPage = false
        state = .loading
        await loadNextPage()
    }

    private func loadFirstPage() async {
        state = .loading
        await loadNextPage()
    }

    private func loadNextPage() async {
        guard !isLoadingPage else { return }
        let nextPage = currentPage + 1
        guard nextPage <= totalPages else { return }

        isLoadingPage = true
        defer { isLoadingPage = false }

        if !characters.isEmpty {
            state = .loadingMore
        }

        let query = CharacterQuery(name: searchText, status: statusFilter)
        let useCase = fetchCharactersUseCase
        let task = Task {
            try await useCase(page: nextPage, query: query)
        }
        loadTask = Task { [weak self] in
            await self?.handle(task: task, page: nextPage)
        }
        await loadTask?.value
    }

    private func handle(task: Task<Page<Character>, Error>, page: Int) async {
        do {
            let result = try await task.value
            try Task.checkCancellation()
            currentPage = page
            totalPages = result.totalPages
            characters.append(contentsOf: result.items)
            state = characters.isEmpty ? .empty : .loaded
        } catch is CancellationError {
            return
        } catch let error as DomainError where error == .notFound {
            // 404 on a name-search means "no matches", not an actual error.
            characters = []
            state = .empty
        } catch let error as DomainError {
            state = .error(error.userMessage)
        } catch {
            state = .error(DomainError.unknown.userMessage)
        }
    }
}
