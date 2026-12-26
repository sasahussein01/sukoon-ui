// Sukoon UI v22 — Music player starter app (single file).
// Calm frosted glass + black island + petal/gold seed, no glow,
// Arabic RTL first. [SukoonMusicPlayerApp] is the complete screen:
// searchable library, home shelves, square-art now playing, queue,
// mini-player, island + system media-notification previews.
//
// Copy this file to `lib/main.dart` of a Flutter app that depends on
// sukoon_ui (see AI_AGENT_GUIDE.md §2), then `flutter run`.
//
// HONESTY: playback in the kit is SIMULATED (a timer advances the
// position; no audio). To ship real audio, wire the callbacks below
// to your player (just_audio / audio_service) and mirror state into
// the platform media session so the lock screen, shade and island
// show the song. Platform setup you must add yourself:
//
// ── Android ──────────────────────────────────────────────────────
// 1) android/app/src/main/AndroidManifest.xml — permissions:
//      <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
//      <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>
//      <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
// 2) Declare the playback service inside <application>:
//      <service
//          android:name=".SukoonMediaService"
//          android:foregroundServiceType="mediaPlayback"
//          android:exported="true">
//          <intent-filter>
//              <action android:name="android.media.session.MediaSessionService"/>
//          </intent-filter>
//      </service>
// 3) Kotlin service sketch (MediaSession + MediaStyle notification,
//    the same shape SukoonNativeCodeGenerator.androidKotlin emits):
//      class SukoonMediaService : MediaSessionService() {
//          private lateinit var session: MediaSession
//          override fun onCreate() {
//              super.onCreate()
//              session = MediaSession(this, "SukoonMusic")
//              // session.setCallback(...) -> play/pause/next/seek
//              // startForeground(1001, mediaStyleNotification(session))
//          }
//      }
//    (audio_service generates most of this for you if you use it.)
//
// ── iOS ──────────────────────────────────────────────────────────
// 1) ios/Runner/Info.plist — background audio:
//      <key>UIBackgroundModes</key>
//      <array><string>audio</string></array>
// 2) Activate the audio session + Now Playing info (Swift):
//      try AVAudioSession.sharedInstance()
//          .setCategory(.playback, mode: .default)
//      try AVAudioSession.sharedInstance().setActive(true)
//      MPNowPlayingInfoCenter.default().nowPlayingInfo = [
//          MPMediaItemPropertyTitle: track.title,
//          MPMediaItemPropertyArtist: track.artist,
//          MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0,
//      ]
//      MPRemoteCommandCenter.shared().playCommand.addTarget { _ in
//          controller.play(); return .success
//      }
// 3) Live Activity / Dynamic Island (iOS 16.1+): add a Widget
//    Extension target, declare ActivityAttributes for the song, and
//    request/update/end the activity as playback changes. Needs the
//    NSSupportsLiveActivities Info.plist key set to true.
//
// One import only; never add package:flutter/material.dart beside it.
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const MusicPlayerStarterApp());

class MusicPlayerStarterApp extends StatefulWidget {
  const MusicPlayerStarterApp({super.key});

  @override
  State<MusicPlayerStarterApp> createState() => _MusicPlayerStarterAppState();
}

class _MusicPlayerStarterAppState extends State<MusicPlayerStarterApp> {
  // Bring your own library: SukoonMusicController(tracks: [...your
  // SukoonTrack list from your API/files...]). Null uses the kit's
  // simulated sample library.
  final SukoonMusicController _controller = SukoonMusicController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: 'سكون ميوزك',
      preset: SukoonPreset.sukoon,
      themeMode: ThemeMode.dark,
      locale: const Locale('ar'),
      island: true, // now-playing mirrors into the black island
      home: Scaffold(
        body: SafeArea(
          child: SukoonMusicPlayerApp(
            controller: _controller,
            // Wire these to your real player / MediaSession:
            onPlayPause: () {
              // player.playOrPause();
              // updateNowPlaying(_controller.nowPlaying);
            },
            onNext: () {
              // player.next();
            },
            onPrevious: () {
              // player.previous();
            },
            onSeek: (double seconds) {
              // player.seek(Duration(seconds: seconds.round()));
            },
          ),
        ),
      ),
    );
  }
}
