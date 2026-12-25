// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v17 — full theme studio with export to every platform.
///
/// One calm theme (seed colour, glass tokens, island tone, petal
/// radius, type scale) edited live, then exported as ready-to-paste
/// code for Flutter/Dart, Web CSS, Jetpack Compose/Kotlin, SwiftUI and
/// React Native/TypeScript, plus a JSON token file that round-trips
/// back into the studio. Exporters are pure functions and unit-tested;
/// the widget is a thin, honest editor over them.
library;

import 'dart:convert';

import 'package:flutter/material.dart'
    show
        Colors,
        Icons,
        Material,
        MaterialType,
        Slider,
        SliderTheme,
        SliderThemeData;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_refraction.dart';
import '../glass/sukoon_glass_tokens.dart';

/// Platforms the studio exports to.
enum SukoonExportPlatform {
  dart('Flutter / Dart'),
  css('Web / CSS'),
  kotlin('Compose / Kotlin'),
  swift('SwiftUI'),
  typescript('React Native / TS'),
  json('Tokens JSON');

  const SukoonExportPlatform(this.label);
  final String label;
}

/// One editable calm theme.
@immutable
class SukoonThemeRecipe {
  const SukoonThemeRecipe({
    this.name = 'سكون هادئ',
    this.seed = SukoonGlassColors.sage,
    this.accent = SukoonGlassColors.gold,
    this.backdrop = SukoonGlassColors.ivory,
    this.island = SukoonGlassColors.island,
    this.dark = false,
    this.blur = 22,
    this.tintOpacity = 0.46,
    this.petalRadius = 28,
    this.typeScale = 1.0,
  });

  final String name;
  final Color seed;
  final Color accent;
  final Color backdrop;
  final Color island;
  final bool dark;
  final double blur;
  final double tintOpacity;
  final double petalRadius;
  final double typeScale;

  SukoonThemeRecipe copyWith({
    String? name,
    Color? seed,
    Color? accent,
    Color? backdrop,
    Color? island,
    bool? dark,
    double? blur,
    double? tintOpacity,
    double? petalRadius,
    double? typeScale,
  }) {
    return SukoonThemeRecipe(
      name: name ?? this.name,
      seed: seed ?? this.seed,
      accent: accent ?? this.accent,
      backdrop: backdrop ?? this.backdrop,
      island: island ?? this.island,
      dark: dark ?? this.dark,
      blur: blur ?? this.blur,
      tintOpacity: tintOpacity ?? this.tintOpacity,
      petalRadius: petalRadius ?? this.petalRadius,
      typeScale: typeScale ?? this.typeScale,
    );
  }

  SukoonGlassTokens get glassTokens => SukoonGlassTokens(
    blur: blur,
    tintOpacity: tintOpacity,
    radius: petalRadius,
    dark: dark,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'seed': _hex(seed),
    'accent': _hex(accent),
    'backdrop': _hex(backdrop),
    'island': _hex(island),
    'dark': dark,
    'blur': blur,
    'tintOpacity': tintOpacity,
    'petalRadius': petalRadius,
    'typeScale': typeScale,
  };

  factory SukoonThemeRecipe.fromJson(Map<String, Object?> json) {
    Color parse(Object? v, Color fallback) {
      if (v is String && v.startsWith('#') && v.length == 7) {
        final int? n = int.tryParse(v.substring(1), radix: 16);
        if (n != null) return Color(0xFF000000 | n);
      }
      return fallback;
    }

    double num_(Object? v, double fallback) =>
        v is num ? v.toDouble() : fallback;
    const SukoonThemeRecipe d = SukoonThemeRecipe();
    return SukoonThemeRecipe(
      name: json['name'] as String? ?? d.name,
      seed: parse(json['seed'], d.seed),
      accent: parse(json['accent'], d.accent),
      backdrop: parse(json['backdrop'], d.backdrop),
      island: parse(json['island'], d.island),
      dark: json['dark'] as bool? ?? d.dark,
      blur: num_(json['blur'], d.blur),
      tintOpacity: num_(json['tintOpacity'], d.tintOpacity),
      petalRadius: num_(json['petalRadius'], d.petalRadius),
      typeScale: num_(json['typeScale'], d.typeScale),
    );
  }

  static String _hex(Color c) =>
      '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

  static String _argb(Color c) =>
      '0x${c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';
}

/// Pure exporters: recipe → ready-to-paste code per platform.
abstract final class SukoonThemeExporter {
  static String export(SukoonThemeRecipe r, SukoonExportPlatform platform) {
    return switch (platform) {
      SukoonExportPlatform.dart => _dart(r),
      SukoonExportPlatform.css => _css(r),
      SukoonExportPlatform.kotlin => _kotlin(r),
      SukoonExportPlatform.swift => _swift(r),
      SukoonExportPlatform.typescript => _typescript(r),
      SukoonExportPlatform.json => const JsonEncoder.withIndent(
        '  ',
      ).convert(r.toJson()),
    };
  }

