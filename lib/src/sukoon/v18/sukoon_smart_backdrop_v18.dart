// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v18 — smart photo backdrop.
///
/// v17 turned a photo into a calm wash. v18 *reads* the photo first:
/// [SukoonPhotoAnalyzer] works on raw RGBA pixels with no dependencies
/// (quantized dominant colours, WCAG luminance, and a calmest-region
/// finder that scores grid cells by luminance variance + saturation),
/// and [SukoonSmartBackdrop] crops the photo toward that calm region,
/// lays the v17 calm wash over it, tints it by time of day
/// ([SukoonDayPhase]) and adds a readability scrim sized from the
/// measured luminance. Matte throughout — no glow, ever. Without a
/// photo it falls back to a procedural gradient from the wash palette.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_tokens.dart';
import '../v17/sukoon_photo_backdrop_v17.dart';

/// Which ink reads best on the analysed backdrop.
enum SukoonTextTone {
  /// Deep sage-ink text (bright backdrop).
  darkInk(SukoonGlassColors.ink),

  /// Ivory text (deep backdrop).
  lightInk(SukoonGlassColors.inkDark);

  const SukoonTextTone(this.color);

  /// The ink colour for this tone.
  final Color color;
}

/// Time-of-day phases that tint the backdrop wash.
///
/// The wash is deliberately quiet: dawn warms, noon nearly disappears,
/// golden hour ambers, dusk mutes toward plum-olive and night deepens
/// toward olive-blue. [washAt] interpolates smoothly between phase
/// anchors so the backdrop never jumps when the phase flips.
enum SukoonDayPhase {
  dawn('فجر', Color(0xFFE8C9A8), 0.18, 6.25),
  morning('صباح', Color(0xFFF2E3BC), 0.10, 9),
  noon('ظهر', Color(0xFFF7F3E8), 0.05, 13),
  golden('ذهبي', Color(0xFFE3B26E), 0.20, 16.5),
  dusk('غسق', Color(0xFF7A6A72), 0.24, 19),
  night('ليل', Color(0xFF1E2A33), 0.34, 23);

  const SukoonDayPhase(
    this.arabicLabel,
    this.washColor,
    this.washOpacity,
    this._anchorHour,
  );

  /// Arabic label for studio / demo UI.
  final String arabicLabel;

  /// Matte wash colour for this phase (alpha applied separately).
  final Color washColor;

  /// Wash strength for this phase (0–1).
  final double washOpacity;

  /// Hour of day this phase's wash is centred on (for interpolation).
  final double _anchorHour;

  /// Phase for a fractional [hour] of day (0–24).
  static SukoonDayPhase fromHour(double hour) {
    final double h = hour % 24;
    if (h >= 5 && h < 7.5) return SukoonDayPhase.dawn;
    if (h >= 7.5 && h < 11) return SukoonDayPhase.morning;
    if (h >= 11 && h < 15) return SukoonDayPhase.noon;
    if (h >= 15 && h < 18) return SukoonDayPhase.golden;
    if (h >= 18 && h < 20) return SukoonDayPhase.dusk;
    return SukoonDayPhase.night;
  }

  /// Phase for a local [time].
  static SukoonDayPhase fromDateTime(DateTime time) =>
      fromHour(time.hour + time.minute / 60);

  /// Smoothly interpolated wash for [time]: colour and opacity are
  /// blended between the neighbouring phase anchors (circularly across
  /// midnight) with a smoothstep curve.
  static SukoonDayWash washAt(DateTime time) {
    final double h = time.hour + time.minute / 60 + time.second / 3600;
    // Anchors sorted by hour, duplicated ±24h so midnight wraps cleanly.
    final List<(double, SukoonDayPhase)> anchors =
        <(double, SukoonDayPhase)>[
          for (final SukoonDayPhase p in SukoonDayPhase.values)
            (p._anchorHour - 24, p),
          for (final SukoonDayPhase p in SukoonDayPhase.values)
            (p._anchorHour, p),
          for (final SukoonDayPhase p in SukoonDayPhase.values)
            (p._anchorHour + 24, p),
        ]..sort(
          ((double, SukoonDayPhase) a, (double, SukoonDayPhase) b) =>
              a.$1.compareTo(b.$1),
        );
    for (int i = 0; i + 1 < anchors.length; i++) {
      final (double h0, SukoonDayPhase p0) = anchors[i];
      final (double h1, SukoonDayPhase p1) = anchors[i + 1];
      if (h >= h0 && h < h1) {
        final double raw = (h - h0) / (h1 - h0);
        final double t = raw * raw * (3 - 2 * raw); // smoothstep
        return SukoonDayWash(
          phase: fromHour(h),
          color: Color.lerp(p0.washColor, p1.washColor, t)!,
          opacity: ui.lerpDouble(p0.washOpacity, p1.washOpacity, t)!,
        );
      }
    }
    final SukoonDayPhase phase = fromHour(h);
    return SukoonDayWash(
      phase: phase,
      color: phase.washColor,
      opacity: phase.washOpacity,
    );
  }
}

