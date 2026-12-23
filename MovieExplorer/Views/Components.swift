import SwiftUI

struct PosterCard: View {
    let movie: Movie

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            RemoteImage(url: movie.posterURL)
                .aspectRatio(2 / 3, contentMode: .fit)
                .clipShape(.rect(cornerRadius: 12))
                .shadow(color: .black.opacity(0.2), radius: 5, y: 3)
            Text(movie.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .lineLimit(2, reservesSpace: true)
                .multilineTextAlignment(.leading)
            // Below the poster, so it never covers the title printed on it.
            RatingBadge(movie: movie)
        }
        .accessibilityElement(children: .combine)
    }
}

struct RatingBadge: View {
    let movie: Movie

    var body: some View {
        if let rating = movie.ratingText {
            Label(rating, systemImage: "star.fill")
                .labelStyle(.titleAndIcon)
                .font(.caption.bold())
                .foregroundStyle(Theme.gold)
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .background(.black.opacity(0.75), in: .capsule)
                .accessibilityLabel("Rated \(rating) out of 10")
        }
    }
}

struct FavoriteButton: View {
    @Environment(FavoritesStore.self) private var favorites
    let movie: Movie

    var body: some View {
        let isFavorite = favorites.contains(movie)
        Button {
            withAnimation(.bouncy) { favorites.toggle(movie) }
        } label: {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .symbolEffect(.bounce, value: isFavorite)
        }
        .sensoryFeedback(.impact, trigger: isFavorite)
        .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
    }
}

struct MovieRow: View {
    let title: String
    let movies: [Movie]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(Theme.title(.title2))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal)
                .accessibilityAddTraits(.isHeader)
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 14) {
                    ForEach(movies) { movie in
                        NavigationLink(value: movie) { PosterCard(movie: movie).frame(width: 130) }
                            .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 6)
            }
        }
    }
}

struct PosterGrid: View {
    let movies: [Movie]
    var onReachEnd: () -> Void = {}

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 105), spacing: 14, alignment: .top)], spacing: 18) {
            ForEach(movies) { movie in
                NavigationLink(value: movie) { PosterCard(movie: movie) }
                    .buttonStyle(.plain)
                    .onAppear { if movie.id == movies.last?.id { onReachEnd() } }
            }
        }
        .padding()
    }
}

struct Chip: View {
    let title: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                .background(isOn ? Theme.accent : Theme.card, in: .capsule)
                .overlay { Capsule().stroke(Theme.accent.opacity(0.35)) }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

struct LoadFailedView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("The projector jammed", systemImage: "film.stack")
        } description: {
            Text(message)
        } actions: {
            Button("Try again", action: retry)
                .buttonStyle(.borderedProminent)
                .foregroundStyle(Theme.onAccent)
        }
    }
}
