# STYX-TONE

A local-first, ad-free music player for iPhone with a black / silver metallic look.

STYX-TONE plays **your own audio files** — songs you uploaded to YouTube, bought, or
downloaded under a free licence. It never streams from YouTube, never shows ads, and
never asks for an account.

> **Working title.** STYX-TONE is the current name; it can be changed before release.

---

## Highlights

- **Offline by design** — files are copied into the app's Documents folder.
- **No ads, no tracking, no account** — nothing leaves the device.
- **Spotify-style layout** — home, search, library, mini player and full-screen player.
- **Black / silver metallic theme** — glass panels, metallic gradients, dark UI.
- **Background audio & lock-screen controls** — play, pause, next, previous, seek.
- **Playlists & favourites** — create, rename, delete, add or remove songs.
- **Local search** — title, artist and album.
- **Import from Files** — multi-select audio files through the system document picker.

## Requirements

| Item | Value |
| --- | --- |
| Device | iPhone 7 (or any iPhone on iOS 15+) |
| iOS | 15.0 – 15.8.8 supported |
| Build machine | macOS with Xcode **or** GitHub Actions (no Mac required) |
| Signing | Free Apple ID via AltStore / Sideloadly |

The project avoids iOS 16+ APIs on purpose: no `NavigationStack`, no SwiftData, no
`ContentUnavailableView`, no `ShareLink`, no `Grid`.

## Legal note

STYX-TONE is a **player**, not a downloader.

- ✅ Your own YouTube uploads (exported as originals from YouTube Studio)
- ✅ Music you purchased and own
- ✅ Creative Commons / public-domain audio
- ❌ Ripping commercial streams from YouTube Music, Spotify or similar services
- ❌ In-app search-and-download of copyrighted songs

The app has no networking code at all. If you do not own a file, do not import it.

## Build

The Xcode project is generated, not committed.

```bash
brew install xcodegen
xcodegen generate
open STYXTONE.xcodeproj
```

Or let GitHub Actions do it: every push to `main` runs the tests on an iOS simulator
and uploads an **unsigned IPA** as a workflow artifact.

```bash
xcodebuild \
  -project STYXTONE.xcodeproj \
  -scheme STYXTONE \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO \
  test
```

## Install on iPhone (no Mac needed)

1. Download `STYX-TONE-unsigned.ipa` from the latest GitHub Actions run.
2. Install **AltStore** (AltServer-Linux) or **Sideloadly** on your computer.
3. Connect the iPhone, sign the IPA with your free Apple ID.
4. On iOS 15.8.8 enable **Settings → General → VPN & Device Management → Trust**.
5. Re-sign every 7 days (free Apple ID limitation).

Detailed steps: [`docs/INSTALL.md`](docs/INSTALL.md).

## Import your own uploads

1. Open **YouTube Studio → Content** on the web.
2. Pick one of your uploads → **⋮ → Download** to get the original file.
3. Save it to **Files** or **iCloud Drive**.
4. In STYX-TONE tap **+ → Dosya seç / Choose files** and select the audio.
5. The file is copied into the app and plays offline, forever.

Video files are accepted too: STYX-TONE extracts the audio track to a small `.m4a`
so a downloaded video does not waste storage.

Metadata (title, artist, album, artwork) is read from the file when present; otherwise
the filename is used.

## Project layout

```
STYXTONE/
  App/          App entry point and root navigation
  Models/       Track, Playlist, AlbumGroup, snapshot
  Services/     Library store, import, metadata, player engine
  Theme/        Colours, metallic gradients, shared styles
  Views/        Home, Search, Library, player, import, settings
  Resources/    Info.plist, asset catalogue, app icon
STYXTONETests/  Unit tests for the library store
project.yml     XcodeGen definition
scripts/        Icon generator
```

## Roadmap

- [x] Local library with JSON persistence
- [x] Import from Files, metadata and artwork extraction
- [x] Playback, queue, shuffle, repeat, lock-screen controls
- [x] Playlists and favourites
- [ ] Drag-to-reorder queue
- [ ] Sleep timer and equaliser
- [ ] Optional lossless / FLAC artwork cache improvements

## Licence

MIT — see [`LICENSE`](LICENSE).

---

🇹🇷 Türkçe dokümantasyon: [`README.tr.md`](README.tr.md)
