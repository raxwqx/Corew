import SwiftUI

enum LibraryFilter: String, CaseIterable, Identifiable {
    case songs
    case albums
    case artists
    case playlists

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .songs:
            return "library.filter.songs"
        case .albums:
            return "library.filter.albums"
        case .artists:
            return "library.filter.artists"
        case .playlists:
            return "library.filter.playlists"
        }
    }
}

struct LibraryView: View {
    @EnvironmentObject private var store: LibraryStore
    @EnvironmentObject private var router: AppRouter
    @ObservedObject private var loc = LocalizationManager.shared
    @State private var showNewPlaylist = false
    @Namespace private var filterNamespace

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
                .animation(Motion.panel, value: router.libraryFilter)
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
            Text(loc.t("library.title"))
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
                    withAnimation(Motion.spring) {
                        router.libraryFilter = filter
                    }
                    Haptics.light()
                } label: {
                    Text(loc.t(filter.titleKey))
                        .font(.system(size: 11, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundColor(
                            router.libraryFilter == filter ? Theme.background : Theme.silverDim
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 34)
                        .background(
                            ZStack {
                                if router.libraryFilter == filter {
                                    Capsule()
                                        .fill(Theme.metallic)
                                        .matchedGeometryEffect(id: "filter", in: filterNamespace)
                                }
                            }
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
        Group {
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
        .id(router.libraryFilter)
        .transition(.opacity.combined(with: .scale(scale: 0.99)))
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
                emptyMessage(loc.t("library.empty.albums"))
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
                emptyMessage(loc.t("library.empty.artists"))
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
                    emptyMessage(loc.t("library.empty.playlists"))
                    Button {
                        showNewPlaylist = true
                    } label: {
                        Label(loc.t("library.createPlaylist"), systemImage: "plus")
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
    @ObservedObject private var loc = LocalizationManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                Text(loc.t("newPlaylist.hint"))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Theme.silverDim)

                TextField(loc.t("newPlaylist.placeholder"), text: $name)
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
            .navigationTitle(loc.t("newPlaylist.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(loc.t("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(loc.t("common.create")) {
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
