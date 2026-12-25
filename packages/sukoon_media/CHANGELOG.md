# Changelog

## 13.0.0

- `SukoonVoiceWaveformRecorder` / `SukoonVoiceWaveformPlayer`
  (audio_waveforms ^3.0.1): voice-note waveform UI, guarded mic
  permission, captured normalized bars; `SukoonWaveformBars` pure
  bars + `sukoonNormalizeWaveform` / `sukoonDemoWaveform`.
- `SukoonVoiceRecorder` / `SukoonVoiceNoteBar` (record ^7.2.0):
  real voice notes, amplitude levels, pause/resume, max/min
  duration guards, Arabic states — never throws.
- `SukoonImageCompressor` (flutter_image_compress ^2.5.1):
  avatar/chat/upload/thumbnail presets, bytes/file/to-file,
  never-grows guard, Arabic summary.
- `SukoonGallerySaver` / `SukoonSaveToGalleryButton` (gal ^3.0.2):
  save image bytes/files and videos to gallery/albums, guarded
  permission, Arabic results, Island feedback.
- `SukoonCachedVideo` + `SukoonVideoCache` abstraction
  (`SukoonMemoryVideoCache`, `SukoonFileVideoCache` LRU): cached
  playback in SukoonVideo chrome, streaming fallback.

## 12.0.0

- `SukoonPhotoGalleryViewer` (photo_view ^0.15.0): swipe + pinch-zoom
  gallery, Arabic counter «٢ / ٥», caption chip, seed-dot page
  indicators, empty/error seeds, `show()` full-screen route.
  (Alias `SukoonGalleryViewer` also exported — hide core's same-named
  lightweight viewer when importing both packages.)
- `SukoonCalendar` (table_calendar ^3.3.0): Arabic locale (`ar_EG`),
  Fri/Sat weekend, golden seed-dot event markers (capped at 3),
  petal selection, `ensureLocale()` intl setup.
- `SukoonFlLine` / `SukoonFlBar` (fl_chart ^1.3.2): value-list charts
  with seed-gradient fill, calm grid, compact Arabic axis labels,
  nice-interval/max helpers, empty state.
- `SukoonOtpField` (pinput ^7.0.0): petal OTP boxes, SMS autofill,
  LTR digits in RTL screens, Arabic-Indic normalization.
- Country picker (built-in, no dependency): 52 curated countries
  (22 Arab League first, Egypt first), Arabic/English/dial search,
  flag emoji, `showSukoonCountryPicker` sheet + field widget.
- `SukoonSkeletonize` / `SukoonBone` / `SukoonSkeletonCard` /
  `SukoonSkeletonText`: own skeletonizer-style bones on core shimmer
  (no skeletonizer dependency).
- `SukoonImageCropper` (image_cropper ^14.1.0): guarded wrapper —
  success/cancelled/Arabic-error result, Sukoon toolbar colors,
  aspect presets incl. circle; native setup documented (Android
  UCropActivity, web needs WebUiSettings).

# Changelog

## 10.0.0

- Initial release: optional media adapter package for Sukoon UI v10.
- `SukoonRive` / `SukoonRiveController` (rive ^0.14.11): asset/URL wrapper,
  state-machine bool/number/trigger inputs (queued until load), play/pause,
  seed-loader and error-seed states.
- Seed Bloom flutter_animate presets (^4.5.2): `bloomIn`, `seedPop`,
  `petalSlide` plus `sukoonBloomIn`/`sukoonSeedPop`/`sukoonPetalSlide`
  widget shortcuts; timings from `SukoonMotion` tokens.
- `SukoonCelebration` / `SukoonConfettiController` / `SukoonConfettiOverlay`
  (confetti ^0.8.0): seed-shaped particles, calm/grand configs, sanitized
  values, reduced-motion aware. (Core `SukoonConfetti.burst` remains the
  lightweight built-in.)
- `SukoonNetworkImage` (cached_network_image ^4.1.2): petal radius, shimmer
  placeholder, error seed with cache-evicting retry, avatar variant.
- `SukoonAudioPlayer` / `SukoonAudioPlayerView` (just_audio ^0.10.6):
  stream-mirrored state, seek/speed/volume/loop, full player card, compact
  `SukoonMusicWidget` mode, Sukoon Island live activity.
- `SukoonVideo` (video_player ^2.14.1): network/asset/file sources inside
  core `SukoonVideoChrome`, buffered seek bar, speed, captions, fullscreen
  callback, error seed with retry.
- `SukoonAttachments` / `SukoonAttachmentChips` (image_picker ^1.2.4,
  file_picker ^13.6.3): camera/gallery/files sheet, plugin-agnostic
  attachment model with Arabic kind/size subtitles.
- `SukoonScannerScreen` (mobile_scanner ^7.5.1): petal scan frame, torch,
  camera switch, validator gate, Island confirmation, Arabic permission
  guidance.
- `SukoonQrCode` / `SukoonQrData` (qr_flutter ^4.1.0): petal-framed QR with
  seed medallion; EMVCo pay payload with CRC-16, otpauth TOTP, link, Wi-Fi
  and vCard builders.
