import Foundation

public actor EpisodeRepositoryImpl: EpisodeRepository {
    private let network: NetworkService
    private var memo: [Int: Episode] = [:]

    public init(network: NetworkService) {
        self.network = network
    }

    public func fetchEpisodes(urls: [URL]) async throws -> [Episode] {
        let ids = urls.compactMap { Self.episodeID(from: $0) }
        guard !ids.isEmpty else { return [] }

        let missing = ids.filter { memo[$0] == nil }
        if !missing.isEmpty {
            let fetched = try await fetchByIDs(missing)
            for episode in fetched { memo[episode.id] = episode }
        }
        return ids.compactMap { memo[$0] } // preserve input order
    }

    private func fetchByIDs(_ ids: [Int]) async throws -> [Episode] {
        // /episode/1 -> object, /episode/1,2 -> array. Decode each shape.
        if ids.count == 1 {
            let dto: EpisodeDTO = try await network.request(.episodes(ids: ids), as: EpisodeDTO.self)
            return [EpisodeMapper.map(dto)]
        }
        let dtos: [EpisodeDTO] = try await network.request(.episodes(ids: ids), as: [EpisodeDTO].self)
        return dtos.map(EpisodeMapper.map)
    }

    static func episodeID(from url: URL) -> Int? {
        Int(url.lastPathComponent)
    }
}
