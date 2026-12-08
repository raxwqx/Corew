import SwiftUI

struct MiniPlayerView: View {
    @EnvironmentObject private var player: PlayerEngine
    @EnvironmentObject private var router: AppRouter

    private var progress: Double {
        guard player.duration > 0 else { return 0 }
        return min(max(player.currentTime / player.duration, 0), 1)
    }

    var body: some View {
        if let track = player.currentTrack {
            HStack(spacing: 10) {
                Button {
                    router.showNowPlaying = true
                } label: {
                    HStack(spacing: 10) {
                        ArtworkView(url: track.artworkURL, size: 42)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(track.title)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                            Text(track.artist)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(Theme.silverDim)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 0)
                    }
                }
                .buttonStyle(.plain)

                Button {
                    player.togglePlayPause()
                } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Theme.silverBright)
                        .frame(width: 36, height: 36)
                }
                .buttonStyle(.plain)

                Button {
                    player.next()
                } label: {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Theme.silver)
                        .frame(width: 32, height: 36)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .fill(Theme.surface.opacity(0.55))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .stroke(Theme.stroke, lineWidth: 1)
                    )
            )
            .overlay(alignment: .topLeading) {
                GeometryReader { geometry in
                    Capsule()
                        .fill(Theme.metallic)
                        .frame(width: geometry.size.width * progress, height: 2)
                }
                .frame(height: 2)
                .clipShape(Capsule())
            }
        }
    }
}
