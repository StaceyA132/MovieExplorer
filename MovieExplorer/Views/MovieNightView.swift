import SwiftUI

/// Can't decide? Choose a genre and a length, and the reel picks a well-rated movie.
struct MovieNightView: View {
    private enum Length: String, CaseIterable, Identifiable {
        case any = "Any length"
        case short = "Under 1h 40m"
        case long = "Over 2h 15m"

        var id: String { rawValue }

        var filter: [String: String] {
            switch self {
            case .any: [:]
            case .short: ["with_runtime.gte": "60", "with_runtime.lte": "100"]
            case .long: ["with_runtime.gte": "135"]
            }
        }
    }

    @State private var genre: Genre?
    @State private var length = Length.any
    @State private var shown: Movie?
    @State private var isSpinning = false
    @State private var message: String?
    @State private var spin: Task<Void, Never>?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                reel
                Button(action: pick) {
                    Label(shown == nil ? "Pick a movie for me" : "Pick another", systemImage: "dice.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .foregroundStyle(Theme.onAccent)
                }
                .buttonStyle(.borderedProminent)
                .disabled(isSpinning)

                options("Genre") {
                    Chip(title: "Anything", isOn: genre == nil) { genre = nil }
                    ForEach(Genre.all) { option in
                        Chip(title: option.name, isOn: genre == option) { genre = option }
                    }
                }
                options("Length") {
                    ForEach(Length.allCases) { option in
                        Chip(title: option.rawValue, isOn: length == option) { length = option }
                    }
                }
            }
            .padding(.vertical)
            .padding(.horizontal)
        }
        .navigationTitle("Movie night")
        .sensoryFeedback(.success, trigger: isSpinning) { old, new in old && !new && shown != nil }
        .onDisappear {
            spin?.cancel()
            isSpinning = false
        }
    }

    @ViewBuilder private var reel: some View {
        if let shown {
            NavigationLink(value: shown) {
                VStack(spacing: 10) {
                    RemoteImage(url: shown.posterURL)
                        .aspectRatio(2 / 3, contentMode: .fit)
                        .frame(maxWidth: 230)
                        .clipShape(.rect(cornerRadius: 16))
                        .overlay { RoundedRectangle(cornerRadius: 16).stroke(Theme.gold, lineWidth: 3) }
                        .shadow(color: Theme.gold.opacity(isSpinning ? 0 : 0.5), radius: 18)
                    Text(shown.title)
                        .font(Theme.title(.title2))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                    Text(isSpinning ? "Picking…" : "Tonight's movie. Tap for details.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted)
                }
            }
            .buttonStyle(.plain)
            .disabled(isSpinning)
        } else {
            VStack(spacing: 12) {
                Image(systemName: "ticket.fill").font(.system(size: 54)).foregroundStyle(Theme.gold)
                Text(message ?? "Can't decide what to watch?")
                    .font(Theme.title(.title3))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, minHeight: 200)
            .padding()
            .background(Theme.velvet, in: TicketShape(notch: 16))
        }
    }

    private func options<Content: View>(_ title: String, @ViewBuilder chips: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(Theme.title(.title3)).foregroundStyle(Theme.ink)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack { chips() }.padding(.vertical, 2)
            }
            .scrollClipDisabled()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func pick() {
        isSpinning = true
        message = nil
        let previous = shown
        spin = Task {
            do {
                var filters = length.filter
                filters["vote_average.gte"] = "6.5"
                filters["vote_count.gte"] = "300"
                if let genre { filters["with_genres"] = "\(genre.id)" }

                let first = try await TMDB.discover(filters)
                let page = Int.random(in: 1...max(1, min(first.totalPages, 10)))
                let result = page == 1 ? first : try await TMDB.discover(filters, page: page)
                let choices = result.results.filter { $0.id != previous?.id }.shuffled()
                guard !choices.isEmpty else {
                    shown = nil
                    message = "No match for that. Try another genre or length."
                    isSpinning = false
                    return
                }
                // Flick through a few posters, slowing down, and stop on the last one.
                for (step, movie) in choices.prefix(8).enumerated() {
                    shown = movie
                    try await Task.sleep(for: .milliseconds(120 + step * 45))
                }
            } catch {
                if error.isCancellation || Task.isCancelled { return }
                shown = nil
                message = error.localizedDescription
            }
            isSpinning = false
        }
    }
}
