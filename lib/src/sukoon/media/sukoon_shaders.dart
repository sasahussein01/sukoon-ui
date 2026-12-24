// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../app/sukoon_app.dart';
import '../sukoon_tokens.dart';

/// Sukoon Shaders — original GLSL backgrounds in the Sukoon identity.
///
/// Four calm, theme-colored fragment shaders ship with the package
/// (declared under `flutter: shaders:` in pubspec) and render through
/// [SukoonShaderBackground]:
///
/// * [SukoonShaderKind.auroraSilk] — silk ribbons of sage light.
/// * [SukoonShaderKind.liquidMetal] — domain-warped liquid metal.
/// * [SukoonShaderKind.grainGradient] — breathing gradient + film
///   grain; the quietest, made to sit behind text.
/// * [SukoonShaderKind.seedConstellation] — golden seeds twinkling
///   over deep teal night.
///
/// Every shader shares one uniform contract — `uSize`, `uTime`,
/// `uIntensity`, `uColorA/B/C` — so colors always come from the
/// active theme (primary / golden seed / deep surface) and the whole
/// family stays coordinated with presets and circadian shifts.
///
/// ```dart
/// SukoonShaderBackground(
///   kind: SukoonShaderKind.auroraSilk,
///   effectIntensity: adaptive.effectIntensity, // battery-aware
///   child: HomeContent(),
/// )
/// ```
///
/// When effects must rest — reduced motion, a low battery budget
/// ([SukoonShaderBackground.effectIntensity] below 0.35), or a shader
/// that fails to load — the widget renders a static theme gradient
/// instead. Content never depends on the GPU path succeeding.

/// The bundled Sukoon fragment shaders.
enum SukoonShaderKind {
  /// Flowing silk ribbons of sage-teal light with golden glow.
  auroraSilk('aurora_silk', 'شفق حريري'),

  /// Silvery-teal liquid metal with golden glints.
  liquidMetal('liquid_metal', 'معدن سائل'),

  /// Soft breathing gradient finished with fine film grain.
  grainGradient('grain_gradient', 'تدرّج حُبيبي'),

  /// Golden seeds twinkling over deep teal night.
  seedConstellation('seed_constellation', 'كوكبة البذور');

  const SukoonShaderKind(this.fileName, this.arabicLabel);

  /// Shader file stem under `lib/shaders/`.
  final String fileName;

  /// Arabic display name.
  final String arabicLabel;

  /// Asset key used with [ui.FragmentProgram.fromAsset].
  String get assetPath => 'packages/sukoon_ui/shaders/$fileName.frag';
}

/// An animated Sukoon shader background with a static-gradient
/// fallback. Sizes itself to its [child] (or to the available space
/// when childless), clips to [borderRadius], and pauses cleanly when
/// disposed or when effects are reduced.
class SukoonShaderBackground extends StatefulWidget {
  const SukoonShaderBackground({
    super.key,
    this.kind = SukoonShaderKind.auroraSilk,
    this.child,
    this.colors,
    this.intensity = 1.0,
    this.speed = 1.0,
    this.effectIntensity = 1.0,
    this.borderRadius = BorderRadius.zero,
  });

  /// Which shader to render.
  final SukoonShaderKind kind;

  /// Content above the background.
  final Widget? child;

  /// Optional explicit colors `[primary, seed, deep]`. Missing
  /// entries fall back to the theme; null uses the theme entirely
  /// (primary / tertiary seed / a deepened surface).
  final List<Color>? colors;

  /// Shader strength (0..1) passed as `uIntensity`.
  final double intensity;

  /// Animation speed multiplier (1 = designed pace).
  final double speed;

  /// Adaptive effect budget (0..1), e.g. from
  /// `SukoonAdaptiveController.effectIntensity`. Below 0.35 the
  /// static gradient renders instead of the shader; otherwise it
  /// scales [intensity].
  final double effectIntensity;

  /// Corner clipping for the background.
  final BorderRadius borderRadius;

  /// Below this [effectIntensity], the static fallback renders.
  static const double fallbackThreshold = 0.35;

  @override
  State<SukoonShaderBackground> createState() => _SukoonShaderBackgroundState();
}

