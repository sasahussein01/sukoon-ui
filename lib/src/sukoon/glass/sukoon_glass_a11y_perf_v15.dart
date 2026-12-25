// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Accessibility + performance hardening for Sukoon Glass (v15).
///
/// Glass is beautiful until text sits on a busy backdrop or a weak GPU
/// melts under stacked blurs. These helpers make both failure modes
/// measurable and fixable at runtime instead of by eyeballing screenshots.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'sukoon_glass_tokens.dart';

/// WCAG contrast math for ink-on-glass decisions.
abstract final class SukoonGlassA11yContrast {
  /// Relative luminance (WCAG 2.x).
  static double luminance(Color color) {
    double channel(double v) =>
        v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * channel(color.r) +
        0.7152 * channel(color.g) +
        0.0722 * channel(color.b);
  }

  /// Contrast ratio between two colours, 1.0–21.0.
  static double ratio(Color a, Color b) {
    final la = luminance(a);
    final lb = luminance(b);
    final hi = math.max(la, lb);
    final lo = math.min(la, lb);
    return (hi + 0.05) / (lo + 0.05);
  }

  /// Effective colour of [tint] at [alpha] composited over [backdrop] —
  /// what the eye actually sees through the glass.
  static Color composite(Color tint, double alpha, Color backdrop) =>
      Color.alphaBlend(tint.withValues(alpha: alpha), backdrop);

  /// Whether [ink] on glass ([tint]/[alpha] over [backdrop]) meets WCAG
  /// AA for body text (4.5) or large text (3.0).
  static bool meetsAA({
    required Color ink,
    required Color tint,
    required double alpha,
    required Color backdrop,
    bool largeText = false,
  }) => ratio(ink, composite(tint, alpha, backdrop)) >= (largeText ? 3 : 4.5);

  /// Smallest tint alpha (0–1, step 0.02) that makes [ink] pass AA over
  /// [backdrop], or null if even opaque tint fails (pick another ink).
  static double? minAlphaForAA({
    required Color ink,
    required Color tint,
    required Color backdrop,
    bool largeText = false,
  }) {
    for (double a = 0.1; a <= 1.001; a += 0.02) {
      if (meetsAA(
        ink: ink,
        tint: tint,
        alpha: math.min(a, 1),
        backdrop: backdrop,
        largeText: largeText,
      )) {
        return math.min(a, 1);
      }
    }
    return null;
  }
}

/// Runtime blur budget enforcement: counts live glass surfaces in a subtree
/// and reports when the stack exceeds a calm frame budget, so studios and
/// devtools can warn before a screen janks on a mid-range phone.
class SukoonGlassPerfReport {
  const SukoonGlassPerfReport({
    required this.surfaceCount,
    required this.estimatedBlurCost,
    required this.withinBudget,
  });

  final int surfaceCount;

  /// Rough relative cost: sum of blur radii of registered surfaces.
  final double estimatedBlurCost;
  final bool withinBudget;

  @override
  String toString() =>
      'SukoonGlassPerfReport(surfaces: $surfaceCount, '
      'blurCost: ${estimatedBlurCost.toStringAsFixed(1)}, '
      'withinBudget: $withinBudget)';
}

/// Registry glass surfaces can report into during development.
class SukoonGlassPerfRegistry {
  SukoonGlassPerfRegistry._();

  static final SukoonGlassPerfRegistry instance = SukoonGlassPerfRegistry._();

  final Map<Object, double> _surfaces = {};

  /// Blur-cost ceiling for a calm 60fps frame on a mid-range device.
  static const double blurBudget = 160;

  void register(Object key, double blurRadius) => _surfaces[key] = blurRadius;
  void unregister(Object key) => _surfaces.remove(key);
  void clear() => _surfaces.clear();

  SukoonGlassPerfReport report() {
    final cost = _surfaces.values.fold<double>(0, (a, b) => a + b);
    return SukoonGlassPerfReport(
      surfaceCount: _surfaces.length,
      estimatedBlurCost: cost,
      withinBudget: cost <= blurBudget,
    );
  }
}

/// Picks a readable ink for glass over [backdrop]: dark ink on light
/// backdrops, ivory ink on dark ones, decided by measured luminance —
/// not by guessing from the theme brightness.
Color sukoonGlassAutoInk(Color backdrop) =>
    SukoonGlassA11yContrast.luminance(backdrop) > 0.35
    ? SukoonGlassColors.ink
    : SukoonGlassColors.inkDark;

/// Semantics wrapper giving glass controls a minimum 48dp touch target
/// without changing their visual size.
class SukoonGlassTouchTarget extends StatelessWidget {
  const SukoonGlassTouchTarget({
    super.key,
    required this.child,
    this.minSize = 48,
  });

  final Widget child;
  final double minSize;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minWidth: minSize, minHeight: minSize),
    child: Center(widthFactor: 1, heightFactor: 1, child: child),
  );
}
