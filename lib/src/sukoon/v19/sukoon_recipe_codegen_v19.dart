// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v19 — the recipe studio grows up: real code generation.
///
/// A v18 community recipe ([SukoonCommunityRecipe] of
/// [SukoonRecipeBlock]s) is no longer just JSON to share — it compiles
/// to a complete, runnable app:
///
/// * [SukoonRecipeCodeGenerator.generateFlutter] emits one Dart file:
///   a single `package:sukoon_ui/sukoon_ui.dart` import, a tokens
///   class (recipe tint / photo-theme roles, glass tokens, island
///   config), `main()` + [SukoonApp] (Arabic RTL, island host), and a
///   stateful home page whose blocks are real Sukoon widgets —
///   glass button / toggle / slider / card / list tiles / dock,
///   [SukoonIslandV5], bar & line charts — with toggle, slider and
///   dock state wired through `setState`.
/// * [SukoonRecipeCodeGenerator.generateWeb] emits a React TSX
///   component built from the real `@sukoon/ui-web` components plus a
///   small CSS file carrying the recipe tokens and layout.
///
/// [SukoonRecipePlatformPreview] renders the same block list inside
/// phone / tablet / web frames (scaled to fit, switcher chips) so a
/// recipe can be judged on every platform before exporting code.
///
/// Calm frosted glass throughout, petal corners, gold seed, Arabic
/// RTL, and no glow anywhere.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';

import '../foundation/sukoon_presets.dart';
import '../glass/sukoon_glass_identity_v16.dart';
import '../glass/sukoon_glass_tokens.dart';
import '../v18/sukoon_photo_theme_v18.dart';
import '../v18/sukoon_recipe_studio_v18.dart';

// ---------------------------------------------------------------------------
// Options + result
// ---------------------------------------------------------------------------

/// Knobs for [SukoonRecipeCodeGenerator]. Everything has a calm
/// default derived from the recipe itself.
@immutable
class SukoonRecipeCodegenOptions {
  const SukoonRecipeCodegenOptions({
    this.appTitle,
    this.className = 'RecipeApp',
    this.dark = false,
    this.preset = SukoonPreset.sukoon,
    this.photoTheme,
    this.backdrop,
    this.islandHost = true,
    this.webCssFileName = 'recipe.css',
  });

  /// App title; defaults to the recipe name.
  final String? appTitle;

  /// Root widget / component name. Sanitised to a valid identifier
  /// (falls back to `RecipeApp`); the home page and tokens class are
  /// derived from it (`<className>HomePage`, `<className>Tokens`).
  final String className;

  /// Dark recipe: olive-night backdrop, dark glass tokens, dark theme
  /// mode in the generated app.
  final bool dark;

  /// Colour preset for the generated [SukoonApp]. Ignored when
  /// [photoTheme] is set (its seed then drives the theme instead).
  final SukoonPreset preset;

  /// Optional v18 photo theme: its roles become the generated tokens
  /// (seed / primary / accent / surface / glass tint) on both
  /// platforms, and its primary seeds the Flutter theme.
  final SukoonPhotoThemePreset? photoTheme;

  /// Calm backdrop preset; defaults to meadow (light) or oliveNight
  /// (dark).
  final SukoonCalmBackdropPresetV16? backdrop;

  /// Enable the Sukoon Island notification host in the generated app.
  final bool islandHost;

  /// File name the generated TSX imports its CSS from.
  final String webCssFileName;
}

/// The generated web pair: a React component and its stylesheet.
@immutable
class SukoonGeneratedWebCode {
  const SukoonGeneratedWebCode({required this.tsx, required this.css});

  /// Complete React TSX component source.
  final String tsx;

  /// Complete CSS source (recipe tokens + layout).
  final String css;
}

/// Everything generated from one recipe, ready to write to files.
@immutable
class SukoonGeneratedRecipeCode {
  const SukoonGeneratedRecipeCode({
    required this.flutterDart,
    required this.web,
  });

  /// Complete runnable Flutter Dart file (`lib/main.dart`).
  final String flutterDart;

  /// React TSX + CSS pair.
  final SukoonGeneratedWebCode web;

  /// Convenience: the TSX source.
  String get reactTsx => web.tsx;

  /// Convenience: the CSS source.
  String get reactCss => web.css;
}

// ---------------------------------------------------------------------------
// The generator
// ---------------------------------------------------------------------------

/// Compiles a v18 recipe into runnable Flutter and web code.
///
/// The generator is a pure function of the recipe + options: same
/// input, same output, no timestamps — generated files diff cleanly
/// and can be committed next to the recipe JSON they came from.
abstract final class SukoonRecipeCodeGenerator {
  /// Generate both platforms at once.
  static SukoonGeneratedRecipeCode generate(
    SukoonCommunityRecipe recipe, {
    SukoonRecipeCodegenOptions options = const SukoonRecipeCodegenOptions(),
  }) {
    return SukoonGeneratedRecipeCode(
      flutterDart: generateFlutter(recipe, options: options),
      web: generateWeb(recipe, options: options),
    );
  }

  /// Adapter for callers holding only a block list (e.g. the studio
  /// canvas): wraps the blocks in a recipe and generates both
  /// platforms.
  static SukoonGeneratedRecipeCode generateFromBlocks(
    List<SukoonRecipeBlock> blocks, {
    String name = 'وصفة سكون',
    String author = 'سكون',
    SukoonRecipeCodegenOptions options = const SukoonRecipeCodegenOptions(),
  }) {
    return generate(
      SukoonCommunityRecipe(name: name, author: author, blocks: blocks),
      options: options,
    );
  }

  // -- shared helpers -------------------------------------------------------

  static String _className(SukoonRecipeCodegenOptions o) {
    final String raw = o.className.trim();
    return RegExp(r'^[A-Za-z][A-Za-z0-9]*$').hasMatch(raw) ? raw : 'RecipeApp';
  }

  static String _title(
    SukoonCommunityRecipe recipe,
    SukoonRecipeCodegenOptions o,
  ) => (o.appTitle ?? recipe.name).trim().isEmpty
      ? recipe.name
      : (o.appTitle ?? recipe.name).trim();

  /// Comment-safe one-liner (recipe metadata is user input).
  static String _comment(String text) =>
      text.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();

