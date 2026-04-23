import Foundation

public struct APIEndpoint: Sendable {
    public let path: String
    public let queryItems: [URLQueryItem]
    public let method: String

    public init(path: String, queryItems: [URLQueryItem] = [], method: String = "GET") {
        self.path = path
        self.queryItems = queryItems
        self.method = method
    }
}

public extension APIEndpoint {
    static func characters(page: Int, query: CharacterQuery) -> APIEndpoint {
        var items: [URLQueryItem] = [URLQueryItem(name: "page", value: String(page))]
        if let name = query.name { items.append(URLQueryItem(name: "name", value: name)) }
        if let status = query.status { items.append(URLQueryItem(name: "status", value: status.rawValue)) }
        return APIEndpoint(path: "/character", queryItems: items)
    }

    static func character(id: Int) -> APIEndpoint {
        APIEndpoint(path: "/character/\(id)")
    }

    static func episodes(ids: [Int]) -> APIEndpoint {
        precondition(!ids.isEmpty, "episodes(ids:) requires at least one id")
        // /episode/1 returns an object, /episode/1,2,3 returns an array.
        if ids.count == 1 {
            return APIEndpoint(path: "/episode/\(ids[0])")
        }
        let joined = ids.map(String.init).joined(separator: ",")
        return APIEndpoint(path: "/episode/\(joined)")
    }
}
