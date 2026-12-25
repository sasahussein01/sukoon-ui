// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v18 — the visual recipe studio.
///
/// Where v17 shared one island state as a recipe, v18 composes a
/// whole calm screen from blocks: drag hero / button / toggle /
/// slider / card / island / nav / list / chart blocks from the palette
/// onto the canvas, reorder them by dragging, tune the selected block
/// (label, variant, petal radius, tint) and watch the phone-frame
/// preview update live. Undo walks the edit history back.
///
/// A finished composition travels as a *community recipe file*: one
/// JSON document ([SukoonCommunityRecipe]) with author, name, tags
/// and a semantic version, strictly validated on import so a bad or
/// hostile file can never crash the studio or smuggle in unbounded
/// content. Three built-in community recipes ship as starting points.
///
/// Calm frosted glass throughout, petal corners, gold seed, Arabic
/// RTL, and no glow anywhere.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart'
    show
        Colors,
        Icons,
        InputDecoration,
        Material,
        MaterialType,
        OutlineInputBorder,
        Slider,
        SliderTheme,
        SliderThemeData,
        TextField,
        TextInputAction;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_identity_v16.dart';
import '../glass/sukoon_glass_refraction.dart';
import '../glass/sukoon_glass_tokens.dart';

// ---------------------------------------------------------------------------
// Block model
// ---------------------------------------------------------------------------

/// The block kinds a recipe can compose.
enum SukoonRecipeBlockType {
  hero('بطل', Icons.landscape_rounded),
  button('زر', Icons.smart_button_rounded),
  toggle('مفتاح', Icons.toggle_on_rounded),
  slider('منزلق', Icons.tune_rounded),
  card('بطاقة', Icons.dashboard_rounded),
  island('جزيرة', Icons.eco_rounded),
  nav('تنقّل', Icons.navigation_rounded),
  list('قائمة', Icons.view_list_rounded),
  chart('رسم بياني', Icons.bar_chart_rounded);

  const SukoonRecipeBlockType(this.label, this.icon);

  /// Arabic palette label.
  final String label;
  final IconData icon;

  /// Variants offered per type in the editor (first = default).
  List<String> get variants => switch (this) {
    SukoonRecipeBlockType.hero => const <String>['coast', 'valley', 'rooftops'],
    SukoonRecipeBlockType.button => const <String>['filled', 'glass', 'quiet'],
    SukoonRecipeBlockType.toggle => const <String>['seed', 'pill'],
    SukoonRecipeBlockType.slider => const <String>['gold', 'sage'],
    SukoonRecipeBlockType.card => const <String>['stat', 'note'],
    SukoonRecipeBlockType.island => const <String>[
      'music',
      'delivery',
      'focus',
    ],
    SukoonRecipeBlockType.nav => const <String>['dock', 'rail'],
    SukoonRecipeBlockType.list => const <String>['rows', 'checks'],
    SukoonRecipeBlockType.chart => const <String>['bars', 'line'],
  };

  String get defaultLabel => switch (this) {
    SukoonRecipeBlockType.hero => 'صباح هادئ',
    SukoonRecipeBlockType.button => 'ابدأ بهدوء',
    SukoonRecipeBlockType.toggle => 'الوضع الليلي',
    SukoonRecipeBlockType.slider => 'إضاءة الشاشة',
    SukoonRecipeBlockType.card => 'رصيد الهدوء',
    SukoonRecipeBlockType.island => 'يُشغَّل الآن',
    SukoonRecipeBlockType.nav => 'الرئيسية',
    SukoonRecipeBlockType.list => 'مهام اليوم',
    SukoonRecipeBlockType.chart => 'نشاط الأسبوع',
  };

  static SukoonRecipeBlockType? fromName(String name) {
    for (final SukoonRecipeBlockType t in values) {
      if (t.name == name) return t;
    }
    return null;
  }
}

/// One block in a recipe: a [type] plus a flat [props] map.
///
/// Props are deliberately flat JSON scalars (`String` / `num` /
/// `bool`) so a recipe file stays small, diffable and safe to import.
/// Well-known props: `label` (String), `variant` (String), `radius`
/// (num, petal corner 0–48), `tint` (num 0–1, sage→gold mix) and
/// `value` (num 0–1, toggle/slider/chart level).
@immutable
class SukoonRecipeBlock {
  SukoonRecipeBlock({
    required this.id,
    required this.type,
    Map<String, Object?> props = const <String, Object?>{},
  }) : props = Map<String, Object?>.unmodifiable(props);

  /// A fresh block of [type] with calm defaults and a unique [id].
  factory SukoonRecipeBlock.fresh(SukoonRecipeBlockType type, {String? id}) {
    return SukoonRecipeBlock(
      id: id ?? '${type.name}-${DateTime.now().microsecondsSinceEpoch}',
      type: type,
      props: <String, Object?>{
        'label': type.defaultLabel,
        'variant': type.variants.first,
        'radius': 24,
        'tint': 0.35,
        'value': 0.62,
      },
    );
  }

  final String id;
  final SukoonRecipeBlockType type;
  final Map<String, Object?> props;

  String get label => props['label'] as String? ?? type.defaultLabel;
  String get variant => props['variant'] as String? ?? type.variants.first;

  /// Petal corner radius, clamped to the validated range.
  double get radius =>
      ((props['radius'] as num?)?.toDouble() ?? 24).clamp(0, 48);

  /// Sage (0) → gold (1) tint mix.
  double get tint => ((props['tint'] as num?)?.toDouble() ?? 0.35).clamp(0, 1);

  /// Level for toggle/slider/chart blocks (0–1).
  double get value =>
      ((props['value'] as num?)?.toDouble() ?? 0.62).clamp(0, 1);

  /// The tint resolved to a colour.
  Color get tintColor =>
      Color.lerp(SukoonGlassColors.sage, SukoonGlassColors.gold, tint)!;

  SukoonRecipeBlock copyWith({String? id, Map<String, Object?>? props}) {
    return SukoonRecipeBlock(
      id: id ?? this.id,
      type: type,
      props: props ?? this.props,
    );
  }

