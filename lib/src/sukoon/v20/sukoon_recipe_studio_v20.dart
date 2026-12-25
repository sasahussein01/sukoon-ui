// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v20 — Recipe Studio: controls, live preview, editable code.
///
/// v18 gave recipes a block model ([SukoonCommunityRecipe] of
/// [SukoonRecipeBlock]s) and v19 compiled them to runnable Flutter /
/// web code ([SukoonRecipeCodeGenerator]). v20 closes the loop in one
/// calm surface:
///
/// * [SukoonRecipeStudioV20] is a responsive split view —
///   **controls | live preview | code** on wide screens, stacked on
///   narrow ones. Editing the title, accent, petal radius, glass
///   blur, dark mode or island toggle updates one
///   [SukoonRecipeStudioModel]; the preview re-renders and the
///   generated Dart code text updates in the same frame.
/// * The code pane is a real [TextField]. [SukoonRecipeCodeParser]
///   parses the generated subset back into model edits, so
///   model → code → parse → model round-trips exactly for the
///   supported fields. Parse problems are reported calmly in Arabic
///   under the pane; the parser never throws and the last good model
///   stays on screen.
/// * [SukoonRecipeStudioModel.toCommunityRecipe] bridges back to the
///   v18 recipe model, and
///   [SukoonRecipeStudioModel.fullFlutterCode] hands that recipe to
///   the v19 generator for a complete runnable app.
///
/// Honest scope: the parser understands only the documented token
/// subset (see [SukoonRecipeCodeParser]); it is not a Dart parser.
/// Everything else in the pane is ignored, not executed.
///
/// Calm frosted glass, black island, petal corners, gold seed,
/// Arabic RTL, and no glow anywhere.
library;

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalMaterialLocalizations, GlobalWidgetsLocalizations;

import '../glass/sukoon_glass_controls.dart';
import '../glass/sukoon_glass_tokens.dart';
import '../v18/sukoon_recipe_studio_v18.dart';
import '../v19/sukoon_recipe_codegen_v19.dart';

// ---------------------------------------------------------------------------
// Model
// ---------------------------------------------------------------------------

/// The editable recipe knobs the studio owns.
///
/// Immutable value type with exact equality — that equality is what
/// the code round-trip guarantees for the supported fields.
@immutable
class SukoonRecipeStudioModel {
  const SukoonRecipeStudioModel({
    this.title = 'صباح هادئ',
    this.accent = SukoonGlassColors.gold,
    this.petalRadius = 28,
    this.glassBlur = 22,
    this.dark = false,
    this.island = true,
  }) : assert(petalRadius >= 0 && petalRadius <= 48),
       assert(glassBlur >= 0 && glassBlur <= 40);

  /// App / hero title shown in the preview and emitted as `title`.
  final String title;

  /// Accent colour (seed, primary action, highlights).
  final Color accent;

  /// Petal corner radius, 0–48.
  final double petalRadius;

  /// Frosted-glass backdrop blur sigma, 0–40.
  final double glassBlur;

  /// Dark (onyx-olive night) preview + generated theme.
  final bool dark;

  /// Show the black island pill / enable the island host.
  final bool island;

  /// Calm accent choices offered by the studio swatches.
  static const List<SukoonRecipeAccentChoice> accentChoices =
      <SukoonRecipeAccentChoice>[
        SukoonRecipeAccentChoice('ذهبي البذرة', SukoonGlassColors.gold),
        SukoonRecipeAccentChoice('مريمية', SukoonGlassColors.sage),
        SukoonRecipeAccentChoice('زيتوني', SukoonGlassColors.olive),
        SukoonRecipeAccentChoice('ذهبي فاتح', SukoonGlassColors.goldSoft),
        SukoonRecipeAccentChoice('مريمية فاتحة', SukoonGlassColors.sageSoft),
      ];

  SukoonRecipeStudioModel copyWith({
    String? title,
    Color? accent,
    double? petalRadius,
    double? glassBlur,
    bool? dark,
    bool? island,
  }) {
    return SukoonRecipeStudioModel(
      title: title ?? this.title,
      accent: accent ?? this.accent,
      petalRadius: (petalRadius ?? this.petalRadius).clamp(0, 48),
      glassBlur: (glassBlur ?? this.glassBlur).clamp(0, 40),
      dark: dark ?? this.dark,
      island: island ?? this.island,
    );
  }

