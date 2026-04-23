import SwiftUI

struct CharacterDetailView: View {
    @Bindable var viewModel: CharacterDetailViewModel
    let imageLoader: ImageLoading

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.l) {
                hero
                attributes
                episodesSection
            }
            .padding(.horizontal, Theme.Spacing.l)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .navigationTitle(viewModel.character.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task { await viewModel.toggleFavourite() }
                } label: {
                    Image(systemName: viewModel.isFavourite ? "heart.fill" : "heart")
                        .foregroundStyle(viewModel.isFavourite ? .pink : .accentColor)
                }
                .accessibilityLabel(viewModel.isFavourite ? "Remove from favourites" : "Add to favourites")
            }
        }
        .task { viewModel.onAppear() }
        .onDisappear { viewModel.cancel() }
    }

    private var hero: some View {
        VStack(spacing: Theme.Spacing.m) {
            RemoteImageView(
                url: viewModel.character.imageURL,
                loader: imageLoader,
                cornerRadius: Theme.Radius.l
            )
            .frame(width: Theme.Avatar.detailSize, height: Theme.Avatar.detailSize)
            .frame(maxWidth: .infinity)

            Text(viewModel.character.name)
                .font(.title2.bold())
                .multilineTextAlignment(.center)

            StatusBadgeView(status: viewModel.character.status)
        }
        .padding(.top, Theme.Spacing.l)
        .frame(maxWidth: .infinity)
    }

    private var attributes: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            sectionTitle("About")
            attributeRow(label: "Species", value: viewModel.character.species)
            if !viewModel.character.type.isEmpty {
                attributeRow(label: "Type", value: viewModel.character.type)
            }
            attributeRow(label: "Gender", value: viewModel.character.gender.rawValue.capitalized)
            attributeRow(label: "Origin", value: viewModel.character.origin.name)
            attributeRow(label: "Last known location", value: viewModel.character.location.name)
        }
        .padding(Theme.Spacing.l)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.m))
    }

    @ViewBuilder
    private var episodesSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            sectionTitle("Episodes")
            switch viewModel.state {
            case .loading:
                VStack(spacing: Theme.Spacing.s) {
                    ForEach(0..<4, id: \.self) { _ in
                        SkeletonView().frame(height: 56)
                    }
                }
            case .loaded:
                if viewModel.episodes.isEmpty {
                    Text("No episodes available.")
                        .foregroundStyle(.secondary)
                } else {
                    VStack(spacing: Theme.Spacing.s) {
                        ForEach(viewModel.episodes) { episode in
                            episodeRow(episode)
                        }
                    }
                }
            case .error(let message):
                ErrorStateView(message: message) {
                    Task { await viewModel.load() }
                }
            }
        }
    }

    private func episodeRow(_ episode: Episode) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(episode.name)
                    .font(.subheadline.weight(.semibold))
                Text("\(episode.code) • \(episode.airDate)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(Theme.Spacing.m)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.s))
    }

    private func attributeRow(label: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 140, alignment: .leading)
            Text(value.isEmpty ? "—" : value)
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.headline)
    }
}