  /// Dart single-quoted string literal for [text].
  static String _dartString(String text) {
    final String escaped = text
        .replaceAll(r'\', r'\\')
        .replaceAll(r'$', r'\$')
        .replaceAll("'", r"\'")
        .replaceAll('\n', r'\n')
        .replaceAll('\r', r'\r');
    return "'$escaped'";
  }

  /// JS/TS single-quoted string literal for [text].
  static String _jsString(String text) {
    final String escaped = text
        .replaceAll(r'\', r'\\')
        .replaceAll("'", r"\'")
        .replaceAll('\n', r'\n')
        .replaceAll('\r', r'\r');
    return "'$escaped'";
  }

  /// JSX text expression: `{'…'}` — immune to `<`, `{`, `}` in labels.
  static String _jsxText(String text) => '{${_jsString(text)}}';

  static String _num(double v) {
    final String s = v.toStringAsFixed(2);
    return s.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static String _dartColor(Color c) =>
      'Color(0x${c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()})';

  static String _cssColor(Color c) =>
      '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

  /// Average block tint (sage→gold) — the recipe's own accent.
  static double _avgTint(SukoonCommunityRecipe recipe) {
    if (recipe.blocks.isEmpty) return 0.35;
    double sum = 0;
    for (final SukoonRecipeBlock b in recipe.blocks) {
      sum += b.tint;
    }
    return sum / recipe.blocks.length;
  }

  static double _avgRadius(SukoonCommunityRecipe recipe) {
    if (recipe.blocks.isEmpty) return 28;
    double sum = 0;
    for (final SukoonRecipeBlock b in recipe.blocks) {
      sum += b.radius;
    }
    return (sum / recipe.blocks.length).clamp(12, 40);
  }

  static SukoonRecipeBlock? _firstOf(
    SukoonCommunityRecipe recipe,
    SukoonRecipeBlockType type,
  ) {
    for (final SukoonRecipeBlock b in recipe.blocks) {
      if (b.type == type) return b;
    }
    return null;
  }

  static String _islandSubtitle(String variant) => switch (variant) {
    'delivery' => 'طلبك في الطريق',
    'focus' => 'جلسة تركيز هادئة',
    _ => 'يُشغَّل الآن',
  };

  static String _islandKind(String variant) => switch (variant) {
    'delivery' => 'navigation',
    'focus' => 'timer',
    _ => 'music',
  };

  static String _islandIcon(String variant) => switch (variant) {
    'delivery' => 'Icons.delivery_dining_rounded',
    'focus' => 'Icons.spa_rounded',
    _ => 'Icons.music_note_rounded',
  };

  /// Deterministic chart shape scaled by the block's level.
  static List<double> _chartValues(SukoonRecipeBlock block) {
    const List<double> shape = <double>[0.35, 0.55, 0.42, 0.7, 0.6, 0.85, 1.0];
    return <double>[
      for (final double s in shape)
        (s * (0.45 + block.value * 0.75) * 100).roundToDouble().clamp(4, 100),
    ];
  }

  static const List<String> _dayLabels = <String>[
    'السبت',
    'الأحد',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
  ];

  static const List<String> _listRows = <String>[
    'أول حاجة بهدوء',
    'تاني حاجة على مهل',
    'آخر حاجة قبل النوم',
  ];

  // -- Flutter --------------------------------------------------------------

  /// A complete runnable Flutter app for [recipe] as one Dart file.
  ///
  /// Drop it in as `lib/main.dart` of an app that depends on
  /// `sukoon_ui`, then `flutter run`. One import only — never add
  /// `package:flutter/material.dart` beside it.
  static String generateFlutter(
    SukoonCommunityRecipe recipe, {
    SukoonRecipeCodegenOptions options = const SukoonRecipeCodegenOptions(),
  }) {
    final String cls = _className(options);
    final String home = '${cls}HomePage';
    final String tokens = '${cls}Tokens';
    final String title = _title(recipe, options);
    final bool dark = options.dark;
    final SukoonPhotoThemePreset? photo = options.photoTheme;
    final SukoonCalmBackdropPresetV16 backdrop =
        options.backdrop ??
        (dark
            ? SukoonCalmBackdropPresetV16.oliveNight
            : SukoonCalmBackdropPresetV16.meadow);

    final Color tintColor = Color.lerp(
      SukoonGlassColors.sage,
      SukoonGlassColors.gold,
      _avgTint(recipe),
    )!;
    final Color seed = photo?.seed ?? tintColor;
    final Color primary =
        (dark ? photo?.primaryDark : photo?.primary) ?? tintColor;
    final Color accent =
        (dark ? photo?.accentDark : photo?.accent) ?? SukoonGlassColors.gold;
    final Color surface =
        (dark ? photo?.surfaceDark : photo?.surfaceLight) ??
        (dark ? const Color(0xFF20261C) : SukoonGlassColors.ivory);
    final Color glassTint =
        (dark ? photo?.glassTintDark : photo?.glassTintLight) ??
        const Color(0xFFFFFFFF);
    final double petal = _avgRadius(recipe);
    final SukoonRecipeBlock? islandBlock = _firstOf(
      recipe,
      SukoonRecipeBlockType.island,
    );
    final SukoonRecipeBlock? navBlock = _firstOf(
      recipe,
      SukoonRecipeBlockType.nav,
    );

    final StringBuffer b = StringBuffer();
    b.writeln('// Generated by Sukoon UI v19 recipe codegen — do not edit by');
    b.writeln('// hand; edit the recipe in the studio and regenerate.');
    b.writeln(
      '// Recipe: ${_comment(recipe.name)} v${_comment(recipe.version)} '
      'by ${_comment(recipe.author)}'
      '${recipe.tags.isEmpty ? '' : ' · tags: ${_comment(recipe.tags.join(', '))}'}',
    );
    b.writeln('//');
    b.writeln('// Copy this file to `lib/main.dart` of a Flutter app that');
    b.writeln('// depends on sukoon_ui, then `flutter run`. Calm frosted');
    b.writeln('// glass, petal corners, gold seed, Arabic RTL, no glow.');
    b.writeln('// One import only; never add material.dart beside it.');
    b.writeln("import 'package:sukoon_ui/sukoon_ui.dart';");
    b.writeln();

    // Tokens class.
    b.writeln(
      '/// Design tokens baked from the recipe'
      '${photo == null ? ' tint' : ' photo theme «${_comment(photo.name)}»'}.',
    );
    b.writeln('abstract final class $tokens {');
    b.writeln('  static const Color seed = ${_dartColor(seed)};');
    b.writeln('  static const Color primary = ${_dartColor(primary)};');
    b.writeln('  static const Color accent = ${_dartColor(accent)};');
    b.writeln('  static const Color surface = ${_dartColor(surface)};');
    b.writeln('  static const Color island = SukoonGlassColors.island;');
    b.writeln('  static const double petalRadius = ${_num(petal)};');
    b.writeln('  static const SukoonGlassTokens glass = SukoonGlassTokens(');
    b.writeln('    blur: 22,');
    b.writeln('    tintOpacity: ${dark ? '0.30' : '0.46'},');
    b.writeln('    radius: ${_num(petal)},');
    b.writeln('    tintColor: ${_dartColor(glassTint)},');
    b.writeln('    dark: $dark,');
    b.writeln('  );');
    if (islandBlock != null) {
      b.writeln();
      b.writeln('  /// Island config from the recipe island block.');
      b.writeln(
        '  static const SukoonIslandV5Data islandData = SukoonIslandV5Data(',
      );
      b.writeln(
        '    kind: SukoonIslandV5Kind.${_islandKind(islandBlock.variant)},',
      );
      b.writeln('    title: ${_dartString(islandBlock.label)},');
      b.writeln(
        '    subtitle: ${_dartString(_islandSubtitle(islandBlock.variant))},',
      );
      b.writeln('    icon: ${_islandIcon(islandBlock.variant)},');
      b.writeln('    progress: ${_num(islandBlock.value)},');
      b.writeln('  );');
    }
    b.writeln('}');
    b.writeln();

    b.writeln('void main() => runApp(const $cls());');
    b.writeln();
    b.writeln('class $cls extends StatelessWidget {');
    b.writeln('  const $cls({super.key});');
    b.writeln();
    b.writeln('  @override');
    b.writeln('  Widget build(BuildContext context) {');
    b.writeln('    return SukoonApp(');
    b.writeln('      title: ${_dartString(title)},');
    if (photo != null) {
      b.writeln('      // Photo-theme seed drives the whole theme.');
      b.writeln('      seedColor: $tokens.primary,');
    } else {
      b.writeln('      preset: SukoonPreset.${options.preset.name},');
    }
    b.writeln('      themeMode: ThemeMode.${dark ? 'dark' : 'light'},');
    b.writeln("      locale: const Locale('ar'),");
    b.writeln('      island: ${options.islandHost},');
    b.writeln('      home: const $home(),');
    b.writeln('    );');
    b.writeln('  }');
    b.writeln('}');
    b.writeln();

    // Home page with wired state.
    b.writeln('class $home extends StatefulWidget {');
    b.writeln('  const $home({super.key});');
    b.writeln();
    b.writeln('  @override');
    b.writeln('  State<$home> createState() => _${home}State();');
    b.writeln('}');
    b.writeln();
    b.writeln('class _${home}State extends State<$home> {');
    for (int i = 0; i < recipe.blocks.length; i++) {
      final SukoonRecipeBlock block = recipe.blocks[i];
      if (block.type == SukoonRecipeBlockType.toggle) {
        b.writeln('  bool _toggle$i = ${block.value >= 0.5};');
      } else if (block.type == SukoonRecipeBlockType.slider) {
        b.writeln('  double _slider$i = ${_num(block.value)};');
      }
    }
    if (navBlock != null) {
      b.writeln('  int _navIndex = 0;');
    }
    b.writeln();
    b.writeln('  @override');
    b.writeln('  Widget build(BuildContext context) {');
    b.writeln('    return Scaffold(');
    if (navBlock != null) {
      b.writeln('      extendBody: true,');
    }
    b.writeln('      body: SukoonCalmBackdropV16(');
    b.writeln('        preset: SukoonCalmBackdropPresetV16.${backdrop.name},');
    b.writeln('        seedColor: $tokens.seed,');
    b.writeln('        child: SafeArea(');
    b.writeln('          child: ListView(');
    b.writeln(
      '            padding: const EdgeInsets.fromLTRB(20, 16, 20, '
      '${navBlock == null ? '40' : '120'}),',
    );
    b.writeln('            children: <Widget>[');
    if (recipe.blocks.isEmpty) {
      b.writeln(
        "              const Text('وصفة فاضية — ضيف كتل من الاستوديو'),",
      );
    }
    bool navPlaced = false;
    for (int i = 0; i < recipe.blocks.length; i++) {
      final SukoonRecipeBlock block = recipe.blocks[i];
      if (block.type == SukoonRecipeBlockType.nav && !navPlaced) {
        // The first nav block becomes the bottom dock (below).
        navPlaced = true;
        continue;
      }
      if (i > 0) {
        b.writeln('              const SizedBox(height: 14),');
      }
      b.write(_flutterBlock(block, i, tokens, islandBlock, dark));
    }
    b.writeln('            ],');
    b.writeln('          ),');
    b.writeln('        ),');
    b.writeln('      ),');
    if (navBlock != null) {
      b.writeln('      // Nav block → floating glass dock.');
      b.writeln('      bottomNavigationBar: Padding(');
      b.writeln('        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),');
      b.write(_flutterDock(navBlock, '        ', namedChild: true));
      b.writeln('      ),');
    }
    b.writeln('    );');
    b.writeln('  }');
    b.writeln('}');
    return b.toString();
  }

  static String _flutterDock(
    SukoonRecipeBlock block,
    String indent, {
    bool namedChild = false,
  }) {
    final StringBuffer b = StringBuffer();
    b.writeln('$indent${namedChild ? 'child: ' : ''}SukoonGlassDock(');
    b.writeln('$indent  selectedIndex: _navIndex,');
    b.writeln('$indent  onSelected: (int i) => setState(() => _navIndex = i),');
    b.writeln('$indent  items: <SukoonGlassDockItem>[');
    void item(String icon, String label) {
      b.writeln('$indent    const SukoonGlassDockItem(');
      b.writeln('$indent      icon: $icon,');
      b.writeln('$indent      label: $label,');
      b.writeln('$indent    ),');
    }

    b.writeln(
      '$indent    SukoonGlassDockItem('
      'icon: Icons.home_rounded, label: ${_dartString(block.label)}),',
    );
    item('Icons.explore_rounded', "'استكشف'");
    item('Icons.bookmark_rounded', "'المحفوظة'");
    item('Icons.person_rounded', "'حسابي'");
    b.writeln('$indent  ],');
    b.writeln('$indent),');
    return b.toString();
  }

  /// Multi-line `Text(label, style: …),` at [indent], dart-format
  /// shaped so generated files need no reformatting pass.
  static String _flutterText(
    String indent,
    String labelLiteral, {
    double size = 16,
    String weight = 'FontWeight.w800',
    double? height = 1.35,
  }) {
    final StringBuffer b = StringBuffer();
    b.writeln('${indent}Text(');
    b.writeln('$indent  $labelLiteral,');
    b.writeln('$indent  style: const TextStyle(');
    b.writeln('$indent    fontSize: ${_num(size)},');
    b.writeln('$indent    fontWeight: $weight,');
    if (height != null) {
      b.writeln('$indent    height: ${_num(height)},');
    }
    b.writeln('$indent  ),');
    b.writeln('$indent),');
    return b.toString();
  }

  /// `Expanded(child: Text(label, …)),` for toggle/slider rows.
  static String _flutterExpandedLabel(String indent, String labelLiteral) {
    final StringBuffer b = StringBuffer();
    b.writeln('${indent}      Expanded(');
    b.writeln('${indent}        child: Text(');
    b.writeln('$indent          $labelLiteral,');
    b.writeln('${indent}          style: const TextStyle(');
    b.writeln('${indent}            fontSize: 15.5,');
    b.writeln('${indent}            fontWeight: FontWeight.w700,');
    b.writeln('${indent}            height: 1.35,');
    b.writeln('${indent}          ),');
    b.writeln('${indent}        ),');
    b.writeln('${indent}      ),');
    return b.toString();
  }

  static String _flutterBlock(
    SukoonRecipeBlock block,
    int index,
    String tokens,
    SukoonRecipeBlock? firstIsland,
    bool dark,
  ) {
    const String ind = '              ';
    final String label = _dartString(block.label);
    final String radius = _num(block.radius);
    final StringBuffer b = StringBuffer();
    switch (block.type) {
      case SukoonRecipeBlockType.hero:
        final Color tint = block.tintColor;
        b.writeln('$ind// Hero block (${block.variant}).');
        b.writeln('${ind}Container(');
        b.writeln('${ind}  height: 168,');
        b.writeln('${ind}  padding: const EdgeInsets.all(20),');
        b.writeln('${ind}  decoration: BoxDecoration(');
        b.writeln('${ind}    borderRadius: BorderRadius.circular($radius),');
        b.writeln('${ind}    gradient: const LinearGradient(');
        b.writeln('${ind}      begin: Alignment.topCenter,');
        b.writeln('${ind}      end: Alignment.bottomCenter,');
        b.writeln(
          '${ind}      colors: <Color>[${_dartColor(tint)}, '
          'SukoonGlassColors.ivory],',
        );
        b.writeln('${ind}    ),');
        b.writeln('${ind}  ),');
        b.writeln('${ind}  child: Column(');
        b.writeln('${ind}    crossAxisAlignment: CrossAxisAlignment.start,');
        b.writeln('${ind}    children: <Widget>[');
        b.writeln('${ind}      const SukoonGlassSeed(size: 8),');
        b.writeln('${ind}      const Spacer(),');
        b.writeln('${ind}      Text(');
        b.writeln('${ind}        $label,');
        b.writeln('${ind}        style: const TextStyle(');
        b.writeln('${ind}          fontSize: 26,');
        b.writeln('${ind}          fontWeight: FontWeight.w800,');
        b.writeln('${ind}          color: SukoonGlassColors.ink,');
        b.writeln('${ind}          height: 1.3,');
        b.writeln('${ind}        ),');
        b.writeln('${ind}      ),');
        b.writeln('${ind}    ],');
        b.writeln('${ind}  ),');
        b.writeln('$ind),');
      case SukoonRecipeBlockType.button:
        b.writeln('${ind}SukoonGlassButton(');
        b.writeln('${ind}  label: $label,');
        b.writeln('${ind}  primary: ${block.variant == 'filled'},');
        b.writeln('${ind}  onPressed: () {');
        b.writeln('${ind}    // TODO: wire «${_comment(block.label)}».');
        b.writeln('${ind}  },');
        b.writeln('$ind),');
      case SukoonRecipeBlockType.toggle:
        b.writeln('${ind}SukoonGlassCard(');
        b.writeln('${ind}  tokens: $tokens.glass,');
        b.writeln('${ind}  radius: $radius,');
        b.writeln('${ind}  seedDot: true,');
        b.writeln('${ind}  child: Row(');
        b.writeln('${ind}    children: <Widget>[');
        b.write(_flutterExpandedLabel(ind, label));
        b.writeln('${ind}      SukoonGlassToggle(');
        b.writeln('${ind}        value: _toggle$index,');
        b.writeln(
          '${ind}        onChanged: (bool v) => '
          'setState(() => _toggle$index = v),',
        );
        b.writeln('${ind}      ),');
        b.writeln('${ind}    ],');
        b.writeln('${ind}  ),');
        b.writeln('$ind),');
      case SukoonRecipeBlockType.slider:
        b.writeln('${ind}SukoonGlassCard(');
        b.writeln('${ind}  tokens: $tokens.glass,');
        b.writeln('${ind}  radius: $radius,');
        b.writeln('${ind}  seedDot: true,');
        b.writeln('${ind}  child: Column(');
        b.writeln('${ind}    crossAxisAlignment: CrossAxisAlignment.stretch,');
        b.writeln('${ind}    children: <Widget>[');
        b.writeln('${ind}      Row(');
        b.writeln('${ind}        children: <Widget>[');
        b.write(_flutterExpandedLabel('${ind}    ', label));
        b.writeln(
          "${ind}          Text('\${(_slider$index * 100).round()}٪'),",
        );
        b.writeln('${ind}        ],');
        b.writeln('${ind}      ),');
        b.writeln('${ind}      const SizedBox(height: 10),');
        b.writeln('${ind}      SukoonGlassSlider(');
        b.writeln('${ind}        value: _slider$index,');
        b.writeln(
          '${ind}        onChanged: (double v) => '
          'setState(() => _slider$index = v),',
        );
        b.writeln('${ind}      ),');
        b.writeln('${ind}    ],');
        b.writeln('${ind}  ),');
        b.writeln('$ind),');
      case SukoonRecipeBlockType.card:
        final bool stat = block.variant == 'stat';
        b.writeln('${ind}SukoonGlassCard(');
        b.writeln('${ind}  tokens: $tokens.glass,');
        b.writeln('${ind}  radius: $radius,');
        b.writeln('${ind}  seedDot: true,');
        b.writeln('${ind}  child: Row(');
        b.writeln('${ind}    children: <Widget>[');
        b.writeln('${ind}      const Icon(Icons.dashboard_rounded, size: 26),');
        b.writeln('${ind}      const SizedBox(width: 12),');
        b.writeln('${ind}      Expanded(');
        b.writeln('${ind}        child: Column(');
        b.writeln(
          '${ind}          crossAxisAlignment: CrossAxisAlignment.start,',
        );
        b.writeln('${ind}          children: <Widget>[');
        b.write(_flutterText('${ind}            ', label));
        b.writeln('${ind}            const Text(');
        b.writeln(
          "${ind}              '${stat ? 'آخر تحديث من شوية' : 'ملاحظة هادئة محفوظة'}',",
        );
        b.writeln(
          '${ind}              style: TextStyle(fontSize: 12.5, height: 1.4),',
        );
        b.writeln('${ind}            ),');
        b.writeln('${ind}          ],');
        b.writeln('${ind}        ),');
        b.writeln('${ind}      ),');
        if (stat) {
          b.write(
            _flutterText(
              '${ind}      ',
              "'${(block.value * 100).round()}'",
              size: 22,
              height: null,
            ),
          );
        }
        b.writeln('${ind}    ],');
        b.writeln('${ind}  ),');
        b.writeln('$ind),');
      case SukoonRecipeBlockType.island:
        if (identical(block, firstIsland)) {
          b.writeln(
            '${ind}Center(child: SukoonIslandV5(data: $tokens.islandData)),',
          );
        } else {
          b.writeln('${ind}Center(');
          b.writeln('${ind}  child: SukoonIslandV5(');
          b.writeln('${ind}    data: SukoonIslandV5Data(');
          b.writeln(
            '${ind}      kind: SukoonIslandV5Kind.${_islandKind(block.variant)},',
          );
          b.writeln('${ind}      title: $label,');
          b.writeln(
            '${ind}      subtitle: '
            '${_dartString(_islandSubtitle(block.variant))},',
          );
          b.writeln('${ind}      icon: ${_islandIcon(block.variant)},');
          b.writeln('${ind}      progress: ${_num(block.value)},');
          b.writeln('${ind}    ),');
          b.writeln('${ind}  ),');
          b.writeln('$ind),');
        }
      case SukoonRecipeBlockType.nav:
        // Extra nav blocks render as an inline dock sharing state.
        b.write(_flutterDock(block, ind));
      case SukoonRecipeBlockType.list:
        final bool checks = block.variant == 'checks';
        b.write(_flutterText(ind, label));
        for (int r = 0; r < _listRows.length; r++) {
          b.writeln('${ind}const SizedBox(height: 10),');
          b.writeln('${ind}SukoonGlassListTile(');
          b.writeln(
            '${ind}  icon: ${checks ? (r < 2 ? 'Icons.check_circle_rounded' : 'Icons.radio_button_unchecked_rounded') : 'Icons.eco_rounded'},',
          );
          b.writeln('${ind}  title: ${_dartString(_listRows[r])},');
          b.writeln('${ind}  showChevron: ${!checks},');
          b.writeln('${ind}  onTap: () {},');
          b.writeln('$ind),');
        }
      case SukoonRecipeBlockType.chart:
        final List<double> values = _chartValues(block);
        b.writeln('${ind}SukoonGlassCard(');
        b.writeln('${ind}  tokens: $tokens.glass,');
        b.writeln('${ind}  radius: $radius,');
        b.writeln('${ind}  seedDot: true,');
        b.writeln('${ind}  child: Column(');
        b.writeln('${ind}    crossAxisAlignment: CrossAxisAlignment.stretch,');
        b.writeln('${ind}    children: <Widget>[');
        b.write(_flutterText('${ind}      ', label));
        b.writeln('${ind}      const SizedBox(height: 12),');
        if (block.variant == 'line') {
          b.writeln('${ind}      SukoonLineChart(');
          b.writeln('${ind}        height: 180,');
          b.writeln('${ind}        points: const <SukoonChartPoint>[');
          for (int p = 0; p < values.length; p++) {
            b.writeln(
              '${ind}          SukoonChartPoint(value: ${_num(values[p])}, '
              'label: ${_dartString(_dayLabels[p])}),',
            );
          }
          b.writeln('${ind}        ],');
          b.writeln('${ind}      ),');
        } else {
          b.writeln('${ind}      SukoonBarChart(');
          b.writeln('${ind}        height: 180,');
          b.writeln('${ind}        bars: const <SukoonBarData>[');
          for (int p = 0; p < values.length; p++) {
            b.writeln(
              '${ind}          SukoonBarData(value: ${_num(values[p])}, '
              'label: ${_dartString(_dayLabels[p])}),',
            );
          }
          b.writeln('${ind}        ],');
          b.writeln('${ind}      ),');
        }
        b.writeln('${ind}    ],');
        b.writeln('${ind}  ),');
        b.writeln('$ind),');
    }
    return b.toString();
  }

  // -- Web (React TSX + CSS) ------------------------------------------------

  /// A complete React component + stylesheet for [recipe].
  ///
  /// The TSX imports the real components from `@sukoon/ui-web` (glass
  /// surface / button / toggle / slider / dock / list tile, island
  /// multi, calm backdrop) and `./<webCssFileName>`; the CSS carries
  /// only the recipe tokens and page layout, so it layers cleanly on
  /// top of `@sukoon/ui-web/css`.
  static SukoonGeneratedWebCode generateWeb(
    SukoonCommunityRecipe recipe, {
    SukoonRecipeCodegenOptions options = const SukoonRecipeCodegenOptions(),
  }) {
    final String cls = _className(options);
    final String title = _title(recipe, options);
    final bool dark = options.dark;
    final SukoonPhotoThemePreset? photo = options.photoTheme;
    final Color tintColor = Color.lerp(
      SukoonGlassColors.sage,
      SukoonGlassColors.gold,
      _avgTint(recipe),
    )!;
    final Color seed = photo?.seed ?? tintColor;
    final Color primary =
        (dark ? photo?.primaryDark : photo?.primary) ?? tintColor;
    final Color accent =
        (dark ? photo?.accentDark : photo?.accent) ?? SukoonGlassColors.gold;
    final Color surface =
        (dark ? photo?.surfaceDark : photo?.surfaceLight) ??
        (dark ? const Color(0xFF20261C) : SukoonGlassColors.ivory);
    final Color glassTint =
        (dark ? photo?.glassTintDark : photo?.glassTintLight) ??
        const Color(0xFFFFFFFF);
    final double petal = _avgRadius(recipe);
    final SukoonRecipeBlock? navBlock = _firstOf(
      recipe,
      SukoonRecipeBlockType.nav,
    );

    // Which library components / hooks the TSX actually uses.
    final Set<String> used = <String>{'SukoonGlassBackdrop'};
    bool needsState = navBlock != null;
    for (final SukoonRecipeBlock block in recipe.blocks) {
      switch (block.type) {
        case SukoonRecipeBlockType.hero:
        case SukoonRecipeBlockType.card:
        case SukoonRecipeBlockType.chart:
          used.add('SukoonGlassSurface');
        case SukoonRecipeBlockType.button:
          used.add('SukoonGlassButton');
        case SukoonRecipeBlockType.toggle:
          used.addAll(<String>['SukoonGlassSurface', 'SukoonGlassToggle']);
          needsState = true;
        case SukoonRecipeBlockType.slider:
          used.addAll(<String>['SukoonGlassSurface', 'SukoonGlassSlider']);
          needsState = true;
        case SukoonRecipeBlockType.island:
          used.add('SukoonIslandMulti');
        case SukoonRecipeBlockType.nav:
          used.add('SukoonGlassDock');
        case SukoonRecipeBlockType.list:
          used.addAll(<String>['SukoonGlassSurface', 'SukoonGlassListTile']);
      }
    }
    final List<String> imports = used.toList()..sort();

    final StringBuffer b = StringBuffer();
    b.writeln('// Generated by Sukoon UI v19 recipe codegen — do not edit by');
    b.writeln('// hand; edit the recipe in the studio and regenerate.');
    b.writeln(
      '// Recipe: ${_comment(recipe.name)} v${_comment(recipe.version)} '
      'by ${_comment(recipe.author)}',
    );
    b.writeln('// Requires: react, @sukoon/ui-web (+ its CSS, imported');
    b.writeln('// below) and ./${options.webCssFileName} beside this file.');
    if (needsState) {
      b.writeln("import { useState } from 'react';");
    }
    b.writeln('import {');
    for (final String name in imports) {
      b.writeln('  $name,');
    }
    b.writeln("} from '@sukoon/ui-web';");
    b.writeln("import '@sukoon/ui-web/css';");
    b.writeln("import './${options.webCssFileName}';");
    b.writeln();
    b.writeln('export default function $cls() {');
    for (int i = 0; i < recipe.blocks.length; i++) {
      final SukoonRecipeBlock block = recipe.blocks[i];
      if (block.type == SukoonRecipeBlockType.toggle) {
        b.writeln(
          '  const [toggle$i, setToggle$i] = '
          'useState(${block.value >= 0.5});',
        );
      } else if (block.type == SukoonRecipeBlockType.slider) {
        b.writeln(
          '  const [slider$i, setSlider$i] = useState(${_num(block.value)});',
        );
      }
    }
    if (navBlock != null) {
      b.writeln("  const [nav, setNav] = useState('home');");
    }
    b.writeln('  return (');
    b.writeln(
      '    <main className="sk-recipe${dark ? ' sk-recipe--dark' : ''}'
      '${navBlock == null ? '' : ' sk-recipe--dock'}" dir="rtl" lang="ar">',
    );
    b.writeln(
      '      <SukoonGlassBackdrop fixed wash="${dark ? 'onyx-olive' : 'sage'}" />',
    );
    b.writeln('      <div className="sk-recipe__column">');
    b.writeln(
      '        <h1 className="sk-recipe__title">${_jsxText(title)}</h1>',
    );
    if (recipe.blocks.isEmpty) {
      b.writeln(
        '        <p>${_jsxText('وصفة فاضية — ضيف كتل من الاستوديو')}</p>',
      );
    }
    bool navPlaced = false;
    for (int i = 0; i < recipe.blocks.length; i++) {
      final SukoonRecipeBlock block = recipe.blocks[i];
      if (block.type == SukoonRecipeBlockType.nav && !navPlaced) {
        navPlaced = true;
        continue; // rendered as the fixed dock after the column
      }
      b.write(_webBlock(block, i));
    }
    b.writeln('      </div>');
    if (navBlock != null) {
      b.writeln('      {/* Nav block → fixed glass dock. */}');
      b.write(_webDock(navBlock, '      ', fixed: true));
    }
    b.writeln('    </main>');
    b.writeln('  );');
    b.writeln('}');

    final String css = _webCss(
      recipe: recipe,
      dark: dark,
      seed: seed,
      primary: primary,
      accent: accent,
      surface: surface,
      glassTint: glassTint,
      petal: petal,
    );
    return SukoonGeneratedWebCode(tsx: b.toString(), css: css);
  }

  static String _webDock(
    SukoonRecipeBlock block,
    String indent, {
    required bool fixed,
  }) {
    final StringBuffer b = StringBuffer();
    b.writeln('${indent}<SukoonGlassDock');
    if (fixed) {
      b.writeln('$indent  fixed');
    }
    b.writeln('$indent  seedTint');
    b.writeln('$indent  value={nav}');
    b.writeln('$indent  onChange={setNav}');
    b.writeln('$indent  items={[');
    b.writeln(
      "$indent    { value: 'home', label: ${_jsString(block.label)} },",
    );
    b.writeln("$indent    { value: 'explore', label: 'استكشف' },");
    b.writeln("$indent    { value: 'saved', label: 'المحفوظة' },");
    b.writeln("$indent    { value: 'account', label: 'حسابي' },");
    b.writeln('$indent  ]}');
    b.writeln('$indent/>');
    return b.toString();
  }

  static String _webBlock(SukoonRecipeBlock block, int index) {
    const String ind = '        ';
    final String label = _jsxText(block.label);
    final StringBuffer b = StringBuffer();
    switch (block.type) {
      case SukoonRecipeBlockType.hero:
        b.writeln('$ind{/* Hero block (${block.variant}). */}');
        b.writeln(
          '$ind<SukoonGlassSurface hero className="sk-recipe__hero" '
          'style={{ background: '
          "'linear-gradient(180deg, ${_cssColor(block.tintColor)}, "
          "#F4F1E6)' }}>",
        );
        b.writeln('$ind  <span className="sk-recipe__seed" aria-hidden />');
        b.writeln('$ind  <h2>$label</h2>');
        b.writeln('$ind</SukoonGlassSurface>');
      case SukoonRecipeBlockType.button:
        final String variant = block.variant == 'filled' ? 'primary' : 'glass';
        b.writeln('$ind<SukoonGlassButton variant="$variant" block');
        b.writeln(
          '$ind  onClick={() => { /* TODO: wire '
          '${_comment(block.label)} */ }}>',
        );
        b.writeln('$ind  $label');
        b.writeln('$ind</SukoonGlassButton>');
      case SukoonRecipeBlockType.toggle:
        b.writeln('$ind<SukoonGlassSurface className="sk-recipe__row">');
        b.writeln('$ind  <span>$label</span>');
        b.writeln(
          '$ind  <SukoonGlassToggle checked={toggle$index} '
          'onCheckedChange={setToggle$index} '
          'aria-label={${_jsString(block.label)}} />',
        );
        b.writeln('$ind</SukoonGlassSurface>');
      case SukoonRecipeBlockType.slider:
        b.writeln('$ind<SukoonGlassSurface className="sk-recipe__stack">');
        b.writeln('$ind  <div className="sk-recipe__row">');
        b.writeln('$ind    <span>$label</span>');
        b.writeln('$ind    <strong>{Math.round(slider$index * 100)}٪</strong>');
        b.writeln('$ind  </div>');
        b.writeln(
          '$ind  <SukoonGlassSlider value={Math.round(slider$index * 100)}',
        );
        b.writeln(
          '$ind    onChange={(e) => '
          'setSlider$index(Number(e.target.value) / 100)}',
        );
        b.writeln('$ind    aria-label={${_jsString(block.label)}} />');
        b.writeln('$ind</SukoonGlassSurface>');
      case SukoonRecipeBlockType.card:
        final bool stat = block.variant == 'stat';
        b.writeln('$ind<SukoonGlassSurface className="sk-recipe__row">');
        b.writeln('$ind  <span className="sk-recipe__seed" aria-hidden />');
        b.writeln('$ind  <div className="sk-recipe__grow">');
        b.writeln('$ind    <strong>$label</strong>');
        b.writeln(
          '$ind    <p>${_jsxText(stat ? 'آخر تحديث من شوية' : 'ملاحظة هادئة محفوظة')}</p>',
        );
        b.writeln('$ind  </div>');
        if (stat) {
          b.writeln(
            '$ind  <strong className="sk-recipe__stat">'
            '${(block.value * 100).round()}</strong>',
          );
        }
        b.writeln('$ind</SukoonGlassSurface>');
      case SukoonRecipeBlockType.island:
        final String kind = switch (block.variant) {
          'delivery' => 'delivery',
          'focus' => 'timer',
          _ => 'music',
        };
        b.writeln('$ind<div className="sk-recipe__island">');
        b.writeln('$ind  <SukoonIslandMulti activities={[{');
        b.writeln("$ind    id: 'recipe-island-$index',");
        b.writeln("$ind    kind: '$kind',");
        b.writeln('$ind    title: ${_jsString(block.label)},');
        b.writeln(
          '$ind    subtitle: '
          '${_jsString(_islandSubtitle(block.variant))},',
        );
        b.writeln('$ind    progress: ${_num(block.value)},');
        b.writeln("$ind    priority: 'high',");
        b.writeln('$ind  }]} />');
        b.writeln('$ind</div>');
      case SukoonRecipeBlockType.nav:
        b.write(_webDock(block, ind, fixed: false));
      case SukoonRecipeBlockType.list:
        final bool checks = block.variant == 'checks';
        b.writeln('$ind<SukoonGlassSurface className="sk-recipe__stack">');
        b.writeln('$ind  <h3>$label</h3>');
        for (int r = 0; r < _listRows.length; r++) {
          b.writeln(
            '$ind  <SukoonGlassListTile '
            "icon={${_jsString(checks ? (r < 2 ? '✓' : '○') : '●')}}",
          );
          b.writeln(
            '$ind    title={${_jsString(_listRows[r])}} '
            'chevron={${!checks}} />',
          );
        }
        b.writeln('$ind</SukoonGlassSurface>');
      case SukoonRecipeBlockType.chart:
        final List<double> values = _chartValues(block);
        b.writeln('$ind<SukoonGlassSurface className="sk-recipe__stack">');
        b.writeln('$ind  <h3>$label</h3>');
        if (block.variant == 'line') {
          final String points = <String>[
            for (int p = 0; p < values.length; p++)
              '${(p * 100 / (values.length - 1)).toStringAsFixed(1)},'
                  '${(100 - values[p]).toStringAsFixed(1)}',
          ].join(' ');
          b.writeln(
            '$ind  <svg className="sk-recipe__line" viewBox="0 0 100 100" '
            'preserveAspectRatio="none" role="img" '
            'aria-label={${_jsString(block.label)}}>',
          );
          b.writeln(
            '$ind    <polyline points="$points" fill="none" '
            'stroke="var(--sk-recipe-primary)" strokeWidth="2.5" '
            'strokeLinecap="round" strokeLinejoin="round" />',
          );
          b.writeln('$ind  </svg>');
        } else {
          b.writeln(
            '$ind  <div className="sk-recipe__bars" role="img" '
            'aria-label={${_jsString(block.label)}}>',
          );
          for (int p = 0; p < values.length; p++) {
            b.writeln(
              "$ind    <span style={{ height: "
              "'${values[p].round()}%' }} "
              'title={${_jsString(_dayLabels[p])}} />',
            );
          }
          b.writeln('$ind  </div>');
        }
        b.writeln('$ind</SukoonGlassSurface>');
    }
    return b.toString();
  }

  static String _webCss({
    required SukoonCommunityRecipe recipe,
    required bool dark,
    required Color seed,
    required Color primary,
    required Color accent,
    required Color surface,
    required Color glassTint,
    required double petal,
  }) {
    final String p = _num(petal);
    final String seedCorner = _num(petal * 0.38);
    return '''
/* Generated by Sukoon UI v19 recipe codegen.
   Recipe: ${_comment(recipe.name)} v${_comment(recipe.version)} by ${_comment(recipe.author)}
   Layers on top of @sukoon/ui-web/css — calm glass, no glow. */

.sk-recipe {
  --sk-recipe-seed: ${_cssColor(seed)};
  --sk-recipe-primary: ${_cssColor(primary)};
  --sk-recipe-accent: ${_cssColor(accent)};
  --sk-recipe-surface: ${_cssColor(surface)};
  --sk-recipe-glass-tint: ${_cssColor(glassTint)};
  --sk-recipe-island: #0B0C0B;
  --sk-recipe-petal: ${p}px ${p}px ${seedCorner}px ${p}px;
  min-height: 100dvh;
  background: var(--sk-recipe-surface);
  color: ${dark ? '#F2F0E6' : '#1E241E'};
  font-family: 'IBM Plex Sans Arabic', system-ui, sans-serif;
}
.sk-recipe--dock { padding-bottom: 112px; }
.sk-recipe__column {
  position: relative;
  max-width: 760px;
  margin: 0 auto;
  padding: 28px 20px 48px;
  display: flex;
  flex-direction: column;
  gap: 14px;
}
.sk-recipe__title { font-size: 26px; font-weight: 800; margin: 4px 0 6px; }
.sk-recipe__hero {
  min-height: 168px;
  border-radius: var(--sk-recipe-petal);
  display: flex;
  flex-direction: column;
  justify-content: flex-end;
  gap: 10px;
  color: #1E241E;
}
.sk-recipe__hero h2 { font-size: 26px; font-weight: 800; margin: 0; }
.sk-recipe__seed {
  width: 8px; height: 8px; flex: none;
  border-radius: 50% 50% 50% 2px;
  background: var(--sk-recipe-accent);
}
.sk-recipe__row {
  display: flex; align-items: center; gap: 12px;
  border-radius: var(--sk-recipe-petal);
}
.sk-recipe__stack {
  display: flex; flex-direction: column; gap: 12px;
  border-radius: var(--sk-recipe-petal);
}
.sk-recipe__stack h3 { margin: 0; font-size: 16px; font-weight: 800; }
.sk-recipe__grow { flex: 1; min-width: 0; }
.sk-recipe__grow p { margin: 2px 0 0; font-size: 12.5px; opacity: .72; }
.sk-recipe__stat { font-size: 22px; font-weight: 800; }
.sk-recipe__island { display: flex; justify-content: center; }
.sk-recipe__bars {
  height: 150px;
  display: flex; align-items: flex-end; gap: 8px;
}
.sk-recipe__bars span {
  flex: 1;
  border-radius: 8px 8px 3px 3px;
  background: var(--sk-recipe-primary);
  opacity: .82;
}
.sk-recipe__bars span:last-child {
  background: var(--sk-recipe-accent);
  opacity: 1;
}
.sk-recipe__line { width: 100%; height: 150px; }

@media (prefers-reduced-motion: reduce) {
  .sk-recipe * { transition: none !important; animation: none !important; }
}
''';
  }
}

// ---------------------------------------------------------------------------
// Platform previews
// ---------------------------------------------------------------------------

/// The frames [SukoonRecipePlatformPreview] can render a recipe in.
enum SukoonRecipePreviewPlatform {
  phone('هاتف', Icons.smartphone_rounded, 390, 844, 44),
  tablet('تابلت', Icons.tablet_mac_rounded, 834, 1112, 32),
  web('ويب', Icons.language_rounded, 1280, 800, 20);

  const SukoonRecipePreviewPlatform(
    this.label,
    this.icon,
    this.frameWidth,
    this.frameHeight,
    this.frameRadius,
  );

  /// Arabic switcher label.
  final String label;
  final IconData icon;

  /// Logical size the block list is laid out at before scaling.
  final double frameWidth;
  final double frameHeight;

  /// Outer frame corner radius.
  final double frameRadius;

  /// Content column cap inside the frame (responsive behaviour).
  double get contentMaxWidth => switch (this) {
    SukoonRecipePreviewPlatform.phone => frameWidth,
    SukoonRecipePreviewPlatform.tablet => 560,
    SukoonRecipePreviewPlatform.web => 760,
  };
}

/// Renders a recipe's block list inside phone / tablet / web frames.
///
/// The list is laid out at the frame's real logical size, then scaled
/// to fit the available space (never upscaled), so proportions and
/// the responsive content column read honestly on every platform.
/// Switcher chips change frames; [onPlatformChanged] reports picks.
class SukoonRecipePlatformPreview extends StatefulWidget {
  const SukoonRecipePlatformPreview({
    super.key,
    required this.recipe,
    this.dark = false,
    this.initialPlatform = SukoonRecipePreviewPlatform.phone,
    this.maxPreviewHeight = 620,
    this.onPlatformChanged,
  });

  final SukoonCommunityRecipe recipe;
  final bool dark;
  final SukoonRecipePreviewPlatform initialPlatform;

  /// Tallest the scaled frame may get on screen.
  final double maxPreviewHeight;
  final ValueChanged<SukoonRecipePreviewPlatform>? onPlatformChanged;

  @override
  State<SukoonRecipePlatformPreview> createState() =>
      _SukoonRecipePlatformPreviewState();
}

class _SukoonRecipePlatformPreviewState
    extends State<SukoonRecipePlatformPreview> {
  late SukoonRecipePreviewPlatform _platform = widget.initialPlatform;

  void _pick(SukoonRecipePreviewPlatform platform) {
    if (platform == _platform) return;
    setState(() => _platform = platform);
    widget.onPlatformChanged?.call(platform);
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    final Color ink = sukoonGlassInk(dark);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final SukoonRecipePreviewPlatform platform
                in SukoonRecipePreviewPlatform.values)
              _chip(platform, ink),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double maxWidth = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : _platform.frameWidth;
            final double scale = math.min(
              1,
              math.min(
                maxWidth / _platform.frameWidth,
                widget.maxPreviewHeight / _platform.frameHeight,
              ),
            );
            return Center(
              child: SizedBox(
                width: _platform.frameWidth * scale,
                height: _platform.frameHeight * scale,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: _platform.frameWidth,
                    height: _platform.frameHeight,
                    child: _frame(dark),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _chip(SukoonRecipePreviewPlatform platform, Color ink) {
    final bool selected = platform == _platform;
    return Semantics(
      button: true,
      selected: selected,
      label: 'معاينة ${platform.label}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => _pick(platform),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? SukoonGlassColors.sage
                : ink.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                platform.icon,
                size: 16,
                color: selected ? const Color(0xFFF7F5EC) : ink,
              ),
              const SizedBox(width: 7),
              Text(
                platform.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? const Color(0xFFF7F5EC) : ink,
                  height: 1.3,
                ),
              ),
              if (selected) ...<Widget>[
                const SizedBox(width: 7),
                const SukoonGlassSeed(
                  size: 5,
                  color: SukoonGlassColors.goldSoft,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _frame(bool dark) {
    final SukoonRecipePreviewPlatform platform = _platform;
    return Semantics(
      label:
          'معاينة ${platform.label} لوصفة ${widget.recipe.name} '
          '(${widget.recipe.blocks.length} كتلة)',
      child: Container(
        decoration: BoxDecoration(
          color: SukoonGlassColors.island,
          borderRadius: BorderRadius.circular(platform.frameRadius),
        ),
        padding: const EdgeInsets.all(10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(platform.frameRadius - 8),
          child: SukoonCalmBackdropV16(
            preset: dark
                ? SukoonCalmBackdropPresetV16.oliveNight
                : SukoonCalmBackdropPresetV16.meadow,
            animate: false,
            child: Column(
              children: <Widget>[
                _chrome(platform),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: platform.contentMaxWidth,
                      ),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const SukoonGlassSeed(size: 7),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  widget.recipe.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: sukoonGlassInk(dark),
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          for (
                            int i = 0;
                            i < widget.recipe.blocks.length;
                            i++
                          ) ...<Widget>[
                            SukoonRecipeBlockPreview(
                              block: widget.recipe.blocks[i],
                              dark: dark,
                            ),
                            if (i < widget.recipe.blocks.length - 1)
                              const SizedBox(height: 14),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Frame chrome: island pill on phone/tablet, browser bar on web.
  Widget _chrome(SukoonRecipePreviewPlatform platform) {
    if (platform == SukoonRecipePreviewPlatform.web) {
      return Container(
        margin: const EdgeInsets.fromLTRB(14, 12, 14, 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: SukoonGlassColors.island,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          children: <Widget>[
            for (int i = 0; i < 3; i++) ...<Widget>[
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: SukoonGlassColors.inkDark.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
            ],
            const SizedBox(width: 6),
            const Icon(
              Icons.lock_rounded,
              size: 13,
              color: SukoonGlassColors.goldSoft,
            ),
            const SizedBox(width: 6),
            const Flexible(
              child: Text(
                'sukoon.app/recipe',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: SukoonGlassColors.inkDark,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const SukoonGlassSeed(size: 6),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Center(
        child: Container(
          width: platform == SukoonRecipePreviewPlatform.phone ? 118 : 92,
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: SukoonGlassColors.island,
            borderRadius: BorderRadius.circular(99),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[SukoonGlassSeed(size: 6), _IslandLens()],
          ),
        ),
      ),
    );
  }
}

/// The camera lens dot inside the preview island pill.
class _IslandLens extends StatelessWidget {
  const _IslandLens();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(
        color: SukoonGlassColors.islandLens,
        shape: BoxShape.circle,
      ),
    );
  }
}