class _SukoonShaderBackgroundState extends State<SukoonShaderBackground>
    with SingleTickerProviderStateMixin {
  ui.FragmentShader? _shader;
  bool _loadFailed = false;
  bool _loadStarted = false;
  late final Ticker _ticker;
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  Duration _lastElapsed = Duration.zero;

  bool get _effectsReduced =>
      widget.effectIntensity < SukoonShaderBackground.fallbackThreshold ||
      widget.intensity <= 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery is readable here; skip the GPU entirely when the
    // user asked the OS for reduced motion.
    if (!_loadStarted && !MediaQuery.disableAnimationsOf(context)) {
      _loadStarted = true;
      _load();
    }
    _syncTicker();
  }

  @override
  void didUpdateWidget(SukoonShaderBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kind != widget.kind) {
      _shader?.dispose();
      _shader = null;
      _loadFailed = false;
      _loadStarted = true;
      _load();
    }
    _syncTicker();
  }

  Future<void> _load() async {
    try {
      final ui.FragmentProgram program = await ui.FragmentProgram.fromAsset(
        widget.kind.assetPath,
      );
      if (!mounted) return;
      setState(() {
        _shader = program.fragmentShader();
      });
      _syncTicker();
    } catch (_) {
      // Missing asset, unsupported GPU, shader compile error — the
      // static gradient is the designed answer, not a crash.
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _onTick(Duration elapsed) {
    final double deltaSeconds =
        (elapsed - _lastElapsed).inMicroseconds /
        Duration.microsecondsPerSecond;
    _lastElapsed = elapsed;
    _time.value += deltaSeconds * widget.speed;
  }

  void _syncTicker() {
    final bool shouldRun =
        _shader != null &&
        !_effectsReduced &&
        mounted &&
        !MediaQuery.disableAnimationsOf(context);
    if (shouldRun && !_ticker.isActive) {
      _lastElapsed = Duration.zero;
      _ticker.start();
    } else if (!shouldRun && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    _shader?.dispose();
    super.dispose();
  }

  /// Theme-derived `[primary, seed, deep]` with explicit overrides.
  List<Color> _resolveColors(ColorScheme scheme) {
    final bool dark = scheme.brightness == Brightness.dark;
    final Color deep = dark
        ? scheme.surface
        : Color.alphaBlend(
            scheme.primary.withValues(alpha: 0.82),
            const Color(0xFF0A1F19),
          );
    final List<Color> themeColors = <Color>[
      scheme.primary,
      scheme.tertiary,
      deep,
    ];
    final List<Color>? explicit = widget.colors;
    if (explicit == null || explicit.isEmpty) return themeColors;
    return <Color>[
      for (int i = 0; i < 3; i++)
        i < explicit.length ? explicit[i] : themeColors[i],
    ];
  }

  Widget _fallback(List<Color> colors) {
    return DecoratedBox(
      key: const ValueKey<String>('sukoonShaderFallback'),
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius,
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[
            Color.alphaBlend(colors[0].withValues(alpha: 0.55), colors[2]),
            colors[2],
            Color.alphaBlend(colors[1].withValues(alpha: 0.35), colors[2]),
          ],
          stops: const <double>[0, 0.55, 1],
        ),
      ),
      child: const SizedBox.expand(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<Color> colors = _resolveColors(scheme);
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    final ui.FragmentShader? shader = _shader;
    final bool useShader =
        shader != null && !_loadFailed && !_effectsReduced && !reducedMotion;

    final Widget background = useShader
        ? CustomPaint(
            key: const ValueKey<String>('sukoonShaderCanvas'),
            painter: _SukoonShaderPainter(
              shader: shader,
              time: _time,
              intensity: (widget.intensity * widget.effectIntensity).clamp(
                0.0,
                1.0,
              ),
              colors: colors,
            ),
            child: const SizedBox.expand(),
          )
        : _fallback(colors);

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: background),
          if (widget.child != null) widget.child!,
        ],
      ),
    );
  }
}

/// Paints the fragment shader, repainting on every time tick without
/// rebuilding the widget tree. Uniform indices follow the shared
/// declaration order in the `.frag` files: uSize (2 floats), uTime,
/// uIntensity, then uColorA/B/C (3 floats each).
class _SukoonShaderPainter extends CustomPainter {
  _SukoonShaderPainter({
    required this.shader,
    required this.time,
    required this.intensity,
    required this.colors,
  }) : super(repaint: time);

  final ui.FragmentShader shader;
  final ValueNotifier<double> time;
  final double intensity;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time.value)
      ..setFloat(3, intensity);
    for (int i = 0; i < 3; i++) {
      final Color color = colors[i];
      shader
        ..setFloat(4 + i * 3, color.r)
        ..setFloat(5 + i * 3, color.g)
        ..setFloat(6 + i * 3, color.b);
    }
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_SukoonShaderPainter oldDelegate) =>
      oldDelegate.shader != shader ||
      oldDelegate.intensity != intensity ||
      oldDelegate.colors != colors;
}

/// Petal-radius convenience so shader cards match Sukoon surfaces:
/// `SukoonShaderBackground(borderRadius: SukoonShaderRadius.petal)`.
abstract final class SukoonShaderRadius {
  /// The signature petal corners as a fixed [BorderRadius].
  static const BorderRadius petal = SukoonRadius.petalFixed;

  /// Small petal corners for compact shader cards.
  static const BorderRadius petalSmall = SukoonRadius.petalSmallFixed;
}
