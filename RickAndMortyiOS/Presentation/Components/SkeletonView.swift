import SwiftUI

struct SkeletonView: View {
    var cornerRadius: CGFloat = Theme.Radius.s

    @State private var phase: CGFloat = -1

    var body: some View {
        GeometryReader { proxy in
            let baseColor = Color(.systemGray5)
            let highlight = Color(.systemGray3)
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(baseColor)
                .overlay(
                    LinearGradient(
                        colors: [
                            baseColor.opacity(0),
                            highlight.opacity(0.7),
                            baseColor.opacity(0)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: proxy.size.width * 0.6)
                    .offset(x: phase * proxy.size.width)
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                )
                .onAppear {
                    withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                        phase = 1.5
                    }
                }
        }
        .accessibilityHidden(true)
    }
}

struct CharacterRowSkeleton: View {
    var body: some View {
        HStack(spacing: Theme.Spacing.m) {
            SkeletonView(cornerRadius: Theme.Avatar.listSize / 2)
                .frame(width: Theme.Avatar.listSize, height: Theme.Avatar.listSize)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                SkeletonView().frame(height: 16).frame(maxWidth: .infinity, alignment: .leading)
                SkeletonView().frame(width: 120, height: 12)
                SkeletonView().frame(width: 80, height: 10)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
    }
}

#Preview {
    List {
        ForEach(0..<6, id: \.self) { _ in
            CharacterRowSkeleton()
        }
    }
}
