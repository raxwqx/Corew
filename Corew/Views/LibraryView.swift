import SwiftUI

enum LibraryFilter: String, CaseIterable, Identifiable {
    case songs
    case albums
    case artists
    case playlists

    var id: String { rawValue }

    var title: String {
        switch self {
        case .songs:
            return "Şarkılar"
        case .albums:
            return "Albümler"
        case .artists:
            return "Sanatçılar"
        case .playlists:
            return "Listeler"
        }
    }
}

struct LibraryView: View {
    @EnvironmentObject private var store: LibraryStore
    @EnvironmentObject private var router: AppRouter
    @State private var showNewPlaylist = false

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    filterBar
                    section
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
            .background(MetallicBackground())
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
        .sheet(isPresented: $showNewPlaylist) {
            NewPlaylistSheet()
                .environmentObject(store)
        }
    }

    private var header: some View {
        HStack {
            Text("Kitaplık")
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Button {
                showNewPlaylist = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Theme.silverBright)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Theme.surface))
                    .overlay(Circle().stroke(Theme.stroke, lineWidth: 1))
            }
            .buttonStyle(PressableButtonStyle())
        }
    }

    private var filterBar: some View {
        HStack(spacing: 4) {
            ForEach(LibraryFilter.allCases) { filter in
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        router.libraryFilter = filter
                    }
                } label: {
                    Text(filter.title)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(
                            router.libraryFilter == filter ? Theme.background : Theme.silverDim
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 34)
                        .background(
                            Capsule().fill(
                                router.libraryFilter == filter
                                    ? AnyShapeStyle(Theme.metallic)
                                    : AnyShapeStyle(Color.clear)
                            )
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            Capsule()
                .fill(Theme.surface.opacity(0.9))
                .overlay(Capsule().stroke(Theme.stroke, lineWidth: 1))
        )
    }

    @ViewBuilder
    private var section: some View {
        switch router.libraryFilter {
        case .songs:
            songsSection
        case .albums:
            albumsSection
        case .artists:
            artistsSection
        case .playlists:
            playlistsSection
        }
    }

    private var songsSection: some View {
        Group {
            if store.tracks.isEmpty {
                EmptyLibraryView {
                    router.showImport = true
                }
            } else {
                LazyVStack(spacing: 2) {
                    ForEach(store.tracks) { track in
                        TrackRow(track: track, context: store.tracks)
                    }
                }
            }
        }
    }

    private var albumsSection: some View {
        Group {
            if store.albums.isEmpty {
                emptyMessage("Henüz albüm yok")
            } else {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 14),
                        GridItem(.flexible(), spacing: 14),
                    ],
                    spacing: 18
                ) {
                    ForEach(store.albums) { album in
                        AlbumCard(album: album)
                    }
                }
            }
        }
    }

    private var artistsSection: some View {
        Group {
            if store.artists.isEmpty {
                emptyMessage("Henüz sanatçı yok")
            } else {
                LazyVStack(spacing: 2) {
                    ForEach(store.artists) { artist in
                        ArtistRow(artist: artist)
                    }
                }
            }
        }
    }

    private var playlistsSection: some View {
        Group {
            if store.playlists.isEmpty {
                VStack(spacing: 14) {
                    emptyMessage("Henüz çalma listesi yok")
                    Button {
                        showNewPlaylist = true
                    } label: {
                        Label("Çalma listesi oluştur", systemImage: "plus")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Theme.background)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 11)
                            .background(Capsule().fill(Theme.metallic))
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 30)
            } else {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12),
                    ],
                    spacing: 12
                ) {
                    ForEach(store.playlists) { playlist in
                        PlaylistCard(
                            playlist: playlist,
                            tracks: store.tracks(in: playlist)
                        )
                    }
                }
            }
        }
    }

    private func emptyMessage(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .medium))
            .foregroundColor(Theme.silverDim)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 40)
    }
}

struct NewPlaylistSheet: View {
    @EnvironmentObject private var store: LibraryStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Yeni bir çalma listesi oluştur.")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Theme.silverDim)

                TextField("Örn. Gece sürüşü", text: $name)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Theme.surface)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Theme.stroke, lineWidth: 1)
                            )
                    )

                Spacer()
            }
            .padding(20)
            .background(MetallicBackground())
            .navigationTitle("Yeni çalma listesi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Oluştur") {
                        store.createPlaylist(name: name)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}
