import Foundation

public struct Page<Element: Sendable>: Sendable {
    public let items: [Element]
    public let pageNumber: Int
    public let totalPages: Int
    public let totalItems: Int

    public var hasNextPage: Bool { pageNumber < totalPages }
    public var nextPageNumber: Int? { hasNextPage ? pageNumber + 1 : nil }

    public init(items: [Element], pageNumber: Int, totalPages: Int, totalItems: Int) {
        self.items = items
        self.pageNumber = pageNumber
        self.totalPages = totalPages
        self.totalItems = totalItems
    }
}
