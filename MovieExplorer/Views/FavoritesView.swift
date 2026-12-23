import SwiftUI

struct FavoritesView: View {
    @Environment(FavoritesStore.self) private var favorites

    var body: some View {
        ScrollView {
            if favorites.movies.isEmpty {
                ContentUnavailableView(
                    "No favorites yet",
                    systemImage: "heart",
                    description: Text("Tap the heart on a movie to save it here.")
                )
                .padding(.top, 120)
            } else {
                LazyVStack(spacing: 14) {
                    ForEach(favorites.movies) { movie in
                        ticket(movie)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Favorites")
    }

    private func ticket(_ movie: Movie) -> some View {
        HStack(spacing: 0) {
            NavigationLink(value: movie) {
                HStack(spacing: 14) {
                    RemoteImage(url: movie.posterURL)
                        .frame(width: 74, height: 111)
                        .clipShape(.rect(cornerRadius: 8))
                    VStack(alignment: .leading, spacing: 6) {
                        Text(movie.title)
                            .font(Theme.title(.headline))
                            .foregroundStyle(Theme.ink)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                        if let year = movie.year {
                            Text(year).font(.subheadline).foregroundStyle(Theme.muted)
                        }
                        RatingBadge(movie: movie)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            FavoriteButton(movie: movie)
                .font(.title2)
                .frame(width: 52, height: 90)
        }
        .padding(.leading, 20)
        .padding(.trailing, 10)
        .padding(.vertical, 12)
        .background(Theme.card, in: TicketShape())
        .overlay { TicketShape().stroke(Theme.accent.opacity(0.3)) }
    }
}