  /// The editable Dart code for this model (the round-trip subset).
  String get generatedCode => SukoonRecipeCodeEmitter.emit(this);

  /// Bridge to the v18 community-recipe model: the same knobs become
  /// hero / button / toggle / slider / card blocks (plus an island
  /// block when [island] is on), all wearing [petalRadius].
  SukoonCommunityRecipe toCommunityRecipe({String author = 'سكون'}) {
    SukoonRecipeBlock block(
      SukoonRecipeBlockType type,
      String label, {
      double value = 0.62,
    }) {
      return SukoonRecipeBlock(
        id: 'studio-${type.name}',
        type: type,
        props: <String, Object?>{
          'label': label,
          'variant': type.variants.first,
          'radius': petalRadius,
          'tint': 0.35,
          'value': value,
        },
      );
    }

    return SukoonCommunityRecipe(
      name: title.trim().isEmpty ? 'وصفة سكون' : title.trim(),
      author: author,
      blocks: <SukoonRecipeBlock>[
        if (island) block(SukoonRecipeBlockType.island, 'يُشغَّل الآن'),
        block(SukoonRecipeBlockType.hero, title),
        block(SukoonRecipeBlockType.button, 'ابدأ بهدوء'),
        block(
          SukoonRecipeBlockType.toggle,
          'الوضع الليلي',
          value: dark ? 1 : 0,
        ),
        block(SukoonRecipeBlockType.slider, 'إضاءة الشاشة'),
        block(SukoonRecipeBlockType.card, 'رصيد الهدوء'),
      ],
    );
  }

  /// A complete runnable Flutter app for this model, via the v19
  /// generator ([SukoonRecipeCodeGenerator.generateFlutter]).
  String get fullFlutterCode => SukoonRecipeCodeGenerator.generateFlutter(
    toCommunityRecipe(),
    options: SukoonRecipeCodegenOptions(
      appTitle: title,
      dark: dark,
      islandHost: island,
    ),
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonRecipeStudioModel &&
      other.title == title &&
      other.accent == accent &&
      other.petalRadius == petalRadius &&
      other.glassBlur == glassBlur &&
      other.dark == dark &&
      other.island == island;

  @override
  int get hashCode =>
      Object.hash(title, accent, petalRadius, glassBlur, dark, island);

  @override
  String toString() =>
      'SukoonRecipeStudioModel(title: $title, accent: $accent, '
      'petalRadius: $petalRadius, glassBlur: $glassBlur, '
      'dark: $dark, island: $island)';
}

/// One named accent swatch in the studio.
@immutable
class SukoonRecipeAccentChoice {
  const SukoonRecipeAccentChoice(this.labelAr, this.color);

  final String labelAr;
  final Color color;
}

// ---------------------------------------------------------------------------
// Code emission (the editable subset)
// ---------------------------------------------------------------------------

/// Emits the editable Dart subset for a [SukoonRecipeStudioModel].
///
/// The output is a tokens class plus a small preview widget that reads
/// it. The six token lines are the contract [SukoonRecipeCodeParser]
/// understands; keep their names stable.
abstract final class SukoonRecipeCodeEmitter {
  static String emit(SukoonRecipeStudioModel model) {
    final String hex = model.accent
        .toARGB32()
        .toRadixString(16)
        .padLeft(8, '0')
        .toUpperCase();
    return '''
// Sukoon UI v20 — وصفة مولّدة من الاستوديو.
// عدّل القيم الستّ تحت وارجع بيها للاستوديو؛ هيتعرّف عليها.
// Calm frosted glass, petal corners, gold seed, no glow.
import 'package:sukoon_ui/sukoon_ui.dart';

abstract final class RecipeStudioTokens {
  static const String title = ${_dartString(model.title)};
  static const Color accent = Color(0x$hex);
  static const double petalRadius = ${_num(model.petalRadius)};
  static const double glassBlur = ${_num(model.glassBlur)};
  static const bool dark = ${model.dark};
  static const bool island = ${model.island};
}

// المعاينة بتقرأ التوكنز دي: جزيرة سوداء (لو مفعّلة)، بطاقة زجاجية
// بزوايا بتلة وبذرة ذهبية، وزر بلون التمييز — من غير أي توهّج.
''';
  }

