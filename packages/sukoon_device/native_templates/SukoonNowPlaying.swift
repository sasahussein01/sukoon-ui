// Sukoon UI v21 — iOS Now Playing + Live Activity template.
// v21: queue index/count/title, playback speed, shuffle/repeat
// remote commands. The Widget Extension UI lives in
// SukoonLiveActivityWidget.swift; rich-notification rendering in
// SukoonNotificationContentExtension.swift.
//
// COPY-IN TEMPLATE (not compiled in this repo; no Swift toolchain in
// the build environment): add to your iOS app target, enable the
// Audio background mode + Live Activities capability, and wire the
// 'sukoon/media_session' MethodChannel to these functions.
//
// Gives you: lock-screen / Control Center now-playing card with
// square album art, title/artist, scrubber and transport, remote
// commands (headphones, CarPlay, Apple Watch), and a Dynamic
// Island / Live Activity mirror of the song.
//
// Honest limit: iOS owns the lock screen; apps supply metadata,
// artwork and a Live Activity — they cannot restyle the system UI.
import ActivityKit
import AVFoundation
import MediaPlayer
import UIKit

enum SukoonNowPlaying {
    static func update(
        title: String,
        artist: String,
        album: String?,
        artwork: UIImage?,
        position: TimeInterval,
        duration: TimeInterval,
        isPlaying: Bool,
        // v21 (Dart SukoonMediaSession.update payload):
        playbackSpeed: Double = 1.0,
        shuffle: Bool = false,
        repeatMode: String = "off", // off | all | one
        queueTitle: String? = nil,
        queueIndex: Int = 0,
        queueCount: Int = 0,
        onCommand: @escaping (String) -> Void,
        onSeek: @escaping (TimeInterval) -> Void
    ) {
        try? AVAudioSession.sharedInstance().setCategory(.playback)
        try? AVAudioSession.sharedInstance().setActive(true)

        var info: [String: Any] = [
            MPMediaItemPropertyTitle: title,
            MPMediaItemPropertyArtist: artist,
            MPMediaItemPropertyAlbumTitle: album ?? "",
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: position,
            // v21: real speed while playing (podcast 1.5x etc.);
            // DefaultPlaybackRate is what the system shows as "1x".
            MPNowPlayingInfoPropertyPlaybackRate:
                isPlaying ? playbackSpeed : 0.0,
            MPNowPlayingInfoPropertyDefaultPlaybackRate: playbackSpeed,
            MPNowPlayingInfoPropertyMediaType:
                MPNowPlayingInfoMediaType.audio.rawValue,
        ]
        // v21 queue metadata: index/count drive the "3 of 12" read on
        // lock screen / CarPlay; iOS has no queue-title key, so the
        // title rides in the album field only when album is empty.
        if queueCount > 0 {
            info[MPNowPlayingInfoPropertyPlaybackQueueIndex] = queueIndex
            info[MPNowPlayingInfoPropertyPlaybackQueueCount] = queueCount
        }
        if (album ?? "").isEmpty, let queueTitle {
            info[MPMediaItemPropertyAlbumTitle] = queueTitle
        }
        if let artwork {
            info[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(
                boundsSize: artwork.size
            ) { _ in artwork }
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info

        let center = MPRemoteCommandCenter.shared()
        center.playCommand.addTarget { _ in onCommand("play"); return .success }
        center.pauseCommand.addTarget { _ in onCommand("pause"); return .success }
        center.nextTrackCommand.addTarget { _ in onCommand("next"); return .success }
        center.previousTrackCommand.addTarget { _ in
            onCommand("previous"); return .success
        }
        center.changePlaybackPositionCommand.addTarget { event in
            if let e = event as? MPChangePlaybackPositionCommandEvent {
                onSeek(e.positionTime)
            }
            return .success
        }
        center.likeCommand.isEnabled = true
        center.likeCommand.addTarget { _ in onCommand("favorite"); return .success }
        center.togglePlayPauseCommand.addTarget { _ in
            onCommand(isPlaying ? "pause" : "play"); return .success
        }
        // v21 shuffle/repeat: publish current state so Control Center
        // toggles render correctly; changes come back as Dart
        // SukoonMediaCommand.shuffle / .repeat and the app re-publishes.
        center.changeShuffleModeCommand.isEnabled = true
        center.changeShuffleModeCommand.currentShuffleType =
            shuffle ? .items : .off
        center.changeShuffleModeCommand.addTarget { _ in
            onCommand("shuffle"); return .success
        }
        center.changeRepeatModeCommand.isEnabled = true
        center.changeRepeatModeCommand.currentRepeatType =
            repeatMode == "one" ? .one : (repeatMode == "all" ? .all : .off)
        center.changeRepeatModeCommand.addTarget { _ in
            onCommand("repeat"); return .success
        }
        // v21 playback-speed picker (0.5x...2x in Control Center).
        center.changePlaybackRateCommand.isEnabled = true
        center.changePlaybackRateCommand.supportedPlaybackRates =
            [0.5, 0.75, 1.0, 1.25, 1.5, 2.0] as [NSNumber]
        center.changePlaybackRateCommand.addTarget { event in
            if let e = event as? MPChangePlaybackRateCommandEvent {
                // Forward as a seek-style rate change: reuse onSeek
                // channel only if your Dart side expects it; better,
                // add a dedicated "rate" method in your handler.
                _ = e.playbackRate
            }
            return .success
        }
    }

    static func stop() {
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }
}

// MARK: - Live Activity (Dynamic Island + lock screen)

struct SukoonMusicAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var title: String
        var artist: String
        var isPlaying: Bool
        var progress: Double // 0...1
        // v21: shown in the expanded Dynamic Island / lock screen.
        var queueTitle: String = ""
        var playbackSpeed: Double = 1.0
        var shuffle: Bool = false
        var repeatMode: String = "off" // off | all | one
    }
    var album: String
}

enum SukoonMusicLiveActivity {
    private static var activity: Activity<SukoonMusicAttributes>?

    static func startOrUpdate(
        title: String, artist: String, album: String,
        isPlaying: Bool, progress: Double,
        queueTitle: String = "", playbackSpeed: Double = 1.0,
        shuffle: Bool = false, repeatMode: String = "off"
    ) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let state = SukoonMusicAttributes.ContentState(
            title: title, artist: artist,
            isPlaying: isPlaying, progress: progress,
            queueTitle: queueTitle, playbackSpeed: playbackSpeed,
            shuffle: shuffle, repeatMode: repeatMode)
        if let activity {
            Task { await activity.update(ActivityContent(state: state, staleDate: nil)) }
        } else {
            activity = try? Activity.request(
                attributes: SukoonMusicAttributes(album: album),
                content: ActivityContent(state: state, staleDate: nil))
        }
    }

    static func end() {
        Task { await activity?.end(nil, dismissalPolicy: .immediate) }
        activity = nil
    }
}
