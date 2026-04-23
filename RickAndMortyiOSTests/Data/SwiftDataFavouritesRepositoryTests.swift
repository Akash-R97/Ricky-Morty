import XCTest
import SwiftData
@testable import RickAndMortyiOS

final class SwiftDataFavouritesRepositoryTests: XCTestCase {

    private func makeSUT() throws -> SwiftDataFavouritesRepository {
        let container = try SwiftDataFavouritesRepository.makeInMemoryContainer()
        return SwiftDataFavouritesRepository(container: container)
    }

    func test_initialState_isEmpty() async throws {
        let sut = try makeSUT()
        let ids = await sut.currentFavouriteIDs()
        XCTAssertTrue(ids.isEmpty)
    }

    func test_toggleFavourite_addsAndRemoves() async throws {
        let sut = try makeSUT()

        await sut.toggleFavourite(id: 42)
        var ids = await sut.currentFavouriteIDs()
        XCTAssertEqual(ids, [42])
        let isFav = await sut.isFavourite(id: 42)
        XCTAssertTrue(isFav)

        await sut.toggleFavourite(id: 42)
        ids = await sut.currentFavouriteIDs()
        XCTAssertTrue(ids.isEmpty)
    }

    func test_favouriteIDsStream_yieldsCurrentSnapshotImmediately() async throws {
        let sut = try makeSUT()
        await sut.toggleFavourite(id: 7)

        let stream = await sut.favouriteIDs()
        var iterator = stream.makeAsyncIterator()
        let first = await iterator.next()
        XCTAssertEqual(first, [7])
    }

    func test_favouriteIDsStream_broadcastsChanges() async throws {
        let sut = try makeSUT()
        let stream = await sut.favouriteIDs()

        let collected = Task<[Set<Int>], Never> {
            var result: [Set<Int>] = []
            for await ids in stream {
                result.append(ids)
                if result.count >= 3 { break }
            }
            return result
        }

        // Give the subscription a moment to register before mutating.
        try? await Task.sleep(nanoseconds: 20_000_000)
        await sut.toggleFavourite(id: 1)
        await sut.toggleFavourite(id: 2)

        let snapshots = await collected.value
        XCTAssertEqual(snapshots.first, [])
        XCTAssertTrue(snapshots.contains([1]))
        XCTAssertTrue(snapshots.contains([1, 2]))
    }

    func test_persistence_acrossInstances() async throws {
        let container = try SwiftDataFavouritesRepository.makeInMemoryContainer()
        let first = SwiftDataFavouritesRepository(container: container)
        await first.toggleFavourite(id: 99)

        // A new repository over the same container must hydrate cachedIDs synchronously.
        let second = SwiftDataFavouritesRepository(container: container)
        let ids = await second.currentFavouriteIDs()
        XCTAssertEqual(ids, [99], "New instance must hydrate from persisted store immediately, no race window")
    }
}