  static String _num(double v) {
    final String s = v.toStringAsFixed(2);
    return s.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static String _dartString(String text) {
    final String escaped = text
        .replaceAll(r'\', r'\\')
        .replaceAll(r'$', r'\$')
        .replaceAll("'", r"\'")
        .replaceAll('\n', r'\n')
        .replaceAll('\r', r'\r');
    return "'$escaped'";
  }
}

// ---------------------------------------------------------------------------
// Tolerant parser for the generated subset
// ---------------------------------------------------------------------------

/// Outcome of [SukoonRecipeCodeParser.parse]. Never throws.
@immutable
class SukoonRecipeParseResult {
  const SukoonRecipeParseResult({
    required this.model,
    required this.errorsAr,
    required this.recognizedFields,
  });

  /// The edited model, or null when nothing usable was recognized.
  /// When some fields parsed and others were malformed, this carries
  /// the good edits on top of the fallback model.
  final SukoonRecipeStudioModel? model;

  /// Calm Arabic problems, one per malformed recognized field.
  final List<String> errorsAr;

  /// Names of the supported fields that were found and applied.
  final List<String> recognizedFields;

  bool get isValid => model != null && errorsAr.isEmpty;
  bool get hasModel => model != null;
}

/// Tolerant parser for the studio's generated code subset.
///
/// Supported — and only these — fields, in any order, with flexible
/// spacing and either quote style:
///
/// * `title = '…'` (also v19-style `title: '…'`)
/// * `accent = Color(0xFFB9975B)` or `accent = '#B9975B'`
/// * `petalRadius = 28` (also `radius: 28`)
/// * `glassBlur = 22` (also `blur: 22`)
/// * `dark = true|false` (also `themeMode: ThemeMode.dark|light`)
/// * `island = true|false` (also `island: true|false`)
///
/// Numbers outside their calm range are clamped. A field that is
/// present but malformed produces an Arabic error and is skipped;
/// unrecognized text is ignored. This is deliberately not a Dart
/// parser and never executes anything.
abstract final class SukoonRecipeCodeParser {
  static SukoonRecipeParseResult parse(
    String code, {
    SukoonRecipeStudioModel fallback = const SukoonRecipeStudioModel(),
  }) {
    final List<String> errors = <String>[];
    final List<String> recognized = <String>[];
    SukoonRecipeStudioModel model = fallback;

    // -- title ------------------------------------------------------
    final RegExpMatch? titleMatch = RegExp(
      r'''title\s*[:=]\s*('(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*")''',
    ).firstMatch(code);
    if (titleMatch != null) {
      model = model.copyWith(title: _unescape(titleMatch.group(1)!));
      recognized.add('title');
    } else if (RegExp(r'\btitle\s*[:=]').hasMatch(code)) {
      errors.add('العنوان مش مكتوب كنص بين علامات تنصيص.');
    }

    // -- accent -----------------------------------------------------
    final RegExpMatch? accentHex = RegExp(
      r'accent\s*[:=]\s*(?:const\s+)?Color\(\s*0x([0-9A-Fa-f]{6,8})\s*\)',
    ).firstMatch(code);
    final RegExpMatch? accentCss = RegExp(
      r'''accent\s*[:=]\s*['"]#([0-9A-Fa-f]{6,8})['"]''',
    ).firstMatch(code);
    final String? accentRaw = accentHex?.group(1) ?? accentCss?.group(1);
    if (accentRaw != null) {
      final int value = int.parse(accentRaw, radix: 16);
      model = model.copyWith(
        accent: Color(accentRaw.length == 6 ? 0xFF000000 | value : value),
      );
      recognized.add('accent');
    } else if (RegExp(r'\baccent\s*[:=]').hasMatch(code)) {
      errors.add('لون التمييز مش مفهوم — اكتبه زي Color(0xFFB9975B).');
    }

    // -- numbers ----------------------------------------------------
    model = _number(
      code,
      names: const <String>['petalRadius', 'radius'],
      field: 'petalRadius',
      labelAr: 'نصف قطر البتلة',
      min: 0,
      max: 48,
      apply: (double v) => model = model.copyWith(petalRadius: v),
      recognized: recognized,
      errors: errors,
      current: () => model,
    );
    model = _number(
      code,
      names: const <String>['glassBlur', 'blur'],
      field: 'glassBlur',
      labelAr: 'ضبابية الزجاج',
      min: 0,
      max: 40,
      apply: (double v) => model = model.copyWith(glassBlur: v),
      recognized: recognized,
      errors: errors,
      current: () => model,
    );

    // -- booleans ---------------------------------------------------
    final bool? dark = _bool(code, 'dark');
    if (dark != null) {
      model = model.copyWith(dark: dark);
      recognized.add('dark');
    } else if (RegExp(r'\bdark\s*[:=]').hasMatch(code)) {
      errors.add('الوضع الليلي لازم يكون true أو false.');
    } else {
      final RegExpMatch? theme = RegExp(
        r'themeMode\s*[:=]\s*ThemeMode\.(dark|light)',
      ).firstMatch(code);
      if (theme != null) {
        model = model.copyWith(dark: theme.group(1) == 'dark');
        recognized.add('dark');
      }
    }

    final bool? island = _bool(code, 'island');
    if (island != null) {
      model = model.copyWith(island: island);
      recognized.add('island');
    } else if (RegExp(r'\bisland\s*[:=]').hasMatch(code)) {
      errors.add('الجزيرة لازم تكون true أو false.');
    }

    if (recognized.isEmpty) {
      return SukoonRecipeParseResult(
        model: null,
        errorsAr: <String>[
          if (errors.isEmpty)
            'مش لاقي أي قيمة معروفة في الكود — جرّب تعدّل التوكنز الستّة.'
          else
            ...errors,
        ],
        recognizedFields: recognized,
      );
    }
    return SukoonRecipeParseResult(
      model: model,
      errorsAr: errors,
      recognizedFields: recognized,
    );
  }

  static SukoonRecipeStudioModel _number(
    String code, {
    required List<String> names,
    required String field,
    required String labelAr,
    required double min,
    required double max,
    required void Function(double) apply,
    required List<String> recognized,
    required List<String> errors,
    required SukoonRecipeStudioModel Function() current,
  }) {
    for (final String name in names) {
      final RegExpMatch? match = RegExp(
        '\\b$name\\s*[:=]\\s*(-?\\d+(?:\\.\\d+)?)',
      ).firstMatch(code);
      if (match != null) {
        final double value = double.parse(match.group(1)!).clamp(min, max);
        apply(value);
        recognized.add(field);
        return current();
      }
      if (RegExp('\\b$name\\s*[:=]').hasMatch(code)) {
        errors.add('$labelAr مش رقم مفهوم.');
        return current();
      }
    }
    return current();
  }

  static bool? _bool(String code, String name) {
    final RegExpMatch? match = RegExp('\\b$name\\s*[:=]\\s*(true|false)\\b')
        .firstMatch(code);
    if (match == null) return null;
    return match.group(1) == 'true';
  }

  static String _unescape(String literal) {
    final String body = literal.substring(1, literal.length - 1);
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < body.length; i++) {
      final String ch = body[i];
      if (ch == r'\' && i + 1 < body.length) {
        final String next = body[++i];
        out.write(switch (next) {
          'n' => '\n',
          'r' => '\r',
          't' => '\t',
          _ => next,
        });
      } else {
        out.write(ch);
      }
    }
    return out.toString();
  }
}

// ---------------------------------------------------------------------------
// Studio widget
// ---------------------------------------------------------------------------

/// Recipe Studio v20: controls | live preview | editable code.
///
/// Named with the V20 suffix because v18 already exports a
/// `SukoonRecipeStudio`; this is its successor, not a replacement in
/// place. Wide layouts (≥ 1024) show all three panes side by side;
/// narrower ones stack them in a scroll view. Every control edit
/// re-renders the preview and rewrites the code pane; every valid
/// code edit flows back into the controls and preview.
class SukoonRecipeStudioV20 extends StatefulWidget {
  const SukoonRecipeStudioV20({
    super.key,
    this.initialModel = const SukoonRecipeStudioModel(),
    this.onModelChanged,
    this.onCopyCode,
    this.height = 640,
  });

