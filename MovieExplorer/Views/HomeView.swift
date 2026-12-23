import SwiftUI

struct HomeView: View {
    @State private var lists: [TMDB.List: [Movie]] = [:]
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            if let errorMessage, lists.isEmpty {
                LoadFailedView(message: errorMessage) { Task { await load() } }
                    .padding(.top, 120)
            } else if lists.isEmpty {
                ProgressView("Rolling film…").padding(.top, 240).frame(maxWidth: .infinity)
            } else {
                VStack(spacing: 28) {
                    if let trending = lists[.trending], !trending.isEmpty {
                        FeaturedCarousel(movies: Array(trending.prefix(6)))
                    }
                    ForEach(TMDB.List.allCases) { list in
                        if let movies = lists[list], !movies.isEmpty {
                            MovieRow(title: list.title, movies: movies)
                        }
                    }
                }
                .padding(.vertical)
            }
        }
        .navigationTitle("Movie Explorer")
        .refreshable { await load() }
        .task { if lists.isEmpty { await load() } }
    }

    /// Loads every row at once. One row failing doesn't take down the others.
    private func load() async {
        errorMessage = nil
        await withTaskGroup(of: (TMDB.List, Result<MoviePage, Error>).self) { group in
            for list in TMDB.List.allCases {
                group.addTask {
                    do { return (list, .success(try await TMDB.movies(list))) }
                    catch { return (list, .failure(error)) }
                }
            }
            for await (list, result) in group {
                switch result {
                case .success(let page): lists[list] = page.results
                case .failure(let error): if !error.isCancellation { errorMessage = error.localizedDescription }
                }
            }
        }
    }
}

private struct FeaturedCarousel: View {
    let movies: [Movie]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 14) {
                ForEach(movies) { movie in
                    NavigationLink(value: movie) { card(movie) }
                        .buttonStyle(.plain)
                        .containerRelativeFrame(.horizontal) { width, _ in min(width - 48, 520) }
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, 16, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
    }

    private func card(_ movie: Movie) -> some View {
        RemoteImage(url: movie.backdropURL)
            .aspectRatio(16 / 10, contentMode: .fit)
            .overlay {
                LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: .center, endPoint: .bottom)
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 6) {
                    RatingBadge(movie: movie)
                    Text(movie.title)
                        .font(Theme.title(.title2))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                .padding(16)
            }
            .clipShape(.rect(cornerRadius: 20))
            .overlay { RoundedRectangle(cornerRadius: 20).stroke(Theme.gold.opacity(0.6), lineWidth: 1.5) }
            .accessibilityElement(children: .combine)
    }
}
