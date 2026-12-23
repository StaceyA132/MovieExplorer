import Foundation

/// Talks to The Movie Database (themoviedb.org).
enum TMDB {
    /// The key from the original CodePath lab. Get your own free key at
    /// https://www.themoviedb.org/settings/api and paste it here.
    private static let apiKey = "b1446bbf3b4c705c6d35e7c67f59c413"

    enum Failure: LocalizedError {
        case badStatus(Int)

        var errorDescription: String? {
            switch self {
            case .badStatus(401): "The movie service didn't accept the API key."
            case .badStatus(429): "Too many requests. Wait a moment and try again."
            case .badStatus: "The movie service is having trouble right now."
            }
        }
    }

    enum List: String, CaseIterable, Identifiable {
        case trending = "trending/movie/week"
        case nowPlaying = "movie/now_playing"
        case popular = "movie/popular"
        case topRated = "movie/top_rated"
        case upcoming = "movie/upcoming"

        var id: String { rawValue }

        var title: String {
            switch self {
            case .trending: "Trending this week"
            case .nowPlaying: "In theaters"
            case .popular: "Popular"
            case .topRated: "All-time greats"
            case .upcoming: "Coming soon"
            }
        }
    }

    static func movies(_ list: List, page: Int = 1) async throws -> MoviePage {
        try await get(list.rawValue, ["page": "\(page)"])
    }

    static func search(_ text: String, page: Int = 1) async throws -> MoviePage {
        try await get("search/movie", ["query": text, "page": "\(page)", "include_adult": "false"])
    }

    static func discover(_ filters: [String: String], page: Int = 1) async throws -> MoviePage {
        var query = filters
        query["page"] = "\(page)"
        query["include_adult"] = "false"
        query["sort_by"] = "popularity.desc"
        return try await get("discover/movie", query)
    }

    static func details(for id: Int) async throws -> MovieDetails {
        try await get("movie/\(id)", ["append_to_response": "credits,videos,recommendations,watch/providers"])
    }

    static func imageURL(_ path: String?, width: Int) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w\(width)\(path)")
    }

    private static func get<T: Decodable>(_ path: String, _ query: [String: String]) async throws -> T {
        var components = URLComponents(string: "https://api.themoviedb.org/3/\(path)")!
        components.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "language", value: "en-US"),
        ] + query.map { URLQueryItem(name: $0.key, value: $0.value) }

        let (data, response) = try await URLSession.shared.data(from: components.url!)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200...299).contains(status) else { throw Failure.badStatus(status) }
        return try JSONDecoder().decode(T.self, from: data)
    }
}

extension Error {
    /// True when a request stopped because the screen moved on, which isn't worth showing.
    var isCancellation: Bool {
        self is CancellationError || (self as? URLError)?.code == .cancelled
    }
}