  /// Copy with [patch] merged over the current props.
  SukoonRecipeBlock withProps(Map<String, Object?> patch) {
    return copyWith(props: <String, Object?>{...props, ...patch});
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'type': type.name,
    'props': props,
  };

  /// Parse one block, throwing [FormatException] with a readable
  /// reason on anything invalid (see [validateJson]).
  static SukoonRecipeBlock fromJson(Map<String, Object?> json) {
    final List<String> errors = validateJson(json);
    if (errors.isNotEmpty) {
      throw FormatException('كتلة غير صالحة: ${errors.join('؛ ')}');
    }
    final Map<String, Object?> rawProps =
        (json['props'] as Map?)?.cast<String, Object?>() ??
        const <String, Object?>{};
    return SukoonRecipeBlock(
      id: json['id']! as String,
      type: SukoonRecipeBlockType.fromName(json['type']! as String)!,
      props: rawProps,
    );
  }

  /// Validation errors for a raw block JSON map (empty = valid).
  static List<String> validateJson(Map<String, Object?> json) {
    final List<String> errors = <String>[];
    final Object? id = json['id'];
    if (id is! String || id.trim().isEmpty || id.length > 64) {
      errors.add('معرّف الكتلة مفقود أو طويل');
    }
    final Object? type = json['type'];
    final SukoonRecipeBlockType? parsed = type is String
        ? SukoonRecipeBlockType.fromName(type)
        : null;
    if (parsed == null) {
      errors.add('نوع كتلة غير معروف: $type');
    }
    final Object? props = json['props'];
    if (props != null && props is! Map) {
      errors.add('خصائص الكتلة ليست خريطة');
      return errors;
    }
    final Map<dynamic, dynamic> map =
        (props as Map?) ?? const <dynamic, dynamic>{};
    if (map.length > 16) errors.add('خصائص أكثر من اللازم');
    for (final MapEntry<dynamic, dynamic> e in map.entries) {
      final Object? k = e.key;
      final Object? v = e.value;
      if (k is! String || k.length > 32) {
        errors.add('اسم خاصية غير صالح');
        continue;
      }
      if (v is! String && v is! num && v is! bool) {
        errors.add('الخاصية «$k» ليست قيمة بسيطة');
        continue;
      }
      if (v is String && v.length > 80) errors.add('الخاصية «$k» طويلة');
      if (k == 'radius' && (v is! num || v < 0 || v > 48)) {
        errors.add('نصف القطر خارج ٠–٤٨');
      }
      if ((k == 'tint' || k == 'value') && (v is! num || v < 0 || v > 1)) {
        errors.add('الخاصية «$k» خارج ٠–١');
      }
      if (k == 'variant' &&
          parsed != null &&
          (v is! String || !parsed.variants.contains(v))) {
        errors.add('متغيّر غير معروف للنوع ${parsed.name}: $v');
      }
    }
    return errors;
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonRecipeBlock &&
      other.id == id &&
      other.type == type &&
      _propsEqual(other.props, props);

  @override
  int get hashCode => Object.hash(
    id,
    type,
    Object.hashAllUnordered(
      props.entries.map(
        (MapEntry<String, Object?> e) => Object.hash(e.key, e.value),
      ),
    ),
  );

  static bool _propsEqual(Map<String, Object?> a, Map<String, Object?> b) {
    if (a.length != b.length) return false;
    for (final String k in a.keys) {
      if (!b.containsKey(k) || b[k] != a[k]) return false;
    }
    return true;
  }
}

// ---------------------------------------------------------------------------
// Community recipe file (JSON, validated)
// ---------------------------------------------------------------------------

/// A shareable community recipe: a named block composition with an
/// author, tags and a semantic version, encoded as one JSON file.
///
/// [decode] is strict — wrong marker, unknown block types, duplicate
/// ids, out-of-range props, oversized text or too many blocks/tags
/// all throw [FormatException] with an Arabic reason the UI can show.
/// [tryDecode] returns null instead, for paste-import flows.
@immutable
class SukoonCommunityRecipe {
  const SukoonCommunityRecipe({
    required this.name,
    required this.author,
    this.tags = const <String>[],
    this.version = '1.0.0',
    required this.blocks,
  });

  final String name;
  final String author;
  final List<String> tags;

  /// Semantic version of this recipe (`major.minor.patch`).
  final String version;
  final List<SukoonRecipeBlock> blocks;

  /// File-format marker written into every export.
  static const int formatVersion = 18;
  static const int maxBlocks = 40;
  static const int maxTags = 8;

  Map<String, Object?> toJson() => <String, Object?>{
    'sukoonCommunityRecipe': formatVersion,
    'name': name,
    'author': author,
    'tags': tags,
    'version': version,
    'blocks': <Map<String, Object?>>[
      for (final SukoonRecipeBlock b in blocks) b.toJson(),
    ],
  };

  /// Pretty-printed JSON file content (stable key order, diffable).
  String encode() => const JsonEncoder.withIndent('  ').convert(toJson());

  SukoonCommunityRecipe copyWith({
    String? name,
    String? author,
    List<String>? tags,
    String? version,
    List<SukoonRecipeBlock>? blocks,
  }) {
    return SukoonCommunityRecipe(
      name: name ?? this.name,
      author: author ?? this.author,
      tags: tags ?? this.tags,
      version: version ?? this.version,
      blocks: blocks ?? this.blocks,
    );
  }

  /// Parse + validate a recipe file. Throws [FormatException].
  static SukoonCommunityRecipe decode(String text) {
    final Object? raw;
    try {
      raw = jsonDecode(text.trim());
    } on FormatException {
      throw const FormatException('الملف مش JSON صالح');
    }
    if (raw is! Map) {
      throw const FormatException('الوصفة لازم تكون كائن JSON');
    }
    final Map<String, Object?> json = raw.cast<String, Object?>();
    final List<String> errors = validateJson(json);
    if (errors.isNotEmpty) {
      throw FormatException(errors.join('؛ '));
    }
    return SukoonCommunityRecipe(
      name: (json['name']! as String).trim(),
      author: (json['author']! as String).trim(),
      tags: <String>[
        for (final Object? t in (json['tags'] as List?) ?? const <Object?>[])
          (t! as String).trim(),
      ],
      version: json['version']! as String,
      blocks: <SukoonRecipeBlock>[
        for (final Object? b in json['blocks']! as List)
          SukoonRecipeBlock.fromJson((b! as Map).cast<String, Object?>()),
      ],
    );
  }

