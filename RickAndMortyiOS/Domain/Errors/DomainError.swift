import Foundation

public enum DomainError: Error, Equatable, Sendable {
    case notFound
    case offline
    case timedOut
    case server(statusCode: Int)
    case decoding
    case cancelled
    case unknown

    public var userMessage: String {
        switch self {
        case .notFound: return "We couldn't find what you were looking for."
        case .offline: return "You appear to be offline. Showing cached results when available."
        case .timedOut: return "The request took too long. Please try again."
        case .server(let code): return "The server hit a snag (code \(code)). Please try again."
        case .decoding: return "We received an unexpected response from the server."
        case .cancelled: return "Request cancelled."
        case .unknown: return "Something went wrong. Please try again."
        }
    }
}
