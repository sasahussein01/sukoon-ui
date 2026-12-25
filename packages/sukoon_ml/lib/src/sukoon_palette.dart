// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// سمة من صورة — theme-from-photo: extract colors with
// `palette_generator`, then turn them into Sukoon palette/preset data
// (seed + golden accent + a full calm ColorScheme via the core
// SukoonPresetScheme.fromSeed). Pure mapping helpers are widget-free
// and unit-testable; extraction itself is guarded and never throws.

import 'package:palette_generator/palette_generator.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_ml_common.dart';

/// لوحة ألوان مستخرجة من صورة بهيكل سكون.
class SukoonPhotoPalette {
  const SukoonPhotoPalette({
    required this.seed,
    required this.accent,
    required this.colors,
    this.dominant,
    this.vibrant,
    this.muted,
  });

  /// لون البذرة الأساسي للسمة.
  final Color seed;

  /// لون اللمسة (يقابل البذرة الذهبية في سكون).
  final Color accent;

  /// كل الألوان المستخرجة مرتبة بالأهمية.
  final List<Color> colors;

  /// اللون المهيمن في الصورة.
  final Color? dominant;

  /// اللون النابض.
  final Color? vibrant;

  /// اللون الهادئ.
  final Color? muted;

  /// مخطط ألوان سكون كامل من هذه اللوحة.
  ColorScheme colorScheme(Brightness brightness) =>
      SukoonPresetScheme.fromSeed(seed, brightness, accent: accent);

  /// أقرب إعداد سكون جاهز للون البذرة — لعرض «يشبه إعداد كذا».
  SukoonPreset get nearestPreset {
    SukoonPreset best = SukoonPreset.sukoon;
    double bestDistance = double.infinity;
    for (final SukoonPreset preset in SukoonPreset.values) {
      final double d = _colorDistance(seed, preset.seed);
      if (d < bestDistance) {
        bestDistance = d;
        best = preset;
      }
    }
    return best;
  }

  static double _colorDistance(Color a, Color b) {
    final double dr = a.r - b.r;
    final double dg = a.g - b.g;
    final double db = a.b - b.b;
    return dr * dr + dg * dg + db * db;
  }
}

/// استخراج لوحة سكون من صورة — guarded extraction + pure mapping.
abstract final class SukoonPaletteFromPhoto {
  /// يحوّل نتيجة palette_generator للوحة سكون (نقي، قابل للاختبار).
  static SukoonPhotoPalette fromGenerator(PaletteGenerator generator) {
    final List<Color> colors = <Color>[
      for (final PaletteColor c in generator.paletteColors) c.color,
    ];
    return _assemble(
      colors: colors,
      dominant: generator.dominantColor?.color,
      vibrant: generator.vibrantColor?.color ??
          generator.lightVibrantColor?.color ??
          generator.darkVibrantColor?.color,
      muted: generator.mutedColor?.color ??
          generator.lightMutedColor?.color ??
          generator.darkMutedColor?.color,
    );
  }

  /// يبني لوحة من قائمة ألوان خام (نقي): النابض = الأعلى تشبعاً،
  /// الهادئ = الأقل تشبعاً، والبذرة تفضّل النابض المتوازن الإضاءة.
  static SukoonPhotoPalette fromColors(List<Color> colors) {
    if (colors.isEmpty) {
      return const SukoonPhotoPalette(
        seed: SukoonColors.lightPrimary,
        accent: SukoonColors.lightSeed,
        colors: <Color>[SukoonColors.lightPrimary, SukoonColors.lightSeed],
      );
    }
    Color? vibrant;
    Color? muted;
    double bestSat = -1;
    double worstSat = 2;
    for (final Color color in colors) {
      final HSLColor hsl = HSLColor.fromColor(color);
      // تجاهل الأبيض/الأسود شبه الخالص عند اختيار النابض.
      final bool extreme = hsl.lightness > 0.94 || hsl.lightness < 0.06;
      if (!extreme && hsl.saturation > bestSat) {
        bestSat = hsl.saturation;
        vibrant = color;
      }
      if (hsl.saturation < worstSat) {
        worstSat = hsl.saturation;
        muted = color;
      }
    }
    return _assemble(
      colors: colors,
      dominant: colors.first,
      vibrant: vibrant,
      muted: muted,
    );
  }

  static SukoonPhotoPalette _assemble({
    required List<Color> colors,
    Color? dominant,
    Color? vibrant,
    Color? muted,
  }) {
    final Color seed =
        vibrant ?? dominant ?? muted ?? SukoonColors.lightPrimary;
    // اللمسة: أبعد لون عن البذرة في قائمة الألوان، أو الذهبي الافتراضي.
    Color accent = SukoonColors.lightSeed;
    double best = 0.04; // حد أدنى للتميّز عن البذرة
    for (final Color color in colors) {
      final double d = SukoonPhotoPalette._colorDistance(seed, color);
      if (d > best) {
        best = d;
        accent = color;
      }
    }
    return SukoonPhotoPalette(
      seed: seed,
      accent: accent,
      colors: colors.isEmpty ? <Color>[seed, accent] : colors,
      dominant: dominant,
      vibrant: vibrant,
      muted: muted,
    );
  }

  /// يستخرج اللوحة من مصدر صورة بأمان — لا يرمي أبداً.
  static Future<SukoonMlResult<SukoonPhotoPalette>> extract(
    ImageProvider image, {
    int maximumColorCount = 16,
  }) async {
    try {
      final PaletteGenerator generator =
          await PaletteGenerator.fromImageProvider(
        image,
        maximumColorCount: maximumColorCount,
      );
      if (generator.paletteColors.isEmpty) {
        return const SukoonMlFailure(SukoonMlMessages.nothingFound);
      }
      return SukoonMlSuccess<SukoonPhotoPalette>(fromGenerator(generator));
    } on Object catch (error) {
      return SukoonMlFailure<SukoonPhotoPalette>(
        sukoonMlArabicError(error),
        cause: error,
      );
    }
  }
}

/// عيّنات لوحة الصورة — petal swatches for a [SukoonPhotoPalette],
/// tapping one reports it (e.g. to apply as the app seed).
class SukoonPaletteSwatches extends StatelessWidget {
  const SukoonPaletteSwatches({
    super.key,
    required this.palette,
    this.onColorTap,
    this.swatchSize = 44,
  });

  /// اللوحة المعروضة.
  final SukoonPhotoPalette palette;

  /// يُستدعى عند نقر لون.
  final ValueChanged<Color>? onColorTap;

  /// حجم العيّنة.
  final double swatchSize;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: SukoonSpacing.xs,
      runSpacing: SukoonSpacing.xs,
      children: <Widget>[
        for (final Color color in palette.colors.take(10))
          Semantics(
            button: onColorTap != null,
            label: 'لون مستخرج',
            child: GestureDetector(
              onTap: onColorTap == null ? null : () => onColorTap!(color),
              child: Container(
                width: swatchSize,
                height: swatchSize,
                decoration: ShapeDecoration(
                  color: color,
                  shape: SukoonPetalBorder(
                    radius: swatchSize * 0.42,
                    seedRadius: swatchSize * 0.2,
                    side: BorderSide(color: context.colors.outlineVariant),
                  ),
                ),
                child: color == palette.seed
                    ? const Center(child: SukoonSeedDot(size: 8))
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}
