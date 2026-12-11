import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case home
    case search
    case library
    case settings

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .home:
            return "tab.home"
        case .search:
            return "tab.search"
        case .library:
            return "tab.library"
        case .settings:
            return "tab.settings"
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
        case .settings:
            return "gearshape.fill"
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
        case "settings":
            selectedTab = .settings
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
    @StateObject private var scanner = LibraryScanner()
    @Environment(\.scenePhase) private var scenePhase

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
            player.onTrackStarted = { track in
                store.markPlayed(track)
            }
            DemoMode.preparePlayerIfNeeded(
                player: player,
                store: store,
                router: router
            )
        }
        .task {
            await scanner.scan(into: store)
        }
        .onChange(of: scenePhase) { phase in
            guard phase == .active else { return }
            Task { await scanner.scan(into: store) }
        }
    }

    @ViewBuilder
    private var content: some View {
        ZStack {
            switch router.selectedTab {
            case .home:
                HomeView()
                    .transition(pageTransition)
            case .search:
                SearchView()
                    .transition(pageTransition)
            case .library:
                LibraryView()
                    .transition(pageTransition)
            case .settings:
                NavigationView {
                    SettingsView()
                }
                .navigationViewStyle(.stack)
                .transition(pageTransition)
            }
        }
        .animation(Motion.page, value: router.selectedTab)
    }

    private var pageTransition: AnyTransition {
        .asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.985, anchor: .center)),
            removal: .opacity
        )
    }
}

struct TabBarView: View {
    @EnvironmentObject private var router: AppRouter
    @ObservedObject private var loc = LocalizationManager.shared
    @Namespace private var namespace

    var body: some View {
        HStack(spacing: 5) {
            ForEach(AppTab.allCases) { tab in
                Button {
                    guard router.selectedTab != tab else { return }
                    withAnimation(Motion.spring) {
                        router.selectedTab = tab
                    }
                    Haptics.light()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 14, weight: .semibold))
                        if router.selectedTab == tab {
                            Text(loc.t(tab.titleKey))
                                .font(.system(size: 9.5, weight: .semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                    }
                    .foregroundColor(
                        router.selectedTab == tab ? Theme.background : Theme.silverDim
                    )
                    .padding(.horizontal, router.selectedTab == tab ? 8 : 7)
                    .frame(height: 42)
                    .background(
                        ZStack {
                            if router.selectedTab == tab {
                                Capsule()
                                    .fill(Theme.metallic)
                                    .matchedGeometryEffect(id: "selectedTab", in: namespace)
                            }
                        }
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
