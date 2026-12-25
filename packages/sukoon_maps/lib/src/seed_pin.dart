// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// دبوس البذرة — the Sukoon seed pin: a calm teardrop with a golden seed
// heart, plus the cluster bubble and floating camera controls.

import 'package:sukoon_ui/sukoon_ui.dart';

import 'geo.dart';

/// The signature Sukoon map pin: a rounded teardrop (petal) in the theme
/// primary with a seed dot / [icon] at its heart. [selected] grows it and
/// swaps in the golden seed accent.
class SukoonSeedPin extends StatelessWidget {
  const SukoonSeedPin({
    super.key,
    this.icon,
    this.color,
    this.selected = false,
    this.size = 40,
  });

  final IconData? icon;
  final Color? color;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    final Color fill =
        color ??
        (selected
            ? (dark ? SukoonColors.darkSeed : SukoonColors.lightSeed)
            : scheme.primary);
    final double s = selected ? size * 1.18 : size;
    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // Teardrop: a circle with one squared corner, rotated so the
          // point faces down — a seed resting on the map.
          Transform.rotate(
            angle: -0.7853981633974483, // -45°
            child: Container(
              width: s * 0.78,
              height: s * 0.78,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(999),
                  topRight: Radius.circular(999),
                  bottomLeft: Radius.circular(999),
                  bottomRight: Radius.circular(4),
                ),
                border: Border.all(color: scheme.surface, width: 2),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: scheme.shadow.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: s * 0.14),
            child: icon != null
                ? Icon(icon, size: s * 0.4, color: scheme.onPrimary)
                : Container(
                    width: s * 0.26,
                    height: s * 0.26,
                    decoration: BoxDecoration(
                      color: selected
                          ? scheme.onPrimary
                          : (dark
                                ? SukoonColors.darkSeed
                                : SukoonColors.lightSeed),
                      shape: BoxShape.circle,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// فقاعة التجميع — a soft seed bubble showing how many places hide inside.
class SukoonClusterBubble extends StatelessWidget {
  const SukoonClusterBubble({super.key, required this.count, this.size = 44});

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        shape: BoxShape.circle,
        border: Border.all(color: scheme.primary, width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        sukoonArabicDigits('$count'),
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// أزرار الكاميرا — floating +/−/locate pill, Sukoon surface + hairline.
/// Any null callback hides its button (locate is opt-in: wiring a real
/// position source is the host app's job, e.g. sukoon_device location).
class SukoonMapControls extends StatelessWidget {
  const SukoonMapControls({
    super.key,
    this.onZoomIn,
    this.onZoomOut,
    this.onLocate,
  });

  final VoidCallback? onZoomIn;
  final VoidCallback? onZoomOut;
  final VoidCallback? onLocate;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<Widget> buttons = <Widget>[
      if (onZoomIn != null)
        _ControlButton(
          icon: Icons.add_rounded,
          label: 'تكبير',
          onTap: onZoomIn!,
        ),
      if (onZoomOut != null)
        _ControlButton(
          icon: Icons.remove_rounded,
          label: 'تصغير',
          onTap: onZoomOut!,
        ),
      if (onLocate != null)
        _ControlButton(
          icon: Icons.my_location_rounded,
          label: 'موقعي',
          onTap: onLocate!,
        ),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(SukoonRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: buttons),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SukoonRadius.lg),
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(icon, size: 21, color: scheme.onSurface),
        ),
      ),
    );
  }
}
