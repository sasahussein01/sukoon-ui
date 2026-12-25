// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Media — optional media adapters for Sukoon UI v10.
///
/// One import brings every adapter, each wrapping a best-in-class plugin
/// in Sukoon identity (petal shapes, golden seed, Seed Bloom motion,
/// Arabic RTL first, graceful Arabic failure states):
///
/// * [SukoonRive] / [SukoonRiveController] — rive animations + inputs
/// * Seed Bloom flutter_animate presets — `.animate().bloomIn()`,
///   `.seedPop()`, `.petalSlide()`
/// * [SukoonCelebration] — seed-and-petal celebration overlay
///   (plugin-backed; core `SukoonConfetti.burst` stays the light one)
/// * [SukoonNetworkImage] — cached image, shimmer, error seed
/// * [SukoonAudioPlayer] / [SukoonAudioPlayerView] — just_audio bound to
///   Sukoon music UI + Island live activity
/// * [SukoonVideo] — video_player inside the core SukoonVideoChrome
/// * [SukoonAttachments] — image/file picker sheet + petal chips
/// * [SukoonScannerScreen] — mobile_scanner with petal frame + Island
/// * [SukoonQrCode] / [SukoonQrData] — real QR for pay / 2FA / share
///
/// * [SukoonPhotoGalleryViewer] — photo_view swipe/zoom gallery
/// * [SukoonCalendar] — table_calendar, Arabic, seed markers
/// * [SukoonFlLine] / [SukoonFlBar] — fl_chart bridge
/// * [SukoonOtpField] — pinput OTP; [SukoonCountries] picker (built-in)
/// * [SukoonSkeletonize] — own skeletonizer-style bones
/// * [SukoonImageCropper] — guarded image_cropper wrapper
/// * [SukoonVoiceWaveformRecorder] / [SukoonVoiceWaveformPlayer] —
///   audio_waveforms voice notes; [SukoonWaveformBars] pure bars
/// * [SukoonVoiceRecorder] / [SukoonVoiceNoteBar] — record real notes
/// * [SukoonImageCompressor] — flutter_image_compress presets
/// * [SukoonGallerySaver] — gal save-to-gallery, guarded
/// * [SukoonCachedVideo] — video cache abstraction + SukoonVideo
///
/// The core `sukoon_ui` package stays dependency-light; add this package
/// only when an app needs real media plugins.
library;

export 'src/sukoon_animate_presets.dart';
export 'src/sukoon_calendar.dart';
export 'src/sukoon_charts.dart';
export 'src/sukoon_gallery.dart';
export 'src/sukoon_otp_country.dart';
export 'src/sukoon_skeleton_cropper.dart';
export 'src/sukoon_attachments.dart';
export 'src/sukoon_audio.dart';
export 'src/sukoon_confetti.dart';
export 'src/sukoon_media_common.dart';
export 'src/sukoon_network_image.dart';
export 'src/sukoon_qr.dart';
export 'src/sukoon_rive.dart';
export 'src/sukoon_scanner.dart';
export 'src/sukoon_cached_video.dart';
export 'src/sukoon_gallery_save.dart';
export 'src/sukoon_image_compress.dart';
export 'src/sukoon_video.dart';
export 'src/sukoon_voice_recorder.dart';
export 'src/sukoon_voice_waveform.dart';
