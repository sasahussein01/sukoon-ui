// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// مكانية سكون v11 — إمالة ثلاثية بطبقات عمق، بارالاكس، مورف سائل،
// حقول جسيمات، شفق متحرك، زجاج منكسر، قاعدة مغناطيسية، كوفر فلو
// وقائمة مدارية. كلها مكونات مكتبة قابلة لإعادة الاستخدام بمدخلات
// و callbacks، تحترم RTL وتقليل الحركة، وفنّها إجرائي بالكامل.
// Sukoon Spatial (v11): layered 3D tilt, parallax, liquid morph,
// particle fields, animated aurora, refractive glass, magnetic dock,
// cover flow and an orbit menu. Library-first reusable components
// with inputs + callbacks, RTL- and reduced-motion-aware, all art
// procedural.
//
// ```dart
// SukoonTiltCardV2(
//   layers: [
//     SukoonTiltLayer(depth: 0.4, child: art),
//     SukoonTiltLayer(depth: 1, child: title),
//   ],
// )
// SukoonParticleField(mode: SukoonParticleMode.fireflies)
// SukoonOrbitMenu(items: [...], onSelected: (i) {})
// ```

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerHoverEvent;
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../theme.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

BorderRadiusDirectional _petal([double r = SukoonRadius.lg]) =>
    BorderRadiusDirectional.only(
      topStart: Radius.circular(r),
      topEnd: Radius.circular(r),
      bottomEnd: Radius.circular(r),
      bottomStart: Radius.circular(math.min(SukoonRadius.xs, r)),
    );

// ---------------------------------------------------------------------------
// Tilt card v2 — pointer / gyro-ready input, specular light, depth layers
// ---------------------------------------------------------------------------

/// طبقة عمق داخل بطاقة الإمالة؛ [depth] الأكبر يتحرك أكثر (بارالاكس).
/// One depth layer in the tilt card; larger [depth] moves more.
class SukoonTiltLayer {
  const SukoonTiltLayer({required this.child, this.depth = 0.5});

  final Widget child;

  /// 0 = ملتصقة بالسطح، 1 = تطفو فوقه بوضوح.
  final double depth;
}

/// حسابات الإمالة النقية — قابلة للاختبار وإعادة الاستخدام.
/// Pure tilt math, testable and reusable.
abstract final class SukoonTiltMath {
  /// مصفوفة منظور + دوران من إمالة معيارية (-1..1 لكل محور).
  /// Perspective + rotation matrix from normalized tilt (-1..1/axis).
  /// [tilt].dx يميل حول المحور العمودي، و[tilt].dy حول الأفقي.
  static Matrix4 matrixFor(Offset tilt, double maxTiltDegrees) {
    final double maxRad = maxTiltDegrees * math.pi / 180;
    final double rx = -tilt.dy.clamp(-1.0, 1.0) * maxRad;
    final double ry = tilt.dx.clamp(-1.0, 1.0) * maxRad;
    return Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..rotateX(rx)
      ..rotateY(ry);
  }

  /// موضع اللمعة الانعكاسية متتبعًا الإمالة.
  /// Specular highlight alignment following the tilt.
  static Alignment specularAlignment(Offset tilt) =>
      Alignment(tilt.dx.clamp(-1.0, 1.0) * 0.9, tilt.dy.clamp(-1.0, 1.0) * 0.9);

  /// إزاحة طبقة عمق بالبكسل المنطقي.
  /// Pixel offset for a depth layer.
  static Offset layerOffset(Offset tilt, double depth, {double travel = 14}) =>
      Offset(tilt.dx * depth * travel, tilt.dy * depth * travel);
}

/// بطاقة إمالة v2: مدخل إمالة خارجي (جيروسكوب/حساس) أو مؤشر داخلي،
/// تمايل خامل عند السكون، لمعة انعكاسية وطبقات عمق ببارالاكس.
/// Tilt card v2: external tilt input (gyro-ready) or built-in pointer
/// tracking, idle sway, specular highlight and parallax depth layers.
/// (Named V2 because the v10 `SukoonTiltCard` already exists.)
///
/// ```dart
/// // Gyro-ready: feed normalized tilt from any sensor stream.
/// SukoonTiltCardV2(tilt: Offset(gx, gy), child: card)
/// // Or let it track the pointer itself:
/// SukoonTiltCardV2(child: card)
/// ```
class SukoonTiltCardV2 extends StatefulWidget {
  const SukoonTiltCardV2({
    super.key,
    this.child,
    this.layers = const <SukoonTiltLayer>[],
    this.tilt,
    this.maxTiltDegrees = 11,
    this.autoSway = true,
    this.onTap,
    this.onTiltChanged,
    this.semanticLabel,
    this.radius = SukoonRadius.lg,
  }) : assert(child != null || layers.length > 0);

  /// محتوى أساسي (يُعامل كطبقة عمق صفر).
  final Widget? child;

  /// طبقات فوق [child] بعمق متدرج.
  final List<SukoonTiltLayer> layers;

  /// إمالة خارجية معيارية -1..1 (جيروسكوب). null = تتبّع المؤشر داخليًا.
  final Offset? tilt;
  final double maxTiltDegrees;

  /// تمايل خامل لطيف عند غياب المؤشر (يُعطَّل مع تقليل الحركة).
  final bool autoSway;
  final VoidCallback? onTap;

  /// الإمالة الفعلية المعروضة (مؤشر/تمايل/خارجي).
  final ValueChanged<Offset>? onTiltChanged;
  final String? semanticLabel;
  final double radius;

  @override
  State<SukoonTiltCardV2> createState() => _SukoonTiltCardV2State();
}

