import Foundation
@testable import RickAndMortyiOS

final class MockHTTPClient: HTTPClient, @unchecked Sendable {
    typealias Handler = @Sendable (URLRequest) throws -> (Data, HTTPURLResponse)

    private let lock = NSLock()
    private var _handler: Handler
    private(set) var requests: [URLRequest] = []

    init(handler: @escaping Handler) {
        self._handler = handler
    }

    func setHandler(_ handler: @escaping Handler) {
        lock.lock(); defer { lock.unlock() }
        _handler = handler
    }

    func send(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        lock.lock()
        requests.append(request)
        let h = _handler
        lock.unlock()
        return try h(request)
    }

    static func ok(_ data: Data, url: URL = URL(string: "https://rickandmortyapi.com")!) -> (Data, HTTPURLResponse) {
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
        return (data, response)
    }

    static func status(_ code: Int, url: URL = URL(string: "https://rickandmortyapi.com")!) -> (Data, HTTPURLResponse) {
        let response = HTTPURLResponse(url: url, statusCode: code, httpVersion: nil, headerFields: nil)!
        return (Data(), response)
    }
}
