import SwiftUI

@main
struct RickAndMortyApp: App {
    @State private var dependencies = AppDependencies()

    var body: some Scene {
        WindowGroup {
            CharacterListView(
                viewModel: dependencies.makeCharacterListViewModel(),
                imageLoader: dependencies.imageLoader,
                detailFactory: { character in
                    dependencies.makeCharacterDetailViewModel(for: character)
                }
            )
            .tint(Color(red: 0.16, green: 0.62, blue: 0.65))
        }
    }
}
