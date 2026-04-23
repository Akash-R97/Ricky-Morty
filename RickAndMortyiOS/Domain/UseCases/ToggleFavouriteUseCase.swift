import Foundation

public protocol ToggleFavouriteUseCase: Sendable {
    func callAsFunction(id: Int) async
}

public struct ToggleFavouriteUseCaseImpl: ToggleFavouriteUseCase {
    private let repository: FavouritesRepository

    public init(repository: FavouritesRepository) {
        self.repository = repository
    }

    public func callAsFunction(id: Int) async {
        await repository.toggleFavourite(id: id)
    }
}
