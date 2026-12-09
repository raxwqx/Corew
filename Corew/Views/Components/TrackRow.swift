import SwiftUI

struct TrackRow: View {
    let track: Track
    let context: [Track]

    @EnvironmentObject private var store: LibraryStore
    @EnvironmentObject private var player: PlayerEngine
    @ObservedObject private var loc = LocalizationManager.shared

    private var isCurrent: Bool {
        player.currentTrack?.id == track.id
    }

    var body: some View {
        Button {
            if isCurrent {
                player.togglePlayPause()
            } else {
                player.play(track: track, in: context)
            }
            Haptics.light()
        } label: {
            HStack(spacing: 11) {
                ZStack(alignment: .bottomTrailing) {
                    ArtworkView(url: track.artworkURL, size: 46)

                    if isCurrent {
                        Circle()
                            .fill(Theme.background.opacity(0.9))
                            .frame(width: 18, height: 18)
                            .overlay(
                                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundColor(Theme.silverBright)
                            )
                            .offset(x: 3, y: 3)
                    }
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(track.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(isCurrent ? Theme.silverBright : .white)
                        .lineLimit(1)
                    Text(track.artist)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Theme.silverDim)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                if track.isFavorite {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(Theme.silver)
                }

                Text(TimeFormat.clock(track.duration))
                    .font(.system(size: 10, weight: .medium).monospacedDigit())
                    .foregroundColor(Theme.silverDim)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isCurrent ? Theme.surfaceElevated : Color.clear)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .contextMenu {
            Button {
                store.toggleFavorite(track)
            } label: {
                Label(
                    track.isFavorite ? loc.t("track.removeFavorite") : loc.t("track.addFavorite"),
                    systemImage: track.isFavorite ? "heart.slash" : "heart"
                )
            }

            Button(role: .destructive) {
                store.removeTrack(track)
            } label: {
                Label(loc.t("common.delete"), systemImage: "trash")
            }
        }
    }
}
