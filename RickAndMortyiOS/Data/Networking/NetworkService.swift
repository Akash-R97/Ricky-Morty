import Foundation

public protocol NetworkService: Sendable {
    func request<T: Decodable & Sendable>(_ endpoint: APIEndpoint, as type: T.Type) async throws -> T
}

public struct DefaultNetworkService: NetworkService {
    private let baseURL: URL
    private let httpClient: HTTPClient
    private let decoder: JSONDecoder

    public init(
        baseURL: URL = APIConfiguration.production.baseURL,
        httpClient: HTTPClient,
        decoder: JSONDecoder = DefaultNetworkService.makeDecoder()
    ) {
        self.baseURL = baseURL
        self.httpClient = httpClient
        self.decoder = decoder
    }

    public static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }

    public func request<T: Decodable & Sendable>(_ endpoint: APIEndpoint, as type: T.Type) async throws -> T {
        let request = try makeRequest(for: endpoint)
        do {
            let (data, response) = try await httpClient.send(request)
            try Self.validate(response: response)
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                AppLog.network.error("Decoding \(String(describing: T.self), privacy: .public) failed for \(endpoint.path, privacy: .public): \(error.localizedDescription, privacy: .public)")
                throw DomainError.decoding
            }
        } catch let error as DomainError {
            throw error
        } catch let urlError as URLError {
            let mapped = Self.map(urlError: urlError)
            AppLog.network.notice("URLError \(urlError.code.rawValue) on \(endpoint.path, privacy: .public) → \(String(describing: mapped), privacy: .public)")
            throw mapped
        } catch is CancellationError {
            throw DomainError.cancelled
        } catch {
            AppLog.network.error("Unknown error on \(endpoint.path, privacy: .public): \(error.localizedDescription, privacy: .public)")
            throw DomainError.unknown
        }
    }

    func makeRequest(for endpoint: APIEndpoint) throws -> URLRequest {
        var components = URLComponents()
        components.scheme = baseURL.scheme
        components.host = baseURL.host
        components.port = baseURL.port
        components.path = baseURL.path + endpoint.path
        if !endpoint.queryItems.isEmpty {
            components.queryItems = endpoint.queryItems
        }
        guard let url = components.url else { throw DomainError.unknown }
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }

    static func validate(response: HTTPURLResponse) throws {
        switch response.statusCode {
        case 200...299: return
        case 404: throw DomainError.notFound
        case 408: throw DomainError.timedOut
        default: throw DomainError.server(statusCode: response.statusCode)
        }
    }

    static func map(urlError: URLError) -> DomainError {
        switch urlError.code {
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
            return .offline
        case .timedOut:
            return .timedOut
        case .cancelled:
            return .cancelled
        default:
            return .unknown
        }
    }
}
