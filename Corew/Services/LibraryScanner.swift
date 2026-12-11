import Combine
import Foundation

/// Picks up audio files that were copied straight into `Documents/Music` — with the
/// Files app, Finder or a USB cable — and registers them as library tracks.
///
/// The import sheet copies every file to a fresh UUID name and records it in
/// `library.json`. Files dropped into the folder skip that step, so without this
/// scanner the library would never see them.
final class LibraryScanner: ObservableObject {
    static let audioExtensions: Set<String> = [
        "mp3", "m4a", "aac", "alac", "wav", "aiff", "aif", "flac", "caf", "mp4", "mov", "m4v"
    ]

    @Published private(set) var isScanning = false
    @Published private(set) var addedCount = 0

    func scan(into store: LibraryStore) async {
        guard !isScanning else { return }

        let known = Set(store.tracks.map(\.fileName))
        let pending = Self.untrackedFiles(in: LibraryPaths.musicDirectory, known: known)
        guard !pending.isEmpty else { return }

        await MainActor.run {
            self.isScanning = true
            self.addedCount = 0
        }

        var found: [Track] = []
        for url in pending {
            found.append(await Self.makeTrack(for: url))
        }

        await MainActor.run {
            store.addTracks(found)
            self.addedCount = found.count
            self.isScanning = false
        }
    }

    // MARK: - Discovery

    /// Every audio file inside `root`, including subfolders, that is not already
    /// represented by a track. Paths are relative to `root`, which is what
    /// `Track.fileName` stores.
    static func untrackedFiles(in root: URL, known: Set<String>) -> [URL] {
        let manager = FileManager.default
        guard let enumerator = manager.enumerator(
            at: root,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        ) else {
            return []
        }

        var result: [URL] = []
        for case let url as URL in enumerator {
            guard audioExtensions.contains(url.pathExtension.lowercased()) else { continue }
            let values = try? url.resourceValues(forKeys: [.isRegularFileKey])
            guard values?.isRegularFile == true else { continue }
            guard !known.contains(relativePath(for: url, in: root)) else { continue }
            result.append(url)
        }

        return result.sorted {
            $0.path.localizedStandardCompare($1.path) == .orderedAscending
        }
    }

    static func relativePath(for url: URL, in root: URL) -> String {
        let rootPath = root.standardizedFileURL.path
        let path = url.standardizedFileURL.path
        guard path.hasPrefix(rootPath + "/") else {
            return url.lastPathComponent
        }
        return String(path.dropFirst(rootPath.count + 1))
    }

    // MARK: - Track creation

    static func makeTrack(for url: URL) async -> Track {
        let draft = await MetadataReader.read(url: url)

        var artworkFileName: String?
        if let data = draft.artworkData, !data.isEmpty {
            let candidate = UUID().uuidString + ".jpg"
            let artworkURL = LibraryPaths.artworkDirectory
                .appendingPathComponent(candidate)
            if (try? data.write(to: artworkURL, options: .atomic)) != nil {
                artworkFileName = candidate
            }
        }

        return Track(
            title: draft.title,
            artist: draft.artist,
            album: draft.album,
            duration: draft.duration,
            fileName: relativePath(for: url, in: LibraryPaths.musicDirectory),
            artworkFileName: artworkFileName
        )
    }
}
