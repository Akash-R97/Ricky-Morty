import XCTest
@testable import RickAndMortyiOS

final class EpisodeRepositoryImplTests: XCTestCase {

    func test_fetchEpisodes_returnsEmptyForNoURLs() async throws {
        let network = MockNetworkService(handler: { _ in fatalError("should not be called") })
        let sut = EpisodeRepositoryImpl(network: network)
        let result = try await sut.fetchEpisodes(urls: [])
        XCTAssertTrue(result.isEmpty)
    }

    func test_fetchEpisodes_singleURL_decodesObjectShape() async throws {
        // /episode/1 returns an object, not an array.
        let network = MockNetworkService { _ in episodeDTO(id: 1, name: "Pilot") }
        let sut = EpisodeRepositoryImpl(network: network)

        let result = try await sut.fetchEpisodes(urls: [URL(string: "https://example.com/api/episode/1")!])

        XCTAssertEqual(result.map(\.id), [1])
        XCTAssertEqual(result.first?.name, "Pilot")
    }

    func test_fetchEpisodes_multipleURLs_decodesArrayShape() async throws {
        let network = MockNetworkService { _ in
            [episodeDTO(id: 1, name: "Pilot"), episodeDTO(id: 2, name: "Lawnmower Dog")]
        }
        let sut = EpisodeRepositoryImpl(network: network)
        let urls = [URL(string: "https://example.com/api/episode/1")!,
                    URL(string: "https://example.com/api/episode/2")!]

        let result = try await sut.fetchEpisodes(urls: urls)
        XCTAssertEqual(result.map(\.id), [1, 2])
    }

    func test_fetchEpisodes_preservesInputOrder() async throws {
        let network = MockNetworkService { _ in
            [episodeDTO(id: 1), episodeDTO(id: 2), episodeDTO(id: 3)]
        }
        let sut = EpisodeRepositoryImpl(network: network)
        let urls = [URL(string: "https://example.com/api/episode/3")!,
                    URL(string: "https://example.com/api/episode/1")!,
                    URL(string: "https://example.com/api/episode/2")!]

        let result = try await sut.fetchEpisodes(urls: urls)
        XCTAssertEqual(result.map(\.id), [3, 1, 2], "Output order must match the input URL order, not the API response order")
    }

    func test_fetchEpisodes_memoizesAcrossCalls() async throws {
        let callCounter = CallCounter()
        let network = MockNetworkService { _ in
            await callCounter.increment()
            return [episodeDTO(id: 1), episodeDTO(id: 2)] as [EpisodeDTO]
        }
        let sut = EpisodeRepositoryImpl(network: network)
        let urls = [URL(string: "https://example.com/api/episode/1")!,
                    URL(string: "https://example.com/api/episode/2")!]

        _ = try await sut.fetchEpisodes(urls: urls)
        _ = try await sut.fetchEpisodes(urls: urls)

        let count = await callCounter.value
        XCTAssertEqual(count, 1, "Already-fetched episodes must be served from the in-memory memo")
    }

    func test_episodeID_extractsTrailingInteger() {
        XCTAssertEqual(EpisodeRepositoryImpl.episodeID(from: URL(string: "https://example.com/api/episode/42")!), 42)
        XCTAssertNil(EpisodeRepositoryImpl.episodeID(from: URL(string: "https://example.com/api/episode/abc")!))
    }
}

// MARK: - Helpers

private func episodeDTO(id: Int, name: String = "Episode") -> EpisodeDTO {
    EpisodeDTO(
        id: id,
        name: name,
        airDate: "December 2, 2013",
        episode: "S01E\(String(format: "%02d", id))",
        characters: [],
        url: "https://example.com/api/episode/\(id)",
        created: ""
    )
}

private actor CallCounter {
    private(set) var value = 0
    func increment() { value += 1 }
}

private struct MockNetworkService: NetworkService {
    let handler: @Sendable (APIEndpoint) async -> Any

    func request<T: Decodable & Sendable>(_ endpoint: APIEndpoint, as type: T.Type) async throws -> T {
        let value = await handler(endpoint)
        guard let cast = value as? T else {
            throw DomainError.decoding
        }
        return cast
    }
}
