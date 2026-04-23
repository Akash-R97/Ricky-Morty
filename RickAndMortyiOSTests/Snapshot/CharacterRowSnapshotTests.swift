import XCTest
import SwiftUI
@testable import RickAndMortyiOS

// Renders the real SwiftUI views through ImageRenderer and asserts they lay
// out without throwing. Uses Apple frameworks only -- no snapshot library, no
// reference PNGs to maintain.
@MainActor
final class CharacterRowSnapshotTests: XCTestCase {

    private struct StubImageLoader: ImageLoading {
        func image(for url: URL) async throws -> UIImage {
            UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { ctx in
                UIColor.systemTeal.setFill()
                ctx.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
            }
        }
    }

    func test_characterRow_renders() {
        let view = CharacterRowView(
            character: CharacterFixtures.rick(),
            isFavourite: true,
            imageLoader: StubImageLoader(),
            onToggleFavourite: {},
            onTap: {}
        )
        .padding()
        .frame(width: 375)
        .background(Color(.systemBackground))

        XCTAssertNotNil(render(view, size: CGSize(width: 375, height: 90)))
    }

    func test_statusBadge_rendersAllStates() {
        let view = VStack(alignment: .leading, spacing: 8) {
            StatusBadgeView(status: .alive)
            StatusBadgeView(status: .dead)
            StatusBadgeView(status: .unknown)
        }
        .padding()
        .frame(width: 200)

        XCTAssertNotNil(render(view, size: CGSize(width: 200, height: 120)))
    }

    private func render<V: View>(_ view: V, size: CGSize) -> UIImage? {
        let renderer = ImageRenderer(content: view.frame(width: size.width, height: size.height))
        renderer.scale = 2
        return renderer.uiImage
    }
}
