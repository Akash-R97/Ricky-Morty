import SwiftUI
import UIKit

struct RemoteImageView: View {
    let url: URL?
    let loader: ImageLoading
    var cornerRadius: CGFloat = Theme.Radius.s

    @State private var image: UIImage?
    @State private var isLoading = false
    @State private var failed = false

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else if failed {
                Image(systemName: "person.crop.circle.badge.exclamationmark")
                    .resizable()
                    .scaledToFit()
                    .padding(8)
                    .foregroundStyle(.secondary)
                    .background(Color(.systemGray6))
            } else {
                SkeletonView(cornerRadius: cornerRadius)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .task(id: url) {
            await load()
        }
    }

    private func load() async {
        guard let url else { failed = true; return }
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let result = try await loader.image(for: url)
            if !Task.isCancelled {
                image = result
                failed = false
            }
        } catch {
            if !Task.isCancelled { failed = true }
        }
    }
}
