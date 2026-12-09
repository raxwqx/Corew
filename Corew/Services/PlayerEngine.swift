import AVFoundation
import MediaPlayer
import UIKit

enum RepeatMode: String, CaseIterable {
    case off
    case all
    case one

    var icon: String {
        switch self {
        case .off, .all:
            return "repeat"
        case .one:
            return "repeat.1"
        }
    }
}

final class PlayerEngine: NSObject, ObservableObject {
    @Published private(set) var currentTrack: Track?
    @Published private(set) var isPlaying = false
    @Published private(set) var currentTime: Double = 0
    @Published private(set) var duration: Double = 0
    @Published private(set) var queue: [Track] = []
    @Published private(set) var queueIndex: Int = 0
    @Published var isShuffle = false
    @Published var repeatMode: RepeatMode = .off
    @Published private(set) var sleepTimerRemaining: TimeInterval?
    @Published private(set) var sleepAtEndOfTrack = false

    /// Called whenever a new track starts loading. The root view uses this to
    /// keep play counts and “Most played” up to date.
    var onTrackStarted: ((Track) -> Void)?

    private var player: AVPlayer?
    private var timeObserver: Any?
    private var endObserver: NSObjectProtocol?
    private var sleepTimer: Timer?
    private var sleepEndDate: Date?

