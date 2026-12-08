import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var store: LibraryStore
    @EnvironmentObject private var router: AppRouter
    @State private var query = ""
    @State private var didApplyInitialQuery = false
    @FocusState private var focused: Bool

    private var results: [Track] {
        store.search(query)
    }

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Ara")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)

                    searchBar

                    if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        browse
                    } else if results.isEmpty {
                        emptyResults
                    } else {
                        resultsList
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

            TextField("Şarkı, sanatçı veya albüm", text: $query)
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
            Text("Kitaplığında keşfet")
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
                        title: "Favoriler",
                        subtitle: "\(store.favoriteTracks.count) şarkı",
                        tracks: store.favoriteTracks
                    )
                ) {
                    BrowseCard(
                        title: "Favoriler",
                        icon: "heart.fill",
                        colors: [Color(hex: 0x2A2D33), Color(hex: 0x111114)]
                    )
                }
                .buttonStyle(PressableButtonStyle())

                NavigationLink(
                    destination: TrackCollectionView(
                        title: "Son Eklenenler",
                        subtitle: "\(store.recentlyAdded.count) şarkı",
                        tracks: store.recentlyAdded
                    )
                ) {
                    BrowseCard(
                        title: "Son eklenenler",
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
                        title: "Albümler",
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
                        title: "Sanatçılar",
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
                        title: "Çalma listeleri",
                        icon: "music.note.list",
                        colors: [Color(hex: 0x2E3138), Color(hex: 0x101014)]
                    )
                }
                .buttonStyle(PressableButtonStyle())

                NavigationLink(
                    destination: TrackCollectionView(
                        title: "Tüm Şarkılar",
                        subtitle: "\(store.tracks.count) şarkı",
                        tracks: store.tracks
                    )
                ) {
                    BrowseCard(
                        title: "Tüm şarkılar",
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
            Text("\(results.count) sonuç")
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
            Text("Sonuç bulunamadı")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
            Text("Farklı bir şarkı, sanatçı veya albüm adı dene.")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Theme.silverDim)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }
}
