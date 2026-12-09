import Foundation
import UIKit

/// Deterministic sample library used only when the app is launched with
/// `-CorewDemo` (and optionally `-CorewScreen <name>`). It keeps the real
/// library untouched and lets CI capture screenshots without a Mac.
enum DemoMode {
    static var isActive: Bool {
        ProcessInfo.processInfo.arguments.contains("-CorewDemo")
    }

    static var screen: String {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-CorewScreen"),
              arguments.indices.contains(index + 1) else {
            return "home"
        }
        return arguments[index + 1]
    }

    static var snapshotURL: URL {
        guard isActive else { return LibraryPaths.snapshotURL }
        return LibraryPaths.dataDirectory.appendingPathComponent("demo-library.json")
    }

    static func seed(into store: LibraryStore) {
        guard isActive, store.tracks.isEmpty else { return }

        LibraryPaths.prepare()
        let audioName = ensureSilentAudio()
        let covers = ensureCovers()

        let entries: [(String, String, String, Double, Int)] = [
            ("Gece Sürüşü", "Nova", "Neon Hours", 214, 0),
            ("Silver Lining", "Aylin", "Neon Hours", 198, 0),
            ("Kayıp Frekans", "Mira", "Derin", 231, 1),
            ("Midnight Glass", "Kaan", "Derin", 205, 1),
            ("Sessiz Şehir", "Nova", "Monochrome", 242, 2),
            ("Afterglow", "Lena", "Monochrome", 187, 2),
            ("Chromium", "Mira", "Metal Works", 223, 3),
            ("Son Tren", "Kaan", "Metal Works", 256, 3),
        ]

        var added: [Track] = []
        for entry in entries {
            let track = Track(
                title: entry.0,
                artist: entry.1,
                album: entry.2,
                duration: entry.3,
                fileName: audioName,
                artworkFileName: covers[entry.4]
            )
            store.addTrack(track)
            added.append(track)
        }

        if let night = store.createPlaylist(name: "Gece sürüşü") {
            [0, 1, 6].forEach { store.add(track: added[$0], to: night) }
        }
        if let focus = store.createPlaylist(name: "Odaklan") {
            [2, 3, 5].forEach { store.add(track: added[$0], to: focus) }
        }
        if let fresh = store.createPlaylist(name: "Yeni keşifler") {
            [4, 7].forEach { store.add(track: added[$0], to: fresh) }
        }

        [1, 5].forEach { index in
            guard store.tracks.indices.contains(index) else { return }
            store.toggleFavorite(store.tracks[index])
        }

        // Give the demo library a believable listening history so the
        // “Most played” shelf is not empty on the marketing screenshots.
        let plays = [5, 3, 7, 1, 4, 2, 6, 2]
        for (index, count) in plays.enumerated() where added.indices.contains(index) {
            for _ in 0..<count {
                store.markPlayed(added[index])
            }
        }
    }

