import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case home
    case search
    case library

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home:
            return "Ana Sayfa"
        case .search:
            return "Ara"
        case .library:
            return "Kitaplık"
        }
    }

    var icon: String {
        switch self {
        case .home:
            return "house.fill"
        case .search:
            return "magnifyingglass"
        case .library:
            return "square.stack.fill"
        }
    }
}

final class AppRouter: ObservableObject {
    @Published var selectedTab: AppTab = .home
    @Published var libraryFilter: LibraryFilter = .songs
    @Published var showImport = false
    @Published var showNowPlaying = false
    @Published var initialSearch = ""

    init() {
        guard DemoMode.isActive else { return }

        switch DemoMode.screen {
        case "library":
            selectedTab = .library
        case "search":
            selectedTab = .search
        case "results":
            selectedTab = .search
            initialSearch = "gece"
        case "import":
            showImport = true
        default:
            selectedTab = .home
        }
    }
}

struct RootView: View {
    @StateObject private var store: LibraryStore
    @StateObject private var player = PlayerEngine()
    @StateObject private var importer = ImportService()
    @StateObject private var router = AppRouter()

    init() {
        let store = LibraryStore(snapshotURL: DemoMode.snapshotURL)
        DemoMode.seed(into: store)
        _store = StateObject(wrappedValue: store)
    }

    var body: some View {
        ZStack {
            MetallicBackground()

            content
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    VStack(spacing: 8) {
                        if player.currentTrack != nil {
                            MiniPlayerView()
                        }
                        TabBarView()
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 6)
                    .padding(.bottom, 4)
                    .background(Theme.background.opacity(0.94))
                }
        }
        .environmentObject(store)
        .environmentObject(player)
        .environmentObject(importer)
        .environmentObject(router)
        .sheet(isPresented: $router.showImport) {
            ImportSheet()
                .environmentObject(store)
                .environmentObject(importer)
        }
        .fullScreenCover(isPresented: $router.showNowPlaying) {
            NowPlayingView()
                .environmentObject(store)
                .environmentObject(player)
        }
        .onAppear {
            DemoMode.preparePlayerIfNeeded(
                player: player,
                store: store,
                router: router
            )
        }
    }

    @ViewBuilder
    private var content: some View {
        switch router.selectedTab {
        case .home:
            HomeView()
        case .search:
            SearchView()
        case .library:
            LibraryView()
        }
    }
}

struct TabBarView: View {
    @EnvironmentObject private var router: AppRouter

    var body: some View {
        HStack(spacing: 6) {
            ForEach(AppTab.allCases) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        router.selectedTab = tab
                    }
                    Haptics.light()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 15, weight: .semibold))
                        if router.selectedTab == tab {
                            Text(tab.title)
                                .font(.system(size: 11, weight: .semibold))
                                .lineLimit(1)
                        }
                    }
                    .foregroundColor(
                        router.selectedTab == tab ? Theme.background : Theme.silverDim
                    )
                    .padding(.horizontal, router.selectedTab == tab ? 13 : 11)
                    .frame(height: 42)
                    .background(
                        Capsule().fill(
                            router.selectedTab == tab
                                ? AnyShapeStyle(Theme.metallic)
                                : AnyShapeStyle(Color.clear)
                        )
                    )
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(4)
        .background(
            Capsule()
                .fill(Theme.surface.opacity(0.92))
                .overlay(Capsule().stroke(Theme.stroke, lineWidth: 1))
        )
    }
}
