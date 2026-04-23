import Foundation

public struct Episode: Identifiable, Hashable, Sendable {
    public let id: Int
    public let name: String
    public let airDate: String
    public let code: String
    public let url: URL?

    public init(id: Int, name: String, airDate: String, code: String, url: URL?) {
        self.id = id
        self.name = name
        self.airDate = airDate
        self.code = code
        self.url = url
    }
}