  static String _dart(SukoonThemeRecipe r) =>
      '''
// Sukoon UI v17 theme — ${r.name}
// Paste into your app; requires sukoon_ui ref v17.0.0.
final sukoonTheme = SukoonThemeRecipe(
  name: '${r.name}',
  seed: const Color(${SukoonThemeRecipe._argb(r.seed)}),
  accent: const Color(${SukoonThemeRecipe._argb(r.accent)}),
  backdrop: const Color(${SukoonThemeRecipe._argb(r.backdrop)}),
  island: const Color(${SukoonThemeRecipe._argb(r.island)}),
  dark: ${r.dark},
  blur: ${r.blur.toStringAsFixed(1)},
  tintOpacity: ${r.tintOpacity.toStringAsFixed(2)},
  petalRadius: ${r.petalRadius.toStringAsFixed(1)},
  typeScale: ${r.typeScale.toStringAsFixed(2)},
);
''';

  static String _css(SukoonThemeRecipe r) =>
      '''
/* Sukoon UI v17 theme — ${r.name} */
:root {
  --sukoon-seed: ${SukoonThemeRecipe._hex(r.seed)};
  --sukoon-accent: ${SukoonThemeRecipe._hex(r.accent)};
  --sukoon-backdrop: ${SukoonThemeRecipe._hex(r.backdrop)};
  --sukoon-island: ${SukoonThemeRecipe._hex(r.island)};
  --sukoon-glass-blur: ${r.blur.toStringAsFixed(0)}px;
  --sukoon-glass-tint: rgba(251, 249, 241, ${r.tintOpacity.toStringAsFixed(2)});
  --sukoon-petal-radius: ${r.petalRadius.toStringAsFixed(0)}px;
  --sukoon-type-scale: ${r.typeScale.toStringAsFixed(2)};
  color-scheme: ${r.dark ? 'dark' : 'light'};
}
''';

  static String _kotlin(SukoonThemeRecipe r) =>
      '''
// Sukoon UI v17 theme — ${r.name} (Jetpack Compose)
val SukoonSeed = Color(${SukoonThemeRecipe._argb(r.seed)})
val SukoonAccent = Color(${SukoonThemeRecipe._argb(r.accent)})
val SukoonBackdrop = Color(${SukoonThemeRecipe._argb(r.backdrop)})
val SukoonIsland = Color(${SukoonThemeRecipe._argb(r.island)})
const val SukoonGlassBlurDp = ${r.blur.toStringAsFixed(0)}
const val SukoonGlassTintAlpha = ${r.tintOpacity.toStringAsFixed(2)}f
const val SukoonPetalRadiusDp = ${r.petalRadius.toStringAsFixed(0)}
''';

  static String _swift(SukoonThemeRecipe r) {
    String rgb(Color c) =>
        'Color(red: ${c.r.toStringAsFixed(3)}, green: ${c.g.toStringAsFixed(3)}, blue: ${c.b.toStringAsFixed(3)})';
    return '''
// Sukoon UI v17 theme — ${r.name} (SwiftUI)
extension Color {
    static let sukoonSeed = ${rgb(r.seed)}
    static let sukoonAccent = ${rgb(r.accent)}
    static let sukoonBackdrop = ${rgb(r.backdrop)}
    static let sukoonIsland = ${rgb(r.island)}
}
let sukoonGlassBlur: CGFloat = ${r.blur.toStringAsFixed(0)}
let sukoonGlassTintAlpha: Double = ${r.tintOpacity.toStringAsFixed(2)}
let sukoonPetalRadius: CGFloat = ${r.petalRadius.toStringAsFixed(0)}
''';
  }

  static String _typescript(SukoonThemeRecipe r) =>
      '''
// Sukoon UI v17 theme — ${r.name} (React Native)
export const sukoonTheme = {
  name: '${r.name}',
  seed: '${SukoonThemeRecipe._hex(r.seed)}',
  accent: '${SukoonThemeRecipe._hex(r.accent)}',
  backdrop: '${SukoonThemeRecipe._hex(r.backdrop)}',
  island: '${SukoonThemeRecipe._hex(r.island)}',
  dark: ${r.dark},
  glassBlur: ${r.blur.toStringAsFixed(0)},
  glassTintOpacity: ${r.tintOpacity.toStringAsFixed(2)},
  petalRadius: ${r.petalRadius.toStringAsFixed(0)},
  typeScale: ${r.typeScale.toStringAsFixed(2)},
} as const;
''';
}

/// Live theme studio: seed swatches, glass sliders, platform export
/// with copy-to-clipboard. The preview card uses the recipe itself.
class SukoonThemeStudioV17 extends StatefulWidget {
  const SukoonThemeStudioV17({
    super.key,
    this.initial = const SukoonThemeRecipe(),
    this.onChanged,
  });

  final SukoonThemeRecipe initial;
  final ValueChanged<SukoonThemeRecipe>? onChanged;

  @override
  State<SukoonThemeStudioV17> createState() => _SukoonThemeStudioV17State();
}