class _SukoonTiltCardV2State extends State<SukoonTiltCardV2>
    with SingleTickerProviderStateMixin {
  Offset _pointerTilt = Offset.zero;
  bool _pointerActive = false;
  late final AnimationController _sway = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncSway();
  }

  @override
  void didUpdateWidget(SukoonTiltCardV2 old) {
    super.didUpdateWidget(old);
    _syncSway();
  }

  void _syncSway() {
    final bool shouldSway =
        widget.autoSway &&
        widget.tilt == null &&
        !_pointerActive &&
        !_reduceMotion;
    if (shouldSway && !_sway.isAnimating) {
      _sway.repeat();
    } else if (!shouldSway && _sway.isAnimating) {
      _sway.stop();
    }
  }

  @override
  void dispose() {
    _sway.dispose();
    super.dispose();
  }

  Offset get _effectiveTilt {
    if (widget.tilt != null) {
      return Offset(
        widget.tilt!.dx.clamp(-1.0, 1.0),
        widget.tilt!.dy.clamp(-1.0, 1.0),
      );
    }
    if (_pointerActive) return _pointerTilt;
    if (widget.autoSway && !_reduceMotion) {
      final double t = _sway.value * math.pi * 2;
      return Offset(math.sin(t) * 0.35, math.cos(t * 0.8) * 0.25);
    }
    return Offset.zero;
  }

  void _updatePointer(Offset local, Size size) {
    if (size.isEmpty) return;
    final Offset next = Offset(
      ((local.dx / size.width) * 2 - 1).clamp(-1.0, 1.0),
      ((local.dy / size.height) * 2 - 1).clamp(-1.0, 1.0),
    );
    setState(() {
      _pointerActive = true;
      _pointerTilt = next;
    });
    _syncSway();
    widget.onTiltChanged?.call(next);
  }

  void _releasePointer() {
    setState(() {
      _pointerActive = false;
      _pointerTilt = Offset.zero;
    });
    _syncSway();
    widget.onTiltChanged?.call(Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return AnimatedBuilder(
          animation: _sway,
          builder: (BuildContext context, Widget? _) {
            final Offset tilt = _effectiveTilt;
            final Widget stack = Stack(
              fit: StackFit.passthrough,
              children: <Widget>[
                if (widget.child != null) widget.child!,
                for (final SukoonTiltLayer layer in widget.layers)
                  Transform.translate(
                    offset: SukoonTiltMath.layerOffset(tilt, layer.depth),
                    child: layer.child,
                  ),
                // Specular highlight following the tilt.
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: _petal(widget.radius),
                        gradient: RadialGradient(
                          center: SukoonTiltMath.specularAlignment(tilt),
                          radius: 0.85,
                          colors: <Color>[
                            Colors.white.withValues(alpha: 0.28),
                            scheme.tertiary.withValues(alpha: 0.10),
                            Colors.white.withValues(alpha: 0),
                          ],
                          stops: const <double>[0, 0.45, 1],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
            Widget card = Transform(
              transform: SukoonTiltMath.matrixFor(tilt, widget.maxTiltDegrees),
              alignment: Alignment.center,
              child: ClipRRect(
                borderRadius: _petal(widget.radius)
                    .resolve(Directionality.of(context)),
                child: stack,
              ),
            );
            if (widget.tilt == null) {
              card = MouseRegion(
                onHover: (PointerHoverEvent e) {
                  final RenderBox? box =
                      context.findRenderObject() as RenderBox?;
                  if (box != null) _updatePointer(e.localPosition, box.size);
                },
                onExit: (_) => _releasePointer(),
                child: GestureDetector(
                  onTap: widget.onTap,
                  onPanUpdate: (DragUpdateDetails d) {
                    final RenderBox? box =
                        context.findRenderObject() as RenderBox?;
                    if (box != null) {
                      _updatePointer(d.localPosition, box.size);
                    }
                  },
                  onPanEnd: (_) => _releasePointer(),
                  onPanCancel: _releasePointer,
                  child: card,
                ),
              );
            } else if (widget.onTap != null) {
              card = GestureDetector(onTap: widget.onTap, child: card);
            }
            if (widget.semanticLabel != null) {
              card = Semantics(
                button: widget.onTap != null,
                label: widget.semanticLabel,
                child: card,
              );
            }
            return card;
          },
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Parallax layers
// ---------------------------------------------------------------------------

/// طبقة بارالاكس واحدة بعمقها.
/// One parallax layer with its depth.
class SukoonParallaxLayer {
  const SukoonParallaxLayer({required this.child, this.depth = 0.5});

  final Widget child;

  /// 0 = ثابتة، 1 = أقصى حركة.
  final double depth;
}

/// طبقات بارالاكس تقودها إزاحة خارجية (تمرير/مؤشر/جيروسكوب).
/// Parallax layers driven by an external offset (scroll/pointer/gyro).
///
/// ```dart
/// SukoonParallaxLayers(
///   offset: Offset(scrollDelta / 400, 0),
///   layers: [SukoonParallaxLayer(depth: 0.2, child: sky), ...],
/// )
/// ```
class SukoonParallaxLayers extends StatelessWidget {
  const SukoonParallaxLayers({
    super.key,
    required this.layers,
    this.offset = Offset.zero,
    this.travel = 26,
    this.clip = true,
  });

  final List<SukoonParallaxLayer> layers;

  /// إزاحة معيارية تقريبًا -1..1 لكل محور.
  final Offset offset;

  /// أقصى إزاحة بالبكسل لطبقة العمق الكامل.
  final double travel;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final Widget stack = Stack(
      fit: StackFit.expand,
      children: <Widget>[
        for (final SukoonParallaxLayer layer in layers)
          Transform.translate(
            offset: Offset(
              offset.dx * layer.depth * travel,
              offset.dy * layer.depth * travel,
            ),
            child: layer.child,
          ),
      ],
    );
    if (!clip) return stack;
    return ClipRRect(
      borderRadius: _petal().resolve(Directionality.of(context)),
      child: stack,
    );
  }
}

// ---------------------------------------------------------------------------
// Liquid morph
// ---------------------------------------------------------------------------

/// شكل فقاعة سائلة: أنصاف أقطار معيارية حول المركز (٨ نقاط).
/// Liquid blob shape: normalized radii around the center (8 points).
class SukoonBlobShape {
  const SukoonBlobShape(this.radii);

  final List<double> radii;

  /// دائرة هادئة.
  static const SukoonBlobShape circle = SukoonBlobShape(<double>[
    1,
    1,
    1,
    1,
    1,
    1,
    1,
    1,
  ]);

  /// بتلة سكون: ثلاث زوايا سخية وزاوية بذرة صغيرة.
  static const SukoonBlobShape petal = SukoonBlobShape(<double>[
    0.92,
    1.05,
    0.98,
    1.08,
    0.9,
    0.62,
    0.78,
    1.02,
  ]);

  /// قطرة بذرة مدببة للأعلى.
  static const SukoonBlobShape seedDrop = SukoonBlobShape(<double>[
    0.45,
    0.72,
    0.95,
    1.02,
    0.95,
    0.72,
    0.5,
    0.38,
  ]);

  /// موجة عضوية متموّجة.
  static const SukoonBlobShape wave = SukoonBlobShape(<double>[
    1.1,
    0.78,
    1.12,
    0.8,
    1.08,
    0.76,
    1.1,
    0.82,
  ]);

  /// استيفاء أنصاف الأقطار بين شكلين (يُعاد أخذ عينات الأقصر).
  static List<double> lerpRadii(
    SukoonBlobShape a,
    SukoonBlobShape b,
    double t,
  ) {
    final int n = math.max(a.radii.length, b.radii.length);
    double sample(SukoonBlobShape s, int i) =>
        s.radii[(i * s.radii.length / n).floor() % s.radii.length];
    return List<double>.generate(
      n,
      (int i) => ui.lerpDouble(sample(a, i), sample(b, i), t)!,
    );
  }
}

/// تحوّل سائل بين شكلين ولونين عبر استيفاء مسار مرسوم.
/// Liquid morph between two shapes/colors via path interpolation.
/// Controlled by [progress], or self-animating ping-pong with [animate].
class SukoonLiquidMorph extends StatefulWidget {
  const SukoonLiquidMorph({
    super.key,
    this.fromShape = SukoonBlobShape.petal,
    this.toShape = SukoonBlobShape.seedDrop,
    this.fromColor,
    this.toColor,
    this.progress = 0,
    this.animate = false,
    this.duration = const Duration(seconds: 4),
    this.child,
    this.onTap,
  });

  final SukoonBlobShape fromShape;
  final SukoonBlobShape toShape;

  /// الافتراضي: primary → tertiary (مريمي إلى ذهبي).
  final Color? fromColor;
  final Color? toColor;

  /// تقدّم التحوّل 0..1 عند التحكم الخارجي.
  final double progress;

  /// حركة ذاتية ذهابًا وإيابًا (تُعطَّل مع تقليل الحركة).
  final bool animate;
  final Duration duration;
  final Widget? child;
  final VoidCallback? onTap;

  @override
  State<SukoonLiquidMorph> createState() => _SukoonLiquidMorphState();
}

class _SukoonLiquidMorphState extends State<SukoonLiquidMorph>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SukoonLiquidMorph old) {
    super.didUpdateWidget(old);
    _controller.duration = widget.duration;
    _sync();
  }

  void _sync() {
    final bool run = widget.animate && !_reduceMotion;
    if (run && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!run && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color from = widget.fromColor ?? scheme.primary;
    final Color to = widget.toColor ?? scheme.tertiary;
    Widget buildAt(double rawT) {
      // Seed Bloom easing on the morph itself.
      final double t = SukoonMotion.travelCurve.transform(rawT.clamp(0.0, 1.0));
      return CustomPaint(
        painter: _BlobPainter(
          radii: SukoonBlobShape.lerpRadii(widget.fromShape, widget.toShape, t),
          color: Color.lerp(from, to, t)!,
          seedColor: scheme.tertiary,
        ),
        child: widget.child == null
            ? const SizedBox.expand()
            : Center(child: widget.child),
      );
    }

    final Widget morph = widget.animate && !_reduceMotion
        ? AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? _) =>
                buildAt(_controller.value),
          )
        : buildAt(widget.progress);
    if (widget.onTap == null) return morph;
    return GestureDetector(onTap: widget.onTap, child: morph);
  }
}

class _BlobPainter extends CustomPainter {
  const _BlobPainter({
    required this.radii,
    required this.color,
    required this.seedColor,
  });

  final List<double> radii;
  final Color color;
  final Color seedColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double base = math.min(size.width, size.height) / 2 * 0.92;
    final int n = radii.length;
    final List<Offset> points = List<Offset>.generate(n, (int i) {
      final double angle = -math.pi / 2 + i * math.pi * 2 / n;
      final double r = base * radii[i];
      return center + Offset(math.cos(angle) * r, math.sin(angle) * r);
    });
    // Closed Catmull-Rom spline through the points → liquid outline.
    final Path path = Path();
    for (int i = 0; i < n; i++) {
      final Offset p0 = points[(i - 1 + n) % n];
      final Offset p1 = points[i];
      final Offset p2 = points[(i + 1) % n];
      final Offset p3 = points[(i + 2) % n];
      if (i == 0) path.moveTo(p1.dx, p1.dy);
      final Offset c1 = p1 + (p2 - p0) / 6;
      final Offset c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    path.close();
    final Rect bounds = Offset.zero & size;
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            Color.lerp(color, Colors.white, 0.22)!,
            color,
            Color.lerp(color, Colors.black, 0.18)!,
          ],
        ).createShader(bounds),
    );
    // Golden seed heart + specular kiss.
    canvas.drawCircle(center, base * 0.09, Paint()..color = seedColor);
    canvas.drawCircle(
      center + Offset(-base * 0.34, -base * 0.4),
      base * 0.16,
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(_BlobPainter old) =>
      old.color != color ||
      old.seedColor != seedColor ||
      old.radii.length != radii.length ||
      List.generate(
        radii.length,
        (int i) => radii[i] != old.radii[i],
      ).any((bool d) => d);
}

// ---------------------------------------------------------------------------
// Particle field — seeds / fireflies / snow
// ---------------------------------------------------------------------------

/// وضع حقل الجسيمات.
/// Particle field mode.
enum SukoonParticleMode {
  /// بذور ذهبية تنجرف صعودًا ببطء.
  seed,

  /// يراعات وامضة تتوهج وتنطفئ.
  fireflies,

  /// ثلج هادئ يتساقط مع تمايل.
  snow,
}

/// حسابات جسيمات نقية وحتمية من البذرة.
/// Pure, deterministic particle math.
abstract final class SukoonParticleMath {
  static double _hash(int seed, int i, int salt) {
    int h = (seed * 2654435761 + i * 40503 + salt * 974634) & 0x7fffffff;
    h = (h * 1103515245 + 12345) & 0x7fffffff;
    return h / 0x7fffffff;
  }

  /// موضع جسيم معياري (0..1) عند زمن [timeSeconds] لوضع معين.
  /// Normalized particle position at a time for a mode.
  static Offset positionAt({
    required SukoonParticleMode mode,
    required int seed,
    required int index,
    required double timeSeconds,
  }) {
    final double x0 = _hash(seed, index, 1);
    final double y0 = _hash(seed, index, 2);
    final double speed = 0.5 + _hash(seed, index, 3);
    final double phase = _hash(seed, index, 4) * math.pi * 2;
    double frac(double v) => v - v.floorToDouble();
    switch (mode) {
      case SukoonParticleMode.seed:
        // Drift upward, gentle sideways sway.
        return Offset(
          frac(x0 + math.sin(timeSeconds * 0.4 * speed + phase) * 0.03),
          frac(y0 - timeSeconds * 0.018 * speed),
        );
      case SukoonParticleMode.fireflies:
        // Hover around a home point on a lissajous path.
        return Offset(
          (x0 + math.sin(timeSeconds * 0.35 * speed + phase) * 0.06).clamp(
            0.0,
            1.0,
          ),
          (y0 + math.cos(timeSeconds * 0.28 * speed + phase * 1.7) * 0.06)
              .clamp(0.0, 1.0),
        );
      case SukoonParticleMode.snow:
        // Fall downward with sway.
        return Offset(
          frac(x0 + math.sin(timeSeconds * 0.6 * speed + phase) * 0.025),
          frac(y0 + timeSeconds * 0.03 * speed),
        );
    }
  }

  /// شفافية الوميض (يراعات) أو ثابتة لبقية الأوضاع.
  /// Twinkle alpha for fireflies; steady otherwise.
  static double alphaAt({
    required SukoonParticleMode mode,
    required int seed,
    required int index,
    required double timeSeconds,
  }) {
    if (mode != SukoonParticleMode.fireflies) return 0.85;
    final double phase = _hash(seed, index, 5) * math.pi * 2;
    final double wave = 0.5 + 0.5 * math.sin(timeSeconds * 1.6 + phase);
    return 0.15 + 0.85 * wave * wave;
  }
}

/// حقل جسيمات إجرائي: بذور/يراعات/ثلج. ثابت مع تقليل الحركة.
/// Procedural particle field (seeds / fireflies / snow); renders a
/// static frame under reduced motion. Fills its parent.
class SukoonParticleField extends StatefulWidget {
  const SukoonParticleField({
    super.key,
    this.mode = SukoonParticleMode.seed,
    this.count = 42,
    this.seed = 7,
    this.color,
    this.child,
    this.semanticLabel,
  });

  final SukoonParticleMode mode;
  final int count;

  /// بذرة حتمية: نفس البذرة = نفس الحقل.
  final int seed;

  /// لون الجسيمات؛ الافتراضي ذهبي البذرة (أبيض للثلج).
  final Color? color;

  /// محتوى فوق الحقل.
  final Widget? child;
  final String? semanticLabel;

  @override
  State<SukoonParticleField> createState() => _SukoonParticleFieldState();
}

class _SukoonParticleFieldState extends State<SukoonParticleField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 120),
  );

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    if (_reduceMotion) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color color =
        widget.color ??
        (widget.mode == SukoonParticleMode.snow
            ? Colors.white
            : scheme.tertiary);
    Widget field(double timeSeconds) => CustomPaint(
      painter: SukoonParticlePainter(
        mode: widget.mode,
        count: widget.count,
        seed: widget.seed,
        color: color,
        timeSeconds: timeSeconds,
      ),
      child: widget.child ?? const SizedBox.expand(),
    );
    final Widget result = _reduceMotion
        ? field(0)
        : AnimatedBuilder(
            animation: _clock,
            builder: (BuildContext context, Widget? _) =>
                field(_clock.value * 120),
          );
    return Semantics(
      label:
          widget.semanticLabel ??
          switch (widget.mode) {
            SukoonParticleMode.seed => 'بذور ذهبية منجرفة',
            SukoonParticleMode.fireflies => 'يراعات متوهجة',
            SukoonParticleMode.snow => 'ثلج متساقط',
          },
      child: result,
    );
  }
}

