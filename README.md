<p align="center">
  <img src="docs/assets/banner.png" alt="Corew — local-first music player" width="100%">
</p>

<h3 align="center">Your music. Offline. Yours.</h3>

<p align="center">
  A black-and-silver, Spotify-style music player for iPhone that plays the files you own —
  with no ads, no account, no tracking and no network code.
</p>

<p align="center">
  <a href="#screenshots">Screenshots</a> ·
  <a href="#features">Features</a> ·
  <a href="#design-language">Design</a> ·
  <a href="#quick-start">Quick start</a> ·
  <a href="#install-with-trollstore">Install</a> ·
  <a href="#import-your-own-music">Import</a> ·
  <a href="README.tr.md">Türkçe</a>
</p>

<p align="center">
  <a href="https://github.com/raxwqx/Corew/actions/workflows/ios.yml">
    <img src="https://img.shields.io/badge/build-Actions-C9CDD4?style=flat-square&labelColor=111114&logo=github&logoColor=050506" alt="Build with GitHub Actions">
  </a>
  <a href="https://github.com/raxwqx/Corew/actions/workflows/screenshot.yml">
    <img src="https://img.shields.io/badge/screenshots-automated-AEB4BD?style=flat-square&labelColor=111114&logo=github&logoColor=050506" alt="Automated screenshots">
  </a>
  <img src="https://img.shields.io/badge/iOS-15.0%2B-F2F4F7?style=flat-square&labelColor=111114&logo=apple&logoColor=050506" alt="iOS 15+">
  <img src="https://img.shields.io/badge/TrollStore-ready-AEB4BD?style=flat-square&labelColor=111114" alt="Installable with TrollStore">
  <img src="https://img.shields.io/badge/Apple%20ID-not%20required-C9CDD4?style=flat-square&labelColor=111114" alt="No Apple ID required with TrollStore">
  <img src="https://img.shields.io/badge/Swift-5.0-C9CDD4?style=flat-square&labelColor=111114&logo=swift&logoColor=050506" alt="Swift 5">
  <img src="https://img.shields.io/badge/UI-SwiftUI-AEB4BD?style=flat-square&labelColor=111114&logo=swift&logoColor=050506" alt="SwiftUI">
  <img src="https://img.shields.io/badge/license-MIT-C9CDD4?style=flat-square&labelColor=111114" alt="MIT">
</p>

---

Corew is a **local-first music player** for iPhone 7 and every iPhone running iOS 15 or
newer. It imports audio you already own — your own YouTube uploads, purchased tracks or
Creative Commons files — and plays them offline with a fast, tactile, Spotify-inspired
interface.

There is no catalog, no login screen, no recommendation engine and no analytics. The app
contains **zero networking code**. Your library lives in a JSON file inside the app's
Documents folder and never leaves the device.

