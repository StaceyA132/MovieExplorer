import SwiftUI

struct SearchView: View {
    @State private var text = ""
    @State private var genre: Genre?
    @State private var movies: [Movie] = []
    @State private var page = 1
    @State private var totalPages = 1
    @State private var isLoading = false
    @State private var isLoadingMore = false
    @State private var errorMessage: String?
    @State private var attempt = 0

    /// Everything that should start a fresh search when it changes.
    private struct Request: Hashable {
        let text: String
        let genre: Genre?
        let attempt: Int
    }

    private var request: Request {
        Request(text: text.trimmingCharacters(in: .whitespacesAndNewlines), genre: genre, attempt: attempt)
    }

    var body: some View {
        ScrollView {
            if request.text.isEmpty { genreChips }
            if let errorMessage {
                LoadFailedView(message: errorMessage) { attempt += 1 }.padding(.top, 60)
            } else if movies.isEmpty && isLoading {
                ProgressView().padding(.top, 120).frame(maxWidth: .infinity)
            } else if movies.isEmpty && !request.text.isEmpty {
                ContentUnavailableView.search(text: request.text).padding(.top, 60)
            } else {
                PosterGrid(movies: movies) { Task { await loadMore() } }
            }
        }
        .navigationTitle("Search")
        .searchable(text: $text, placement: .navigationBarDrawer(displayMode: .always), prompt: "Find a movie")
        .autocorrectionDisabled()
        .task(id: request) { await start(request) }
    }

    private var genreChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach(Genre.all) { option in
                    Chip(title: option.name, isOn: genre == option) {
                        genre = genre == option ? nil : option
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 4)
        }
    }

    private func start(_ request: Request) async {
        isLoading = true
        errorMessage = nil
        do {
            // Wait for a pause in typing before asking the service.
            if !request.text.isEmpty { try await Task.sleep(for: .milliseconds(350)) }
            let result = try await fetch(request, page: 1)
            try Task.checkCancellation()
            movies = result.results
            page = 1
            totalPages = result.totalPages
        } catch {
            // A newer search has already taken over the screen.
            if error.isCancellation || Task.isCancelled { return }
            movies = []
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func loadMore() async {
        guard !isLoadingMore, !isLoading, page < totalPages else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }
        let current = request
        guard let result = try? await fetch(current, page: page + 1), current == request, !isLoading else { return }
        // Popular lists shift between pages, so the same movie can come back twice.
        let known = Set(movies.map(\.id))
        movies += result.results.filter { !known.contains($0.id) }
        page += 1
    }

    private func fetch(_ request: Request, page: Int) async throws -> MoviePage {
        if !request.text.isEmpty { return try await TMDB.search(request.text, page: page) }
        if let genre = request.genre { return try await TMDB.discover(["with_genres": "\(genre.id)"], page: page) }
        return try await TMDB.movies(.popular, page: page)
    }
}