/// رسّام الجسيمات — مكشوف للرسومات المخصصة والاختبار.
/// Particle painter, public for custom canvases and tests.
class SukoonParticlePainter extends CustomPainter {
  const SukoonParticlePainter({
    required this.mode,
    required this.count,
    required this.seed,
    required this.color,
    required this.timeSeconds,
  });

  final SukoonParticleMode mode;
  final int count;
  final int seed;
  final Color color;

  /// زمن الإطار بالثواني (صفر = الإطار الثابت لتقليل الحركة).
  final double timeSeconds;

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < count; i++) {
      final Offset n = SukoonParticleMath.positionAt(
        mode: mode,
        seed: seed,
        index: i,
        timeSeconds: timeSeconds,
      );
      final Offset pos = Offset(n.dx * size.width, n.dy * size.height);
      final double alpha = SukoonParticleMath.alphaAt(
        mode: mode,
        seed: seed,
        index: i,
        timeSeconds: timeSeconds,
      );
      final double baseRadius = switch (mode) {
        SukoonParticleMode.seed => 2.6,
        SukoonParticleMode.fireflies => 2.2,
        SukoonParticleMode.snow => 2.8,
      };
      final double r =
          baseRadius * (0.6 + SukoonParticleMath._hash(seed, i, 6) * 0.9);
      if (mode == SukoonParticleMode.fireflies) {
        canvas.drawCircle(
          pos,
          r * 3.2,
          Paint()..color = color.withValues(alpha: alpha * 0.18),
        );
      }
      if (mode == SukoonParticleMode.seed) {
        // Tiny teardrop seed instead of a plain dot.
        final Path drop = Path()
          ..moveTo(pos.dx, pos.dy - r * 1.5)
          ..quadraticBezierTo(pos.dx + r, pos.dy, pos.dx, pos.dy + r * 1.3)
          ..quadraticBezierTo(pos.dx - r, pos.dy, pos.dx, pos.dy - r * 1.5);
        canvas.drawPath(drop, Paint()..color = color.withValues(alpha: alpha));
      } else {
        canvas.drawCircle(
          pos,
          r,
          Paint()..color = color.withValues(alpha: alpha),
        );
      }
    }
  }

  @override
  bool shouldRepaint(SukoonParticlePainter old) =>
      old.timeSeconds != timeSeconds ||
      old.mode != mode ||
      old.count != count ||
      old.seed != seed ||
      old.color != color;
}

