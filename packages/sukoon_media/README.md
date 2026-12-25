# Sukoon Media — وسائط سكون

Optional media adapters for [Sukoon UI](https://github.com/sasahussein01/sukoon-ui) v10.
The core `sukoon_ui` package stays dependency-light; add this package only when your
app needs real media plugins. Every adapter wears Sukoon identity — petal shapes,
golden seed, Seed Bloom motion, Arabic RTL first — and fails gracefully with a calm
Arabic error seed instead of crashing.

| Adapter | Plugin | What you get |
|---|---|---|
| `SukoonRive` / `SukoonRiveController` | rive 0.14 | asset/URL animation, state-machine bool/number/trigger inputs, play/pause |
| `.animate().bloomIn()` / `.seedPop()` / `.petalSlide()` | flutter_animate 4.5 | Seed Bloom entrance presets from `SukoonMotion` tokens |
| `SukoonCelebration` / `SukoonConfettiOverlay` | confetti 0.8 | seed-and-petal celebration particles (core `SukoonConfetti.burst` stays the lightweight built-in) |
| `SukoonNetworkImage` (+ `.avatar`) | cached_network_image 4.1 | petal radius, shimmer placeholder, error seed with retry |
| `SukoonAudioPlayer` / `SukoonAudioPlayerView` | just_audio 0.10 | player card + compact `SukoonMusicWidget` + Island live activity |
| `SukoonVideo` | video_player 2.14 | real player inside core `SukoonVideoChrome` (seek, speed, captions, fullscreen callback) |
| `SukoonAttachments` / `SukoonAttachmentChips` | image_picker 1.2 + file_picker 13 | attachment sheet (camera/gallery/files) + removable petal chips |
| `SukoonScannerScreen` | mobile_scanner 7.5 | petal scan frame, torch, camera switch, Island confirmation |
| `SukoonQrCode` / `SukoonQrData` | qr_flutter 4.1 | real QR for pay (EMVCo + CRC), 2FA (otpauth TOTP), link/Wi-Fi/contact |

## Install

```yaml
dependencies:
  sukoon_ui:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v10.0.0
  sukoon_media:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v10.0.0
      path: packages/sukoon_media
```

Inside the monorepo it is simply `sukoon_media: { path: packages/sukoon_media }`
(and this package depends on `sukoon_ui` by `path: ../../`).

## Platform setup

### Android — `android/app/src/main/AndroidManifest.xml`

```xml
<!-- Scanner + camera capture -->
<uses-permission android:name="android.permission.CAMERA" />
<!-- Network images / audio / video / Rive from URL -->
<uses-permission android:name="android.permission.INTERNET" />
<!-- Optional: keep audio playing with the screen off needs a foreground
     service (just_audio_background / audio_service) — not bundled here. -->
```

Photo/file picking uses the system pickers, so no storage permission is needed on
modern Android. `mobile_scanner` and `image_picker` handle their own runtime
permission requests; a denial renders the Arabic error seed.

Minimum SDK: follow the strictest plugin you use (`mobile_scanner` 7 and
`rive` 0.14 want a recent `minSdk`; the Flutter default is fine for current
Flutter). Rive downloads its native libraries at build time.

### iOS — `ios/Runner/Info.plist`

```xml
<key>NSCameraUsageDescription</key>
<string>نستخدم الكاميرا لمسح الرموز والتقاط الصور</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>نستخدم مكتبة الصور لاختيار الصور المرفقة</string>
<key>NSMicrophoneUsageDescription</key>
<string>نستخدم الميكروفون عند تسجيل فيديو بالكاميرا</string>
```

The microphone key is only needed if you record video with sound; the scanner and
photo capture do not use it, but App Review expects the key to exist if any linked
plugin references the microphone.

## Snippets

```dart
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sukoon_media/sukoon_media.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

// Seed Bloom entrances
Card(...).animate().bloomIn();
Badge(...).sukoonSeedPop(delay: 120.ms);
ListTile(...).animate().petalSlide();          // RTL-aware by default

// Celebration (e.g. after a successful payment)
SukoonCelebration.celebrate(context);
SukoonCelebration.celebrate(context, config: SukoonConfettiConfig.grand);

// Cached image with shimmer + error seed
SukoonNetworkImage(url: product.imageUrl, height: 180);
SukoonNetworkImage.avatar(url: user.avatarUrl, size: 56);

// Audio bound to Sukoon music UI + Island
final player = SukoonAudioPlayer(title: 'ليلة هادئة', artist: 'سارة');
await player.loadUrl(url, autoPlay: true);
SukoonAudioPlayerView(controller: player);            // full card
SukoonAudioPlayerView(controller: player, compact: true); // SukoonMusicWidget
player.showInIsland(context);                          // live activity

// Video inside Sukoon chrome; host owns fullscreen
SukoonVideo.network(Uri.parse(url), title: 'درس اليوم',
    onFullscreen: () => pushFullscreenRoute());

// Attachments sheet + chips
final files = await SukoonAttachments.showSheet(context);
SukoonAttachmentChips(attachments: files, onRemove: remove);

// Scanner (petal frame, torch, Island confirmation)
final result = await SukoonScannerScreen.push(context);
if (result != null) pay(result.value);

// QR: pay / 2FA / share — real, scannable codes
SukoonQrCode(
  data: SukoonQrData.pay(merchantName: 'متجر النور',
      accountId: '01001234567', amount: 250),   // EMVCo + CRC, EGP default
  caption: 'امسح للدفع',
);
SukoonQrCode(data: SukoonQrData.twoFactor(
    issuer: 'Sukoon', account: 'ar@example.com', secret: base32Secret));

// Rive with state-machine inputs
final rive = SukoonRiveController();
SukoonRive.asset('assets/animations/bloom.riv', controller: rive,
    boolInputs: {'isOpen': true}, onTapTrigger: 'tap');
rive.fire('tap'); rive.setNumber('level', 2); rive.pause();
```

Full runnable demo: [`example/example.dart`](example/example.dart).

## Notes & limits

- **Graceful failure everywhere:** denied permissions, dead URLs, undecodable
  files and unknown Rive inputs render the error seed / return empty results /
  no-op — adapters never throw into the host app. Errors are Arabic and
  user-safe; raw exceptions are not surfaced.
- **Reduced motion** is honoured by the confetti overlay, shimmer and scanner
  line.
- **Background audio** (lock-screen controls) is intentionally not bundled;
  layer `audio_service`/`just_audio_background` on `SukoonAudioPlayer.raw` if
  you need it.
- **Fullscreen video** is a callback — the host pushes its own route and
  orientation policy.
- **Pay QR** builds a standards-shaped EMVCo payload (TLV + CRC-16/CCITT);
  pass your acquirer's `gui`, currency and country codes in production.
- Plugin APIs target the versions above (notably file_picker 13's static
  `FilePicker.pickFiles() → List<PlatformFile>` and rive 0.14's
  `FileLoader`/`RiveWidgetBuilder` runtime — both differ from older majors).

## v12 additions

```dart
// Gallery (photo_view): swipe + pinch zoom, Arabic counter
SukoonPhotoGalleryViewer.show(context, items: [
  SukoonGalleryItem.network(url, caption: 'الواجهة'),
]);

// Calendar (table_calendar): Arabic, Fri/Sat weekend, seed markers
await SukoonCalendar.ensureLocale();
SukoonCalendar(events: {DateTime(2026,12,25): ['اجتماع']},
    onDaySelected: (day, events) => print(events));

// Charts (fl_chart) from plain values
SukoonFlLine(values: [10, 40, 25, 80], labels: ['سبت','أحد','اثنين','ثلاثاء']);
SukoonFlBar(values: [5, 15, 9]);

// OTP (pinput) + built-in country picker (52 countries, Arab first)
SukoonOtpField(length: 6, onCompleted: verify);
SukoonCountryPickerField(country: SukoonCountries.egypt, onChanged: (c) {});

// Skeletonizer-style bones (own implementation, no extra dep)
SukoonSkeletonize(loading: isLoading, child: WalletCard());

// Guarded cropper (image_cropper) — never throws
final result = await SukoonImageCropper().crop(path,
    context: context, aspect: SukoonCropAspect.square);
if (result.isSuccess) use(result.path!);
```

**Cropper native setup (host app, once):** Android — add
`com.yalantis.ucrop.UCropActivity` to `AndroidManifest.xml`
(portrait, AppCompat NoActionBar theme; exact snippet in
`lib/src/sukoon_skeleton_cropper.dart`). iOS — none. Web — pass
`webUiSettings: WebUiSettings(context: context)`; without it `crop()`
returns a calm Arabic error result instead of crashing.

**Name note:** core also exports a lightweight `SukoonGalleryViewer`;
this package's photo_view version is `SukoonPhotoGalleryViewer`
(alias `SukoonGalleryViewer` — `hide` one when importing both).

## v13 additions

Voice notes, compression, gallery save and cached video — all
guarded (Arabic error seeds/results, never throw):

```dart
// Voice-note waveform recorder + player (audio_waveforms ^3.0.1)
SukoonVoiceWaveformRecorder(onRecorded: (r) => send(r.path, r.duration))
SukoonVoiceWaveformPlayer(path: notePath, waveform: note.waveform)
SukoonWaveformBars(bars: sukoonDemoWaveform(), progress: 0.4) // pure

// Real recording (record ^7.2.0) with live amplitude bars
SukoonVoiceNoteBar(
  pathProvider: () async => '$docsDir/note-${ts()}.m4a',
  onRecorded: (r) => send(r.path),
)
// or the controller: SukoonVoiceRecorder() start/pause/resume/stop

// Image compression (flutter_image_compress ^2.5.1)
final result = await SukoonImageCompressor.compressBytes(bytes,
    preset: SukoonCompressPreset.chat);
if (result.isSuccess) upload(result.bytes!); // result.summaryAr for UI

// Save to gallery (gal ^3.0.2)
final saved = await SukoonGallerySaver.saveImageBytes(bytes, album: 'Sukoon');
SukoonSaveToGalleryButton(onSave: () =>
    SukoonGallerySaver.saveVideoFile(path))

// Cached video (video_player + cache abstraction, no new dep)
final cache = SukoonFileVideoCache(directory: cacheDir); // host dir
SukoonCachedVideo(url: Uri.parse(url), cache: cache, title: 'درس اليوم')
// SukoonMemoryVideoCache for small clips/tests; failures stream.
```

**Native setup (host app, once):**

- Microphone (voice notes): Android
  `<uses-permission android:name="android.permission.RECORD_AUDIO"/>`;
  iOS `NSMicrophoneUsageDescription` in `Info.plist`.
- Gallery save: iOS `NSPhotoLibraryAddUsageDescription` (plus
  `NSPhotoLibraryUsageDescription` when saving into a named album).
  Android API 29+ needs nothing for MediaStore inserts; API ≤28
  needs `WRITE_EXTERNAL_STORAGE` (gal requests it at runtime).
- Image compression / cached video: no setup. The file video cache
  takes a host-provided directory (e.g. path_provider's cache dir)
  so this package adds no path_provider dependency.

Resolved v13 versions (verified on pub.dev, 2026-12-24):
`audio_waveforms` 3.0.1, `record` 7.2.0,
`flutter_image_compress` 2.5.1, `gal` 3.0.2.
