// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file. Sukoon UI is a modified fork of the Flutter
// Material UI library (material_ui 1.14.0); see UPSTREAM.md.

/// Sukoon Identity V2 signature surfaces: hero card, seed-rail list tile,
/// petal segmented control, floating seed dock navigation and seed-core
/// FAB. Built on [SukoonSigStone] so every surface carries petal
/// asymmetry + grain + aurora edge + tinted shadow. See
/// docs/IDENTITY_V2.md.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../theme.dart';

import 'sukoon_identity.dart';

bool _dark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color _ink(BuildContext c) =>
    _dark(c) ? SukoonIdentityColors.inkOnOnyx : SukoonIdentityColors.inkOnIvory;
Color _muted(BuildContext c) => _dark(c)
    ? SukoonIdentityColors.mutedOnOnyx
    : SukoonIdentityColors.mutedOnIvory;

/// Hero/card surface. [hero] cards get the seed-notch bite with a seed
/// sitting in it and the strongest aurora edge; plain cards still get
/// petal corners, grain and tinted shadows — there is no flat variant.
class SukoonSigCard extends StatelessWidget {
  const SukoonSigCard({
    super.key,
    required this.child,
    this.hero = false,
    this.dark,
    this.gradient,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
  });

  final Widget child;
  final bool hero;
  final bool? dark;
  final Gradient? gradient;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = SukoonSigStone(
      dark: dark,
      scale: hero ? 1 : 0.88,
      notch: hero ? 12 : 0,
      gradient: gradient,
      padding: padding,
      child: child,
    );
    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, child: card);
  }
}

/// List tile on a seed rail: a vertical aurora stem runs down the leading
/// edge with a seed node per row, so a list reads as one growing plant,
/// not stacked generic rows. [isLast] ends the stem at this row's seed.
class SukoonSigTile extends StatelessWidget {
  const SukoonSigTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.selected = false,
    this.isLast = false,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final SukoonSigIconKind? icon;
  final Widget? trailing;
  final bool selected;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = _dark(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Seed rail.
            SizedBox(
              width: 34,
              child: CustomPaint(painter: _RailPainter(selected, isLast, dark)),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SukoonSigStone(
                  dark: dark,
                  scale: 0.66,
                  auroraEdge: false, // v14: matte default
                  gradient: selected
                      ? LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: dark
                              ? const [
                                  Color(0xFF1E4A3C),
                                  SukoonIdentityColors.onyxStone,
                                ]
                              : const [
                                  Color(0xFFDCEEE2),
                                  SukoonIdentityColors.ivoryStone,
                                ],
                        )
                      : null,
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 18, 14),
                  child: Row(
                    children: [
                      if (icon != null) ...[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: SukoonPetal.resolved(
                              Directionality.of(context),
                              0.5,
                            ),
                            gradient: const LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [
                                Color(0xFF0E8A6D),
                                SukoonIdentityColors.tealDeep,
                              ],
                            ),
                          ),
                          child: Center(
                            child: SukoonSigIcon(
                              icon!,
                              size: 23,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 13),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _ink(context),
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                subtitle!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _muted(context),
                                  fontSize: 13.5,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (trailing != null) trailing!,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RailPainter extends CustomPainter {
  _RailPainter(this.selected, this.isLast, this.dark);
  final bool selected;
  final bool isLast;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final nodeY = 34.0;
    final stem = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: SukoonIdentityColors.aurora,
      ).createShader(Offset.zero & size);
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, isLast ? nodeY : size.height),
      stem,
    );
    if (selected) {
      canvas.drawCircle(
        Offset(x, nodeY),
        13,
        Paint()..color = SukoonIdentityColors.gold.withValues(alpha: 0.12),
      );
    }
    final node = Rect.fromCenter(
      center: Offset(x, nodeY),
      width: 17,
      height: 17,
    );
    canvas.drawPath(
      SukoonSigSeed.path(node, TextDirection.rtl),
      Paint()
        ..color = selected
            ? SukoonIdentityColors.gold
            : (dark
                  ? SukoonIdentityColors.onyxStoneHigh
                  : SukoonIdentityColors.ivoryStoneLow),
    );
    canvas.drawCircle(
      Offset(x, nodeY + 2),
      2.6,
      Paint()..color = SukoonIdentityColors.mint,
    );
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      old.selected != selected || old.isLast != isLast || old.dark != dark;
}

/// Petal segmented control: stone track, and the selected segment is a
/// teal petal that *morphs* (slides + stretches) between positions with
/// its seed dot leading. Not a row of equal grey pills.
class SukoonSigSegmented extends StatelessWidget {
  const SukoonSigSegmented({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final dark = _dark(context);
    final count = labels.length;
    return SukoonSigStone(
      dark: dark,
      scale: 0.66,
      padding: const EdgeInsets.all(5),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segW = constraints.maxWidth / count;
          final rtl = Directionality.of(context) == TextDirection.rtl;
          final indicatorX = rtl
              ? constraints.maxWidth - segW * (selectedIndex + 1)
              : segW * selectedIndex;
          return SizedBox(
            height: 46,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 440),
                  curve: const Cubic(0.22, 1.3, 0.36, 1),
                  left: indicatorX,
                  top: 0,
                  width: segW,
                  height: 46,
                  child: SukoonSigStone(
                    dark: dark,
                    scale: 0.55,
                    auroraEdge: false,
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        Color(0xFF0E8A6D),
                        SukoonIdentityColors.teal,
                        SukoonIdentityColors.tealDeep,
                      ],
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < count; i++)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onChanged(i);
                          },
                          child: SizedBox(
                            height: 46,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (i == selectedIndex) ...[
                                  const SukoonSigSeed(size: 10),
                                  const SizedBox(width: 6),
                                ],
                                Flexible(
                                  child: Text(
                                    labels[i],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: i == selectedIndex
                                          ? Colors.white
                                          : _muted(context),
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// One destination in the seed dock.
class SukoonSigDockItem {
  const SukoonSigDockItem({required this.icon, required this.label});
  final SukoonSigIconKind icon;
  final String label;
}

/// Seed dock navigation: a floating petal island (not a full-width bar),
/// a travelling seed indicator that morphs between tabs, and labels that
/// bloom (scale + fade) on the selected tab only. The centre action, if
/// given, is a raised seed-core button breaking the island's top edge.
class SukoonSigDock extends StatelessWidget {
  const SukoonSigDock({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.centerAction,
    this.dark,
  });

  final List<SukoonSigDockItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback? centerAction;
  final bool? dark;

  @override
  Widget build(BuildContext context) {
    final isDark = dark ?? _dark(context);
    final count = items.length;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 0, 18, 18),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          SukoonSigStone(
            dark: isDark,
            scale: 0.95,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final segW = constraints.maxWidth / count;
                final rtl = Directionality.of(context) == TextDirection.rtl;
                final seedX = rtl
                    ? constraints.maxWidth - segW * (selectedIndex + 0.5)
                    : segW * (selectedIndex + 0.5);
                return SizedBox(
                  height: 58,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Travelling seed indicator.
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 520),
                        curve: const Cubic(0.22, 1.3, 0.36, 1),
                        left: seedX - 26,
                        top: 0,
                        width: 52,
                        height: 58,
                        child: CustomPaint(
                          painter: _DockIndicatorPainter(isDark),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < count; i++)
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  onSelected(i);
                                },
                                child: _DockTab(
                                  item: items[i],
                                  selected: i == selectedIndex,
                                  dark: isDark,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (centerAction != null)
            Positioned(
              top: -24,
              child: SukoonSigFab(
                icon: SukoonSigIconKind.plus,
                onPressed: centerAction,
                size: 58,
              ),
            ),
        ],
      ),
    );
  }
}

class _DockTab extends StatelessWidget {
  const _DockTab({
    required this.item,
    required this.selected,
    required this.dark,
  });
  final SukoonSigDockItem item;
  final bool selected;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final fg = selected
        ? (dark ? SukoonIdentityColors.mint : SukoonIdentityColors.tealDeep)
        : (dark
              ? SukoonIdentityColors.mutedOnOnyx
              : SukoonIdentityColors.mutedOnIvory);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedScale(
          scale: selected ? 1.18 : 1,
          duration: const Duration(milliseconds: 380),
          curve: const Cubic(0.22, 1.4, 0.36, 1),
          child: SukoonSigIcon(item.icon, size: 24, color: fg),
        ),
        const SizedBox(height: 3),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: TextStyle(
            fontFamily: 'SukoonArabic',
            color: fg,
            fontSize: selected ? 12 : 11,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
          child: Text(item.label, maxLines: 1),
        ),
      ],
    );
  }
}

