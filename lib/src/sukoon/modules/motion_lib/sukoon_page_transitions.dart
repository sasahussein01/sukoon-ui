// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 motion library: page-transition pack — fade, slide, scale,
// petal morph, shared axis and circular reveal — as PageRouteBuilders,
// plus a SukoonTransitions facade. RTL-aware; reduced-motion collapses
// every transition to a short fade.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../sukoon_tokens.dart';

/// أنواع انتقالات الصفحات — page transition kinds.
enum SukoonPageTransitionKind {
  /// تلاشي — fade.
  fade('تلاشي'),

  /// انزلاق — slide from the end edge.
  slide('انزلاق'),

  /// تكبير هادئ — gentle scale + fade.
  scale('تكبير'),

  /// تحوّل بتلة — petal-corner morph clip.
  petalMorph('تحوّل بتلة'),

  /// محور مشترك — shared axis (slide + fade along one axis).
  sharedAxis('محور مشترك'),

  /// كشف دائري — circular reveal from a seed point.
  circularReveal('كشف دائري');

  const SukoonPageTransitionKind(this.arabicLabel);

  final String arabicLabel;
}

/// واجهة انتقالات الصفحات — facade building routes for every kind.
///
/// ```dart
/// Navigator.of(context).push(
///   SukoonTransitions.route<void>(
///     kind: SukoonPageTransitionKind.petalMorph,
///     builder: (_) => DetailsScreen(),
///   ),
/// );
/// ```
abstract final class SukoonTransitions {
  /// بناء مسار بنوع الانتقال — build a route of the given [kind].
  static PageRouteBuilder<T> route<T>({
    required SukoonPageTransitionKind kind,
    required WidgetBuilder builder,
    Duration duration = SukoonMotion.travel,
    RouteSettings? settings,
    Offset revealOrigin = const Offset(0.5, 0.85),
  }) {
    return switch (kind) {
      SukoonPageTransitionKind.fade => SukoonFadePageRoute<T>(
        builder: builder,
        duration: duration,
        settings: settings,
      ),
      SukoonPageTransitionKind.slide => SukoonSlidePageRoute<T>(
        builder: builder,
        duration: duration,
        settings: settings,
      ),
      SukoonPageTransitionKind.scale => SukoonScalePageRoute<T>(
        builder: builder,
        duration: duration,
        settings: settings,
      ),
      SukoonPageTransitionKind.petalMorph => SukoonPetalPageRoute<T>(
        builder: builder,
        duration: duration,
        settings: settings,
      ),
      SukoonPageTransitionKind.sharedAxis => SukoonSharedAxisPageRoute<T>(
        builder: builder,
        duration: duration,
        settings: settings,
      ),
      SukoonPageTransitionKind.circularReveal =>
        SukoonCircularRevealPageRoute<T>(
          builder: builder,
          duration: duration,
          settings: settings,
          origin: revealOrigin,
        ),
    };
  }
}

abstract class _SukoonRoute<T> extends PageRouteBuilder<T> {
  _SukoonRoute({
    required WidgetBuilder builder,
    required Duration duration,
    super.settings,
  }) : super(
         pageBuilder: (
           BuildContext context,
           Animation<double> animation,
           Animation<double> secondaryAnimation,
         ) => builder(context),
         transitionDuration: duration,
         reverseTransitionDuration: duration,
       );

  /// منحنى الدخول — entrance curve.
  Curve get curve => SukoonMotion.travelCurve;

  /// بناء الانتقال — build the transition for eased [t] (0…1).
  Widget buildTransition(
    BuildContext context,
    double t,
    bool exiting,
    Widget child,
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    final Animation<double> curved = CurvedAnimation(
      parent: animation,
      curve: curve,
      reverseCurve: curve.flipped,
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (BuildContext context, Widget? inner) => buildTransition(
        context,
        curved.value.clamp(0.0, 1.0),
        animation.status == AnimationStatus.reverse,
        inner!,
      ),
      child: child,
    );
  }
}

/// انتقال تلاشي — fade page route.
class SukoonFadePageRoute<T> extends _SukoonRoute<T> {
  SukoonFadePageRoute({
    required super.builder,
    super.duration = SukoonMotion.travel,
    super.settings,
  });

  @override
  Widget buildTransition(
    BuildContext context,
    double t,
    bool exiting,
    Widget child,
  ) => Opacity(opacity: t, child: child);
}

/// انتقال انزلاق من حافة النهاية — slide-from-end page route (RTL-safe).
class SukoonSlidePageRoute<T> extends _SukoonRoute<T> {
  SukoonSlidePageRoute({
    required super.builder,
    super.duration = SukoonMotion.travel,
    super.settings,
  });

  @override
  Widget buildTransition(
    BuildContext context,
    double t,
    bool exiting,
    Widget child,
  ) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double dx = (rtl ? -1 : 1) * (1 - t) * 0.22;
    return FractionalTranslation(
      translation: Offset(dx, 0),
      child: Opacity(opacity: 0.35 + 0.65 * t, child: child),
    );
  }
}

