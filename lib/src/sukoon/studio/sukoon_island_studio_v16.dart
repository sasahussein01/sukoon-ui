// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Island Studio v5 + Refraction Live Preview (v16).
///
/// Two library-first design tools, Arabic RTL first, calm matte glass:
///
///  * [SukoonIslandStudioV5] — a visual editor for the black island:
///    state (compact / expanded / split / live / lock), seed-or-glyph
///    leading mark, title/subtitle, accent swatches, progress and an
///    actions toggle, previewed live over a calm backdrop. The result
///    is an immutable [SukoonIslandRecipe] (JSON round-trip, Dart code
///    export, bridges to `SukoonIslandV4Data` / `SukoonIslandV5Data`).
///  * [SukoonRefractionPreview] — live sliders for blur, tint opacity,
///    edge light, backdrop saturation and petal corner radius over a
///    procedural backdrop, with preset chips and a tokens export.
///    The model is [SukoonRefractionRecipe].
///
/// Anti-glow by construction: depth comes from frost, one specular
/// hairline and a quiet shadow — never coloured light pools.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import '../../selectable_text.dart';
import '../../theme.dart';
import '../foundation/sukoon_icons.dart';
import '../glass/sukoon_glass_controls.dart';
import '../glass/sukoon_glass_refraction.dart';
import '../glass/sukoon_glass_surface.dart';
import '../glass/sukoon_glass_tokens.dart';
import '../glass/sukoon_island_v4.dart';
import '../glass/sukoon_island_v5.dart';
import '../island/sukoon_island_logos.dart';

// ---------------------------------------------------------------------------
// Shared helpers
// ---------------------------------------------------------------------------

bool _dark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

String _num(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

String _hex(Color c) =>
    '0x${c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

String _quoted(String s) =>
    "'${s.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll(r'$', r'\$')}'";

Widget _sectionLabel(BuildContext context, String text) {
  final bool dark = _dark(context);
  return Padding(
    padding: const EdgeInsets.only(bottom: 10, top: 20),
    child: Row(
      children: <Widget>[
        SukoonGlassSeed(
          size: 6,
          color: dark ? SukoonGlassColors.gold : SukoonGlassColors.sage,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            height: 1.4,
            color: sukoonGlassInk(dark).withValues(alpha: 0.72),
          ),
        ),
      ],
    ),
  );
}

Widget _studioTitle(BuildContext context, String title, String subtitle) {
  final bool dark = _dark(context);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        title,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          height: 1.3,
          color: sukoonGlassInk(dark),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        subtitle,
        style: TextStyle(
          fontSize: 13.5,
          height: 1.5,
          color: sukoonGlassMutedInk(dark),
        ),
      ),
    ],
  );
}

/// Exported-code block with a copy button. Copying always writes to the
/// clipboard and also reports through [onCopy] so hosts can route the
/// snippet elsewhere (share sheet, file, agent handoff…).
class _CodeExport extends StatefulWidget {
  const _CodeExport({required this.code, this.onCopy});

  final String code;
  final ValueChanged<String>? onCopy;

  @override
  State<_CodeExport> createState() => _CodeExportState();
}

class _CodeExportState extends State<_CodeExport> {
  bool _copied = false;

