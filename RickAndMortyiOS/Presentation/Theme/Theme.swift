import SwiftUI

enum Theme {
    enum Spacing {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 24
    }

    enum Radius {
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 20
    }

    enum Avatar {
        static let listSize: CGFloat = 60
        static let detailSize: CGFloat = 200
    }
}

extension Color {
    static func statusColor(for status: CharacterStatus) -> Color {
        switch status {
        case .alive: return Color(red: 0.31, green: 0.78, blue: 0.47)
        case .dead: return Color(red: 0.91, green: 0.30, blue: 0.30)
        case .unknown: return Color.secondary
        }
    }
}