/// A resolved time-of-day wash (see [SukoonDayPhase.washAt]).
@immutable
class SukoonDayWash {
  const SukoonDayWash({
    required this.phase,
    required this.color,
    required this.opacity,
  });

  final SukoonDayPhase phase;
  final Color color;
  final double opacity;

  /// [color] at [opacity], ready to paint as an overlay.
  Color get effectiveColor => color.withValues(alpha: opacity.clamp(0, 1));
}

/// One quantized dominant colour from a photo.
@immutable
class SukoonDominantColor {
  const SukoonDominantColor({
    required this.color,
    required this.share,
    required this.count,
  });

  /// Average colour of the quantization bucket.
  final Color color;

  /// Fraction of sampled pixels in this bucket (0–1).
  final double share;

  /// Sampled pixel count in this bucket.
  final int count;
}

/// The result of [SukoonPhotoAnalyzer.analyze].
@immutable
class SukoonPhotoAnalysis {
  const SukoonPhotoAnalysis({
    required this.width,
    required this.height,
    required this.sampleCount,
    required this.dominantColors,
    required this.averageColor,
    required this.averageLuminance,
    required this.calmRegion,
    required this.calmScore,
    required this.calmAverageColor,
    required this.calmLuminance,
    required this.suggestedTextTone,
  });

  final int width;
  final int height;

  /// Pixels actually sampled (stride-capped for large photos).
  final int sampleCount;

  /// Dominant colours, largest share first.
  final List<SukoonDominantColor> dominantColors;

  /// Mean colour of the whole photo.
  final Color averageColor;

  /// Mean WCAG relative luminance of the whole photo (0–1).
  final double averageLuminance;

  /// Calmest grid cell, normalized to 0–1 image coordinates
  /// (physical left/top origin, independent of text direction).
  final Rect calmRegion;

  /// Calm score of [calmRegion]; lower is calmer (0 = perfectly flat
  /// and desaturated).
  final double calmScore;

  /// Mean colour inside [calmRegion] — where text will sit.
  final Color calmAverageColor;

  /// Mean WCAG relative luminance inside [calmRegion] (0–1).
  final double calmLuminance;

  /// Ink tone with the better WCAG contrast on [calmAverageColor].
  final SukoonTextTone suggestedTextTone;

  /// Suggested ink colour (see [suggestedTextTone]).
  Color get suggestedInk => suggestedTextTone.color;

  /// Whether the calm region is deep enough to want ivory text.
  bool get isDarkBackdrop => suggestedTextTone == SukoonTextTone.lightInk;

  /// [Alignment] of the calm region's centre, for `BoxFit.cover`
  /// cropping that keeps the calm area in frame.
  Alignment get calmAlignment => Alignment(
    (calmRegion.center.dx * 2 - 1).clamp(-1, 1),
    (calmRegion.center.dy * 2 - 1).clamp(-1, 1),
  );

  /// Contrast of the suggested ink on the calm region (1–21).
  double get inkContrast =>
      SukoonCalmWashExtractor.contrastRatio(suggestedInk, calmAverageColor);

  /// Scrim colour that protects the suggested ink: black under ivory
  /// text, white under deep ink.
  Color get scrimColor =>
      isDarkBackdrop ? const Color(0xFF000000) : const Color(0xFFFFFFFF);

