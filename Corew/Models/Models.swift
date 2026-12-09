import Foundation

struct Track: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var title: String
    var artist: String
    var album: String
    var duration: Double
    var fileName: String
    var artworkFileName: String?
    var addedAt: Date
    var isFavorite: Bool
    var playCount: Int
    var lastPlayedAt: Date?

    init(
        id: UUID = UUID(),
        title: String,
        artist: String = "Bilinmeyen Sanatçı",
        album: String = "Bilinmeyen Albüm",
        duration: Double = 0,
        fileName: String,
        artworkFileName: String? = nil,
        addedAt: Date = Date(),
        isFavorite: Bool = false,
        playCount: Int = 0,
        lastPlayedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.album = album
        self.duration = duration
        self.fileName = fileName
        self.artworkFileName = artworkFileName
        self.addedAt = addedAt
        self.isFavorite = isFavorite
        self.playCount = playCount
        self.lastPlayedAt = lastPlayedAt
    }

    /// Custom decoding keeps libraries created by 0.1.0 readable: those
    /// snapshots have no play history, so the new fields fall back to zero.
    private enum CodingKeys: String, CodingKey {
        case id, title, artist, album, duration, fileName, artworkFileName
        case addedAt, isFavorite, playCount, lastPlayedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        artist = try container.decodeIfPresent(String.self, forKey: .artist)
            ?? LocalizationManager.shared.t("metadata.unknownArtist")
        album = try container.decodeIfPresent(String.self, forKey: .album)
            ?? LocalizationManager.shared.t("metadata.unknownAlbum")
        duration = try container.decodeIfPresent(Double.self, forKey: .duration) ?? 0
        fileName = try container.decode(String.self, forKey: .fileName)
        artworkFileName = try container.decodeIfPresent(String.self, forKey: .artworkFileName)
        addedAt = try container.decodeIfPresent(Date.self, forKey: .addedAt) ?? Date()
        isFavorite = try container.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
        playCount = try container.decodeIfPresent(Int.self, forKey: .playCount) ?? 0
        lastPlayedAt = try container.decodeIfPresent(Date.self, forKey: .lastPlayedAt)
    }

    var fileURL: URL {
        LibraryPaths.musicDirectory.appendingPathComponent(fileName)
    }

    var artworkURL: URL? {
        artworkFileName.map { LibraryPaths.artworkDirectory.appendingPathComponent($0) }
    }
}

struct Playlist: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var name: String
    var trackIDs: [UUID]
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        trackIDs: [UUID] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.trackIDs = trackIDs
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

struct LibrarySnapshot: Codable, Sendable {
    var version: Int
    var tracks: [Track]
    var playlists: [Playlist]

    init(version: Int = 1, tracks: [Track] = [], playlists: [Playlist] = []) {
        self.version = version
        self.tracks = tracks
        self.playlists = playlists
    }
}

struct AlbumGroup: Identifiable, Hashable {
    let id: String
    let title: String
    let artist: String
    let tracks: [Track]

    var artworkURL: URL? { tracks.first?.artworkURL }
    var duration: Double { tracks.reduce(0) { $0 + $1.duration } }
    var newest: Date { tracks.map(\.addedAt).max() ?? .distantPast }
}

struct ArtistGroup: Identifiable, Hashable {
    let id: String
    let name: String
    let tracks: [Track]

    var artworkURL: URL? { tracks.first?.artworkURL }
}
