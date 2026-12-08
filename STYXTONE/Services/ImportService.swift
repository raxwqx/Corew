import AVFoundation
import Foundation

final class ImportService: ObservableObject {
    @Published var isImporting = false
    @Published var progress: Double = 0
    @Published var currentFile = ""
    @Published var importedCount = 0
    @Published var failedCount = 0
    @Published var errorMessage: String?

    func importFiles(_ urls: [URL], into store: LibraryStore) async {
        guard !urls.isEmpty else { return }

        await MainActor.run {
            self.isImporting = true
            self.progress = 0
            self.importedCount = 0
            self.failedCount = 0
            self.errorMessage = nil
        }

        for (index, url) in urls.enumerated() {
            await MainActor.run {
                self.currentFile = url.lastPathComponent
            }

            do {
                let track = try await Task.detached(priority: .userInitiated) {
                    try await Self.prepare(url: url)
                }.value

                await MainActor.run {
                    store.addTrack(track)
                    self.importedCount += 1
                    self.progress = Double(index + 1) / Double(urls.count)
                }
            } catch {
                await MainActor.run {
                    self.failedCount += 1
                    self.errorMessage = "\(url.lastPathComponent): \(error.localizedDescription)"
                    self.progress = Double(index + 1) / Double(urls.count)
                }
            }
        }

        await MainActor.run {
            self.isImporting = false
            self.currentFile = ""
        }
    }

    // MARK: - Preparation

    private static func prepare(url: URL) async throws -> Track {
        LibraryPaths.prepare()

        let accessed = url.startAccessingSecurityScopedResource()
        defer {
            if accessed {
                url.stopAccessingSecurityScopedResource()
            }
        }

        let source = AVURLAsset(url: url)
        let draft = await MetadataReader.read(url: url)
        let baseName = UUID().uuidString

        let hasVideo = !source.tracks(withMediaType: .video).isEmpty
        let destination: URL

        if hasVideo {
            let audioURL = LibraryPaths.musicDirectory
                .appendingPathComponent(baseName + ".m4a")
            do {
                try await exportAudio(from: source, to: audioURL)
                destination = audioURL
            } catch {
                try? FileManager.default.removeItem(at: audioURL)
                let fileExtension = url.pathExtension.isEmpty
                    ? "mp4"
                    : url.pathExtension.lowercased()
                let fallback = LibraryPaths.musicDirectory
                    .appendingPathComponent(baseName + "." + fileExtension)
                try copy(url, to: fallback)
                destination = fallback
            }
        } else {
            let fileExtension = url.pathExtension.isEmpty
                ? "m4a"
                : url.pathExtension.lowercased()
            let copyURL = LibraryPaths.musicDirectory
                .appendingPathComponent(baseName + "." + fileExtension)
            try copy(url, to: copyURL)
            destination = copyURL
        }

        var artworkFileName: String?
        if let data = draft.artworkData, !data.isEmpty {
            let candidate = UUID().uuidString + ".jpg"
            let artworkURL = LibraryPaths.artworkDirectory
                .appendingPathComponent(candidate)
            do {
                try data.write(to: artworkURL, options: .atomic)
                artworkFileName = candidate
            } catch {
                artworkFileName = nil
            }
        }

        return Track(
            title: draft.title,
            artist: draft.artist,
            album: draft.album,
            duration: draft.duration,
            fileName: destination.lastPathComponent,
            artworkFileName: artworkFileName
        )
    }

    private static func copy(_ source: URL, to destination: URL) throws {
        do {
            try FileManager.default.copyItem(at: source, to: destination)
        } catch {
            try? FileManager.default.removeItem(at: destination)
            throw error
        }
    }

    private static func exportAudio(from asset: AVAsset, to url: URL) async throws {
        guard let session = AVAssetExportSession(
            asset: asset,
            presetName: AVAssetExportPresetAppleM4A
        ) else {
            throw ImportError.audioExportUnavailable
        }

        session.outputURL = url
        session.outputFileType = .m4a
        session.shouldOptimizeForNetworkUse = false

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            session.exportAsynchronously {
                continuation.resume()
            }
        }

        guard session.status == .completed else {
            throw session.error ?? ImportError.audioExportFailed
        }
    }
}

enum ImportError: LocalizedError {
    case audioExportUnavailable
    case audioExportFailed

    var errorDescription: String? {
        switch self {
        case .audioExportUnavailable:
            return "Bu dosyanın sesi çıkarılamadı."
        case .audioExportFailed:
            return "Ses dönüştürme başarısız oldu."
        }
    }
}
