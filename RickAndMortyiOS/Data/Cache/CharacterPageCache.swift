import Foundation

// On-disk cache for the first page so the app stays usable offline.
public protocol CharacterPageCache: Sendable {
    func store(page: Page<Character>, query: CharacterQuery) async
    func load(query: CharacterQuery) async -> Page<Character>?
}

public actor FileCharacterPageCache: CharacterPageCache {
    private let directory: URL

    public init(directory: URL? = nil) {
        if let directory {
            self.directory = directory
        } else {
            let base = (try? FileManager.default.url(
                for: .cachesDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )) ?? URL(fileURLWithPath: NSTemporaryDirectory())
            self.directory = base.appendingPathComponent("CharacterCache", isDirectory: true)
        }
    }

    private func ensureDirectory() {
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    private func fileURL(for query: CharacterQuery) -> URL {
        let key = "\(query.name ?? "all")_\(query.status?.rawValue ?? "any").json"
        let safe = key.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? "default.json"
        return directory.appendingPathComponent(safe)
    }

    public func store(page: Page<Character>, query: CharacterQuery) async {
        ensureDirectory()
        let snapshot = CachedPage(page: page)
        do {
            let data = try JSONEncoder().encode(snapshot)
            try data.write(to: fileURL(for: query), options: [.atomic])
        } catch {
            AppLog.cache.error("Failed to write cache for \(query.name ?? "all", privacy: .public): \(error.localizedDescription, privacy: .public)")
        }
    }

    public func load(query: CharacterQuery) async -> Page<Character>? {
        let url = fileURL(for: query)
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        do {
            let data = try Data(contentsOf: url)
            let snapshot = try JSONDecoder().decode(CachedPage.self, from: data)
            return snapshot.toDomain()
        } catch {
            AppLog.cache.error("Failed to read cache for \(query.name ?? "all", privacy: .public): \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }
}

private struct CachedPage: Codable {
    struct CachedLocation: Codable {
        let name: String
        let url: String?
    }

    struct CachedCharacter: Codable {
        let id: Int
        let name: String
        let status: String
        let species: String
        let type: String
        let gender: String
        let origin: CachedLocation
        let location: CachedLocation
        let imageURL: String?
        let episodeURLs: [String]
    }

    let pageNumber: Int
    let totalPages: Int
    let totalItems: Int
    let items: [CachedCharacter]

    init(page: Page<Character>) {
        self.pageNumber = page.pageNumber
        self.totalPages = page.totalPages
        self.totalItems = page.totalItems
        self.items = page.items.map { c in
            CachedCharacter(
                id: c.id,
                name: c.name,
                status: c.status.rawValue,
                species: c.species,
                type: c.type,
                gender: c.gender.rawValue,
                origin: CachedLocation(name: c.origin.name, url: c.origin.url?.absoluteString),
                location: CachedLocation(name: c.location.name, url: c.location.url?.absoluteString),
                imageURL: c.imageURL?.absoluteString,
                episodeURLs: c.episodeURLs.map(\.absoluteString)
            )
        }
    }

    func toDomain() -> Page<Character> {
        Page(
            items: items.map { c in
                Character(
                    id: c.id,
                    name: c.name,
                    status: CharacterStatus(rawValue: c.status) ?? .unknown,
                    species: c.species,
                    type: c.type,
                    gender: CharacterGender(rawValue: c.gender) ?? .unknown,
                    origin: Location(name: c.origin.name, url: c.origin.url.flatMap(URL.init(string:))),
                    location: Location(name: c.location.name, url: c.location.url.flatMap(URL.init(string:))),
                    imageURL: c.imageURL.flatMap(URL.init(string:)),
                    episodeURLs: c.episodeURLs.compactMap(URL.init(string:))
                )
            },
            pageNumber: pageNumber,
            totalPages: totalPages,
            totalItems: totalItems
        )
    }
}