class _SukoonThemeStudioV17State extends State<SukoonThemeStudioV17> {
  late SukoonThemeRecipe _recipe = widget.initial;
  SukoonExportPlatform _platform = SukoonExportPlatform.dart;
  bool _copied = false;

  static const List<Color> _seeds = <Color>[
    SukoonGlassColors.sage,
    SukoonGlassColors.olive,
    Color(0xFF4A6B6B),
    Color(0xFF5B5F7A),
    Color(0xFF7A5B4A),
    Color(0xFF3E5C48),
  ];

  void _update(SukoonThemeRecipe next) {
    setState(() {
      _recipe = next;
      _copied = false;
    });
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final Color ink = sukoonGlassInk(_recipe.dark);
    final Color muted = sukoonGlassMutedInk(_recipe.dark);
    final String code = SukoonThemeExporter.export(_recipe, _platform);

    Widget sliderRow(
      String label,
      double value,
      double min,
      double max,
      ValueChanged<double> onChanged,
    ) {
      return Row(
        children: <Widget>[
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: TextStyle(fontSize: 13.5, color: ink, height: 1.3),
            ),
          ),
          Expanded(
            child: Material(
              type: MaterialType.transparency,
              child: SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: _recipe.seed,
                  thumbColor: _recipe.accent,
                  inactiveTrackColor: ink.withValues(alpha: 0.14),
                ),
                child: Slider(
                  value: value.clamp(min, max),
                  min: min,
                  max: max,
                  onChanged: onChanged,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              value.toStringAsFixed(value < 2 ? 2 : 0),
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: 12.5, color: muted),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Live preview in the recipe's own glass.
        SukoonGlassRefraction(
          petal: true,
          seedDot: true,
          depthLevel: 2,
          tokens: _recipe.glassTokens,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: <Widget>[
              SukoonGlassSeed(size: 10, color: _recipe.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _recipe.name,
                      style: TextStyle(
                        fontSize: 17 * _recipe.typeScale,
                        fontWeight: FontWeight.w800,
                        color: ink,
                        height: 1.3,
                      ),
                    ),
                    Text(
                      'زجاج هادئ • جزيرة سوداء • بلا توهج',
                      style: TextStyle(
                        fontSize: 13,
                        color: muted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 74,
                height: 30,
                decoration: BoxDecoration(
                  color: _recipe.island,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Center(
                  child: SukoonGlassSeed(size: 6, color: _recipe.accent),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Text(
              'لون البذرة',
              style: TextStyle(fontSize: 13.5, color: ink, height: 1.3),
            ),
            const SizedBox(width: 12),
            for (final Color c in _seeds)
              GestureDetector(
                onTap: () => _update(_recipe.copyWith(seed: c)),
                child: Container(
                  width: 30,
                  height: 30,
                  margin: const EdgeInsetsDirectional.only(end: 8),
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _recipe.seed == c
                          ? _recipe.accent
                          : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        sliderRow(
          'ضبابية الزجاج',
          _recipe.blur,
          0,
          40,
          (double v) => _update(_recipe.copyWith(blur: v)),
        ),
        sliderRow(
          'شفافية الصبغة',
          _recipe.tintOpacity,
          0.1,
          0.9,
          (double v) => _update(_recipe.copyWith(tintOpacity: v)),
        ),
        sliderRow(
          'نصف قطر البتلة',
          _recipe.petalRadius,
          8,
          44,
          (double v) => _update(_recipe.copyWith(petalRadius: v)),
        ),
        sliderRow(
          'مقياس الخط',
          _recipe.typeScale,
          0.85,
          1.3,
          (double v) => _update(_recipe.copyWith(typeScale: v)),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final SukoonExportPlatform p in SukoonExportPlatform.values)
              GestureDetector(
                onTap: () => setState(() {
                  _platform = p;
                  _copied = false;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _platform == p
                        ? _recipe.seed
                        : ink.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    p.label,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _platform == p ? const Color(0xFFF7F5EC) : ink,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF141A15),
            borderRadius: sukoonGlassPetalRadius(
              18,
              Directionality.of(context),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const SukoonGlassSeed(size: 6),
                  const SizedBox(width: 8),
                  Text(
                    _platform.label,
                    style: const TextStyle(
                      color: Color(0xFFF2F0E6),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: code));
                      if (mounted) setState(() => _copied = true);
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          _copied ? Icons.check_rounded : Icons.copy_rounded,
                          size: 15,
                          color: SukoonGlassColors.goldSoft,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _copied ? 'اتنسخ' : 'انسخ الكود',
                          style: const TextStyle(
                            color: SukoonGlassColors.goldSoft,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                code,
                style: const TextStyle(
                  color: Color(0xFFD8E2D4),
                  fontSize: 11.5,
                  height: 1.5,
                  fontFamily: 'packages/sukoon_ui/SukoonJetBrainsMono',
                  fontFamilyFallback: <String>['monospace'],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
