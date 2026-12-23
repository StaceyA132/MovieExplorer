import Foundation

struct Genre: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String

    /// TMDB's genre ids, with the ones people pick most often first.
    static let all: [Genre] = [
        Genre(id: 28, name: "Action"), Genre(id: 35, name: "Comedy"),
        Genre(id: 27, name: "Horror"), Genre(id: 10749, name: "Romance"),
        Genre(id: 878, name: "Sci-Fi"), Genre(id: 16, name: "Animation"),
        Genre(id: 53, name: "Thriller"), Genre(id: 18, name: "Drama"),
        Genre(id: 14, name: "Fantasy"), Genre(id: 12, name: "Adventure"),
        Genre(id: 9648, name: "Mystery"), Genre(id: 80, name: "Crime"),
        Genre(id: 10751, name: "Family"), Genre(id: 99, name: "Documentary"),
    ]
}
