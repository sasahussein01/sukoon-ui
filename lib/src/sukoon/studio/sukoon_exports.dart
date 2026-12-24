// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../sukoon_tokens.dart';
import 'sukoon_studio.dart';

/// Sukoon Studio design-token exports: take a theme tuned in the
/// Studio (or built as a [SukoonStudioConfig] in code) and hand the
/// exact same identity to design tools and other platforms.
///
/// ```dart
/// final config = SukoonStudioConfig(preset: SukoonPreset.ocean);
/// config.toFigmaTokensJson(); // W3C design tokens for Figma / Tokens Studio
/// config.toCssVariables();    // web
/// config.toComposeKotlin();   // Android Jetpack Compose
/// config.toSwiftUI();         // iOS SwiftUI
/// config.toReactNativeTs();   // React Native / TypeScript
/// ```
///
/// Every exporter is deterministic (fixed token order, fixed
/// formatting, uppercase hex) so generated files diff cleanly in
/// version control. Colors come from the config's [ColorScheme] —
/// preset or seed, light or dark per [SukoonStudioConfig.darkMode] —
/// plus the golden-seed accent; radii are the [SukoonRadius] scale
/// multiplied by [SukoonStudioConfig.radiusScale], and the font,
/// motion and glass knobs ride along as numbers.
extension SukoonStudioExports on SukoonStudioConfig {
  /// Ordered color tokens: role name → color. `background` mirrors
  /// `surface` (Material 3 merged the roles) and `seed` is the
  /// golden-seed accent other platforms need by name.
  Map<String, Color> get _colorTokens {
    final ColorScheme scheme = colorScheme;
    return <String, Color>{
      'primary': scheme.primary,
      'onPrimary': scheme.onPrimary,
      'primaryContainer': scheme.primaryContainer,
      'onPrimaryContainer': scheme.onPrimaryContainer,
      'secondary': scheme.secondary,
      'onSecondary': scheme.onSecondary,
      'secondaryContainer': scheme.secondaryContainer,
      'onSecondaryContainer': scheme.onSecondaryContainer,
      'tertiary': scheme.tertiary,
      'onTertiary': scheme.onTertiary,
      'tertiaryContainer': scheme.tertiaryContainer,
      'onTertiaryContainer': scheme.onTertiaryContainer,
      'seed': seedColor ?? preset.accent,
      'error': scheme.error,
      'onError': scheme.onError,
      'errorContainer': scheme.errorContainer,
      'onErrorContainer': scheme.onErrorContainer,
      'background': scheme.surface,
      'surface': scheme.surface,
      'onSurface': scheme.onSurface,
      'surfaceContainerLow': scheme.surfaceContainerLow,
      'surfaceContainer': scheme.surfaceContainer,
      'surfaceContainerHigh': scheme.surfaceContainerHigh,
      'onSurfaceVariant': scheme.onSurfaceVariant,
      'outline': scheme.outline,
      'outlineVariant': scheme.outlineVariant,
      'inverseSurface': scheme.inverseSurface,
      'onInverseSurface': scheme.onInverseSurface,
    };
  }

  /// Ordered radius tokens (logical px): the petal scale × radiusScale.
  Map<String, double> get _radiusTokens => <String, double>{
    'xs': SukoonRadius.xs * radiusScale,
    'sm': SukoonRadius.sm * radiusScale,
    'md': SukoonRadius.md * radiusScale,
    'lg': SukoonRadius.lg * radiusScale,
    'xl': SukoonRadius.xl * radiusScale,
    'pill': SukoonRadius.pill,
  };

