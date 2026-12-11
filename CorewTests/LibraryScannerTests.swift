import XCTest
@testable import Corew

final class LibraryScannerTests: XCTestCase {
    private var root: URL!

    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("corew-scan-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        if let root {
            try? FileManager.default.removeItem(at: root)
        }
    }

    @discardableResult
    private func createFile(_ relative: String) throws -> URL {
        let url = root.appendingPathComponent(relative)
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        FileManager.default.createFile(atPath: url.path, contents: Data([0x00]))
        return url
    }

    func testFindsAudioFilesIncludingSubfolders() throws {
        try createFile("first.mp3")
        try createFile("Album/second.m4a")
        try createFile("cover.jpg")

        let found = LibraryScanner.untrackedFiles(in: root, known: [])

        XCTAssertEqual(
            found.map { LibraryScanner.relativePath(for: $0, in: root) },
            ["Album/second.m4a", "first.mp3"]
        )
    }

    func testSkipsFilesThatAlreadyHaveTracks() throws {
        try createFile("first.mp3")
        try createFile("second.mp3")

        let found = LibraryScanner.untrackedFiles(in: root, known: ["first.mp3"])

        XCTAssertEqual(found.map(\.lastPathComponent), ["second.mp3"])
    }

    func testRecognisesSupportedExtensions() throws {
        for name in ["a.MP3", "b.flac", "c.wav", "d.m4a", "e.mov"] {
            try createFile(name)
        }
        try createFile("notes.txt")
        try createFile("cover.jpg")

        XCTAssertEqual(LibraryScanner.untrackedFiles(in: root, known: []).count, 5)
    }

    func testAddingTracksSavesOneSnapshot() throws {
        let snapshot = root.appendingPathComponent("library.json")
        let store = LibraryStore(snapshotURL: snapshot)
        store.addTracks([
            Track(title: "Bir", fileName: "bir.mp3"),
            Track(title: "İki", fileName: "iki.mp3")
        ])

        XCTAssertTrue(FileManager.default.fileExists(atPath: snapshot.path))

        let reloaded = LibraryStore(snapshotURL: snapshot)
        XCTAssertEqual(reloaded.tracks.map(\.title), ["Bir", "İki"])
    }
}
