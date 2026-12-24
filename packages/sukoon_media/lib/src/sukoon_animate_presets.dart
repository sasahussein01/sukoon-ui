// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Seed Bloom presets for flutter_animate: the Sukoon signature motion
// (anticipation → bloom overshoot → settle) expressed as chainable
// flutter_animate effects, so any widget can bloom in with one call:
//
//   Card(...).animate().bloomIn()
//   Icon(...).animate(delay: 80.ms).seedPop()
//   ListTile(...).animate().petalSlide()
//
// Durations/curves come straight from SukoonMotion tokens in sukoon_ui,
// so these presets stay in lock-step with the core library.

import 'package:flutter_animate/flutter_animate.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// ثوابت حركة تفتّح البذرة — the pure Seed Bloom preset configuration.
///
/// Kept as plain constants (no widget tree needed) so the timing contract
/// is unit-testable and reusable outside flutter_animate.
abstract final class SukoonAnimatePresets {
  /// bloomIn: full entrance — fade + scale from 0.92 + de-blur, settling
  /// with the signature overshoot curve.
  static const Duration bloomInDuration = SukoonMotion.settle; // 460ms
  static const double bloomInBeginScale = 0.92;
  static const double bloomInBeginBlur = 6;

  /// seedPop: a quick, joyful pop for badges, dots and confirmations.
  static const Duration seedPopDuration = SukoonMotion.bloom; // 320ms
  static const double seedPopBeginScale = 0.6;

  /// petalSlide: a calm directional glide for list rows and sheets.
  static const Duration petalSlideDuration = SukoonMotion.travel; // 380ms

  /// Fraction of the widget's own size the petal slide travels.
  static const double petalSlideDistance = 0.18;

  /// The Seed Bloom overshoot curve (shared by bloomIn / seedPop).
  static const Curve bloomCurve = SukoonMotion.bloomCurve;

  /// The calm travel curve (petalSlide).
  static const Curve travelCurve = SukoonMotion.travelCurve;

  /// Stagger step for lists: `delay: SukoonAnimatePresets.stagger * i`.
  static const Duration stagger = Duration(milliseconds: 60);
}

/// إضافات تفتّح البذرة على flutter_animate — Seed Bloom presets chained
/// onto any flutter_animate [Animate] (or [EffectList]).
///
/// ```dart
/// import 'package:flutter_animate/flutter_animate.dart';
/// import 'package:sukoon_media/sukoon_media.dart';
///
/// Text('أهلًا').animate().bloomIn();
/// ```
extension SukoonAnimateExtensions<T extends AnimateManager<T>> on T {
  /// تفتّح كامل — fade + gentle scale-up from the seed corner + de-blur,
  /// landing with the Seed Bloom overshoot. The default Sukoon entrance.
  T bloomIn({
    Duration? delay,
    Duration duration = SukoonAnimatePresets.bloomInDuration,
    Curve curve = SukoonAnimatePresets.bloomCurve,
    // Seed corner (bottom-start); in RTL that is bottom-right.
    Alignment alignment = const Alignment(0.85, 1),
  }) {
    return fadeIn(delay: delay, duration: duration, curve: curve)
        .scaleXY(
          delay: delay,
          duration: duration,
          curve: curve,
          begin: SukoonAnimatePresets.bloomInBeginScale,
          end: 1,
          alignment: alignment,
        )
        .blurXY(
          delay: delay,
          duration: duration,
          curve: curve,
          begin: SukoonAnimatePresets.bloomInBeginBlur,
          end: 0,
        );
  }

  /// فرقعة البذرة — a quick pop from 0.6 scale with overshoot, for badges,
  /// seed dots, checkmarks and other small confirmations.
  T seedPop({
    Duration? delay,
    Duration duration = SukoonAnimatePresets.seedPopDuration,
    Curve curve = SukoonAnimatePresets.bloomCurve,
  }) {
    return fadeIn(
      delay: delay,
      duration: SukoonMotion.quick,
      curve: curve,
    ).scaleXY(
      delay: delay,
      duration: duration,
      curve: curve,
      begin: SukoonAnimatePresets.seedPopBeginScale,
      end: 1,
    );
  }

  /// انزلاق البتلة — a calm glide in from the start edge (right in RTL,
  /// left in LTR by default) with a fade, for list rows and sheet items.
  ///
  /// [textDirection] defaults to RTL (Arabic-first); pass
  /// [TextDirection.ltr] — or an explicit [begin] offset — to override.
  T petalSlide({
    Duration? delay,
    Duration duration = SukoonAnimatePresets.petalSlideDuration,
    Curve curve = SukoonAnimatePresets.travelCurve,
    TextDirection textDirection = TextDirection.rtl,
    Offset? begin,
  }) {
    final Offset from =
        begin ??
        Offset(
          (textDirection == TextDirection.rtl ? 1 : -1) *
              SukoonAnimatePresets.petalSlideDistance,
          0.04,
        );
    return fadeIn(delay: delay, duration: duration, curve: curve).slide(
      delay: delay,
      duration: duration,
      curve: curve,
      begin: from,
      end: Offset.zero,
    );
  }
}

/// اختصارات على أي عنصر — one-call Seed Bloom entrances without writing
/// `.animate()` first:
///
/// ```dart
/// Card(...).sukoonBloomIn()
/// Badge(...).sukoonSeedPop(delay: 120.ms)
/// ```
extension SukoonWidgetAnimateExtensions on Widget {
  /// See [SukoonAnimateExtensions.bloomIn].
  Animate sukoonBloomIn({Duration? delay, Key? key}) =>
      animate(key: key).bloomIn(delay: delay);

  /// See [SukoonAnimateExtensions.seedPop].
  Animate sukoonSeedPop({Duration? delay, Key? key}) =>
      animate(key: key).seedPop(delay: delay);

  /// See [SukoonAnimateExtensions.petalSlide].
  Animate sukoonPetalSlide({
    Duration? delay,
    Key? key,
    TextDirection textDirection = TextDirection.rtl,
  }) =>
      animate(key: key).petalSlide(delay: delay, textDirection: textDirection);
}
