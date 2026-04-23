import Foundation

public protocol EpisodeRepository: Sendable {
    // Character payloads carry episode URLs; implementations should batch via
    // /episode/[1,2,3] rather than firing N separate requests.
    func fetchEpisodes(urls: [URL]) async throws -> [Episode]
}