  /// Scrim strength derived from measured contrast: barely there when
  /// the calm region already reads well, firmer for mid-tone photos
  /// where neither ink wins by much. Always matte, never a glow.
  double get scrimOpacity =>
      (0.55 - inkContrast * 0.06).clamp(0.06, 0.45).toDouble();

  /// Dominant colours as a plain palette (for theme derivation).
  List<Color> get palette => <Color>[
    for (final SukoonDominantColor d in dominantColors) d.color,
  ];

  /// The v17 calm wash derived from this photo's dominant colours.
  SukoonCalmWash calmWash({bool dark = false}) =>
      SukoonCalmWashExtractor.fromSamples(palette, dark: dark);

  Map<String, Object?> toJson() => <String, Object?>{
    'width': width,
    'height': height,
    'sampleCount': sampleCount,
    'dominantColors': <Map<String, Object?>>[
      for (final SukoonDominantColor d in dominantColors)
        <String, Object?>{
          'color': _hex(d.color),
          'share': d.share,
          'count': d.count,
        },
    ],
    'averageColor': _hex(averageColor),
    'averageLuminance': averageLuminance,
    'calmRegion': <String, Object?>{
      'left': calmRegion.left,
      'top': calmRegion.top,
      'width': calmRegion.width,
      'height': calmRegion.height,
    },
    'calmScore': calmScore,
    'calmAverageColor': _hex(calmAverageColor),
    'calmLuminance': calmLuminance,
    'suggestedTextTone': suggestedTextTone.name,
    'scrimOpacity': scrimOpacity,
  };

  static String _hex(Color c) =>
      '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
}

/// Pure-Dart photo analysis from raw RGBA pixels. No dependencies, no
/// decoding: feed it `ImageByteFormat.rawRgba` bytes (see [fromImage]
/// / [fromBytes] helpers) or any synthetic buffer in tests.
abstract final class SukoonPhotoAnalyzer {
  /// Largest sampled dimension; bigger photos are stride-sampled so
  /// analysis stays fast and deterministic.
  static const int maxSampleDimension = 192;

  /// WCAG relative luminance of one sRGB colour (0–1).
  static double relativeLuminance(Color c) =>
      0.2126 * _linear(c.r) + 0.7152 * _linear(c.g) + 0.0722 * _linear(c.b);

  static double _linear(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4) as double;

  // Precomputed sRGB linearization for byte channels.
  static final List<double> _linearTable = List<double>.generate(
    256,
    (int i) => _linear(i / 255),
  );

