import SwiftUI

struct PlaylistDetailView: View {
    let playlistID: UUID

    @EnvironmentObject private var store: LibraryStore
    @EnvironmentObject private var player: PlayerEngine
    @ObservedObject private var loc = LocalizationManager.shared
    @Environment(\.dismiss) private var dismiss

    @State private var showAddTracks = false
    @State private var showRename = false
    @State private var showDeleteConfirm = false

    private var playlist: Playlist? {
        store.playlist(with: playlistID)
    }

    private var tracks: [Track] {
        playlist.map { store.tracks(in: $0) } ?? []
    }

    var body: some View {
        Group {
            if let playlist {
                content(playlist)
            } else {
                Text(loc.t("playlist.notFound"))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Theme.silverDim)
                    .onAppear { dismiss() }
            }
        }
        .background(MetallicBackground())
        .navigationTitle(playlist?.name ?? loc.t("playlist.defaultName"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(false)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button {
                        showRename = true
                    } label: {
                        Label(loc.t("playlist.rename"), systemImage: "pencil")
                    }

                    Button(role: .destructive) {
                        showDeleteConfirm = true
                    } label: {
                        Label(loc.t("playlist.delete"), systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(Theme.silver)
                }
            }
        }
        .sheet(isPresented: $showAddTracks) {
            AddTracksView(playlistID: playlistID)
                .environmentObject(store)
        }
        .sheet(isPresented: $showRename) {
            RenamePlaylistSheet(playlistID: playlistID)
                .environmentObject(store)
        }
        .confirmationDialog(
            loc.t("playlist.deleteConfirm"),
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button(loc.t("common.delete"), role: .destructive) {
                if let playlist {
                    store.deletePlaylist(playlist)
                    dismiss()
                }
            }
            Button(loc.t("common.cancel"), role: .cancel) {}
        }
    }

    private func content(_ playlist: Playlist) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                header(playlist)

                if tracks.isEmpty {
                    VStack(spacing: 12) {
                        Text(loc.t("playlist.empty"))
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                        Text(loc.t("playlist.addHint"))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.silverDim)
                        Button {
                            showAddTracks = true
                        } label: {
                            Label(loc.t("playlist.addSongs"), systemImage: "plus")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Theme.background)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(Theme.metallic))
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 36)
                } else {
                    LazyVStack(spacing: 2) {
                        ForEach(tracks) { track in
                            TrackRow(track: track, context: tracks)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        store.remove(track: track, from: playlist)
                                    } label: {
                                        Label(loc.t("playlist.removeFrom"), systemImage: "minus.circle")
                                    }
                                }
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
    }

    private func header(_ playlist: Playlist) -> some View {
        HStack(alignment: .bottom, spacing: 14) {
            ArtworkView(url: tracks.first?.artworkURL, size: 116)

            VStack(alignment: .leading, spacing: 6) {
                Text(playlist.name)
                    .font(.system(size: 23, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)

                Text("\(loc.songs(tracks.count)) · \(TimeFormat.total(tracks.reduce(0) { $0 + $1.duration }))")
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
                        showAddTracks = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Theme.silverBright)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(Theme.surface))
                            .overlay(Circle().stroke(Theme.stroke, lineWidth: 1))
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                .padding(.top, 2)
            }

            Spacer(minLength: 0)
        }
    }
}

struct AddTracksView: View {
    let playlistID: UUID

    @EnvironmentObject private var store: LibraryStore
    @ObservedObject private var loc = LocalizationManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var playlist: Playlist? {
        store.playlist(with: playlistID)
    }

    private var filtered: [Track] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return store.tracks }
        return store.tracks.filter {
            $0.title.localizedCaseInsensitiveContains(trimmed)
                || $0.artist.localizedCaseInsensitiveContains(trimmed)
                || $0.album.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var body: some View {
        NavigationView {
            List {
                ForEach(filtered) { track in
                    Button {
                        toggle(track)
                    } label: {
                        HStack(spacing: 11) {
                            ArtworkView(url: track.artworkURL, size: 40)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(track.title)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                Text(track.artist)
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(Theme.silverDim)
                                    .lineLimit(1)
                            }

                            Spacer()

                            Image(systemName: contains(track) ? "checkmark.circle.fill" : "plus.circle")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(contains(track) ? Theme.silver : Theme.silverDim)
                        }
                        .padding(.vertical, 3)
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(.plain)
            .scrollContentBackgroundHiddenCompat()
            .searchable(text: $query, prompt: loc.t("playlist.addTracks.search"))
            .navigationTitle(loc.t("playlist.addTracks.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(loc.t("common.done")) { dismiss() }
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    private func contains(_ track: Track) -> Bool {
        playlist?.trackIDs.contains(track.id) ?? false
    }

    private func toggle(_ track: Track) {
        guard let playlist else { return }
        if contains(track) {
            store.remove(track: track, from: playlist)
        } else {
            store.add(track: track, to: playlist)
        }
    }
}

struct RenamePlaylistSheet: View {
    let playlistID: UUID

    @EnvironmentObject private var store: LibraryStore
    @ObservedObject private var loc = LocalizationManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                TextField(loc.t("playlist.rename.placeholder"), text: $name)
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
            .navigationTitle(loc.t("playlist.rename.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(loc.t("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(loc.t("common.save")) {
                        if let playlist = store.playlist(with: playlistID) {
                            store.renamePlaylist(playlist, to: name)
                        }
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .navigationViewStyle(.stack)
        .onAppear {
            name = store.playlist(with: playlistID)?.name ?? ""
        }
    }
}

private extension View {
    @ViewBuilder
    func scrollContentBackgroundHiddenCompat() -> some View {
        if #available(iOS 16.0, *) {
            self.scrollContentBackground(.hidden)
        } else {
            self
        }
    }
}
