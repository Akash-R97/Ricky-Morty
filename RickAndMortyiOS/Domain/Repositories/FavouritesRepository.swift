import Foundation

public protocol FavouritesRepository: Sendable {
    // Pushes the current set whenever it changes. Views just `for await` it.
    func favouriteIDs() async -> AsyncStream<Set<Int>>

    func currentFavouriteIDs() async -> Set<Int>
    func isFavourite(id: Int) async -> Bool
    func toggleFavourite(id: Int) async
}
