import Foundation
import Observation

/// The movies saved on this phone, newest first.
@Observable
final class FavoritesStore {
    private(set) var movies: [Movie]

    private let defaults: UserDefaults
    private let key = "favoriteMovies"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let saved = defaults.data(forKey: key)
        movies = saved.flatMap { try? JSONDecoder().decode([Movie].self, from: $0) } ?? []
    }

    func contains(_ movie: Movie) -> Bool {
        movies.contains { $0.id == movie.id }
    }

    func toggle(_ movie: Movie) {
        if contains(movie) {
            movies.removeAll { $0.id == movie.id }
        } else {
            movies.insert(movie, at: 0)
        }
        if let data = try? JSONEncoder().encode(movies) {
            defaults.set(data, forKey: key)
        }
    }
}
