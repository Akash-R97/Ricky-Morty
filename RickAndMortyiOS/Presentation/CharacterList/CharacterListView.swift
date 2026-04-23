import SwiftUI

struct CharacterListView: View {
    @Bindable var viewModel: CharacterListViewModel
    let imageLoader: ImageLoading
    let detailFactory: (Character) -> CharacterDetailViewModel

    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            content
                .navigationTitle("Rick & Morty")
                .navigationBarTitleDisplayMode(.large)
                .searchable(text: $viewModel.searchText, prompt: "Search characters")
                .safeAreaInset(edge: .top, spacing: 0) {
                    StatusFilterChips(selection: $viewModel.statusFilter)
                        .background(.bar)
                }
                .task { viewModel.onAppear() }
                .refreshable { await viewModel.refresh() }
                .navigationDestination(for: Character.self) { character in
                    CharacterDetailView(
                        viewModel: detailFactory(character),
                        imageLoader: imageLoader
                    )
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.characters.isEmpty {
            switch viewModel.state {
            case .idle, .loading, .loadingMore, .loaded:
                skeletonList
            case .empty:
                EmptyStateView(
                    title: "No characters",
                    message: "Try a different name or status filter."
                )
            case .error(let message):
                ErrorStateView(message: message) {
                    Task { await viewModel.refresh() }
                }
            }
        } else {
            list
        }
    }

    private var skeletonList: some View {
        List(0..<8, id: \.self) { _ in
            CharacterRowSkeleton()
                .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
    }

    private var list: some View {
        List {
            ForEach(viewModel.characters) { character in
                CharacterRowView(
                    character: character,
                    isFavourite: viewModel.isFavourite(character),
                    imageLoader: imageLoader,
                    onToggleFavourite: {
                        Task { await viewModel.toggleFavourite(character) }
                    },
                    onTap: { path.append(character) }
                )
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .task {
                    await viewModel.loadNextPageIfNeeded(currentItem: character)
                }
            }

            if case .loadingMore = viewModel.state {
                HStack {
                    Spacer()
                    ProgressView()
                        .padding(Theme.Spacing.m)
                    Spacer()
                }
                .listRowSeparator(.hidden)
            }

            if case .error(let message) = viewModel.state, !viewModel.characters.isEmpty {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
    }
}
