import Foundation
import SwiftData

@Model
final class FavouriteCharacterEntity {
    @Attribute(.unique) var characterID: Int
    var createdAt: Date

    init(characterID: Int, createdAt: Date = .now) {
        self.characterID = characterID
        self.createdAt = createdAt
    }
}

// ModelContainer is injected so tests can pass an in-memory one.
public actor SwiftDataFavouritesRepository: FavouritesRepository {
    private let container: ModelContainer
    private var continuations: [UUID: AsyncStream<Set<Int>>.Continuation] = [:]
    private var cachedIDs: Set<Int> = []

    public init(container: ModelContainer) {
        self.container = container
        // Hydrate synchronously: otherwise the first read returns an empty set
        // and the heart icons flicker on launch.
        let context = ModelContext(container)
        do {
            let rows = try context.fetch(FetchDescriptor<FavouriteCharacterEntity>())
            self.cachedIDs = Set(rows.map(\.characterID))
        } catch {
            self.cachedIDs = []
        }
    }

    public static func makeDefaultContainer() throws -> ModelContainer {
        let schema = Schema([FavouriteCharacterEntity.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        return try ModelContainer(for: schema, configurations: [config])
    }

    public static func makeInMemoryContainer() throws -> ModelContainer {
        let schema = Schema([FavouriteCharacterEntity.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [config])
    }

    public func favouriteIDs() -> AsyncStream<Set<Int>> {
        AsyncStream { continuation in
            let id = UUID()
            continuations[id] = continuation
            continuation.yield(cachedIDs)
            continuation.onTermination = { [weak self] _ in
                Task { await self?.removeContinuation(id) }
            }
        }
    }

    private func removeContinuation(_ id: UUID) {
        continuations[id] = nil
    }

    public func currentFavouriteIDs() async -> Set<Int> { cachedIDs }

    public func isFavourite(id: Int) async -> Bool {
        cachedIDs.contains(id)
    }

    public func toggleFavourite(id: Int) async {
        let context = ModelContext(container)
        do {
            // #Predicate emits a Swift-6 Sendable warning about non-Sendable
            // key paths. The set is small, so fetch all + filter in-memory.
            let all = try context.fetch(FetchDescriptor<FavouriteCharacterEntity>())
            if let existing = all.first(where: { $0.characterID == id }) {
                context.delete(existing)
                cachedIDs.remove(id)
            } else {
                context.insert(FavouriteCharacterEntity(characterID: id))
                cachedIDs.insert(id)
            }
            try context.save()
        } catch {
            AppLog.favourites.error("Failed to toggle favourite \(id): \(error.localizedDescription, privacy: .public)")
        }
        broadcast()
    }

    private func broadcast() {
        for continuation in continuations.values {
            continuation.yield(cachedIDs)
        }
    }
}
