import SwiftUI
import UIKit

struct NowPlayingView: View {
    @EnvironmentObject private var player: PlayerEngine
    @EnvironmentObject private var store: LibraryStore
    @Environment(\.dismiss) private var dismiss

    @State private var dragging = false
    @State private var dragFraction: Double = 0

    private var track: Track? {
        player.currentTrack
    }

    private var fraction: Double {
        guard player.duration > 0 else { return 0 }
        return min(max(player.currentTime / player.duration, 0), 1)
    }

    private var shownFraction: Double {
        dragging ? dragFraction : fraction
    }

    private var shownTime: Double {
        shownFraction * player.duration
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                background(size: geometry.size)
                    .ignoresSafeArea()

                if let track {
                    content(track, size: geometry.size)
                } else {
                    Text("Şarkı seçilmedi")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Theme.silverDim)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.dark)
    }

    private func background(size: CGSize) -> some View {
        ZStack {
            if let url = track?.artworkURL,
               let artwork = ArtworkCache.shared.image(for: url) {
                Image(uiImage: artwork)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .clipped()
                    .blur(radius: 60)
                    .opacity(0.35)
            }

            MetallicBackground()
        }
        .frame(width: size.width, height: size.height)
    }

    private func content(_ track: Track, size: CGSize) -> some View {
        VStack(spacing: 0) {
            topBar(track)

            Spacer(minLength: 8)

            ArtworkView(
                url: track.artworkURL,
                size: artworkSize(in: size),
                cornerRadius: 26
            )
            .shadow(color: Color.black.opacity(0.6), radius: 30, x: 0, y: 18)

            Spacer(minLength: 16)

            titleBlock(track)
            sliderBlock

            controls
                .padding(.top, 18)

            bottomBar(track)
                .padding(.top, 18)
        }
        .padding(.horizontal, 26)
        .padding(.top, 8)
        .padding(.bottom, 14)
        .frame(width: size.width, height: size.height)
    }

    private func artworkSize(in size: CGSize) -> CGFloat {
        max(160, min(300, size.width - 52, size.height * 0.40))
    }

    private func topBar(_ track: Track) -> some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Theme.silver)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Theme.surface))
                    .overlay(Circle().stroke(Theme.stroke, lineWidth: 1))
            }
            .buttonStyle(PressableButtonStyle())

            Spacer()

            Text("ŞİMDİ ÇALIYOR")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(Theme.silverDim)

            Spacer()

            Menu {
                Button {
                    store.toggleFavorite(track)
                } label: {
                    Label(
                        track.isFavorite ? "Favorilerden çıkar" : "Favorilere ekle",
                        systemImage: track.isFavorite ? "heart.slash" : "heart"
                    )
                }

                if !store.playlists.isEmpty {
                    Menu {
                        ForEach(store.playlists) { playlist in
                            Button {
                                store.add(track: track, to: playlist)
                            } label: {
                                Label(playlist.name, systemImage: "music.note.list")
                            }
                        }
                    } label: {
                        Label("Çalma listesine ekle", systemImage: "text.badge.plus")
                    }
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Theme.silver)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Theme.surface))
                    .overlay(Circle().stroke(Theme.stroke, lineWidth: 1))
            }
        }
        .padding(.top, 8)
    }

    private func titleBlock(_ track: Track) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(track.title)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)

                    Text(track.artist)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Theme.silverDim)
                        .lineLimit(1)
                }

                Spacer(minLength: 12)

                Button {
                    store.toggleFavorite(track)
                    Haptics.light()
                } label: {
                    Image(systemName: track.isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(track.isFavorite ? Theme.silverBright : Theme.silverDim)
                        .frame(width: 38, height: 38)
                }
                .buttonStyle(PressableButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var sliderBlock: some View {
        VStack(spacing: 6) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.10))
                        .frame(height: 4)

                    Capsule()
                        .fill(Theme.metallic)
                        .frame(
                            width: max(0, geometry.size.width * shownFraction),
                            height: 4
                        )

                    Circle()
                        .fill(Theme.silverBright)
                        .frame(width: dragging ? 16 : 12, height: dragging ? 16 : 12)
                        .shadow(color: Color.black.opacity(0.5), radius: 4, x: 0, y: 2)
                        .offset(x: max(0, geometry.size.width * shownFraction - (dragging ? 8 : 6)))
                }
                .frame(height: 20)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            dragging = true
                            let raw = value.location.x / max(geometry.size.width, 1)
                            dragFraction = min(max(raw, 0), 1)
                        }
                        .onEnded { value in
                            let raw = value.location.x / max(geometry.size.width, 1)
                            let target = min(max(raw, 0), 1) * player.duration
                            player.seek(to: target)
                            dragging = false
                        }
                )
            }
            .frame(height: 20)

            HStack {
                Text(TimeFormat.clock(shownTime))
                    .font(.system(size: 10, weight: .medium).monospacedDigit())
                    .foregroundColor(Theme.silverDim)
                Spacer()
                Text(TimeFormat.clock(player.duration))
                    .font(.system(size: 10, weight: .medium).monospacedDigit())
                    .foregroundColor(Theme.silverDim)
            }
        }
        .padding(.top, 14)
    }

    private var controls: some View {
        HStack(spacing: 26) {
            Button {
                player.isShuffle.toggle()
                Haptics.light()
            } label: {
                Image(systemName: "shuffle")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(player.isShuffle ? Theme.silverBright : Theme.silverDim)
            }
            .buttonStyle(PressableButtonStyle())

            Button {
                player.previous()
                Haptics.light()
            } label: {
                Image(systemName: "backward.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
            }
            .buttonStyle(PressableButtonStyle())

            Button {
                player.togglePlayPause()
            } label: {
                ZStack {
                    Circle()
                        .fill(Theme.metallic)
                        .frame(width: 68, height: 68)
                        .shadow(color: Color.black.opacity(0.5), radius: 12, x: 0, y: 6)

                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(Theme.background)
                        .offset(x: player.isPlaying ? 0 : 2)
                }
            }
            .buttonStyle(PressableButtonStyle())

            Button {
                player.next()
                Haptics.light()
            } label: {
                Image(systemName: "forward.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
            }
            .buttonStyle(PressableButtonStyle())

            Button {
                player.cycleRepeat()
            } label: {
                Image(systemName: player.repeatMode.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(
                        player.repeatMode == .off ? Theme.silverDim : Theme.silverBright
                    )
            }
            .buttonStyle(PressableButtonStyle())
        }
    }

    private func bottomBar(_ track: Track) -> some View {
        VStack(spacing: 10) {
            Capsule()
                .fill(Color.white.opacity(0.14))
                .frame(width: 120, height: 3)

            Text(track.album)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Theme.silverDim)
                .lineLimit(1)
        }
    }
}
