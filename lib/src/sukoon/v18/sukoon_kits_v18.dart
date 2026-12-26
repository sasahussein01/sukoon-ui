// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v18 — kits v3: travel, food, camera and maps.
///
/// Four full, self-contained screens at the calm frosted-glass bar set
/// by v14–v17: petal corners, a gold seed, black island moments, Arabic
/// RTL first, and *no glow anywhere* (matte fills and hairlines only —
/// no blurred shadows, no neon).
///
/// Honesty notes, by construction:
///  * Every "photo" here is *procedural* — gradients and shapes painted
///    by [SukoonProceduralPhotoV18]. No external or bundled images are
///    loaded, so the kits work offline and in golden tests; an app can
///    swap in real photography behind the same glass.
///  * The audio island ([SukoonAudioIslandMiniV18]) is a *visual*
///    waveform state only. Its levels are simulated (deterministic
///    sine + bar rhythm from the v17 island-audio logic); it does not
///    record, play, or analyse any real audio. Wire a real level
///    source through `SukoonIslandAudio` (v17) when the app has one.
///  * All data is simulated sample content and every action is a
///    callback, so a real backend drops in without touching layout.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart' show Colors, Icons;
import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_identity_v16.dart';
import '../glass/sukoon_glass_refraction.dart';
import '../glass/sukoon_glass_tokens.dart';
import '../v17/sukoon_island_audio_v17.dart';
import '../v17/sukoon_photo_backdrop_v17.dart';

// ---------------------------------------------------------------------------
// Procedural photo-like backdrops (gradients + shapes, no images)
// ---------------------------------------------------------------------------

/// Scenes the procedural painter can draw.
enum SukoonProceduralSceneV18 {
  /// Coast at dusk: layered hills, a matte sun disc, quiet sea bands.
  coast('ساحل هادئ'),

  /// Mountain valley with a winding path and pine silhouettes.
  valley('وادٍ أخضر'),

  /// A plated dish seen from above: plate, food shapes, herb flecks.
  dish('طبق اليوم'),

  /// Old-town rooftops and a minaret-like tower under a calm sky.
  rooftops('أسطح المدينة');

  const SukoonProceduralSceneV18(this.label);

  /// Arabic scene label (also used as the semantics description).
  final String label;
}

/// A photo-*like* backdrop painted procedurally: layered gradients and
/// matte shapes, deterministic per [seed]. No image assets, no glow.
///
/// Use it as a header, a dish thumbnail, or a camera viewfinder scene.
/// [dark] deepens the palette toward olive night.
class SukoonProceduralPhotoV18 extends StatelessWidget {
  const SukoonProceduralPhotoV18({
    super.key,
    this.scene = SukoonProceduralSceneV18.coast,
    this.seed = 18,
    this.dark = false,
    this.height,
    this.radius = 28,
    this.child,
  });

  final SukoonProceduralSceneV18 scene;

  /// Deterministic variation seed (grain, flecks, hill offsets).
  final int seed;
  final bool dark;

  /// Fixed height; null stretches to the parent.
  final double? height;

  /// Petal corner radius.
  final double radius;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final Widget painted = ClipRRect(
      borderRadius: sukoonGlassPetalRadius(radius, Directionality.of(context)),
      child: CustomPaint(
        painter: _ProceduralPhotoPainter(scene: scene, seed: seed, dark: dark),
        child: child ?? const SizedBox.expand(),
      ),
    );
    return Semantics(
      image: true,
      label: 'خلفية مرسومة: ${scene.label}',
      child: height == null
          ? painted
          : SizedBox(height: height, width: double.infinity, child: painted),
    );
  }
}

class _ProceduralPhotoPainter extends CustomPainter {
  _ProceduralPhotoPainter({
    required this.scene,
    required this.seed,
    required this.dark,
  });

