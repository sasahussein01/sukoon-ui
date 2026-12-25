// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v15 — flagship Glass Island app kits.
///
/// Six complete, reusable flagship screens built on the v14 Glass Island
/// identity the user approved: calm frosted matte glass over
/// [SukoonBackdrop], petal seed corners, one small gold seed, sage /
/// olive / gold only, Arabic RTL first, and deliberately **no glow,
/// aurora or neon** anywhere — depth comes from blur, hairline specular
/// edges, layered glass and one quiet shadow.
///
/// Each kit is a self-contained, Scaffold-less body widget: drop it into
/// any `Scaffold.body` (or a page of a `PageView`) under a `SukoonApp` /
/// `MaterialApp` with a Sukoon theme. Data is simulated and every
/// interaction is wired to internal state plus an optional callback, so a
/// real app only has to replace the demo data and listen:
///
/// ```dart
/// Scaffold(
///   body: SukoonGlassMusicKit(
///     islandTopPadding: 72, // keep clear of the floating island
///     onPlayPause: (bool playing) { /* drive your player */ },
///   ),
/// )
/// ```
///
/// [SukoonGlassMusicKit.islandTopPadding] (and the same parameter on every
/// kit) reserves space at the top for the black island / notch; the
/// default of 64 suits a compact island, pass 0 when the kit sits below
/// its own app bar. `preset` picks the backdrop + frost family; each kit
/// ships with a sensible default (dark onyx for banking, midnight for
/// music, sage/ivory for the rest) and re-themes its subtree brightness
/// to match, so glass controls always read correctly.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import '../../theme.dart';
import '../glass/sukoon_glass_controls.dart';
import '../glass/sukoon_glass_surface.dart';
import '../glass/sukoon_glass_tokens.dart';

// ---------------------------------------------------------------------------
// Shared palette accents (matte, desaturated — companions to sage/olive/gold)
// ---------------------------------------------------------------------------

const Color _clay = Color(0xFFB07A5B);
const Color _slate = Color(0xFF6E7F8D);
const Color _plum = Color(0xFF7D6B7A);

bool _isDark(SukoonGlassPreset preset) => preset.isDark;
SukoonGlassTokens _tok(SukoonGlassPreset preset) =>
    preset.tokens(preset.isDark);

TextStyle _eyebrowStyle(bool dark) => TextStyle(
  fontSize: 12.5,
  fontWeight: FontWeight.w700,
  height: 1.35,
  color: dark ? SukoonGlassColors.goldSoft : SukoonGlassColors.olive,
);

TextStyle _titleStyle(bool dark) => TextStyle(
  fontSize: 30,
  fontWeight: FontWeight.w800,
  height: 1.25,
  color: sukoonGlassInk(dark),
);

TextStyle _sectionStyle(bool dark) => TextStyle(
  fontSize: 17,
  fontWeight: FontWeight.w800,
  height: 1.35,
  color: sukoonGlassInk(dark),
);

TextStyle _bodyStyle(bool dark, {double size = 14.5, FontWeight? weight}) =>
    TextStyle(
      fontSize: size,
      fontWeight: weight ?? FontWeight.w500,
      height: 1.5,
      color: sukoonGlassInk(dark),
    );

TextStyle _mutedStyle(bool dark, {double size = 12.5}) => TextStyle(
  fontSize: size,
  fontWeight: FontWeight.w500,
  height: 1.45,
  color: sukoonGlassMutedInk(dark),
);

/// Scaffold-less kit shell: backdrop, island-safe scroll column, header.
class _KitShell extends StatelessWidget {
  const _KitShell({
    required this.preset,
    required this.islandTopPadding,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.headerAction,
    required this.children,
  });

  final SukoonGlassPreset preset;
  final double islandTopPadding;
  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? headerAction;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final bool dark = _isDark(preset);
    final ThemeData theme = Theme.of(context)
        .copyWith(brightness: dark ? Brightness.dark : Brightness.light);
    return SukoonBackdrop(
      preset: preset,
      child: Theme(
        data: theme,
        child: SukoonBlurGuard(
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, islandTopPadding, 20, 36),
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            const SukoonGlassSeed(size: 7),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                eyebrow,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _eyebrowStyle(dark),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(title, style: _titleStyle(dark)),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _mutedStyle(dark, size: 13.5),
                        ),
                      ],
                    ),
                  ),
                  if (headerAction != null) ...<Widget>[
                    const SizedBox(width: 12),
                    headerAction!,
                  ],
                ],
              ),
              const SizedBox(height: 22),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Round frosted icon button used for header / transport actions.
class _CircleBtn extends StatelessWidget {
  const _CircleBtn({
    required this.icon,
    required this.dark,
    required this.tokens,
    this.onTap,
    this.size = 46,
    this.filled = false,
    this.iconColor,
    this.semanticLabel,
  });

  final IconData icon;
  final bool dark;
  final SukoonGlassTokens tokens;
  final VoidCallback? onTap;
  final double size;
  final bool filled;
  final Color? iconColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Color fg =
        iconColor ?? (filled ? Colors.white : sukoonGlassInk(dark));
    final Widget face = filled
        ? Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: SukoonGlassColors.sage,
              borderRadius: sukoonGlassPetalRadius(
                size * 0.42,
                Directionality.of(context),
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFF1E241E).withValues(alpha: 0.18),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(icon, size: size * 0.46, color: fg),
          )
        : SukoonGlassSurface(
            tokens: tokens,
            radius: size * 0.42,
            petal: true,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, size: size * 0.46, color: fg),
            ),
          );
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: face,
      ),
    );
  }
}

/// Section heading with an optional quiet text action.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.dark, this.actionLabel});

  final String title;
  final bool dark;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 12),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(title, style: _sectionStyle(dark))),
          if (actionLabel != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(
                actionLabel!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                  color: dark
                      ? SukoonGlassColors.goldSoft
                      : SukoonGlassColors.sage,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Petal-cornered tinted icon badge.
class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.color, this.size = 44});

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: sukoonGlassPetalRadius(
          size * 0.38,
          Directionality.of(context),
        ),
      ),
      child: Icon(icon, size: size * 0.48, color: color),
    );
  }
}

/// Initial-letter avatar on a matte petal tile; optional story ring.
class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.initial,
    required this.color,
    this.size = 48,
    this.ring = false,
  });

  final String initial;
  final Color color;
  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final Widget tile = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            color.withValues(alpha: 0.92),
            Color.alphaBlend(
              const Color(0xFF1E241E).withValues(alpha: 0.28),
              color,
            ),
          ],
        ),
        borderRadius: sukoonGlassPetalRadius(
          size * 0.4,
          Directionality.of(context),
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.38,
          fontWeight: FontWeight.w800,
          height: 1.2,
          color: Colors.white,
        ),
      ),
    );
    if (!ring) return tile;
    return SizedBox(
      width: size + 10,
      height: size + 10,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(painter: _StoryRingPainter(color: color)),
          ),
          tile,
        ],
      ),
    );
  }
}

/// Hairline divider inside a glass card.
class _Divider extends StatelessWidget {
  const _Divider({required this.dark, this.indent = 0});

  final bool dark;
  final double indent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(start: indent),
      child: Container(
        height: 0.8,
        color: sukoonGlassInk(dark).withValues(alpha: 0.09),
      ),
    );
  }
}

/// Small matte stat: label over value, optional icon.
class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.dark,
    this.icon,
    this.color,
  });

  final String label;
  final String value;
  final bool dark;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 15, color: color ?? sukoonGlassMutedInk(dark)),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _mutedStyle(dark),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _bodyStyle(dark, size: 16, weight: FontWeight.w800),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Painters — all matte, no glow: arcs, bars and one gold seed.
// ---------------------------------------------------------------------------

/// Story ring: a sage arc with a gap where the gold seed sits.
class _StoryRingPainter extends CustomPainter {
  const _StoryRingPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..color = color;
    // Leave a gap at bottom-start (the seed corner in RTL).
    canvas.drawArc(rect.deflate(1.6), 0.65, math.pi * 2 - 0.9, false, arc);
    final Offset seed = Offset(size.width - 5, size.height - 5);
    canvas.drawCircle(seed, 3.4, Paint()..color = SukoonGlassColors.gold);
  }

  @override
  bool shouldRepaint(_StoryRingPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Deterministic waveform bars; progress fills from the start side (RTL:
/// from the right), played bars in sage with a gold seed at the playhead.
class _WaveformPainter extends CustomPainter {
  const _WaveformPainter({
    required this.progress,
    required this.dark,
    required this.rtl,
  });

  final double progress;
  final bool dark;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    const int bars = 44;
    final double step = size.width / bars;
    final double barW = math.min(4.2, step * 0.55);
    final Color played = dark
        ? SukoonGlassColors.sageSoft
        : SukoonGlassColors.sage;
    final Color rest = sukoonGlassInk(dark).withValues(alpha: 0.22);
    for (int i = 0; i < bars; i++) {
      final double t = i / (bars - 1);
      final double h =
          size.height *
          (0.24 +
              0.62 *
                  (0.5 + 0.5 * math.sin(i * 1.7) * math.cos(i * 0.43)) *
                  (0.55 + 0.45 * math.sin(t * math.pi)));
      final double xFromStart = i * step + step / 2;
      final double x = rtl ? size.width - xFromStart : xFromStart;
      final bool isPlayed = t <= progress;
      final Paint p = Paint()
        ..color = isPlayed ? played : rest
        ..strokeCap = StrokeCap.round
        ..strokeWidth = barW;
      canvas.drawLine(
        Offset(x, (size.height - h) / 2),
        Offset(x, (size.height + h) / 2),
        p,
      );
    }
    final double headFromStart = progress * size.width;
    final double headX = rtl ? size.width - headFromStart : headFromStart;
    canvas.drawCircle(
      Offset(headX.clamp(4, size.width - 4), size.height / 2),
      4,
      Paint()..color = SukoonGlassColors.gold,
    );
  }

  @override
  bool shouldRepaint(_WaveformPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.dark != dark ||
      oldDelegate.rtl != rtl;
}

/// Concentric activity rings with a gold seed at the centre.
class _RingsPainter extends CustomPainter {
  const _RingsPainter({
    required this.values,
    required this.colors,
    required this.dark,
  });

  final List<double> values;
  final List<Color> colors;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double maxR = math.min(size.width, size.height) / 2;
    const double stroke = 13;
    for (int i = 0; i < values.length; i++) {
      final double r = maxR - stroke / 2 - i * (stroke + 6);
      final Rect rect = Rect.fromCircle(center: center, radius: r);
      canvas.drawArc(
        rect,
        0,
        math.pi * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = colors[i].withValues(alpha: 0.16),
      );
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * values[i].clamp(0.0, 1.0),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = colors[i],
      );
    }
    canvas.drawCircle(center, 4.5, Paint()..color = SukoonGlassColors.gold);
  }

  @override
  bool shouldRepaint(_RingsPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.dark != dark;
}

/// Single progress ring (course / lesson completion).
class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.value,
    required this.color,
    required this.dark,
  });

  final double value;
  final Color color;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(6);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = color.withValues(alpha: 0.16),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * value.clamp(0.0, 1.0),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}