  /// Like [decode] but returns null on any problem.
  static SukoonCommunityRecipe? tryDecode(String text) {
    try {
      return decode(text);
    } on FormatException {
      return null;
    }
  }

  /// All validation errors for a raw recipe JSON map (empty = valid).
  static List<String> validateJson(Map<String, Object?> json) {
    final List<String> errors = <String>[];
    if (json['sukoonCommunityRecipe'] != formatVersion) {
      errors.add('مش ملف وصفة سكون مجتمعية (الإصدار $formatVersion)');
    }
    final Object? name = json['name'];
    if (name is! String || name.trim().isEmpty || name.length > 80) {
      errors.add('اسم الوصفة مفقود أو طويل');
    }
    final Object? author = json['author'];
    if (author is! String || author.trim().isEmpty || author.length > 60) {
      errors.add('اسم المؤلف مفقود أو طويل');
    }
    final Object? version = json['version'];
    if (version is! String || !RegExp(r'^\d+\.\d+\.\d+$').hasMatch(version)) {
      errors.add('رقم الإصدار لازم يكون بصيغة 1.0.0');
    }
    final Object? tags = json['tags'];
    if (tags != null) {
      if (tags is! List) {
        errors.add('الوسوم لازم تكون قائمة');
      } else {
        if (tags.length > maxTags) errors.add('وسوم أكثر من $maxTags');
        for (final Object? t in tags) {
          if (t is! String || t.trim().isEmpty || t.length > 24) {
            errors.add('وسم غير صالح: $t');
          }
        }
      }
    }
    final Object? blocks = json['blocks'];
    if (blocks is! List || blocks.isEmpty) {
      errors.add('الوصفة من غير كتل');
    } else {
      if (blocks.length > maxBlocks) {
        errors.add('كتل أكثر من $maxBlocks');
      }
      final Set<String> ids = <String>{};
      for (final Object? b in blocks) {
        if (b is! Map) {
          errors.add('كتلة مش كائن JSON');
          continue;
        }
        final Map<String, Object?> blockJson = b.cast<String, Object?>();
        errors.addAll(SukoonRecipeBlock.validateJson(blockJson));
        final Object? id = blockJson['id'];
        if (id is String && !ids.add(id)) {
          errors.add('معرّف كتلة مكرر: $id');
        }
      }
    }
    return errors;
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonCommunityRecipe &&
      other.name == name &&
      other.author == author &&
      other.version == version &&
      _listEqual(other.tags, tags) &&
      _listEqual(other.blocks, blocks);

  @override
  int get hashCode => Object.hash(
    name,
    author,
    version,
    Object.hashAll(tags),
    Object.hashAll(blocks),
  );

  static bool _listEqual<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Built-in community recipes shipped with the studio.
abstract final class SukoonCommunityRecipes {
  static SukoonRecipeBlock _b(
    String id,
    SukoonRecipeBlockType type,
    String label, {
    String? variant,
    double radius = 24,
    double tint = 0.35,
    double value = 0.62,
  }) {
    return SukoonRecipeBlock(
      id: id,
      type: type,
      props: <String, Object?>{
        'label': label,
        'variant': variant ?? type.variants.first,
        'radius': radius,
        'tint': tint,
        'value': value,
      },
    );
  }

  static final List<SukoonCommunityRecipe> builtIn = <SukoonCommunityRecipe>[
    SukoonCommunityRecipe(
      name: 'صباح الكورنيش',
      author: 'سكون',
      tags: const <String>['صباح', 'سفر', 'هادئ'],
      version: '1.2.0',
      blocks: <SukoonRecipeBlock>[
        _b(
          'hero',
          SukoonRecipeBlockType.hero,
          'صباح الإسكندرية',
          radius: 32,
          tint: 0.45,
        ),
        _b(
          'island',
          SukoonRecipeBlockType.island,
          'الدليل الصوتي',
          variant: 'music',
        ),
        _b('card', SukoonRecipeBlockType.card, 'برنامج اليوم', tint: 0.2),
        _b('list', SukoonRecipeBlockType.list, 'محطات الرحلة'),
        _b('button', SukoonRecipeBlockType.button, 'ابدأ المشوار', tint: 0.55),
        _b('nav', SukoonRecipeBlockType.nav, 'الرئيسية'),
      ],
    ),
    SukoonCommunityRecipe(
      name: 'ليلة التركيز',
      author: 'مجتمع سكون',
      tags: const <String>['تركيز', 'ليلي'],
      version: '2.0.1',
      blocks: <SukoonRecipeBlock>[
        _b(
          'island',
          SukoonRecipeBlockType.island,
          'جلسة تركيز',
          variant: 'focus',
          value: 0.6,
        ),
        _b('toggle', SukoonRecipeBlockType.toggle, 'حجب الإشعارات', value: 1),
        _b('slider', SukoonRecipeBlockType.slider, 'مدة الجلسة', value: 0.5),
        _b(
          'chart',
          SukoonRecipeBlockType.chart,
          'تركيز الأسبوع',
          variant: 'line',
          value: 0.74,
        ),
        _b(
          'button',
          SukoonRecipeBlockType.button,
          'ابدأ الجلسة',
          variant: 'glass',
        ),
      ],
    ),
    SukoonCommunityRecipe(
      name: 'مطبخ البيت',
      author: 'مجتمع سكون',
      tags: const <String>['أكل', 'بيتي', 'طلبات'],
      version: '1.0.3',
      blocks: <SukoonRecipeBlock>[
        _b(
          'hero',
          SukoonRecipeBlockType.hero,
          'أكل بيتي بهدوء',
          variant: 'valley',
          radius: 28,
        ),
        _b(
          'island',
          SukoonRecipeBlockType.island,
          'طلبك في الطريق',
          variant: 'delivery',
          value: 0.68,
        ),
        _b(
          'list',
          SukoonRecipeBlockType.list,
          'أطباق اليوم',
          variant: 'checks',
        ),
        _b(
          'card',
          SukoonRecipeBlockType.card,
          'سلة الطلب',
          variant: 'note',
          tint: 0.6,
        ),
        _b('button', SukoonRecipeBlockType.button, 'أكّد الطلب'),
        _b('nav', SukoonRecipeBlockType.nav, 'المطبخ', variant: 'rail'),
      ],
    ),
  ];
}

// ---------------------------------------------------------------------------
// Block preview rendering (canvas + phone frame share this)
// ---------------------------------------------------------------------------

/// Renders one recipe block the way it will look on a calm screen.
/// Used by the studio canvas and the live phone preview; apps may
/// reuse it to render an imported recipe directly.
class SukoonRecipeBlockPreview extends StatelessWidget {
  const SukoonRecipeBlockPreview({
    super.key,
    required this.block,
    this.dark = false,
    this.compact = false,
  });

  final SukoonRecipeBlock block;
  final bool dark;

  /// Tighter paddings for the palette/canvas list.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final Color ink = sukoonGlassInk(dark);
    final Color muted = sukoonGlassMutedInk(dark);
    final Color tint = block.tintColor;
    final BorderRadius petal = sukoonGlassPetalRadius(
      block.radius,
      Directionality.of(context),
    );

    Widget glass(Widget child, {EdgeInsetsGeometry? padding}) {
      return SukoonGlassRefraction(
        petal: true,
        seedDot: true,
        depthLevel: 2,
        radius: block.radius,
        tokens: SukoonGlassTokens(dark: dark),
        padding: padding ?? EdgeInsets.all(compact ? 12 : 16),
        child: child,
      );
    }

    Text label([double size = 15]) => Text(
      block.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: ink,
        height: 1.3,
      ),
    );

    switch (block.type) {
      case SukoonRecipeBlockType.hero:
        return Container(
          height: compact ? 84 : 132,
          decoration: BoxDecoration(
            borderRadius: petal,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Color.lerp(tint, SukoonGlassColors.ivory, dark ? 0.1 : 0.55)!,
                Color.lerp(tint, SukoonGlassColors.sage, 0.45)!,
              ],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const SukoonGlassSeed(
                    size: 7,
                    color: SukoonGlassColors.goldSoft,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    block.variant,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: SukoonGlassColors.inkDark.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                block.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: SukoonGlassColors.inkDark,
                  height: 1.3,
                ),
              ),
            ],
          ),
        );
      case SukoonRecipeBlockType.button:
        final bool filled = block.variant == 'filled';
        final bool quiet = block.variant == 'quiet';
        return Container(
          padding: EdgeInsets.symmetric(
            vertical: compact ? 11 : 14,
            horizontal: 18,
          ),
          decoration: BoxDecoration(
            color: filled
                ? tint
                : quiet
                ? Colors.transparent
                : ink.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(block.radius),
            border: filled
                ? null
                : Border.all(color: tint.withValues(alpha: quiet ? 0 : 0.45)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SukoonGlassSeed(
                size: 6,
                color: filled
                    ? SukoonGlassColors.goldSoft
                    : SukoonGlassColors.gold,
              ),
              const SizedBox(width: 9),
              Flexible(
                child: Text(
                  block.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: filled ? const Color(0xFFF7F5EC) : ink,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        );
      case SukoonRecipeBlockType.toggle:
        final bool on = block.value >= 0.5;
        return glass(
          Row(
            children: <Widget>[
              Expanded(child: label()),
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                width: 52,
                height: 30,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: on ? tint : ink.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Align(
                  alignment: on
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFBF8EE),
                      shape: BoxShape.circle,
                    ),
                    child: block.variant == 'seed'
                        ? const Center(child: SukoonGlassSeed(size: 7))
                        : null,
                  ),
                ),
              ),
            ],
          ),
        );
      case SukoonRecipeBlockType.slider:
        return glass(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: label()),
                  Text(
                    '${(block.value * 100).round()}٪',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: tint,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints c) {
                  return Stack(
                    children: <Widget>[
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: ink.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      Container(
                        height: 6,
                        width: c.maxWidth * block.value,
                        decoration: BoxDecoration(
                          color: tint,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      PositionedDirectional(
                        start: (c.maxWidth - 20) * block.value,
                        top: -7,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFBF8EE),
                            shape: BoxShape.circle,
                            border: Border.all(color: tint, width: 2.5),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 6),
            ],
          ),
        );
      case SukoonRecipeBlockType.card:
        return glass(
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(block.type.icon, size: 22, color: tint),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    label(),
                    Text(
                      block.variant == 'note'
                          ? 'ملاحظة هادئة محفوظة'
                          : 'آخر تحديث من شوية',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: muted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              if (block.variant == 'stat')
                Text(
                  '${(block.value * 100).round()}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
            ],
          ),
        );
      case SukoonRecipeBlockType.island:
        final IconData icon = switch (block.variant) {
          'delivery' => Icons.delivery_dining_rounded,
          'focus' => Icons.spa_rounded,
          _ => Icons.music_note_rounded,
        };
        return Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              color: SukoonGlassColors.island,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 18, color: SukoonGlassColors.goldSoft),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    block.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SukoonGlassColors.inkDark,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 34,
                  height: 5,
                  child: Stack(
                    children: <Widget>[
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFFFF)
                              .withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: block.value,
                        child: Container(
                          decoration: BoxDecoration(
                            color: SukoonGlassColors.goldSoft,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                const SukoonGlassSeed(size: 6),
              ],
            ),
          ),
        );
      case SukoonRecipeBlockType.nav:
        const List<(IconData, String)> items = <(IconData, String)>[
          (Icons.home_rounded, 'الرئيسية'),
          (Icons.explore_rounded, 'استكشف'),
          (Icons.bookmark_rounded, 'المحفوظة'),
          (Icons.person_rounded, 'حسابي'),
        ];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: SukoonGlassColors.island,
            borderRadius: BorderRadius.circular(block.radius),
          ),
          child: Row(
            children: <Widget>[
              for (int i = 0; i < items.length; i++)
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        items[i].$1,
                        size: 21,
                        color: i == 0
                            ? SukoonGlassColors.goldSoft
                            : SukoonGlassColors.inkDark.withValues(alpha: 0.55),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        i == 0 ? block.label : items[i].$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: i == 0
                              ? SukoonGlassColors.inkDark
                              : SukoonGlassColors.inkDark.withValues(
                                  alpha: 0.55,
                                ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      SukoonGlassSeed(
                        size: 4,
                        color: i == 0
                            ? SukoonGlassColors.gold
                            : Colors.transparent,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      case SukoonRecipeBlockType.list:
        return glass(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              label(),
              const SizedBox(height: 10),
              for (int i = 0; i < 3; i++) ...<Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      block.variant == 'checks'
                          ? (i < 2
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded)
                          : Icons.eco_rounded,
                      size: 18,
                      color: i < 2 ? tint : muted,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        <String>[
                          'أول حاجة بهدوء',
                          'تاني حاجة على مهل',
                          'آخر حاجة قبل النوم',
                        ][i],
                        style: TextStyle(
                          fontSize: 13.5,
                          color: ink,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
                if (i < 2) const SizedBox(height: 9),
              ],
            ],
          ),
        );
      case SukoonRecipeBlockType.chart:
        return glass(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: label()),
                  Text(
                    '+${(block.value * 40).round()}٪',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: tint,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: compact ? 54 : 76,
                child: CustomPaint(
                  painter: _RecipeChartPainter(
                    value: block.value,
                    color: tint,
                    line: block.variant == 'line',
                    track: ink.withValues(alpha: 0.10),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _RecipeChartPainter extends CustomPainter {
  _RecipeChartPainter({
    required this.value,
    required this.color,
    required this.line,
    required this.track,
  });

  final double value;
  final Color color;
  final bool line;
  final Color track;

  static const List<double> _shape = <double>[
    0.35,
    0.55,
    0.42,
    0.7,
    0.6,
    0.85,
    1.0,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final List<double> points = <double>[
      for (final double s in _shape)
        (s * (0.45 + value * 0.75)).clamp(0.08, 1.0),
    ];
    if (line) {
      final Path path = Path();
      for (int i = 0; i < points.length; i++) {
        final Offset at = Offset(
          size.width * i / (points.length - 1),
          size.height * (1 - points[i]),
        );
        if (i == 0) {
          path.moveTo(at.dx, at.dy);
        } else {
          path.lineTo(at.dx, at.dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
      canvas.drawCircle(
        Offset(size.width, size.height * (1 - points.last)),
        4.5,
        Paint()..color = SukoonGlassColors.gold,
      );
    } else {
      final double slot = size.width / points.length;
      for (int i = 0; i < points.length; i++) {
        final double h = size.height * points[i];
        final Rect bar = Rect.fromLTWH(
          slot * i + slot * 0.22,
          size.height - h,
          slot * 0.56,
          h,
        );
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            bar,
            topLeft: const Radius.circular(6),
            topRight: const Radius.circular(6),
            bottomLeft: const Radius.circular(2),
            bottomRight: const Radius.circular(2),
          ),
          Paint()
            ..color = i == points.length - 1
                ? SukoonGlassColors.gold
                : color.withValues(alpha: 0.75),
        );
      }
    }
    canvas.drawLine(
      Offset(0, size.height - 1),
      Offset(size.width, size.height - 1),
      Paint()
        ..color = track
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_RecipeChartPainter old) =>
      old.value != value || old.color != color || old.line != line;
}

// ---------------------------------------------------------------------------
// The studio
// ---------------------------------------------------------------------------

/// The visual recipe studio: palette → drag/drop canvas → prop editor
/// → live phone preview, with undo and community-recipe JSON
/// export/import (clipboard).
///
/// Drag a palette block onto the canvas (or tap it to append), drag
/// canvas blocks to reorder (or use the move buttons), tap a block to
/// edit its label / variant / radius / tint / value. Every edit is
/// undoable and reported through [onChanged].
class SukoonRecipeStudio extends StatefulWidget {
  const SukoonRecipeStudio({
    super.key,
    this.initialRecipe,
    this.onChanged,
    this.dark = false,
  });

  /// Starting composition; defaults to the first built-in recipe.
  final SukoonCommunityRecipe? initialRecipe;
  final ValueChanged<SukoonCommunityRecipe>? onChanged;
  final bool dark;

  @override
  State<SukoonRecipeStudio> createState() => _SukoonRecipeStudioState();
}

class _SukoonRecipeStudioState extends State<SukoonRecipeStudio> {
  late SukoonCommunityRecipe _recipe;
  String? _selectedId;
  final List<SukoonCommunityRecipe> _undo = <SukoonCommunityRecipe>[];
  String? _notice;
  bool _copied = false;
  int _counter = 0;
  final TextEditingController _labelController = TextEditingController();
  String? _labelForId;
  String? _labelSynced;

  @override
  void initState() {
    super.initState();
    _recipe = widget.initialRecipe ?? SukoonCommunityRecipes.builtIn.first;
    _selectedId = _recipe.blocks.isEmpty ? null : _recipe.blocks.first.id;
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  /// Keep the label field in step when selection/undo changes the
  /// block under it, without fighting the user's typing.
  void _syncLabelField(SukoonRecipeBlock block) {
    if (_labelForId != block.id || _labelSynced != block.label) {
      if (_labelForId != block.id || _labelController.text == _labelSynced) {
        _labelController.text = block.label;
      }
      _labelForId = block.id;
      _labelSynced = block.label;
    }
  }

  SukoonRecipeBlock? get _selected {
    for (final SukoonRecipeBlock b in _recipe.blocks) {
      if (b.id == _selectedId) return b;
    }
    return null;
  }

  void _commit(SukoonCommunityRecipe next, {bool undoable = true}) {
    setState(() {
      if (undoable) _undo.add(_recipe);
      if (_undo.length > 60) _undo.removeAt(0);
      _recipe = next;
      _copied = false;
      if (_selectedId != null &&
          !next.blocks.any((SukoonRecipeBlock b) => b.id == _selectedId)) {
        _selectedId = next.blocks.isEmpty ? null : next.blocks.first.id;
      }
    });
    widget.onChanged?.call(next);
  }

  void _undoOnce() {
    if (_undo.isEmpty) return;
    final SukoonCommunityRecipe previous = _undo.removeLast();
    setState(() {
      _recipe = previous;
      _notice = 'رجعنا خطوة';
      if (_selectedId != null &&
          !previous.blocks.any((SukoonRecipeBlock b) => b.id == _selectedId)) {
        _selectedId = previous.blocks.isEmpty ? null : previous.blocks.first.id;
      }
    });
    widget.onChanged?.call(previous);
  }

  void _addBlock(SukoonRecipeBlockType type, {int? at}) {
    if (_recipe.blocks.length >= SukoonCommunityRecipe.maxBlocks) {
      setState(
        () =>
            _notice = 'وصلنا لآخر عدد كتل (${SukoonCommunityRecipe.maxBlocks})',
      );
      return;
    }
    _counter++;
    final SukoonRecipeBlock block = SukoonRecipeBlock.fresh(
      type,
      id: '${type.name}-v18-$_counter-${_recipe.blocks.length}',
    );
    final List<SukoonRecipeBlock> blocks = List<SukoonRecipeBlock>.of(
      _recipe.blocks,
    );
    blocks.insert((at ?? blocks.length).clamp(0, blocks.length), block);
    _selectedId = block.id;
    _commit(_recipe.copyWith(blocks: blocks));
  }

  void _moveBlock(int from, int to) {
    if (from == to || from < 0 || from >= _recipe.blocks.length) return;
    final List<SukoonRecipeBlock> blocks = List<SukoonRecipeBlock>.of(
      _recipe.blocks,
    );
    final SukoonRecipeBlock block = blocks.removeAt(from);
    blocks.insert(to.clamp(0, blocks.length), block);
    _commit(_recipe.copyWith(blocks: blocks));
  }

  void _updateSelected(Map<String, Object?> patch) {
    final SukoonRecipeBlock? selected = _selected;
    if (selected == null) return;
    _commit(
      _recipe.copyWith(
        blocks: <SukoonRecipeBlock>[
          for (final SukoonRecipeBlock b in _recipe.blocks)
            if (b.id == selected.id) b.withProps(patch) else b,
        ],
      ),
    );
  }

  Future<void> _export() async {
    await Clipboard.setData(ClipboardData(text: _recipe.encode()));
    if (mounted) {
      setState(() {
        _copied = true;
        _notice = 'اتنسخ ملف الوصفة JSON — شاركه مع أي حد';
      });
    }
  }

  Future<void> _import() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final String? text = data?.text;
    if (text == null || text.trim().isEmpty) {
      setState(() => _notice = 'الحافظة فاضية — انسخ ملف وصفة الأول');
      return;
    }
    try {
      final SukoonCommunityRecipe recipe = SukoonCommunityRecipe.decode(text);
      _selectedId = recipe.blocks.first.id;
      _commit(recipe);
      setState(
        () => _notice = 'استوردنا وصفة «${recipe.name}» من ${recipe.author}',
      );
    } on FormatException catch (e) {
      setState(() => _notice = 'ما قدرناش نستورد: ${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    final Color ink = sukoonGlassInk(dark);
    final Color muted = sukoonGlassMutedInk(dark);
    return SukoonCalmBackdropV16(
      preset: dark
          ? SukoonCalmBackdropPresetV16.oliveNight
          : SukoonCalmBackdropPresetV16.meadow,
      animate: false,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 48),
          children: <Widget>[
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: SukoonGlassColors.island,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.design_services_rounded,
                      size: 17,
                      color: SukoonGlassColors.goldSoft,
                    ),
                    const SizedBox(width: 9),
                    Flexible(
                      child: Text(
                        'استوديو الوصفات • ${_recipe.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: SukoonGlassColors.inkDark,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const SukoonGlassSeed(size: 6),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: <Widget>[
                const SukoonGlassSeed(size: 7),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'ركّب شاشتك بالسحب والإفلات',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: ink,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'اسحب كتلة من اللوحة للوحة الرسم، رتّبها بالسحب، وعدّل خصائصها — المعاينة بتتحدث لحظياً.',
              style: TextStyle(fontSize: 14, color: muted, height: 1.45),
            ),
            const SizedBox(height: 14),
            _toolbar(dark),
            if (_notice != null) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                _notice!,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: SukoonGlassColors.sage,
                  height: 1.35,
                ),
              ),
            ],
            const SizedBox(height: 18),
            _sectionTitle('لوحة الكتل — اسحب أو اضغط للإضافة', ink),
            const SizedBox(height: 10),
            _palette(dark),
            const SizedBox(height: 20),
            _sectionTitle('لوحة الرسم — اسحب لإعادة الترتيب', ink),
            const SizedBox(height: 10),
            _canvas(dark),
            const SizedBox(height: 20),
            if (_selected != null) ...<Widget>[
              _sectionTitle('خصائص «${_selected!.label}»', ink),
              const SizedBox(height: 10),
              _editor(_selected!, dark),
              const SizedBox(height: 20),
            ],
            _sectionTitle('معاينة حية', ink),
            const SizedBox(height: 10),
            Center(child: _phonePreview(dark)),
            const SizedBox(height: 20),
            _sectionTitle('وصفات المجتمع الجاهزة', ink),
            const SizedBox(height: 10),
            for (final SukoonCommunityRecipe recipe
                in SukoonCommunityRecipes.builtIn) ...<Widget>[
              _builtInRow(recipe, dark),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text, Color ink) => Row(
    children: <Widget>[
      const SukoonGlassSeed(size: 6),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: ink,
            height: 1.35,
          ),
        ),
      ),
    ],
  );

  Widget _toolbar(bool dark) {
    Widget action(IconData icon, String label, VoidCallback? onTap) {
      final bool enabled = onTap != null;
      return Semantics(
        button: true,
        enabled: enabled,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            decoration: BoxDecoration(
              color: enabled
                  ? SukoonGlassColors.sage
                  : sukoonGlassInk(dark).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  icon,
                  size: 16,
                  color: enabled
                      ? const Color(0xFFF7F5EC)
                      : sukoonGlassMutedInk(dark),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: enabled
                        ? const Color(0xFFF7F5EC)
                        : sukoonGlassMutedInk(dark),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        action(Icons.undo_rounded, 'تراجع', _undo.isEmpty ? null : _undoOnce),
        action(
          _copied ? Icons.check_rounded : Icons.ios_share_rounded,
          _copied ? 'اتنسخت' : 'تصدير JSON',
          _export,
        ),
        action(Icons.download_rounded, 'استيراد من الحافظة', _import),
      ],
    );
  }

  Widget _palette(bool dark) {
    return SizedBox(
      height: 86,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: SukoonRecipeBlockType.values.length,
        separatorBuilder: (BuildContext context, int i) =>
            const SizedBox(width: 10),
        itemBuilder: (BuildContext context, int i) {
          final SukoonRecipeBlockType type = SukoonRecipeBlockType.values[i];
          final Widget tile = Container(
            width: 84,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: sukoonGlassInk(dark).withValues(alpha: 0.05),
              borderRadius: sukoonGlassPetalRadius(
                18,
                Directionality.of(context),
              ),
              border: Border.all(
                color: SukoonGlassColors.gold.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(type.icon, size: 24, color: SukoonGlassColors.sage),
                const SizedBox(height: 7),
                Text(
                  type.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: sukoonGlassInk(dark),
                  ),
                ),
              ],
            ),
          );
          return Semantics(
            button: true,
            label: 'إضافة كتلة ${type.label}',
            excludeSemantics: true,
            child: Draggable<Object>(
              data: type,
              feedback: Material(
                type: MaterialType.transparency,
                child: SizedBox(width: 84, child: tile),
              ),
              childWhenDragging: Opacity(opacity: 0.35, child: tile),
              child: GestureDetector(onTap: () => _addBlock(type), child: tile),
            ),
          );
        },
      ),
    );
  }

  Widget _canvas(bool dark) {
    if (_recipe.blocks.isEmpty) {
      return _dropZone(dark, 0, empty: true);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < _recipe.blocks.length; i++) ...<Widget>[
          _canvasItem(i, dark),
          const SizedBox(height: 10),
        ],
        _dropZone(dark, _recipe.blocks.length),
      ],
    );
  }

  /// Accepts a palette block (insert at [index]) or a canvas block
  /// index (reorder to [index]).
  Widget _dropZone(bool dark, int index, {bool empty = false}) {
    return DragTarget<Object>(
      onWillAcceptWithDetails: (DragTargetDetails<Object> d) =>
          d.data is SukoonRecipeBlockType || d.data is int,
      onAcceptWithDetails: (DragTargetDetails<Object> d) {
        if (d.data is SukoonRecipeBlockType) {
          _addBlock(d.data as SukoonRecipeBlockType, at: index);
        } else if (d.data is int) {
          final int from = d.data as int;
          _moveBlock(from, from < index ? index - 1 : index);
        }
      },
      builder:
          (
            BuildContext context,
            List<Object?> candidate,
            List<dynamic> rejected,
          ) {
            final bool active = candidate.isNotEmpty;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(
                vertical: empty ? 34 : 16,
                horizontal: 16,
              ),
              decoration: BoxDecoration(
                color: active
                    ? SukoonGlassColors.gold.withValues(alpha: 0.16)
                    : sukoonGlassInk(dark).withValues(alpha: 0.04),
                borderRadius: sukoonGlassPetalRadius(
                  20,
                  Directionality.of(context),
                ),
                border: Border.all(
                  color: active
                      ? SukoonGlassColors.gold
                      : sukoonGlassInk(dark).withValues(alpha: 0.14),
                  width: active ? 2 : 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.add_circle_outline_rounded,
                    size: 18,
                    color: sukoonGlassMutedInk(dark),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      empty ? 'اسحب أول كتلة هنا' : 'أفلت هنا للإضافة في الآخر',
                      style: TextStyle(
                        fontSize: 13,
                        color: sukoonGlassMutedInk(dark),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
    );
  }

  Widget _canvasItem(int index, bool dark) {
    final SukoonRecipeBlock block = _recipe.blocks[index];
    final bool selected = block.id == _selectedId;
    final Widget content = GestureDetector(
      onTap: () => setState(() => _selectedId = block.id),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: sukoonGlassPetalRadius(22, Directionality.of(context)),
          border: Border.all(
            color: selected
                ? SukoonGlassColors.gold
                : sukoonGlassInk(dark).withValues(alpha: 0.10),
            width: selected ? 2 : 1,
          ),
          color: selected
              ? SukoonGlassColors.gold.withValues(alpha: 0.07)
              : Colors.transparent,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.drag_indicator_rounded,
                  size: 18,
                  color: sukoonGlassMutedInk(dark),
                ),
                const SizedBox(width: 6),
                Icon(block.type.icon, size: 16, color: SukoonGlassColors.sage),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${block.type.label} • ${block.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: sukoonGlassMutedInk(dark),
                    ),
                  ),
                ),
                _miniButton(
                  Icons.keyboard_arrow_up_rounded,
                  'نقل لأعلى',
                  dark,
                  index == 0 ? null : () => _moveBlock(index, index - 1),
                ),
                _miniButton(
                  Icons.keyboard_arrow_down_rounded,
                  'نقل لأسفل',
                  dark,
                  index == _recipe.blocks.length - 1
                      ? null
                      : () => _moveBlock(index, index + 1),
                ),
                _miniButton(Icons.copy_rounded, 'تكرار الكتلة', dark, () {
                  _counter++;
                  final List<SukoonRecipeBlock> blocks =
                      List<SukoonRecipeBlock>.of(_recipe.blocks)..insert(
                        index + 1,
                        block.copyWith(id: '${block.type.name}-copy-$_counter'),
                      );
                  _commit(_recipe.copyWith(blocks: blocks));
                }),
                _miniButton(
                  Icons.delete_outline_rounded,
                  'حذف الكتلة',
                  dark,
                  () {
                    final List<SukoonRecipeBlock> blocks =
                        List<SukoonRecipeBlock>.of(_recipe.blocks)
                          ..removeAt(index);
                    _commit(_recipe.copyWith(blocks: blocks));
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            SukoonRecipeBlockPreview(block: block, dark: dark, compact: true),
          ],
        ),
      ),
    );
    return DragTarget<Object>(
      onWillAcceptWithDetails: (DragTargetDetails<Object> d) =>
          d.data is SukoonRecipeBlockType || (d.data is int && d.data != index),
      onAcceptWithDetails: (DragTargetDetails<Object> d) {
        if (d.data is SukoonRecipeBlockType) {
          _addBlock(d.data as SukoonRecipeBlockType, at: index);
        } else if (d.data is int) {
          _moveBlock(d.data as int, index);
        }
      },
      builder:
          (
            BuildContext context,
            List<Object?> candidate,
            List<dynamic> rejected,
          ) {
            return Draggable<Object>(
              data: index,
              feedback: Material(
                type: MaterialType.transparency,
                child: SizedBox(
                  width: math.min(MediaQuery.sizeOf(context).width - 40, 420),
                  child: Opacity(opacity: 0.92, child: content),
                ),
              ),
              childWhenDragging: Opacity(opacity: 0.35, child: content),
              child: content,
            );
          },
    );
  }

  Widget _miniButton(
    IconData icon,
    String label,
    bool dark,
    VoidCallback? onTap,
  ) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Icon(
            icon,
            size: 19,
            color: onTap == null
                ? sukoonGlassMutedInk(dark).withValues(alpha: 0.4)
                : sukoonGlassMutedInk(dark),
          ),
        ),
      ),
    );
  }

  Widget _editor(SukoonRecipeBlock block, bool dark) {
    _syncLabelField(block);
    final Color ink = sukoonGlassInk(dark);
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
            width: 96,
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
                  activeTrackColor: SukoonGlassColors.sage,
                  thumbColor: SukoonGlassColors.gold,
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
            width: 42,
            child: Text(
              value.toStringAsFixed(max <= 1 ? 2 : 0),
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12.5,
                color: sukoonGlassMutedInk(dark),
              ),
            ),
          ),
        ],
      );
    }

    return SukoonGlassRefraction(
      petal: true,
      seedDot: true,
      depthLevel: 2,
      tokens: SukoonGlassTokens(dark: dark),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Material(
            type: MaterialType.transparency,
            child: TextField(
              controller: _labelController,
              textInputAction: TextInputAction.done,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
              decoration: InputDecoration(
                labelText: 'نص الكتلة',
                labelStyle: TextStyle(color: sukoonGlassMutedInk(dark)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: ink.withValues(alpha: 0.18)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: ink.withValues(alpha: 0.18)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: SukoonGlassColors.gold,
                    width: 1.6,
                  ),
                ),
              ),
              onSubmitted: (String v) {
                final String label = v.trim();
                if (label.isNotEmpty && label != block.label) {
                  _updateSelected(<String, Object?>{'label': label});
                }
              },
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String variant in block.type.variants)
                Semantics(
                  button: true,
                  selected: block.variant == variant,
                  label: 'متغيّر $variant',
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: () =>
                        _updateSelected(<String, Object?>{'variant': variant}),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: block.variant == variant
                            ? SukoonGlassColors.sage
                            : ink.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        variant,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: block.variant == variant
                              ? const Color(0xFFF7F5EC)
                              : ink,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          sliderRow(
            'انحناء البتلة',
            block.radius,
            0,
            48,
            (double v) => _updateSelected(<String, Object?>{'radius': v}),
          ),
          sliderRow(
            'الصبغة ذهبي',
            block.tint,
            0,
            1,
            (double v) => _updateSelected(<String, Object?>{'tint': v}),
          ),
          sliderRow(
            'القيمة',
            block.value,
            0,
            1,
            (double v) => _updateSelected(<String, Object?>{'value': v}),
          ),
        ],
      ),
    );
  }

  Widget _phonePreview(bool dark) {
    return Container(
      width: 300,
      constraints: const BoxConstraints(maxHeight: 620),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: SukoonGlassColors.island,
        borderRadius: BorderRadius.circular(44),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: SukoonCalmBackdropV16(
          preset: dark
              ? SukoonCalmBackdropPresetV16.oliveNight
              : SukoonCalmBackdropPresetV16.ivory,
          animate: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 104,
                    height: 26,
                    decoration: BoxDecoration(
                      color: SukoonGlassColors.island,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Center(child: SukoonGlassSeed(size: 6)),
                  ),
                ),
                const SizedBox(height: 16),
                if (_recipe.blocks.isEmpty)
                  Text(
                    'شاشة فاضية — ضيف كتلة من اللوحة',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: sukoonGlassMutedInk(dark),
                    ),
                  )
                else
                  for (final SukoonRecipeBlock block
                      in _recipe.blocks) ...<Widget>[
                    SukoonRecipeBlockPreview(block: block, dark: dark),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _builtInRow(SukoonCommunityRecipe recipe, bool dark) {
    final bool active = recipe.name == _recipe.name;
    return SukoonGlassRefraction(
      petal: true,
      seedDot: true,
      depthLevel: 2,
      tokens: SukoonGlassTokens(dark: dark),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      onTap: () {
        _selectedId = recipe.blocks.first.id;
        _commit(recipe);
        setState(
          () => _notice = 'فتحنا وصفة «${recipe.name}» — عدّلها وصدّرها باسمك',
        );
      },
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: SukoonGlassColors.gold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              size: 21,
              color: SukoonGlassColors.gold,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  recipe.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: sukoonGlassInk(dark),
                    height: 1.35,
                  ),
                ),
                Text(
                  '${recipe.author} • إصدار ${recipe.version} • ${recipe.blocks.length} كتل • ${recipe.tags.join('، ')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: sukoonGlassMutedInk(dark),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (active)
            const Icon(
              Icons.check_circle_rounded,
              size: 20,
              color: SukoonGlassColors.sage,
            ),
        ],
      ),
    );
  }
}
