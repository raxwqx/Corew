import AVFoundation
import Foundation

struct TrackDraft: Sendable {
    let title: String
    let artist: String
    let album: String
    let duration: Double
    let artworkData: Data?
}

enum MetadataReader {
    static func read(url: URL) async -> TrackDraft {
        let asset = AVURLAsset(url: url)

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            asset.loadValuesAsynchronously(forKeys: ["duration", "commonMetadata"]) {
                continuation.resume()
            }
        }

        let fallbackTitle = url.deletingPathExtension().lastPathComponent

        var title = fallbackTitle
        var artist = LocalizationManager.shared.t("metadata.unknownArtist")
        var album = LocalizationManager.shared.t("metadata.unknownAlbum")
        var artworkData: Data?

        let seconds = CMTimeGetSeconds(asset.duration)
        let duration = seconds.isFinite ? max(0, seconds) : 0

        for item in asset.commonMetadata {
            guard let key = item.commonKey else { continue }

            if key == .commonKeyTitle {
                if let value = item.stringValue, !value.isEmpty {
                    title = value
                }
            } else if key == .commonKeyArtist {
                if let value = item.stringValue, !value.isEmpty {
                    artist = value
                }
            } else if key == .commonKeyAlbumName {
                if let value = item.stringValue, !value.isEmpty {
                    album = value
                }
            } else if key == .commonKeyArtwork {
                if let data = item.dataValue {
                    artworkData = data
                }
            }
        }

        return TrackDraft(
            title: title,
            artist: artist,
            album: album,
            duration: duration,
            artworkData: artworkData
        )
    }
}