  /// `#RRGGBB` (or `#RRGGBBAA` when translucent), uppercase.
  static String _hex(Color color) {
    String channel(double value) =>
        (value * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final String rgb =
        '${channel(color.r)}${channel(color.g)}${channel(color.b)}';
    final String hex = color.a >= 1 ? rgb : '$rgb${channel(color.a)}';
    return '#${hex.toUpperCase()}';
  }

  /// `0xAARRGGBB` literal for Kotlin / Dart-style color constructors.
  static String _argb(Color color) =>
      '0x${color.toARGB32().toRadixString(16).toUpperCase().padLeft(8, '0')}';

  /// Compact number: `20`, `20.5`, `1.00` stays `1` where integers
  /// read better; knob values keep two decimals via [_knob].
  static String _num(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  static String _knob(double value) => value.toStringAsFixed(2);

  /// `onPrimaryContainer` → `on-primary-container`.
  static String _kebab(String name) => name.replaceAllMapped(
    RegExp(r'[A-Z]'),
    (Match m) => '-${m.group(0)!.toLowerCase()}',
  );

  /// `onPrimary` → `OnPrimary`.
  static String _pascal(String name) =>
      '${name[0].toUpperCase()}${name.substring(1)}';

  String get _modeLabel => darkMode ? 'dark' : 'light';

  /// W3C Design Tokens JSON (the format Figma / Tokens Studio
  /// import): `sukoon.color.*`, `sukoon.radius.*`, `sukoon.knob.*`,
  /// each leaf carrying `$type` and `$value`.
  String toFigmaTokensJson() {
    Map<String, Object> colorToken(Color color) => <String, Object>{
      r'$type': 'color',
      r'$value': _hex(color),
    };
    Map<String, Object> dimensionToken(double value) => <String, Object>{
      r'$type': 'dimension',
      r'$value': '${_num(value)}px',
    };
    Map<String, Object> numberToken(double value) => <String, Object>{
      r'$type': 'number',
      r'$value': double.parse(_knob(value)),
    };
    final Map<String, Object> tokens = <String, Object>{
      r'$description':
          'Generated by Sukoon Studio — Sukoon UI $_modeLabel tokens '
          '(preset: ${preset.name}). Do not edit by hand.',
      'sukoon': <String, Object>{
        'color': <String, Object>{
          for (final MapEntry<String, Color> entry in _colorTokens.entries)
            entry.key: colorToken(entry.value),
        },
        'radius': <String, Object>{
          for (final MapEntry<String, double> entry in _radiusTokens.entries)
            entry.key: dimensionToken(entry.value),
        },
        'knob': <String, Object>{
          'fontScale': numberToken(fontScale),
          'motionSpeed': numberToken(motionSpeed),
          'glassIntensity': numberToken(glassIntensity),
          'radiusScale': numberToken(radiusScale),
        },
      },
    };
    return '${const JsonEncoder.withIndent('  ').convert(tokens)}\n';
  }

  /// CSS custom properties under `:root`, ready to paste into a
  /// stylesheet: `--sukoon-color-primary`, `--sukoon-radius-md`, …
  String toCssVariables() {
    final StringBuffer out = StringBuffer()
      ..writeln(
        '/* Generated by Sukoon Studio — Sukoon UI $_modeLabel '
        'tokens (preset: ${preset.name}). Do not edit by hand. */',
      )
      ..writeln(':root {');
    for (final MapEntry<String, Color> entry in _colorTokens.entries) {
      out.writeln(
        '  --sukoon-color-${_kebab(entry.key)}: ${_hex(entry.value)};',
      );
    }
    for (final MapEntry<String, double> entry in _radiusTokens.entries) {
      out.writeln('  --sukoon-radius-${entry.key}: ${_num(entry.value)}px;');
    }
    out
      ..writeln('  --sukoon-font-scale: ${_knob(fontScale)};')
      ..writeln('  --sukoon-motion-speed: ${_knob(motionSpeed)};')
      ..writeln('  --sukoon-glass-intensity: ${_knob(glassIntensity)};')
      ..writeln('}');
    return out.toString();
  }

  /// Jetpack Compose (Kotlin) tokens: a `SukoonTokens` object of
  /// `Color(0x…)` values and `.dp` radii.
  String toComposeKotlin() {
    final StringBuffer out = StringBuffer()
      ..writeln(
        '// Generated by Sukoon Studio — Sukoon UI $_modeLabel '
        'tokens (preset: ${preset.name}). Do not edit by hand.',
      )
      ..writeln('import androidx.compose.ui.graphics.Color')
      ..writeln('import androidx.compose.ui.unit.dp')
      ..writeln()
      ..writeln('object SukoonTokens {');
    for (final MapEntry<String, Color> entry in _colorTokens.entries) {
      out.writeln(
        '    val ${_pascal(entry.key)} = Color(${_argb(entry.value)})'
        ' // ${_hex(entry.value)}',
      );
    }
    out.writeln();
    for (final MapEntry<String, double> entry in _radiusTokens.entries) {
      out.writeln(
        '    val Radius${entry.key.toUpperCase()} = ${_num(entry.value)}.dp',
      );
    }
    out
      ..writeln()
      ..writeln('    const val FontScale = ${_knob(fontScale)}f')
      ..writeln('    const val MotionSpeed = ${_knob(motionSpeed)}f')
      ..writeln('    const val GlassIntensity = ${_knob(glassIntensity)}f')
      ..writeln('}');
    return out.toString();
  }

  /// SwiftUI tokens: a `SukoonTokens` enum of `Color(red:green:blue:)`
  /// values (hex kept in a trailing comment) and `CGFloat` radii.
  String toSwiftUI() {
    String component(double value) => value.toStringAsFixed(4);
    final StringBuffer out = StringBuffer()
      ..writeln(
        '// Generated by Sukoon Studio — Sukoon UI $_modeLabel '
        'tokens (preset: ${preset.name}). Do not edit by hand.',
      )
      ..writeln('import SwiftUI')
      ..writeln()
      ..writeln('enum SukoonTokens {');
    for (final MapEntry<String, Color> entry in _colorTokens.entries) {
      final Color color = entry.value;
      final String opacity = color.a < 1
          ? ', opacity: ${component(color.a)}'
          : '';
      out.writeln(
        '    static let ${entry.key} = Color(red: ${component(color.r)}, '
        'green: ${component(color.g)}, blue: ${component(color.b)}$opacity)'
        ' // ${_hex(color)}',
      );
    }
    out.writeln();
    for (final MapEntry<String, double> entry in _radiusTokens.entries) {
      out.writeln(
        '    static let radius${entry.key.toUpperCase()}: CGFloat = '
        '${_num(entry.value)}',
      );
    }
    out
      ..writeln()
      ..writeln('    static let fontScale: CGFloat = ${_knob(fontScale)}')
      ..writeln('    static let motionSpeed: CGFloat = ${_knob(motionSpeed)}')
      ..writeln(
        '    static let glassIntensity: CGFloat = ${_knob(glassIntensity)}',
      )
      ..writeln('}');
    return out.toString();
  }

  /// React Native / TypeScript tokens: one `sukoonTokens` const with
  /// `colors`, `radius` and knob values, plus its inferred type.
  String toReactNativeTs() {
    final StringBuffer out = StringBuffer()
      ..writeln(
        '// Generated by Sukoon Studio — Sukoon UI $_modeLabel '
        'tokens (preset: ${preset.name}). Do not edit by hand.',
      )
      ..writeln('export const sukoonTokens = {')
      ..writeln('  colors: {');
    for (final MapEntry<String, Color> entry in _colorTokens.entries) {
      out.writeln("    ${entry.key}: '${_hex(entry.value)}',");
    }
    out.writeln('  },');
    out.writeln('  radius: {');
    for (final MapEntry<String, double> entry in _radiusTokens.entries) {
      out.writeln('    ${entry.key}: ${_num(entry.value)},');
    }
    out
      ..writeln('  },')
      ..writeln('  fontScale: ${_knob(fontScale)},')
      ..writeln('  motionSpeed: ${_knob(motionSpeed)},')
      ..writeln('  glassIntensity: ${_knob(glassIntensity)},')
      ..writeln('} as const;')
      ..writeln()
      ..writeln('export type SukoonTokens = typeof sukoonTokens;');
    return out.toString();
  }
}
