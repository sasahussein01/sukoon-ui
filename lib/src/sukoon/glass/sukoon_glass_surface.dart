// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Glass Island (v14) surfaces: frosted matte glass, procedural calm
/// backdrop, card / sheet / dialog / toast.
///
/// Frost recipe (concept D): backdrop blur + translucent white tint +
/// hairline specular edge + a faint top sheen + one quiet shadow. No glow,
/// no aurora, no neon. The only signature marks are the optional petal
/// seed corner and the small gold seed dot.
library;

import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../theme.dart';
import 'sukoon_glass_tokens.dart';

/// A frosted matte glass surface.
///
/// Registers with [SukoonBlurBudget.shared] (unless inside a
/// [SukoonBlurGuard]); when the budget is full or transparency is reduced,
/// it falls back to solid frost. Blur is wrapped in a [RepaintBoundary].
class SukoonGlassSurface extends StatefulWidget {
  const SukoonGlassSurface({
    super.key,
    required this.child,
    this.tokens,
    this.padding,
    this.radius,
    this.onTap,
    this.petal = false,
    this.seedDot = false,

    /// Legacy (pre-v14) blur override; prefer [tokens].
    this.blur,
  });

  final Widget child;
  final SukoonGlassTokens? tokens;
  final EdgeInsetsGeometry? padding;

  /// Corner radius override; defaults to `tokens.radius`.
  final double? radius;
  final VoidCallback? onTap;

  /// Use the petal seed corner instead of symmetric corners.
  final bool petal;

  /// Show the small gold seed dot at the top-end corner.
  final bool seedDot;

  final double? blur;

  @override
  State<SukoonGlassSurface> createState() => _SukoonGlassSurfaceState();
}

class _SukoonGlassSurfaceState extends State<SukoonGlassSurface> {
  final Object _budgetId = Object();
  bool _registered = false;
  bool _budgetAllowed = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final SukoonBlurScope? scope = SukoonBlurScope.maybeOf(context);
    if (scope != null) {
      // The guard owns the slot; don't register individually.
      if (_registered) {
        SukoonBlurBudget.shared.unregister(_budgetId);
        _registered = false;
      }
      _budgetAllowed = scope.allowed;
    } else if (!_registered) {
      _budgetAllowed = SukoonBlurBudget.shared.register(_budgetId);
      _registered = _budgetAllowed;
    }
  }

  @override
  void dispose() {
    if (_registered) SukoonBlurBudget.shared.unregister(_budgetId);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool themeDark = Theme.of(context).brightness == Brightness.dark;
    SukoonGlassTokens tokens =
        widget.tokens ??
        (themeDark ? SukoonGlassTokens.onyxOlive : SukoonGlassTokens.ivory);
    if (widget.blur != null) tokens = tokens.copyWith(blur: widget.blur);
    if (widget.radius != null) {
      tokens = tokens.copyWith(radius: widget.radius);
    }
    tokens = SukoonGlassAccessibilityScope.of(context).resolve(tokens);

    final TextDirection dir = Directionality.of(context);
    final BorderRadius br = widget.petal
        ? sukoonGlassPetalRadius(tokens.radius, dir)
        : BorderRadius.circular(tokens.radius);
    final bool solid = tokens.blur <= 0 || !_budgetAllowed;
    final double tintAlpha = solid
        ? (tokens.tintOpacity < 0.85 ? 0.88 : tokens.tintOpacity)
        : tokens.tintOpacity;
    final Color solidTint = tokens.dark
        ? const Color(0xFF23281B)
        : const Color(0xFFF7F4EA);

    Widget inner = Padding(
      padding: widget.padding ?? EdgeInsets.zero,
      child: widget.child,
    );
    if (widget.seedDot) {
      inner = Stack(
        children: <Widget>[
          inner,
          const PositionedDirectional(
            top: 12,
            end: 14,
            child: SukoonGlassSeed(size: 7),
          ),
        ],
      );
    }
    inner = DefaultTextStyle.merge(
      style: TextStyle(color: sukoonGlassInk(tokens.dark)),
      child: inner,
    );

    final BoxDecoration decoration = BoxDecoration(
      borderRadius: br,
      color: solid
          ? Color.alphaBlend(
              tokens.tintColor.withValues(alpha: tintAlpha * 0.55),
              solidTint,
            )
          : tokens.tintColor.withValues(alpha: tintAlpha),
      border: Border.all(
        color: (tokens.dark ? Colors.white : Colors.white).withValues(
          alpha: tokens.edgeOpacity,
        ),
        width: 0.8,
      ),
      gradient: solid
          ? null
          : LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Colors.white.withValues(alpha: tokens.dark ? 0.08 : 0.22),
                Colors.white.withValues(alpha: 0),
              ],
              stops: const <double>[0, 0.45],
            ),
    );

    Widget surface = Container(decoration: decoration, child: inner);
    if (!solid) {
      surface = ClipRRect(
        borderRadius: br,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: tokens.blur, sigmaY: tokens.blur),
          child: surface,
        ),
      );
    } else {
      surface = ClipRRect(borderRadius: br, child: surface);
    }

    // One quiet shadow — depth without glow.
    surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: br,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF1E241E)
                .withValues(alpha: 0.10 * tokens.depth + 0.03),
            blurRadius: 18 * tokens.depth + 6,
            offset: Offset(0, 6 * tokens.depth + 2),
          ),
        ],
      ),
      child: RepaintBoundary(child: surface),
    );

    if (widget.onTap != null) {
      surface = Semantics(
        button: true,
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: surface,
        ),
      );
    }
    return surface;
  }
}

