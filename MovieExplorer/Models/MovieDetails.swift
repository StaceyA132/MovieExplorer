import Foundation

struct MovieDetails: Decodable {
    let tagline: String?
    let runtime: Int?
    let genres: [Genre]?
    let credits: Credits?
    let videos: Videos?
    let recommendations: MoviePage?
    let providers: Providers?

    enum CodingKeys: String, CodingKey {
        case tagline, runtime, genres, credits, videos, recommendations
        case providers = "watch/providers"
    }

    struct Credits: Decodable {
        let cast: [CastMember]
        let crew: [CrewMember]
    }

    struct CastMember: Decodable {
        let name: String
        let character: String?
        let profilePath: String?

        enum CodingKeys: String, CodingKey {
            case name, character
            case profilePath = "profile_path"
        }
    }

    struct CrewMember: Decodable {
        let name: String
        let job: String?
    }

    struct Videos: Decodable {
        let results: [Video]
    }

    struct Video: Decodable {
        let key: String
        let site: String
        let type: String
        let official: Bool?
    }

    struct Providers: Decodable {
        let results: [String: Region]
    }

    struct Region: Decodable {
        let flatrate: [Provider]?
    }

    struct Provider: Decodable {
        let name: String
        let logoPath: String?

        enum CodingKeys: String, CodingKey {
            case name = "provider_name"
            case logoPath = "logo_path"
        }
    }

    var runtimeText: String? {
        guard let runtime, runtime > 0 else { return nil }
        return runtime >= 60 ? "\(runtime / 60)h \(runtime % 60)m" : "\(runtime)m"
    }

    var director: String? {
        credits?.crew.first { $0.job == "Director" }?.name
    }

    /// The official trailer if there is one, otherwise any trailer.
    var trailerURL: URL? {
        let trailers = (videos?.results ?? []).filter { $0.site == "YouTube" && $0.type == "Trailer" }
        guard let trailer = trailers.first(where: { $0.official == true }) ?? trailers.first else { return nil }
        return URL(string: "https://www.youtube.com/watch?v=\(trailer.key)")
    }

    func streaming(in region: String) -> [Provider] {
        providers?.results[region]?.flatrate ?? []
    }
}
