import Foundation
import os

enum AppLog {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.example.RickAndMortyiOS"

    static let network    = Logger(subsystem: subsystem, category: "network")
    static let cache      = Logger(subsystem: subsystem, category: "cache")
    static let images     = Logger(subsystem: subsystem, category: "images")
    static let favourites = Logger(subsystem: subsystem, category: "favourites")
    static let app        = Logger(subsystem: subsystem, category: "app")
}