// ---------------------------------------------------------------------------
// Aurora v2 — animated gradient mesh
// ---------------------------------------------------------------------------

/// شفق v2: شبكة تدرجات متحركة (بقع ضوئية تنجرف ببطء) خلف المحتوى.
/// Aurora v2: animated gradient-mesh painter behind [child]; static
/// under reduced motion. Fills its parent.
class SukoonAuroraV2 extends StatefulWidget {
  const SukoonAuroraV2({
    super.key,
    this.colors,
    this.child,
    this.intensity = 0.55,
    this.background,
    this.borderRadius,
  });

  /// ألوان البقع؛ الافتراضي مريمي/ذهبي/أخضر عميق من المخطط.
  final List<Color>? colors;
  final Widget? child;

  /// قوة التوهج 0..1.
  final double intensity;

  /// لون القاعدة أسفل الشفق.
  final Color? background;
  final BorderRadiusGeometry? borderRadius;

  @override
  State<SukoonAuroraV2> createState() => _SukoonAuroraV2State();
}

class _SukoonAuroraV2State extends State<SukoonAuroraV2>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduceMotion) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<Color> colors =
        widget.colors ??
        <Color>[scheme.primary, scheme.tertiary, scheme.primaryContainer];
    Widget aurora(double t) => CustomPaint(
      painter: _AuroraPainter(
        colors: colors,
        background: widget.background ?? scheme.surfaceContainerLowest,
        intensity: widget.intensity.clamp(0.0, 1.0),
        phase: t * math.pi * 2,
      ),
      child: widget.child ?? const SizedBox.expand(),
    );
    final Widget result = _reduceMotion
        ? aurora(0)
        : AnimatedBuilder(
            animation: _clock,
            builder: (BuildContext context, Widget? _) => aurora(_clock.value),
          );
    final BorderRadiusGeometry radius = widget.borderRadius ?? _petal();
    return ClipRRect(
      borderRadius: radius.resolve(Directionality.of(context)),
      child: result,
    );
  }
}

