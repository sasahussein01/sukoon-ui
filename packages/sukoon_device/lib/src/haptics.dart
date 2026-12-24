// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// SukoonRichHaptics — named vibration patterns in Sukoon's voice
// (seed tap, bloom, heartbeat, coin…), played through the vibration
// plugin with amplitudes, falling back to HapticFeedback, and finally
// to silence. Never throws.

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:sukoon_ui/sukoon_ui.dart'
    show SukoonHapticPattern, SukoonHaptics;
import 'package:vibration/vibration.dart';

import 'device_common.dart';

/// Named haptic patterns, one per Sukoon moment.
enum SukoonRichHapticPattern {
  seedTap('نقرة البذرة'),
  bloom('تفتّح'),
  success('نجاح'),
  error('خطأ'),
  warning('تنبيه'),
  heartbeat('نبض القلب'),
  coin('عملة'),
  levelUp('ترقية مستوى'),
  islandPop('ظهور الجزيرة'),
  toggleOn('تشغيل'),
  toggleOff('إيقاف'),
  longPress('ضغطة طويلة'),
  notification('إشعار');

  const SukoonRichHapticPattern(this.arabicLabel);

  /// Arabic display name.
  final String arabicLabel;
}

/// The raw waveform behind a [SukoonRichHapticPattern]: alternating
/// wait/vibrate milliseconds (starting with a wait) plus a matching
/// amplitude (0–255) per segment. Pure data, unit-tested.
class SukoonHapticSpec {
  const SukoonHapticSpec({
    required this.pattern,
    required this.intensities,
    required this.arabicLabel,
  });

  /// [wait, vibrate, wait, vibrate, …] in milliseconds.
  final List<int> pattern;

  /// Amplitude 0–255 per [pattern] segment (0 during waits).
  final List<int> intensities;

  /// Arabic display name.
  final String arabicLabel;

  /// Total waveform length.
  Duration get totalDuration =>
      Duration(milliseconds: pattern.fold(0, (int a, int b) => a + b));

  /// Time actually vibrating (excludes waits).
  Duration get vibrateDuration {
    int ms = 0;
    for (int i = 1; i < pattern.length; i += 2) {
      ms += pattern[i];
    }
    return Duration(milliseconds: ms);
  }
}

/// Rich haptics in one line:
///
/// ```dart
/// SukoonRichHaptics.play(SukoonRichHapticPattern.bloom);
/// ```
abstract final class SukoonRichHaptics {
  /// Waveform for [pattern]. Pure.
  static SukoonHapticSpec specFor(SukoonRichHapticPattern pattern) =>
      switch (pattern) {
        SukoonRichHapticPattern.seedTap => const SukoonHapticSpec(
          pattern: <int>[0, 18],
          intensities: <int>[0, 90],
          arabicLabel: 'نقرة البذرة',
        ),
        SukoonRichHapticPattern.bloom => const SukoonHapticSpec(
          pattern: <int>[0, 30, 40, 55, 40, 80],
          intensities: <int>[0, 70, 0, 140, 0, 210],
          arabicLabel: 'تفتّح',
        ),
        SukoonRichHapticPattern.success => const SukoonHapticSpec(
          pattern: <int>[0, 45, 60, 90],
          intensities: <int>[0, 160, 0, 230],
          arabicLabel: 'نجاح',
        ),
        SukoonRichHapticPattern.error => const SukoonHapticSpec(
          pattern: <int>[0, 90, 70, 90, 70, 140],
          intensities: <int>[0, 255, 0, 255, 0, 255],
          arabicLabel: 'خطأ',
        ),
        SukoonRichHapticPattern.warning => const SukoonHapticSpec(
          pattern: <int>[0, 70, 90, 70],
          intensities: <int>[0, 200, 0, 200],
          arabicLabel: 'تنبيه',
        ),
        SukoonRichHapticPattern.heartbeat => const SukoonHapticSpec(
          pattern: <int>[0, 70, 110, 55, 420, 70, 110, 55],
          intensities: <int>[0, 220, 0, 150, 0, 220, 0, 150],
          arabicLabel: 'نبض القلب',
        ),
        SukoonRichHapticPattern.coin => const SukoonHapticSpec(
          pattern: <int>[0, 25, 35, 25, 35, 60],
          intensities: <int>[0, 120, 0, 180, 0, 240],
          arabicLabel: 'عملة',
        ),
        SukoonRichHapticPattern.levelUp => const SukoonHapticSpec(
          pattern: <int>[0, 40, 45, 40, 45, 40, 45, 110],
          intensities: <int>[0, 100, 0, 150, 0, 200, 0, 255],
          arabicLabel: 'ترقية مستوى',
        ),
        SukoonRichHapticPattern.islandPop => const SukoonHapticSpec(
          pattern: <int>[0, 22, 30, 38],
          intensities: <int>[0, 110, 0, 170],
          arabicLabel: 'ظهور الجزيرة',
        ),
        SukoonRichHapticPattern.toggleOn => const SukoonHapticSpec(
          pattern: <int>[0, 16, 28, 30],
          intensities: <int>[0, 80, 0, 150],
          arabicLabel: 'تشغيل',
        ),
        SukoonRichHapticPattern.toggleOff => const SukoonHapticSpec(
          pattern: <int>[0, 30, 28, 16],
          intensities: <int>[0, 150, 0, 80],
          arabicLabel: 'إيقاف',
        ),
        SukoonRichHapticPattern.longPress => const SukoonHapticSpec(
          pattern: <int>[0, 55],
          intensities: <int>[0, 190],
          arabicLabel: 'ضغطة طويلة',
        ),
        SukoonRichHapticPattern.notification => const SukoonHapticSpec(
          pattern: <int>[0, 35, 80, 35],
          intensities: <int>[0, 170, 0, 170],
          arabicLabel: 'إشعار',
        ),
      };