/// Calm ECG trace.
class _EcgPainter extends CustomPainter {
  const _EcgPainter({required this.color, required this.dark});

  final Color color;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path();
    const List<double> pattern = <double>[
      0.5,
      0.5,
      0.44,
      0.56,
      0.5,
      0.5,
      0.18,
      0.82,
      0.5,
      0.42,
      0.5,
      0.5,
      0.5,
      0.44,
      0.56,
      0.5,
      0.5,
      0.18,
      0.82,
      0.5,
      0.42,
      0.5,
      0.5,
      0.5,
    ];
    for (int i = 0; i < pattern.length; i++) {
      final double x = size.width * i / (pattern.length - 1);
      final double y = size.height * pattern[i];
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
    canvas.drawCircle(
      Offset(size.width - 3, size.height * 0.5),
      3.6,
      Paint()..color = SukoonGlassColors.gold,
    );
  }

  @override
  bool shouldRepaint(_EcgPainter oldDelegate) => oldDelegate.color != color;
}

/// Matte sparkline with a soft area fill (no glow).
class _SparkPainter extends CustomPainter {
  const _SparkPainter({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final double minV = values.reduce(math.min);
    final double maxV = values.reduce(math.max);
    final double range = (maxV - minV).abs() < 0.001 ? 1 : maxV - minV;
    Offset point(int i) => Offset(
      size.width * i / (values.length - 1),
      size.height - 4 - (size.height - 10) * ((values[i] - minV) / range),
    );
    final Path line = Path()..moveTo(point(0).dx, point(0).dy);
    for (int i = 1; i < values.length; i++) {
      final Offset prev = point(i - 1);
      final Offset cur = point(i);
      final double midX = (prev.dx + cur.dx) / 2;
      line.cubicTo(midX, prev.dy, midX, cur.dy, cur.dx, cur.dy);
    }
    final Path area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(area, Paint()..color = color.withValues(alpha: 0.14));
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    canvas.drawCircle(
      point(values.length - 1),
      3.6,
      Paint()..color = SukoonGlassColors.gold,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}

/// Thermostat dial: 240° arc, quiet ticks, gold seed at the set point.
class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.fraction,
    required this.color,
    required this.dark,
  });

  final double fraction;
  final Color color;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double r = math.min(size.width, size.height) / 2 - 8;
    final Rect rect = Rect.fromCircle(center: center, radius: r);
    const double start = math.pi * 0.75;
    const double sweep = math.pi * 1.5;
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..color = sukoonGlassInk(dark).withValues(alpha: 0.12),
    );
    canvas.drawArc(
      rect,
      start,
      sweep * fraction.clamp(0.0, 1.0),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    final Paint tick = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = sukoonGlassInk(dark).withValues(alpha: 0.28);
    for (int i = 0; i <= 10; i++) {
      final double a = start + sweep * i / 10;
      final Offset inner = center + Offset(math.cos(a), math.sin(a)) * (r - 14);
      final Offset outer = center + Offset(math.cos(a), math.sin(a)) * (r - 20);
      canvas.drawLine(inner, outer, tick);
    }
    final double a = start + sweep * fraction.clamp(0.0, 1.0);
    canvas.drawCircle(
      center + Offset(math.cos(a), math.sin(a)) * r,
      5,
      Paint()..color = SukoonGlassColors.gold,
    );
  }

  @override
  bool shouldRepaint(_DialPainter oldDelegate) =>
      oldDelegate.fraction != fraction || oldDelegate.dark != dark;
}

/// Album artwork: matte concentric petal arcs around a gold seed —
/// procedural, so the kit needs no image assets.
class _AlbumPainter extends CustomPainter {
  const _AlbumPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Rect full = Offset.zero & size;
    canvas.drawRect(
      full,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[Color(0xFF2E4234), Color(0xFF1B241C)],
        ).createShader(full),
    );
    final Offset center = Offset(size.width * 0.5, size.height * 0.46);
    final List<Color> rings = <Color>[
      SukoonGlassColors.sageSoft,
      SukoonGlassColors.olive,
      SukoonGlassColors.goldSoft,
      SukoonGlassColors.sage,
    ];
    for (int i = 0; i < rings.length; i++) {
      final double r = 34.0 + i * 30;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        -math.pi * 0.15 + i * 0.5,
        math.pi * 1.35,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 13
          ..strokeCap = StrokeCap.round
          ..color = rings[i].withValues(alpha: 0.5 - i * 0.07),
      );
    }
    canvas.drawCircle(center, 17, Paint()..color = SukoonGlassColors.ivory);
    canvas.drawCircle(center, 6, Paint()..color = SukoonGlassColors.gold);
    // Petal silhouette, bottom-start.
    final Path petal = Path()
      ..moveTo(size.width * 0.16, size.height * 0.92)
      ..quadraticBezierTo(
        size.width * 0.14,
        size.height * 0.62,
        size.width * 0.42,
        size.height * 0.6,
      )
      ..quadraticBezierTo(
        size.width * 0.44,
        size.height * 0.9,
        size.width * 0.16,
        size.height * 0.92,
      )
      ..close();
    canvas.drawPath(
      petal,
      Paint()..color = SukoonGlassColors.sage.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(_AlbumPainter oldDelegate) => false;
}

/// Calm procedural "photo" block for social posts.
class _MediaPainter extends CustomPainter {
  const _MediaPainter({required this.base});

  final Color base;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect full = Offset.zero & size;
    canvas.drawRect(
      full,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            base.withValues(alpha: 0.85),
            Color.alphaBlend(
              const Color(0xFF1E241E).withValues(alpha: 0.35),
              base,
            ),
          ],
        ).createShader(full),
    );
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.34),
      26,
      Paint()..color = SukoonGlassColors.goldSoft.withValues(alpha: 0.8),
    );
    final Path hills = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.42,
        size.width * 0.58,
        size.height * 0.72,
      )
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 0.95,
        size.width,
        size.height * 0.66,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      hills,
      Paint()..color = const Color(0xFF1E241E).withValues(alpha: 0.28),
    );
    final Path hills2 = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.66,
        size.width * 0.5,
        size.height * 0.86,
      )
      ..quadraticBezierTo(
        size.width * 0.75,
        size.height * 1.02,
        size.width,
        size.height * 0.84,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      hills2,
      Paint()..color = const Color(0xFF1E241E).withValues(alpha: 0.34),
    );
  }

  @override
  bool shouldRepaint(_MediaPainter oldDelegate) => oldDelegate.base != base;
}

// ---------------------------------------------------------------------------
// 1) Music — now playing, waveform seek, lyrics line, queue
// ---------------------------------------------------------------------------

/// Flagship glass music screen: procedural album art, waveform seek with a
/// gold playhead seed, highlighted lyrics line, transport controls and a
/// glass queue. Simulated playback state; wire [onPlayPause], [onSeek]
/// etc. to a real player.
class SukoonGlassMusicKit extends StatefulWidget {
  const SukoonGlassMusicKit({
    super.key,
    this.islandTopPadding = 64,
    this.preset = SukoonGlassPreset.midnightGlass,
    this.onPlayPause,
    this.onNext,
    this.onPrevious,
    this.onSeek,
    this.onQueueTap,
    this.onLikeChanged,
  });

  /// Top space reserved for the floating island / notch.
  final double islandTopPadding;

  /// Backdrop + frost family.
  final SukoonGlassPreset preset;

  /// Fired with the new playing state.
  final ValueChanged<bool>? onPlayPause;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  /// Fired with the seek fraction (0–1) when the waveform is tapped/dragged.
  final ValueChanged<double>? onSeek;

  /// Fired with the queue index that was tapped (and made current).
  final ValueChanged<int>? onQueueTap;

  /// Fired with the new liked state of the current track.
  final ValueChanged<bool>? onLikeChanged;

  @override
  State<SukoonGlassMusicKit> createState() => _SukoonGlassMusicKitState();
}

