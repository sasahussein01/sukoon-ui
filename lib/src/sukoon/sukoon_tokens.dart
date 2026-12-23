// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file. Sukoon UI is a modified fork of the Flutter
// Material UI library (material_ui 1.14.0); see UPSTREAM.md.

import 'package:flutter/widgets.dart';

/// Sukoon design tokens: one coordinated system for color, shape, spacing,
/// typography and motion. Every Sukoon component reads from these values so
/// the whole interface feels like one material: calm matte stone, a golden
/// seed, and liquid glass only where it lifts the experience.
abstract final class SukoonColors {
  // Light — warm ivory stone.
  static const Color lightBackground = Color(0xFFF5F2EB);
  static const Color lightSurface = Color(0xFFFFFEF9);
  static const Color lightSurfaceLow = Color(0xFFFBF8F1);
  static const Color lightSurfaceContainer = Color(0xFFEEE9DC);
  static const Color lightSurfaceHigh = Color(0xFFE6DFCE);
  static const Color lightInk = Color(0xFF17211D);
  static const Color lightMuted = Color(0xFF64736B);
  static const Color lightPrimary = Color(0xFF0B6552);
  static const Color lightPrimaryDeep = Color(0xFF14493C);
  static const Color lightPrimaryContainer = Color(0xFFD9EADF);
  static const Color lightOnPrimaryContainer = Color(0xFF0F3A2F);
  static const Color lightSecondary = Color(0xFF5B7268);
  static const Color lightSecondaryContainer = Color(0xFFE2E9E0);
  static const Color lightSeed = Color(0xFFB57E24); // golden seed accent
  static const Color lightSeedContainer = Color(0xFFF6E7C8);
  static const Color lightOutline = Color(0xFFD8D0BE);
  static const Color lightOutlineVariant = Color(0xFFE7E0CF);
  static const Color lightError = Color(0xFFB3261E);
  static const Color lightErrorContainer = Color(0xFFF9DEDC);

  // Dark — deep forest stone, never pure black.
  static const Color darkBackground = Color(0xFF0D1411);
  static const Color darkSurface = Color(0xFF16201B);
  static const Color darkSurfaceLow = Color(0xFF121B16);
  static const Color darkSurfaceContainer = Color(0xFF1D2A23);
  static const Color darkSurfaceHigh = Color(0xFF27362E);
  static const Color darkInk = Color(0xFFEDF3EE);
  static const Color darkMuted = Color(0xFFA3B4AA);
  static const Color darkPrimary = Color(0xFF7FD1B9);
  static const Color darkOnPrimary = Color(0xFF0B2E24);
  static const Color darkPrimaryContainer = Color(0xFF1E4A3C);
  static const Color darkOnPrimaryContainer = Color(0xFFC9EBDD);
  static const Color darkSecondary = Color(0xFFB9CFC2);
  static const Color darkSecondaryContainer = Color(0xFF2A3B33);
  static const Color darkSeed = Color(0xFFE4B96E);
  static const Color darkSeedContainer = Color(0xFF4A3A1C);
  static const Color darkOutline = Color(0xFF3A4A41);
  static const Color darkOutlineVariant = Color(0xFF2A3830);
  static const Color darkError = Color(0xFFF2B8B5);
  static const Color darkErrorContainer = Color(0xFF8C1D18);
}

abstract final class SukoonRadius {
  static const double xs = 10;
  static const double sm = 14;
  static const double md = 20;
  static const double lg = 28;
  static const double xl = 36;
  static const double pill = 999;

  /// The signature petal corner: three generous corners and one small
  /// "seed" corner. In RTL the small corner mirrors automatically when
  /// [BorderRadiusDirectional] is used.
  static const BorderRadiusDirectional petal = BorderRadiusDirectional.only(
    topStart: Radius.circular(lg),
    topEnd: Radius.circular(lg),
    bottomEnd: Radius.circular(lg),
    bottomStart: Radius.circular(xs),
  );

  static const BorderRadiusDirectional petalLarge =
      BorderRadiusDirectional.only(
        topStart: Radius.circular(xl),
        topEnd: Radius.circular(xl),
        bottomEnd: Radius.circular(xl),
        bottomStart: Radius.circular(sm),
      );

  static const BorderRadiusDirectional petalSmall =
      BorderRadiusDirectional.only(
        topStart: Radius.circular(md),
        topEnd: Radius.circular(md),
        bottomEnd: Radius.circular(md),
        bottomStart: Radius.circular(8),
      );

  /// Fixed-direction petal for APIs that require [BorderRadius]
  /// (for example [OutlineInputBorder]). Seed corner bottom-left.
  static const BorderRadius petalSmallFixed = BorderRadius.only(
    topLeft: Radius.circular(md),
    topRight: Radius.circular(md),
    bottomRight: Radius.circular(md),
    bottomLeft: Radius.circular(8),
  );

  static const BorderRadius petalFixed = BorderRadius.only(
    topLeft: Radius.circular(lg),
    topRight: Radius.circular(lg),
    bottomRight: Radius.circular(lg),
    bottomLeft: Radius.circular(xs),
  );
}

abstract final class SukoonSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double page = 20;
  static const double touch = 48;
}

/// Seed Bloom motion: anticipation → bloom → settle.
/// Elements contract toward their seed point, unfold like a petal, then
/// settle elastically in shape only — never bouncing position.
abstract final class SukoonMotion {
  static const Duration anticipation = Duration(milliseconds: 140);
  static const Duration bloom = Duration(milliseconds: 320);
  static const Duration settle = Duration(milliseconds: 460);
  static const Duration travel = Duration(milliseconds: 380);
  static const Duration quick = Duration(milliseconds: 180);

  /// Signature bloom curve with a gentle overshoot in shape.
  static const Curve bloomCurve = Cubic(0.22, 1.36, 0.36, 1.0);

  /// Calm travel curve for elements moving across the screen.
  static const Curve travelCurve = Cubic(0.65, 0.0, 0.2, 1.0);

  /// Soft clay press curve.
  static const Curve pressCurve = Cubic(0.34, 1.4, 0.64, 1.0);
}

abstract final class SukoonType {
  /// Latin / numerals: Inter, metrically close to SF Pro, tight tracking.
  static const String latinFamily = 'SukoonSans';

  /// Arabic: IBM Plex Sans Arabic.
  static const String arabicFamily = 'SukoonArabic';

  static const List<String> fallback = <String>[arabicFamily, latinFamily];
}

/// Elevation tokens — Sukoon prefers tonal layering and hairline outlines
/// over heavy shadows; elevation stays whisper-soft.
abstract final class SukoonElevation {
  static const double flat = 0;
  static const double card = 0.6;
  static const double raised = 2;
  static const double floating = 4;
  static const double overlay = 8;
}

/// Responsive breakpoints (logical pixels).
abstract final class SukoonBreakpoints {
  /// Phones.
  static const double compact = 600;

  /// Tablets / foldables.
  static const double medium = 1024;

  /// Desktop / large tablets.
  static const double expanded = 1440;
}
