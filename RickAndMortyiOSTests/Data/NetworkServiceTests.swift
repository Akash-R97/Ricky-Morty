import XCTest
@testable import RickAndMortyiOS

final class NetworkServiceTests: XCTestCase {

    func test_request_decodesPagedResponse() async throws {
        let data = try FixtureLoader.data(named: "characters_page_1")
        let client = MockHTTPClient { _ in MockHTTPClient.ok(data) }
        let sut = DefaultNetworkService(httpClient: client)

        let dto: PagedResponseDTO<CharacterDTO> = try await sut.request(
            .characters(page: 1, query: CharacterQuery()),
            as: PagedResponseDTO<CharacterDTO>.self
        )

        XCTAssertEqual(dto.info.count, 826)
        XCTAssertEqual(dto.info.pages, 42)
        XCTAssertEqual(dto.results.count, 2)
        XCTAssertEqual(dto.results.first?.name, "Rick Sanchez")
    }

    func test_request_buildsCorrectURLWithQueryAndStatus() async throws {
        let data = try FixtureLoader.data(named: "characters_page_1")
        let client = MockHTTPClient { _ in MockHTTPClient.ok(data) }
        let sut = DefaultNetworkService(httpClient: client)

        _ = try await sut.request(
            .characters(page: 3, query: CharacterQuery(name: "rick", status: .alive)),
            as: PagedResponseDTO<CharacterDTO>.self
        )

        XCTAssertEqual(client.requests.count, 1)
        let url = try XCTUnwrap(client.requests.first?.url)
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        XCTAssertEqual(components?.path, "/api/character")
        let queryDict = Dictionary(uniqueKeysWithValues: (components?.queryItems ?? []).map { ($0.name, $0.value) })
        XCTAssertEqual(queryDict["page"], "3")
        XCTAssertEqual(queryDict["name"], "rick")
        XCTAssertEqual(queryDict["status"], "alive")
    }

    func test_request_mapsHTTP404ToNotFound() async {
        let client = MockHTTPClient { _ in MockHTTPClient.status(404) }
        let sut = DefaultNetworkService(httpClient: client)

        do {
            _ = try await sut.request(
                .characters(page: 1, query: CharacterQuery(name: "zzz")),
                as: PagedResponseDTO<CharacterDTO>.self
            )
            XCTFail("Expected DomainError.notFound")
        } catch let error as DomainError {
            XCTAssertEqual(error, .notFound)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_request_mapsHTTP500ToServerError() async {
        let client = MockHTTPClient { _ in MockHTTPClient.status(500) }
        let sut = DefaultNetworkService(httpClient: client)

        do {
            _ = try await sut.request(.character(id: 1), as: CharacterDTO.self)
            XCTFail("Expected DomainError.server")
        } catch let DomainError.server(code) {
            XCTAssertEqual(code, 500)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_request_mapsURLErrorOfflineToOffline() async {
        let client = MockHTTPClient { _ in throw URLError(.notConnectedToInternet) }
        let sut = DefaultNetworkService(httpClient: client)

        do {
            _ = try await sut.request(.character(id: 1), as: CharacterDTO.self)
            XCTFail("Expected DomainError.offline")
        } catch let error as DomainError {
            XCTAssertEqual(error, .offline)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_request_mapsCorruptJSONToDecoding() async {
        let bogus = Data("not json".utf8)
        let client = MockHTTPClient { _ in MockHTTPClient.ok(bogus) }
        let sut = DefaultNetworkService(httpClient: client)

        do {
            _ = try await sut.request(.character(id: 1), as: CharacterDTO.self)
            XCTFail("Expected DomainError.decoding")
        } catch let error as DomainError {
            XCTAssertEqual(error, .decoding)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}