  /// Analyse raw RGBA [pixels] (4 bytes per pixel, row-major) of a
  /// [width]×[height] image.
  ///
  /// Dominant colours come from per-channel quantization
  /// ([quantizeBits] bits kept per channel; bucket colour is the true
  /// average of its pixels). The calm region is the [gridColumns]×
  /// [gridRows] cell with the lowest score
  /// `0.72·min(1, 6·luminanceVariance) + 0.28·meanSaturation` —
  /// flat and desaturated wins; ties resolve toward the top-start.
  /// Fully transparent pixels are ignored.
  static SukoonPhotoAnalysis analyze(
    Uint8List pixels,
    int width,
    int height, {
    int maxDominant = 6,
    int gridColumns = 4,
    int gridRows = 4,
    int quantizeBits = 4,
  }) {
    if (width <= 0 || height <= 0) {
      throw ArgumentError('width/height must be positive: ${width}x$height');
    }
    if (pixels.length < width * height * 4) {
      throw ArgumentError(
        'pixels too short: ${pixels.length} bytes for ${width}x$height RGBA',
      );
    }
    if (gridColumns <= 0 || gridRows <= 0 || maxDominant <= 0) {
      throw ArgumentError('grid/maxDominant must be positive');
    }
    final int bits = quantizeBits.clamp(1, 8);
    final int shift = 8 - bits;
    final int stride = math.max(
      1,
      (math.max(width, height) / maxSampleDimension).ceil(),
    );

    // Quantization buckets: key -> [count, sumR, sumG, sumB].
    final Map<int, List<int>> buckets = <int, List<int>>{};
    // Per-cell accumulators.
    final int cellCount = gridColumns * gridRows;
    final List<int> cellN = List<int>.filled(cellCount, 0);
    final List<double> cellLum = List<double>.filled(cellCount, 0);
    final List<double> cellLumSq = List<double>.filled(cellCount, 0);
    final List<double> cellSat = List<double>.filled(cellCount, 0);
    final List<int> cellR = List<int>.filled(cellCount, 0);
    final List<int> cellG = List<int>.filled(cellCount, 0);
    final List<int> cellB = List<int>.filled(cellCount, 0);

    int samples = 0;
    int sumR = 0;
    int sumG = 0;
    int sumB = 0;
    double sumLum = 0;

    for (int y = 0; y < height; y += stride) {
      final int cellY = math.min(gridRows - 1, y * gridRows ~/ height);
      for (int x = 0; x < width; x += stride) {
        final int i = (y * width + x) * 4;
        if (pixels[i + 3] < 16) continue; // transparent: not backdrop
        final int r = pixels[i];
        final int g = pixels[i + 1];
        final int b = pixels[i + 2];
        samples++;
        sumR += r;
        sumG += g;
        sumB += b;
        final double lum =
            0.2126 * _linearTable[r] +
            0.7152 * _linearTable[g] +
            0.0722 * _linearTable[b];
        sumLum += lum;

        final int key =
            ((r >> shift) << (bits * 2)) |
            ((g >> shift) << bits) |
            (b >> shift);
        final List<int> bucket = buckets.putIfAbsent(
          key,
          () => <int>[0, 0, 0, 0],
        );
        bucket[0]++;
        bucket[1] += r;
        bucket[2] += g;
        bucket[3] += b;

        final int cellX = math.min(gridColumns - 1, x * gridColumns ~/ width);
        final int cell = cellY * gridColumns + cellX;
        final int mx = math.max(r, math.max(g, b));
        final int mn = math.min(r, math.min(g, b));
        final double saturation = mx == 0 ? 0 : (mx - mn) / mx;
        cellN[cell]++;
        cellLum[cell] += lum;
        cellLumSq[cell] += lum * lum;
        cellSat[cell] += saturation;
        cellR[cell] += r;
        cellG[cell] += g;
        cellB[cell] += b;
      }
    }
    if (samples == 0) {
      throw ArgumentError('no opaque pixels to analyse');
    }

    final List<MapEntry<int, List<int>>> sorted = buckets.entries.toList()
      ..sort((MapEntry<int, List<int>> a, MapEntry<int, List<int>> b) {
        final int byCount = b.value[0].compareTo(a.value[0]);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    final List<SukoonDominantColor> dominant = <SukoonDominantColor>[
      for (final MapEntry<int, List<int>> e in sorted.take(maxDominant))
        SukoonDominantColor(
          color: Color.fromARGB(
            255,
            (e.value[1] / e.value[0]).round(),
            (e.value[2] / e.value[0]).round(),
            (e.value[3] / e.value[0]).round(),
          ),
          share: e.value[0] / samples,
          count: e.value[0],
        ),
    ];

    int bestCell = 0;
    double bestScore = double.infinity;
    for (int cell = 0; cell < cellCount; cell++) {
      if (cellN[cell] == 0) continue;
      final double mean = cellLum[cell] / cellN[cell];
      final double variance = math.max(
        0,
        cellLumSq[cell] / cellN[cell] - mean * mean,
      );
      final double score =
          0.72 * math.min(1, variance * 6) +
          0.28 * (cellSat[cell] / cellN[cell]);
      if (score < bestScore - 1e-9) {
        bestScore = score;
        bestCell = cell;
      }
    }
    final int bestX = bestCell % gridColumns;
    final int bestY = bestCell ~/ gridColumns;
    final int bn = math.max(1, cellN[bestCell]);
    final Color calmAverage = Color.fromARGB(
      255,
      (cellR[bestCell] / bn).round(),
      (cellG[bestCell] / bn).round(),
      (cellB[bestCell] / bn).round(),
    );
    final double darkContrast = SukoonCalmWashExtractor.contrastRatio(
      SukoonTextTone.darkInk.color,
      calmAverage,
    );
    final double lightContrast = SukoonCalmWashExtractor.contrastRatio(
      SukoonTextTone.lightInk.color,
      calmAverage,
    );

    return SukoonPhotoAnalysis(
      width: width,
      height: height,
      sampleCount: samples,
      dominantColors: dominant,
      averageColor: Color.fromARGB(
        255,
        (sumR / samples).round(),
        (sumG / samples).round(),
        (sumB / samples).round(),
      ),
      averageLuminance: sumLum / samples,
      calmRegion: Rect.fromLTWH(
        bestX / gridColumns,
        bestY / gridRows,
        1 / gridColumns,
        1 / gridRows,
      ),
      calmScore: bestScore,
      calmAverageColor: calmAverage,
      calmLuminance: cellLum[bestCell] / bn,
      suggestedTextTone: darkContrast >= lightContrast
          ? SukoonTextTone.darkInk
          : SukoonTextTone.lightInk,
    );
  }

  /// Analyse a decoded [image] via its raw RGBA bytes.
  static Future<SukoonPhotoAnalysis> fromImage(ui.Image image) async {
    final ByteData? data = await image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    if (data == null) {
      throw StateError('could not read raw RGBA from image');
    }
    return analyze(data.buffer.asUint8List(), image.width, image.height);
  }

  /// Decode encoded image [bytes] (JPEG/PNG from a picker), downscaled,
  /// and analyse it. Pair the result with the same bytes shown through
  /// a `MemoryImage` in [SukoonSmartBackdrop].
  static Future<SukoonPhotoAnalysis> fromBytes(Uint8List bytes) async {
    final ui.Codec codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: maxSampleDimension,
    );
    final ui.FrameInfo frame = await codec.getNextFrame();
    try {
      return await fromImage(frame.image);
    } finally {
      frame.image.dispose();
      codec.dispose();
    }
  }
}

/// A photo backdrop that knows where its calm area is.
///
/// Layers, bottom to top: calm-wash gradient → photo cropped toward
/// the analysed calm region (or a procedural matte gradient when no
/// [image] is given) → calm wash overlay → time-of-day wash →
/// readability scrim → [child]. Every transition cross-fades; reduced
/// motion is respected. Text placed in [child] should use
/// `analysis.suggestedInk` (or the wash ink when unanalysed).
class SukoonSmartBackdrop extends StatelessWidget {
  const SukoonSmartBackdrop({
    super.key,
    this.image,
    this.analysis,
    this.wash,
    this.palette,
    this.dark = false,
    this.useDayWash = true,
    this.now,
    this.dayWashStrength = 1,
    this.cropZoom = 1.12,
    this.washOverlayOpacity = 0.38,
    this.showScrim = true,
    required this.child,
  });