  /// Whether the device reports a vibrator. Guarded (false on
  /// desktop/tests).
  static Future<bool> get isSupported =>
      sukoonDeviceGuard(() => Vibration.hasVibrator(), false);

  /// Whether amplitude control is available (richer waveforms).
  static Future<bool> get hasAmplitudeControl =>
      sukoonDeviceGuard(() => Vibration.hasAmplitudeControl(), false);

  /// Plays [pattern]. Returns true when the vibration plugin handled
  /// it; otherwise falls back to [HapticFeedback] and returns false.
  /// Never throws.
  static Future<bool> play(SukoonRichHapticPattern pattern) async {
    final SukoonHapticSpec spec = specFor(pattern);
    final bool played = await sukoonDeviceGuard(() async {
      if (!await Vibration.hasVibrator()) return false;
      await Vibration.vibrate(
        pattern: spec.pattern,
        intensities: spec.intensities,
      );
      return true;
    }, false);
    if (!played) await _fallback(pattern);
    return played;
  }

  /// Plays a core Sukoon pattern ([SukoonHapticPattern] from
  /// sukoon_ui) through the rich waveform engine when a matching
  /// waveform exists, else through core [SukoonHaptics]. This is the
  /// upgrade path: same call sites, real amplitudes.
  static Future<bool> playCore(SukoonHapticPattern pattern) async {
    final SukoonRichHapticPattern rich = switch (pattern) {
      SukoonHapticPattern.success => SukoonRichHapticPattern.success,
      SukoonHapticPattern.warning => SukoonRichHapticPattern.warning,
      SukoonHapticPattern.error => SukoonRichHapticPattern.error,
      SukoonHapticPattern.heartbeat => SukoonRichHapticPattern.heartbeat,
      SukoonHapticPattern.seedBloom => SukoonRichHapticPattern.bloom,
      SukoonHapticPattern.islandPop => SukoonRichHapticPattern.islandPop,
      SukoonHapticPattern.tick => SukoonRichHapticPattern.seedTap,
    };
    return play(rich);
  }

  /// Plays a custom waveform ([wait, vibrate, …] ms + amplitudes).
  /// Guarded; returns whether the plugin handled it.
  static Future<bool> custom({
    required List<int> pattern,
    List<int> intensities = const <int>[],
  }) => sukoonDeviceGuard(() async {
    if (!await Vibration.hasVibrator()) return false;
    await Vibration.vibrate(pattern: pattern, intensities: intensities);
    return true;
  }, false);

  /// Single buzz of [duration] at [amplitude] (1–255). Guarded.
  static Future<bool> buzz({
    Duration duration = const Duration(milliseconds: 40),
    int amplitude = 160,
  }) => sukoonDeviceGuard(() async {
    if (!await Vibration.hasVibrator()) return false;
    await Vibration.vibrate(
      duration: duration.inMilliseconds,
      amplitude: amplitude.clamp(1, 255),
    );
    return true;
  }, false);

  /// Stops any ongoing vibration. Guarded no-op when unsupported.
  static Future<void> cancel() =>
      sukoonDeviceGuard(() async => Vibration.cancel(), null);

  static Future<void> _fallback(SukoonRichHapticPattern pattern) async {
    await sukoonDeviceGuard(() async {
      switch (pattern) {
        case SukoonRichHapticPattern.seedTap:
        case SukoonRichHapticPattern.toggleOn:
        case SukoonRichHapticPattern.toggleOff:
          await HapticFeedback.selectionClick();
        case SukoonRichHapticPattern.error:
        case SukoonRichHapticPattern.warning:
        case SukoonRichHapticPattern.longPress:
          await HapticFeedback.heavyImpact();
        case SukoonRichHapticPattern.success:
        case SukoonRichHapticPattern.levelUp:
        case SukoonRichHapticPattern.coin:
        case SukoonRichHapticPattern.bloom:
          await HapticFeedback.mediumImpact();
        case SukoonRichHapticPattern.heartbeat:
        case SukoonRichHapticPattern.islandPop:
        case SukoonRichHapticPattern.notification:
          await HapticFeedback.lightImpact();
      }
      return true;
    }, false);
  }
}