/// انتقال تكبير هادئ — scale + fade page route.
class SukoonScalePageRoute<T> extends _SukoonRoute<T> {
  SukoonScalePageRoute({
    required super.builder,
    super.duration = SukoonMotion.travel,
    super.settings,
  });

  @override
  Curve get curve => SukoonMotion.bloomCurve;

  @override
  Widget buildTransition(
    BuildContext context,
    double t,
    bool exiting,
    Widget child,
  ) {
    return Transform.scale(
      scale: 0.92 + 0.08 * t,
      child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
    );
  }
}

/// انتقال تحوّل البتلة — petal-morph page route.
///
/// The incoming page is clipped by a petal shape whose seed corner
/// (bottom-start) blooms open until the page is fully revealed.
class SukoonPetalPageRoute<T> extends _SukoonRoute<T> {
  SukoonPetalPageRoute({
    required super.builder,
    super.duration = const Duration(milliseconds: 520),
    super.settings,
  });

  @override
  Curve get curve => SukoonMotion.bloomCurve;

  @override
  Widget buildTransition(
    BuildContext context,
    double t,
    bool exiting,
    Widget child,
  ) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return ClipPath(
      clipper: _PetalRevealClipper(progress: t, rtl: rtl),
      child: Transform.scale(
        scale: 0.97 + 0.03 * t,
        child: Opacity(opacity: (0.4 + 0.6 * t).clamp(0.0, 1.0), child: child),
      ),
    );
  }
}

class _PetalRevealClipper extends CustomClipper<Path> {
  const _PetalRevealClipper({required this.progress, required this.rtl});

  final double progress;
  final bool rtl;

  @override
  Path getClip(Size size) {
    if (progress >= 1) return Path()..addRect(Offset.zero & size);
    // Inset shrinks to zero; corner radius morphs from huge petal to 0.
    final double inset = (1 - progress) * size.shortestSide * 0.16;
    final Rect rect = Rect.fromLTRB(
      inset,
      inset,
      size.width - inset,
      size.height - inset,
    );
    final double big = (1 - progress) * size.shortestSide * 0.42 + 24;
    final double seed = (1 - progress) * 10 + 6;
    return Path()..addRRect(
      RRect.fromRectAndCorners(
        rect,
        topLeft: Radius.circular(rtl ? big : big),
        topRight: Radius.circular(big),
        bottomRight: Radius.circular(big),
        bottomLeft: Radius.circular(rtl ? big : seed),
      ),
    );
  }

  @override
  bool shouldReclip(_PetalRevealClipper old) =>
      old.progress != progress || old.rtl != rtl;
}

/// انتقال المحور المشترك — shared-axis page route.
///
/// Forward: incoming slides up the axis while fading in; the axis can be
/// horizontal (default, RTL-aware) or vertical.
class SukoonSharedAxisPageRoute<T> extends _SukoonRoute<T> {
  SukoonSharedAxisPageRoute({
    required super.builder,
    super.duration = SukoonMotion.travel,
    super.settings,
    this.axis = Axis.horizontal,
  });

  /// محور الانتقال — transition axis.
  final Axis axis;

  @override
  Widget buildTransition(
    BuildContext context,
    double t,
    bool exiting,
    Widget child,
  ) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final Offset offset = axis == Axis.horizontal
        ? Offset((rtl ? -1 : 1) * (1 - t) * 0.12, 0)
        : Offset(0, (1 - t) * 0.08);
    return FractionalTranslation(
      translation: offset,
      child: Opacity(opacity: t, child: child),
    );
  }
}

/// انتقال الكشف الدائري — circular-reveal page route from [origin].
class SukoonCircularRevealPageRoute<T> extends _SukoonRoute<T> {
  SukoonCircularRevealPageRoute({
    required super.builder,
    super.duration = const Duration(milliseconds: 560),
    super.settings,
    this.origin = const Offset(0.5, 0.85),
  });

  /// نقطة البذرة كنسب من الشاشة — reveal origin as screen fractions.
  final Offset origin;

  @override
  Widget buildTransition(
    BuildContext context,
    double t,
    bool exiting,
    Widget child,
  ) {
    return ClipPath(
      clipper: _CircleRevealClipper(progress: t, origin: origin),
      child: child,
    );
  }
}

class _CircleRevealClipper extends CustomClipper<Path> {
  const _CircleRevealClipper({required this.progress, required this.origin});

  final double progress;
  final Offset origin;

  @override
  Path getClip(Size size) {
    final Offset center = Offset(
      origin.dx * size.width,
      origin.dy * size.height,
    );
    final double maxRadius = <double>[
      (center - Offset.zero).distance,
      (center - Offset(size.width, 0)).distance,
      (center - Offset(0, size.height)).distance,
      (center - Offset(size.width, size.height)).distance,
    ].reduce(math.max);
    return Path()
      ..addOval(Rect.fromCircle(center: center, radius: maxRadius * progress));
  }

  @override
  bool shouldReclip(_CircleRevealClipper old) =>
      old.progress != progress || old.origin != origin;
}
