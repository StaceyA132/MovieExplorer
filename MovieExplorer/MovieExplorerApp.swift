import SwiftUI

@main
struct MovieExplorerApp: App {
    @State private var favorites = FavoritesStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(favorites)
                .tint(Theme.accent)
        }
    }
}
