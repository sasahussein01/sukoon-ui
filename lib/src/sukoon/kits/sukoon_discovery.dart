// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// اكتشاف سكون — تغذية اكتشاف بأسلوب اللوحات المثبّتة (masonry) لكن
// بهوية سكون: زوايا بتلة، نقطة بذرة ذهبية، أخضر مريمي وذهبي،
// وتنقّل حبّة عائمة زجاجية. كل «الصور» فن إجرائي مرسوم بالكود —
// لا صور مسحوبة ولا أصول خارجية.
// Sukoon Discovery (v9): a Pinterest-like masonry discovery feed in
// Sukoon's own identity — petal corners, golden seed, sage-teal/gold,
// glass floating pill nav. All pin art is procedural CustomPainter
// scenes (coast / night / abstract / architecture); no scraped photos.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../theme.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Data
// ---------------------------------------------------------------------------

/// مشهد الفن الإجرائي داخل البطاقة.
enum SukoonPinScene {
  /// ساحل: سماء وشمس وأمواج متطبقة.
  coast,

  /// ليل: قمر ونجوم وتلال وأقواس مضيئة.
  night,

  /// تجريدي: بتلات متداخلة وحلقات وبذور.
  abstract,

  /// عمارة: أقواس متراجعة وأعمدة ودرج.
  architecture,
}

/// بيانات بطاقة اكتشاف واحدة.
class SukoonPinData {
  const SukoonPinData({
    required this.id,
    required this.title,
    this.subtitle,
    this.board,
    this.scene = SukoonPinScene.coast,
    this.seed = 0,
    this.aspectRatio = 0.8,
    this.durationLabel,
    this.muted = false,
  }) : assert(aspectRatio > 0, 'aspectRatio يجب أن يكون موجبًا');

  final String id;
  final String title;

  /// Small line under the title (author, place, category…).
  final String? subtitle;

  /// Board this pin belongs to — matched by [SukoonDiscoveryFeed] chips.
  final String? board;

  /// Procedural art scene.
  final SukoonPinScene scene;

  /// Deterministic art seed: same seed, same artwork, every build.
  final int seed;

  /// Width / height of the art area. Vary it (0.6–1.3) for the
  /// staggered masonry rhythm.
  final double aspectRatio;

  /// Video duration badge, e.g. `0:42`. Null hides the badge.
  final String? durationLabel;

  /// Shows the muted-speaker badge (video pins).
  final bool muted;
}

/// عنصر في شريط التنقّل الحبّة العائمة.
class SukoonPillNavItem {
  const SukoonPillNavItem({
    required this.icon,
    required this.label,
    this.selectedIcon,
  });

  final IconData icon;
  final IconData? selectedIcon;

  /// Arabic label — shown inside the selected pill (and always in
  /// semantics).
  final String label;
}

// ---------------------------------------------------------------------------
// Procedural pin art
// ---------------------------------------------------------------------------

/// Deterministic tiny PRNG so a seed always paints the same scene.
class _SeededRandom {
  _SeededRandom(int seed) : _state = (seed * 2654435761) & 0x7fffffff;

  int _state;

  double next() {
    _state = (_state * 1103515245 + 12345) & 0x7fffffff;
    return _state / 0x7fffffff;
  }

  double range(double min, double max) => min + next() * (max - min);
}

class _Palette {
  const _Palette(this.sky, this.mid, this.deep, this.accent, this.glow);

  final List<Color> sky;
  final Color mid;
  final Color deep;
  final Color accent;
  final Color glow;
}