  final SukoonRecipeStudioModel initialModel;
  final ValueChanged<SukoonRecipeStudioModel>? onModelChanged;

  /// Called with the code text when the copy button is tapped.
  /// Defaults to copying to the clipboard.
  final ValueChanged<String>? onCopyCode;

  /// Height of the three-pane row on wide layouts.
  final double height;

  @override
  State<SukoonRecipeStudioV20> createState() => _SukoonRecipeStudioV20State();
}

class _SukoonRecipeStudioV20State extends State<SukoonRecipeStudioV20> {
  late SukoonRecipeStudioModel _model = widget.initialModel;
  late final TextEditingController _titleController = TextEditingController(
    text: _model.title,
  );
  late final TextEditingController _codeController = TextEditingController(
    text: _model.generatedCode,
  );
  List<String> _parseErrors = const <String>[];
  bool _syncingCode = false;
  double _previewLevel = 0.62;
  bool _previewToggle = true;

  @override
  void dispose() {
    _titleController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _applyFromControls(SukoonRecipeStudioModel next) {
    if (next == _model) return;
    setState(() {
      _model = next;
      _parseErrors = const <String>[];
      _syncingCode = true;
      _codeController.text = next.generatedCode;
      _syncingCode = false;
    });
    widget.onModelChanged?.call(next);
  }

  void _onCodeChanged(String code) {
    if (_syncingCode) return;
    final SukoonRecipeParseResult result = SukoonRecipeCodeParser.parse(
      code,
      fallback: _model,
    );
    setState(() {
      _parseErrors = result.errorsAr;
      final SukoonRecipeStudioModel? parsed = result.model;
      if (parsed != null && parsed != _model) {
        _model = parsed;
        if (_titleController.text != parsed.title) {
          _titleController.text = parsed.title;
        }
        widget.onModelChanged?.call(parsed);
      }
    });
  }

  Future<void> _copy() async {
    final String code = _codeController.text;
    if (widget.onCopyCode != null) {
      widget.onCopyCode!(code);
    } else {
      await Clipboard.setData(ClipboardData(text: code));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Self-contained Material so TextField/Slider work even when the
    // host Scaffold does not provide one (forked material_ui).
    return Localizations(
      locale: const Locale('ar'),
      delegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      child: Material(
        type: MaterialType.transparency,
        child: Directionality(
        textDirection: TextDirection.rtl,
        child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool wide = constraints.maxWidth >= 1024;
          if (wide) {
            return SizedBox(
              height: widget.height,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(width: 300, child: _controlsPane()),
                  const SizedBox(width: 16),
                  Expanded(child: _previewPane()),
                  const SizedBox(width: 16),
                  SizedBox(width: 380, child: _codePane()),
                ],
              ),
            );
          }
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(height: 620, child: _controlsPane()),
                const SizedBox(height: 16),
                SizedBox(height: 520, child: _previewPane()),
                const SizedBox(height: 16),
                SizedBox(height: 380, child: _codePane()),
              ],
            ),
          );
            },
          ),
        ),
      ),
    );
  }

  // -- panes ---------------------------------------------------------

  Widget _paneShell({required String titleAr, required Widget child}) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color ink = sukoonGlassInk(dark);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: (dark ? const Color(0xFF20261C) : SukoonGlassColors.ivory)
            .withValues(alpha: 0.72),
        borderRadius: sukoonGlassPetalRadius(28, TextDirection.rtl),
        border: Border.all(color: ink.withValues(alpha: 0.09)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const SukoonGlassSeed(size: 7),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  titleAr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], 
                    color: ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _controlsPane() {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color ink = sukoonGlassInk(dark);
    TextStyle labelStyle = TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], 
      color: ink,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 1.4,
    );
    return _paneShell(
      titleAr: 'التحكّم',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('العنوان', style: labelStyle),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey<String>('sukoon-studio-title'),
              controller: _titleController,
              onChanged: (String v) =>
                  _applyFromControls(_model.copyWith(title: v)),
              decoration: InputDecoration(
                hintText: 'صباح هادئ',
                filled: true,
                fillColor: ink.withValues(alpha: 0.06),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('لون التمييز', style: labelStyle),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                for (final SukoonRecipeAccentChoice choice
                    in SukoonRecipeStudioModel.accentChoices)
                  Semantics(
                    button: true,
                    selected: _model.accent == choice.color,
                    label: 'لون التمييز ${choice.labelAr}',
                    child: GestureDetector(
                      onTap: () => _applyFromControls(
                        _model.copyWith(accent: choice.color),
                      ),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: choice.color,
                          borderRadius: sukoonGlassPetalRadius(
                            16,
                            TextDirection.rtl,
                          ),
                          border: Border.all(
                            color: _model.accent == choice.color
                                ? ink
                                : ink.withValues(alpha: 0.15),
                            width: _model.accent == choice.color ? 2.5 : 1,
                          ),
                        ),
                        child: _model.accent == choice.color
                            ? const Center(
                                child: SukoonGlassSeed(
                                  size: 8,
                                  color: Color(0xFFF7F5EC),
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'زوايا البتلة — ${_model.petalRadius.round()}',
              style: labelStyle,
            ),
            Slider(
              key: const ValueKey<String>('sukoon-studio-radius'),
              value: _model.petalRadius,
              min: 8,
              max: 44,
              divisions: 36,
              activeColor: _model.accent,
              onChanged: (double v) =>
                  _applyFromControls(_model.copyWith(petalRadius: v)),
            ),
            Text(
              'ضبابية الزجاج — ${_model.glassBlur.round()}',
              style: labelStyle,
            ),
            Slider(
              key: const ValueKey<String>('sukoon-studio-blur'),
              value: _model.glassBlur,
              min: 0,
              max: 40,
              divisions: 40,
              activeColor: _model.accent,
              onChanged: (double v) =>
                  _applyFromControls(_model.copyWith(glassBlur: v)),
            ),
            const SizedBox(height: 8),
            _toggleRow(
              'الوضع الليلي',
              _model.dark,
              (bool v) => _applyFromControls(_model.copyWith(dark: v)),
            ),
            _toggleRow(
              'الجزيرة السوداء',
              _model.island,
              (bool v) => _applyFromControls(_model.copyWith(island: v)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toggleRow(String labelAr, bool value, ValueChanged<bool> onChanged) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              labelAr,
              style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], 
                color: sukoonGlassInk(dark),
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          ),
          Semantics(
            label: labelAr,
            child: SukoonGlassToggle(value: value, onChanged: onChanged),
          ),
        ],
      ),
    );
  }

  Widget _previewPane() {
    return _paneShell(
      titleAr: 'معاينة حيّة',
      child: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 390,
            height: 700,
            child: _RecipePreview(
              model: _model,
              level: _previewLevel,
              toggle: _previewToggle,
              onLevel: (double v) => setState(() => _previewLevel = v),
              onToggle: (bool v) => setState(() => _previewToggle = v),
            ),
          ),
        ),
      ),
    );
  }

  Widget _codePane() {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color ink = sukoonGlassInk(dark);
    return _paneShell(
      titleAr: 'الكود — قابل للتعديل',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: TextField(
              key: const ValueKey<String>('sukoon-studio-code'),
              controller: _codeController,
              onChanged: _onCodeChanged,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              textDirection: TextDirection.ltr,
              style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], 
                color: ink,
                fontFamily: 'monospace',
                fontSize: 12.5,
                height: 1.55,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: ink.withValues(alpha: 0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
          ),
          if (_parseErrors.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            for (final String error in _parseErrors)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(top: 5),
                      child: SukoonGlassSeed(size: 6),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        error,
                        style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], 
                          color: ink.withValues(alpha: 0.78),
                          fontSize: 12.5,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 12),
          SukoonGlassButton(
            key: const ValueKey<String>('sukoon-studio-copy'),
            label: 'انسخ الكود',
            primary: true,
            onPressed: _copy,
          ),
        ],
      ),
    );
  }
}