  @override
  void didUpdateWidget(_CodeExport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.code != widget.code) _copied = false;
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SukoonGlassSurface(
          radius: 20,
          petal: true,
          padding: const EdgeInsets.all(16),
          child: SelectableText(
            widget.code,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.55,
              fontFamily: 'SukoonJetBrainsMono',
              color: sukoonGlassInk(dark),
            ),
          ),
        ),
        const SizedBox(height: 14),
        SukoonGlassButton(
          label: _copied ? 'تم النسخ' : 'نسخ الكود',
          icon: _copied ? Icons.check_rounded : Icons.content_copy_rounded,
          primary: true,
          onPressed: () async {
            // Report first: the host callback and the «تم النسخ» state
            // must not wait on the platform clipboard.
            widget.onCopy?.call(widget.code);
            if (mounted) setState(() => _copied = true);
            await Clipboard.setData(ClipboardData(text: widget.code));
          },
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Island recipe model
// ---------------------------------------------------------------------------

/// Island presentation states the studio can design.
enum SukoonIslandStudioState {
  compact('مدمجة', 'Compact'),
  expanded('موسّعة', 'Expanded'),
  split('منقسمة', 'Split'),
  live('نشاط حي', 'Live activity'),
  lock('قفل الشاشة', 'Lock screen');

  const SukoonIslandStudioState(this.labelAr, this.label);

  final String labelAr;
  final String label;

  /// The matching real island state.
  SukoonIslandV4State get v4State => switch (this) {
    SukoonIslandStudioState.compact => SukoonIslandV4State.compact,
    SukoonIslandStudioState.expanded => SukoonIslandV4State.expanded,
    SukoonIslandStudioState.split => SukoonIslandV4State.split,
    SukoonIslandStudioState.live => SukoonIslandV4State.liveActivity,
    SukoonIslandStudioState.lock => SukoonIslandV4State.lockStack,
  };
}

/// Leading mark choices: the Sukoon seed logo, or a glyph from the
/// original Sukoon seed icon set ([SukoonIconName]).
enum SukoonIslandGlyph {
  seed('بذرة سكون', null),
  music('موسيقى', SukoonIconName.music),
  wallet('محفظة', SukoonIconName.wallet),
  heart('صحة', SukoonIconName.heart),
  chat('محادثة', SukoonIconName.chat),
  bell('تنبيهات', SukoonIconName.bell),
  phone('هاتف', SukoonIconName.phone),
  timer('مؤقّت', SukoonIconName.timer),
  compass('بوصلة', SukoonIconName.compass),
  shield('حماية', SukoonIconName.shield);

  const SukoonIslandGlyph(this.labelAr, this.iconName);

  final String labelAr;

  /// Null for [seed], which renders [SukoonSeedLogo] instead.
  final SukoonIconName? iconName;
}

/// Immutable island design recipe — the studio's output.
///
/// Serialises to/from JSON, exports a Dart snippet via [toDartCode],
/// and bridges to the live island widgets via [toIslandV4Data] /
/// [toIslandV5Data].
@immutable
class SukoonIslandRecipe {
  const SukoonIslandRecipe({
    this.state = SukoonIslandStudioState.live,
    this.glyph = SukoonIslandGlyph.seed,
    this.title = 'طلبك في الطريق',
    this.subtitle = 'يصل خلال ١٢ دقيقة',
    this.accent = SukoonGlassColors.sage,
    this.progress = 0.62,
    this.showActions = true,
  });

  final SukoonIslandStudioState state;
  final SukoonIslandGlyph glyph;
  final String title;
  final String? subtitle;

  /// Matte accent for the leading tile, progress and trailing value.
  final Color accent;

  /// 0–1.
  final double progress;

  /// Show accept / later action pills in expanded & live states.
  final bool showActions;

  /// Calm, desaturated accent swatches offered by the studio.
  static const List<(Color, String)> accentSwatches = <(Color, String)>[
    (SukoonGlassColors.sage, 'مريمية'),
    (SukoonGlassColors.olive, 'زيتوني'),
    (SukoonGlassColors.gold, 'ذهبي هادئ'),
    (Color(0xFF9A5B4A), 'طيني'),
    (Color(0xFF4A6572), 'أردوازي'),
    (Color(0xFF6B5B73), 'برقوقي'),
    (Color(0xFF2F5D5A), 'مخضرّ عميق'),
    (Color(0xFF8A6D3B), 'برونزي'),
  ];

  /// Trailing percent text derived from [progress], e.g. «62٪».
  String get valueText => '${(progress.clamp(0.0, 1.0) * 100).round()}٪';

  static const Object _unset = Object();

  SukoonIslandRecipe copyWith({
    SukoonIslandStudioState? state,
    SukoonIslandGlyph? glyph,
    String? title,
    Object? subtitle = _unset,
    Color? accent,
    double? progress,
    bool? showActions,
  }) {
    return SukoonIslandRecipe(
      state: state ?? this.state,
      glyph: glyph ?? this.glyph,
      title: title ?? this.title,
      subtitle: identical(subtitle, _unset)
          ? this.subtitle
          : subtitle as String?,
      accent: accent ?? this.accent,
      progress: (progress ?? this.progress).clamp(0.0, 1.0),
      showActions: showActions ?? this.showActions,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'state': state.name,
    'glyph': glyph.name,
    'title': title,
    'subtitle': subtitle,
    'accent': accent.toARGB32(),
    'progress': progress,
    'showActions': showActions,
  };

  /// Tolerant reader: unknown enum names and missing fields fall back
  /// to the calm defaults; progress is clamped to 0–1.
  factory SukoonIslandRecipe.fromJson(Map<String, Object?> json) {
    T pick<T extends Enum>(List<T> values, Object? name, T fallback) {
      for (final T v in values) {
        if (v.name == name) return v;
      }
      return fallback;
    }

    const SukoonIslandRecipe d = SukoonIslandRecipe();
    return SukoonIslandRecipe(
      state: pick(SukoonIslandStudioState.values, json['state'], d.state),
      glyph: pick(SukoonIslandGlyph.values, json['glyph'], d.glyph),
      title: json['title'] is String ? json['title']! as String : d.title,
      subtitle: json['subtitle'] is String ? json['subtitle']! as String : null,
      accent: json['accent'] is int ? Color(json['accent']! as int) : d.accent,
      progress: json['progress'] is num
          ? (json['progress']! as num).toDouble().clamp(0.0, 1.0)
          : d.progress,
      showActions: json['showActions'] is bool
          ? json['showActions']! as bool
          : d.showActions,
    );
  }

  /// Dart source that recreates this recipe, plus the one-line bridge
  /// to the live island.
  String toDartCode() {
    final StringBuffer b = StringBuffer()
      ..writeln('// Sukoon Island Studio v5 — وصفة الجزيرة')
      ..writeln('const recipe = SukoonIslandRecipe(')
      ..writeln('  state: SukoonIslandStudioState.${state.name},')
      ..writeln('  glyph: SukoonIslandGlyph.${glyph.name},')
      ..writeln('  title: ${_quoted(title)},');
    if (subtitle != null) {
      b.writeln('  subtitle: ${_quoted(subtitle!)},');
    }
    b
      ..writeln('  accent: Color(${_hex(accent)}),')
      ..writeln('  progress: ${_num(progress)},')
      ..writeln('  showActions: $showActions,')
      ..writeln(');')
      ..writeln('// الاستخدام: SukoonIslandV4(controller: …) أو')
      ..write('// recipe.toIslandV5Data(onAccept: …, onDecline: …)');
    return b.toString();
  }

  /// Bridge to the v4 island (all five studio states).
  SukoonIslandV4Data toIslandV4Data({Widget? leading}) {
    return SukoonIslandV4Data(
      title: title,
      subtitle: subtitle,
      leading: leading,
      progress: progress,
      trailingText: valueText,
      accent: accent,
    );
  }

  /// Bridge to the v5 island. Actions map to accept/decline when
  /// [showActions] is on.
  SukoonIslandV5Data toIslandV5Data({
    Widget? leading,
    VoidCallback? onAccept,
    VoidCallback? onDecline,
  }) {
    return SukoonIslandV5Data(
      kind: state == SukoonIslandStudioState.compact
          ? SukoonIslandV5Kind.compact
          : SukoonIslandV5Kind.generic,
      title: title,
      subtitle: subtitle,
      leading: leading,
      progress: progress,
      valueText: valueText,
      accent: accent,
      onAccept: showActions ? onAccept : null,
      onDecline: showActions ? onDecline : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonIslandRecipe &&
      other.state == state &&
      other.glyph == glyph &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.accent == accent &&
      other.progress == progress &&
      other.showActions == showActions;

  @override
  int get hashCode =>
      Object.hash(state, glyph, title, subtitle, accent, progress, showActions);
}

// ---------------------------------------------------------------------------
// Island preview (renders a recipe over a calm backdrop)
// ---------------------------------------------------------------------------

/// Live preview of a [SukoonIslandRecipe]: the matte black island over
/// a midnight backdrop, morphing between states with the island spring.
/// One specular hairline, a quiet shadow — no glow.
class SukoonIslandRecipePreview extends StatelessWidget {
  const SukoonIslandRecipePreview({
    super.key,
    required this.recipe,
    this.height = 250,
  });

  final SukoonIslandRecipe recipe;
  final double height;

  Widget _glyphMark(double size, {required bool onAccent}) {
    if (recipe.glyph == SukoonIslandGlyph.seed) {
      return SukoonSeedLogo(size: size);
    }
    return SukoonIcon(
      recipe.glyph.iconName!,
      size: size * 0.58,
      color: onAccent ? Colors.white : recipe.accent,
      seedColor: SukoonGlassColors.goldSoft,
    );
  }

  Widget _tile(double size) {
    if (recipe.glyph == SukoonIslandGlyph.seed) {
      return SukoonSeedLogo(size: size);
    }
    return Builder(
      builder: (BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: recipe.accent,
          borderRadius: sukoonGlassPetalRadius(
            size * 0.36,
            Directionality.of(context),
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.18),
            width: 0.8,
          ),
        ),
        child: _glyphMark(size, onAccent: true),
      ),
    );
  }

  BoxDecoration _pill(BuildContext context, double radius) => BoxDecoration(
    color: SukoonGlassColors.island,
    borderRadius: sukoonGlassPetalRadius(radius, Directionality.of(context)),
    border: Border.all(color: Colors.white.withValues(alpha: 0.14), width: 0.8),
    boxShadow: <BoxShadow>[
      BoxShadow(
        color: const Color(0xFF101208).withValues(alpha: 0.28),
        blurRadius: 18,
        offset: const Offset(0, 6),
      ),
    ],
  );

  Widget _compactPill({bool withValue = false}) {
    return Container(
      constraints: const BoxConstraints(minWidth: 132, maxWidth: 210),
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: SukoonGlassColors.island,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _glyphMark(20, onAccent: false),
          if (withValue) ...<Widget>[
            const SizedBox(width: 7),
            Text(
              recipe.valueText,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Color.lerp(recipe.accent, Colors.white, 0.45),
              ),
            ),
          ],
          const Spacer(),
          const SukoonGlassSeed(size: 6),
          const SizedBox(width: 10),
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: SukoonGlassColors.islandLens,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 5,
        child: Stack(
          children: <Widget>[
            Container(color: Colors.white.withValues(alpha: 0.16)),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: recipe.progress.clamp(0.0, 1.0),
              child: Container(
                color: Color.lerp(recipe.accent, Colors.white, 0.25),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionPill(String label, IconData icon, {required bool primary}) {
    return Semantics(
      button: true,
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: primary ? recipe.accent : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: Colors.white.withValues(alpha: primary ? 0.18 : 0.10),
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 15, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                height: 1.35,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _expanded(BuildContext context, {required bool live}) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        decoration: _pill(context, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                _tile(44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        recipe.title.isEmpty ? 'سكون' : recipe.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                          color: Colors.white,
                        ),
                      ),
                      if (recipe.subtitle != null &&
                          recipe.subtitle!.isNotEmpty)
                        Text(
                          recipe.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: Colors.white.withValues(alpha: 0.65),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                if (live)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        SukoonGlassSeed(size: 6),
                        SizedBox(width: 6),
                        Text(
                          'مباشر',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Text(
                    recipe.valueText,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color.lerp(recipe.accent, Colors.white, 0.45),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            _progressBar(),
            if (recipe.showActions) ...<Widget>[
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  _actionPill('قبول', Icons.check_rounded, primary: true),
                  const SizedBox(width: 10),
                  _actionPill('لاحقًا', Icons.schedule_rounded, primary: false),
                  const Spacer(),
                  Text(
                    recipe.valueText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _lockCard(BuildContext context, {required bool front}) {
    return Opacity(
      opacity: front ? 1 : 0.55,
      child: SukoonGlassRefraction(
        tokens: SukoonGlassTokens.midnight,
        radius: 26,
        petal: true,
        padding: const EdgeInsets.all(15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _tile(40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          recipe.title.isEmpty ? 'سكون' : recipe.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                            color: SukoonGlassColors.inkDark,
                          ),
                        ),
                      ),
                      Text(
                        'الآن',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: SukoonGlassColors.inkDark.withValues(
                            alpha: 0.55,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (recipe.subtitle != null && recipe.subtitle!.isNotEmpty)
                    Text(
                      recipe.subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: SukoonGlassColors.inkDark.withValues(
                          alpha: 0.78,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    return switch (recipe.state) {
      SukoonIslandStudioState.compact => _compactPill(withValue: true),
      SukoonIslandStudioState.expanded => _expanded(context, live: false),
      SukoonIslandStudioState.live => _expanded(context, live: true),
      SukoonIslandStudioState.split => Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _compactPill(),
          const SizedBox(width: 10),
          Container(
            width: 52,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: SukoonGlassColors.island,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
                width: 0.8,
              ),
            ),
            child: Text(
              recipe.valueText,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Color.lerp(recipe.accent, Colors.white, 0.45),
              ),
            ),
          ),
        ],
      ),
      SukoonIslandStudioState.lock => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(child: _compactPill()),
            const SizedBox(height: 14),
            _lockCard(context, front: true),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: _lockCard(context, front: false),
            ),
          ],
        ),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final bool reduced =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: height,
        child: SukoonBackdrop(
          preset: SukoonGlassPreset.midnightGlass,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            child: Column(
              children: <Widget>[
                AnimatedSize(
                  duration: reduced
                      ? Duration.zero
                      : const Duration(milliseconds: 540),
                  curve: const SukoonIslandSpringCurve(),
                  alignment: Alignment.topCenter,
                  child: AnimatedSwitcher(
                    duration: reduced
                        ? Duration.zero
                        : const Duration(milliseconds: 300),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (Widget child, Animation<double> anim) =>
                        FadeTransition(
                          opacity: anim,
                          child: ScaleTransition(
                            scale: Tween<double>(
                              begin: 0.96,
                              end: 1,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                    child: KeyedSubtree(
                      key: ValueKey<SukoonIslandStudioState>(recipe.state),
                      child: _content(context),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  recipe.state == SukoonIslandStudioState.lock
                      ? '٩:٤١'
                      : 'جزيرة سكون · ${recipe.state.labelAr}',
                  style: TextStyle(
                    fontSize: recipe.state == SukoonIslandStudioState.lock
                        ? 34
                        : 12.5,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: SukoonGlassColors.inkDark.withValues(
                      alpha: recipe.state == SukoonIslandStudioState.lock
                          ? 0.92
                          : 0.55,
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
}

// ---------------------------------------------------------------------------
// Island Studio v5 editor
// ---------------------------------------------------------------------------

/// Visual island editor: state chips, glyph picker, title/subtitle
/// fields, accent swatches, progress slider and actions toggle, with
/// a live preview and Dart-code export.
class SukoonIslandStudioV5 extends StatefulWidget {
  const SukoonIslandStudioV5({
    super.key,
    this.initial = const SukoonIslandRecipe(),
    this.onChanged,
    this.onCopy,
    this.scrollable = true,
  });

  final SukoonIslandRecipe initial;

  /// Set false when embedding inside another scroll view.
  final bool scrollable;
  final ValueChanged<SukoonIslandRecipe>? onChanged;

  /// Called with the exported snippet when the copy button is tapped
  /// (the snippet is also written to the clipboard).
  final ValueChanged<String>? onCopy;

  @override
  State<SukoonIslandStudioV5> createState() => _SukoonIslandStudioV5State();
}

class _SukoonIslandStudioV5State extends State<SukoonIslandStudioV5> {
  late SukoonIslandRecipe _recipe = widget.initial;
  late final TextEditingController _title = TextEditingController(
    text: widget.initial.title,
  );
  late final TextEditingController _subtitle = TextEditingController(
    text: widget.initial.subtitle ?? '',
  );

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    super.dispose();
  }

  void _update(SukoonIslandRecipe recipe) {
    setState(() => _recipe = recipe);
    widget.onChanged?.call(recipe);
  }

  @override
  Widget build(BuildContext context) {
    final Widget body = Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _studioTitle(
            context,
            'استوديو الجزيرة',
            'صمّم حالة الجزيرة بصريًا، وانسخ الوصفة ككود جاهز.',
          ),
          _sectionLabel(context, 'المعاينة الحية'),
          SukoonIslandRecipePreview(
            key: const ValueKey<String>('sukoon-island-studio-preview'),
            recipe: _recipe,
          ),
          _sectionLabel(context, 'الحالة'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final SukoonIslandStudioState s
                  in SukoonIslandStudioState.values)
                SukoonGlassChip(
                  key: ValueKey<String>('sukoon-island-state-${s.name}'),
                  label: s.labelAr,
                  selected: _recipe.state == s,
                  onTap: () => _update(_recipe.copyWith(state: s)),
                ),
            ],
          ),
          _sectionLabel(context, 'الشعار أو الرمز'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              for (final SukoonIslandGlyph g in SukoonIslandGlyph.values)
                _GlyphTile(
                  key: ValueKey<String>('sukoon-island-glyph-${g.name}'),
                  glyph: g,
                  accent: _recipe.accent,
                  selected: _recipe.glyph == g,
                  onTap: () => _update(_recipe.copyWith(glyph: g)),
                ),
            ],
          ),
          _sectionLabel(context, 'النص'),
          SukoonGlassInput(
            controller: _title,
            label: 'العنوان',
            hint: 'طلبك في الطريق',
            onChanged: (String v) => _update(_recipe.copyWith(title: v)),
          ),
          const SizedBox(height: 12),
          SukoonGlassInput(
            controller: _subtitle,
            label: 'العنوان الفرعي',
            hint: 'يصل خلال ١٢ دقيقة',
            onChanged: (String v) =>
                _update(_recipe.copyWith(subtitle: v.isEmpty ? null : v)),
          ),
          _sectionLabel(context, 'لون التمييز'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (int i = 0; i < SukoonIslandRecipe.accentSwatches.length; i++)
                _AccentSwatch(
                  key: ValueKey<String>('sukoon-accent-swatch-$i'),
                  color: SukoonIslandRecipe.accentSwatches[i].$1,
                  label: SukoonIslandRecipe.accentSwatches[i].$2,
                  selected:
                      _recipe.accent == SukoonIslandRecipe.accentSwatches[i].$1,
                  onTap: () => _update(
                    _recipe.copyWith(
                      accent: SukoonIslandRecipe.accentSwatches[i].$1,
                    ),
                  ),
                ),
            ],
          ),
          _sectionLabel(context, 'التقدّم · ${_recipe.valueText}'),
          SukoonGlassSlider(
            key: const ValueKey<String>('sukoon-studio-progress-slider'),
            label: 'التقدّم',
            value: _recipe.progress,
            onChanged: (double v) => _update(_recipe.copyWith(progress: v)),
          ),
          const SizedBox(height: 8),
          SukoonGlassToggle(
            key: const ValueKey<String>('sukoon-studio-actions-toggle'),
            label: 'إظهار الإجراءات',
            value: _recipe.showActions,
            onChanged: (bool v) => _update(_recipe.copyWith(showActions: v)),
          ),
          _sectionLabel(context, 'تصدير الكود'),
          _CodeExport(code: _recipe.toDartCode(), onCopy: widget.onCopy),
        ],
      ),
    );
    return widget.scrollable ? SingleChildScrollView(child: body) : body;
  }
}

class _GlyphTile extends StatelessWidget {
  const _GlyphTile({
    super.key,
    required this.glyph,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final SukoonIslandGlyph glyph;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    final Widget mark = glyph == SukoonIslandGlyph.seed
        ? const SukoonSeedLogo(size: 30)
        : Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: sukoonGlassPetalRadius(
                11,
                Directionality.of(context),
              ),
            ),
            child: SukoonIcon(
              glyph.iconName!,
              size: 18,
              color: Colors.white,
              seedColor: SukoonGlassColors.goldSoft,
            ),
          );
    return Semantics(
      button: true,
      selected: selected,
      label: glyph.labelAr,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 58,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: sukoonGlassInk(dark)
                .withValues(alpha: selected ? 0.10 : 0.04),
            borderRadius: sukoonGlassPetalRadius(
              16,
              Directionality.of(context),
            ),
            border: Border.all(
              color: selected
                  ? (dark ? SukoonGlassColors.goldSoft : SukoonGlassColors.sage)
                  : sukoonGlassInk(dark).withValues(alpha: 0.12),
              width: selected ? 1.4 : 0.8,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              mark,
              const SizedBox(height: 5),
              Text(
                glyph.labelAr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  height: 1.3,
                  color: sukoonGlassInk(dark),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    super.key,
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: sukoonGlassPetalRadius(
              16,
              Directionality.of(context),
            ),
            border: Border.all(
              color: selected
                  ? sukoonGlassInk(dark)
                  : Colors.white.withValues(alpha: 0.35),
              width: selected ? 2 : 0.8,
            ),
          ),
          child: selected
              ? const SukoonGlassSeed(size: 9, color: Colors.white)
              : null,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Refraction recipe model + presets
// ---------------------------------------------------------------------------

/// Immutable refraction design recipe — the live preview's output.
///
/// Maps onto the real token types via [toGlassTokens] /
/// [toRefractionTokens]; contrast, edge shade, tint depth and specular
/// are derived calmly from the five designed values so the surface can
/// never drift into glow territory.
@immutable
class SukoonRefractionRecipe {
  const SukoonRefractionRecipe({
    this.blur = 22,
    this.tintOpacity = 0.58,
    this.edgeLight = 0.85,
    this.saturation = 1.18,
    this.petalRadius = 26,
    this.dark = false,
  });

  /// Backdrop blur sigma (0–40).
  final double blur;

  /// Frost tint alpha (0–0.9).
  final double tintOpacity;

  /// Inner top hairline strength (0–1) — the specular edge.
  final double edgeLight;

  /// Backdrop saturation multiplier (0.8–1.5; 1 = unchanged).
  final double saturation;

  /// Petal corner radius (8–44).
  final double petalRadius;

  /// Dark glass (light ink) vs light glass.
  final bool dark;

  SukoonRefractionRecipe copyWith({
    double? blur,
    double? tintOpacity,
    double? edgeLight,
    double? saturation,
    double? petalRadius,
    bool? dark,
  }) {
    return SukoonRefractionRecipe(
      blur: (blur ?? this.blur).clamp(0.0, 40.0),
      tintOpacity: (tintOpacity ?? this.tintOpacity).clamp(0.0, 0.9),
      edgeLight: (edgeLight ?? this.edgeLight).clamp(0.0, 1.0),
      saturation: (saturation ?? this.saturation).clamp(0.8, 1.5),
      petalRadius: (petalRadius ?? this.petalRadius).clamp(8.0, 44.0),
      dark: dark ?? this.dark,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'blur': blur,
    'tintOpacity': tintOpacity,
    'edgeLight': edgeLight,
    'saturation': saturation,
    'petalRadius': petalRadius,
    'dark': dark,
  };

  factory SukoonRefractionRecipe.fromJson(Map<String, Object?> json) {
    const SukoonRefractionRecipe d = SukoonRefractionRecipe();
    double read(String key, double fallback) =>
        json[key] is num ? (json[key]! as num).toDouble() : fallback;
    return SukoonRefractionRecipe(
      blur: read('blur', d.blur),
      tintOpacity: read('tintOpacity', d.tintOpacity),
      edgeLight: read('edgeLight', d.edgeLight),
      saturation: read('saturation', d.saturation),
      petalRadius: read('petalRadius', d.petalRadius),
      dark: json['dark'] is bool ? json['dark']! as bool : d.dark,
    ).copyWith(); // clamps every range
  }

  /// The frost tokens for [SukoonGlassRefraction] / glass surfaces.
  SukoonGlassTokens toGlassTokens() {
    return SukoonGlassTokens(
      blur: blur.clamp(0.0, 40.0),
      tintOpacity: tintOpacity.clamp(0.0, 0.9),
      edgeOpacity: (0.25 + edgeLight * 0.65).clamp(0.0, 1.0),
      depth: 0.5,
      radius: petalRadius.clamp(8.0, 44.0),
      tintColor: const Color(0xFFFFFFFF),
      dark: dark,
    );
  }

  /// The refraction tokens (hairlines + backdrop saturation).
  SukoonGlassRefractionTokens toRefractionTokens() {
    final double s = saturation.clamp(0.8, 1.5);
    return SukoonGlassRefractionTokens(
      saturation: s,
      contrast: (1 + (s - 1) * 0.35).clamp(0.95, 1.2),
      edgeLight: edgeLight.clamp(0.0, 1.0),
      edgeShade: (edgeLight * 0.4).clamp(0.0, 1.0),
      tintDepth: dark ? 0.85 : 0.6,
      specular: 0.45,
    );
  }

  /// Dart source recreating both token sets.
  String toDartCode() {
    final SukoonGlassTokens t = toGlassTokens();
    final SukoonGlassRefractionTokens r = toRefractionTokens();
    return '// Sukoon Refraction Preview — توكنز الانكسار\n'
        'const glassTokens = SukoonGlassTokens(\n'
        '  blur: ${_num(t.blur)},\n'
        '  tintOpacity: ${_num(t.tintOpacity)},\n'
        '  edgeOpacity: ${_num(t.edgeOpacity)},\n'
        '  depth: ${_num(t.depth)},\n'
        '  radius: ${_num(t.radius)},\n'
        '  tintColor: Color(${_hex(t.tintColor)}),\n'
        '  dark: ${t.dark},\n'
        ');\n'
        'const refractionTokens = SukoonGlassRefractionTokens(\n'
        '  saturation: ${_num(r.saturation)},\n'
        '  contrast: ${_num(r.contrast)},\n'
        '  edgeLight: ${_num(r.edgeLight)},\n'
        '  edgeShade: ${_num(r.edgeShade)},\n'
        '  tintDepth: ${_num(r.tintDepth)},\n'
        '  specular: ${_num(r.specular)},\n'
        ');';
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonRefractionRecipe &&
      other.blur == blur &&
      other.tintOpacity == tintOpacity &&
      other.edgeLight == edgeLight &&
      other.saturation == saturation &&
      other.petalRadius == petalRadius &&
      other.dark == dark;

  @override
  int get hashCode =>
      Object.hash(blur, tintOpacity, edgeLight, saturation, petalRadius, dark);
}

/// Calm refraction presets offered as chips in the preview.
enum SukoonRefractionPreset {
  ivoryCalm('عاجي هادئ'),
  sageMist('ضباب المريمية'),
  onyxOlive('زيتوني داكن'),
  midnight('منتصف الليل'),
  flat('مسطّح واضح');

  const SukoonRefractionPreset(this.labelAr);

  final String labelAr;

  SukoonRefractionRecipe get recipe => switch (this) {
    SukoonRefractionPreset.ivoryCalm => const SukoonRefractionRecipe(),
    SukoonRefractionPreset.sageMist => const SukoonRefractionRecipe(
      blur: 18,
      tintOpacity: 0.42,
      edgeLight: 0.7,
      saturation: 1.12,
      petalRadius: 30,
    ),
    SukoonRefractionPreset.onyxOlive => const SukoonRefractionRecipe(
      blur: 24,
      tintOpacity: 0.14,
      edgeLight: 0.5,
      saturation: 1.24,
      petalRadius: 28,
      dark: true,
    ),
    SukoonRefractionPreset.midnight => const SukoonRefractionRecipe(
      blur: 28,
      tintOpacity: 0.12,
      edgeLight: 0.42,
      saturation: 1.1,
      petalRadius: 32,
      dark: true,
    ),
    // Accessibility-leaning: near-solid tint, no saturation boost,
    // a defined hairline instead of frost.
    SukoonRefractionPreset.flat => const SukoonRefractionRecipe(
      blur: 2,
      tintOpacity: 0.88,
      edgeLight: 0.9,
      saturation: 1,
      petalRadius: 20,
    ),
  };

  SukoonGlassPreset get backdrop => switch (this) {
    SukoonRefractionPreset.ivoryCalm => SukoonGlassPreset.ivoryGlass,
    SukoonRefractionPreset.sageMist => SukoonGlassPreset.sageGlass,
    SukoonRefractionPreset.onyxOlive => SukoonGlassPreset.onyxOliveGlass,
    SukoonRefractionPreset.midnight => SukoonGlassPreset.midnightGlass,
    SukoonRefractionPreset.flat => SukoonGlassPreset.ivoryGlass,
  };
}

// ---------------------------------------------------------------------------
// Refraction live preview
// ---------------------------------------------------------------------------

/// Live refraction designer: five sliders over a procedural backdrop
/// (matte tonal shapes + large type behind the glass, so blur and
/// saturation are actually visible), preset chips, tokens export.
class SukoonRefractionPreview extends StatefulWidget {
  const SukoonRefractionPreview({
    super.key,
    this.initial = const SukoonRefractionRecipe(),
    this.onChanged,
    this.onCopy,
    this.scrollable = true,
  });

  final SukoonRefractionRecipe initial;

  /// Set false when embedding inside another scroll view.
  final bool scrollable;
  final ValueChanged<SukoonRefractionRecipe>? onChanged;
  final ValueChanged<String>? onCopy;

  @override
  State<SukoonRefractionPreview> createState() =>
      _SukoonRefractionPreviewState();
}

class _SukoonRefractionPreviewState extends State<SukoonRefractionPreview> {
  late SukoonRefractionRecipe _recipe = widget.initial;
  SukoonRefractionPreset? _preset = SukoonRefractionPreset.ivoryCalm;

  void _update(SukoonRefractionRecipe recipe, {bool fromPreset = false}) {
    setState(() {
      _recipe = recipe;
      if (!fromPreset) _preset = null;
    });
    widget.onChanged?.call(recipe);
  }

  Widget _slider(
    BuildContext context, {
    required String keyName,
    required String label,
    required String valueText,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _sectionLabel(context, '$label · $valueText'),
        SukoonGlassSlider(
          key: ValueKey<String>(keyName),
          label: label,
          value: value,
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _recipe.dark;
    final SukoonGlassPreset backdrop =
        _preset?.backdrop ??
        (dark
            ? SukoonGlassPreset.onyxOliveGlass
            : SukoonGlassPreset.ivoryGlass);
    final Widget body = Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _studioTitle(
            context,
            'معاينة الانكسار',
            'زجاج هادئ: ضبابية وصبغة وخط ضوء شعري — بلا توهّج.',
          ),
          _sectionLabel(context, 'الإعدادات الجاهزة'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final SukoonRefractionPreset p
                  in SukoonRefractionPreset.values)
                SukoonGlassChip(
                  key: ValueKey<String>('sukoon-refraction-preset-${p.name}'),
                  label: p.labelAr,
                  selected: _preset == p,
                  onTap: () {
                    setState(() => _preset = p);
                    _update(p.recipe, fromPreset: true);
                  },
                ),
            ],
          ),
          _sectionLabel(context, 'المعاينة الحية'),
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: SizedBox(
              height: 260,
              child: SukoonBackdrop(
                preset: backdrop,
                dark: dark,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    // Matte tonal shapes + large type behind the glass:
                    // what blur/saturation act on. Flat colour, no glow.
                    PositionedDirectional(
                      top: 18,
                      start: 22,
                      child: Text(
                        'سكون',
                        style: TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          color:
                              (dark
                                      ? SukoonGlassColors.sageSoft
                                      : SukoonGlassColors.sage)
                                  .withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      bottom: 26,
                      end: 30,
                      child: Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: SukoonGlassColors.gold.withValues(
                            alpha: dark ? 0.35 : 0.45,
                          ),
                          borderRadius: sukoonGlassPetalRadius(
                            34,
                            Directionality.of(context),
                          ),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      bottom: 96,
                      start: 36,
                      child: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color:
                              (dark
                                      ? SukoonGlassColors.olive
                                      : SukoonGlassColors.sage)
                                  .withValues(alpha: 0.55),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(22),
                      child: Center(
                        child: SukoonGlassRefraction(
                          key: const ValueKey<String>(
                            'sukoon-refraction-surface',
                          ),
                          tokens: _recipe.toGlassTokens(),
                          refraction: _recipe.toRefractionTokens(),
                          petal: true,
                          seedDot: true,
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'زجاج ينكسر بهدوء',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  height: 1.35,
                                  color: sukoonGlassStrongInk(dark),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'ضبابية ${_recipe.blur.round()} · صبغة '
                                '${(_recipe.tintOpacity * 100).round()}٪ · '
                                'حافة ${(_recipe.edgeLight * 100).round()}٪ · '
                                'تشبّع ${_recipe.saturation.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.45,
                                  color: sukoonGlassStrongMutedInk(dark),
                                ),
                              ),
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
          _slider(
            context,
            keyName: 'sukoon-refraction-blur-slider',
            label: 'الضبابية',
            valueText: '${_recipe.blur.round()}',
            value: _recipe.blur,
            min: 0,
            max: 40,
            onChanged: (double v) => _update(_recipe.copyWith(blur: v)),
          ),
          _slider(
            context,
            keyName: 'sukoon-refraction-tint-slider',
            label: 'شفافية الصبغة',
            valueText: '${(_recipe.tintOpacity * 100).round()}٪',
            value: _recipe.tintOpacity,
            min: 0,
            max: 0.9,
            onChanged: (double v) => _update(_recipe.copyWith(tintOpacity: v)),
          ),
          _slider(
            context,
            keyName: 'sukoon-refraction-edge-slider',
            label: 'ضوء الحافة',
            valueText: '${(_recipe.edgeLight * 100).round()}٪',
            value: _recipe.edgeLight,
            min: 0,
            max: 1,
            onChanged: (double v) => _update(_recipe.copyWith(edgeLight: v)),
          ),
          _slider(
            context,
            keyName: 'sukoon-refraction-saturation-slider',
            label: 'تشبّع الخلفية',
            valueText: _recipe.saturation.toStringAsFixed(2),
            value: _recipe.saturation,
            min: 0.8,
            max: 1.5,
            onChanged: (double v) => _update(_recipe.copyWith(saturation: v)),
          ),
          _slider(
            context,
            keyName: 'sukoon-refraction-radius-slider',
            label: 'استدارة البتلة',
            valueText: '${_recipe.petalRadius.round()}',
            value: _recipe.petalRadius,
            min: 8,
            max: 44,
            onChanged: (double v) => _update(_recipe.copyWith(petalRadius: v)),
          ),
          const SizedBox(height: 8),
          SukoonGlassToggle(
            key: const ValueKey<String>('sukoon-refraction-dark-toggle'),
            label: 'زجاج داكن',
            value: _recipe.dark,
            onChanged: (bool v) => _update(_recipe.copyWith(dark: v)),
          ),
          _sectionLabel(context, 'تصدير التوكنز'),
          _CodeExport(code: _recipe.toDartCode(), onCopy: widget.onCopy),
        ],
      ),
    );
    return widget.scrollable ? SingleChildScrollView(child: body) : body;
  }
}

// ---------------------------------------------------------------------------
// Combined studio page
// ---------------------------------------------------------------------------

/// Both v16 tools on one scrollable page: Island Studio v5 on top,
/// refraction preview below. Each half also works standalone.
class SukoonStudioV16 extends StatelessWidget {
  const SukoonStudioV16({
    super.key,
    this.onIslandChanged,
    this.onRefractionChanged,
    this.onCopy,
  });

  final ValueChanged<SukoonIslandRecipe>? onIslandChanged;
  final ValueChanged<SukoonRefractionRecipe>? onRefractionChanged;
  final ValueChanged<String>? onCopy;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: <Widget>[
        SukoonIslandStudioV5(
          scrollable: false,
          onChanged: onIslandChanged,
          onCopy: onCopy,
        ),
        SukoonRefractionPreview(
          scrollable: false,
          onChanged: onRefractionChanged,
          onCopy: onCopy,
        ),
      ],
    );
  }
}