const Map<SukoonPinScene, List<_Palette>> _palettes =
    <SukoonPinScene, List<_Palette>>{
      SukoonPinScene.coast: <_Palette>[
        _Palette(
          <Color>[Color(0xFFF6E7C8), Color(0xFFBFE3D4), Color(0xFF5FA98F)],
          Color(0xFF2E7D6B),
          Color(0xFF14493C),
          Color(0xFFE4B96E),
          Color(0xFFFFF3D6),
        ),
        _Palette(
          <Color>[Color(0xFFF9DCC4), Color(0xFFF2B8A0), Color(0xFF7FB5A8)],
          Color(0xFF3E8E7E),
          Color(0xFF1D4A42),
          Color(0xFFB57E24),
          Color(0xFFFFE9C9),
        ),
        _Palette(
          <Color>[Color(0xFFE8F0E4), Color(0xFFA9CDBB), Color(0xFF4E8D7C)],
          Color(0xFF256B5C),
          Color(0xFF0F3A2F),
          Color(0xFFD9A441),
          Color(0xFFF6E7C8),
        ),
      ],
      SukoonPinScene.night: <_Palette>[
        _Palette(
          <Color>[Color(0xFF0D1B2E), Color(0xFF16324A), Color(0xFF1E4A3C)],
          Color(0xFF12261F),
          Color(0xFF0A1712),
          Color(0xFFE4B96E),
          Color(0xFFF6E7C8),
        ),
        _Palette(
          <Color>[Color(0xFF191430), Color(0xFF2A2150), Color(0xFF14493C)],
          Color(0xFF101E1A),
          Color(0xFF08120E),
          Color(0xFF7FD1B9),
          Color(0xFFEDE7FF),
        ),
        _Palette(
          <Color>[Color(0xFF0C2422), Color(0xFF14493C), Color(0xFF0B6552)],
          Color(0xFF0E2A24),
          Color(0xFF07150F),
          Color(0xFFE4B96E),
          Color(0xFFFFF3D6),
        ),
      ],
      SukoonPinScene.abstract: <_Palette>[
        _Palette(
          <Color>[Color(0xFFF5F2EB), Color(0xFFD9EADF), Color(0xFFBFE3D4)],
          Color(0xFF5FA98F),
          Color(0xFF0B6552),
          Color(0xFFB57E24),
          Color(0xFFF6E7C8),
        ),
        _Palette(
          <Color>[Color(0xFFF9EFE0), Color(0xFFF6E7C8), Color(0xFFEAD9AE)],
          Color(0xFF7FA98F),
          Color(0xFF14493C),
          Color(0xFFC98A2B),
          Color(0xFFFFF3D6),
        ),
        _Palette(
          <Color>[Color(0xFFEDF3EE), Color(0xFFC9EBDD), Color(0xFF9AD3BE)],
          Color(0xFF3E8E7E),
          Color(0xFF0F3A2F),
          Color(0xFFD9A441),
          Color(0xFFF6E7C8),
        ),
      ],
      SukoonPinScene.architecture: <_Palette>[
        _Palette(
          <Color>[Color(0xFFF6E7C8), Color(0xFFF0DDB4), Color(0xFFD9C69A)],
          Color(0xFF8A6D3B),
          Color(0xFF4A3A1C),
          Color(0xFF0B6552),
          Color(0xFFFFF3D6),
        ),
        _Palette(
          <Color>[Color(0xFFE8EDE6), Color(0xFFCBD8CC), Color(0xFF9DB4A4)],
          Color(0xFF4E6B5E),
          Color(0xFF1D332A),
          Color(0xFFB57E24),
          Color(0xFFF6E7C8),
        ),
        _Palette(
          <Color>[Color(0xFFF9E4D4), Color(0xFFF2C9A8), Color(0xFFD9A87E)],
          Color(0xFF96684A),
          Color(0xFF4A2E1C),
          Color(0xFF14493C),
          Color(0xFFFFE9C9),
        ),
      ],
    };

class _PinScenePainter extends CustomPainter {
  const _PinScenePainter({required this.scene, required this.seed});

  final SukoonPinScene scene;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final List<_Palette> options = _palettes[scene]!;
    final _Palette palette = options[seed.abs() % options.length];
    final _SeededRandom random = _SeededRandom(seed + 7);
    final Rect rect = Offset.zero & size;

    final Paint sky = Paint()
      ..shader = ui.Gradient.linear(
        rect.topCenter,
        rect.bottomCenter,
        palette.sky,
        const <double>[0, 0.55, 1],
      );
    canvas.drawRect(rect, sky);

    switch (scene) {
      case SukoonPinScene.coast:
        _paintCoast(canvas, size, palette, random);
      case SukoonPinScene.night:
        _paintNight(canvas, size, palette, random);
      case SukoonPinScene.abstract:
        _paintAbstract(canvas, size, palette, random);
      case SukoonPinScene.architecture:
        _paintArchitecture(canvas, size, palette, random);
    }

