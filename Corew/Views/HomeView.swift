import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: LibraryStore
    @EnvironmentObject private var router: AppRouter
    @ObservedObject private var loc = LocalizationManager.shared

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:
            return loc.t("greeting.morning")
        case 12..<18:
            return loc.t("greeting.afternoon")
        default:
            return loc.t("greeting.evening")
        }
    }

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 26) {
                    header

                    if store.tracks.isEmpty {
                        EmptyLibraryView {
                            router.showImport = true
                        }
                    } else {
                        content
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
            .background(MetallicBackground())
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 0) {
                Text("C O R E W")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(Theme.silverDim)
                Text("MUSIC")
                    .font(.system(size: 34, weight: .black))
                    .foregroundStyle(Theme.metallic)
            }

            Spacer()

            HStack(spacing: 10) {
                Button {
                    router.showImport = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Theme.silverBright)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(Theme.surface))
                        .overlay(Circle().stroke(Theme.stroke, lineWidth: 1))
                }
                .buttonStyle(PressableButtonStyle())

                NavigationLink(destination: SettingsView()) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Theme.silver)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(Theme.surface))
                        .overlay(Circle().stroke(Theme.stroke, lineWidth: 1))
                }
                .buttonStyle(PressableButtonStyle())
            }
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 26) {
            Text(greeting)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)

            quickAccess

            if !store.recentlyAdded.isEmpty {
                recentSection
            }

            if !store.mostPlayed.isEmpty {
                mostPlayedSection
            }

            if !store.playlists.isEmpty {
                playlistSection
            }

            albumSection
        }
    }

    private var quickAccess: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10),
            ],
            spacing: 10
        ) {
            QuickAccessCard(
                title: loc.t("home.favorites"),
                subtitle: loc.songs(store.favoriteTracks.count),
                icon: "heart.fill"
            ) {
                TrackCollectionView(
                    title: loc.t("home.favorites"),
                    subtitle: loc.songs(store.favoriteTracks.count),
                    tracks: store.favoriteTracks
                )
            }

            QuickAccessCard(
                title: loc.t("home.recent"),
                subtitle: loc.songs(store.recentlyAdded.count),
                icon: "clock.fill"
            ) {
                TrackCollectionView(
                    title: loc.t("home.section.recent"),
                    subtitle: loc.songs(store.recentlyAdded.count),
                    tracks: store.recentlyAdded
                )
            }

            QuickAccessCard(
                title: loc.t("home.allSongs"),
                subtitle: loc.songs(store.tracks.count),
                icon: "music.note"
            ) {
                TrackCollectionView(
                    title: loc.t("home.allSongs"),
                    subtitle: loc.songs(store.tracks.count),
                    tracks: store.tracks
                )
            }

            QuickAccessCard(
                title: loc.t("home.albums"),
                subtitle: loc.albums(store.albums.count),
                icon: "square.stack.3d.up.fill"
            ) {
                TrackCollectionView(
                    title: loc.t("home.albums"),
                    subtitle: loc.albums(store.albums.count),
                    tracks: store.albums.flatMap(\.tracks)
                )
            }
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: loc.t("home.section.recent"))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(store.recentlyAdded.prefix(10)) { track in
                        RecentTrackCard(
                            track: track,
                            context: store.recentlyAdded
                        )
                    }
                }
            }
        }
    }

    private var mostPlayedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: loc.t("home.mostPlayed"))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(store.mostPlayed.prefix(10)) { track in
                        RecentTrackCard(
                            track: track,
                            context: store.mostPlayed
                        )
                    }
                }
            }
        }
    }

    private var playlistSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: loc.t("home.section.playlists"),
                actionTitle: loc.t("home.action.all")
            ) {
                router.libraryFilter = .playlists
                router.selectedTab = .library
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(store.playlists) { playlist in
                        PlaylistCard(
                            playlist: playlist,
                            tracks: store.tracks(in: playlist)
                        )
                        .frame(width: 150)
                    }
                }
            }
        }
    }

    private var albumSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: loc.t("home.section.albums"),
                actionTitle: loc.t("home.action.all")
            ) {
                router.libraryFilter = .albums
                router.selectedTab = .library
            }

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
