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
