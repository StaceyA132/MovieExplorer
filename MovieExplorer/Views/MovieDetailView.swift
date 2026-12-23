import SwiftUI

struct MovieDetailView: View {
    let movie: Movie

    @State private var details: MovieDetails?
    @State private var errorMessage: String?

    private var region: String { Locale.current.region?.identifier ?? "US" }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                Group {
                    ticketStrip
                    actions
                    story
                }
                .padding(.horizontal)
                if let details {
                    streaming(details.streaming(in: region))
                    cast(details.credits?.cast ?? [])
                    if let similar = details.recommendations?.results, !similar.isEmpty {
                        MovieRow(title: "You might also like", movies: similar)
                    }
                } else if let errorMessage {
                    LoadFailedView(message: errorMessage) { Task { await load() } }
                } else {
                    ProgressView().frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 32)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                ShareLink(item: URL(string: "https://www.themoviedb.org/movie/\(movie.id)")!)
                FavoriteButton(movie: movie)
            }
        }
        .task { if details == nil { await load() } }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            RemoteImage(url: movie.backdropURL)
                .frame(height: 230)
                .overlay {
                    LinearGradient(colors: [.clear, Theme.background], startPoint: .center, endPoint: .bottom)
                }
            HStack(alignment: .bottom, spacing: 16) {
                RemoteImage(url: movie.posterURL)
                    .frame(width: 120, height: 180)
                    .clipShape(.rect(cornerRadius: 12))
                    .overlay { RoundedRectangle(cornerRadius: 12).stroke(Theme.gold, lineWidth: 2) }
                    .shadow(radius: 8, y: 4)
                VStack(alignment: .leading, spacing: 6) {
                    Text(movie.title)
                        .font(Theme.title(.title))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(4)
                        .minimumScaleFactor(0.7)
                    if let tagline = details?.tagline, !tagline.isEmpty {
                        Text(tagline).font(.subheadline.italic()).foregroundStyle(Theme.muted).lineLimit(3)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal)
            .padding(.top, -90)
        }
    }

    private var ticketStrip: some View {
        HStack {
            stat(movie.ratingText.map { "★ \($0)" } ?? "–", "Rating")
            stat(details?.runtimeText ?? "–", "Runtime")
            stat(movie.year ?? "–", "Year")
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 18)
        .background(Theme.velvet, in: TicketShape())
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.headline).foregroundStyle(Theme.gold)
            Text(label).font(.caption).foregroundStyle(.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var actions: some View {
        if let trailer = details?.trailerURL {
            Link(destination: trailer) {
                Label("Watch the trailer", systemImage: "play.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(Theme.onAccent)
                    .background(Theme.accent, in: .capsule)
            }
        }
    }

    private var story: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let genres = details?.genres, !genres.isEmpty {
                Text(genres.map(\.name).joined(separator: " · "))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.accent)
            }
            Text(movie.overview.flatMap { $0.isEmpty ? nil : $0 } ?? "No description yet.")
                .foregroundStyle(Theme.ink)
                .lineSpacing(3)
            if let director = details?.director {
                Text("Directed by \(director)").font(.subheadline).foregroundStyle(Theme.muted)
            }
        }
    }

    @ViewBuilder private func streaming(_ providers: [MovieDetails.Provider]) -> some View {
        if !providers.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("Where to stream").font(Theme.title(.title2)).foregroundStyle(Theme.ink)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 14) {
                        ForEach(providers, id: \.name) { provider in
                            VStack(spacing: 6) {
                                RemoteImage(url: TMDB.imageURL(provider.logoPath, width: 154), symbol: "tv")
                                    .frame(width: 54, height: 54)
                                    .clipShape(.rect(cornerRadius: 12))
                                Text(provider.name).font(.caption2).lineLimit(2).multilineTextAlignment(.center)
                            }
                            .frame(width: 72)
                            .foregroundStyle(Theme.ink)
                        }
                    }
                }
                Text("Streaming data from JustWatch").font(.caption2).foregroundStyle(Theme.muted)
            }
            .padding(.horizontal)
        }
    }

    @ViewBuilder private func cast(_ people: [MovieDetails.CastMember]) -> some View {
        if !people.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("Cast").font(Theme.title(.title2)).foregroundStyle(Theme.ink).padding(.horizontal)
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: 14) {
                        ForEach(Array(people.prefix(15).enumerated()), id: \.offset) { _, person in
                            VStack(spacing: 4) {
                                RemoteImage(url: TMDB.imageURL(person.profilePath, width: 185), symbol: "person.fill")
                                    .frame(width: 76, height: 76)
                                    .clipShape(.circle)
                                Text(person.name).font(.caption.weight(.semibold)).foregroundStyle(Theme.ink)
                                Text(person.character ?? "").font(.caption2).foregroundStyle(Theme.muted)
                            }
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .frame(width: 88)
                            .accessibilityElement(children: .combine)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }

    private func load() async {
        errorMessage = nil
        do {
            details = try await TMDB.details(for: movie.id)
        } catch {
            if !error.isCancellation { errorMessage = error.localizedDescription }
        }
    }
}