  /// The photo. Null → procedural gradient from [palette]/[wash].
  final ImageProvider? image;

  /// Analysis of [image]; drives crop alignment, scrim and wash.
  final SukoonPhotoAnalysis? analysis;

  /// Explicit calm wash; overrides the one derived from [analysis]
  /// or [palette].
  final SukoonCalmWash? wash;

  /// Palette for the procedural fallback / derived wash.
  final List<Color>? palette;

  final bool dark;

  /// Tint by time of day (see [SukoonDayPhase.washAt]).
  final bool useDayWash;

  /// Clock override for demos/tests; defaults to `DateTime.now()`.
  /// Rebuild with a fresh value (e.g. every minute) and the wash
  /// cross-fades smoothly.
  final DateTime? now;

  /// Multiplier on the day-wash opacity (0–1.5).
  final double dayWashStrength;

  /// Extra crop zoom toward the calm region (1 = plain cover).
  final double cropZoom;

  /// Strength of the calm-wash overlay above the photo.
  final double washOverlayOpacity;

  /// Paint the luminance-derived readability scrim.
  final bool showScrim;

  final Widget child;

  SukoonCalmWash get _wash =>
      wash ??
      (analysis != null
          ? analysis!.calmWash(dark: dark)
          : SukoonCalmWashExtractor.fromSamples(
              palette ?? const <Color>[],
              dark: dark,
            ));