class _DockIndicatorPainter extends CustomPainter {
  _DockIndicatorPainter(this.dark);
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = SukoonPetal.path(
      rect.deflate(1),
      TextDirection.rtl,
      scale: 0.62,
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: dark
              ? const [Color(0xFF1E4A3C), Color(0xFF143327)]
              : const [Color(0xFFDCEEE2), Color(0xFFF3E9C8)],
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..shader = SukoonIdentityColors.auroraGradient().createShader(rect),
    );
    // The travelling seed itself, riding the indicator's top edge.
    final seed = Rect.fromCenter(
      center: Offset(size.width / 2, 2),
      width: 13,
      height: 13,
    );
    canvas.drawPath(
      SukoonSigSeed.path(seed, TextDirection.rtl),
      Paint()..color = SukoonIdentityColors.gold,
    );
    canvas.drawCircle(
      Offset(size.width / 2, 4),
      2,
      Paint()..color = SukoonIdentityColors.mint,
    );
  }

  @override
  bool shouldRepaint(_DockIndicatorPainter old) => old.dark != dark;
}

/// Seed-core FAB: a petal blob (not a circle, not a squircle) with the
/// golden seed at its heart and the glyph above it.
class SukoonSigFab extends StatelessWidget {
  const SukoonSigFab({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 64,
    this.label,
  });

  final SukoonSigIconKind icon;
  final VoidCallback? onPressed;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label ?? 'إجراء',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed == null
            ? null
            : () {
                HapticFeedback.mediumImpact();
                onPressed!();
              },
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: SukoonSigStone(
                  dark: _dark(context),
                  scale: 0.9,
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      Color(0xFF0E8A6D),
                      SukoonIdentityColors.teal,
                      SukoonIdentityColors.tealDeep,
                    ],
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SukoonSigIcon(icon, size: size * 0.36, color: Colors.white),
                  const SizedBox(height: 1),
                  const SukoonSigSeed(size: 10),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Section header with seed rail mark: seed dot + aurora stem + title.
/// Replaces the generic bold-text-on-grey section label.
class SukoonSigSectionHeader extends StatelessWidget {
  const SukoonSigSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SukoonSigSeed(size: 15, ring: true),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: _ink(context),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Container(
          width: 44,
          height: 3,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: SukoonIdentityColors.auroraGradient(
              begin: Alignment.centerRight,
            ),
          ),
        ),
        if (actionLabel != null) ...[
          const SizedBox(width: 10),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onAction,
            child: Text(
              actionLabel!,
              style: const TextStyle(
                color: SukoonIdentityColors.goldDeep,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
