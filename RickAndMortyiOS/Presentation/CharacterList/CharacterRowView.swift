import SwiftUI

struct CharacterRowView: View {
    let character: Character
    let isFavourite: Bool
    let imageLoader: ImageLoading
    let onToggleFavourite: () -> Void
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.m) {
            RemoteImageView(
                url: character.imageURL,
                loader: imageLoader,
                cornerRadius: Theme.Avatar.listSize / 2
            )
            .frame(width: Theme.Avatar.listSize, height: Theme.Avatar.listSize)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(character.name)
                    .font(.headline)
                    .lineLimit(1)
                Text(character.species)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                StatusBadgeView(status: character.status)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            heartButton

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .padding(.leading, Theme.Spacing.xs)
        }
        .padding(.vertical, Theme.Spacing.xs)
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel("\(character.name), \(character.species), \(character.status.rawValue)")
        .accessibilityHint("Opens character details")
    }

    // 22x22 tap target inside the row's outer onTapGesture. Inner gesture
    // wins for taps on the heart, outer wins everywhere else.
    private var heartButton: some View {
        Image(systemName: isFavourite ? "heart.fill" : "heart")
            .font(.system(size: 18, weight: .regular))
            .foregroundStyle(isFavourite ? .pink : .secondary)
            .frame(width: 22, height: 22)
            .contentShape(Rectangle())
            .onTapGesture { onToggleFavourite() }
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel(isFavourite ? "Remove from favourites" : "Add to favourites")
    }
}
