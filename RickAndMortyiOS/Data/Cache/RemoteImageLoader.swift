import Foundation
import UIKit

public protocol ImageLoading: Sendable {
    func image(for url: URL) async throws -> UIImage
}

// In-memory NSCache + the URLSession's URLCache for disk. Coalesces concurrent
// requests for the same URL.
public actor RemoteImageLoader: ImageLoading {
    private let session: URLSession
    private let memory: NSCache<NSURL, UIImage>
    private var inflight: [URL: Task<UIImage, Error>] = [:]

    public init(session: URLSession = .shared, memoryLimitMB: Int = 32) {
        self.session = session
        let cache = NSCache<NSURL, UIImage>()
        cache.totalCostLimit = memoryLimitMB * 1024 * 1024
        self.memory = cache
    }

    public func image(for url: URL) async throws -> UIImage {
        if let cached = memory.object(forKey: url as NSURL) {
            return cached
        }
        if let existing = inflight[url] {
            return try await existing.value
        }
        let task = Task { [session, memory] in
            let (data, response) = try await session.data(from: url)
            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                throw DomainError.server(statusCode: http.statusCode)
            }
            guard let image = UIImage(data: data) else { throw DomainError.decoding }
            memory.setObject(image, forKey: url as NSURL, cost: data.count)
            return image
        }
        inflight[url] = task
        defer { inflight[url] = nil }
        do {
            return try await task.value
        } catch {
            AppLog.images.notice("Image load failed for \(url.absoluteString, privacy: .public): \(error.localizedDescription, privacy: .public)")
            throw error
        }
    }
}
