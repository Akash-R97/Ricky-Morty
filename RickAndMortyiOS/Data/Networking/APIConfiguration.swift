import Foundation

public struct APIConfiguration: Sendable {
    public let baseURL: URL
    public let requestTimeout: TimeInterval
    public let resourceTimeout: TimeInterval

    public init(
        baseURL: URL,
        requestTimeout: TimeInterval = 20,
        resourceTimeout: TimeInterval = 60
    ) {
        self.baseURL = baseURL
        self.requestTimeout = requestTimeout
        self.resourceTimeout = resourceTimeout
    }

    public static let production = APIConfiguration(
        baseURL: URL(string: "https://rickandmortyapi.com/api")!
    )
}