/// Procedural calm backdrop: soft sage/olive/ivory gradient with matte
/// tonal pools (low alpha, blurred by gradient falloff — not glow).
/// Glass sits on this; the backdrop itself never blurs.
class SukoonBackdrop extends StatelessWidget {
  const SukoonBackdrop({
    super.key,
    this.preset = SukoonGlassPreset.ivoryGlass,
    required this.child,
    this.dark,
  });

  final SukoonGlassPreset preset;
  final Widget child;

  /// Overrides the preset's inherent brightness.
  final bool? dark;

  @override
  Widget build(BuildContext context) {
    final bool isDark = dark ?? preset.isDark;
    final List<Color> colors = preset.backdropColorsFor(isDark);
    Widget pool(double d, Color c, double a) => Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: <Color>[
            c.withValues(alpha: a),
            c.withValues(alpha: 0),
          ],
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: colors,
            ),
          ),
        ),
        PositionedDirectional(
          top: -120,
          end: -80,
          child: pool(
            340,
            isDark ? SukoonGlassColors.olive : SukoonGlassColors.sage,
            isDark ? 0.3 : 0.3,
          ),
        ),
        PositionedDirectional(
          top: 240,
          start: -140,
          child: pool(360, SukoonGlassColors.gold, isDark ? 0.14 : 0.2),
        ),
        PositionedDirectional(
          bottom: -160,
          end: -40,
          child: pool(
            400,
            isDark ? SukoonGlassColors.sage : SukoonGlassColors.olive,
            isDark ? 0.26 : 0.24,
          ),
        ),
        child,
      ],
    );
  }
}

/// A glass card: petal corner + seed dot by default, iPhone spacing.
class SukoonGlassCard extends StatelessWidget {
  const SukoonGlassCard({
    super.key,
    required this.child,
    this.tokens,
    this.padding = const EdgeInsets.all(20),
    this.radius,
    this.onTap,
    this.petal = true,
    this.seedDot = false,
  });

  final Widget child;
  final SukoonGlassTokens? tokens;
  final EdgeInsetsGeometry padding;
  final double? radius;
  final VoidCallback? onTap;
  final bool petal;
  final bool seedDot;

  @override
  Widget build(BuildContext context) {
    return SukoonGlassSurface(
      tokens: tokens,
      padding: padding,
      radius: radius ?? 28,
      onTap: onTap,
      petal: petal,
      seedDot: seedDot,
      child: child,
    );
  }
}

/// A glass bottom sheet. Use [SukoonGlassSheet.show] to present it, or
/// place it directly in a stack.
class SukoonGlassSheet extends StatelessWidget {
  const SukoonGlassSheet({
    super.key,
    required this.child,
    this.title,
    this.tokens,
  });

  final Widget child;
  final String? title;
  final SukoonGlassTokens? tokens;

