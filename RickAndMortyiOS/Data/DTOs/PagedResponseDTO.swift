import Foundation

struct PageInfoDTO: Decodable, Sendable {
    let count: Int
    let pages: Int
    let next: String?
    let prev: String?
}

struct PagedResponseDTO<Item: Decodable & Sendable>: Decodable, Sendable {
    let info: PageInfoDTO
    let results: [Item]
}
