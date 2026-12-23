import SwiftUI
import UIKit

/// Loads a picture from the web and keeps it in memory, so scrolling back is instant.
struct RemoteImage: View {
    let url: URL?
    var symbol = "film"

    @State private var image: UIImage?

    private static let cache: NSCache<NSURL, UIImage> = {
        let cache = NSCache<NSURL, UIImage>()
        cache.countLimit = 200
        return cache
    }()

    var body: some View {
        // The clear color sets the size; the picture fills it without pushing the layout around.
        Color.clear
            .overlay {
                if let image {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Theme.velvet.opacity(0.18)
                        .overlay { Image(systemName: symbol).font(.title2).foregroundStyle(Theme.muted) }
                }
            }
            .clipped()
            .task(id: url) { await load() }
            .accessibilityHidden(true)
    }

    private func load() async {
        image = nil
        guard let url else { return }
        if let cached = Self.cache.object(forKey: url as NSURL) {
            image = cached
            return
        }
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let loaded = UIImage(data: data), !Task.isCancelled else { return }
        Self.cache.setObject(loaded, forKey: url as NSURL)
        withAnimation(.easeOut(duration: 0.2)) { image = loaded }
    }
}