> **Status:** `0.2.1` — daily-driver offline listening, now with a settings tab, a
> three-language interface (Türkçe · English · Русский), a sleep timer, a queue view, a
> most-played shelf and automatic pickup of music dropped into the app's folder. Built and
> tested on every push. Installs **permanently with
> [TrollStore](#install-with-trollstore)** — no Apple ID, no 2FA, no 7-day limit — or with a
> free Apple ID through AltStore/Sideloadly, where the signature must be refreshed every
> 7 days.

## What’s new in 0.2.1

- **Folder pickup** — copy audio files into **Files → On My iPhone → Corew → Music** (or
  a subfolder) and they appear in the library on the next launch. No import sheet needed.
- **One save per scan** — every discovered track is added to a single `library.json`
  write, so a 60-song folder does not thrash the disk.

## What’s new in 0.2.0

- **Settings tab** — one place for language, sleep timer, library statistics, import
  guidance, privacy and a library reset.
- **Türkçe · English · Русский** — the whole interface is localised, with correct plural
  forms in English and Russian. Choose *System* to follow the iPhone, or switch instantly
  inside the app.
- **Sleep timer** — stop playback after 15, 30, 45 or 60 minutes, or at the end of the
  current track. Works from the player menu and Settings.
- **Queue view** — see what is coming next, tap any track to jump straight to it.
- **Most played** — Corew now records play counts and shows a *Most played* shelf on Home.
- **Buttery transitions** — a sliding metallic tab pill, matched-geometry filter highlight
  and cross-fades between tabs, search states and library filters.

## Contents

- [What’s new in 0.2.1](#whats-new-in-021)
- [What’s new in 0.2.0](#whats-new-in-020)
- [Why Corew](#why-corew)
- [Screenshots](#screenshots)
- [Features](#features)
- [Languages](#languages)
- [Design language](#design-language)
- [How it works](#how-it-works)
- [Requirements](#requirements)
- [Quick start](#quick-start)
- [Build & test](#build--test)
- [CI/CD and the unsigned IPA](#cicd-and-the-unsigned-ipa)
- [Install with TrollStore](#install-with-trollstore)
- [Install with a free Apple ID](#install-with-a-free-apple-id)
- [Import your own music](#import-your-own-music)
- [Supported files](#supported-files)
- [Data & privacy](#data--privacy)
- [Project structure](#project-structure)
- [Testing](#testing)
- [Roadmap](#roadmap)
- [FAQ](#faq)
- [Legal](#legal)
- [Contributing](#contributing)
- [License](#license)

## Why Corew

Most music apps are streaming services wearing a player costume. Corew takes the opposite
approach: **the library is yours, the player is local, and nothing is rented**.

- **You own the files.** Import an album once and it plays on a plane, in a tunnel, or
  with the SIM card removed.
- **You own the metadata.** Title, artist, album and artwork are read from the file itself,
  not from a server.
- **You own the experience.** No ads between tracks, no autoplay upsell, no account
  deletion risk, no "this song is no longer available".
- **You own the privacy.** No analytics SDK, no crash reporter, no network permissions in
  the app's code path.

Corew is intentionally small. The whole app is a handful of SwiftUI views, one JSON store,
one AVPlayer wrapper and one import pipeline.

## Screenshots

> Captured on an iPhone SE (3rd generation) simulator — the same 750 × 1334 canvas as
> iPhone 7 — using Corew's built-in demo mode.

| Home | Search | Now Playing |
| :---: | :---: | :---: |
| <img src="docs/screenshots/en/home.png" width="230" alt="Home screen"> | <img src="docs/screenshots/en/search.png" width="230" alt="Search screen"> | <img src="docs/screenshots/en/player.png" width="230" alt="Now playing screen"> |
| Greeting, quick access, recent and most-played tracks, playlists and albums. | Local search plus genre-style shortcuts into the library. | Blurred artwork glow, metallic controls and scrubbing. |

| Library | Import | Search results |
| :---: | :---: | :---: |
| <img src="docs/screenshots/en/library.png" width="230" alt="Library screen"> | <img src="docs/screenshots/en/import.png" width="230" alt="Import screen"> | <img src="docs/screenshots/en/results.png" width="230" alt="Search results"> |
| Songs, albums, artists and playlists in one segmented view. | Three-step guide from YouTube Studio to the device. | Instant results by title, artist or album. |

<p align="center">
  <img src="docs/screenshots/en/settings.png" width="230" alt="Settings screen with language picker">
  <br/>
  <sub><b>Settings</b> — language, sleep timer, library stats and privacy in one place.</sub>
</p>

## Features

### Listening

- **AVPlayer-based engine** with a real queue, next/previous, seek, shuffle and repeat
  (off / all / one).
- **Background audio** — playback continues when the app is backgrounded or the screen is
  locked.
- **Lock-screen and Control Center controls** — artwork, title, artist, elapsed time and
  remote commands are published through `MPNowPlayingInfoCenter`.
- **Mini player** that follows you across every tab, with a tap to open the full-screen
  player.
- **Queue view** — browse the upcoming tracks and jump to any of them.
- **Sleep timer** — pause after 15/30/45/60 minutes or at the end of the current track.
- **Scrubbing** with a live silver thumb and monospaced time labels.
- **Video-aware playback** — a downloaded MP4/MOV plays after its audio track is extracted
  to `.m4a` during import.

### Library

- **Import from Files** with multi-select support through the system document picker.
- **Folder pickup** — audio files copied into **Files → On My iPhone → Corew → Music**
  (or a subfolder) show up on the next launch, so a whole folder can be dropped in at once.
- **Metadata and artwork extraction** from ID3/iTunes atoms using AVFoundation.
- **Graceful fallback** — missing tags become the filename, missing artwork becomes a
  generated metallic placeholder.
- **Songs, albums, artists and playlists** grouped automatically.
- **Favourites** with a heart that persists across launches.
- **Playlists** — create, rename, delete, add and remove tracks.
- **Most played** — play counts and a Home shelf built from your own listening history.
- **Local search** across title, artist and album, case-insensitive.
- **Settings tab** with language, sleep timer, track count, playlist count, total duration,
  disk usage, import guidance, privacy notes and a library reset.
- **Library reset** that removes copied files, artwork and the JSON snapshot.

### Engineering

- **iOS 15 compatible by design** — no `NavigationStack`, no SwiftData, no
  `ContentUnavailableView`, no `ShareLink`, no `Grid`.
- **XcodeGen** — the `.xcodeproj` is generated from `project.yml`, so merges never fight
  over `project.pbxproj`.
- **GitHub Actions CI** — tests on an iPhone simulator and an unsigned IPA on every
  push.
- **Screenshot automation** — a demo mode seeds fictional tracks and captures the app
  screens without a Mac.
- **18 unit tests** covering persistence, search, albums, favourites, playlists, play
  history, folder scanning and formatting.
- **No third-party dependencies** — SwiftUI, AVFoundation, MediaPlayer and UIKit only.

## Languages

The interface ships in three languages and can follow the iPhone automatically:

| Language | Code | Notes |
| --- | :---: | --- |
| Türkçe | `tr` | Default development language; no plural suffix after numbers |
| English | `en` | Singular/plural forms (“1 song”, “12 songs”) |
| Русский | `ru` | Full Russian plural rules (трек · трека · треков) |
| System | — | Follows the iPhone language, falling back to English |

Switch in **Settings → Dil / Language**. The change applies immediately — no restart,
no reload and no lost playback.

## Design language

<img src="docs/assets/icon.png" align="right" width="150" alt="Corew app icon">

**Black metal, silver light.** Corew's interface is built from layered near-black
surfaces, brushed-silver gradients, hairline strokes and a single bright accent: the
music itself.

The app icon is a silver **C** cut from brushed metal, framed by vinyl-like rings and a
thin diagonal vein. It is generated from code by [`scripts/make_icon.py`](scripts/make_icon.py),
so the 1024 × 1024 master can be rebuilt at any time.

| Token | Hex | Role |
| --- | --- | --- |
| `background` | `#050506` | App canvas, deep black |
| `surface` | `#111114` | Cards, pills, mini player |
| `surfaceElevated` | `#1A1A1F` | Active rows and menus |
| `silver` | `#C9CDD4` | Default icon and control tint |
| `silverBright` | `#F2F4F7` | Active state, highlights |
| `silverDim` | `#7A7F88` | Secondary text, inactive controls |
| `stroke` | `#FFFFFF14` | 1 px glass borders |
| `danger` | `#FF5A5A` | Destructive actions only |

**Typography.** The UI uses Apple's system typeface (SF Pro) so it feels native on every
iPhone. Large titles are bold and tight, metadata is small and quiet, and every duration
uses monospaced digits so the numbers do not jitter during playback. Uppercase micro-labels
such as `ŞİMDİ ÇALIYOR` use wide tracking for a precision-instrument feel.

**Motion.** Buttons scale to `0.96` and fade slightly when pressed, light haptics accompany
transport controls, and artwork casts a blurred, colour-matched glow behind the full-screen
player. Tabs and library filters use a matched-geometry metallic pill that glides between
selections, while page, search and filter changes cross-fade with a subtle scale. The
metallic gradient is layered from four silver stops, never a flat grey.

## How it works

```mermaid
flowchart LR
    A[Files / iCloud Drive] --> B[ImportService]
    B --> C{Has video track?}
    C -- yes --> D[AVAssetExportSession<br/>audio-only .m4a]
    C -- no --> E[Copy original audio]
    D --> F[MetadataReader<br/>title · artist · album · artwork]
    E --> F
    F --> G[LibraryStore<br/>library.json]
    G --> H[SwiftUI views]
    H --> I[PlayerEngine<br/>AVPlayer + queue]
    I --> J[Lock screen<br/>Control Center]
```

| Layer | Responsibility |
| --- | --- |
| `ImportService` | Security-scoped file access, video → audio export, file copy, error reporting |
| `MetadataReader` | Async AVAsset metadata and embedded artwork loading |
| `LibraryStore` | In-memory library, search, groups, playlists, JSON persistence |
| `PlayerEngine` | Queue, playback state, shuffle/repeat, remote commands, now-playing info |
| `ArtworkCache` | Decoded artwork cache shared by rows, cards and the player |
| `Theme` | Colours, metallic gradients, button style, time formatting |

The library snapshot is plain JSON with ISO-8601 dates and sorted keys, which makes it
easy to inspect, back up or migrate.

## Requirements

| Item | Value |
| --- | --- |
| Device | iPhone 7 or any iPhone |
| iOS | **15.0 – 15.8.8** supported (newer iOS works too) |
| Build machine | macOS + Xcode, **or** GitHub Actions (no Mac required) |
| Project generator | [XcodeGen](https://github.com/yonaskolb/XcodeGen) |
| Language | Swift 5 / SwiftUI |
| Installation | **TrollStore** — permanent, no Apple ID, no expiry (iOS 14.0–16.6.1 / 17.0) |
| Installation (alternative) | Free Apple ID via AltStore or Sideloadly — 7-day signature |
| Dependencies | None |

## Quick start

```bash
git clone https://github.com/raxwqx/Corew.git
cd Corew

brew install xcodegen
xcodegen generate

open Corew.xcodeproj
```

In Xcode choose the **Corew** scheme, pick an iPhone simulator and press **Run**.

> The generated `Corew.xcodeproj` is intentionally ignored by git. Run `xcodegen generate`
> after pulling changes to `project.yml` or adding files.

## Build & test

```bash
# Generate the project
xcodegen generate

# Run the unit tests on a simulator
# (use any iPhone simulator from `xcodebuild -showdestinations`)
xcodebuild \
  -project Corew.xcodeproj \
  -scheme Corew \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO \
  test

# Build for a real device (unsigned)
xcodebuild \
  -project Corew.xcodeproj \
  -scheme Corew \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  build
```

## CI/CD and the unsigned IPA

Two GitHub Actions workflows keep the project honest without a local Mac:

| Workflow | Trigger | Output |
| --- | --- | --- |
| [`ios.yml`](.github/workflows/ios.yml) | push, pull request, manual | Runs 18 tests on an available iPhone simulator, builds an unsigned IPA, uploads `Corew-unsigned-ipa` |
| [`screenshot.yml`](.github/workflows/screenshot.yml) | manual | Builds the app, launches the demo library and captures the app screens as `corew-screenshots` |

To download the latest IPA:

1. Open **Actions → iOS → latest run**.
2. Scroll to **Artifacts** and download **Corew-unsigned-ipa**.
3. Unzip it to get `Corew-unsigned.ipa`.

The artifact is unsigned on purpose: TrollStore installs it exactly as-is, and Apple-ID
setups sign it on your machine. No certificates, provisioning profiles or secrets are
stored in the repository.

## Install with TrollStore

**No Apple ID, no 2FA, no 7-day limit.** TrollStore signs the app on the device itself with
a permanent certificate, so Corew keeps working until you delete it.

TrollStore 2 supports iOS **14.0 – 16.6.1 and 17.0** (a few 14.x builds need a patcher).
Check <https://github.com/opa334/TrollStore> for your exact iOS version.

1. Download `Corew-unsigned.ipa` from the
   [latest release](https://github.com/raxwqx/Corew/releases/latest), or open the direct
   link on the iPhone:
   <https://github.com/raxwqx/Corew/releases/latest/download/Corew-unsigned.ipa>
2. Open **TrollStore** and tap **+** (*Install IPA File*), then pick the downloaded file.
   Or: **Files → On My iPhone → Downloads → `Corew-unsigned.ipa` → Share → TrollStore**.
3. Tap **Install** / **Install Permanently**. The app appears on the home screen.
4. Launch Corew and import your files.

Notes:

- **Do not sign the IPA first.** TrollStore installs the unsigned file exactly as shipped
  and applies its own entitlements; there is no developer certificate to trust in
  **Settings**.
- **Updating keeps your library.** Install the new IPA over the old app — the bundle
  identifier stays `app.styx.corew`, so the Documents folder survives.
- If the share sheet does not list TrollStore, TrollStore is not installed on that device
  yet; install it first (see its repository for the supported exploits).

## Install with a free Apple ID

You need a Linux, Windows or macOS computer with a USB cable, plus a free Apple ID.
Detailed instructions, including AltServer-Linux and Sideloadly, are in
[`docs/INSTALL.md`](docs/INSTALL.md).

**Short version:**

1. Download `Corew-unsigned.ipa` from the
   [latest release](https://github.com/raxwqx/Corew/releases/latest).
2. Install **AltStore** (via AltServer-Linux) or **Sideloadly** on your computer.
3. Connect the iPhone, trust the computer, sign the IPA with your Apple ID.
4. On the iPhone open **Settings → General → VPN & Device Management** and trust the
   developer certificate.
5. Launch Corew and import your files.
6. Re-sign every **7 days** — this is a free-Apple-ID limitation, not an app limitation.
   Install with TrollStore instead to avoid it.

Either way, the app is visible in **Files → On My iPhone → Corew**, so you can drop music
directly into its folder without using the import sheet.

## Import your own music

Corew never downloads anything. Export your own uploads from YouTube Studio, then import
the original file.

1. Open <https://studio.youtube.com> and sign in.
2. Go to **Content**.
3. Hover one of **your own** uploads → **⋮ → Download**.
4. Choose the original quality and save the file to **Files** or **iCloud Drive**
   (AirDrop, iCloud, USB or a browser download all work).
5. In Corew tap **+** (or **Müzik ekle**) → **Dosya seç**.
6. Select one or more files and wait for the progress bar.
7. The track appears in **Kitaplık → Şarkılar** and plays offline immediately.

If the Download option is missing, request **Google Takeout → YouTube and YouTube Music**;
your own uploads are included in the archive.

Only import content **you uploaded or own**. See [Legal](#legal).

## Supported files

| Kind | Formats | What Corew does |
| --- | --- | --- |
| Audio | MP3, M4A/AAC, ALAC, WAV, AIFF, FLAC, CAF | Copies the file into the app and plays it with AVPlayer |
| Video | MP4, MOV, M4V | Extracts the audio track to a small `.m4a`; falls back to copying the original |
| Not supported | WebM/Opus, OGG/Vorbis, DRM-protected files | Convert to M4A or MP3 before importing |

Embedded metadata is read when present. If the file has no title, artist, album or
artwork, Corew falls back to the filename and a metallic placeholder.

## Data & privacy

Everything stays on the device:

```
Documents/
  Music/           copied audio files
  Artwork/         extracted cover images
  library.json     tracks, playlists, favourites, timestamps
```

- **No networking code** — the app never creates a URL session.
- **No analytics, ads, accounts or third-party SDKs.**
- **No cloud sync** — backup is your choice via Finder, iCloud Backup or the Files app.
- **Deleting a track** removes the copied audio file, its artwork and playlist references.
- **Resetting the library** removes all of the above and the JSON snapshot.

Because `UIFileSharingEnabled` is on, you can inspect and back up the folder from Finder or
the Files app.

## Project structure

```
Corew/
  App/            Entry point, root tabs, router, mini player
  Models/         Track, Playlist, AlbumGroup, ArtistGroup, snapshot
  Services/       LibraryStore, ImportService, MetadataReader, PlayerEngine,
                  ArtworkCache, LibraryPaths, LocalizationManager, DemoMode
  Theme/          Colours, metallic gradients, motion, shared button style, formatting
  Views/          Home, Search, Library, collection and detail screens, player,
                  queue, import sheet, settings
  Resources/      Info.plist, asset catalogue, app icon,
                  tr/en/ru Localizable.strings
CorewTests/       XCTest suite for the library store
docs/
  INSTALL.md      Step-by-step TrollStore, sideloading and YouTube export guide
  assets/         README banner and icon artwork
  screenshots/    Demo-mode screenshots used in this README
scripts/
  make_icon.py    Generates the 1024 × 1024 app icon
  make_banner.py  Generates the README banner
.github/
  workflows/      Build, test, IPA and screenshot automation
project.yml       XcodeGen project definition
```

## Testing

`CorewTests/` contains 18 tests that run on every push:

- adding, persisting and reloading tracks;
- favourite toggling and sorting;
- playlist creation, validation, duplicate prevention, renaming, deletion and removal;
- album grouping;
- case-insensitive search across title, artist and album;
- track removal cleaning up playlist references;
- most-played ordering and play-history timestamps;
- upgrading a 0.1.0 snapshot that has no play history;
- empty-library behaviour and localised time formatting;
- folder scanning: subfolders, supported extensions and already-imported files;
- batch adding tracks with a single snapshot write.

```bash
xcodebuild \
  -project Corew.xcodeproj \
  -scheme Corew \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO \
  test
```

## Roadmap

| Status | Item |
| :---: | --- |
| ✅ | Local library with JSON persistence |
| ✅ | Files import, metadata and artwork extraction |
| ✅ | Playback queue, shuffle, repeat, background audio, lock-screen controls |
| ✅ | Playlists, favourites, albums, artists and local search |
| ✅ | Turkish / English / Russian interface with instant switching |
| ✅ | Settings tab with sleep timer and library dashboard |
| ✅ | Queue view and most-played shelf |
| ✅ | Demo mode and automated screenshot capture |
| ✅ | GitHub Actions tests and unsigned IPA |
| 🔜 | Drag-to-reorder queue |
| 🔜 | Equaliser and playback speed |
| ✅ | Automatic pickup of files dropped into the Corew folder |
| 💡 | Lossless artwork cache and smarter compilation grouping |

## FAQ

<details>
<summary><strong>Is Corew a YouTube Music client?</strong></summary>

No. Corew has no YouTube integration and no networking code. It only plays files you
export yourself from YouTube Studio or already own.
</details>

<details>
<summary><strong>Can I import Spotify or Apple Music downloads?</strong></summary>

No. Those files are DRM-protected and cannot be played outside their apps. Corew supports
DRM-free files that you own.
</details>

<details>
<summary><strong>Can I install Corew with TrollStore?</strong></summary>

Yes, and it is the best option when your iOS version is supported. Download
`Corew-unsigned.ipa` from the latest release, open it with TrollStore and tap **Install**.
TrollStore signs the app permanently on the device: **no Apple ID, no 2FA, no 7-day
refresh and no 3-app limit**. The unsigned IPA is exactly the file TrollStore expects — do
not sign it beforehand.
</details>

<details>
<summary><strong>Why does the app stop opening after 7 days?</strong></summary>

Only free-Apple-ID installs expire: Apple signs them for 7 days, so you re-sign with
AltStore or Sideloadly and your library stays intact. A **TrollStore** install never
expires.
</details>

<details>
<summary><strong>Does it work without internet?</strong></summary>

Yes, permanently. After import, no network connection is needed at all.
</details>

<details>
<summary><strong>Where are my files stored?</strong></summary>

Inside the app's Documents folder (`Music/`, `Artwork/`, `library.json`). You can see it in
**Files → On My iPhone → Corew**.
</details>

<details>
<summary><strong>Does it support FLAC?</strong></summary>

Yes, through AVFoundation on iOS 11+. OGG/Vorbis and WebM/Opus are not supported; convert
them to M4A or MP3 first.
</details>

<details>
<summary><strong>Can I change the app language?</strong></summary>

Yes. Open **Settings → Dil / Language** and choose *System*, *Türkçe*, *English* or
*Русский*. *System* follows the iPhone language, and explicit choices switch instantly
without restarting the app or interrupting playback.
</details>

<details>
<summary><strong>Does the sleep timer keep playing in the background?</strong></summary>

Yes. Playback and the timer both keep running while the app is backgrounded or the screen
is locked; the timer simply pauses playback when it reaches zero.
</details>

<details>
<summary><strong>Can I use it on iOS 16, 17 or 18?</strong></summary>

Yes. The deployment target is iOS 15, and newer versions simply run the same app.
</details>

## Legal

Corew is a **player**, not a downloader or a stream ripper.

- ✅ Your own YouTube uploads, exported from YouTube Studio.
- ✅ Music you purchased and own.
- ✅ Creative Commons, public-domain or otherwise licensed audio.
- ❌ Ripping commercial streams from YouTube Music, Spotify or similar services.
- ❌ In-app search-and-download of copyrighted music.
- ❌ Circumventing DRM.

The app contains no networking code. If you do not own a file, do not import it. You are
responsible for the content you add.

## Contributing

Issues and pull requests are welcome. Please keep the project:

- **iOS 15 compatible** — check availability before using newer APIs.
- **Dependency-free** — standard Apple frameworks only.
- **Local-first** — no networking, analytics or account features.
- **Tested** — run the XCTest suite before opening a PR.
- **Consistent** — follow the existing SwiftUI structure, naming and metallic theme.

For visual changes, run the **Screenshot** workflow and compare every captured screen.

## License

MIT — see [`LICENSE`](LICENSE).

---

<p align="center">
  <sub>Built for people who still own their music.</sub><br/>
  <sub>🇹🇷 Türkçe dokümantasyon: <a href="README.tr.md">README.tr.md</a></sub>
</p>