    // Soft inner vignette + seed signature dot (bottom-start petal corner).
    final Paint vignette = Paint()
      ..shader = ui.Gradient.radial(
        rect.center,
        size.longestSide * 0.75,
        <Color>[Colors.transparent, Colors.black.withValues(alpha: 0.10)],
        <double>[0.62, 1],
      );
    canvas.drawRect(rect, vignette);
    canvas.drawCircle(
      Offset(14, size.height - 14),
      3.5,
      Paint()..color = palette.accent.withValues(alpha: 0.9),
    );
  }

  void _paintCoast(Canvas canvas, Size size, _Palette p, _SeededRandom random) {
    // Sun disc with halo.
    final Offset sun = Offset(
      size.width * random.range(0.62, 0.8),
      size.height * random.range(0.18, 0.3),
    );
    canvas.drawCircle(
      sun,
      size.width * 0.24,
      Paint()..color = p.glow.withValues(alpha: 0.45),
    );
    canvas.drawCircle(sun, size.width * 0.13, Paint()..color = p.accent);

    // Layered wave bands.
    for (int i = 0; i < 4; i++) {
      final double top = size.height * (0.48 + i * 0.13);
      final double amp = size.height * (0.03 + i * 0.008);
      final double phase = random.range(0, math.pi * 2);
      final Path wave = Path()..moveTo(0, top);
      for (double x = 0; x <= size.width; x += 6) {
        wave.lineTo(
          x,
          top + math.sin(phase + x / size.width * math.pi * 2.2) * amp,
        );
      }
      wave
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      final Color color = Color.lerp(p.mid, p.deep, i / 3)!;
      canvas.drawPath(
        wave,
        Paint()..color = color.withValues(alpha: 0.55 + i * 0.15),
      );
    }

    // Foam seeds on the water.
    for (int i = 0; i < 14; i++) {
      canvas.drawCircle(
        Offset(
          random.next() * size.width,
          size.height * random.range(0.55, 0.95),
        ),
        random.range(1.2, 2.6),
        Paint()..color = Colors.white.withValues(alpha: 0.5),
      );
    }
  }

  void _paintNight(Canvas canvas, Size size, _Palette p, _SeededRandom random) {
    // Stars.
    for (int i = 0; i < 46; i++) {
      canvas.drawCircle(
        Offset(random.next() * size.width, random.next() * size.height * 0.62),
        random.range(0.7, 1.9),
        Paint()
          ..color = Colors.white.withValues(alpha: random.range(0.35, 0.95)),
      );
    }

    // Crescent moon: glow disc minus offset sky disc.
    final Offset moon = Offset(
      size.width * random.range(0.68, 0.82),
      size.height * 0.2,
    );
    canvas.drawCircle(
      moon,
      size.width * 0.2,
      Paint()..color = p.glow.withValues(alpha: 0.22),
    );
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawCircle(moon, size.width * 0.115, Paint()..color = p.glow);
    canvas.drawCircle(
      moon + Offset(size.width * 0.055, -size.width * 0.03),
      size.width * 0.1,
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();

    // Hill silhouettes.
    for (int i = 0; i < 3; i++) {
      final double base = size.height * (0.62 + i * 0.13);
      final Path hill = Path()..moveTo(0, size.height);
      hill.lineTo(0, base + random.range(-8, 8));
      hill.quadraticBezierTo(
        size.width * random.range(0.3, 0.45),
        base - size.height * random.range(0.08, 0.16),
        size.width * 0.62,
        base,
      );
      hill.quadraticBezierTo(
        size.width * 0.85,
        base - size.height * 0.05,
        size.width,
        base + 6,
      );
      hill
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(hill, Paint()..color = Color.lerp(p.mid, p.deep, i / 2)!);
    }

    // Lit arched windows on the nearest hill.
    for (int i = 0; i < 7; i++) {
      final double x = size.width * random.range(0.08, 0.9);
      final double y = size.height * random.range(0.8, 0.93);
      final RRect window = RRect.fromRectAndCorners(
        Rect.fromLTWH(x, y, 7, 11),
        topLeft: const Radius.circular(3.5),
        topRight: const Radius.circular(3.5),
      );
      canvas.drawRRect(
        window,
        Paint()..color = p.accent.withValues(alpha: random.range(0.6, 1)),
      );
    }
  }

  void _paintAbstract(
    Canvas canvas,
    Size size,
    _Palette p,
    _SeededRandom random,
  ) {
    // Overlapping petal blobs.
    for (int i = 0; i < 5; i++) {
      final Offset center = Offset(
        size.width * random.range(0.15, 0.85),
        size.height * random.range(0.15, 0.85),
      );
      final double r = size.width * random.range(0.22, 0.42);
      final Color color = i.isEven ? p.mid : p.deep;
      canvas.drawCircle(
        center,
        r,
        Paint()..color = color.withValues(alpha: 0.20 + i * 0.05),
      );
    }

    // Concentric seed rings.
    final Offset rings = Offset(
      size.width * random.range(0.6, 0.78),
      size.height * random.range(0.24, 0.4),
    );
    for (int i = 4; i >= 1; i--) {
      canvas.drawCircle(
        rings,
        size.width * 0.075 * i,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = p.deep.withValues(alpha: 0.16 + (4 - i) * 0.1),
      );
    }
    canvas.drawCircle(rings, 6, Paint()..color = p.accent);

    // Petal sweep: a big bezier leaf from the seed corner.
    final Path leaf = Path()
      ..moveTo(size.width * 0.08, size.height * 0.96)
      ..quadraticBezierTo(
        size.width * 0.1,
        size.height * 0.4,
        size.width * 0.72,
        size.height * 0.14,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.72,
        size.width * 0.34,
        size.height * 0.96,
      )
      ..close();
    canvas.drawPath(leaf, Paint()..color = p.mid.withValues(alpha: 0.30));

    // Constellation seeds.
    Offset? previous;
    for (int i = 0; i < 6; i++) {
      final Offset point = Offset(
        size.width * (0.14 + i * 0.14),
        size.height * random.range(0.62, 0.9),
      );
      if (previous != null) {
        canvas.drawLine(
          previous,
          point,
          Paint()
            ..strokeWidth = 1
            ..color = p.deep.withValues(alpha: 0.3),
        );
      }
      canvas.drawCircle(point, 3, Paint()..color = p.accent);
      previous = point;
    }
  }

  void _paintArchitecture(
    Canvas canvas,
    Size size,
    _Palette p,
    _SeededRandom random,
  ) {
    // Sun.
    final Offset sun = Offset(size.width * 0.78, size.height * 0.18);
    canvas.drawCircle(
      sun,
      size.width * 0.17,
      Paint()..color = p.glow.withValues(alpha: 0.5),
    );
    canvas.drawCircle(sun, size.width * 0.09, Paint()..color = p.accent);

    // Receding arches (petal-topped doorways).
    for (int i = 0; i < 4; i++) {
      final double inset = size.width * (0.06 + i * 0.105);
      final double top = size.height * (0.16 + i * 0.075);
      final double bottom = size.height * 0.92;
      final Rect archRect = Rect.fromLTRB(
        inset,
        top,
        size.width - inset,
        bottom,
      );
      final RRect arch = RRect.fromRectAndCorners(
        archRect,
        topLeft: Radius.circular(archRect.width / 2),
        topRight: Radius.circular(archRect.width / 2),
      );
      final Color color = Color.lerp(p.mid, p.deep, i / 3)!;
      if (i == 3) {
        canvas.drawRRect(arch, Paint()..color = color);
        // Door glow + seed knob.
        canvas.drawRRect(
          arch.deflate(size.width * 0.035),
          Paint()..color = p.glow.withValues(alpha: 0.9),
        );
        canvas.drawCircle(
          Offset(size.width / 2, bottom - size.height * 0.16),
          4,
          Paint()..color = p.accent,
        );
      } else {
        canvas.drawRRect(
          arch,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = size.width * 0.045
            ..color = color.withValues(alpha: 0.75),
        );
      }
    }

    // Steps.
    for (int i = 0; i < 3; i++) {
      final double y = size.height * (0.92 + i * 0.028);
      canvas.drawRect(
        Rect.fromLTRB(
          size.width * (0.16 - i * 0.05),
          y,
          size.width * (0.84 + i * 0.05),
          y + size.height * 0.02,
        ),
        Paint()..color = p.deep.withValues(alpha: 0.55 - i * 0.14),
      );
    }
  }

  @override
  bool shouldRepaint(_PinScenePainter oldDelegate) =>
      oldDelegate.scene != scene || oldDelegate.seed != seed;
}

