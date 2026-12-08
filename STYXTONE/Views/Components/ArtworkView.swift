import SwiftUI
import UIKit

final class ArtworkCache {
    static let shared = ArtworkCache()
    private let cache = NSCache<NSString, UIImage>()

    private init() {
        cache.countLimit = 240
    }

    func image(for url: URL) -> UIImage? {
        let key = url.path as NSString
        if let cached = cache.object(forKey: key) {
            return cached
        }
        guard let image = UIImage(contentsOfFile: url.path) else {
            return nil
        }
        cache.setObject(image, forKey: key)
        return image
    }
}

struct ArtworkView: View {
    let url: URL?
    var size: CGFloat? = nil
    var cornerRadius: CGFloat? = nil

    private var radius: CGFloat {
        cornerRadius ?? (size.map { $0 * 0.14 } ?? 14)
    }

    var body: some View {
        Group {
            if let url, let image = ArtworkCache.shared.image(for: url) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Theme.placeholder
                    Image(systemName: "music.note")
                        .font(.system(size: (size ?? 64) * 0.28, weight: .semibold))
                        .foregroundColor(Theme.silver.opacity(0.75))
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .stroke(Theme.stroke, lineWidth: 1)
        )
    }
}