class _SukoonGlassMusicKitState extends State<SukoonGlassMusicKit> {
  bool _playing = true;
  bool _liked = true;
  bool _shuffle = false;
  bool _repeat = false;
  double _progress = 0.38;
  double _volume = 0.62;
  int _current = 0;
  int _tab = 0;

  static const List<(String, String, String)> _queue =
      <(String, String, String)>[
        ('ليل المريمية', 'فرقة سكون', '3:42'),
        ('مطر على الزجاج', 'ليان حدّاد', '4:05'),
        ('بذرة ذهبية', 'عمر الشريف', '2:58'),
        ('هدوء الفجر', 'فرقة سكون', '5:11'),
      ];

  String _time(double fraction, int totalSeconds) {
    final int s = (fraction * totalSeconds).round();
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  void _seekFrom(Offset local, double width, bool rtl) {
    if (width <= 0) return;
    double f = (local.dx / width).clamp(0.0, 1.0);
    if (rtl) f = 1 - f;
    setState(() => _progress = f);
    widget.onSeek?.call(f);
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _isDark(widget.preset);
    final SukoonGlassTokens tok = _tok(widget.preset);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final (String title, String artist, String _) = _queue[_current];

    return _KitShell(
      preset: widget.preset,
      islandTopPadding: widget.islandTopPadding,
      eyebrow: 'سكون · الصوت',
      title: 'الموسيقى',
      subtitle: 'يُعزف الآن من قائمة «أمسيات هادئة»',
      headerAction: _CircleBtn(
        icon: Icons.headphones_rounded,
        dark: dark,
        tokens: tok,
        semanticLabel: 'أجهزة الصوت',
      ),
      children: <Widget>[
        // Album art + track identity.
        SukoonGlassCard(
          tokens: tok,
          padding: const EdgeInsets.all(16),
          seedDot: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ClipRRect(
                borderRadius: sukoonGlassPetalRadius(
                  24,
                  Directionality.of(context),
                ),
                child: const SizedBox(
                  height: 248,
                  child: CustomPaint(painter: _AlbumPainter()),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _bodyStyle(
                            dark,
                            size: 21,
                            weight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _mutedStyle(dark, size: 14),
                        ),
                      ],
                    ),
                  ),
                  _CircleBtn(
                    icon: _liked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    dark: dark,
                    tokens: tok,
                    iconColor: _liked ? _clay : null,
                    semanticLabel: 'إعجاب',
                    onTap: () {
                      setState(() => _liked = !_liked);
                      widget.onLikeChanged?.call(_liked);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Lyrics: current line lit, next line quiet.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.only(top: 7),
                    child: SukoonGlassSeed(size: 7),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'على زجاج الليل، يهدأ كلُّ شيء…',
                          style: _bodyStyle(
                            dark,
                            size: 15.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'ونبقى أنا وأنتِ والبذرة الذهبية',
                          style: _mutedStyle(dark, size: 13.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Waveform seek.
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints c) {
                  return Semantics(
                    slider: true,
                    label: 'موضع التشغيل',
                    value: '${(_progress * 100).round()}٪',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (TapDownDetails d) =>
                          _seekFrom(d.localPosition, c.maxWidth, rtl),
                      onHorizontalDragUpdate: (DragUpdateDetails d) =>
                          _seekFrom(d.localPosition, c.maxWidth, rtl),
                      child: SizedBox(
                        height: 52,
                        width: c.maxWidth,
                        child: CustomPaint(
                          painter: _WaveformPainter(
                            progress: _progress,
                            dark: dark,
                            rtl: rtl,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    _time(_progress, 222),
                    style: _mutedStyle(dark, size: 12),
                  ),
                  Text('3:42', style: _mutedStyle(dark, size: 12)),
                ],
              ),
              const SizedBox(height: 10),
              // Transport.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _CircleBtn(
                    icon: Icons.shuffle_rounded,
                    dark: dark,
                    tokens: tok,
                    size: 44,
                    iconColor: _shuffle
                        ? SukoonGlassColors.goldSoft
                        : sukoonGlassMutedInk(dark),
                    semanticLabel: 'خلط',
                    onTap: () => setState(() => _shuffle = !_shuffle),
                  ),
                  _CircleBtn(
                    icon: Icons.skip_previous_rounded,
                    dark: dark,
                    tokens: tok,
                    size: 52,
                    semanticLabel: 'السابق',
                    onTap: () {
                      setState(
                        () => _current =
                            (_current - 1 + _queue.length) % _queue.length,
                      );
                      widget.onPrevious?.call();
                    },
                  ),
                  _CircleBtn(
                    icon: _playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    dark: dark,
                    tokens: tok,
                    size: 72,
                    filled: true,
                    semanticLabel: _playing ? 'إيقاف مؤقت' : 'تشغيل',
                    onTap: () {
                      setState(() => _playing = !_playing);
                      widget.onPlayPause?.call(_playing);
                    },
                  ),
                  _CircleBtn(
                    icon: Icons.skip_next_rounded,
                    dark: dark,
                    tokens: tok,
                    size: 52,
                    semanticLabel: 'التالي',
                    onTap: () {
                      setState(() => _current = (_current + 1) % _queue.length);
                      widget.onNext?.call();
                    },
                  ),
                  _CircleBtn(
                    icon: Icons.repeat_rounded,
                    dark: dark,
                    tokens: tok,
                    size: 44,
                    iconColor: _repeat
                        ? SukoonGlassColors.goldSoft
                        : sukoonGlassMutedInk(dark),
                    semanticLabel: 'تكرار',
                    onTap: () => setState(() => _repeat = !_repeat),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.volume_up_rounded,
                    size: 19,
                    color: sukoonGlassMutedInk(dark),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SukoonGlassSlider(
                      value: _volume,
                      label: 'مستوى الصوت',
                      onChanged: (double v) => setState(() => _volume = v),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (int i = 0; i < 3; i++)
              SukoonGlassChip(
                label: const <String>['القائمة', 'الكلمات', 'مشابه'][i],
                icon: const <IconData>[
                  Icons.queue_music_rounded,
                  Icons.lyrics_rounded,
                  Icons.graphic_eq_rounded,
                ][i],
                selected: _tab == i,
                tokens: tok,
                onTap: () => setState(() => _tab = i),
              ),
          ],
        ),
        _Section(title: 'التالي في القائمة', dark: dark, actionLabel: 'تحرير'),
        SukoonGlassCard(
          tokens: tok,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < _queue.length; i++) ...<Widget>[
                if (i > 0) _Divider(dark: dark, indent: 58),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() => _current = i);
                    widget.onQueueTap?.call(i);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: <Widget>[
                        _IconBadge(
                          icon: i == _current && _playing
                              ? Icons.graphic_eq_rounded
                              : Icons.music_note_rounded,
                          color: i == _current
                              ? SukoonGlassColors.gold
                              : SukoonGlassColors.sageSoft,
                          size: 44,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                _queue[i].$1,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _bodyStyle(
                                  dark,
                                  size: 15,
                                  weight: i == _current
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                ),
                              ),
                              Text(
                                _queue[i].$2,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _mutedStyle(dark),
                              ),
                            ],
                          ),
                        ),
                        if (i == _current) ...<Widget>[
                          const SukoonGlassSeed(size: 7),
                          const SizedBox(width: 10),
                        ],
                        Text(_queue[i].$3, style: _mutedStyle(dark)),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 2) Health — rings, heart, sleep, steps, water
// ---------------------------------------------------------------------------

/// Flagship glass health screen: activity rings, heart rate with a calm
/// ECG trace, sleep stages, steps and an interactive water counter.
class SukoonGlassHealthKit extends StatefulWidget {
  const SukoonGlassHealthKit({
    super.key,
    this.islandTopPadding = 64,
    this.preset = SukoonGlassPreset.sageGlass,
    this.onMetricTap,
    this.onWaterChanged,
  });

  final double islandTopPadding;
  final SukoonGlassPreset preset;

  /// Fired with a metric id: `rings`, `heart`, `sleep`, `steps`, `water`.
  final ValueChanged<String>? onMetricTap;

  /// Fired with the new glass count (0–8) when water is logged.
  final ValueChanged<int>? onWaterChanged;

  @override
  State<SukoonGlassHealthKit> createState() => _SukoonGlassHealthKitState();
}

class _SukoonGlassHealthKitState extends State<SukoonGlassHealthKit> {
  int _water = 5;

  @override
  Widget build(BuildContext context) {
    final bool dark = _isDark(widget.preset);
    final SukoonGlassTokens tok = _tok(widget.preset);
    const List<double> rings = <double>[0.82, 0.64, 0.45];
    const List<Color> ringColors = <Color>[
      SukoonGlassColors.sage,
      SukoonGlassColors.gold,
      _slate,
    ];
    const List<(String, String)> ringLabels = <(String, String)>[
      ('الحركة', '410 / 500 سعرة'),
      ('التمرين', '19 / 30 دقيقة'),
      ('الوقوف', '5 / 12 ساعة'),
    ];
    const List<double> week = <double>[0.4, 0.65, 0.5, 0.8, 0.58, 0.92, 0.82];
    const List<String> days = <String>[
      'السبت',
      'الأحد',
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
    ];

    return _KitShell(
      preset: widget.preset,
      islandTopPadding: widget.islandTopPadding,
      eyebrow: 'سكون · العافية',
      title: 'صحّتي',
      subtitle: 'يوم هادئ ومتوازن — واصل على هذا الإيقاع',
      headerAction: _CircleBtn(
        icon: Icons.monitor_heart_rounded,
        dark: dark,
        tokens: tok,
        semanticLabel: 'كل المؤشرات',
        onTap: () => widget.onMetricTap?.call('rings'),
      ),
      children: <Widget>[
        // Rings.
        SukoonGlassCard(
          tokens: tok,
          seedDot: true,
          onTap: () => widget.onMetricTap?.call('rings'),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 148,
                height: 148,
                child: CustomPaint(
                  painter: _RingsPainter(
                    values: rings,
                    colors: ringColors,
                    dark: dark,
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'حلقات اليوم',
                      style: _bodyStyle(
                        dark,
                        size: 16,
                        weight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (int i = 0; i < 3; i++) ...<Widget>[
                      if (i > 0) const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: ringColors[i],
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  ringLabels[i].$1,
                                  style: _bodyStyle(
                                    dark,
                                    size: 13.5,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  ringLabels[i].$2,
                                  style: _mutedStyle(dark, size: 12),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${(rings[i] * 100).round()}٪',
                            style: _bodyStyle(
                              dark,
                              size: 13.5,
                              weight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Heart.
        SukoonGlassCard(
          tokens: tok,
          onTap: () => widget.onMetricTap?.call('heart'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const _IconBadge(icon: Icons.favorite_rounded, color: _clay),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'نبض القلب',
                          style: _bodyStyle(
                            dark,
                            size: 15.5,
                            weight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'آخر قياس قبل ٤ دقائق · أثناء الراحة',
                          style: _mutedStyle(dark),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        '72',
                        style: _bodyStyle(
                          dark,
                          size: 26,
                          weight: FontWeight.w800,
                        ),
                      ),
                      Text('نبضة/دقيقة', style: _mutedStyle(dark, size: 11.5)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 54,
                child: CustomPaint(
                  painter: _EcgPainter(color: _clay, dark: dark),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _MiniStat(
                      label: 'الأدنى اليوم',
                      value: '58',
                      dark: dark,
                    ),
                  ),
                  Expanded(
                    child: _MiniStat(
                      label: 'الأعلى اليوم',
                      value: '121',
                      dark: dark,
                    ),
                  ),
                  Expanded(
                    child: _MiniStat(label: 'المتوسط', value: '74', dark: dark),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Sleep.
        SukoonGlassCard(
          tokens: tok,
          onTap: () => widget.onMetricTap?.call('sleep'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const _IconBadge(icon: Icons.bedtime_rounded, color: _plum),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'نوم الليلة الماضية',
                          style: _bodyStyle(
                            dark,
                            size: 15.5,
                            weight: FontWeight.w800,
                          ),
                        ),
                        Text('11:24 م — 7:06 ص', style: _mutedStyle(dark)),
                      ],
                    ),
                  ),
                  Text(
                    '7س 42د',
                    style: _bodyStyle(dark, size: 20, weight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Sleep stages as calm segmented bars.
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: Row(
                  children: <Widget>[
                    for (final (double f, Color c) in <(double, Color)>[
                      (0.18, _plum),
                      (0.34, SukoonGlassColors.sage),
                      (0.26, _slate),
                      (0.22, SukoonGlassColors.gold),
                    ])
                      Expanded(
                        flex: (f * 100).round(),
                        child: Container(height: 12, color: c),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _MiniStat(
                      label: 'عميق',
                      value: '1س 24د',
                      dark: dark,
                      color: _plum,
                      icon: Icons.circle,
                    ),
                  ),
                  Expanded(
                    child: _MiniStat(
                      label: 'أساسي',
                      value: '2س 38د',
                      dark: dark,
                      color: SukoonGlassColors.sage,
                      icon: Icons.circle,
                    ),
                  ),
                  Expanded(
                    child: _MiniStat(
                      label: 'أحلام',
                      value: '2س 01د',
                      dark: dark,
                      color: _slate,
                      icon: Icons.circle,
                    ),
                  ),
                  Expanded(
                    child: _MiniStat(
                      label: 'يقظة',
                      value: '39د',
                      dark: dark,
                      color: SukoonGlassColors.gold,
                      icon: Icons.circle,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Steps + water.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: SukoonGlassCard(
                tokens: tok,
                padding: const EdgeInsets.all(18),
                onTap: () => widget.onMetricTap?.call('steps'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const _IconBadge(
                      icon: Icons.directions_walk_rounded,
                      color: SukoonGlassColors.sage,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '8,432',
                      style: _bodyStyle(
                        dark,
                        size: 24,
                        weight: FontWeight.w800,
                      ),
                    ),
                    Text('خطوة اليوم · الهدف 10,000', style: _mutedStyle(dark)),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: Stack(
                        children: <Widget>[
                          Container(
                            height: 7,
                            color: sukoonGlassInk(dark).withValues(alpha: 0.12),
                          ),
                          FractionallySizedBox(
                            widthFactor: 0.84,
                            child: Container(
                              height: 7,
                              color: SukoonGlassColors.sage,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: SukoonGlassCard(
                tokens: tok,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const _IconBadge(
                          icon: Icons.water_drop_rounded,
                          color: _slate,
                        ),
                        const Spacer(),
                        _CircleBtn(
                          icon: Icons.add_rounded,
                          dark: dark,
                          tokens: tok,
                          size: 38,
                          filled: true,
                          semanticLabel: 'أضف كوب ماء',
                          onTap: () {
                            setState(() => _water = (_water + 1).clamp(0, 8));
                            widget.onWaterChanged?.call(_water);
                            widget.onMetricTap?.call('water');
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '$_water / 8',
                      style: _bodyStyle(
                        dark,
                        size: 24,
                        weight: FontWeight.w800,
                      ),
                    ),
                    Text('أكواب ماء اليوم', style: _mutedStyle(dark)),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        for (int i = 0; i < 8; i++) ...<Widget>[
                          if (i > 0) const SizedBox(width: 4),
                          Expanded(
                            child: Container(
                              height: 7,
                              decoration: BoxDecoration(
                                color: i < _water
                                    ? _slate
                                    : sukoonGlassInk(dark)
                                          .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        _Section(title: 'نشاط الأسبوع', dark: dark, actionLabel: 'التفاصيل'),
        SukoonGlassCard(
          tokens: tok,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (int i = 0; i < week.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (i == week.length - 1)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 6),
                          child: SukoonGlassSeed(size: 7),
                        )
                      else
                        const SizedBox(height: 13),
                      Container(
                        height: 26 + week[i] * 62,
                        decoration: BoxDecoration(
                          color: i == week.length - 1
                              ? SukoonGlassColors.gold
                              : SukoonGlassColors.sage.withValues(alpha: 0.55),
                          borderRadius: sukoonGlassPetalRadius(
                            10,
                            Directionality.of(context),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        days[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _mutedStyle(dark, size: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 3) Smart home — scenes, rooms, light sliders, thermostat
// ---------------------------------------------------------------------------

/// Flagship glass smart-home screen: scene chips, room tiles with droplet
/// toggles, a leaf-slider light control for the selected room and a
/// thermostat dial with a gold seed set-point.
class SukoonGlassHomeKit extends StatefulWidget {
  const SukoonGlassHomeKit({
    super.key,
    this.islandTopPadding = 64,
    this.preset = SukoonGlassPreset.ivoryGlass,
    this.onSceneTap,
    this.onRoomToggle,
    this.onLightChanged,
    this.onThermostatChanged,
  });

  final double islandTopPadding;
  final SukoonGlassPreset preset;

  /// Fired with the scene name that was activated.
  final ValueChanged<String>? onSceneTap;

  /// Fired with (room name, new on/off state).
  final void Function(String room, bool on)? onRoomToggle;

  /// Fired with (room name, brightness 0–1).
  final void Function(String room, double brightness)? onLightChanged;

  /// Fired with the new target temperature in °C.
  final ValueChanged<double>? onThermostatChanged;

  @override
  State<SukoonGlassHomeKit> createState() => _SukoonGlassHomeKitState();
}

class _Room {
  _Room(this.name, this.icon, this.color, this.temp, this.brightness, this.on);

  final String name;
  final IconData icon;
  final Color color;
  final double temp;
  double brightness;
  bool on;
}

class _SukoonGlassHomeKitState extends State<SukoonGlassHomeKit> {
  int _scene = 0;
  int _selectedRoom = 0;
  double _target = 22.5;
  int _mode = 0;

  static const List<(String, IconData)> _scenes = <(String, IconData)>[
    ('صباح هادئ', Icons.wb_sunny_rounded),
    ('سينما', Icons.movie_rounded),
    ('نوم', Icons.nightlight_rounded),
    ('ضيوف', Icons.groups_rounded),
  ];

  final List<_Room> _rooms = <_Room>[
    _Room(
      'غرفة المعيشة',
      Icons.weekend_rounded,
      SukoonGlassColors.sage,
      23,
      0.72,
      true,
    ),
    _Room('غرفة النوم', Icons.bed_rounded, _plum, 21.5, 0.35, true),
    _Room(
      'المطبخ',
      Icons.kitchen_rounded,
      SukoonGlassColors.gold,
      24,
      0.9,
      false,
    ),
    _Room('المكتب', Icons.chair_rounded, _slate, 22, 0.6, true),
  ];

  @override
  Widget build(BuildContext context) {
    final bool dark = _isDark(widget.preset);
    final SukoonGlassTokens tok = _tok(widget.preset);
    final _Room room = _rooms[_selectedRoom];

    return _KitShell(
      preset: widget.preset,
      islandTopPadding: widget.islandTopPadding,
      eyebrow: 'سكون · المنزل',
      title: 'البيت الذكي',
      subtitle: 'كل الغرف هادئة · الحرارة 23° · الباب مؤمّن',
      headerAction: _CircleBtn(
        icon: Icons.shield_rounded,
        dark: dark,
        tokens: tok,
        iconColor: SukoonGlassColors.sage,
        semanticLabel: 'الأمان',
      ),
      children: <Widget>[
        // Scenes.
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _scenes.length,
            separatorBuilder: (BuildContext context, int i) =>
                const SizedBox(width: 8),
            itemBuilder: (BuildContext context, int i) => SukoonGlassChip(
              label: _scenes[i].$1,
              icon: _scenes[i].$2,
              selected: _scene == i,
              tokens: tok,
              onTap: () {
                setState(() => _scene = i);
                widget.onSceneTap?.call(_scenes[i].$1);
              },
            ),
          ),
        ),
        _Section(title: 'الغرف', dark: dark, actionLabel: 'إضافة غرفة'),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _rooms.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.98,
          ),
          itemBuilder: (BuildContext context, int i) {
            final _Room r = _rooms[i];
            final bool selected = i == _selectedRoom;
            return SukoonGlassCard(
              tokens: selected
                  ? tok.copyWith(
                      tintColor: SukoonGlassColors.sage.withValues(alpha: 0.5),
                      tintOpacity: dark ? 0.22 : 0.34,
                    )
                  : tok,
              padding: const EdgeInsets.all(16),
              seedDot: selected,
              onTap: () => setState(() => _selectedRoom = i),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      _IconBadge(icon: r.icon, color: r.color),
                      const Spacer(),
                      Semantics(
                        label: 'إضاءة ${r.name}',
                        child: SukoonGlassToggle(
                          value: r.on,
                          onChanged: (bool v) {
                            setState(() => r.on = v);
                            widget.onRoomToggle?.call(r.name, v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    r.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _bodyStyle(
                      dark,
                      size: 15.5,
                      weight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    r.on
                        ? 'الإضاءة ${(r.brightness * 100).round()}٪ · ${r.temp}°'
                        : 'مطفأة · ${r.temp}°',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _mutedStyle(dark),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: Stack(
                      children: <Widget>[
                        Container(
                          height: 6,
                          color: sukoonGlassInk(dark).withValues(alpha: 0.12),
                        ),
                        FractionallySizedBox(
                          widthFactor: r.on ? r.brightness : 0.001,
                          child: Container(height: 6, color: r.color),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        _Section(title: 'إضاءة ${room.name}', dark: dark),
        SukoonGlassCard(
          tokens: tok,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  _IconBadge(
                    icon: Icons.lightbulb_rounded,
                    color: SukoonGlassColors.gold,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'السطوع',
                          style: _bodyStyle(
                            dark,
                            size: 15.5,
                            weight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          room.on ? 'إضاءة دافئة هادئة' : 'الإضاءة مطفأة الآن',
                          style: _mutedStyle(dark),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${(room.brightness * 100).round()}٪',
                    style: _bodyStyle(dark, size: 20, weight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SukoonGlassSlider(
                value: room.brightness,
                label: 'سطوع ${room.name}',
                onChanged: (double v) {
                  setState(() {
                    room.brightness = v;
                    room.on = v > 0.01;
                  });
                  widget.onLightChanged?.call(room.name, v);
                },
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final String w in <String>['دافئ', 'طبيعي', 'بارد'])
                    SukoonGlassChip(
                      label: w,
                      selected: w == 'دافئ',
                      tokens: tok,
                      onTap: () {},
                    ),
                ],
              ),
            ],
          ),
        ),
        _Section(title: 'المناخ', dark: dark),
        SukoonGlassCard(
          tokens: tok,
          seedDot: true,
          child: Column(
            children: <Widget>[
              SizedBox(
                width: 196,
                height: 196,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _DialPainter(
                          fraction: (_target - 16) / 14,
                          color: SukoonGlassColors.sage,
                          dark: dark,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.thermostat_rounded,
                          size: 22,
                          color: sukoonGlassMutedInk(dark),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_target.toStringAsFixed(1)}°',
                          style: _bodyStyle(
                            dark,
                            size: 38,
                            weight: FontWeight.w800,
                          ),
                        ),
                        Text('الحرارة الحالية 23.0°', style: _mutedStyle(dark)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  _CircleBtn(
                    icon: Icons.remove_rounded,
                    dark: dark,
                    tokens: tok,
                    semanticLabel: 'خفض الحرارة',
                    onTap: () {
                      setState(() => _target = (_target - 0.5).clamp(16, 30));
                      widget.onThermostatChanged?.call(_target);
                    },
                  ),
                  const SizedBox(width: 16),
                  _CircleBtn(
                    icon: Icons.add_rounded,
                    dark: dark,
                    tokens: tok,
                    filled: true,
                    semanticLabel: 'رفع الحرارة',
                    onTap: () {
                      setState(() => _target = (_target + 0.5).clamp(16, 30));
                      widget.onThermostatChanged?.call(_target);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: <Widget>[
                  for (int i = 0; i < 3; i++)
                    SukoonGlassChip(
                      label: const <String>['تبريد', 'تدفئة', 'تلقائي'][i],
                      icon: const <IconData>[
                        Icons.ac_unit_rounded,
                        Icons.local_fire_department_rounded,
                        Icons.eco_rounded,
                      ][i],
                      selected: _mode == i,
                      tokens: tok,
                      onTap: () => setState(() => _mode = i),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SukoonGlassCard(
          tokens: tok,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: <Widget>[
              const _IconBadge(icon: Icons.bolt_rounded, color: _clay),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'استهلاك الطاقة اليوم',
                      style: _bodyStyle(
                        dark,
                        size: 15,
                        weight: FontWeight.w800,
                      ),
                    ),
                    Text('أقل بنسبة 12٪ من أمس', style: _mutedStyle(dark)),
                  ],
                ),
              ),
              Text(
                '8.4 ك.و.س',
                style: _bodyStyle(dark, size: 17, weight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 4) Banking — layered balance depth, card stack, quick send, transactions
// ---------------------------------------------------------------------------

/// Flagship glass banking screen. The balance sits on **three stacked
/// glass layers** (real depth, not a flat card), bank cards overlap in a
/// tappable stack, and quick-send avatars + transactions complete the
/// flagship wallet. Dark onyx-olive by default.
class SukoonGlassBankingKit extends StatefulWidget {
  const SukoonGlassBankingKit({
    super.key,
    this.islandTopPadding = 64,
    this.preset = SukoonGlassPreset.onyxOliveGlass,
    this.onActionTap,
    this.onCardTap,
    this.onQuickSendTap,
    this.onTransactionTap,
  });

  final double islandTopPadding;
  final SukoonGlassPreset preset;

  /// Fired with an action id: `transfer`, `pay`, `topup`, `more`.
  final ValueChanged<String>? onActionTap;

  /// Fired with the card index brought to the front of the stack.
  final ValueChanged<int>? onCardTap;

  /// Fired with the contact name chosen for a quick send.
  final ValueChanged<String>? onQuickSendTap;

  /// Fired with the transaction index that was tapped.
  final ValueChanged<int>? onTransactionTap;

  @override
  State<SukoonGlassBankingKit> createState() => _SukoonGlassBankingKitState();
}

class _SukoonGlassBankingKitState extends State<SukoonGlassBankingKit> {
  bool _hidden = false;
  int _frontCard = 0;

  static const List<(String, IconData, String)> _actions =
      <(String, IconData, String)>[
        ('transfer', Icons.swap_horiz_rounded, 'تحويل'),
        ('pay', Icons.receipt_long_rounded, 'دفع فواتير'),
        ('topup', Icons.phone_iphone_rounded, 'شحن'),
        ('more', Icons.more_horiz_rounded, 'المزيد'),
      ];

  static const List<(String, String, Color)> _people =
      <(String, String, Color)>[
        ('سارة', 'س', SukoonGlassColors.sage),
        ('أحمد', 'أ', _slate),
        ('مريم', 'م', _clay),
        ('يوسف', 'ي', _plum),
        ('نور', 'ن', SukoonGlassColors.olive),
        ('كريم', 'ك', SukoonGlassColors.gold),
      ];

  static const List<(IconData, Color, String, String, String, bool)> _tx =
      <(IconData, Color, String, String, String, bool)>[
        (
          Icons.shopping_bag_rounded,
          SukoonGlassColors.sageSoft,
          'متجر الزيتون',
          'اليوم · 10:24 ص',
          '- 342.00',
          false,
        ),
        (
          Icons.account_balance_rounded,
          SukoonGlassColors.goldSoft,
          'راتب شهري',
          'أمس · 9:00 ص',
          '+ 18,500.00',
          true,
        ),
        (
          Icons.restaurant_rounded,
          _clay,
          'مقهى سكون',
          'أمس · 6:41 م',
          '- 96.50',
          false,
        ),
        (
          Icons.directions_car_rounded,
          _slate,
          'مشاوير',
          'الخميس · 8:15 م',
          '- 128.00',
          false,
        ),
      ];

  Widget _bankCard(
    BuildContext context, {
    required bool dark,
    required String label,
    required String number,
    required Color base,
    required bool front,
  }) {
    return Container(
      height: 172,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            base,
            Color.alphaBlend(
              const Color(0xFF0B0C0B).withValues(alpha: 0.42),
              base,
            ),
          ],
        ),
        borderRadius: sukoonGlassPetalRadius(28, Directionality.of(context)),
        border: Border.all(
          color: Colors.white.withValues(alpha: front ? 0.22 : 0.12),
          width: 0.8,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.28),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const SukoonGlassSeed(size: 8),
              const SizedBox(width: 9),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                  color: SukoonGlassColors.inkDark,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.credit_card_rounded,
                size: 22,
                color: SukoonGlassColors.goldSoft,
              ),
            ],
          ),
          const Spacer(),
          Text(
            number,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              height: 1.3,
              letterSpacing: 1.2,
              color: SukoonGlassColors.inkDark,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text(
                'AR · حامل البطاقة',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                  color: SukoonGlassColors.inkDark.withValues(alpha: 0.72),
                ),
              ),
              const Spacer(),
              Text(
                '09/28',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                  color: SukoonGlassColors.inkDark.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _isDark(widget.preset);
    final SukoonGlassTokens tok = _tok(widget.preset);

    return _KitShell(
      preset: widget.preset,
      islandTopPadding: widget.islandTopPadding,
      eyebrow: 'سكون · المال',
      title: 'محفظتي',
      subtitle: 'أهلاً بعودتك — أموالك في أمان وهدوء',
      headerAction: _CircleBtn(
        icon: Icons.notifications_none_rounded,
        dark: dark,
        tokens: tok,
        semanticLabel: 'الإشعارات',
      ),
      children: <Widget>[
        // Balance on three stacked glass layers (depth, not flat).
        SizedBox(
          height: 232,
          child: Stack(
            children: <Widget>[
              PositionedDirectional(
                start: 26,
                end: 26,
                top: 34,
                bottom: 0,
                child: SukoonGlassSurface(
                  tokens: tok.copyWith(depth: 0.3),
                  radius: 30,
                  petal: true,
                  child: const SizedBox.expand(),
                ),
              ),
              PositionedDirectional(
                start: 13,
                end: 13,
                top: 18,
                bottom: 8,
                child: SukoonGlassSurface(
                  tokens: tok.copyWith(depth: 0.45),
                  radius: 30,
                  petal: true,
                  child: const SizedBox.expand(),
                ),
              ),
              PositionedDirectional(
                start: 0,
                end: 0,
                top: 0,
                bottom: 16,
                child: SukoonGlassCard(
                  tokens: tok.copyWith(depth: 0.65),
                  radius: 30,
                  seedDot: true,
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              'الرصيد الإجمالي',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _mutedStyle(dark, size: 13.5),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => _hidden = !_hidden),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                _hidden
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded,
                                size: 19,
                                color: sukoonGlassMutedInk(dark),
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: SukoonGlassColors.sage.withValues(
                                alpha: 0.32,
                              ),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Icon(
                                  Icons.trending_up_rounded,
                                  size: 15,
                                  color: SukoonGlassColors.sageSoft,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '+2.4٪',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    height: 1.3,
                                    color: dark
                                        ? SukoonGlassColors.sageSoft
                                        : SukoonGlassColors.sage,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              _hidden ? '••••••' : '48,250.75',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _bodyStyle(
                                dark,
                                size: 38,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'ج.م',
                            style: _bodyStyle(
                              dark,
                              size: 16,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Expanded(
                            child: _MiniStat(
                              label: 'دخل الشهر',
                              value: '18,500 ج.م',
                              dark: dark,
                              icon: Icons.south_west_rounded,
                              color: SukoonGlassColors.sageSoft,
                            ),
                          ),
                          Expanded(
                            child: _MiniStat(
                              label: 'مصروف الشهر',
                              value: '6,214 ج.م',
                              dark: dark,
                              icon: Icons.north_east_rounded,
                              color: _clay,
                            ),
                          ),
                          SizedBox(
                            width: 92,
                            height: 40,
                            child: CustomPaint(
                              painter: _SparkPainter(
                                values: const <double>[
                                  4.2,
                                  4.6,
                                  4.4,
                                  5.1,
                                  4.9,
                                  5.6,
                                  6.1,
                                ],
                                color: SukoonGlassColors.goldSoft,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Quick actions.
        Row(
          children: <Widget>[
            for (int i = 0; i < _actions.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => widget.onActionTap?.call(_actions[i].$1),
                  child: Column(
                    children: <Widget>[
                      _CircleBtn(
                        icon: _actions[i].$2,
                        dark: dark,
                        tokens: tok,
                        size: 58,
                        filled: i == 0,
                        semanticLabel: _actions[i].$3,
                        onTap: () => widget.onActionTap?.call(_actions[i].$1),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _actions[i].$3,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _bodyStyle(
                          dark,
                          size: 12.5,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        _Section(title: 'بطاقاتي', dark: dark, actionLabel: 'إضافة بطاقة'),
        // Overlapping card stack — tap to bring the other card forward.
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() => _frontCard = 1 - _frontCard);
            widget.onCardTap?.call(_frontCard);
          },
          child: SizedBox(
            height: 216,
            child: Stack(
              children: <Widget>[
                AnimatedPositionedDirectional(
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutCubic,
                  start: _frontCard == 1 ? 0 : 14,
                  end: _frontCard == 1 ? 0 : 14,
                  top: _frontCard == 1 ? 0 : 44,
                  child: _bankCard(
                    context,
                    dark: dark,
                    label: 'بطاقة التوفير',
                    number: '••••  ••••  ••••  9073',
                    base: SukoonGlassColors.olive,
                    front: _frontCard == 1,
                  ),
                ),
                AnimatedPositionedDirectional(
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutCubic,
                  start: _frontCard == 0 ? 0 : 14,
                  end: _frontCard == 0 ? 0 : 14,
                  top: _frontCard == 0 ? 0 : 44,
                  child: _bankCard(
                    context,
                    dark: dark,
                    label: 'البطاقة الرئيسية',
                    number: '••••  ••••  ••••  4218',
                    base: SukoonGlassColors.sage,
                    front: _frontCard == 0,
                  ),
                ),
              ],
            ),
          ),
        ),
        _Section(
          title: 'إرسال سريع',
          dark: dark,
          actionLabel: 'كل جهات الاتصال',
        ),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _people.length + 1,
            separatorBuilder: (BuildContext context, int i) =>
                const SizedBox(width: 14),
            itemBuilder: (BuildContext context, int i) {
              if (i == 0) {
                return Column(
                  children: <Widget>[
                    _CircleBtn(
                      icon: Icons.add_rounded,
                      dark: dark,
                      tokens: tok,
                      size: 58,
                      semanticLabel: 'جهة اتصال جديدة',
                      onTap: () => widget.onQuickSendTap?.call('جديد'),
                    ),
                    const SizedBox(height: 8),
                    Text('جديد', style: _mutedStyle(dark, size: 12.5)),
                  ],
                );
              }
              final (String name, String initial, Color color) = _people[i - 1];
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.onQuickSendTap?.call(name),
                child: Column(
                  children: <Widget>[
                    _Avatar(initial: initial, color: color, size: 58),
                    const SizedBox(height: 8),
                    Text(
                      name,
                      style: _bodyStyle(
                        dark,
                        size: 12.5,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        _Section(title: 'أحدث الحركات', dark: dark, actionLabel: 'عرض الكل'),
        SukoonGlassCard(
          tokens: tok,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < _tx.length; i++) ...<Widget>[
                if (i > 0) _Divider(dark: dark, indent: 58),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => widget.onTransactionTap?.call(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: Row(
                      children: <Widget>[
                        _IconBadge(icon: _tx[i].$1, color: _tx[i].$2),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                _tx[i].$3,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _bodyStyle(
                                  dark,
                                  size: 15,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              Text(_tx[i].$4, style: _mutedStyle(dark)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              _tx[i].$5,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                height: 1.35,
                                color: _tx[i].$6
                                    ? SukoonGlassColors.sageSoft
                                    : sukoonGlassInk(dark),
                              ),
                            ),
                            Text('ج.م', style: _mutedStyle(dark, size: 11.5)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        SukoonGlassCard(
          tokens: tok,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: <Widget>[
              const _IconBadge(
                icon: Icons.savings_rounded,
                color: SukoonGlassColors.goldSoft,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'هدف الادخار: رحلة الربيع',
                      style: _bodyStyle(
                        dark,
                        size: 15,
                        weight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: Stack(
                        children: <Widget>[
                          Container(
                            height: 7,
                            color: sukoonGlassInk(dark).withValues(alpha: 0.14),
                          ),
                          FractionallySizedBox(
                            widthFactor: 0.62,
                            child: Container(
                              height: 7,
                              color: SukoonGlassColors.gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Text(
                '62٪',
                style: _bodyStyle(dark, size: 17, weight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 5) Social — stories ring, composer, glass feed
// ---------------------------------------------------------------------------

/// Flagship glass social screen: story rings with a gold seed gap, a
/// frosted composer and a feed of glass post cards with working
/// like/save actions.
class SukoonGlassSocialKit extends StatefulWidget {
  const SukoonGlassSocialKit({
    super.key,
    this.islandTopPadding = 64,
    this.preset = SukoonGlassPreset.ivoryGlass,
    this.onStoryTap,
    this.onPostTap,
    this.onLikeChanged,
    this.onPublish,
  });

  final double islandTopPadding;
  final SukoonGlassPreset preset;

  /// Fired with the story index (0 is "your story").
  final ValueChanged<int>? onStoryTap;

  /// Fired with the post index that was tapped.
  final ValueChanged<int>? onPostTap;

  /// Fired with (post index, new liked state).
  final void Function(int post, bool liked)? onLikeChanged;

  /// Fired with the composer text when publishing.
  final ValueChanged<String>? onPublish;

  @override
  State<SukoonGlassSocialKit> createState() => _SukoonGlassSocialKitState();
}

class _Post {
  const _Post(
    this.name,
    this.initial,
    this.color,
    this.time,
    this.text,
    this.likes,
    this.comments, {
    this.media,
    this.mediaCaption,
  });

  final String name;
  final String initial;
  final Color color;
  final String time;
  final String text;
  final int likes;
  final int comments;
  final Color? media;
  final String? mediaCaption;
}

class _SukoonGlassSocialKitState extends State<SukoonGlassSocialKit> {
  int _filter = 0;
  final Set<int> _liked = <int>{1};
  final Set<int> _saved = <int>{};
  final TextEditingController _composer = TextEditingController();

  static const List<(String, String, Color)> _stories =
      <(String, String, Color)>[
        ('قصتك', 'أ', SukoonGlassColors.sage),
        ('سارة', 'س', _clay),
        ('أحمد', 'أ', _slate),
        ('مريم', 'م', _plum),
        ('يوسف', 'ي', SukoonGlassColors.olive),
        ('نور', 'ن', SukoonGlassColors.gold),
      ];

  static const List<_Post> _posts = <_Post>[
    _Post(
      'سارة النجار',
      'س',
      _clay,
      'قبل ساعتين',
      'أخيراً وصلت لقمة الجبل عند الفجر. الهدوء هناك يشبه الزجاج المصقول — كل شيء واضح وبارد وجميل.',
      248,
      32,
      media: SukoonGlassColors.sage,
      mediaCaption: 'قمة الجبل · 5:42 ص',
    ),
    _Post(
      'أحمد سامي',
      'أ',
      _slate,
      'قبل ٥ ساعات',
      'سؤال للمصممين: ما أول شيء تلاحظونه في واجهة تطبيق جديد؟ أنا أبدأ دائماً من الأزرار والمنزلقات.',
      96,
      57,
    ),
    _Post(
      'مريم خليل',
      'م',
      _plum,
      'أمس',
      'وصفة اليوم: شاي بالمريمية والعسل على نار هادئة. أحياناً أبسط الأشياء هي الأفخم.',
      412,
      74,
      media: _clay,
      mediaCaption: 'ركن الشاي في بيتي',
    ),
  ];

  @override
  void dispose() {
    _composer.dispose();
    super.dispose();
  }

  Widget _action({
    required IconData icon,
    required String label,
    required bool dark,
    Color? color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 20, color: color ?? sukoonGlassMutedInk(dark)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                height: 1.35,
                color: color ?? sukoonGlassMutedInk(dark),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _isDark(widget.preset);
    final SukoonGlassTokens tok = _tok(widget.preset);
    final bool canPublish = _composer.text.trim().isNotEmpty;

    return _KitShell(
      preset: widget.preset,
      islandTopPadding: widget.islandTopPadding,
      eyebrow: 'سكون · الأصدقاء',
      title: 'المجتمع',
      subtitle: 'لحظات هادئة من أشخاص تحبهم',
      headerAction: _CircleBtn(
        icon: Icons.search_rounded,
        dark: dark,
        tokens: tok,
        semanticLabel: 'بحث',
      ),
      children: <Widget>[
        // Stories.
        SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _stories.length,
            separatorBuilder: (BuildContext context, int i) =>
                const SizedBox(width: 16),
            itemBuilder: (BuildContext context, int i) {
              final (String name, String initial, Color color) = _stories[i];
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.onStoryTap?.call(i),
                child: Column(
                  children: <Widget>[
                    Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        _Avatar(
                          initial: initial,
                          color: color,
                          size: 58,
                          ring: i > 0,
                        ),
                        if (i == 0)
                          PositionedDirectional(
                            bottom: -2,
                            end: -2,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: SukoonGlassColors.sage,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: dark
                                      ? const Color(0xFF171A12)
                                      : SukoonGlassColors.ivory,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      name,
                      style: _bodyStyle(
                        dark,
                        size: 12.5,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        // Composer.
        SukoonGlassCard(
          tokens: tok,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const _Avatar(
                    initial: 'أ',
                    color: SukoonGlassColors.sage,
                    size: 44,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SukoonGlassInput(
                      controller: _composer,
                      hint: 'شارك لحظة هادئة…',
                      tokens: tok,
                      onChanged: (String _) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  _action(
                    icon: Icons.image_rounded,
                    label: 'صورة',
                    dark: dark,
                    color: SukoonGlassColors.sage,
                  ),
                  _action(
                    icon: Icons.location_on_rounded,
                    label: 'مكان',
                    dark: dark,
                    color: _clay,
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 118,
                    child: SukoonGlassButton(
                      label: 'نشر',
                      icon: Icons.send_rounded,
                      primary: true,
                      height: 46,
                      onPressed: canPublish
                          ? () {
                              widget.onPublish?.call(_composer.text.trim());
                              _composer.clear();
                              setState(() {});
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (int i = 0; i < 3; i++)
              SukoonGlassChip(
                label: const <String>['الكل', 'الأصدقاء', 'المحفوظة'][i],
                selected: _filter == i,
                tokens: tok,
                onTap: () => setState(() => _filter = i),
              ),
          ],
        ),
        // Feed.
        for (int i = 0; i < _posts.length; i++) ...<Widget>[
          const SizedBox(height: 14),
          SukoonGlassCard(
            tokens: tok,
            padding: const EdgeInsets.all(18),
            seedDot: i == 0,
            onTap: () => widget.onPostTap?.call(i),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _Avatar(
                      initial: _posts[i].initial,
                      color: _posts[i].color,
                      size: 48,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            _posts[i].name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _bodyStyle(
                              dark,
                              size: 15.5,
                              weight: FontWeight.w800,
                            ),
                          ),
                          Text(_posts[i].time, style: _mutedStyle(dark)),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.more_horiz_rounded,
                      size: 22,
                      color: sukoonGlassMutedInk(dark),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(_posts[i].text, style: _bodyStyle(dark, size: 15)),
                if (_posts[i].media != null) ...<Widget>[
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: sukoonGlassPetalRadius(
                      22,
                      Directionality.of(context),
                    ),
                    child: SizedBox(
                      height: 168,
                      child: Stack(
                        fit: StackFit.expand,
                        children: <Widget>[
                          CustomPaint(
                            painter: _MediaPainter(base: _posts[i].media!),
                          ),
                          PositionedDirectional(
                            bottom: 12,
                            start: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B0C0B)
                                    .withValues(alpha: 0.42),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const SukoonGlassSeed(size: 6),
                                  const SizedBox(width: 7),
                                  Text(
                                    _posts[i].mediaCaption ?? '',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      height: 1.3,
                                      color: SukoonGlassColors.inkDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                _Divider(dark: dark),
                const SizedBox(height: 4),
                Row(
                  children: <Widget>[
                    _action(
                      icon: _liked.contains(i)
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      label:
                          '${_posts[i].likes + (_liked.contains(i) ? 1 : 0)}',
                      dark: dark,
                      color: _liked.contains(i) ? _clay : null,
                      onTap: () {
                        setState(() {
                          if (_liked.contains(i)) {
                            _liked.remove(i);
                          } else {
                            _liked.add(i);
                          }
                        });
                        widget.onLikeChanged?.call(i, _liked.contains(i));
                      },
                    ),
                    const SizedBox(width: 8),
                    _action(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: '${_posts[i].comments}',
                      dark: dark,
                      onTap: () => widget.onPostTap?.call(i),
                    ),
                    const SizedBox(width: 8),
                    _action(
                      icon: Icons.share_rounded,
                      label: 'مشاركة',
                      dark: dark,
                    ),
                    const Spacer(),
                    _action(
                      icon: _saved.contains(i)
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      label: '',
                      dark: dark,
                      color: _saved.contains(i) ? SukoonGlassColors.gold : null,
                      onTap: () => setState(() {
                        if (_saved.contains(i)) {
                          _saved.remove(i);
                        } else {
                          _saved.add(i);
                        }
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 6) Learning — streak, course progress, lesson path, quiz
// ---------------------------------------------------------------------------

/// Flagship glass learning screen: seed streak, course progress ring,
/// a petal-node lesson path and an interactive quiz card with calm
/// right/wrong feedback.
class SukoonGlassLearningKit extends StatefulWidget {
  const SukoonGlassLearningKit({
    super.key,
    this.islandTopPadding = 64,
    this.preset = SukoonGlassPreset.sageGlass,
    this.onContinue,
    this.onLessonTap,
    this.onQuizAnswer,
    this.onStreakTap,
  });

  final double islandTopPadding;
  final SukoonGlassPreset preset;

  /// Fired when "continue lesson" is pressed.
  final VoidCallback? onContinue;

  /// Fired with the lesson index that was tapped.
  final ValueChanged<int>? onLessonTap;

  /// Fired with (option index, whether it was correct).
  final void Function(int option, bool correct)? onQuizAnswer;

  /// Fired when the streak card is tapped.
  final VoidCallback? onStreakTap;

  @override
  State<SukoonGlassLearningKit> createState() => _SukoonGlassLearningKitState();
}

class _SukoonGlassLearningKitState extends State<SukoonGlassLearningKit> {
  int? _quizPick;
  static const int _quizCorrect = 1;

  static const List<(String, String, int)> _lessons = <(String, String, int)>[
    // (title, meta, state: 0 done, 1 current, 2 locked)
    ('ما هي الهوية البصرية؟', '8 دقائق · فيديو', 0),
    ('الألوان الهادئة والتوازن', '12 دقيقة · فيديو', 0),
    ('الزجاج المصقول والعمق', '15 دقيقة · تطبيق عملي', 1),
    ('الأزرار والمنزلقات المميزة', '10 دقائق · فيديو', 2),
    ('الحركة والبذرة الذهبية', '9 دقائق · اختبار', 2),
  ];

  static const List<String> _options = <String>[
    'إضافة توهّج قوي حول كل عنصر',
    'تمويه الخلفية مع حافة لامعة رقيقة وظل هادئ',
    'استخدام ألوان صارخة متباينة',
  ];

  @override
  Widget build(BuildContext context) {
    final bool dark = _isDark(widget.preset);
    final SukoonGlassTokens tok = _tok(widget.preset);
    const List<String> weekDays = <String>[
      'السبت',
      'الأحد',
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
    ];

    return _KitShell(
      preset: widget.preset,
      islandTopPadding: widget.islandTopPadding,
      eyebrow: 'سكون · المعرفة',
      title: 'تعلّمي',
      subtitle: 'خطوة صغيرة كل يوم تصنع بذرة كبيرة',
      headerAction: _CircleBtn(
        icon: Icons.school_rounded,
        dark: dark,
        tokens: tok,
        semanticLabel: 'شهاداتي',
      ),
      children: <Widget>[
        // Streak.
        SukoonGlassCard(
          tokens: tok,
          seedDot: true,
          onTap: widget.onStreakTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const _IconBadge(
                    icon: Icons.local_fire_department_rounded,
                    color: SukoonGlassColors.gold,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'سلسلة 12 يوماً',
                          style: _bodyStyle(
                            dark,
                            size: 17,
                            weight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'أكمل درس اليوم لتحافظ على السلسلة',
                          style: _mutedStyle(dark),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '12',
                    style: _bodyStyle(dark, size: 30, weight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: <Widget>[
                  for (int i = 0; i < 7; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        children: <Widget>[
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: i < 5
                                  ? SukoonGlassColors.sage
                                  : i == 5
                                  ? SukoonGlassColors.gold.withValues(
                                      alpha: 0.22,
                                    )
                                  : sukoonGlassInk(dark)
                                        .withValues(alpha: 0.08),
                              borderRadius: sukoonGlassPetalRadius(
                                15,
                                Directionality.of(context),
                              ),
                              border: i == 5
                                  ? Border.all(
                                      color: SukoonGlassColors.gold,
                                      width: 1.6,
                                    )
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: i < 5
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 18,
                                    color: Colors.white,
                                  )
                                : i == 5
                                ? const SukoonGlassSeed(size: 9)
                                : Icon(
                                    Icons.circle,
                                    size: 7,
                                    color: sukoonGlassMutedInk(dark),
                                  ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            weekDays[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _mutedStyle(dark, size: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        _Section(title: 'واصل من حيث توقفت', dark: dark),
        // Course progress.
        SukoonGlassCard(
          tokens: tok,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  SizedBox(
                    width: 84,
                    height: 84,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _ProgressRingPainter(
                              value: 0.68,
                              color: SukoonGlassColors.sage,
                              dark: dark,
                            ),
                          ),
                        ),
                        Text(
                          '68٪',
                          style: _bodyStyle(
                            dark,
                            size: 17,
                            weight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'أساسيات تصميم الواجهات',
                          style: _bodyStyle(
                            dark,
                            size: 17,
                            weight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'الدرس 9 من 14 · تبقّى ساعتان تقريباً',
                          style: _mutedStyle(dark),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            SukoonGlassChip(
                              label: 'مبتدئ',
                              icon: Icons.eco_rounded,
                              tokens: tok,
                              onTap: () {},
                            ),
                            SukoonGlassChip(
                              label: 'شهادة',
                              icon: Icons.emoji_events_rounded,
                              tokens: tok,
                              onTap: () {},
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SukoonGlassButton(
                label: 'واصل الدرس: الزجاج المصقول',
                icon: Icons.play_circle_rounded,
                primary: true,
                onPressed: widget.onContinue ?? () {},
              ),
            ],
          ),
        ),
        _Section(title: 'مسار الدروس', dark: dark, actionLabel: 'كل الدورات'),
        SukoonGlassCard(
          tokens: tok,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < _lessons.length; i++)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => widget.onLessonTap?.call(i),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Column(
                          children: <Widget>[
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: switch (_lessons[i].$3) {
                                  0 => SukoonGlassColors.sage,
                                  1 => SukoonGlassColors.gold.withValues(
                                    alpha: 0.2,
                                  ),
                                  _ => sukoonGlassInk(
                                    dark,
                                  ).withValues(alpha: 0.08),
                                },
                                borderRadius: sukoonGlassPetalRadius(
                                  16,
                                  Directionality.of(context),
                                ),
                                border: _lessons[i].$3 == 1
                                    ? Border.all(
                                        color: SukoonGlassColors.gold,
                                        width: 1.6,
                                      )
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: switch (_lessons[i].$3) {
                                0 => const Icon(
                                  Icons.check_rounded,
                                  size: 19,
                                  color: Colors.white,
                                ),
                                1 => const SukoonGlassSeed(size: 10),
                                _ => Icon(
                                  Icons.lock_rounded,
                                  size: 17,
                                  color: sukoonGlassMutedInk(dark),
                                ),
                              },
                            ),
                            if (i < _lessons.length - 1)
                              Expanded(
                                child: Container(
                                  width: 2,
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  color: sukoonGlassInk(dark)
                                      .withValues(alpha: 0.14),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 18, top: 6),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        _lessons[i].$1,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: _bodyStyle(
                                          dark,
                                          size: 15,
                                          weight: _lessons[i].$3 == 1
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _lessons[i].$2,
                                        style: _mutedStyle(dark),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_lessons[i].$3 == 1)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: SukoonGlassColors.gold.withValues(
                                        alpha: 0.2,
                                      ),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      'الآن',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        height: 1.3,
                                        color: dark
                                            ? SukoonGlassColors.goldSoft
                                            : SukoonGlassColors.olive,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        _Section(title: 'اختبر نفسك', dark: dark),
        // Quiz.
        SukoonGlassCard(
          tokens: tok,
          seedDot: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const _IconBadge(
                    icon: Icons.menu_book_rounded,
                    color: SukoonGlassColors.olive,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'سؤال سريع · نقطة ذهبية',
                      style: _mutedStyle(dark, size: 13),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const SukoonGlassSeed(size: 8),
                      const SizedBox(width: 6),
                      Text(
                        '240',
                        style: _bodyStyle(
                          dark,
                          size: 15,
                          weight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'ما الذي يصنع عمق الزجاج المصقول في سكون؟',
                style: _bodyStyle(dark, size: 16.5, weight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              for (int i = 0; i < _options.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: 10),
                Builder(
                  builder: (BuildContext context) {
                    final bool picked = _quizPick == i;
                    final bool answered = _quizPick != null;
                    final bool correct = i == _quizCorrect;
                    final Color accent = !answered
                        ? SukoonGlassColors.sage
                        : correct
                        ? SukoonGlassColors.sage
                        : _clay;
                    return SukoonGlassSurface(
                      tokens: tok.copyWith(
                        tintColor: answered && (correct || picked)
                            ? accent.withValues(alpha: 0.55)
                            : tok.tintColor,
                        tintOpacity: answered && (correct || picked)
                            ? (dark ? 0.3 : 0.4)
                            : tok.tintOpacity,
                      ),
                      radius: 18,
                      petal: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      onTap: answered
                          ? null
                          : () {
                              setState(() => _quizPick = i);
                              widget.onQuizAnswer?.call(i, correct);
                            },
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: answered && (correct || picked)
                                  ? accent
                                  : sukoonGlassInk(dark).withValues(alpha: 0.1),
                              borderRadius: sukoonGlassPetalRadius(
                                12,
                                Directionality.of(context),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: answered && correct
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 17,
                                    color: Colors.white,
                                  )
                                : answered && picked
                                ? const Icon(
                                    Icons.close_rounded,
                                    size: 17,
                                    color: Colors.white,
                                  )
                                : Text(
                                    const <String>['أ', 'ب', 'ج'][i],
                                    style: _bodyStyle(
                                      dark,
                                      size: 13.5,
                                      weight: FontWeight.w800,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _options[i],
                              style: _bodyStyle(
                                dark,
                                size: 14.5,
                                weight: picked
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
              if (_quizPick != null) ...<Widget>[
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: SukoonGlassSeed(size: 7),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        _quizPick == _quizCorrect
                            ? 'أحسنت — العمق في سكون يأتي من التمويه والحافة الرقيقة والظل الهادئ، بلا أي توهّج.'
                            : 'ليس تماماً — في سكون لا يوجد توهّج أبداً؛ العمق من تمويه الخلفية وحافة لامعة رقيقة وظل هادئ.',
                        style: _bodyStyle(dark, size: 13.5),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: SukoonGlassCard(
                tokens: tok,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const _IconBadge(icon: Icons.timer_rounded, color: _slate),
                    const SizedBox(height: 12),
                    Text(
                      '3س 20د',
                      style: _bodyStyle(
                        dark,
                        size: 20,
                        weight: FontWeight.w800,
                      ),
                    ),
                    Text('وقت التعلم هذا الأسبوع', style: _mutedStyle(dark)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: SukoonGlassCard(
                tokens: tok,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const _IconBadge(
                      icon: Icons.emoji_events_rounded,
                      color: SukoonGlassColors.gold,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '7 شارات',
                      style: _bodyStyle(
                        dark,
                        size: 20,
                        weight: FontWeight.w800,
                      ),
                    ),
                    Text('آخرها: «عين المصمم»', style: _mutedStyle(dark)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
