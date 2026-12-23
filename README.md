# Movie Explorer 🎟️

An iPhone app for finding something to watch. Browse what's popular, search by title or genre, save favorites, or let **Movie night** pick for you.

It started as an unfinished UIKit class lab and was rebuilt in SwiftUI with a movie-theater look: velvet red, marquee gold and ticket shapes, in light and dark mode.

| Movies | Movie page | Movie night |
| --- | --- | --- |
| ![Movies tab](docs/screenshots/movies.png) | ![Movie page](docs/screenshots/detail.png) | ![Movie night](docs/screenshots/movie-night.png) |

| Search | Favorites | Dark mode |
| --- | --- | --- |
| ![Search](docs/screenshots/search.png) | ![Favorites](docs/screenshots/favorites.png) | ![Dark mode](docs/screenshots/dark.png) |

## What it does

- **Movies:** trending, in theaters, popular, all-time greats and coming soon.
- **Movie pages:** rating, runtime, story, director, cast, trailer link, where to stream in your region, and similar movies.
- **Search:** by title, or browse a genre. More results load as you scroll.
- **Movie night:** choose a genre and a length, and it spins through posters and lands on a well-rated movie.
- **Favorites:** saved on the phone, so they're still there after you close the app.
- **When something goes wrong:** a clear message and a "Try again" button instead of a blank screen.

## Run it

You need a Mac with Xcode 16 or later. The app runs on iOS 17 and up and uses no outside packages.

1. Clone the repo and open `MovieExplorer.xcodeproj`.
2. Pick an iPhone simulator and press Run.

The app comes with the class lab's shared TMDB key. To use your own, get a free one from [TMDB](https://www.themoviedb.org/settings/api) and replace `apiKey` in `MovieExplorer/Services/TMDB.swift`.

## How it's built

| Folder | What's in it |
| --- | --- |
| `Models` | Movies, movie details and genres, decoded with `Codable` |
| `Services` | `TMDB` makes the web requests with async/await; `FavoritesStore` saves favorites in `UserDefaults` |
| `Theme` | Colors, fonts and the ticket shape |
| `Views` | One file per screen, plus shared pieces |

## Credits

Movie data and images come from [TMDB](https://www.themoviedb.org). This product uses the TMDB API but is not endorsed or certified by TMDB. Streaming data comes from [JustWatch](https://www.justwatch.com).
