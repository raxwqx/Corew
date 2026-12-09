import SwiftUI

struct AlbumDetailView: View {
    let album: AlbumGroup

    var body: some View {
        TrackCollectionView(
            title: album.title,
            subtitle: album.artist,
            tracks: album.tracks,
            artworkURL: album.artworkURL
        )
    }
}

struct ArtistDetailView: View {
    let artist: ArtistGroup
    @ObservedObject private var loc = LocalizationManager.shared

    var body: some View {
        TrackCollectionView(
            title: artist.name,
            subtitle: loc.songs(artist.tracks.count),
            tracks: artist.tracks,
            artworkURL: artist.artworkURL
        )
    }
}

struct TrackCollectionView: View {
    let title: String
    let subtitle: String
    let tracks: [Track]
    var artworkURL: URL? = nil

    @EnvironmentObject private var player: PlayerEngine
    @ObservedObject private var loc = LocalizationManager.shared

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                header

                if tracks.isEmpty {
                    Text(loc.t("collection.empty"))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Theme.silverDim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                } else {
                    LazyVStack(spacing: 2) {
                        ForEach(tracks) { track in
                            TrackRow(track: track, context: tracks)
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background(MetallicBackground())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(false)
    }

    private var header: some View {
        HStack(alignment: .bottom, spacing: 14) {
            ArtworkView(url: artworkURL ?? tracks.first?.artworkURL, size: 116)

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 23, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)

                Text(subtitle)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Theme.silverDim)
                    .lineLimit(1)

                Text(
                    "\(loc.songs(tracks.count)) · \(TimeFormat.total(tracks.reduce(0) { $0 + $1.duration }))"
                )
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(Theme.silverDim)

                HStack(spacing: 10) {
                    Button {
                        if let first = tracks.first {
                            player.play(track: first, in: tracks)
                            Haptics.medium()
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "play.fill")
                            Text(loc.t("common.play"))
                        }
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Theme.background)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(Theme.metallic))
                    }
                    .buttonStyle(PressableButtonStyle())
                    .disabled(tracks.isEmpty)

                    Button {
                        if let random = tracks.randomElement() {
                            player.play(track: random, in: tracks)
                            Haptics.medium()
                        }
                    } label: {
                        Image(systemName: "shuffle")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Theme.silverBright)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(Theme.surface))
                            .overlay(Circle().stroke(Theme.stroke, lineWidth: 1))
                    }
                    .buttonStyle(PressableButtonStyle())
                    .disabled(tracks.isEmpty)
                }
                .padding(.top, 2)
            }

            Spacer(minLength: 0)
        }
    }
}