class _AuroraPainter extends CustomPainter {
  const _AuroraPainter({
    required this.colors,
    required this.background,
    required this.intensity,
    required this.phase,
  });

  final List<Color> colors;
  final Color background;
  final double intensity;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final int n = colors.length;
    for (int i = 0; i < n; i++) {
      final double a = phase * (0.6 + i * 0.23) + i * (math.pi * 2 / n);
      final Offset center = Offset(
        size.width * (0.5 + math.cos(a) * 0.38),
        size.height * (0.5 + math.sin(a * 0.9) * 0.34),
      );
      final double radius = math.max(size.width, size.height) * 0.62;
      final Rect rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              colors[i].withValues(alpha: intensity * 0.75),
              colors[i].withValues(alpha: 0),
            ],
          ).createShader(rect),
      );
    }
    // A whisper of golden seeds over the mesh.
    for (int i = 0; i < 14; i++) {
      final double x = SukoonParticleMath._hash(99, i, 1);
      final double y = SukoonParticleMath._hash(99, i, 2);
      final double twinkle =
          0.35 + 0.4 * (0.5 + 0.5 * math.sin(phase * 2 + i * 1.7));
      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        1.8,
        Paint()..color = colors.last.withValues(alpha: twinkle),
      );
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter old) =>
      old.phase != phase ||
      old.intensity != intensity ||
      old.background != background ||
      old.colors.length != colors.length;
}

// ---------------------------------------------------------------------------
// Glass refraction card
// ---------------------------------------------------------------------------

/// بطاقة زجاج منكسر: نسخة مزاحة ومموّهة من التدرج خلفها، ضبابية
/// خلفية حقيقية، وضوء حافة ذهبي — انكسار مقنع بلا شيدر.
/// Glass refraction card: offset blurred gradient copy + real
/// BackdropFilter blur + golden edge light — convincing refraction
/// without a shader. Place it over colorful content.
class SukoonGlassRefractionCard extends StatelessWidget {
  const SukoonGlassRefractionCard({
    super.key,
    required this.child,
    this.blur = 14,
    this.refractionOffset = const Offset(10, 8),
    this.tint,
    this.padding = const EdgeInsets.all(SukoonSpacing.lg),
    this.onTap,
  });

  final Widget child;

  /// قوة ضبابية الخلفية.
  final double blur;

  /// إزاحة نسخة الانكسار (اتجاه «انحناء» الضوء).
  final Offset refractionOffset;

