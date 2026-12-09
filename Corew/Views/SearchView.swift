import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var store: LibraryStore
    @EnvironmentObject private var router: AppRouter
    @ObservedObject private var loc = LocalizationManager.shared
    @State private var query = ""
    @State private var didApplyInitialQuery = false
    @FocusState private var focused: Bool

    private var results: [Track] {
        store.search(query)
    }

    private var mode: String {
        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "browse"
        }
        return results.isEmpty ? "empty" : "results"
    }

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    Text(loc.t("search.title"))
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)

                    searchBar

                    Group {
                        switch mode {
                        case "browse":
                            browse
                        case "empty":
                            emptyResults
                        default:
                            resultsList
                        }
                    }
                    .id(mode)
                    .transition(.opacity.combined(with: .scale(scale: 0.99)))
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
            .animation(Motion.panel, value: mode)
            .background(MetallicBackground())
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
        .onAppear {
            guard !didApplyInitialQuery else { return }
            didApplyInitialQuery = true
            query = router.initialSearch
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Theme.silverDim)

            TextField(loc.t("search.placeholder"), text: $query)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
                .focused($focused)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)

            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Theme.silverDim)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 46)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Theme.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(
                            focused ? Theme.silver.opacity(0.5) : Theme.stroke,
                            lineWidth: 1
                        )
                )
        )
    }

    private var browse: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(loc.t("search.browse"))
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.white)

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 10),
                    GridItem(.flexible(), spacing: 10),
                ],
                spacing: 10
            ) {
                NavigationLink(
                    destination: TrackCollectionView(
                        title: loc.t("home.favorites"),
                        subtitle: loc.songs(store.favoriteTracks.count),
                        tracks: store.favoriteTracks
                    )
                ) {
                    BrowseCard(
                        title: loc.t("home.favorites"),
                        icon: "heart.fill",
                        colors: [Color(hex: 0x2A2D33), Color(hex: 0x111114)]
                    )
                }
                .buttonStyle(PressableButtonStyle())

                NavigationLink(
                    destination: TrackCollectionView(
                        title: loc.t("home.section.recent"),
                        subtitle: loc.songs(store.recentlyAdded.count),
                        tracks: store.recentlyAdded
                    )
                ) {
                    BrowseCard(
                        title: loc.t("home.recent"),
                        icon: "clock.fill",
                        colors: [Color(hex: 0x252A31), Color(hex: 0x101013)]
                    )
                }
                .buttonStyle(PressableButtonStyle())

                Button {
                    router.libraryFilter = .albums
                    router.selectedTab = .library
                } label: {
                    BrowseCard(
                        title: loc.t("home.albums"),
                        icon: "square.stack.3d.up.fill",
                        colors: [Color(hex: 0x30333A), Color(hex: 0x121215)]
                    )
                }
                .buttonStyle(PressableButtonStyle())

                Button {
                    router.libraryFilter = .artists
                    router.selectedTab = .library
                } label: {
                    BrowseCard(
                        title: loc.t("library.filter.artists"),
                        icon: "person.2.fill",
                        colors: [Color(hex: 0x282C33), Color(hex: 0x0E0E11)]
                    )
                }
                .buttonStyle(PressableButtonStyle())

                Button {
                    router.libraryFilter = .playlists
                    router.selectedTab = .library
                } label: {
                    BrowseCard(
                        title: loc.t("library.filter.playlists"),
                        icon: "music.note.list",
                        colors: [Color(hex: 0x2E3138), Color(hex: 0x101014)]
                    )
                }
                .buttonStyle(PressableButtonStyle())

                NavigationLink(
                    destination: TrackCollectionView(
                        title: loc.t("home.allSongs"),
                        subtitle: loc.songs(store.tracks.count),
                        tracks: store.tracks
                    )
                ) {
                    BrowseCard(
                        title: loc.t("home.allSongs"),
                        icon: "music.note",
                        colors: [Color(hex: 0x24272D), Color(hex: 0x0D0D10)]
                    )
                }
                .buttonStyle(PressableButtonStyle())
            }
        }
    }

    private var resultsList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(loc.results(results.count))
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Theme.silverDim)

            LazyVStack(spacing: 2) {
                ForEach(results) { track in
                    TrackRow(track: track, context: results)
                }
            }
        }
    }

    private var emptyResults: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(Theme.metallic)
            Text(loc.t("search.noResults"))
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
            Text(loc.t("search.noResultsHint"))
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Theme.silverDim)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }
}
