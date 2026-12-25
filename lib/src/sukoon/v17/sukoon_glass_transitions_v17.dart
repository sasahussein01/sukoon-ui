// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v17 — glass shared-element transitions across screens.
///
/// A glass card tapped in a list becomes the glass header of the next
/// screen: same petal shape, same frost, blur deepening as it grows —
/// the iPhone-style continuity that makes an app feel like one place.
/// Built on [Hero] with a calm flight shuttle (petal radius morphs,
/// content cross-fades, no glow trail), plus a matching page route
/// whose backdrop wash cross-fades instead of sliding harshly.
///
/// Reduced motion turns flights into instant cuts with a soft fade.
library;

import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/material.dart' show Colors, Material, MaterialType;
import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_tokens.dart';

/// Wrap a glass element that continues onto the next screen.
///
/// Use the same [tag] on both screens. [radius] is the resting petal
/// radius; during flight it morphs toward [flightRadius].
class SukoonGlassSharedV17 extends StatelessWidget {
  const SukoonGlassSharedV17({
    super.key,
    required this.tag,
    this.radius = 26,
    this.flightRadius = 34,
    this.blur = 22,
    this.tintOpacity = 0.46,
    this.dark = false,
    required this.child,
  });

  final Object tag;
  final double radius;
  final double flightRadius;
  final double blur;
  final double tintOpacity;
  final bool dark;
  final Widget child;

  Widget _surface(
    BuildContext context,
    double r,
    double b,
    double tint,
    Widget content,
  ) {
    final TextDirection dir = Directionality.of(context);
    return ClipRRect(
      borderRadius: sukoonGlassPetalRadius(r, dir),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: b, sigmaY: b),
        child: Container(
          decoration: BoxDecoration(
            color: (dark ? const Color(0xFF1C221C) : const Color(0xFFFBF9F1))
                .withValues(alpha: tint),
            borderRadius: sukoonGlassPetalRadius(r, dir),
            border: Border.all(
              color: (dark ? Colors.white : Colors.black).withValues(
                alpha: dark ? 0.14 : 0.07,
              ),
            ),
          ),
          child: content,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      return _surface(context, radius, blur, tintOpacity, child);
    }
    return Hero(
      tag: tag,
      flightShuttleBuilder:
          (
            BuildContext flightContext,
            Animation<double> animation,
            HeroFlightDirection direction,
            BuildContext fromContext,
            BuildContext toContext,
          ) {
            // Hero contexts expose the Hero widget; our parameters ride
            // on the surface widget we gave it as its child.
            final _SharedSurface from =
                (fromContext.widget as Hero).child as _SharedSurface;
            final _SharedSurface to =
                (toContext.widget as Hero).child as _SharedSurface;
            return AnimatedBuilder(
              animation: animation,
              builder: (BuildContext context, Widget? _) {
                final double t = Curves.easeInOutCubic.transform(
                  animation.value,
                );
                final double r = lerpDouble(from.radius, to.radius, t)!;
                final double b = lerpDouble(from.blur, to.blur, t)!;
                final double tint = lerpDouble(
                  from.tintOpacity,
                  to.tintOpacity,
                  t,
                )!;
                // Content cross-fades midway so text never stretches.
                final Widget content = t < 0.5
                    ? Opacity(opacity: 1 - t * 2, child: from.child)
                    : Opacity(opacity: (t - 0.5) * 2, child: to.child);
                return Material(
                  type: MaterialType.transparency,
                  child: _surface(context, r, b, tint, content),
                );
              },
            );
          },
      child: _SharedSurface(
        radius: radius,
        blur: blur,
        tintOpacity: tintOpacity,
        dark: dark,
        child: child,
      ),
    );
  }
}

/// Surface carrying its glass parameters so the Hero flight shuttle can
/// morph radius/blur/tint between the two screens.
class _SharedSurface extends StatelessWidget {
  const _SharedSurface({
    required this.radius,
    required this.blur,
    required this.tintOpacity,
    required this.dark,
    required this.child,
  });

  final double radius;
  final double blur;
  final double tintOpacity;
  final bool dark;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SukoonGlassSharedV17(
      tag: Object(),
      radius: radius,
      blur: blur,
      tintOpacity: tintOpacity,
      dark: dark,
      child: child,
    )._surface(context, radius, blur, tintOpacity, child);
  }
}

/// Page route that pairs with [SukoonGlassSharedV17]: the page fades and
/// settles with a slight scale while shared glass flies above it.
class SukoonGlassPageRouteV17<T> extends PageRouteBuilder<T> {
  SukoonGlassPageRouteV17({
    required WidgetBuilder builder,
    super.settings,
    this.duration = const Duration(milliseconds: 460),
  }) : super(
         pageBuilder: (
           BuildContext context,
           Animation<double> animation,
           Animation<double> secondary,
         ) => builder(context),
         transitionDuration: duration,
         reverseTransitionDuration: const Duration(milliseconds: 360),
         transitionsBuilder:
             (
               BuildContext context,
               Animation<double> animation,
               Animation<double> secondary,
               Widget child,
             ) {
               final bool reduceMotion =
                   MediaQuery.maybeOf(context)?.disableAnimations ?? false;
               if (reduceMotion) {
                 return FadeTransition(opacity: animation, child: child);
               }
               final Animation<double> curved = CurvedAnimation(
                 parent: animation,
                 curve: Curves.easeOutCubic,
                 reverseCurve: Curves.easeInCubic,
               );
               return FadeTransition(
                 opacity: curved,
                 child: ScaleTransition(
                   scale: Tween<double>(begin: 0.985, end: 1).animate(curved),
                   child: child,
                 ),
               );
             },
       );

  final Duration duration;
}

/// Push [page] with the glass transition. One line for apps:
///
/// ```dart
/// SukoonGlassNavV17.push(context, const WalletScreen());
/// ```
abstract final class SukoonGlassNavV17 {
  static Future<T?> push<T>(BuildContext context, Widget page) {
    return Navigator.of(context)
        .push<T>(SukoonGlassPageRouteV17<T>(builder: (_) => page));
  }
}