  @override
  Widget build(BuildContext context) {
    final SukoonCalmWash resolvedWash = _wash;
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final Duration fade = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 800);
    final Alignment alignment = analysis?.calmAlignment ?? Alignment.center;
    final SukoonDayWash dayWash = SukoonDayPhase.washAt(now ?? DateTime.now());
    final Color scrimColor =
        analysis?.scrimColor ??
        (dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF));
    final double scrimOpacity = analysis?.scrimOpacity ?? 0.12;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ExcludeSemantics(
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              // Base calm wash (also the letterbox behind the photo).
              AnimatedContainer(
                duration: fade,
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: resolvedWash.stops,
                  ),
                ),
              ),
              if (image != null)
                ClipRect(
                  child: Transform.scale(
                    scale: cropZoom.clamp(1, 2),
                    alignment: alignment,
                    child: Image(
                      image: image!,
                      fit: BoxFit.cover,
                      alignment: alignment,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                )
              else
                CustomPaint(
                  painter: _ProceduralWashPainter(
                    colors: palette ?? resolvedWash.stops,
                    accent: resolvedWash.accent,
                    dark: dark,
                  ),
                ),
              // Calm wash overlay: the photo becomes a memory of itself.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      resolvedWash.top.withValues(
                        alpha: washOverlayOpacity * 0.75,
                      ),
                      resolvedWash.middle.withValues(alpha: washOverlayOpacity),
                      resolvedWash.bottom.withValues(
                        alpha: washOverlayOpacity * 1.15 > 1
                            ? 1
                            : washOverlayOpacity * 1.15,
                      ),
                    ],
                  ),
                ),
              ),
              // Time-of-day wash, cross-fading as the clock moves.
              if (useDayWash)
                AnimatedContainer(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 1200),
                  curve: Curves.easeInOut,
                  color: dayWash.color.withValues(
                    alpha: (dayWash.opacity * dayWashStrength).clamp(0, 0.6),
                  ),
                ),
              // Readability scrim, strongest where text usually sits.
              if (showScrim)
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        scrimColor.withValues(alpha: scrimOpacity * 0.35),
                        scrimColor.withValues(alpha: scrimOpacity * 0.55),
                        scrimColor.withValues(alpha: scrimOpacity),
                      ],
                      stops: const <double>[0, 0.55, 1],
                    ),
                  ),
                ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}

/// Matte procedural fallback: large soft-edged colour fields from the
/// palette (radial washes, no blur, no glow) over the base gradient.
class _ProceduralWashPainter extends CustomPainter {
  const _ProceduralWashPainter({
    required this.colors,
    required this.accent,
    required this.dark,
  });

  final List<Color> colors;
  final Color accent;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final List<Color> fields = colors.isEmpty
        ? const <Color>[SukoonGlassColors.sage, SukoonGlassColors.ivory]
        : colors;
    // (centre, radius fraction, colour index, alpha)
    final List<(Offset, double, int, double)> blobs =
        <(Offset, double, int, double)>[
          (const Offset(0.18, 0.16), 0.75, 0, dark ? 0.34 : 0.42),
          (const Offset(0.88, 0.34), 0.65, 1, dark ? 0.28 : 0.36),
          (const Offset(0.30, 0.92), 0.85, 2, dark ? 0.30 : 0.38),
        ];
    for (final (Offset centre, double radius, int index, double alpha)
        in blobs) {
      final Color c = fields[index % fields.length];
      final Offset at = Offset(centre.dx * size.width, centre.dy * size.height);
      final double r = radius * math.max(size.width, size.height);
      final Paint paint = Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            c.withValues(alpha: alpha),
            c.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: at, radius: r));
      canvas.drawCircle(at, r, paint);
    }
    // One quiet accent field, low and small — the seed, not a glow.
    final Offset seedAt = Offset(size.width * 0.82, size.height * 0.86);
    final double seedR = math.max(size.width, size.height) * 0.34;
    canvas.drawCircle(
      seedAt,
      seedR,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            accent.withValues(alpha: dark ? 0.20 : 0.24),
            accent.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: seedAt, radius: seedR)),
    );
  }

  @override
  bool shouldRepaint(_ProceduralWashPainter old) =>
      old.colors != colors || old.accent != accent || old.dark != dark;
}