    override init() {
        super.init()
        configureSession()
        configureRemoteCommands()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleInterruption(_:)),
            name: AVAudioSession.interruptionNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRouteChange(_:)),
            name: AVAudioSession.routeChangeNotification,
            object: nil
        )
    }

    deinit {
        sleepTimer?.invalidate()
        removeObservers()
        NotificationCenter.default.removeObserver(self)
    }

    private func configureSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [])
        try? session.setActive(true)
    }

    // MARK: - Playback

    func play(track: Track, in tracks: [Track]) {
        queue = tracks.isEmpty ? [track] : tracks
        queueIndex = queue.firstIndex(where: { $0.id == track.id }) ?? 0
        load(track: track, autoplay: true)
    }

    func play(at index: Int) {
        guard queue.indices.contains(index) else { return }
        queueIndex = index
        load(track: queue[index], autoplay: true)
    }

    func togglePlayPause() {
        guard let player else { return }
        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            isPlaying = true
        }
        updateNowPlaying()
        Haptics.light()
    }

    func next() {
        guard !queue.isEmpty else { return }

        if isShuffle, queue.count > 1 {
            var index = queueIndex
            while index == queueIndex {
                index = Int.random(in: 0..<queue.count)
            }
            queueIndex = index
        } else if queueIndex + 1 < queue.count {
            queueIndex += 1
        } else if repeatMode == .all {
            queueIndex = 0
        } else {
            player?.pause()
            isPlaying = false
            currentTime = 0
            updateNowPlaying()
            return
        }

        load(track: queue[queueIndex], autoplay: true)
    }

    func previous() {
        guard !queue.isEmpty else { return }

        if currentTime > 3 {
            seek(to: 0)
            return
        }

        if queueIndex > 0 {
            queueIndex -= 1
        } else {
            queueIndex = queue.count - 1
        }

        load(track: queue[queueIndex], autoplay: true)
    }

    func seek(to time: Double) {
        guard let player else { return }
        let clamped = max(0, min(time, duration))
        player.seek(
            to: CMTime(seconds: clamped, preferredTimescale: 600),
            toleranceBefore: .zero,
            toleranceAfter: .zero
        )
        currentTime = clamped
        updateNowPlaying()
    }

    func cycleRepeat() {
        switch repeatMode {
        case .off:
            repeatMode = .all
        case .all:
            repeatMode = .one
        case .one:
            repeatMode = .off
        }
        Haptics.light()
    }

    // MARK: - Sleep timer

    func startSleepTimer(minutes: Int) {
        cancelSleepTimer()
        let total = TimeInterval(max(minutes, 1) * 60)
        sleepTimerRemaining = total
        sleepEndDate = Date().addingTimeInterval(total)

        // Track the target date instead of counting ticks so the timer stays
        // accurate even if the app is briefly throttled in the background.
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, let endDate = self.sleepEndDate else { return }
            let left = endDate.timeIntervalSinceNow
            if left <= 0 {
                self.sleepTimer?.invalidate()
                self.sleepTimer = nil
                self.sleepEndDate = nil
                self.sleepTimerRemaining = nil
                self.pause()
            } else {
                self.sleepTimerRemaining = left.rounded(.up)
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        sleepTimer = timer
        Haptics.light()
    }

    func sleepAtEndOfCurrentTrack() {
        cancelSleepTimer()
        sleepAtEndOfTrack = true
        Haptics.light()
    }

    func cancelSleepTimer() {
        sleepTimer?.invalidate()
        sleepTimer = nil
        sleepEndDate = nil
        sleepTimerRemaining = nil
        sleepAtEndOfTrack = false
    }

    func stop() {
        cancelSleepTimer()
        removeObservers()
        player?.pause()
        player = nil
        currentTrack = nil
        isPlaying = false
        currentTime = 0
        duration = 0
        queue = []
        queueIndex = 0
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    private func load(track: Track, autoplay: Bool) {
        removeObservers()

        let item = AVPlayerItem(url: track.fileURL)
        let newPlayer = AVPlayer(playerItem: item)
        player = newPlayer
        currentTrack = track
        currentTime = 0
        duration = track.duration

        installObservers(for: item)

        if autoplay {
            newPlayer.play()
            isPlaying = true
        } else {
            isPlaying = false
        }

        updateNowPlaying()
        onTrackStarted?(track)
    }

    private func installObservers(for item: AVPlayerItem) {
        guard let player else { return }

        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.5, preferredTimescale: 600),
            queue: .main
        ) { [weak self] time in
            guard let self else { return }
            let seconds = CMTimeGetSeconds(time)
            if seconds.isFinite, seconds >= 0 {
                self.currentTime = seconds
            }
            if let itemDuration = self.player?.currentItem?.duration {
                let total = CMTimeGetSeconds(itemDuration)
                if total.isFinite, total > 0 {
                    self.duration = total
                }
            }
        }

        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            self?.handleTrackEnd()
        }
    }

    private func removeObservers() {
        if let timeObserver, let player {
            player.removeTimeObserver(timeObserver)
        }
        timeObserver = nil

        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
        }
        endObserver = nil
    }

    private func handleTrackEnd() {
        if sleepAtEndOfTrack {
            sleepAtEndOfTrack = false
            player?.pause()
            isPlaying = false
            currentTime = 0
            updateNowPlaying()
            return
        }

        if repeatMode == .one {
            seek(to: 0)
            player?.play()
            isPlaying = true
            updateNowPlaying()
        } else if queueIndex + 1 < queue.count || repeatMode == .all {
            next()
        } else {
            isPlaying = false
            currentTime = 0
            updateNowPlaying()
        }
    }

    // MARK: - Remote commands

    private func configureRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()

        center.playCommand.addTarget { [weak self] _ in
            self?.resume()
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            self?.pause()
            return .success
        }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            self?.togglePlayPause()
            return .success
        }
        center.nextTrackCommand.addTarget { [weak self] _ in
            self?.next()
            return .success
        }
        center.previousTrackCommand.addTarget { [weak self] _ in
            self?.previous()
            return .success
        }
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let event = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            self?.seek(to: event.positionTime)
            return .success
        }
    }

    private func resume() {
        guard let player else { return }
        player.play()
        isPlaying = true
        updateNowPlaying()
    }

    private func pause() {
        player?.pause()
        isPlaying = false
        updateNowPlaying()
    }

    private func updateNowPlaying() {
        guard let track = currentTrack else {
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
            return
        }

        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: track.artist,
            MPMediaItemPropertyAlbumTitle: track.album,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0,
        ]

        if let artworkURL = track.artworkURL,
           let image = ArtworkCache.shared.image(for: artworkURL) {
            info[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: image.size) { _ in
                image
            }
        }

        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    // MARK: - Notifications

    @objc private func handleInterruption(_ note: Notification) {
        guard let info = note.userInfo,
              let raw = info[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: raw) else {
            return
        }

        if type == .began {
            pause()
        } else if type == .ended,
                  let optionsRaw = info[AVAudioSessionInterruptionOptionKey] as? UInt,
                  AVAudioSession.InterruptionOptions(rawValue: optionsRaw).contains(.shouldResume) {
            resume()
        }
    }

    @objc private func handleRouteChange(_ note: Notification) {
        guard let info = note.userInfo,
              let raw = info[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: raw) else {
            return
        }

        if reason == .oldDeviceUnavailable {
            pause()
        }
    }
}
