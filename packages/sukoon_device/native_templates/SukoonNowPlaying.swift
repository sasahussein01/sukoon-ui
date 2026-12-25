// Sukoon UI v20 — iOS Now Playing + Live Activity template.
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
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0,
        ]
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
    }
    var album: String
}

enum SukoonMusicLiveActivity {
    private static var activity: Activity<SukoonMusicAttributes>?

    static func startOrUpdate(
        title: String, artist: String, album: String,
        isPlaying: Bool, progress: Double
    ) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let state = SukoonMusicAttributes.ContentState(
            title: title, artist: artist,
            isPlaying: isPlaying, progress: progress)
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
