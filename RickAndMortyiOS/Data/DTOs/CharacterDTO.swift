import Foundation

struct CharacterDTO: Decodable, Sendable {
    struct LocationDTO: Decodable, Sendable {
        let name: String
        let url: String
    }

    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let origin: LocationDTO
    let location: LocationDTO
    let image: String
    let episode: [String]
    let url: String
    let created: String
}
