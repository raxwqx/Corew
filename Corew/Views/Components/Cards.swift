import SwiftUI

struct QuickAccessCard<Destination: View>: View {
    let title: String
    let subtitle: String
    let icon: String
    let destination: Destination

    init(
        title: String,
        subtitle: String,
        icon: String,
        @ViewBuilder destination: () -> Destination
    ) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.destination = destination()
    }

    var body: some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 11) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Theme.background)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Theme.metallic))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(subtitle)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(Theme.silverDim)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Theme.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Theme.stroke, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PressableButtonStyle())
    }
}

struct AlbumCard: View {
    let album: AlbumGroup

    var body: some View {
        NavigationLink(destination: AlbumDetailView(album: album)) {
            VStack(alignment: .leading, spacing: 8) {
                ArtworkView(url: album.artworkURL)
                Text(album.title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(album.artist)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.silverDim)
                    .lineLimit(1)
            }
        }
        .buttonStyle(PressableButtonStyle())
    }
}

struct PlaylistCard: View {
    let playlist: Playlist
    let tracks: [Track]

    @ObservedObject private var loc = LocalizationManager.shared

    var body: some View {
        NavigationLink(destination: PlaylistDetailView(playlistID: playlist.id)) {
            ZStack(alignment: .bottomLeading) {
                Theme.placeholder

                if let first = tracks.first {
                    ArtworkView(url: first.artworkURL, cornerRadius: 16)
                        .opacity(0.52)
                }

                LinearGradient(
                    colors: [Color.clear, Color.black.opacity(0.82)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 4) {
                    Image(systemName: "music.note.list")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Theme.silverBright)
                    Spacer()
                    Text(playlist.name)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                    Text(loc.songs(tracks.count))
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(Theme.silverDim)
                }
                .padding(12)
            }
            .frame(height: 148)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Theme.stroke, lineWidth: 1)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }
}

struct ArtistRow: View {
    let artist: ArtistGroup

    @ObservedObject private var loc = LocalizationManager.shared

    var body: some View {
        NavigationLink(destination: ArtistDetailView(artist: artist)) {
            HStack(spacing: 12) {
                ArtworkView(url: artist.artworkURL, size: 54, cornerRadius: 27)

                VStack(alignment: .leading, spacing: 3) {
                    Text(artist.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(loc.songs(artist.tracks.count))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Theme.silverDim)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Theme.silverDim)
            }
            .padding(.vertical, 5)
        }
        .buttonStyle(PressableButtonStyle())
    }
}

struct RecentTrackCard: View {
    let track: Track
    let context: [Track]

    @EnvironmentObject private var player: PlayerEngine

    var body: some View {
        Button {
            player.play(track: track, in: context)
            Haptics.light()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                ArtworkView(url: track.artworkURL, size: 142)
                Text(track.title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(track.artist)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(Theme.silverDim)
                    .lineLimit(1)
            }
            .frame(width: 142, alignment: .leading)
        }
        .buttonStyle(PressableButtonStyle())
    }
}

struct BrowseCard: View {
    let title: String
    let icon: String
    let colors: [Color]

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: colors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: icon)
                .font(.system(size: 44, weight: .bold))
                .foregroundColor(Color.white.opacity(0.18))
                .rotationEffect(.degrees(-12))
                .offset(x: 72, y: -12)

            Text(title)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
                .padding(12)
        }
        .frame(height: 92)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Theme.stroke, lineWidth: 1)
        )
    }
}

struct EmptyLibraryView: View {
    let action: () -> Void

    @ObservedObject private var loc = LocalizationManager.shared

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Theme.placeholder)
                    .frame(width: 92, height: 92)
                Image(systemName: "waveform")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(Theme.metallic)
            }

            VStack(spacing: 6) {
                Text(loc.t("empty.title"))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                Text(loc.t("empty.subtitle"))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Theme.silverDim)
                    .multilineTextAlignment(.center)
            }

            Button(action: action) {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                    Text(loc.t("empty.add"))
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Theme.background)
                .padding(.horizontal, 22)
                .padding(.vertical, 12)
                .background(Capsule().fill(Theme.metallic))
            }
            .buttonStyle(PressableButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}