  /// Presents the sheet over a calm scrim; resolves with the pop result.
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    String? title,
    SukoonGlassTokens? tokens,
  }) {
    final bool reduced =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'إغلاق',
      barrierColor: const Color(0xFF101208).withValues(alpha: 0.32),
      transitionDuration: reduced
          ? Duration.zero
          : const Duration(milliseconds: 340),
      pageBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
          ) => Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: SukoonGlassSheet(
                title: title,
                tokens: tokens,
                child: child,
              ),
            ),
          ),
      transitionBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
            Widget child,
          ) => SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0, 0.12),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: FadeTransition(opacity: animation, child: child),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: title ?? 'ورقة زجاجية',
      child: SukoonGlassSurface(
        tokens: tokens,
        radius: 32,
        petal: true,
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: sukoonGlassInk(dark).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            if (title != null) ...<Widget>[
              const SizedBox(height: 16),
              Text(
                title!,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: sukoonGlassInk(dark),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Flexible(child: child),
          ],
        ),
      ),
    );
  }
}

/// A centred glass dialog. Use [SukoonGlassDialog.show] to present it.
class SukoonGlassDialog extends StatelessWidget {
  const SukoonGlassDialog({
    super.key,
    this.title,
    this.content,
    this.child,
    this.actions = const <Widget>[],
    this.tokens,
  });

  final String? title;

  /// Body text (used when [child] is null).
  final String? content;
  final Widget? child;
  final List<Widget> actions;
  final SukoonGlassTokens? tokens;

  /// Presents the dialog; resolves with the pop result.
  static Future<T?> show<T>(
    BuildContext context, {
    String? title,
    String? content,
    Widget? child,
    List<Widget> actions = const <Widget>[],
    SukoonGlassTokens? tokens,
  }) {
    final bool reduced =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'إغلاق',
      barrierColor: const Color(0xFF101208).withValues(alpha: 0.32),
      transitionDuration: reduced
          ? Duration.zero
          : const Duration(milliseconds: 280),
      pageBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
          ) => Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: SukoonGlassDialog(
                title: title,
                content: content,
                actions: actions,
                tokens: tokens,
                child: child,
              ),
            ),
          ),
      transitionBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
            Widget child,
          ) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: title ?? 'حوار',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SukoonGlassSurface(
          tokens: tokens,
          radius: 30,
          petal: true,
          seedDot: true,
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (title != null)
                Text(
                  title!,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                    color: sukoonGlassInk(dark),
                  ),
                ),
              if (content != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  content!,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.55,
                    color: sukoonGlassMutedInk(dark),
                  ),
                ),
              ],
              if (child != null) ...<Widget>[
                const SizedBox(height: 14),
                child!,
              ],
              if (actions.isNotEmpty) ...<Widget>[
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    for (int i = 0; i < actions.length; i++) ...<Widget>[
                      if (i > 0) const SizedBox(width: 10),
                      actions[i],
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A small black-island toast with the gold seed. Present with
/// [SukoonGlassToast.show]; it dismisses itself.
class SukoonGlassToast extends StatelessWidget {
  const SukoonGlassToast({super.key, required this.message, this.icon});

  final String message;
  final IconData? icon;

  /// Shows the toast near the bottom of the screen for [duration].
  /// The returned future completes when it has left the screen.
  static Future<void> show(
    BuildContext context,
    String message, {
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    final OverlayState overlay = Overlay.of(context);
    final bool reduced =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final Completer<void> done = Completer<void>();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext context) => Positioned(
        left: 20,
        right: 20,
        bottom: 28,
        child: IgnorePointer(
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: reduced
                  ? Duration.zero
                  : const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double t, Widget? child) =>
                  Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, 12 * (1 - t)),
                      child: child,
                    ),
                  ),
              child: SukoonGlassToast(message: message, icon: icon),
            ),
          ),
        ),
      ),
    );
    overlay.insert(entry);
    Timer(duration, () {
      entry.remove();
      if (!done.isCompleted) done.complete();
    });
    return done.future;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: message,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        decoration: BoxDecoration(
          color: SukoonGlassColors.island,
          borderRadius: sukoonGlassPetalRadius(22, Directionality.of(context)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0xFF1E241E).withValues(alpha: 0.18),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 19, color: SukoonGlassColors.sageSoft),
              const SizedBox(width: 10),
            ] else ...<Widget>[
              const SukoonGlassSeed(size: 8),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                  color: SukoonGlassColors.inkDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
