import XCTest
@testable import RickAndMortyiOS

final class FetchCharactersUseCaseTests: XCTestCase {

    func test_callAsFunction_forwardsToRepository() async throws {
        let expected = CharacterFixtures.page([CharacterFixtures.rick()], page: 1, totalPages: 3)
        let repo = MockCharacterRepository(mode: .success(pages: [1: expected]))
        let sut = FetchCharactersUseCaseImpl(repository: repo)

        let query = CharacterQuery(name: "rick", status: .alive)
        let page = try await sut(page: 1, query: query)

        let received = await repo.receivedPages
        let queries = await repo.receivedQueries
        XCTAssertEqual(received, [1])
        XCTAssertEqual(queries.count, 1)
        XCTAssertEqual(queries.first?.name, "rick")
        XCTAssertEqual(queries.first?.status, .alive)
        XCTAssertEqual(page.items, expected.items)
        XCTAssertEqual(page.totalPages, 3)
    }

    func test_callAsFunction_throwsOnInvalidPage() async {
        let repo = MockCharacterRepository(mode: .success(pages: [:]))
        let sut = FetchCharactersUseCaseImpl(repository: repo)
        do {
            _ = try await sut(page: 0, query: CharacterQuery())
            XCTFail("Expected error")
        } catch let error as DomainError {
            XCTAssertEqual(error, .unknown)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_callAsFunction_propagatesRepositoryError() async {
        let repo = MockCharacterRepository(mode: .failure(.offline))
        let sut = FetchCharactersUseCaseImpl(repository: repo)
        do {
            _ = try await sut(page: 1, query: CharacterQuery())
            XCTFail("Expected error")
        } catch let error as DomainError {
            XCTAssertEqual(error, .offline)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}
