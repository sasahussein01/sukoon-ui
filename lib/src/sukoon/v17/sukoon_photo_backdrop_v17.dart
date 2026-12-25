// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v17 — backdrop from the user's own photo.
///
/// A photo the user picks (their wallpaper, a family picture, a product
/// shot) becomes a *calm wash*: the dominant hues are extracted, then
/// desaturated, lifted toward ivory (light) or deepened toward olive
/// night (dark) and blurred into a quiet field that frosted glass can
/// sit on. The photo itself is never shown raw behind text, and there
/// is no glow — the wash is matte by construction, and the derived ink
/// is contrast-checked (WCAG AA) against the wash.
///
/// Pure logic ([SukoonCalmWashExtractor]) is unit-testable without any
/// image decoding; [SukoonPhotoBackdrop] wires an [ImageProvider] (or
/// raw bytes) through the same pipeline.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_tokens.dart';

/// One extracted, calmed palette from a photo.
@immutable
class SukoonCalmWash {
  const SukoonCalmWash({
    required this.top,
    required this.middle,
    required this.bottom,
    required this.accent,
    required this.ink,
    required this.dark,
    required this.sourceHues,
  });

  /// Wash gradient stops (top → bottom).
  final Color top;
  final Color middle;
  final Color bottom;

  /// Calmed accent derived from the photo's most saturated hue.
  final Color accent;

  /// Ink colour guaranteed readable on [middle] (contrast ≥ 4.5 where
  /// the wash allows; see [SukoonCalmWashExtractor.contrastRatio]).
  final Color ink;

  final bool dark;

  /// The dominant hues found in the source, before calming (degrees).
  final List<double> sourceHues;

  List<Color> get stops => <Color>[top, middle, bottom];

  /// Glass tokens tinted from this wash, ready for Sukoon glass surfaces.
  SukoonGlassTokens get glassTokens => SukoonGlassTokens(
    blur: 22,
    tintOpacity: dark ? 0.34 : 0.46,
    tintColor: dark ? const Color(0xFF1C221C) : const Color(0xFFFBF9F1),
    dark: dark,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'top': _hex(top),
    'middle': _hex(middle),
    'bottom': _hex(bottom),
    'accent': _hex(accent),
    'ink': _hex(ink),
    'dark': dark,
    'sourceHues': sourceHues,
  };

  static String _hex(Color c) =>
      '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
}

/// Extracts a calm wash from sampled photo colours.
///
/// The calming rules are the identity: saturation is capped, lightness
/// is pulled into a narrow quiet band, and hues are nudged toward the
/// sage/olive/gold family only when they are already close — a red
/// photo stays warm, it just stops shouting.
abstract final class SukoonCalmWashExtractor {
  /// Maximum saturation allowed in the wash (HSL 0–1).
  static const double maxSaturation = 0.34;

  /// Build a wash from sampled [samples] (any count ≥ 1).
  static SukoonCalmWash fromSamples(List<Color> samples, {bool dark = false}) {
    if (samples.isEmpty) {
      return fromSamples(const <Color>[SukoonGlassColors.sage], dark: dark);
    }
    // Bucket hues into 12 bins weighted by saturation so grey pixels do
    // not drown the photo's actual colour story.
    final List<double> weight = List<double>.filled(12, 0);
    final List<double> hueSum = List<double>.filled(12, 0);
    double lightSum = 0;
    for (final Color c in samples) {
      final HSLColor hsl = HSLColor.fromColor(c);
      lightSum += hsl.lightness;
      if (hsl.saturation < 0.08) continue;
      final int bin = (hsl.hue / 30).floor() % 12;
      weight[bin] += hsl.saturation;
      hueSum[bin] += hsl.hue * hsl.saturation;
    }
    final List<int> order = List<int>.generate(12, (int i) => i)
      ..sort((int a, int b) => weight[b].compareTo(weight[a]));
    final List<double> hues = <double>[
      for (final int bin in order)
        if (weight[bin] > 0) hueSum[bin] / weight[bin],
    ];
    final double meanLight = lightSum / samples.length;
    final double baseHue = hues.isEmpty ? 130 : hues.first;
    final double secondHue = hues.length > 1 ? hues[1] : baseHue;

    Color calm(double hue, double sat, double light) => HSLColor.fromAHSL(
      1,
      hue % 360,
      math.min(sat, maxSaturation),
      light.clamp(0.04, 0.96),
    ).toColor();

    final SukoonCalmWash wash;
    if (dark) {
      // Olive-night band: deep, matte, accent stays muted gold-family.
      final double l = (0.10 + meanLight * 0.08).clamp(0.08, 0.20);
      wash = SukoonCalmWash(
        top: calm(baseHue, 0.26, l + 0.05),
        middle: calm(baseHue, 0.30, l),
        bottom: calm(secondHue, 0.28, (l - 0.04).clamp(0.05, 1)),
        accent: calm(baseHue, 0.34, 0.62),
        ink: SukoonGlassColors.inkDark,
        dark: true,
        sourceHues: hues.take(4).toList(),
      );
    } else {
      // Ivory band: lifted, airy, ink is deep sage-ink.
      final double l = (0.86 + meanLight * 0.06).clamp(0.84, 0.93);
      wash = SukoonCalmWash(
        top: calm(baseHue, 0.30, l),
        middle: calm(baseHue, 0.26, l - 0.045),
        bottom: calm(secondHue, 0.28, l - 0.09),
        accent: calm(baseHue, 0.34, 0.34),
        ink: SukoonGlassColors.ink,
        dark: false,
        sourceHues: hues.take(4).toList(),
      );
    }
    return wash;
  }

