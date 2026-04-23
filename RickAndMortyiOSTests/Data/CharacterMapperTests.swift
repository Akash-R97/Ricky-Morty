import XCTest
@testable import RickAndMortyiOS

final class CharacterMapperTests: XCTestCase {

    func test_mapPage_decodesAndMapsCharacters() throws {
        let data = try FixtureLoader.data(named: "characters_page_1")
        let dto = try DefaultNetworkService.makeDecoder()
            .decode(PagedResponseDTO<CharacterDTO>.self, from: data)

        let page = CharacterMapper.mapPage(dto, page: 1)

        XCTAssertEqual(page.pageNumber, 1)
        XCTAssertEqual(page.totalPages, 42)
        XCTAssertEqual(page.totalItems, 826)
        XCTAssertEqual(page.items.count, 2)

        let rick = try XCTUnwrap(page.items.first)
        XCTAssertEqual(rick.id, 1)
        XCTAssertEqual(rick.name, "Rick Sanchez")
        XCTAssertEqual(rick.status, .alive)
        XCTAssertEqual(rick.gender, .male)
        XCTAssertEqual(rick.imageURL?.absoluteString, "https://rickandmortyapi.com/api/character/avatar/1.jpeg")
        XCTAssertEqual(rick.episodeURLs.count, 2)
    }

    func test_characterStatus_unknownAPIValueDefaultsToUnknown() {
        XCTAssertEqual(CharacterStatus(rawAPIValue: "Alive"), .alive)
        XCTAssertEqual(CharacterStatus(rawAPIValue: "DEAD"), .dead)
        XCTAssertEqual(CharacterStatus(rawAPIValue: "wibble"), .unknown)
    }
}
