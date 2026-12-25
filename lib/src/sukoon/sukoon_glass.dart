// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Liquid Glass integration: Sukoon UI depends on liquid_glass_widgets
// 1.32.1 (MIT, see LICENSE-LIQUID_GLASS_WIDGETS) and tunes its shader glass
// to the Sukoon palette — calm frost, soft specular rim, jelly physics —
// for navigation bars, app bars, sheets, dialogs and floating actions.
// Solid stone surfaces remain the default for content; glass is reserved
// for chrome that floats above content.

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../color_scheme.dart';
import '../theme.dart';
import 'sukoon_shapes.dart';
import 'sukoon_tokens.dart';

/// Calm Sukoon-tuned liquid glass settings.
lg.LiquidGlassSettings sukoonGlassSettings(
  BuildContext context, {
  double blur = 20,
  double thickness = 18,
}) {
  final bool dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
  return lg.LiquidGlassSettings(
    blur: blur,
    thickness: thickness,
    glassColor: dark ? const Color(0x1AFFFFFF) : const Color(0x40FFFFFF),
    chromaticAberration: 0.002,
    lightIntensity: dark ? 0.32 : 0.28,
    saturation: 1.05,
    refractiveIndex: 1.1,
    glowIntensity: 0.0, // v14: glow removed from defaults
    shadowElevation: 0.25,
  );
}

/// A Sukoon glass surface: real shader blur + specular rim from
/// liquid_glass_widgets, shaped with Sukoon's generous radius.
class SukoonGlassSurface extends StatelessWidget {
  const SukoonGlassSurface({
    super.key,
    required this.child,
    this.radius = SukoonRadius.xl,
    this.padding,
    this.blur = 20,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double blur;

  @override
  Widget build(BuildContext context) {
    return lg.AdaptiveGlass(
      shape: lg.LiquidRoundedSuperellipse(borderRadius: radius),
      settings: sukoonGlassSettings(context, blur: blur),
      quality: lg.GlassQuality.premium,
      child: padding == null ? child : Padding(padding: padding!, child: child),
    );
  }
}

/// Floating glass bottom navigation with jelly indicator physics,
/// tuned to Sukoon colors and typography. This is Sukoon's signature
/// navigation chrome for Android apps.
class SukoonGlassNavBar extends StatelessWidget {
  const SukoonGlassNavBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
    this.bottomAccessory,
    this.bottomAccessoryHeight,
  });

  final List<lg.GlassTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final Widget? bottomAccessory;
  final double? bottomAccessoryHeight;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return lg.GlassTabBar.bottom(
      tabs: tabs,
      selectedIndex: selectedIndex,
      onTabSelected: onTabSelected,
      bottomAccessory: bottomAccessory,
      bottomAccessoryHeight: bottomAccessoryHeight,
      settings: sukoonGlassSettings(context, blur: 16, thickness: 30),
      selectedIconColor: scheme.onPrimaryContainer,
      unselectedIconColor: scheme.onSurfaceVariant,
      selectedLabelColor: scheme.onSurface,
      unselectedLabelColor: scheme.onSurfaceVariant,
      indicatorColor: scheme.primaryContainer.withValues(alpha: 0.65),
      labelFontSize: 11,
      barHeight: 64,
      horizontalPadding: 12,
      verticalPadding: 14,
    );
  }
}

/// Round glass icon button with a calm press dent.
///
/// The liquid stretch is kept tiny and un-anchored, and the button is
/// locked into a fixed [size] slot with its paint clipped to that slot:
/// pressing or dragging it can never make it deform, grow, or jump out
/// of place (the old `stretch: 0.25` with anchored stretch did exactly
/// that on device).
class SukoonGlassIconButton extends StatelessWidget {
  const SukoonGlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 48,
    this.label = '',
  });

  final Widget icon;
  final VoidCallback onTap;
  final double size;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: RepaintBoundary(
          child: lg.GlassButton(
            icon: icon,
            onTap: onTap,
            label: label,
            width: size,
            height: size,
            settings: sukoonGlassSettings(context, blur: 12, thickness: 22),
            useOwnLayer: true,
            // Barely-there liquid give, symmetric about the center —
            // no anchored stretch pulling the button out of its slot,
            // and a gentle shrink (not growth) while pressed.
            stretch: 0.05,
            anchorStretch: false,
            interactionScale: 0.96,
          ),
        ),
      ),
    );
  }
}

/// A floating liquid-glass card — for hero panels, media overlays and
/// floating summaries above colorful content.
class SukoonGlassCard extends StatelessWidget {
  const SukoonGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(SukoonSpacing.lg),
    this.radius = SukoonRadius.xl,
    this.onTap,
  });

  /// Card content.
  final Widget child;

  /// Inner padding.
  final EdgeInsetsGeometry padding;

  /// Corner radius.
  final double radius;

  /// Optional tap handler (adds clay-press feedback).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget card = SukoonGlassSurface(
      radius: radius,
      padding: padding,
      child: child,
    );
    if (onTap == null) return card;
    return SukoonPressable(onTap: onTap, child: card);
  }
}

/// A pill liquid-glass button with jelly press physics.
class SukoonGlassButton extends StatelessWidget {
  const SukoonGlassButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.height = 54,
  });

  /// Button label.
  final String label;

  /// Tap handler.
  final VoidCallback onTap;

  /// Optional leading icon.
  final Widget? icon;

  /// Button height.
  final double height;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SukoonPressable(
      onTap: onTap,
      child: SukoonGlassSurface(
        radius: SukoonRadius.pill,
        padding: EdgeInsets.symmetric(
          horizontal: SukoonSpacing.xl,
          vertical: (height - 24) / 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              IconTheme(
                data: IconThemeData(color: scheme.onSurface, size: 20),
                child: icon!,
              ),
              const SizedBox(width: SukoonSpacing.xs),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: scheme.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}
