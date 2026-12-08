import Foundation

enum LibraryPaths {
    static var documents: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    static var musicDirectory: URL {
        documents.appendingPathComponent("Music", isDirectory: true)
    }

    static var artworkDirectory: URL {
        documents.appendingPathComponent("Artwork", isDirectory: true)
    }

    static var dataDirectory: URL {
        documents.appendingPathComponent("Data", isDirectory: true)
    }

    static var snapshotURL: URL {
        dataDirectory.appendingPathComponent("library.json")
    }

    static func prepare() {
        let manager = FileManager.default
        for directory in [musicDirectory, artworkDirectory, dataDirectory] {
            if !manager.fileExists(atPath: directory.path) {
                try? manager.createDirectory(
                    at: directory,
                    withIntermediateDirectories: true
                )
            }
        }
    }
}
