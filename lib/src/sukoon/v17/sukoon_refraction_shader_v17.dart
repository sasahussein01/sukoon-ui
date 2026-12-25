// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v17 — optional refraction shader with a safe fallback.
///
/// [SukoonRefractionGlass] paints the `glass_refraction.frag` shader
/// (calm wash bending near the petal edge) when the platform compiles
/// it, and silently falls back to the v15 frosted refraction surface
/// when it cannot — old GPUs, web without WebGL2, shader load errors,
/// or when the user prefers reduced transparency. Apps opt in per
/// surface; nothing in the default identity depends on the shader.
library;

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_refraction.dart';
import '../glass/sukoon_glass_tokens.dart';

/// Asset key of the v17 refraction shader.
const String sukoonRefractionShaderAsset =
    'packages/sukoon_ui/shaders/glass_refraction.frag';

/// Whether the refraction shader compiled on this device.
/// Resolved once, then cached for the process.
class SukoonRefractionShaderSupport {
  SukoonRefractionShaderSupport._();

  static Future<ui.FragmentProgram?>? _pending;
  static bool? _supported;

  /// True once a load attempt has succeeded; false after a failure;
  /// null before the first attempt completes.
  static bool? get supported => _supported;

  static Future<ui.FragmentProgram?> load() {
    return _pending ??= () async {
      try {
        final ui.FragmentProgram program = await ui.FragmentProgram.fromAsset(
          sukoonRefractionShaderAsset,
        );
        _supported = true;
        return program;
      } catch (_) {
        _supported = false;
        return null;
      }
    }();
  }

  /// Test hook: forget the cached result.
  static void resetForTest() {
    _pending = null;
    _supported = null;
  }
}

/// Glass surface with optional shader refraction.
///
/// [strength] 0–1 bends the wash near the edges. [enabled] lets apps
/// (or a performance policy) force the fallback. Reduced-transparency
/// accessibility settings always win over the shader.
class SukoonRefractionGlass extends StatefulWidget {
  const SukoonRefractionGlass({
    super.key,
    this.strength = 0.7,
    this.enabled = true,
    this.dark = false,
    this.radius = 28,
    this.padding = const EdgeInsets.all(18),
    this.animate = true,
    required this.child,
  });

  final double strength;
  final bool enabled;
  final bool dark;
  final double radius;
  final EdgeInsetsGeometry padding;
  final bool animate;
  final Widget child;

  @override
  State<SukoonRefractionGlass> createState() => _SukoonRefractionGlassState();
}

class _SukoonRefractionGlassState extends State<SukoonRefractionGlass>
    with SingleTickerProviderStateMixin {
  ui.FragmentProgram? _program;
  bool _failed = false;
  late final AnimationController _clock;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    );
    if (widget.enabled) _load();
  }

  Future<void> _load() async {
    final ui.FragmentProgram? program =
        await SukoonRefractionShaderSupport.load();
    if (!mounted) return;
    setState(() {
      _program = program;
      _failed = program == null;
    });
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceTransparency =
        MediaQuery.maybeOf(context)?.accessibleNavigation ?? false;
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final bool useShader =
        widget.enabled && !_failed && _program != null && !reduceTransparency;

    if (!useShader) {
      // Fallback: the proven v15 frosted refraction surface.
      return SukoonGlassRefraction(
        petal: true,
        seedDot: true,
        depthLevel: 2,
        tokens: SukoonGlassTokens(dark: widget.dark, radius: widget.radius),
        padding: widget.padding,
        child: widget.child,
      );
    }

    if (widget.animate && !reduceMotion && !_clock.isAnimating) {
      _clock.repeat();
    } else if ((!widget.animate || reduceMotion) && _clock.isAnimating) {
      _clock.stop();
    }

    final TextDirection dir = Directionality.of(context);
    return ClipRRect(
      borderRadius: sukoonGlassPetalRadius(widget.radius, dir),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _clock,
              builder: (BuildContext context, Widget? _) {
                return CustomPaint(
                  painter: _RefractionPainter(
                    program: _program!,
                    time: reduceMotion ? 0 : _clock.value * 24,
                    strength: widget.strength.clamp(0.0, 1.0),
                    dark: widget.dark,
                  ),
                );
              },
            ),
          ),
          Container(
            padding: widget.padding,
            decoration: BoxDecoration(
              borderRadius: sukoonGlassPetalRadius(widget.radius, dir),
              border: Border.all(
                color:
                    (widget.dark
                            ? const Color(0xFFFFFFFF)
                            : const Color(0xFF000000))
                        .withValues(alpha: widget.dark ? 0.14 : 0.07),
              ),
            ),
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

class _RefractionPainter extends CustomPainter {
  _RefractionPainter({
    required this.program,
    required this.time,
    required this.strength,
    required this.dark,
  });

  final ui.FragmentProgram program;
  final double time;
  final double strength;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final ui.FragmentShader shader = program.fragmentShader();
    final Color sage = dark ? const Color(0xFF33473A) : const Color(0xFFB9CDB4);
    final Color gold = dark ? const Color(0xFF6E5B36) : const Color(0xFFE3D2A8);
    final Color surface = dark
        ? const Color(0xFF171D18)
        : const Color(0xFFF4F1E6);
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time)
      ..setFloat(3, strength)
      ..setFloat(4, sage.r)
      ..setFloat(5, sage.g)
      ..setFloat(6, sage.b)
      ..setFloat(7, gold.r)
      ..setFloat(8, gold.g)
      ..setFloat(9, gold.b)
      ..setFloat(10, surface.r)
      ..setFloat(11, surface.g)
      ..setFloat(12, surface.b);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_RefractionPainter old) =>
      old.time != time ||
      old.strength != strength ||
      old.dark != dark ||
      old.program != program;
}