// ---------------------------------------------------------------------------
// Pin card
// ---------------------------------------------------------------------------

/// بطاقة اكتشاف: فن إجرائي بزوايا بتلة، شارات مدة وكتم، زر حفظ
/// يتفتح كبذرة، وقائمة المزيد، وعنوان تحت الفن.
///
/// ```dart
/// SukoonPinCard(pin: pin, saved: isSaved, onSaveChanged: (v) => ...)
/// ```
///
/// [saved] is controlled when provided; otherwise the card keeps its
/// own state and still reports through [onSaveChanged].
class SukoonPinCard extends StatefulWidget {
  const SukoonPinCard({
    super.key,
    required this.pin,
    this.saved,
    this.onSaveChanged,
    this.onTap,
    this.onMore,
  });

  final SukoonPinData pin;
  final bool? saved;
  final ValueChanged<bool>? onSaveChanged;
  final VoidCallback? onTap;
  final VoidCallback? onMore;

  @override
  State<SukoonPinCard> createState() => _SukoonPinCardState();
}

class _SukoonPinCardState extends State<SukoonPinCard> {
  bool _saved = false;

  bool get _isSaved => widget.saved ?? _saved;

  void _toggleSave() {
    final bool next = !_isSaved;
    HapticFeedback.selectionClick();
    if (widget.saved == null) {
      setState(() => _saved = next);
    }
    widget.onSaveChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonPinData pin = widget.pin;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      container: true,
      label: 'بطاقة اكتشاف: ${pin.title}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SukoonPressable(
            onTap: widget.onTap,
            pressedScale: 0.98,
            child: ClipRRect(
              borderRadius: SukoonRadius.petal.resolve(
                Directionality.of(context),
              ),
              child: AspectRatio(
                aspectRatio: pin.aspectRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    CustomPaint(
                      painter: _PinScenePainter(
                        scene: pin.scene,
                        seed: pin.seed,
                      ),
                    ),
                    // More menu — top end.
                    PositionedDirectional(
                      top: 8,
                      end: 8,
                      child: _GlassCircleButton(
                        icon: Icons.more_horiz_rounded,
                        semanticLabel: 'خيارات إضافية لبطاقة ${pin.title}',
                        onTap: widget.onMore ?? () {},
                      ),
                    ),
                    // Duration + mute badges — bottom start.
                    PositionedDirectional(
                      bottom: 10,
                      start: 10,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (pin.durationLabel != null)
                            _GlassBadge(
                              icon: Icons.play_arrow_rounded,
                              label: pin.durationLabel!,
                            ),
                          if (pin.durationLabel != null && pin.muted)
                            const SizedBox(width: 6),
                          if (pin.muted)
                            const _GlassBadge(
                              icon: Icons.volume_off_rounded,
                              label: 'صامت',
                              iconOnly: true,
                            ),
                        ],
                      ),
                    ),
                    // Save pill — bottom end, blooms when saved.
                    PositionedDirectional(
                      bottom: 10,
                      end: 10,
                      child: Semantics(
                        button: true,
                        selected: _isSaved,
                        label: _isSaved
                            ? 'محفوظة — اضغط لإلغاء الحفظ'
                            : 'حفظ البطاقة',
                        child: GestureDetector(
                          onTap: _toggleSave,
                          child: AnimatedScale(
                            scale: _isSaved ? 1.06 : 1,
                            duration: reduceMotion
                                ? Duration.zero
                                : SukoonMotion.bloom,
                            curve: SukoonMotion.bloomCurve,
                            child: AnimatedContainer(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : SukoonMotion.quick,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: _isSaved
                                    ? scheme.primary
                                    : Colors.black.withValues(alpha: 0.42),
                                borderRadius: BorderRadius.circular(
                                  SukoonRadius.pill,
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    _isSaved
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    _isSaved ? 'محفوظة' : 'حفظ',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(color: Colors.white),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, end: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  pin.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurface,
                    height: 1.4,
                  ),
                ),
                if (pin.subtitle != null || pin.board != null) ...<Widget>[
                  const SizedBox(height: 3),
                  Row(
                    children: <Widget>[
                      SukoonSeedDot(size: 6, color: scheme.tertiary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          pin.subtitle ?? pin.board!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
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
    );
  }
}

class _GlassBadge extends StatelessWidget {
  const _GlassBadge({
    required this.icon,
    required this.label,
    this.iconOnly = false,
  });

  final IconData icon;
  final String label;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Semantics(
      label: iconOnly ? label : 'المدة $label',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: iconOnly ? 7 : 9,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.42),
              borderRadius: BorderRadius.circular(SukoonRadius.pill),
              border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 14, color: Colors.white),
                if (!iconOnly) ...<Widget>[
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassCircleButton extends StatelessWidget {
  const _GlassCircleButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: ClipOval(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.38),
                border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
              ),
              child: Icon(icon, size: 19, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Masonry grid
// ---------------------------------------------------------------------------

/// شبكة اكتشاف متداخلة (masonry): عمودان بارتفاعات متفاوتة، توزَّع
/// البطاقات على العمود الأقصر فلا توجد فجوات قبيحة أبدًا.
///
/// ```dart
/// SukoonMasonryGrid(pins: SukoonDiscoverySamples.pins, onPinTap: (pin) {})
/// ```
///
/// Set [shrinkWrap] to embed inside an outer scroll view; otherwise the
/// grid scrolls itself. Entrance uses Seed Bloom stagger and respects
/// reduced-motion (via [SukoonBloomIn]).
class SukoonMasonryGrid extends StatelessWidget {
  const SukoonMasonryGrid({
    super.key,
    required this.pins,
    this.crossAxisCount = 2,
    this.spacing = SukoonSpacing.sm,
    this.padding = const EdgeInsets.all(SukoonSpacing.md),
    this.savedIds,
    this.onPinTap,
    this.onSaveChanged,
    this.onMore,
    this.shrinkWrap = false,
    this.controller,
    this.physics,
  }) : assert(crossAxisCount >= 1, 'crossAxisCount يجب أن يكون 1 على الأقل');

  final List<SukoonPinData> pins;
  final int crossAxisCount;
  final double spacing;
  final EdgeInsets padding;

  /// Controlled saved set; null lets each card manage itself.
  final Set<String>? savedIds;
  final ValueChanged<SukoonPinData>? onPinTap;
  final void Function(SukoonPinData pin, bool saved)? onSaveChanged;
  final ValueChanged<SukoonPinData>? onMore;

  final bool shrinkWrap;
  final ScrollController? controller;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    // Greedy shortest-column distribution by estimated height
    // (art height at unit width + title allowance).
    final List<List<int>> columns = List<List<int>>.generate(
      crossAxisCount,
      (_) => <int>[],
    );
    final List<double> heights = List<double>.filled(crossAxisCount, 0);
    for (int i = 0; i < pins.length; i++) {
      int shortest = 0;
      for (int c = 1; c < crossAxisCount; c++) {
        if (heights[c] < heights[shortest]) shortest = c;
      }
      columns[shortest].add(i);
      heights[shortest] += 1 / pins[i].aspectRatio + 0.34;
    }

    final Widget grid = Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int c = 0; c < crossAxisCount; c++) ...<Widget>[
            if (c > 0) SizedBox(width: spacing),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (int r = 0; r < columns[c].length; r++) ...<Widget>[
                    if (r > 0) SizedBox(height: spacing + 4),
                    SukoonBloomIn(
                      index: columns[c][r],
                      child: SukoonPinCard(
                        pin: pins[columns[c][r]],
                        saved: savedIds?.contains(pins[columns[c][r]].id),
                        onTap: onPinTap == null
                            ? null
                            : () => onPinTap!(pins[columns[c][r]]),
                        onSaveChanged: onSaveChanged == null
                            ? null
                            : (bool saved) =>
                                  onSaveChanged!(pins[columns[c][r]], saved),
                        onMore: onMore == null
                            ? null
                            : () => onMore!(pins[columns[c][r]]),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );

    if (shrinkWrap) return grid;
    return SingleChildScrollView(
      controller: controller,
      physics: physics,
      child: grid,
    );
  }
}

// ---------------------------------------------------------------------------
// Board chips
// ---------------------------------------------------------------------------

/// رقائق اللوحات: صف أفقي قابل للتمرير، المختارة حبّة مريمية بنقطة
/// بذرة ذهبية.
class SukoonBoardChips extends StatelessWidget {
  const SukoonBoardChips({
    super.key,
    required this.boards,
    required this.selectedIndex,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: SukoonSpacing.md),
  });

  final List<String> boards;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: boards.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: SukoonSpacing.xs),
        itemBuilder: (BuildContext context, int index) {
          final bool selected = index == selectedIndex;
          return Semantics(
            button: true,
            selected: selected,
            label: 'لوحة ${boards[index]}',
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(index);
              },
              child: AnimatedContainer(
                duration: reduceMotion ? Duration.zero : SukoonMotion.quick,
                curve: SukoonMotion.travelCurve,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: selected ? scheme.primary : scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  border: Border.all(
                    color: selected ? scheme.primary : scheme.outlineVariant,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (selected) ...<Widget>[
                      SukoonSeedDot(size: 7, color: scheme.tertiary),
                      const SizedBox(width: 7),
                    ],
                    Text(
                      boards[index],
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: selected
                            ? scheme.onPrimary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Floating pill nav
// ---------------------------------------------------------------------------

/// تنقّل حبّة عائمة زجاجية: تطفو فوق المحتوى، العنصر المختار يتمدد
/// حبّة مريمية باسمه، والباقي أيقونات هادئة.
///
/// ```dart
/// SukoonFloatingPillNav(
///   items: SukoonDiscoverySamples.navItems,
///   selectedIndex: index,
///   onSelected: (i) => setState(() => index = i),
/// )
/// ```
///
/// Place it in a [Stack] at the bottom (as [SukoonDiscoveryFeed] does)
/// or use it as a `bottomNavigationBar` — it adds its own safe-area
/// breathing room either way.
class SukoonFloatingPillNav extends StatelessWidget {
  const SukoonFloatingPillNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.alwaysShowLabels = false,
  }) : assert(items.length >= 2, 'التنقّل يحتاج عنصرين على الأقل');

  final List<SukoonPillNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Show every label (needs short labels / fewer items to fit 390dp).
  final bool alwaysShowLabels;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool dark = scheme.brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          SukoonSpacing.md,
          SukoonSpacing.xs,
          SukoonSpacing.md,
          SukoonSpacing.sm,
        ),
        child: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: dark ? 0.72 : 0.82),
                  borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.9),
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: scheme.shadow.withValues(alpha: 0.16),
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (int i = 0; i < items.length; i++)
                      _navItem(context, theme, scheme, i, reduceMotion),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    BuildContext context,
    ThemeData theme,
    ColorScheme scheme,
    int index,
    bool reduceMotion,
  ) {
    final SukoonPillNavItem item = items[index];
    final bool selected = index == selectedIndex;
    final bool showLabel = selected || alwaysShowLabels;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onSelected(index);
        },
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
          curve: SukoonMotion.bloomCurve,
          height: 52,
          padding: EdgeInsets.symmetric(horizontal: showLabel ? 14 : 11),
          decoration: BoxDecoration(
            color: selected ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                selected ? (item.selectedIcon ?? item.icon) : item.icon,
                size: 23,
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
              AnimatedSize(
                duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
                curve: SukoonMotion.bloomCurve,
                child: showLabel
                    ? Padding(
                        padding: const EdgeInsetsDirectional.only(start: 7),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 64),
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: selected
                                  ? scheme.onPrimary
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Full discovery feed
// ---------------------------------------------------------------------------

/// تغذية الاكتشاف الكاملة بسطر واحد: ترويسة بحث + رقائق لوحات +
/// شبكة masonry + تنقّل حبّة عائمة.
///
/// ```dart
/// Scaffold(body: SukoonDiscoveryFeed())
/// ```
///
/// Everything has a calm default (sample pins, Arabic boards, five nav
/// destinations); override only what your app owns. Board filtering,
/// saved state and nav selection are managed internally unless you
/// pass the controlled values.
class SukoonDiscoveryFeed extends StatefulWidget {
  const SukoonDiscoveryFeed({
    super.key,
    this.pins = SukoonDiscoverySamples.pins,
    this.boards = SukoonDiscoverySamples.boards,
    this.title = 'اكتشف',
    this.searchHint = 'ابحث عن أفكار هادئة…',
    this.navItems = SukoonDiscoverySamples.navItems,
    this.selectedNavIndex,
    this.onNavSelected,
    this.onSearchTap,
    this.onPinTap,
    this.onSaveChanged,
    this.onMore,
    this.onNotificationsTap,
  });

  final List<SukoonPinData> pins;

  /// First board is treated as "all" (no filtering).
  final List<String> boards;
  final String title;
  final String searchHint;
  final List<SukoonPillNavItem> navItems;
  final int? selectedNavIndex;
  final ValueChanged<int>? onNavSelected;
  final VoidCallback? onSearchTap;
  final ValueChanged<SukoonPinData>? onPinTap;
  final void Function(SukoonPinData pin, bool saved)? onSaveChanged;
  final ValueChanged<SukoonPinData>? onMore;
  final VoidCallback? onNotificationsTap;

  @override
  State<SukoonDiscoveryFeed> createState() => _SukoonDiscoveryFeedState();
}

class _SukoonDiscoveryFeedState extends State<SukoonDiscoveryFeed> {
  int _boardIndex = 0;
  int _navIndex = 0;
  final Set<String> _savedIds = <String>{};

  List<SukoonPinData> get _visiblePins {
    if (_boardIndex == 0 || _boardIndex >= widget.boards.length) {
      return widget.pins;
    }
    final String board = widget.boards[_boardIndex];
    final List<SukoonPinData> filtered = widget.pins
        .where((SukoonPinData pin) => pin.board == board)
        .toList();
    return filtered.isEmpty ? widget.pins : filtered;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: Stack(
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    SukoonSpacing.md,
                    SukoonSpacing.sm,
                    SukoonSpacing.md,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          SukoonSeedDot(size: 10, color: scheme.tertiary),
                          const SizedBox(width: SukoonSpacing.xs),
                          Expanded(
                            child: Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          _HeaderIconButton(
                            icon: Icons.notifications_none_rounded,
                            semanticLabel: 'الإشعارات',
                            onTap: widget.onNotificationsTap ?? () {},
                          ),
                          const SizedBox(width: SukoonSpacing.xs),
                          _HeaderIconButton(
                            icon: Icons.person_outline_rounded,
                            semanticLabel: 'حسابي',
                            onTap: () {},
                          ),
                        ],
                      ),
                      const SizedBox(height: SukoonSpacing.sm),
                      Semantics(
                        button: true,
                        label: widget.searchHint,
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            widget.onSearchTap?.call();
                          },
                          child: Container(
                            height: 52,
                            padding: const EdgeInsets.symmetric(
                              horizontal: SukoonSpacing.md,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(
                                SukoonRadius.pill,
                              ),
                              border: Border.all(color: scheme.outlineVariant),
                            ),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.search_rounded,
                                  size: 22,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: SukoonSpacing.xs),
                                Expanded(
                                  child: Text(
                                    widget.searchHint,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.tune_rounded,
                                  size: 20,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: SukoonSpacing.sm),
              SukoonBoardChips(
                boards: widget.boards,
                selectedIndex: _boardIndex,
                onSelected: (int index) => setState(() => _boardIndex = index),
              ),
              const SizedBox(height: SukoonSpacing.xs),
              Expanded(
                child: SukoonMasonryGrid(
                  pins: _visiblePins,
                  savedIds: _savedIds,
                  padding: const EdgeInsets.fromLTRB(
                    SukoonSpacing.md,
                    SukoonSpacing.xs,
                    SukoonSpacing.md,
                    112,
                  ),
                  onPinTap: widget.onPinTap,
                  onMore: widget.onMore,
                  onSaveChanged: (SukoonPinData pin, bool saved) {
                    setState(() {
                      if (saved) {
                        _savedIds.add(pin.id);
                      } else {
                        _savedIds.remove(pin.id);
                      }
                    });
                    widget.onSaveChanged?.call(pin, saved);
                  },
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SukoonFloatingPillNav(
              items: widget.navItems,
              selectedIndex: widget.selectedNavIndex ?? _navIndex,
              onSelected: (int index) {
                if (widget.selectedNavIndex == null) {
                  setState(() => _navIndex = index);
                }
                widget.onNavSelected?.call(index);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.surfaceContainerLow,
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Icon(icon, size: 22, color: scheme.onSurface),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Samples
// ---------------------------------------------------------------------------

/// بيانات عيّنة عربية جاهزة للعرض والتجربة.
abstract final class SukoonDiscoverySamples {
  /// Boards; the first means "all".
  static const List<String> boards = <String>[
    'الكل',
    'ساحل',
    'ليل',
    'تجريدي',
    'عمارة',
    'وصفات',
    'سفر',
  ];

  /// Five calm destinations for the floating pill.
  static const List<SukoonPillNavItem> navItems = <SukoonPillNavItem>[
    SukoonPillNavItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'الرئيسية',
    ),
    SukoonPillNavItem(
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore_rounded,
      label: 'اكتشف',
    ),
    SukoonPillNavItem(icon: Icons.add_rounded, label: 'إنشاء'),
    SukoonPillNavItem(
      icon: Icons.chat_bubble_outline_rounded,
      selectedIcon: Icons.chat_bubble_rounded,
      label: 'الرسائل',
    ),
    SukoonPillNavItem(
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: 'حسابي',
    ),
  ];

  /// Twelve sample pins across the four scenes.
  static const List<SukoonPinData> pins = <SukoonPinData>[
    SukoonPinData(
      id: 'pin-coast-1',
      title: 'صباح هادئ على شاطئ رملي',
      subtitle: 'لوحة ساحل · ١٢ فكرة',
      board: 'ساحل',
      scene: SukoonPinScene.coast,
      seed: 11,
      aspectRatio: 0.72,
      durationLabel: '0:42',
      muted: true,
    ),
    SukoonPinData(
      id: 'pin-night-1',
      title: 'أقواس مضيئة تحت قمر هادئ',
      subtitle: 'لوحة ليل',
      board: 'ليل',
      scene: SukoonPinScene.night,
      seed: 23,
      aspectRatio: 0.62,
    ),
    SukoonPinData(
      id: 'pin-abstract-1',
      title: 'بتلات مريمية وبذرة ذهبية',
      subtitle: 'هوية بصرية',
      board: 'تجريدي',
      scene: SukoonPinScene.abstract,
      seed: 5,
      aspectRatio: 1.0,
    ),
    SukoonPinData(
      id: 'pin-arch-1',
      title: 'مدخل بأقواس متراجعة',
      subtitle: 'عمارة هادئة',
      board: 'عمارة',
      scene: SukoonPinScene.architecture,
      seed: 31,
      aspectRatio: 0.68,
    ),
    SukoonPinData(
      id: 'pin-coast-2',
      title: 'أمواج عند الغروب الذهبي',
      subtitle: 'لوحة ساحل',
      board: 'ساحل',
      scene: SukoonPinScene.coast,
      seed: 47,
      aspectRatio: 0.9,
      durationLabel: '1:08',
    ),
    SukoonPinData(
      id: 'pin-abstract-2',
      title: 'حلقات البذرة — دراسة لونية',
      subtitle: 'تجريدي',
      board: 'تجريدي',
      scene: SukoonPinScene.abstract,
      seed: 59,
      aspectRatio: 0.78,
    ),
    SukoonPinData(
      id: 'pin-night-2',
      title: 'تلال ليلية ونجوم بعيدة',
      subtitle: 'لوحة ليل · فيديو',
      board: 'ليل',
      scene: SukoonPinScene.night,
      seed: 67,
      aspectRatio: 0.85,
      durationLabel: '0:27',
      muted: true,
    ),
    SukoonPinData(
      id: 'pin-arch-2',
      title: 'درج حجري وباب مضيء',
      subtitle: 'عمارة',
      board: 'عمارة',
      scene: SukoonPinScene.architecture,
      seed: 71,
      aspectRatio: 1.1,
    ),
    SukoonPinData(
      id: 'pin-coast-3',
      title: 'زبد البحر على رمل دافئ',
      subtitle: 'ساحل',
      board: 'ساحل',
      scene: SukoonPinScene.coast,
      seed: 83,
      aspectRatio: 0.66,
    ),
    SukoonPinData(
      id: 'pin-abstract-3',
      title: 'كوكبة بذور على ورق عاجي',
      subtitle: 'تجريدي',
      board: 'تجريدي',
      scene: SukoonPinScene.abstract,
      seed: 97,
      aspectRatio: 0.74,
    ),
    SukoonPinData(
      id: 'pin-night-3',
      title: 'نوافذ دافئة في قرية نائمة',
      subtitle: 'ليل',
      board: 'ليل',
      scene: SukoonPinScene.night,
      seed: 103,
      aspectRatio: 0.95,
    ),
    SukoonPinData(
      id: 'pin-arch-3',
      title: 'رواق مريمي بظل طويل',
      subtitle: 'عمارة هادئة',
      board: 'عمارة',
      scene: SukoonPinScene.architecture,
      seed: 109,
      aspectRatio: 0.7,
      durationLabel: '0:35',
      muted: true,
    ),
  ];
}
