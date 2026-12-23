import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            tab("Movies", "popcorn.fill") { HomeView() }
            tab("Search", "magnifyingglass") { SearchView() }
            tab("Movie night", "ticket.fill") { MovieNightView() }
            tab("Favorites", "heart.fill") { FavoritesView() }
        }
    }

    private func tab<Content: View>(_ title: String, _ symbol: String, @ViewBuilder content: () -> Content) -> some View {
        NavigationStack {
            content()
                .background(Theme.background.ignoresSafeArea())
                .navigationDestination(for: Movie.self) { MovieDetailView(movie: $0) }
        }
        .tabItem { Label(title, systemImage: symbol) }
    }
}