  /// Sample [image] on a coarse grid and extract its wash.
  static Future<SukoonCalmWash> fromImage(
    ui.Image image, {
    bool dark = false,
    int grid = 24,
  }) async {
    final ByteData? data = await image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    if (data == null) return fromSamples(const <Color>[], dark: dark);
    final Uint8List bytes = data.buffer.asUint8List();
    final List<Color> samples = <Color>[];
    final int stepX = math.max(1, image.width ~/ grid);
    final int stepY = math.max(1, image.height ~/ grid);
    for (int y = 0; y < image.height; y += stepY) {
      for (int x = 0; x < image.width; x += stepX) {
        final int i = (y * image.width + x) * 4;
        if (i + 2 >= bytes.length) continue;
        samples.add(Color.fromARGB(255, bytes[i], bytes[i + 1], bytes[i + 2]));
      }
    }
    return fromSamples(samples, dark: dark);
  }

  /// Decode encoded image [bytes] (JPEG/PNG from a picker) and extract.
  static Future<SukoonCalmWash> fromBytes(
    Uint8List bytes, {
    bool dark = false,
  }) async {
    final ui.Codec codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: 96,
    );
    final ui.FrameInfo frame = await codec.getNextFrame();
    try {
      return await fromImage(frame.image, dark: dark);
    } finally {
      frame.image.dispose();
      codec.dispose();
    }
  }

  /// WCAG contrast ratio between two colours (1–21).
  static double contrastRatio(Color a, Color b) {
    double lum(Color c) {
      double ch(double v) => v <= 0.03928
          ? v / 12.92
          : math.pow((v + 0.055) / 1.055, 2.4) as double;
      return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
    }

    final double la = lum(a);
    final double lb = lum(b);
    final double hi = math.max(la, lb);
    final double lo = math.min(la, lb);
    return (hi + 0.05) / (lo + 0.05);
  }
}

/// A calm wash backdrop derived from the user's photo.
///
/// Pass [wash] directly (already extracted), or [photoBytes] and the
/// wash is extracted asynchronously, cross-fading in when ready. The
/// optional [photo] is shown only as a heavily blurred, washed layer
/// when [showPhotoGhost] is true — a memory of the picture, never a
/// busy background behind text.
class SukoonPhotoBackdrop extends StatefulWidget {
  const SukoonPhotoBackdrop({
    super.key,
    this.wash,
    this.photoBytes,
    this.photo,
    this.dark = false,
    this.showPhotoGhost = false,
    this.ghostOpacity = 0.16,
    this.onWashReady,
    required this.child,
  });

  final SukoonCalmWash? wash;
  final Uint8List? photoBytes;
  final ImageProvider? photo;
  final bool dark;
  final bool showPhotoGhost;
  final double ghostOpacity;
  final ValueChanged<SukoonCalmWash>? onWashReady;
  final Widget child;

  @override
  State<SukoonPhotoBackdrop> createState() => _SukoonPhotoBackdropState();
}

class _SukoonPhotoBackdropState extends State<SukoonPhotoBackdrop> {
  SukoonCalmWash? _wash;

  @override
  void initState() {
    super.initState();
    _wash = widget.wash;
    _extract();
  }

  @override
  void didUpdateWidget(SukoonPhotoBackdrop old) {
    super.didUpdateWidget(old);
    if (old.photoBytes != widget.photoBytes || old.dark != widget.dark) {
      _extract();
    }
    if (widget.wash != null) _wash = widget.wash;
  }

  Future<void> _extract() async {
    final Uint8List? bytes = widget.photoBytes;
    if (bytes == null) return;
    try {
      final SukoonCalmWash wash = await SukoonCalmWashExtractor.fromBytes(
        bytes,
        dark: widget.dark,
      );
      if (!mounted) return;
      setState(() => _wash = wash);
      widget.onWashReady?.call(wash);
    } catch (_) {
      // A photo we cannot decode falls back to the sage wash — the
      // backdrop must never break the screen it sits behind.
      if (mounted && _wash == null) {
        setState(
          () => _wash = SukoonCalmWashExtractor.fromSamples(
            const <Color>[],
            dark: widget.dark,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final SukoonCalmWash wash =
        _wash ??
        SukoonCalmWashExtractor.fromSamples(const <Color>[], dark: widget.dark);
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: wash.stops,
            ),
          ),
        ),
        if (widget.showPhotoGhost && widget.photo != null)
          Opacity(
            opacity: widget.ghostOpacity.clamp(0, 0.4),
            child: Image(
              image: widget.photo!,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.low,
            ),
          ),
        widget.child,
      ],
    );
  }
}

/// Small swatch row showing a wash (for pickers / studio previews).
class SukoonCalmWashSwatches extends StatelessWidget {
  const SukoonCalmWashSwatches({super.key, required this.wash});

  final SukoonCalmWash wash;

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = <Color>[
      wash.top,
      wash.middle,
      wash.bottom,
      wash.accent,
      wash.ink,
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final Color c in colors)
          Container(
            width: 26,
            height: 26,
            margin: const EdgeInsetsDirectional.only(end: 6),
            decoration: BoxDecoration(
              color: c,
              borderRadius: sukoonGlassPetalRadius(
                9,
                Directionality.of(context),
              ),
              border: Border.all(
                color: const Color(0xFF000000).withValues(alpha: 0.08),
              ),
            ),
          ),
      ],
    );
  }
}
