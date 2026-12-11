import Foundation

final class LibraryStore: ObservableObject {
    @Published private(set) var tracks: [Track] = []
    @Published private(set) var playlists: [Playlist] = []

    private let snapshotURL: URL

    init(snapshotURL: URL = LibraryPaths.snapshotURL) {
        self.snapshotURL = snapshotURL
        LibraryPaths.prepare()
        load()
    }

    // MARK: - Queries

    var favoriteTracks: [Track] {
        tracks
            .filter(\.isFavorite)
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    var recentlyAdded: [Track] {
        tracks.sorted { $0.addedAt > $1.addedAt }
    }

    var mostPlayed: [Track] {
        tracks
            .filter { $0.playCount > 0 }
            .sorted {
                if $0.playCount == $1.playCount {
                    return ($0.lastPlayedAt ?? .distantPast) > ($1.lastPlayedAt ?? .distantPast)
                }
                return $0.playCount > $1.playCount
            }
    }

    var recentAlbums: [AlbumGroup] {
        albums.sorted { $0.newest > $1.newest }
    }

    var albums: [AlbumGroup] {
        let grouped = Dictionary(grouping: tracks) { "\($0.artist)|\($0.album)" }
        return grouped.map { key, value in
            let sorted = value.sorted {
                $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
            }
            return AlbumGroup(
                id: key,
                title: sorted.first?.album ?? LocalizationManager.shared.t("metadata.unknownAlbum"),
                artist: sorted.first?.artist ?? LocalizationManager.shared.t("metadata.unknownArtist"),
                tracks: sorted
            )
        }
        .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    var artists: [ArtistGroup] {
        let grouped = Dictionary(grouping: tracks, by: \.artist)
        return grouped.map { name, value in
            ArtistGroup(
                id: name,
                name: name,
                tracks: value.sorted {
                    $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
                }
            )
        }
        .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    var totalDuration: Double {
        tracks.reduce(0) { $0 + $1.duration }
    }

    var storageBytes: Int64 {
        tracks.reduce(0) { partial, track in
            let values = try? track.fileURL.resourceValues(forKeys: [.fileSizeKey])
            let size = values?.fileSize ?? 0
            return partial + Int64(size)
        }
    }

    func playlist(with id: UUID) -> Playlist? {
        playlists.first { $0.id == id }
    }

    func tracks(in playlist: Playlist) -> [Track] {
        playlist.trackIDs.compactMap { id in
            tracks.first { $0.id == id }
        }
    }

    func search(_ query: String) -> [Track] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        return tracks
            .filter {
                $0.title.localizedCaseInsensitiveContains(trimmed)
                    || $0.artist.localizedCaseInsensitiveContains(trimmed)
                    || $0.album.localizedCaseInsensitiveContains(trimmed)
            }
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    // MARK: - Mutations

    func addTrack(_ track: Track) {
        addTracks([track])
    }

    func addTracks(_ newTracks: [Track]) {
        guard !newTracks.isEmpty else { return }
        tracks.append(contentsOf: newTracks)
        save()
    }

    func removeTrack(_ track: Track) {
        try? FileManager.default.removeItem(at: track.fileURL)
        if let artworkURL = track.artworkURL {
            try? FileManager.default.removeItem(at: artworkURL)
        }
        tracks.removeAll { $0.id == track.id }
        for index in playlists.indices {
            playlists[index].trackIDs.removeAll { $0 == track.id }
            playlists[index].updatedAt = Date()
        }
        save()
    }

    func toggleFavorite(_ track: Track) {
        guard let index = tracks.firstIndex(where: { $0.id == track.id }) else { return }
        tracks[index].isFavorite.toggle()
        save()
    }

    func markPlayed(_ track: Track) {
        guard let index = tracks.firstIndex(where: { $0.id == track.id }) else { return }
        tracks[index].playCount += 1
        tracks[index].lastPlayedAt = Date()
        save()
    }

    @discardableResult
    func createPlaylist(name: String) -> Playlist? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let playlist = Playlist(name: trimmed)
        playlists.append(playlist)
        save()
        return playlist
    }

    func deletePlaylist(_ playlist: Playlist) {
        playlists.removeAll { $0.id == playlist.id }
        save()
    }

    func renamePlaylist(_ playlist: Playlist, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let index = playlists.firstIndex(where: { $0.id == playlist.id }) else { return }
        playlists[index].name = trimmed
        playlists[index].updatedAt = Date()
        save()
    }

    func add(track: Track, to playlist: Playlist) {
        guard let index = playlists.firstIndex(where: { $0.id == playlist.id }) else { return }
        guard !playlists[index].trackIDs.contains(track.id) else { return }
        playlists[index].trackIDs.append(track.id)
        playlists[index].updatedAt = Date()
        save()
    }

    func remove(track: Track, from playlist: Playlist) {
        guard let index = playlists.firstIndex(where: { $0.id == playlist.id }) else { return }
        playlists[index].trackIDs.removeAll { $0 == track.id }
        playlists[index].updatedAt = Date()
        save()
    }

    func resetAll() {
        for track in tracks {
            try? FileManager.default.removeItem(at: track.fileURL)
            if let artworkURL = track.artworkURL {
                try? FileManager.default.removeItem(at: artworkURL)
            }
        }
        tracks = []
        playlists = []
        save()
    }

    // MARK: - Persistence

    private func load() {
        guard let data = try? Data(contentsOf: snapshotURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let snapshot = try? decoder.decode(LibrarySnapshot.self, from: data) else {
            return
        }
        tracks = snapshot.tracks
        playlists = snapshot.playlists
    }

    private func save() {
        let snapshot = LibrarySnapshot(tracks: tracks, playlists: playlists)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(snapshot) else { return }
        let directory = snapshotURL.deletingLastPathComponent()
        try? FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        try? data.write(to: snapshotURL, options: .atomic)
    }
}