/// The live phone preview: backdrop, optional black island, frosted
/// hero card and controls — all driven by the model, nothing cached.
class _RecipePreview extends StatelessWidget {
  const _RecipePreview({
    required this.model,
    required this.level,
    required this.toggle,
    required this.onLevel,
    required this.onToggle,
  });

  final SukoonRecipeStudioModel model;
  final double level;
  final bool toggle;
  final ValueChanged<double> onLevel;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final bool dark = model.dark;
    final Color ink = sukoonGlassInk(dark);
    final BorderRadius petal = sukoonGlassPetalRadius(
      model.petalRadius,
      TextDirection.rtl,
    );
    final ThemeData theme = ThemeData(
      brightness: dark ? Brightness.dark : Brightness.light,
      useMaterial3: true,
    );
    return Theme(
      data: theme,
      child: Container(
        decoration: BoxDecoration(
          color: SukoonGlassColors.island,
          borderRadius: BorderRadius.circular(44),
        ),
        padding: const EdgeInsets.all(10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(36),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: dark
                    ? const <Color>[
                        Color(0xFF232B1E),
                        Color(0xFF171D14),
                        Color(0xFF20261C),
                      ]
                    : const <Color>[
                        Color(0xFFDCE6D2),
                        Color(0xFFF4F1E6),
                        Color(0xFFCBD8C2),
                      ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (model.island)
                    Center(
                      child: Container(
                        key: const ValueKey<String>('sukoon-studio-island'),
                        width: 196,
                        height: 50,
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          16,
                          8,
                          16,
                          8,
                        ),
                        decoration: BoxDecoration(
                          color: SukoonGlassColors.island,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 13,
                              height: 13,
                              decoration: const BoxDecoration(
                                color: SukoonGlassColors.islandLens,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                model.title.isEmpty
                                    ? 'يُشغَّل الآن'
                                    : model.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], 
                                  color: SukoonGlassColors.inkDark,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            SukoonGlassSeed(size: 6, color: model.accent),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 22),
                  _glassCard(
                    petal: petal,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        SukoonGlassSeed(size: 8, color: model.accent),
                        const SizedBox(height: 14),
                        Text(
                          model.title.isEmpty ? 'صباح هادئ' : model.title,
                          key: const ValueKey<String>(
                            'sukoon-studio-preview-title',
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], 
                            color: ink,
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'زجاج هادئ بزوايا بتلة وبذرة ذهبية — من غير توهّج.',
                          style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], 
                            color: ink.withValues(alpha: 0.66),
                            fontSize: 13.5,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: model.accent,
                            borderRadius: sukoonGlassPetalRadius(
                              model.petalRadius * 0.7,
                              TextDirection.rtl,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'ابدأ بهدوء',
                              style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], 
                                color: dark
                                    ? SukoonGlassColors.ink
                                    : const Color(0xFFF7F5EC),
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _glassCard(
                    petal: petal,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'الوضع الليلي',
                                style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], 
                                  color: ink,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            SukoonGlassToggle(
                              value: toggle,
                              onChanged: onToggle,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'إضاءة الشاشة',
                                style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], 
                                  color: ink,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            Text(
                              '${(level * 100).round()}٪',
                              style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], 
                                color: ink.withValues(alpha: 0.66),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SukoonGlassSlider(value: level, onChanged: onLevel),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Center(
                    child: Text(
                      dark ? 'ليلة زيتونية هادئة' : 'صباح مريمي هادئ',
                      style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], 
                        color: ink.withValues(alpha: 0.55),
                        fontSize: 12.5,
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

  Widget _glassCard({required BorderRadius petal, required Widget child}) {
    final Widget card = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: (model.dark ? const Color(0xFFFFFFFF) : const Color(0xFFFBF9F1))
            .withValues(alpha: model.dark ? 0.12 : 0.46),
        borderRadius: petal,
        border: Border.all(
          color:
              (model.dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000))
                  .withValues(alpha: model.dark ? 0.16 : 0.07),
        ),
      ),
      child: child,
    );
    if (model.glassBlur <= 0.1) {
      return ClipRRect(borderRadius: petal, child: card);
    }
    return ClipRRect(
      borderRadius: petal,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: model.glassBlur,
          sigmaY: model.glassBlur,
        ),
        child: card,
      ),
    );
  }
}
