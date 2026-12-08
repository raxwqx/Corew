import XCTest
@testable import Corew

final class LibraryStoreTests: XCTestCase {
    private var directory: URL!
    private var snapshotURL: URL!
    private var store: LibraryStore!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("corew-tests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        snapshotURL = directory.appendingPathComponent("library.json")
        store = LibraryStore(snapshotURL: snapshotURL)
    }

    override func tearDownWithError() throws {
        if let directory {
            try? FileManager.default.removeItem(at: directory)
        }
    }

    private func makeTrack(
        title: String = "Gece",
        artist: String = "Corew",
        album: String = "Karanlık"
    ) -> Track {
        Track(
            title: title,
            artist: artist,
            album: album,
            duration: 180,
            fileName: UUID().uuidString + ".m4a"
        )
    }

    func testStartsEmpty() {
        XCTAssertTrue(store.tracks.isEmpty)
        XCTAssertTrue(store.playlists.isEmpty)
    }

    func testAddedTrackSurvivesReload() {
        let track = makeTrack()
        store.addTrack(track)

        let reloaded = LibraryStore(snapshotURL: snapshotURL)

        XCTAssertEqual(reloaded.tracks.count, 1)
        XCTAssertEqual(reloaded.tracks.first?.title, "Gece")
        XCTAssertEqual(reloaded.tracks.first?.artist, "Corew")
    }

    func testToggleFavorite() {
        let track = makeTrack()
        store.addTrack(track)

        store.toggleFavorite(track)
        XCTAssertEqual(store.favoriteTracks.count, 1)
        XCTAssertTrue(store.tracks[0].isFavorite)

        store.toggleFavorite(store.tracks[0])
        XCTAssertTrue(store.favoriteTracks.isEmpty)
    }

    func testCreatePlaylistTrimsWhitespace() {
        let playlist = store.createPlaylist(name: "  Gece sürüşü  ")

        XCTAssertEqual(playlist?.name, "Gece sürüşü")
        XCTAssertEqual(store.playlists.count, 1)
    }

    func testCreatePlaylistRejectsEmptyName() {
        XCTAssertNil(store.createPlaylist(name: "   "))
        XCTAssertTrue(store.playlists.isEmpty)
    }

    func testAddingTrackToPlaylistIsIdempotent() throws {
        let track = makeTrack()
        store.addTrack(track)
        let playlist = try XCTUnwrap(store.createPlaylist(name: "Favoriler"))

        store.add(track: track, to: playlist)
        store.add(track: track, to: playlist)

        XCTAssertEqual(store.playlist(with: playlist.id)?.trackIDs, [track.id])
        XCTAssertEqual(store.tracks(in: try XCTUnwrap(store.playlist(with: playlist.id))).count, 1)
    }

    func testRemovingTrackCleansPlaylists() throws {
        let track = makeTrack()
        store.addTrack(track)
        let playlist = try XCTUnwrap(store.createPlaylist(name: "Liste"))
        store.add(track: track, to: playlist)

        store.removeTrack(track)

        XCTAssertTrue(store.tracks.isEmpty)
        XCTAssertTrue(store.playlist(with: playlist.id)?.trackIDs.isEmpty ?? false)
    }

    func testRenameAndDeletePlaylist() throws {
        let playlist = try XCTUnwrap(store.createPlaylist(name: "Eski"))

        store.renamePlaylist(playlist, to: "Yeni")
        XCTAssertEqual(store.playlist(with: playlist.id)?.name, "Yeni")

        store.deletePlaylist(try XCTUnwrap(store.playlist(with: playlist.id)))
        XCTAssertTrue(store.playlists.isEmpty)
    }

    func testSearchMatchesTitleArtistAndAlbum() {
        store.addTrack(makeTrack(title: "Karanlık Gece", artist: "Corew", album: "Neon"))
        store.addTrack(makeTrack(title: "Sabah", artist: "Başka", album: "Ayrı"))

        XCTAssertEqual(store.search("karanlık").count, 1)
        XCTAssertEqual(store.search("corew").count, 1)
        XCTAssertEqual(store.search("ayrı").count, 1)
        XCTAssertTrue(store.search("   ").isEmpty)
    }

    func testAlbumGrouping() {
        store.addTrack(makeTrack(title: "A", artist: "Corew", album: "Neon"))
        store.addTrack(makeTrack(title: "B", artist: "Corew", album: "Neon"))
        store.addTrack(makeTrack(title: "C", artist: "Başka", album: "Ayrı"))

        XCTAssertEqual(store.albums.count, 2)
        let neon = store.albums.first { $0.title == "Neon" }
        XCTAssertEqual(neon?.tracks.count, 2)
    }

    func testTimeFormatting() {
        XCTAssertEqual(TimeFormat.clock(0), "0:00")
        XCTAssertEqual(TimeFormat.clock(65), "1:05")
        XCTAssertEqual(TimeFormat.clock(3725), "1:02:05")
        XCTAssertEqual(TimeFormat.total(3600), "1 sa 0 dk")
    }
}
