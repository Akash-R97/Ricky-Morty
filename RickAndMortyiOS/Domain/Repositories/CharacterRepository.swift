import Foundation

public protocol CharacterRepository: Sendable {
    func fetchCharacters(page: Int, query: CharacterQuery) async throws -> Page<Character>
    func fetchCharacter(id: Int) async throws -> Character
}