    static func preparePlayerIfNeeded(
        player: PlayerEngine,
        store: LibraryStore,
        router: AppRouter
    ) {
        guard isActive, screen == "player", let first = store.tracks.first else { return }

        player.play(track: first, in: store.tracks)

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            player.seek(to: min(96, player.duration * 0.45))
            router.showNowPlaying = true
        }
    }

    // MARK: - Generated assets

    private static func ensureSilentAudio() -> String {
        let name = "corew-demo.wav"
        let url = LibraryPaths.musicDirectory.appendingPathComponent(name)
        guard !FileManager.default.fileExists(atPath: url.path) else { return name }

        let sampleRate: UInt32 = 8_000
        let seconds: UInt32 = 180
        let dataSize = Int(sampleRate) * Int(seconds) * 2

        var data = Data()
        data.append(contentsOf: Array("RIFF".utf8))
        data.append(littleEndian(36 + UInt32(dataSize)))
        data.append(contentsOf: Array("WAVE".utf8))
        data.append(contentsOf: Array("fmt ".utf8))
        data.append(littleEndian(16))
        data.append(littleEndian16(1))
        data.append(littleEndian16(1))
        data.append(littleEndian(sampleRate))
        data.append(littleEndian(sampleRate * 2))
        data.append(littleEndian16(2))
        data.append(littleEndian16(16))
        data.append(contentsOf: Array("data".utf8))
        data.append(littleEndian(UInt32(dataSize)))
        data.append(Data(count: dataSize))

        try? data.write(to: url, options: .atomic)
        return name
    }

    private static func ensureCovers() -> [String] {
        let specs: [(String, UIColor, UIColor)] = [
            (
                "N",
                UIColor(red: 0.93, green: 0.94, blue: 0.96, alpha: 1),
                UIColor(red: 0.20, green: 0.22, blue: 0.26, alpha: 1)
            ),
            (
                "D",
                UIColor(red: 0.30, green: 0.36, blue: 0.42, alpha: 1),
                UIColor(red: 0.05, green: 0.06, blue: 0.08, alpha: 1)
            ),
            (
                "M",
                UIColor(red: 0.85, green: 0.74, blue: 0.56, alpha: 1),
                UIColor(red: 0.16, green: 0.12, blue: 0.08, alpha: 1)
            ),
            (
                "X",
                UIColor(red: 0.55, green: 0.65, blue: 0.75, alpha: 1),
                UIColor(red: 0.07, green: 0.09, blue: 0.12, alpha: 1)
            ),
        ]

        var names: [String] = []

        for (index, spec) in specs.enumerated() {
            let name = "corew-demo-cover-\(index).png"
            names.append(name)

            let url = LibraryPaths.artworkDirectory.appendingPathComponent(name)
            guard !FileManager.default.fileExists(atPath: url.path) else { continue }

            let format = UIGraphicsImageRendererFormat.default()
            format.scale = 1
            let renderer = UIGraphicsImageRenderer(
                size: CGSize(width: 512, height: 512),
                format: format
            )

            let image = renderer.image { context in
                let cg = context.cgContext

                let colors = [spec.1.cgColor, spec.2.cgColor] as CFArray
                if let gradient = CGGradient(
                    colorsSpace: CGColorSpaceCreateDeviceRGB(),
                    colors: colors,
                    locations: [0, 1]
                ) {
                    cg.drawLinearGradient(
                        gradient,
                        start: .zero,
                        end: CGPoint(x: 512, y: 512),
                        options: []
                    )
                }

                cg.setFillColor(UIColor.white.withAlphaComponent(0.14).cgColor)
                cg.fillEllipse(in: CGRect(x: -90, y: -90, width: 340, height: 340))

                cg.setStrokeColor(UIColor.white.withAlphaComponent(0.22).cgColor)
                cg.setLineWidth(2)
                cg.move(to: CGPoint(x: 84, y: 428))
                cg.addLine(to: CGPoint(x: 428, y: 84))
                cg.strokePath()

                let paragraph = NSMutableParagraphStyle()
                paragraph.alignment = .center

                let attributes: [NSAttributedString.Key: Any] = [
                    .font: roundedFont(size: 220, weight: .black),
                    .foregroundColor: UIColor.white.withAlphaComponent(0.92),
                    .paragraphStyle: paragraph,
                ]

                (spec.0 as NSString).draw(
                    in: CGRect(x: 0, y: 130, width: 512, height: 260),
                    withAttributes: attributes
                )
            }

            try? image.pngData()?.write(to: url, options: .atomic)
        }

        return names
    }

    private static func roundedFont(size: CGFloat, weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        guard let descriptor = base.fontDescriptor.withDesign(.rounded) else {
            return base
        }
        return UIFont(descriptor: descriptor, size: size)
    }

    private static func littleEndian(_ value: UInt32) -> Data {
        var value = value.littleEndian
        return Data(bytes: &value, count: MemoryLayout<UInt32>.size)
    }

    private static func littleEndian16(_ value: UInt16) -> Data {
        var value = value.littleEndian
        return Data(bytes: &value, count: MemoryLayout<UInt16>.size)
    }
}