  /// صبغة الزجاج؛ الافتراضي سطح شبه شفاف.
  final Color? tint;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final BorderRadius radius = _petal().resolve(Directionality.of(context));
    Widget card = Stack(
      children: <Widget>[
        // Offset gradient copy — the fake refracted backdrop.
        Positioned.fill(
          child: Transform.translate(
            offset: refractionOffset,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[
                    scheme.primary.withValues(alpha: 0.35),
                    scheme.tertiary.withValues(alpha: 0.30),
                    scheme.primaryContainer.withValues(alpha: 0.35),
                  ],
                ),
              ),
            ),
          ),
        ),
        ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: radius,
                color: (tint ?? scheme.surfaceContainerLowest).withValues(
                  alpha: 0.42,
                ),
                // Edge light: bright top-start, fading to gold.
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.45),
                  width: 1.1,
                ),
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[
                    Colors.white.withValues(alpha: 0.28),
                    Colors.white.withValues(alpha: 0.04),
                    scheme.tertiary.withValues(alpha: 0.14),
                  ],
                ),
              ),
              child: child,
            ),
          ),
        ),
        // Specular streak across the top edge.
        PositionedDirectional(
          top: 0,
          start: 24,
          end: 24,
          child: IgnorePointer(
            child: Container(
              height: 1.6,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    Colors.white.withValues(alpha: 0),
                    Colors.white.withValues(alpha: 0.85),
                    scheme.tertiary.withValues(alpha: 0.7),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
    if (onTap != null) {
      card = GestureDetector(onTap: onTap, child: card);
    }
    return card;
  }
}

// ---------------------------------------------------------------------------
// Magnetic dock — macOS-like magnification
// ---------------------------------------------------------------------------

/// عنصر قاعدة مغناطيسية.
/// One magnetic-dock item.
class SukoonDockItem {
  const SukoonDockItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// قاعدة مغناطيسية بتكبير غاوسي عند التمرير/السحب، كقاعدة macOS
/// لكن بهوية سكون: زجاج، بتلات وبذرة ذهبية للمختار.
/// Magnetic dock with Gaussian magnification on hover/drag — macOS-like
/// physics in Sukoon identity (glass, petals, golden seed marker).
class SukoonMagneticDock extends StatefulWidget {
  const SukoonMagneticDock({
    super.key,
    required this.items,
    this.selectedIndex = 0,
    this.onSelected,
    this.baseSize = 52,
    this.maxScale = 1.65,
  });

  final List<SukoonDockItem> items;
  final int selectedIndex;
  final ValueChanged<int>? onSelected;

  /// حجم الأيقونة الأساسي.
  final double baseSize;

  /// أقصى تكبير تحت المؤشر مباشرة.
  final double maxScale;

  /// مقياس التكبير النقي: غاوسي حول المؤشر.
  /// Pure magnification scale: Gaussian falloff from the pointer.
  /// [distance] بالبكسل من مركز العنصر، [influence] نصف قطر التأثير.
  static double scaleFor({
    required double distance,
    required double influence,
    required double maxScale,
  }) {
    if (influence <= 0) return 1;
    final double t = (distance / influence).clamp(-2.0, 2.0);
    final double falloff = math.exp(-t * t * 1.6);
    return 1 + (maxScale - 1) * falloff;
  }

  @override
  State<SukoonMagneticDock> createState() => _SukoonMagneticDockState();
}

class _SukoonMagneticDockState extends State<SukoonMagneticDock> {
  double? _pointerX;
  late int _selected = widget.selectedIndex;

  @override
  void didUpdateWidget(SukoonMagneticDock old) {
    super.didUpdateWidget(old);
    if (old.selectedIndex != widget.selectedIndex) {
      _selected = widget.selectedIndex;
    }
  }

  double get _slot => widget.baseSize + 10;

  double _scaleAt(int index) {
    if (_pointerX == null) return 1;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double center = rtl
        ? (widget.items.length - 1 - index) * _slot + _slot / 2
        : index * _slot + _slot / 2;
    return SukoonMagneticDock.scaleFor(
      distance: (_pointerX! - center).abs(),
      influence: _slot * 1.35,
      maxScale: widget.maxScale,
    );
  }

  int? get _hoveredIndex {
    if (_pointerX == null) return null;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    int slot = (_pointerX! / _slot).floor();
    if (rtl) slot = widget.items.length - 1 - slot;
    if (slot < 0 || slot >= widget.items.length) return null;
    return slot;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final int? hovered = _hoveredIndex;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Floating label for the magnified item.
        SizedBox(
          height: 30,
          child: hovered == null
              ? null
              : Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.inverseSurface,
                    borderRadius: _petal(999),
                  ),
                  child: Text(
                    widget.items[hovered].label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onInverseSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
        ),
        MouseRegion(
          onHover: (PointerHoverEvent e) =>
              setState(() => _pointerX = e.localPosition.dx),
          onExit: (_) => setState(() => _pointerX = null),
          child: GestureDetector(
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                setState(() => _pointerX = d.localPosition.dx),
            onHorizontalDragEnd: (_) => setState(() => _pointerX = null),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest.withValues(alpha: 0.78),
                borderRadius: _petal(SukoonRadius.xl),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.8),
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: scheme.shadow.withValues(alpha: 0.12),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (int i = 0; i < widget.items.length; i++)
                    _dockItem(context, i, reduceMotion),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dockItem(BuildContext context, int index, bool reduceMotion) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final SukoonDockItem item = widget.items[index];
    final double scale = _scaleAt(index);
    final double size = widget.baseSize * scale;
    final bool selected = index == _selected;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        onTap: () {
          setState(() => _selected = index);
          widget.onSelected?.call(index);
        },
        child: SizedBox(
          width: _slot,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 140),
                curve: Curves.easeOut,
                width: size,
                height: size,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: selected
                        ? <Color>[scheme.primary, scheme.tertiary]
                        : <Color>[
                            scheme.primaryContainer,
                            scheme.surfaceContainerHigh,
                          ],
                  ),
                  borderRadius: _petal(size * 0.32),
                  border: Border.all(
                    color: selected
                        ? scheme.tertiary
                        : scheme.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
                child: Icon(
                  item.icon,
                  size: size * 0.48,
                  color: selected
                      ? scheme.onPrimary
                      : scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 5),
              SukoonSeedDot(
                size: 5,
                color: selected ? scheme.tertiary : Colors.transparent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cover flow — 3D carousel
// ---------------------------------------------------------------------------

/// عنصر كوفر فلو بفن إجرائي من بذرته.
/// Cover-flow item with procedural art from its seed.
class SukoonCoverFlowItem {
  const SukoonCoverFlowItem({
    required this.title,
    this.subtitle,
    this.icon,
    this.seed = 0,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final int seed;
}

/// كاروسيل ثلاثي الأبعاد: البطاقة المركزية مواجهة والجانبية مائلة
/// بمنظور، مع سحب ونقر للانتقال ومؤشر بذور.
/// 3D cover-flow carousel: center card faces you, sides tilt in
/// perspective; swipe or tap a side card, seed-dot indicator below.
class SukoonCoverFlow extends StatefulWidget {
  const SukoonCoverFlow({
    super.key,
    required this.items,
    this.height = 300,
    this.initialIndex = 0,
    this.onChanged,
    this.onTap,
  });

  final List<SukoonCoverFlowItem> items;
  final double height;
  final int initialIndex;
  final ValueChanged<int>? onChanged;

  /// نقر البطاقة المركزية.
  final ValueChanged<int>? onTap;

  @override
  State<SukoonCoverFlow> createState() => _SukoonCoverFlowState();
}

class _SukoonCoverFlowState extends State<SukoonCoverFlow> {
  late final PageController _controller = PageController(
    viewportFraction: 0.62,
    initialPage: widget.initialIndex.clamp(0, widget.items.length - 1),
  );
  late int _index = widget.initialIndex.clamp(0, widget.items.length - 1);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.jumpToPage(index);
    } else {
      _controller.animateToPage(
        index,
        duration: SukoonMotion.travel,
        curve: SukoonMotion.travelCurve,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.items.length,
            onPageChanged: (int i) {
              setState(() => _index = i);
              widget.onChanged?.call(i);
            },
            itemBuilder: (BuildContext context, int index) {
              return AnimatedBuilder(
                animation: _controller,
                builder: (BuildContext context, Widget? child) {
                  double delta = 0;
                  if (_controller.hasClients &&
                      _controller.position.haveDimensions) {
                    delta = (_controller.page ?? _index.toDouble()) - index;
                  }
                  final double clamped = delta.clamp(-1.6, 1.6);
                  final bool rtl =
                      Directionality.of(context) == TextDirection.rtl;
                  final double angle = clamped * 0.62 * (rtl ? -1 : 1);
                  final double scale = 1 - clamped.abs() * 0.14;
                  return Transform(
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0016)
                      ..rotateY(angle)
                      ..scaleByDouble(scale, scale, 1, 1),
                    alignment: Alignment.center,
                    child: Opacity(
                      opacity: (1 - clamped.abs() * 0.32).clamp(0.35, 1.0),
                      child: child,
                    ),
                  );
                },
                child: GestureDetector(
                  onTap: () {
                    if (index == _index) {
                      widget.onTap?.call(index);
                    } else {
                      _goTo(index);
                    }
                  },
                  child: _CoverCard(item: widget.items[index]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: SukoonSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            for (int i = 0; i < widget.items.length; i++) ...<Widget>[
              AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : SukoonMotion.quick,
                width: i == _index ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == _index ? scheme.tertiary : scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              if (i < widget.items.length - 1) const SizedBox(width: 6),
            ],
          ],
        ),
      ],
    );
  }
}

class _CoverCard extends StatelessWidget {
  const _CoverCard({required this.item});

  final SukoonCoverFlowItem item;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double hueShift = (item.seed % 5) / 5;
    final Color top = Color.lerp(scheme.primary, scheme.tertiary, hueShift)!;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: _petal(),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[
            top,
            Color.lerp(top, scheme.primaryContainer, 0.45)!,
            scheme.tertiaryContainer,
          ],
        ),
        border: Border.all(color: scheme.tertiary.withValues(alpha: 0.55)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.16),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            top: -40,
            end: -40,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    Colors.white.withValues(alpha: 0.35),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(SukoonSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: _petal(SukoonRadius.md),
                      ),
                      child: Icon(
                        item.icon ?? Icons.spa_rounded,
                        color: Colors.white,
                        size: 27,
                      ),
                    ),
                    const Spacer(),
                    SukoonSeedDot(size: 9, color: scheme.tertiary),
                  ],
                ),
                const Spacer(),
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    height: 1.35,
                  ),
                ),
                if (item.subtitle != null) ...<Widget>[
                  const SizedBox(height: 5),
                  Text(
                    item.subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.88),
                      height: 1.6,
                    ),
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

// ---------------------------------------------------------------------------
// Orbit menu — radial expanding menu with spring
// ---------------------------------------------------------------------------

/// عنصر قائمة مدارية.
/// One orbit-menu item.
class SukoonOrbitItem {
  const SukoonOrbitItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// قائمة مدارية: زر بذرة مركزي تنبثق منه الأفعال شعاعيًا بحركة
/// نابضة متدرجة (Seed Bloom). اختيار عنصر يطويها افتراضيًا.
/// Orbit menu: a central seed button blooms actions out radially with
/// staggered spring motion; selecting collapses it by default.
class SukoonOrbitMenu extends StatefulWidget {
  const SukoonOrbitMenu({
    super.key,
    required this.items,
    this.centerIcon = Icons.add_rounded,
    this.radius = 92,
    this.initialExpanded = false,
    this.closeOnSelect = true,
    this.onSelected,
    this.onExpandedChanged,
    this.centerLabel = 'القائمة',
  });

  final List<SukoonOrbitItem> items;
  final IconData centerIcon;

  /// نصف قطر المدار بالبكسل.
  final double radius;
  final bool initialExpanded;
  final bool closeOnSelect;
  final ValueChanged<int>? onSelected;
  final ValueChanged<bool>? onExpandedChanged;
  final String centerLabel;

  @override
  State<SukoonOrbitMenu> createState() => _SukoonOrbitMenuState();
}

class _SukoonOrbitMenuState extends State<SukoonOrbitMenu>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SukoonMotion.settle,
    value: widget.initialExpanded ? 1 : 0,
  );
  late bool _expanded = widget.initialExpanded;

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setExpanded(bool value) {
    setState(() => _expanded = value);
    widget.onExpandedChanged?.call(value);
    if (_reduceMotion) {
      _controller.value = value ? 1 : 0;
    } else if (value) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double size = widget.radius * 2 + 76;
    return SizedBox(
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? _) {
          final int n = widget.items.length;
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              // Orbit guide ring, fading in with expansion.
              Opacity(
                opacity: _controller.value * 0.5,
                child: Container(
                  width: widget.radius * 2,
                  height: widget.radius * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: scheme.tertiary.withValues(alpha: 0.55),
                      width: 1.2,
                    ),
                  ),
                ),
              ),
              for (int i = 0; i < n; i++) _orbitItem(context, i, n),
              // Center seed button.
              Semantics(
                button: true,
                expanded: _expanded,
                label: widget.centerLabel,
                child: GestureDetector(
                  onTap: () => _setExpanded(!_expanded),
                  child: Transform.rotate(
                    angle: _controller.value * math.pi / 4,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.topStart,
                          end: AlignmentDirectional.bottomEnd,
                          colors: <Color>[scheme.primary, scheme.tertiary],
                        ),
                        borderRadius: _petal(SukoonRadius.lg),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(
                        widget.centerIcon,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                ),
              ),
              // Hint label under the center when collapsed.
              if (!_expanded)
                Positioned(
                  bottom: 2,
                  child: Text(
                    widget.centerLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _orbitItem(BuildContext context, int index, int count) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonOrbitItem item = widget.items[index];
    // Staggered spring: each item blooms a beat after the previous.
    final double start = count <= 1 ? 0 : index / count * 0.45;
    final double local = ((_controller.value - start) / (1 - start)).clamp(
      0.0,
      1.0,
    );
    final double t = SukoonMotion.bloomCurve.transform(local);
    final double angle = -math.pi / 2 + index * math.pi * 2 / count;
    final Offset offset = Offset(
      math.cos(angle) * widget.radius * t,
      math.sin(angle) * widget.radius * t,
    );
    return Transform.translate(
      offset: offset,
      child: Opacity(
        opacity: local.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: 0.4 + 0.6 * t.clamp(0.0, 1.15),
          child: Semantics(
            button: true,
            label: item.label,
            child: GestureDetector(
              onTap: _expanded
                  ? () {
                      widget.onSelected?.call(index);
                      if (widget.closeOnSelect) _setExpanded(false);
                    }
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLowest,
                      borderRadius: _petal(SukoonRadius.md),
                      border: Border.all(
                        color: scheme.tertiary.withValues(alpha: 0.65),
                        width: 1.3,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: scheme.shadow.withValues(alpha: 0.12),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(item.icon, color: scheme.primary, size: 25),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLowest.withValues(
                        alpha: 0.92,
                      ),
                      borderRadius: _petal(999),
                    ),
                    child: Text(
                      item.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// عيّنات مكانية جاهزة للتجربة بسطر واحد.
/// Ready spatial samples for one-line trials.
abstract final class SukoonSpatialSamples {
  static const List<SukoonDockItem> dockItems = <SukoonDockItem>[
    SukoonDockItem(icon: Icons.home_rounded, label: 'الرئيسية'),
    SukoonDockItem(icon: Icons.explore_rounded, label: 'اكتشف'),
    SukoonDockItem(icon: Icons.chat_bubble_rounded, label: 'المحادثات'),
    SukoonDockItem(icon: Icons.shopping_bag_rounded, label: 'المتجر'),
    SukoonDockItem(icon: Icons.person_rounded, label: 'حسابي'),
  ];

  static const List<SukoonOrbitItem> orbitItems = <SukoonOrbitItem>[
    SukoonOrbitItem(icon: Icons.photo_camera_rounded, label: 'صورة'),
    SukoonOrbitItem(icon: Icons.edit_note_rounded, label: 'ملاحظة'),
    SukoonOrbitItem(icon: Icons.mic_rounded, label: 'صوت'),
    SukoonOrbitItem(icon: Icons.location_on_rounded, label: 'موقع'),
    SukoonOrbitItem(icon: Icons.event_rounded, label: 'موعد'),
  ];

  static const List<SukoonCoverFlowItem> coverItems = <SukoonCoverFlowItem>[
    SukoonCoverFlowItem(
      title: 'حديقة الهدوء',
      subtitle: 'رواية قصيرة عن بذرة غيّرت حيًّا كاملًا',
      icon: Icons.menu_book_rounded,
      seed: 1,
    ),
    SukoonCoverFlowItem(
      title: 'تصميم بلا ضجيج',
      subtitle: 'دليل عملي للفخامة الهادئة في الواجهات',
      icon: Icons.spa_rounded,
      seed: 2,
    ),
    SukoonCoverFlowItem(
      title: 'ألوان المريمية والذهب',
      subtitle: 'هوية لونية عربية أولًا من الصفر',
      icon: Icons.palette_rounded,
      seed: 3,
    ),
    SukoonCoverFlowItem(
      title: 'حركة البذرة',
      subtitle: 'بصمة حركية لا تُشبه أحدًا',
      icon: Icons.auto_awesome_rounded,
      seed: 4,
    ),
  ];
}