  final SukoonProceduralSceneV18 scene;
  final int seed;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    switch (scene) {
      case SukoonProceduralSceneV18.coast:
        _coast(canvas, size);
      case SukoonProceduralSceneV18.valley:
        _valley(canvas, size);
      case SukoonProceduralSceneV18.dish:
        _dish(canvas, size);
      case SukoonProceduralSceneV18.rooftops:
        _rooftops(canvas, size);
    }
    _grain(canvas, size);
  }

  void _sky(Canvas canvas, Size size, List<Color> colors) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(Offset.zero & size),
    );
  }

  void _sun(Canvas canvas, Size size, Offset at, double r) {
    // Matte disc with a flat halo ring — a shape, never a glow.
    canvas.drawCircle(
      at,
      r * 1.55,
      Paint()..color = SukoonGlassColors.goldSoft.withValues(alpha: 0.28),
    );
    canvas.drawCircle(at, r, Paint()..color = SukoonGlassColors.goldSoft);
  }

  Path _hill(Size size, double baseY, double amp, double phase) {
    final Path path = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 8) {
      final double y =
          baseY -
          math.sin(x / size.width * math.pi * 1.6 + phase) * amp -
          math.sin(x / size.width * math.pi * 4.2 + phase * 2) * amp * 0.32;
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    return path;
  }

  void _coast(Canvas canvas, Size size) {
    _sky(
      canvas,
      size,
      dark
          ? const <Color>[
              Color(0xFF1B241E),
              Color(0xFF2C3A2E),
              Color(0xFF46543C),
            ]
          : const <Color>[
              Color(0xFFDCE8D2),
              Color(0xFFF1E7C8),
              Color(0xFFF6EFE0),
            ],
    );
    _sun(
      canvas,
      size,
      Offset(size.width * 0.72, size.height * 0.34),
      size.shortestSide * 0.11,
    );
    // Sea bands.
    final double seaTop = size.height * 0.58;
    canvas.drawRect(
      Rect.fromLTWH(0, seaTop, size.width, size.height - seaTop),
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: dark
                  ? const <Color>[Color(0xFF33504A), Color(0xFF22382F)]
                  : const <Color>[Color(0xFF9DBE9F), Color(0xFF5E7D63)],
            ).createShader(
              Rect.fromLTWH(0, seaTop, size.width, size.height - seaTop),
            ),
    );
    final Paint ripple = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: dark ? 0.16 : 0.34)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final math.Random rng = math.Random(seed);
    for (int i = 0; i < 26; i++) {
      final double y =
          seaTop + 8 + rng.nextDouble() * (size.height - seaTop - 16);
      final double x = rng.nextDouble() * size.width;
      final double len = 14 + rng.nextDouble() * 42;
      canvas.drawLine(Offset(x, y), Offset(x + len, y), ripple);
    }
    // Foreground hills frame the water.
    canvas.drawPath(
      _hill(size, size.height * 0.66, size.height * 0.10, 0.6),
      Paint()
        ..color = (dark ? const Color(0xFF24301F) : SukoonGlassColors.olive)
            .withValues(alpha: 0.55),
    );
    canvas.drawPath(
      _hill(size, size.height * 0.92, size.height * 0.13, 2.4),
      Paint()..color = dark ? const Color(0xFF151D14) : SukoonGlassColors.sage,
    );
    // Two quiet birds: small arcs, no detail needed at this scale.
    final Paint bird = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = sukoonGlassInk(dark).withValues(alpha: 0.55);
    for (final Offset at in <Offset>[
      Offset(size.width * 0.30, size.height * 0.24),
      Offset(size.width * 0.40, size.height * 0.18),
    ]) {
      canvas.drawArc(
        Rect.fromCircle(center: at, radius: 9),
        math.pi * 1.08,
        math.pi * 0.8,
        false,
        bird,
      );
      canvas.drawArc(
        Rect.fromCircle(center: at + const Offset(15, 0), radius: 9),
        math.pi * 1.12,
        math.pi * 0.8,
        false,
        bird,
      );
    }
  }

  void _valley(Canvas canvas, Size size) {
    _sky(
      canvas,
      size,
      dark
          ? const <Color>[
              Color(0xFF18211B),
              Color(0xFF27351F),
              Color(0xFF3A4A2C),
            ]
          : const <Color>[
              Color(0xFFE4EDD8),
              Color(0xFFF3ECD4),
              Color(0xFFE9E4CC),
            ],
    );
    _sun(
      canvas,
      size,
      Offset(size.width * 0.24, size.height * 0.26),
      size.shortestSide * 0.09,
    );
    canvas.drawPath(
      _hill(size, size.height * 0.52, size.height * 0.16, 1.2),
      Paint()
        ..color = (dark ? const Color(0xFF2E4028) : const Color(0xFF9DBE9F))
            .withValues(alpha: 0.8),
    );
    canvas.drawPath(
      _hill(size, size.height * 0.72, size.height * 0.14, 3.1),
      Paint()..color = dark ? const Color(0xFF22301E) : const Color(0xFF6E8B67),
    );
    canvas.drawPath(
      _hill(size, size.height * 0.98, size.height * 0.12, 5.0),
      Paint()..color = dark ? const Color(0xFF141E12) : SukoonGlassColors.sage,
    );
    // Winding path down the valley floor.
    final Path path = Path()
      ..moveTo(size.width * 0.46, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.62,
        size.height * 0.76,
        size.width * 0.50,
        size.height * 0.88,
      )
      ..quadraticBezierTo(
        size.width * 0.42,
        size.height * 0.95,
        size.width * 0.52,
        size.height,
      );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.035
        ..strokeCap = StrokeCap.round
        ..color = SukoonGlassColors.goldSoft.withValues(
          alpha: dark ? 0.5 : 0.75,
        ),
    );
    // Pine silhouettes.
    final math.Random rng = math.Random(seed + 3);
    final Paint pine = Paint()
      ..color = dark ? const Color(0xFF0F170E) : const Color(0xFF2E4634);
    for (int i = 0; i < 14; i++) {
      final double x = rng.nextDouble() * size.width;
      final double y = size.height * (0.66 + rng.nextDouble() * 0.3);
      final double h = 16 + rng.nextDouble() * 26;
      final Path tree = Path()
        ..moveTo(x, y - h)
        ..lineTo(x - h * 0.32, y)
        ..lineTo(x + h * 0.32, y)
        ..close();
      canvas.drawPath(tree, pine);
    }
  }

  void _dish(Canvas canvas, Size size) {
    _sky(
      canvas,
      size,
      dark
          ? const <Color>[Color(0xFF222A1F), Color(0xFF1A2018)]
          : const <Color>[Color(0xFFF0EAD6), Color(0xFFE3DCC2)],
    );
    final Offset centre = size.center(Offset.zero);
    final double r = size.shortestSide * 0.42;
    // Table cloth ring + plate.
    canvas.drawCircle(
      centre,
      r * 1.18,
      Paint()..color = SukoonGlassColors.olive.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      centre,
      r,
      Paint()..color = dark ? const Color(0xFF2C332A) : const Color(0xFFFBF8EE),
    );
    canvas.drawCircle(
      centre,
      r * 0.78,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = SukoonGlassColors.gold.withValues(alpha: 0.55),
    );
    // Food shapes: calm mounds in the sage/gold family.
    final math.Random rng = math.Random(seed + 7);
    const List<Color> foods = <Color>[
      Color(0xFFC9A86A),
      Color(0xFF8FA876),
      Color(0xFFB97E56),
      Color(0xFFD8BE8A),
      Color(0xFF6E8B67),
    ];
    for (int i = 0; i < 9; i++) {
      final double angle = rng.nextDouble() * math.pi * 2;
      final double dist = rng.nextDouble() * r * 0.48;
      final Offset at =
          centre + Offset(math.cos(angle) * dist, math.sin(angle) * dist);
      canvas.drawCircle(
        at,
        r * (0.16 + rng.nextDouble() * 0.14),
        Paint()..color = foods[i % foods.length],
      );
    }
    // Herb flecks + a gold seed at the centre.
    final Paint herb = Paint()..color = SukoonGlassColors.sage;
    for (int i = 0; i < 34; i++) {
      final double angle = rng.nextDouble() * math.pi * 2;
      final double dist = rng.nextDouble() * r * 0.66;
      canvas.drawCircle(
        centre + Offset(math.cos(angle) * dist, math.sin(angle) * dist),
        2.2,
        herb,
      );
    }
    canvas.drawCircle(centre, 5, Paint()..color = SukoonGlassColors.gold);
  }

  void _rooftops(Canvas canvas, Size size) {
    _sky(
      canvas,
      size,
      dark
          ? const <Color>[
              Color(0xFF1A2230),
              Color(0xFF2A3348),
              Color(0xFF4A4A3A),
            ]
          : const <Color>[
              Color(0xFFDCE6DC),
              Color(0xFFF2E3C2),
              Color(0xFFF6E8CE),
            ],
    );
    _sun(
      canvas,
      size,
      Offset(size.width * 0.80, size.height * 0.30),
      size.shortestSide * 0.10,
    );
    final math.Random rng = math.Random(seed + 11);
    // Back row, then front row of flat rooftops with lit windows.
    for (final (double base, Color fill, double alpha)
        in <(double, Color, double)>[
          (
            0.72,
            dark ? const Color(0xFF2C3444) : const Color(0xFFB9C4AC),
            0.85,
          ),
          (1.0, dark ? const Color(0xFF171D26) : SukoonGlassColors.sage, 1.0),
        ]) {
      double x = -10;
      while (x < size.width) {
        final double w = 46 + rng.nextDouble() * 64;
        final double top =
            size.height * base - (30 + rng.nextDouble() * size.height * 0.22);
        canvas.drawRect(
          Rect.fromLTRB(x, top, x + w, size.height),
          Paint()..color = fill.withValues(alpha: alpha),
        );
        // Dome on some roofs.
        if (rng.nextDouble() > 0.55) {
          canvas.drawArc(
            Rect.fromCenter(
              center: Offset(x + w / 2, top),
              width: w * 0.62,
              height: w * 0.62,
            ),
            math.pi,
            math.pi,
            true,
            Paint()..color = fill.withValues(alpha: alpha),
          );
        }
        final Paint window = Paint()
          ..color = SukoonGlassColors.goldSoft.withValues(
            alpha: dark ? 0.9 : 0.55,
          );
        for (int i = 0; i < 4; i++) {
          if (rng.nextDouble() > 0.45) {
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(
                  x + 8 + rng.nextDouble() * (w - 20),
                  top + 12 + rng.nextDouble() * 44,
                  7,
                  10,
                ),
                const Radius.circular(3),
              ),
              window,
            );
          }
        }
        x += w + 4;
      }
    }
    // Slender tower with a gold seed finial.
    final double tx = size.width * 0.18;
    canvas.drawRect(
      Rect.fromLTWH(tx, size.height * 0.34, 16, size.height * 0.66),
      Paint()..color = dark ? const Color(0xFF12181F) : const Color(0xFF33503C),
    );
    canvas.drawCircle(
      Offset(tx + 8, size.height * 0.30),
      5,
      Paint()..color = SukoonGlassColors.gold,
    );
  }

  void _grain(Canvas canvas, Size size) {
    // Deterministic matte grain so flat shapes read as a photograph
    // wash rather than clip-art. Dots only — never a blur or glow.
    final math.Random rng = math.Random(seed * 31 + 5);
    final Paint dot = Paint();
    for (int i = 0; i < 220; i++) {
      dot.color = (rng.nextBool() ? Colors.white : Colors.black).withValues(
        alpha: 0.035,
      );
      canvas.drawCircle(
        Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
        1.1,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(_ProceduralPhotoPainter old) =>
      old.scene != scene || old.seed != seed || old.dark != dark;
}

// ---------------------------------------------------------------------------
// Audio island mini (visual waveform state — simulated levels, honestly)
// ---------------------------------------------------------------------------

/// A compact black-island audio toggle with a live-looking waveform.
///
/// **Visual state only:** the bars are driven by a deterministic
/// simulated level (sine swell through the v17 bar-rhythm function);
/// nothing is recorded, played, or analysed. [onChanged] lets the app
/// start/stop its real player or recorder in step with the toggle.
class SukoonAudioIslandMiniV18 extends StatefulWidget {
  const SukoonAudioIslandMiniV18({
    super.key,
    required this.title,
    this.subtitle,
    this.initiallyPlaying = false,
    this.onChanged,
    this.accent = SukoonGlassColors.goldSoft,
  });

  final String title;
  final String? subtitle;
  final bool initiallyPlaying;
  final ValueChanged<bool>? onChanged;
  final Color accent;

  @override
  State<SukoonAudioIslandMiniV18> createState() =>
      _SukoonAudioIslandMiniV18State();
}

class _SukoonAudioIslandMiniV18State extends State<SukoonAudioIslandMiniV18>
    with SingleTickerProviderStateMixin {
  late bool _playing = widget.initiallyPlaying;
  late final AnimationController _phase = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void dispose() {
    _phase.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _playing = !_playing);
    widget.onChanged?.call(_playing);
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (_playing && !reduceMotion && !_phase.isAnimating) {
      _phase.repeat();
    } else if ((!_playing || reduceMotion) && _phase.isAnimating) {
      _phase.stop();
    }
    return Semantics(
      button: true,
      toggled: _playing,
      label: '${widget.title} — ${_playing ? 'إيقاف' : 'تشغيل'}',
      child: GestureDetector(
        onTap: _toggle,
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsetsDirectional.fromSTEB(12, 9, 16, 9),
          decoration: BoxDecoration(
            color: SukoonGlassColors.island,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: widget.accent.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  size: 18,
                  color: widget.accent,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SukoonGlassColors.inkDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    if (widget.subtitle != null)
                      Text(
                        widget.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: SukoonGlassColors.inkDark.withValues(
                            alpha: 0.6,
                          ),
                          fontSize: 11.5,
                          height: 1.3,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AnimatedBuilder(
                animation: _phase,
                builder: (BuildContext context, Widget? _) {
                  // Simulated level: a slow swell, labelled as such in
                  // the class docs. Resting bars stay visible paused.
                  final double level = _playing
                      ? 0.45 + 0.4 * math.sin(_phase.value * math.pi * 2)
                      : 0.08;
                  final List<double> bars = sukoonIslandBarHeights(
                    level: level,
                    phase: reduceMotion ? 0.25 : _phase.value,
                  );
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (final double h in bars)
                        Container(
                          width: 3.2,
                          height: 5 + h * 15,
                          margin: const EdgeInsetsDirectional.only(start: 3),
                          decoration: BoxDecoration(
                            color: _playing
                                ? widget.accent
                                : widget.accent.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared kit chrome (same language as the v17 flagship kits)
// ---------------------------------------------------------------------------

Widget _glassCard({
  required bool dark,
  required Widget child,
  EdgeInsetsGeometry padding = const EdgeInsets.all(18),
  VoidCallback? onTap,
}) {
  return SukoonGlassRefraction(
    petal: true,
    seedDot: true,
    depthLevel: 2,
    tokens: SukoonGlassTokens(dark: dark),
    padding: padding,
    onTap: onTap,
    child: child,
  );
}

Widget _eyebrow(String text) => Row(
  children: <Widget>[
    const SukoonGlassSeed(size: 7),
    const SizedBox(width: 8),
    Flexible(
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.4,
          color: SukoonGlassColors.sage,
        ),
      ),
    ),
  ],
);

TextStyle _title(bool dark, [double size = 27]) => TextStyle(
  fontSize: size,
  fontWeight: FontWeight.w800,
  color: sukoonGlassInk(dark),
  height: 1.3,
);

TextStyle _sub(bool dark, [double size = 14.5]) => TextStyle(
  fontSize: size,
  fontWeight: FontWeight.w500,
  color: sukoonGlassMutedInk(dark),
  height: 1.45,
);

/// Black island pill: icon, one calm line, gold seed.
class _IslandPill extends StatelessWidget {
  const _IslandPill({required this.icon, required this.text, this.trailing});

  final IconData icon;
  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: SukoonGlassColors.island,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 17, color: SukoonGlassColors.goldSoft),
          const SizedBox(width: 9),
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              softWrap: true,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: SukoonGlassColors.inkDark,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 10),
            Text(
              trailing!,
              style: const TextStyle(
                color: SukoonGlassColors.goldSoft,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
          const SizedBox(width: 10),
          const SukoonGlassSeed(size: 6),
        ],
      ),
    );
  }
}

Widget _chip({
  required String label,
  required bool selected,
  required bool dark,
  required VoidCallback onTap,
  IconData? icon,
}) {
  return Semantics(
    button: true,
    selected: selected,
    label: label,
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? SukoonGlassColors.sage
              : sukoonGlassInk(dark).withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(
                icon,
                size: 16,
                color: selected
                    ? const Color(0xFFF7F5EC)
                    : sukoonGlassMutedInk(dark),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected
                    ? const Color(0xFFF7F5EC)
                    : sukoonGlassInk(dark),
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Travel kit v3
// ---------------------------------------------------------------------------

/// Travel kit v3: procedural photo-backdrop header over a calm wash
/// extracted from sample photo colours (v17 pipeline), a flight island
/// chip, a day-by-day itinerary timeline, glass stay/place cards, and
/// an audio-guide island toggle (visual waveform; see
/// [SukoonAudioIslandMiniV18]).
class SukoonTravelKitV18 extends StatefulWidget {
  const SukoonTravelKitV18({
    super.key,
    this.destination = 'الإسكندرية',
    this.onAction,
    this.onAudioGuideChanged,
  });

  final String destination;

  /// Receives taps such as `stay`, `place:المكتبة`, `day:٢`.
  final ValueChanged<String>? onAction;
  final ValueChanged<bool>? onAudioGuideChanged;

  @override
  State<SukoonTravelKitV18> createState() => _SukoonTravelKitV18State();
}

class _SukoonTravelKitV18State extends State<SukoonTravelKitV18> {
  int _day = 0;
  final Set<String> _saved = <String>{};

  static const List<List<(String, String, String, IconData)>>
  _days = <List<(String, String, String, IconData)>>[
    <(String, String, String, IconData)>[
      (
        '٠٩:٠٠',
        'الوصول ومحطة الرمل',
        'قهوة على الكورنيش أولاً',
        Icons.train_rounded,
      ),
      (
        '١١:٣٠',
        'مكتبة الإسكندرية',
        'جولة هادئة ساعتين',
        Icons.menu_book_rounded,
      ),
      ('١٦:٠٠', 'قلعة قايتباي', 'غروب من فوق الأسوار', Icons.castle_rounded),
      (
        '٢٠:٠٠',
        'عشاء سمك في بحري',
        'حجز مؤكد لشخصين',
        Icons.restaurant_rounded,
      ),
    ],
    <(String, String, String, IconData)>[
      (
        '٠٨:٣٠',
        'فطار في الأنفوشي',
        'فول وفلافل على البحر',
        Icons.free_breakfast_rounded,
      ),
      ('١٠:٠٠', 'المنتزه والحدائق', 'مشي طويل تحت الصنوبر', Icons.park_rounded),
      ('١٥:٠٠', 'متحف المجوهرات', 'قصر فاطمة حيدر', Icons.diamond_rounded),
      (
        '١٩:٠٠',
        'كورنيش ستانلي',
        'صور الغروب من الكوبري',
        Icons.photo_camera_rounded,
      ),
    ],
    <(String, String, String, IconData)>[
      ('٠٩:٠٠', 'سوق العطارين', 'توابل وهدايا للأهل', Icons.storefront_rounded),
      (
        '١٢:٠٠',
        'المسرح الروماني',
        'آخر محطة قبل الرجوع',
        Icons.theater_comedy_rounded,
      ),
      ('١٥:٤٠', 'قطار العودة', 'وصول القاهرة ١٨:٣٠', Icons.train_rounded),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    const bool dark = false;
    return SukoonPhotoBackdrop(
      // Calm wash from sampled "photo" colours — the v17 extractor
      // desaturates and lifts them; no real photo is bundled.
      wash: SukoonCalmWashExtractor.fromSamples(const <Color>[
        Color(0xFF7FA8A0),
        Color(0xFFD8BE8A),
        Color(0xFF5E7D63),
        Color(0xFFF1E7C8),
      ]),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 48),
          children: <Widget>[
            const Center(
              child: _IslandPill(
                icon: Icons.flight_takeoff_rounded,
                text: 'رحلة MS ٧٤٢ • القاهرة ← الإسكندرية',
                trailing: 'بوابة ٤',
              ),
            ),
            const SizedBox(height: 22),
            // Photo-backdrop header: procedural coast + glass caption.
            SukoonProceduralPhotoV18(
              scene: SukoonProceduralSceneV18.coast,
              height: 218,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Spacer(),
                    _glassCard(
                      dark: dark,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  'رحلتك إلى ${widget.destination}',
                                  style: _title(dark, 20),
                                ),
                                Text(
                                  '٣ أيام • ١٢ محطة • طقس مشمس ٢٤°',
                                  style: _sub(dark, 13),
                                ),
                              ],
                            ),
                          ),
                          const SukoonGlassSeed(size: 9),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SukoonAudioIslandMiniV18(
                title: 'الدليل الصوتي',
                subtitle: 'حكايات الكورنيش • ١٢ دقيقة',
                onChanged: widget.onAudioGuideChanged,
              ),
            ),
            const SizedBox(height: 24),
            _eyebrow('برنامج الرحلة'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (int i = 0; i < _days.length; i++)
                  _chip(
                    label: 'اليوم ${<String>['الأول', 'الثاني', 'الثالث'][i]}',
                    selected: _day == i,
                    dark: dark,
                    onTap: () {
                      setState(() => _day = i);
                      widget.onAction?.call('day:${i + 1}');
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _glassCard(
              dark: dark,
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < _days[_day].length; i++)
                    _timelineRow(
                      _days[_day][i],
                      last: i == _days[_day].length - 1,
                      dark: dark,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: _glassCard(
                    dark: dark,
                    onTap: () => widget.onAction?.call('stay'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(
                          Icons.hotel_rounded,
                          size: 24,
                          color: SukoonGlassColors.sage,
                        ),
                        const SizedBox(height: 10),
                        Text('فندق البحر الهادئ', style: _title(dark, 16)),
                        Text(
                          'غرفة مطلة على البحر • تسجيل ١٤:٠٠',
                          style: _sub(dark, 13),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _glassCard(
                    dark: dark,
                    onTap: () => widget.onAction?.call('weather'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(
                          Icons.wb_sunny_rounded,
                          size: 24,
                          color: SukoonGlassColors.gold,
                        ),
                        const SizedBox(height: 10),
                        Text('٢٤° مشمس', style: _title(dark, 16)),
                        Text(
                          'نسيم بحري خفيف طوال اليوم',
                          style: _sub(dark, 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _eyebrow('أماكن محفوظة'),
            const SizedBox(height: 10),
            for (final (
                  String name,
                  String meta,
                  SukoonProceduralSceneV18 scene,
                )
                in <(String, String, SukoonProceduralSceneV18)>[
                  (
                    'مكتبة الإسكندرية',
                    '٤٫٩ • على بعد ١٫٢ كم',
                    SukoonProceduralSceneV18.rooftops,
                  ),
                  (
                    'حدائق المنتزه',
                    '٤٫٨ • على بعد ٨ كم',
                    SukoonProceduralSceneV18.valley,
                  ),
                ]) ...<Widget>[
              _glassCard(
                dark: dark,
                padding: const EdgeInsets.all(12),
                onTap: () => widget.onAction?.call('place:$name'),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: SukoonProceduralPhotoV18(
                        scene: scene,
                        seed: name.length,
                        radius: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(name, style: _title(dark, 15.5)),
                          Text(meta, style: _sub(dark, 13)),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() {
                        if (!_saved.remove(name)) _saved.add(name);
                      }),
                      child: Icon(
                        _saved.contains(name)
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 22,
                        color: _saved.contains(name)
                            ? SukoonGlassColors.gold
                            : sukoonGlassMutedInk(dark),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

  Widget _timelineRow(
    (String, String, String, IconData) stop, {
    required bool last,
    required bool dark,
  }) {
    final (String time, String title, String meta, IconData icon) = stop;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 52,
            child: Text(
              time,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: SukoonGlassColors.sage,
                height: 1.3,
              ),
            ),
          ),
          Column(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: SukoonGlassColors.sage.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: SukoonGlassColors.sage),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: SukoonGlassColors.gold.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 2 : 18, top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: _title(dark, 15.5)),
                  Text(meta, style: _sub(dark, 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Food kit v3
// ---------------------------------------------------------------------------

/// Food kit v3: dish cards with procedural plate art, quantity
/// steppers, an order-progress live-activity strip (black island
/// language), a floating glass cart dock, and a cooking-timer audio
/// island toggle (visual waveform only).
class SukoonFoodKitV18 extends StatefulWidget {
  const SukoonFoodKitV18({
    super.key,
    this.onCheckout,
    this.onAction,
    this.onTimerChanged,
  });

  /// Called with the cart total (EGP) when the dock is tapped.
  final ValueChanged<int>? onCheckout;
  final ValueChanged<String>? onAction;
  final ValueChanged<bool>? onTimerChanged;

  @override
  State<SukoonFoodKitV18> createState() => _SukoonFoodKitV18State();
}

class _SukoonFoodKitV18State extends State<SukoonFoodKitV18> {
  static const List<(String, String, int, int)> _dishes =
      <(String, String, int, int)>[
        ('كشري سكون الذهبي', 'عدس وبصل مقرمش وصلصة هادئة', 85, 21),
        ('ملوخية بالأرانب', 'على الطريقة البيتية • أرز بالشعيرية', 190, 34),
        ('سمك مشوي بالليمون', 'قاروص طازج وخضار الموسم', 260, 47),
        ('أم علي بالمكسرات', 'قشطة بلدي وفستق حلبي', 95, 58),
      ];

  static const List<String> _steps = <String>[
    'استلمنا الطلب',
    'بيتجهّز في المطبخ',
    'خرج للتوصيل',
    'وصل بالهنا',
  ];

  final Map<String, int> _cart = <String, int>{'كشري سكون الذهبي': 1};
  int _step = 1;

  int get _total => _dishes.fold(
    0,
    (int sum, (String, String, int, int) d) => sum + d.$3 * (_cart[d.$1] ?? 0),
  );

  int get _count => _cart.values.fold(0, (int a, int b) => a + b);

  @override
  Widget build(BuildContext context) {
    const bool dark = false;
    return SukoonCalmBackdropV16(
      preset: SukoonCalmBackdropPresetV16.ivory,
      animate: false,
      child: SafeArea(
        child: Stack(
          children: <Widget>[
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 130),
              children: <Widget>[
                _liveActivityStrip(),
                const SizedBox(height: 24),
                _eyebrow('مطبخ سكون'),
                const SizedBox(height: 8),
                Text('أكل بيتي، بهدوء', style: _title(dark)),
                Text(
                  'أطباق اليوم من مطبخ الحتة — توصيل في ٣٠ دقيقة',
                  style: _sub(dark),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SukoonAudioIslandMiniV18(
                    title: 'مؤقّت الطهي',
                    subtitle: 'الملوخية على النار • باقي ٨ دقائق',
                    onChanged: widget.onTimerChanged,
                  ),
                ),
                const SizedBox(height: 20),
                for (final (String name, String meta, int price, int seed)
                    in _dishes) ...<Widget>[
                  _dishCard(name, meta, price, seed, dark),
                  const SizedBox(height: 12),
                ],
              ],
            ),
            PositionedDirectional(
              start: 20,
              end: 20,
              bottom: 18,
              child: _cartDock(dark),
            ),
          ],
        ),
      ),
    );
  }

  /// Live-activity strip: the black island, stretched calmly.
  Widget _liveActivityStrip() {
    return GestureDetector(
      onTap: () {
        setState(() => _step = (_step + 1) % _steps.length);
        widget.onAction?.call('order-step:$_step');
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        decoration: BoxDecoration(
          color: SukoonGlassColors.island,
          borderRadius: sukoonGlassPetalRadius(26, Directionality.of(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(
                  Icons.delivery_dining_rounded,
                  size: 20,
                  color: SukoonGlassColors.goldSoft,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'طلبك رقم ٤٢ • ${_steps[_step]}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SukoonGlassColors.inkDark,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                ),
                const Text(
                  '١٢ د',
                  style: TextStyle(
                    color: SukoonGlassColors.goldSoft,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
                const SukoonGlassSeed(size: 6),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                for (int i = 0; i < _steps.length; i++) ...<Widget>[
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      height: 5,
                      decoration: BoxDecoration(
                        color: i <= _step
                            ? SukoonGlassColors.goldSoft
                            : const Color(0xFFFFFFFF).withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  if (i < _steps.length - 1) const SizedBox(width: 6),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'اضغط لتقديم حالة الطلب (محاكاة)',
              style: TextStyle(
                color: SukoonGlassColors.inkDark.withValues(alpha: 0.55),
                fontSize: 11.5,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dishCard(String name, String meta, int price, int seed, bool dark) {
    final int qty = _cart[name] ?? 0;
    return _glassCard(
      dark: dark,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 84,
            height: 84,
            child: SukoonProceduralPhotoV18(
              scene: SukoonProceduralSceneV18.dish,
              seed: seed,
              radius: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name, style: _title(dark, 16)),
                Text(meta, style: _sub(dark, 13)),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Text(
                      '$price ج.م',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: SukoonGlassColors.sage,
                      ),
                    ),
                    const Spacer(),
                    _stepper(name, qty, dark),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepper(String name, int qty, bool dark) {
    Widget btn(IconData icon, VoidCallback? onTap) => GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: onTap == null
              ? sukoonGlassInk(dark).withValues(alpha: 0.05)
              : SukoonGlassColors.sage,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 17,
          color: onTap == null
              ? sukoonGlassMutedInk(dark)
              : const Color(0xFFF7F5EC),
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        btn(
          Icons.remove_rounded,
          qty == 0
              ? null
              : () => setState(() {
                  if (qty <= 1) {
                    _cart.remove(name);
                  } else {
                    _cart[name] = qty - 1;
                  }
                }),
        ),
        SizedBox(
          width: 30,
          child: Text(
            '$qty',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: sukoonGlassInk(dark),
            ),
          ),
        ),
        btn(Icons.add_rounded, () => setState(() => _cart[name] = qty + 1)),
      ],
    );
  }

  Widget _cartDock(bool dark) {
    return _glassCard(
      dark: dark,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      onTap: _count == 0 ? null : () => widget.onCheckout?.call(_total),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: SukoonGlassColors.sage,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_basket_rounded,
              size: 21,
              color: Color(0xFFF7F5EC),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  _count == 0 ? 'السلة فاضية' : 'سلة فيها $_count صنف',
                  style: _title(dark, 15.5),
                ),
                Text('التوصيل مجاني فوق ٢٠٠ ج.م', style: _sub(dark, 12.5)),
              ],
            ),
          ),
          Text(
            '$_total ج.م',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: SukoonGlassColors.sage,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.arrow_back_rounded,
            size: 19,
            color: SukoonGlassColors.gold,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Camera kit v3
// ---------------------------------------------------------------------------

/// Camera kit v3: a procedural viewfinder scene with focus brackets
/// and a rule-of-thirds grid, shooting modes, a calm shutter that
/// appends to the film strip, an island recording state, and a
/// voice-note audio island toggle (visual waveform only).
///
/// This is camera *chrome*, not a camera: no sensor is accessed. An
/// app places its real preview under the same glass controls.
class SukoonCameraKitV18 extends StatefulWidget {
  const SukoonCameraKitV18({
    super.key,
    this.onCapture,
    this.onRecordingChanged,
    this.onVoiceNoteChanged,
  });

  /// Called with the running capture count after each shutter press.
  final ValueChanged<int>? onCapture;
  final ValueChanged<bool>? onRecordingChanged;
  final ValueChanged<bool>? onVoiceNoteChanged;

  @override
  State<SukoonCameraKitV18> createState() => _SukoonCameraKitV18State();
}

class _SukoonCameraKitV18State extends State<SukoonCameraKitV18> {
  static const List<String> _modes = <String>[
    'بورتريه',
    'صورة',
    'فيديو',
    'بانوراما',
  ];
  int _mode = 1;
  bool _recording = false;
  int _captures = 0;
  int _sceneSeed = 18;

  bool get _isVideo => _modes[_mode] == 'فيديو';

  void _shutter() {
    if (_isVideo) {
      setState(() => _recording = !_recording);
      widget.onRecordingChanged?.call(_recording);
    } else {
      setState(() {
        _captures++;
        _sceneSeed += 7;
      });
      widget.onCapture?.call(_captures);
    }
  }

  @override
  Widget build(BuildContext context) {
    const bool dark = true;
    return SukoonCalmBackdropV16(
      preset: SukoonCalmBackdropPresetV16.oliveNight,
      animate: false,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
          children: <Widget>[
            Center(
              child: _recording
                  ? const _IslandPill(
                      icon: Icons.fiber_manual_record_rounded,
                      text: 'بيتسجّل الآن',
                      trailing: '٠٠:١٢',
                    )
                  : const _IslandPill(
                      icon: Icons.photo_camera_rounded,
                      text: 'كاميرا سكون • وضع هادئ',
                    ),
            ),
            const SizedBox(height: 20),
            // Viewfinder.
            AspectRatio(
              aspectRatio: 4 / 5,
              child: SukoonProceduralPhotoV18(
                scene: SukoonProceduralSceneV18.coast,
                seed: _sceneSeed,
                dark: true,
                child: CustomPaint(
                  painter: _ViewfinderPainter(),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            _viewfinderChip(
                              Icons.flash_off_rounded,
                              'بدون فلاش',
                            ),
                            const SizedBox(width: 8),
                            _viewfinderChip(Icons.hdr_on_rounded, 'HDR'),
                            const Spacer(),
                            _viewfinderChip(Icons.grid_on_rounded, 'شبكة'),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          children: <Widget>[
                            _viewfinderChip(
                              Icons.wb_sunny_rounded,
                              'تعريض +٠٫٣',
                            ),
                            const Spacer(),
                            Text(
                              _captures == 0
                                  ? 'لسه ما صوّرتش'
                                  : 'اتصوّر $_captures',
                              style: const TextStyle(
                                color: SukoonGlassColors.inkDark,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            // Modes.
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (int i = 0; i < _modes.length; i++)
                  _chip(
                    label: _modes[i],
                    selected: _mode == i,
                    dark: dark,
                    onTap: () => setState(() {
                      _mode = i;
                      if (!_isVideo && _recording) {
                        _recording = false;
                        widget.onRecordingChanged?.call(false);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            // Shutter row.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                _roundControl(
                  Icons.flip_camera_ios_rounded,
                  'قلب الكاميرا',
                  () {},
                ),
                Semantics(
                  button: true,
                  label: _isVideo
                      ? (_recording ? 'إيقاف التسجيل' : 'بدء التسجيل')
                      : 'التقاط صورة',
                  child: GestureDetector(
                    onTap: _shutter,
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: SukoonGlassColors.inkDark,
                          width: 4,
                        ),
                      ),
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                          width: _recording ? 30 : 60,
                          height: _recording ? 30 : 60,
                          decoration: BoxDecoration(
                            color: _isVideo
                                ? const Color(0xFFC25E4E)
                                : SukoonGlassColors.inkDark,
                            borderRadius: BorderRadius.circular(
                              _recording ? 9 : 99,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _roundControl(Icons.tune_rounded, 'إعدادات', () {}),
              ],
            ),
            const SizedBox(height: 22),
            _eyebrow('شريط الفيلم'),
            const SizedBox(height: 10),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 3 + _captures,
                separatorBuilder: (BuildContext context, int i) =>
                    const SizedBox(width: 10),
                itemBuilder: (BuildContext context, int i) {
                  final List<SukoonProceduralSceneV18> scenes =
                      SukoonProceduralSceneV18.values;
                  return SizedBox(
                    width: 76,
                    child: SukoonProceduralPhotoV18(
                      scene: scenes[i % scenes.length],
                      seed: 18 + i * 7,
                      dark: true,
                      radius: 16,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SukoonAudioIslandMiniV18(
                title: 'ملاحظة صوتية على الصورة',
                subtitle: 'سجّل إحساسك بالمكان',
                onChanged: widget.onVoiceNoteChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _viewfinderChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: SukoonGlassColors.island.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: SukoonGlassColors.goldSoft),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: SukoonGlassColors.inkDark,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundControl(IconData icon, String label, VoidCallback onTap) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF).withValues(alpha: 0.10),
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFFFFFFF).withValues(alpha: 0.18),
            ),
          ),
          child: Icon(icon, size: 22, color: SukoonGlassColors.inkDark),
        ),
      ),
    );
  }
}

class _ViewfinderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint grid = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.22)
      ..strokeWidth = 1;
    for (int i = 1; i < 3; i++) {
      canvas.drawLine(
        Offset(size.width * i / 3, 0),
        Offset(size.width * i / 3, size.height),
        grid,
      );
      canvas.drawLine(
        Offset(0, size.height * i / 3),
        Offset(size.width, size.height * i / 3),
        grid,
      );
    }
    // Focus brackets around the centre, gold seed in the middle.
    final Offset c = size.center(Offset.zero);
    const double half = 52;
    const double arm = 18;
    final Paint bracket = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = SukoonGlassColors.goldSoft;
    for (final (double sx, double sy) in <(double, double)>[
      (-1, -1),
      (1, -1),
      (-1, 1),
      (1, 1),
    ]) {
      final Offset corner = c + Offset(half * sx, half * sy);
      canvas.drawLine(corner, corner + Offset(-arm * sx, 0), bracket);
      canvas.drawLine(corner, corner + Offset(0, -arm * sy), bracket);
    }
    canvas.drawCircle(c, 4, Paint()..color = SukoonGlassColors.gold);
  }

  @override
  bool shouldRepaint(_ViewfinderPainter old) => false;
}

// ---------------------------------------------------------------------------
// Maps kit v3
// ---------------------------------------------------------------------------

/// Maps kit v3: a procedural map canvas (streets, blocks, a river,
/// parks, a dashed gold route and pins — all painted, no map tiles),
/// an ETA island, transport chips that re-time the trip, a glass
/// place sheet, and a directions audio island toggle (visual
/// waveform only).
class SukoonMapsKitV18 extends StatefulWidget {
  const SukoonMapsKitV18({super.key, this.onAction, this.onDirectionsChanged});

  final ValueChanged<String>? onAction;
  final ValueChanged<bool>? onDirectionsChanged;

  @override
  State<SukoonMapsKitV18> createState() => _SukoonMapsKitV18State();
}

class _SukoonMapsKitV18State extends State<SukoonMapsKitV18> {
  static const List<(String, String, IconData, Offset)> _places =
      <(String, String, IconData, Offset)>[
        (
          'مكتبة الإسكندرية',
          'على الكورنيش • مفتوحة حتى ٢٢:٠٠',
          Icons.menu_book_rounded,
          Offset(0.72, 0.30),
        ),
        (
          'قلعة قايتباي',
          'في بحري • آخر دخول ١٧:٠٠',
          Icons.castle_rounded,
          Offset(0.24, 0.22),
        ),
        (
          'محطة الرمل',
          'ترام ومترو • قلب المدينة',
          Icons.tram_rounded,
          Offset(0.52, 0.58),
        ),
        (
          'سوق العطارين',
          'توابل وعطور • زحمة خفيفة',
          Icons.storefront_rounded,
          Offset(0.38, 0.78),
        ),
      ];

  static const List<(String, IconData, String)> _transport =
      <(String, IconData, String)>[
        ('مشي', Icons.directions_walk_rounded, '٢٤ دقيقة'),
        ('ترام', Icons.tram_rounded, '١١ دقيقة'),
        ('عربية', Icons.directions_car_rounded, '٨ دقائق'),
      ];

  int _place = 0;
  int _mode = 1;

  @override
  Widget build(BuildContext context) {
    const bool dark = false;
    final (String name, String meta, IconData icon, Offset _) = _places[_place];
    return SukoonCalmBackdropV16(
      preset: SukoonCalmBackdropPresetV16.meadow,
      animate: false,
      child: SafeArea(
        child: Stack(
          children: <Widget>[
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 250),
              children: <Widget>[
                Center(
                  child: _IslandPill(
                    icon: Icons.navigation_rounded,
                    text: 'إلى $name',
                    trailing: _transport[_mode].$3,
                  ),
                ),
                const SizedBox(height: 20),
                // Procedural map canvas with tappable pins.
                ClipRRect(
                  borderRadius: sukoonGlassPetalRadius(
                    28,
                    Directionality.of(context),
                  ),
                  child: AspectRatio(
                    aspectRatio: 1.05,
                    child: LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                            return Stack(
                              children: <Widget>[
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: _MapPainter(
                                      pins: <Offset>[
                                        for (final p in _places) p.$4,
                                      ],
                                      selected: _place,
                                    ),
                                  ),
                                ),
                                for (int i = 0; i < _places.length; i++)
                                  Positioned(
                                    left:
                                        _places[i].$4.dx *
                                            constraints.maxWidth -
                                        20,
                                    top:
                                        _places[i].$4.dy *
                                            constraints.maxHeight -
                                        38,
                                    child: Semantics(
                                      button: true,
                                      selected: _place == i,
                                      label: _places[i].$1,
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() => _place = i);
                                          widget.onAction?.call(
                                            'place:${_places[i].$1}',
                                          );
                                        },
                                        child: _pin(
                                          selected: _place == i,
                                          icon: _places[i].$3,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (int i = 0; i < _transport.length; i++)
                      _chip(
                        label: '${_transport[i].$1} • ${_transport[i].$3}',
                        icon: _transport[i].$2,
                        selected: _mode == i,
                        dark: dark,
                        onTap: () {
                          setState(() => _mode = i);
                          widget.onAction?.call(
                            'transport:${_transport[i].$1}',
                          );
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SukoonAudioIslandMiniV18(
                    title: 'الاتجاهات الصوتية',
                    subtitle: 'هنمشي على الكورنيش بهدوء',
                    onChanged: widget.onDirectionsChanged,
                  ),
                ),
              ],
            ),
            // Place sheet.
            PositionedDirectional(
              start: 20,
              end: 20,
              bottom: 18,
              child: _glassCard(
                dark: dark,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: SukoonGlassColors.sage.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(
                            icon,
                            size: 23,
                            color: SukoonGlassColors.sage,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(name, style: _title(dark, 17)),
                              Text(meta, style: _sub(dark, 13)),
                            ],
                          ),
                        ),
                        const SukoonGlassSeed(size: 8),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                widget.onAction?.call('navigate:$name'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              decoration: BoxDecoration(
                                color: SukoonGlassColors.sage,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Icon(
                                    Icons.navigation_rounded,
                                    size: 18,
                                    color: Color(0xFFF7F5EC),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'ابدأ المشوار',
                                    style: TextStyle(
                                      color: Color(0xFFF7F5EC),
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => widget.onAction?.call('save:$name'),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: SukoonGlassColors.gold.withValues(
                                alpha: 0.16,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.bookmark_border_rounded,
                              size: 22,
                              color: SukoonGlassColors.gold,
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
    );
  }

  Widget _pin({required bool selected, required IconData icon}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          width: selected ? 40 : 32,
          height: selected ? 40 : 32,
          decoration: BoxDecoration(
            color: selected
                ? SukoonGlassColors.island
                : const Color(0xFFFBF8EE),
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? SukoonGlassColors.gold
                  : SukoonGlassColors.sage.withValues(alpha: 0.4),
              width: 2,
            ),
          ),
          child: Icon(
            icon,
            size: selected ? 20 : 16,
            color: selected
                ? SukoonGlassColors.goldSoft
                : SukoonGlassColors.sage,
          ),
        ),
        Container(
          width: 3,
          height: 8,
          decoration: BoxDecoration(
            color: selected
                ? SukoonGlassColors.gold
                : SukoonGlassColors.sage.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(99),
          ),
        ),
      ],
    );
  }
}

/// Painted map: ivory blocks, white streets, a sage river band, park
/// blobs and a dashed gold route through the pins. No tiles, no glow.
class _MapPainter extends CustomPainter {
  _MapPainter({required this.pins, required this.selected});

  final List<Offset> pins;
  final int selected;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFEDE8D6),
    );
    final math.Random rng = math.Random(18);
    // City blocks.
    final Paint block = Paint();
    for (int i = 0; i < 46; i++) {
      block.color = <Color>[
        const Color(0xFFE2DCC4),
        const Color(0xFFD8DFC8),
        const Color(0xFFE9E2CE),
      ][i % 3];
      final double w = 34 + rng.nextDouble() * 58;
      final double h = 26 + rng.nextDouble() * 44;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            rng.nextDouble() * size.width,
            rng.nextDouble() * size.height,
            w,
            h,
          ),
          const Radius.circular(7),
        ),
        block,
      );
    }
    // River / corniche band along the top.
    final Path river = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.13)
      ..quadraticBezierTo(
        size.width * 0.55,
        size.height * 0.22,
        0,
        size.height * 0.10,
      )
      ..close();
    canvas.drawPath(river, Paint()..color = const Color(0xFFA9C4B2));
    // Parks.
    final Paint park = Paint()..color = const Color(0xFFB7CBA9);
    for (final Offset at in <Offset>[
      Offset(size.width * 0.16, size.height * 0.55),
      Offset(size.width * 0.84, size.height * 0.66),
      Offset(size.width * 0.64, size.height * 0.88),
    ]) {
      canvas.drawCircle(at, size.shortestSide * 0.11, park);
      canvas.drawCircle(
        at + const Offset(18, 10),
        size.shortestSide * 0.07,
        park,
      );
    }
    // Streets: a calm grid, a couple of diagonals, one ring road.
    final Paint street = Paint()
      ..color = const Color(0xFFFBF8EE)
      ..strokeCap = StrokeCap.round;
    for (int i = 1; i < 5; i++) {
      street.strokeWidth = i.isEven ? 13 : 8;
      canvas.drawLine(
        Offset(size.width * i / 5, 0),
        Offset(size.width * i / 5 - 14, size.height),
        street,
      );
      canvas.drawLine(
        Offset(0, size.height * i / 5),
        Offset(size.width, size.height * i / 5 + 10),
        street,
      );
    }
    street.strokeWidth = 10;
    canvas.drawLine(
      Offset(0, size.height * 0.92),
      Offset(size.width, size.height * 0.30),
      street,
    );
    canvas.drawCircle(
      Offset(size.width * 0.52, size.height * 0.58),
      size.shortestSide * 0.20,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = const Color(0xFFFBF8EE),
    );
    // Dashed gold route through the pins, ending at the selected one.
    final List<Offset> route = <Offset>[
      Offset(size.width * 0.10, size.height * 0.94),
      for (final Offset p in pins)
        Offset(p.dx * size.width, p.dy * size.height),
    ];
    final Path routePath = Path()..moveTo(route.first.dx, route.first.dy);
    for (int i = 1; i < route.length; i++) {
      final Offset mid = Offset(
        (route[i - 1].dx + route[i].dx) / 2,
        (route[i - 1].dy + route[i].dy) / 2 - 18,
      );
      routePath.quadraticBezierTo(mid.dx, mid.dy, route[i].dx, route[i].dy);
    }
    final Paint routePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = SukoonGlassColors.gold;
    for (final metric in routePath.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + 11, metric.length)),
          routePaint,
        );
        d += 19;
      }
    }
    // You-are-here seed.
    final Offset here = route.first;
    canvas.drawCircle(here, 11, Paint()..color = const Color(0xFFFBF8EE));
    canvas.drawCircle(here, 6.5, Paint()..color = SukoonGlassColors.sage);
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.selected != selected || old.pins != pins;
}
