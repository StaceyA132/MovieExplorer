import Foundation

struct Movie: Codable, Identifiable, Hashable {
    let id: Int
    let title: String
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let voteAverage: Double?
    /// Kept as text: TMDB sends "" for movies with no date, which would break a `Date` field.
    let releaseDate: String?

    enum CodingKeys: String, CodingKey {
        case id, title, overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case voteAverage = "vote_average"
        case releaseDate = "release_date"
    }

    var year: String? {
        guard let releaseDate, releaseDate.count >= 4 else { return nil }
        return String(releaseDate.prefix(4))
    }

    /// Unrated movies come back as 0, which isn't a real score.
    var ratingText: String? {
        guard let voteAverage, voteAverage > 0 else { return nil }
        return String(format: "%.1f", voteAverage)
    }

    var posterURL: URL? { TMDB.imageURL(posterPath, width: 500) }
    var backdropURL: URL? { TMDB.imageURL(backdropPath, width: 1280) }
}

struct MoviePage: Decodable {
    let results: [Movie]
    let totalPages: Int

    enum CodingKeys: String, CodingKey {
        case results
        case totalPages = "total_pages"
    }

    /// Skips a movie that can't be read instead of losing the whole list.
    private struct Lenient: Decodable {
        let movie: Movie?
        init(from decoder: Decoder) throws { movie = try? Movie(from: decoder) }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        results = try container.decode([Lenient].self, forKey: .results).compactMap(\.movie)
        totalPages = try container.decodeIfPresent(Int.self, forKey: .totalPages) ?? 1
    }
}
