// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon AI Chat Kit (v6.1): a flagship, beginner-proof AI chat
// experience in the Sukoon identity — calm greeting hero, seed emblem,
// composer pill with modes, model picker, streaming thread with
// thinking indicator and code cards, history drawer, AI settings.
// Inspired by the calm confidence of global AI apps, designed
// originally for Sukoon: no third-party names, logos, or layouts.
// Responses are simulated; wire [SukoonAIChatScreen.onSend] to a real
// model backend for production.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app.dart';
import '../../circle_avatar.dart';
import '../../color_scheme.dart';
import '../../colors.dart';
import '../../divider.dart';
import '../../icons.dart';
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../scaffold.dart';
import '../../switch.dart';
import '../../text_field.dart';
import '../../theme.dart';
import '../app/sukoon_app.dart';
import '../feedback/sukoon_feedback.dart';
import '../foundation/sukoon_presets.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';
import 'sukoon_wallet.dart';

/// AI surface style: airy calm light or warm charcoal dark.
enum SukoonAIStyle {
  /// Airy off-white with a soft mint-blue gradient wash.
  calmLight,

  /// Warm charcoal with ivory type.
  warmDark,
}

/// Composer modes.
enum SukoonAIMode {
  chat('محادثة', Icons.chat_bubble_outline_rounded),
  search('بحث', Icons.public_rounded),
  deepThink('تفكير بعمق', Icons.psychology_rounded),
  voice('صوت', Icons.graphic_eq_rounded);

  const SukoonAIMode(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// One selectable model in the picker.
class SukoonAIModel {
  const SukoonAIModel({
    required this.name,
    required this.badge,
    required this.description,
  });

  final String name;
  final String badge;
  final String description;
}

/// Default Sukoon model lineup (simulated).
const List<SukoonAIModel> sukoonAIModels = <SukoonAIModel>[
  SukoonAIModel(
      name: 'سكون تلقائي', badge: 'متوازن', description: 'يختار الأنسب لكل سؤال'),
  SukoonAIModel(
      name: 'سكون سريع', badge: 'سريع', description: 'إجابات خاطفة للمهام اليومية'),
  SukoonAIModel(
      name: 'سكون عميق', badge: 'عميق', description: 'تفكير طويل للمسائل المعقدة'),
  SukoonAIModel(
      name: 'سكون مبدع', badge: 'إبداعي', description: 'كتابة وصور وأفكار خارج الصندوق'),
];

/// One chat message.
class SukoonAIMessage {
  const SukoonAIMessage({
    required this.text,
    required this.isUser,
    this.code,
    this.codeLanguage,
  });

  final String text;
  final bool isUser;
  final String? code;
  final String? codeLanguage;
}

class _AIColors {
  const _AIColors({
    required this.bg,
    required this.surface,
    required this.surfaceHigh,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.gold,
    required this.bubble,
    required this.dark,
  });

  final Color bg;
  final Color surface;
  final Color surfaceHigh;
  final Color ink;
  final Color muted;
  final Color accent;
  final Color gold;
  final Color bubble;
  final bool dark;

  static const _AIColors light = _AIColors(
    bg: Color(0xFFFAFAF7),
    surface: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFF1F0EA),
    ink: Color(0xFF171A17),
    muted: Color(0xFF6E756E),
    accent: Color(0xFF0B6552),
    gold: Color(0xFFB57E24),
    bubble: Color(0xFFECEAE2),
    dark: false,
  );

  static const _AIColors darkWarm = _AIColors(
    bg: Color(0xFF171512),
    surface: Color(0xFF211E1A),
    surfaceHigh: Color(0xFF2C2823),
    ink: Color(0xFFF3EFE6),
    muted: Color(0xFFA79E90),
    accent: Color(0xFF82D8BC),
    gold: Color(0xFFD9B36A),
    bubble: Color(0xFF2C2823),
    dark: true,
  );

  static _AIColors of(SukoonAIStyle style) =>
      style == SukoonAIStyle.calmLight ? light : darkWarm;
}

TextStyle _aiText(_AIColors c, double size,
    {FontWeight weight = FontWeight.w500, Color? color, double height = 1.55}) {
  return TextStyle(
    fontFamily: SukoonType.arabicFamily,
    fontFamilyFallback: const <String>[SukoonType.latinFamily],
    fontSize: size,
    fontWeight: weight,
    height: height,
    color: color ?? c.ink,
  );
}

// ---------------------------------------------------------------------------
// Markdown-ish rendering
// ---------------------------------------------------------------------------

/// Simple markdown-ish renderer: `#` headings, `-` lists, `**bold**`,
/// and inline `code` chips. Enough for calm assistant prose.
class SukoonMarkdownText extends StatelessWidget {
  const SukoonMarkdownText({
    super.key,
    required this.text,
    this.style,
    this.codeColor,
    this.codeBackground,
  });

  final String text;
  final TextStyle? style;
  final Color? codeColor;
  final Color? codeBackground;

  List<InlineSpan> _spans(String line, TextStyle base) {
    final List<InlineSpan> spans = <InlineSpan>[];
    final RegExp pattern = RegExp(r'(\*\*[^*]+\*\*|`[^`]+`)');
    int index = 0;
    for (final RegExpMatch match in pattern.allMatches(line)) {
      if (match.start > index) {
        spans.add(TextSpan(text: line.substring(index, match.start)));
      }
      final String token = match.group(0)!;
      if (token.startsWith('**')) {
        spans.add(TextSpan(
          text: token.substring(2, token.length - 2),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ));
      } else {
        spans.add(TextSpan(
          text: ' ${token.substring(1, token.length - 1)} ',
          style: TextStyle(
            fontFamily: SukoonType.latinFamily,
            fontSize: (base.fontSize ?? 16) * 0.88,
            color: codeColor ?? const Color(0xFF2F6F5E),
            backgroundColor:
                codeBackground ?? const Color(0xFFECEAE2),
          ),
        ));
      }
      index = match.end;
    }
    if (index < line.length) {
      spans.add(TextSpan(text: line.substring(index)));
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle base = style ??
        const TextStyle(
          fontFamily: SukoonType.arabicFamily,
          fontFamilyFallback: <String>[SukoonType.latinFamily],
          fontSize: 16.5,
          height: 1.65,
        );
    final List<Widget> blocks = <Widget>[];
    for (final String raw in text.split('\n')) {
      final String line = raw.trim();
      if (line.isEmpty) {
        blocks.add(const SizedBox(height: 8));
      } else if (line.startsWith('#')) {
        final String heading = line.replaceFirst(RegExp(r'^#+\s*'), '');
        blocks.add(Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 4),
          child: RichText(
            text: TextSpan(
              style: base.copyWith(
                  fontSize: (base.fontSize ?? 16) + 3,
                  fontWeight: FontWeight.w800),
              children: _spans(heading, base),
            ),
          ),
        ));
      } else if (line.startsWith('- ') || line.startsWith('• ')) {
        blocks.add(Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 9),
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: codeColor ?? const Color(0xFFB57E24),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RichText(
                  text: TextSpan(
                      style: base, children: _spans(line.substring(2), base)),
                ),
              ),
            ],
          ),
        ));
      } else {
        blocks.add(Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: RichText(
            text: TextSpan(style: base, children: _spans(line, base)),
          ),
        ));
      }
    }
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: blocks);
  }
}

/// Code block card with language label + copy.
class SukoonCodeBlock extends StatelessWidget {
  const SukoonCodeBlock({
    super.key,
    required this.code,
    this.language = 'dart',
    this.dark = false,
  });

  final String code;
  final String language;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color bg =
        dark ? const Color(0xFF100F0D) : const Color(0xFF1C1F1B);
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
            child: Row(
              children: <Widget>[
                Text(language,
                    style: const TextStyle(
                      fontFamily: SukoonType.latinFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFD9B36A),
                    )),
                const Spacer(),
                SukoonPressable(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: code));
                    HapticFeedback.selectionClick();
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.copy_rounded,
                        size: 16, color: Color(0xFFA79E90)),
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                code,
                style: const TextStyle(
                  fontFamily: SukoonType.latinFamily,
                  fontSize: 13.5,
                  height: 1.55,
                  color: Color(0xFFE8EDE6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Thinking indicator: pulsing seed + "يفكر...".
class SukoonThinkingIndicator extends StatefulWidget {
  const SukoonThinkingIndicator({super.key, this.dark = false});

  final bool dark;

  @override
  State<SukoonThinkingIndicator> createState() =>
      _SukoonThinkingIndicatorState();
}

class _SukoonThinkingIndicatorState extends State<SukoonThinkingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _AIColors c =
        widget.dark ? _AIColors.darkWarm : _AIColors.light;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? child) {
            final double t = reduced ? 0.5 : _controller.value;
            return Transform.scale(
              scale: 0.82 + 0.28 * Curves.easeInOut.transform(t),
              child: Opacity(opacity: 0.55 + 0.45 * t, child: child),
            );
          },
          child: SukoonSeedEmblem(size: 24, color: c.gold),
        ),
        const SizedBox(width: 10),
        Text('يفكر بهدوء…', style: _aiText(c, 14.5, color: c.muted)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Composer
// ---------------------------------------------------------------------------

/// AI composer pill: attach, text field, voice/send morph, mode chips.
class SukoonAIComposer extends StatefulWidget {
  const SukoonAIComposer({
    super.key,
    this.style = SukoonAIStyle.calmLight,
    this.modelName = 'سكون تلقائي',
    this.onSend,
    this.onModelTap,
    this.onAttach,
    this.initialMode = SukoonAIMode.chat,
  });

  final SukoonAIStyle style;
  final String modelName;
  final ValueChanged<String>? onSend;
  final VoidCallback? onModelTap;
  final VoidCallback? onAttach;
  final SukoonAIMode initialMode;

  @override
  State<SukoonAIComposer> createState() => _SukoonAIComposerState();
}

class _SukoonAIComposerState extends State<SukoonAIComposer> {
  final TextEditingController _controller = TextEditingController();
  late SukoonAIMode _mode = widget.initialMode;
  bool _hasText = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final String text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend?.call(text);
    _controller.clear();
    setState(() => _hasText = false);
  }

  Widget _chip(_AIColors c, String label, IconData? icon, bool selected,
      VoidCallback onTap) {
    return SukoonPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? (c.dark ? c.gold : const Color(0xFF171A17))
              : c.surfaceHigh,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: c.ink.withValues(alpha: c.dark ? 0.10 : 0.06),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon,
                  size: 15,
                  color: selected
                      ? (c.dark
                          ? const Color(0xFF2A2110)
                          : Colors.white)
                      : c.ink),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: _aiText(c, 13,
                  weight: FontWeight.w700,
                  color: selected
                      ? (c.dark
                          ? const Color(0xFF2A2110)
                          : Colors.white)
                      : c.ink),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final _AIColors c = _AIColors.of(widget.style);
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: c.ink.withValues(alpha: 0.07)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: c.dark ? 0.35 : 0.07),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              SukoonPressable(
                onTap: widget.onAttach,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: c.surfaceHigh,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add_rounded, size: 22, color: c.ink),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 4,
                  onChanged: (String v) =>
                      setState(() => _hasText = v.trim().isNotEmpty),
                  onSubmitted: (_) => _send(),
                  style: _aiText(c, 16),
                  decoration: InputDecoration(
                    hintText: 'اسأل سكون أي شيء…',
                    hintStyle: _aiText(c, 16, color: c.muted),
                    border: InputBorder.none,
                    filled: false,
                    isDense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 11),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SukoonPressable(
                onTap: _hasText ? _send : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutBack,
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _hasText
                        ? (c.dark ? c.gold : const Color(0xFF171A17))
                        : c.surfaceHigh,
                    shape: BoxShape.circle,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      _hasText
                          ? Icons.arrow_upward_rounded
                          : Icons.graphic_eq_rounded,
                      key: ValueKey<bool>(_hasText),
                      size: 21,
                      color: _hasText
                          ? (c.dark
                              ? const Color(0xFF2A2110)
                              : Colors.white)
                          : c.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                _chip(c, widget.modelName, Icons.auto_awesome_rounded,
                    false, () => widget.onModelTap?.call()),
                const SizedBox(width: 8),
                for (final SukoonAIMode mode in SukoonAIMode.values) ...<Widget>[
                  _chip(c, mode.label, mode.icon, _mode == mode,
                      () => setState(() => _mode = mode)),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Model picker
// ---------------------------------------------------------------------------

/// Model picker bottom sheet with badges + effort selector.
class SukoonModelPickerSheet extends StatefulWidget {
  const SukoonModelPickerSheet({
    super.key,
    this.style = SukoonAIStyle.calmLight,
    this.selected = 0,
    this.onSelected,
  });

  final SukoonAIStyle style;
  final int selected;
  final ValueChanged<int>? onSelected;

  static Future<void> show(BuildContext context,
      {SukoonAIStyle style = SukoonAIStyle.calmLight,
      int selected = 0,
      ValueChanged<int>? onSelected}) {
    return SukoonSheets.show<void>(
      context,
      builder: (BuildContext context) => SukoonModelPickerSheet(
          style: style, selected: selected, onSelected: onSelected),
    );
  }

  @override
  State<SukoonModelPickerSheet> createState() =>
      _SukoonModelPickerSheetState();
}

class _SukoonModelPickerSheetState extends State<SukoonModelPickerSheet> {
  late int _selected = widget.selected;
  int _effort = 1;

  @override
  Widget build(BuildContext context) {
    final _AIColors c = _AIColors.of(widget.style);
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: c.ink.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('اختر النموذج',
              style: _aiText(c, 20, weight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('كل نموذج مضبوط على إيقاع مختلف من التفكير',
              style: _aiText(c, 13.5, color: c.muted)),
          const SizedBox(height: 16),
          for (int i = 0; i < sukoonAIModels.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SukoonPressable(
                onTap: () {
                  setState(() => _selected = i);
                  widget.onSelected?.call(i);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _selected == i ? c.surfaceHigh : c.bg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _selected == i
                          ? c.gold.withValues(alpha: 0.65)
                          : c.ink.withValues(alpha: 0.07),
                      width: _selected == i ? 1.4 : 1,
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      SukoonSeedEmblem(size: 30, color: c.gold),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Text(sukoonAIModels[i].name,
                                    style: _aiText(c, 16,
                                        weight: FontWeight.w800)),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: c.accent.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(sukoonAIModels[i].badge,
                                      style: _aiText(c, 11,
                                          weight: FontWeight.w800,
                                          color: c.accent)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(sukoonAIModels[i].description,
                                style:
                                    _aiText(c, 13, color: c.muted)),
                          ],
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        child: _selected == i
                            ? Container(
                                key: const ValueKey<String>('check'),
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: c.dark
                                      ? c.gold
                                      : const Color(0xFF171A17),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.check_rounded,
                                    size: 17,
                                    color: c.dark
                                        ? const Color(0xFF2A2110)
                                        : Colors.white),
                              )
                            : Container(
                                key: const ValueKey<String>('empty'),
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: c.ink.withValues(alpha: 0.2)),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 6),
          Text('جهد التفكير',
              style: _aiText(c, 14.5, weight: FontWeight.w800)),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (int i = 0; i < 3; i++) ...<Widget>[
                Expanded(
                  child: SukoonPressable(
                    onTap: () => setState(() => _effort = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _effort == i
                            ? (c.dark
                                ? c.gold
                                : const Color(0xFF171A17))
                            : c.surfaceHigh,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        const <String>['خفيف', 'متوسط', 'عميق'][i],
                        style: _aiText(c, 14,
                            weight: FontWeight.w800,
                            color: _effort == i
                                ? (c.dark
                                    ? const Color(0xFF2A2110)
                                    : Colors.white)
                                : c.ink),
                      ),
                    ),
                  ),
                ),
                if (i < 2) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// History drawer
// ---------------------------------------------------------------------------

/// Chat history panel: search, grouped chats, account footer.
class SukoonAIHistoryDrawer extends StatefulWidget {
  const SukoonAIHistoryDrawer({
    super.key,
    this.style = SukoonAIStyle.calmLight,
    this.userName = 'مصطفى',
    this.onChatTap,
  });

  final SukoonAIStyle style;
  final String userName;
  final ValueChanged<String>? onChatTap;

  @override
  State<SukoonAIHistoryDrawer> createState() =>
      _SukoonAIHistoryDrawerState();
}

class _SukoonAIHistoryDrawerState extends State<SukoonAIHistoryDrawer> {
  String _query = '';
  String _selected = 'تصميم محفظة هادئة';

  static const Map<String, List<String>> _groups =
      <String, List<String>>{
    'اليوم': <String>['تصميم محفظة هادئة', 'خطة تعلم فلاتر'],
    'أمس': <String>['أفكار تطبيق للعادات', 'ترجمة مصطلحات التصميم'],
    'قبل ٧ أيام': <String>['قصة قصيرة عن البحر', 'جدول مذاكرة أسبوعي'],
  };

  @override
  Widget build(BuildContext context) {
    final _AIColors c = _AIColors.of(widget.style);
    return Container(
      color: c.bg,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SukoonSeedEmblem(size: 30, color: c.gold),
              const SizedBox(width: 10),
              Text('محادثات سكون',
                  style: _aiText(c, 18, weight: FontWeight.w800)),
              const Spacer(),
              SukoonPressable(
                onTap: () {},
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: c.dark ? c.gold : const Color(0xFF171A17),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.edit_square,
                      size: 18,
                      color: c.dark
                          ? const Color(0xFF2A2110)
                          : Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: c.surfaceHigh,
              borderRadius: BorderRadius.circular(999),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: <Widget>[
                Icon(Icons.search_rounded, size: 19, color: c.muted),
                const SizedBox(width: 9),
                Expanded(
                  child: TextField(
                    onChanged: (String v) =>
                        setState(() => _query = v.trim()),
                    style: _aiText(c, 14.5),
                    decoration: InputDecoration(
                      hintText: 'ابحث في محادثاتك…',
                      hintStyle: _aiText(c, 14.5, color: c.muted),
                      border: InputBorder.none,
                    filled: false,
                      isDense: true,
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              children: <Widget>[
                for (final MapEntry<String, List<String>> group
                    in _groups.entries) ...<Widget>[
                  if (group.value
                      .any((String t) => _query.isEmpty || t.contains(_query)))
                    Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 7),
                      child: Text(group.key,
                          style: _aiText(c, 12.5,
                              weight: FontWeight.w800, color: c.muted)),
                    ),
                  for (final String title in group.value)
                    if (_query.isEmpty || title.contains(_query))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: SukoonPressable(
                          onTap: () {
                            setState(() => _selected = title);
                            widget.onChatTap?.call(title);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 13),
                            decoration: BoxDecoration(
                              color: _selected == title
                                  ? c.surfaceHigh
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: _selected == title
                                    ? c.gold.withValues(alpha: 0.45)
                                    : Colors.transparent,
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                Icon(Icons.chat_bubble_outline_rounded,
                                    size: 17, color: c.muted),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: _aiText(c, 14.5,
                                          weight: _selected == title
                                              ? FontWeight.w800
                                              : FontWeight.w500)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: c.ink.withValues(alpha: 0.07)),
            ),
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 21,
                  backgroundColor: c.accent.withValues(alpha: 0.18),
                  child: Text(widget.userName.characters.first,
                      style: _aiText(c, 16,
                          weight: FontWeight.w800, color: c.accent)),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(widget.userName,
                          style: _aiText(c, 15, weight: FontWeight.w800)),
                      Text('خطة سكون بلس',
                          style: _aiText(c, 12.5, color: c.gold)),
                    ],
                  ),
                ),
                Icon(Icons.settings_outlined, size: 20, color: c.muted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// AI settings
// ---------------------------------------------------------------------------

/// AI settings screen: calm grouped inset lists.
class SukoonAISettingsScreen extends StatefulWidget {
  const SukoonAISettingsScreen({
    super.key,
    this.style = SukoonAIStyle.warmDark,
    this.userName = 'مصطفى',
  });

  final SukoonAIStyle style;
  final String userName;

  @override
  State<SukoonAISettingsScreen> createState() =>
      _SukoonAISettingsScreenState();
}

class _SukoonAISettingsScreenState extends State<SukoonAISettingsScreen> {
  bool _haptics = true;
  bool _notifications = true;
  bool _voice = false;
  bool _dark = true;

  Widget _group(_AIColors c, String title, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 9, right: 6),
          child: Text(title,
              style: _aiText(c, 13,
                  weight: FontWeight.w800, color: c.muted)),
        ),
        Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: c.ink.withValues(alpha: 0.06)),
          ),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < rows.length; i++) ...<Widget>[
                rows[i],
                if (i < rows.length - 1)
                  Divider(
                    height: 1,
                    indent: 58,
                    color: c.ink.withValues(alpha: 0.07),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(_AIColors c, IconData icon, String title,
      {String? value, bool? toggle, ValueChanged<bool>? onToggle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: c.accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: c.accent),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: _aiText(c, 15))),
          if (value != null)
            Text(value, style: _aiText(c, 13.5, color: c.muted)),
          if (toggle != null)
            Switch(
              value: toggle,
              onChanged: onToggle,
              activeThumbColor: Colors.white,
              activeTrackColor: c.accent,
            )
          else
            Icon(Icons.chevron_right_rounded, size: 19, color: c.muted),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final _AIColors c = _AIColors.of(widget.style);
    return Container(
      color: c.bg,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
        children: <Widget>[
          Text('الإعدادات',
              style: _aiText(c, 30, weight: FontWeight.w800)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: c.gold.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 27,
                  backgroundColor: c.gold.withValues(alpha: 0.2),
                  child: Text(widget.userName.characters.first,
                      style: _aiText(c, 21,
                          weight: FontWeight.w800, color: c.gold)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(widget.userName,
                          style: _aiText(c, 18, weight: FontWeight.w800)),
                      Text('سكون بلس • ١٥٬٠٠٠ نقطة',
                          style: _aiText(c, 13, color: c.gold)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                  decoration: BoxDecoration(
                    color: c.gold,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('ترقية',
                      style: _aiText(c, 13,
                          weight: FontWeight.w800,
                          color: const Color(0xFF2A2110))),
                ),
              ],
            ),
          ),
          _group(c, 'الحساب', <Widget>[
            _row(c, Icons.person_outline_rounded, 'الملف الشخصي'),
            _row(c, Icons.workspace_premium_rounded, 'الاشتراك',
                value: 'بلس'),
            _row(c, Icons.lock_outline_rounded, 'الخصوصية والأمان'),
          ]),
          _group(c, 'المظهر والتجربة', <Widget>[
            _row(c, Icons.dark_mode_outlined, 'الوضع الليلي الدافئ',
                toggle: _dark,
                onToggle: (bool v) => setState(() => _dark = v)),
            _row(c, Icons.language_rounded, 'اللغة', value: 'العربية'),
            _row(c, Icons.record_voice_over_outlined, 'صوت الردود',
                toggle: _voice,
                onToggle: (bool v) => setState(() => _voice = v)),
            _row(c, Icons.vibration_rounded, 'الاهتزاز',
                toggle: _haptics,
                onToggle: (bool v) => setState(() => _haptics = v)),
            _row(c, Icons.notifications_outlined, 'الإشعارات',
                toggle: _notifications,
                onToggle: (bool v) =>
                    setState(() => _notifications = v)),
          ]),
          _group(c, 'البيانات', <Widget>[
            _row(c, Icons.history_rounded, 'سجل المحادثات'),
            _row(c, Icons.download_outlined, 'تصدير بياناتي'),
            _row(c, Icons.delete_outline_rounded, 'حذف المحادثات'),
          ]),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Chat screen
// ---------------------------------------------------------------------------

/// Flagship AI chat screen: greeting hero or streaming thread,
/// composer, model picker, history + settings entry points.
///
/// ```dart
/// const SukoonAIChatScreen(userName: 'مصطفى')
/// ```
///
/// Simulated replies by default; [onSend] receives user text so a
/// real backend can be wired in.
class SukoonAIChatScreen extends StatefulWidget {
  const SukoonAIChatScreen({
    super.key,
    this.userName = 'مصطفى',
    this.style = SukoonAIStyle.calmLight,
    this.initialMessages = const <SukoonAIMessage>[],
    this.credits = 15000,
    this.onSend,
    this.simulatedReply,
  });

  final String userName;
  final SukoonAIStyle style;
  final List<SukoonAIMessage> initialMessages;
  final int credits;
  final ValueChanged<String>? onSend;

  /// Reply text used by the built-in simulation.
  final String? simulatedReply;

  @override
  State<SukoonAIChatScreen> createState() => _SukoonAIChatScreenState();
}

class _SukoonAIChatScreenState extends State<SukoonAIChatScreen> {
  late final List<SukoonAIMessage> _messages =
      List<SukoonAIMessage>.of(widget.initialMessages);
  int _model = 0;
  bool _thinking = false;
  String _streaming = '';
  Timer? _timer;
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  String get _greeting {
    final int hour = DateTime.now().hour;
    if (hour < 12) return 'صباح السكون';
    if (hour < 18) return 'نهارك سكون';
    return 'مساء السكون';
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _handleSend(String text) {
    widget.onSend?.call(text);
    setState(() {
      _messages.add(SukoonAIMessage(text: text, isUser: true));
      _thinking = true;
      _streaming = '';
    });
    _scrollToEnd();
    final String reply = widget.simulatedReply ??
        'أهلًا بك. فكّرت في سؤالك بهدوء، وهذه خلاصة مرتّبة:\n'
            '# الفكرة الأساسية\n'
            'ابدأ من **النتيجة** التي تريدها، ثم ارجع خطوة للخلف.\n'
            '- حدّد الهدف بجملة واحدة\n'
            '- قسّمه إلى خطوات صغيرة\n'
            '- راجع كل خطوة قبل الانتقال\n'
            'لو حابب، أكمل معاك بمثال عملي أو خطة مفصّلة.';
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      setState(() => _thinking = false);
      int index = 0;
      _timer = Timer.periodic(const Duration(milliseconds: 14), (Timer t) {
        if (!mounted) {
          t.cancel();
          return;
        }
        index = math.min(reply.length, index + 3);
        setState(() => _streaming = reply.substring(0, index));
        if (index >= reply.length) {
          t.cancel();
          setState(() {
            _messages.add(SukoonAIMessage(text: reply, isUser: false));
            _streaming = '';
          });
          _scrollToEnd();
        }
      });
    });
  }

  Widget _header(_AIColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
      child: Row(
        children: <Widget>[
          SukoonPressable(
            onTap: () => SukoonSheets.show<void>(
              context,
              builder: (BuildContext context) => SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.82,
                child: SukoonAIHistoryDrawer(
                    style: widget.style, userName: widget.userName),
              ),
            ),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: c.surface,
                shape: BoxShape.circle,
                border: Border.all(color: c.ink.withValues(alpha: 0.08)),
              ),
              child: Icon(Icons.menu_rounded, size: 20, color: c.ink),
            ),
          ),
          const Spacer(),
          SukoonPressable(
            onTap: () => SukoonModelPickerSheet.show(context,
                style: widget.style,
                selected: _model,
                onSelected: (int i) => setState(() => _model = i)),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: c.ink.withValues(alpha: 0.08)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SukoonSeedEmblem(size: 18, color: c.gold),
                  const SizedBox(width: 8),
                  Text(sukoonAIModels[_model].name,
                      style: _aiText(c, 14.5, weight: FontWeight.w800)),
                  const SizedBox(width: 4),
                  Icon(Icons.keyboard_arrow_down_rounded,
                      size: 18, color: c.muted),
                ],
              ),
            ),
          ),
          const Spacer(),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: c.ink.withValues(alpha: 0.08)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.auto_awesome_rounded, size: 16, color: c.gold),
                const SizedBox(width: 6),
                Text(
                  SukoonMoneyFormatter.arabizeDigits(
                      SukoonMoneyFormatter.group(
                          widget.credits.toDouble(),
                          decimals: 0)),
                  style: _aiText(c, 13.5, weight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _greetingHero(_AIColors c) {
    const List<({IconData icon, String label})> suggestions =
        <({IconData icon, String label})>[
      (icon: Icons.search_rounded, label: 'بحث عميق'),
      (icon: Icons.image_outlined, label: 'إنشاء صورة'),
      (icon: Icons.smart_toy_outlined, label: 'وكلاء'),
      (icon: Icons.edit_note_rounded, label: 'كتابة'),
      (icon: Icons.code_rounded, label: 'برمجة'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          _AnimatedSeed(style: widget.style),
          const SizedBox(height: 26),
          Text(
            '$_greeting، ${widget.userName}',
            textAlign: TextAlign.center,
            style: _aiText(c, 34, weight: FontWeight.w800, height: 1.3),
          ),
          const SizedBox(height: 10),
          Text(
            'بماذا نفكّر معًا اليوم؟',
            textAlign: TextAlign.center,
            style: _aiText(c, 17, color: c.muted),
          ),
          const SizedBox(height: 30),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              for (final ({IconData icon, String label}) s in suggestions)
                SukoonPressable(
                  onTap: () => _handleSend(s.label),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 17, vertical: 12),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                          color: c.ink.withValues(alpha: 0.08)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(s.icon, size: 18, color: c.accent),
                        const SizedBox(width: 8),
                        Text(s.label,
                            style: _aiText(c, 14.5,
                                weight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _messageBubble(_AIColors c, SukoonAIMessage message) {
    if (message.isUser) {
      return Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 300),
          margin: const EdgeInsets.only(bottom: 18),
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
          decoration: BoxDecoration(
            color: c.bubble,
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(24),
              topLeft: Radius.circular(24),
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(8),
            ),
          ),
          child: Text(message.text, style: _aiText(c, 15.5)),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SukoonSeedEmblem(size: 20, color: c.gold),
              const SizedBox(width: 8),
              Text(sukoonAIModels[_model].name,
                  style: _aiText(c, 13,
                      weight: FontWeight.w800, color: c.muted)),
            ],
          ),
          const SizedBox(height: 10),
          SukoonMarkdownText(
            text: message.text,
            style: _aiText(c, 16.5, height: 1.7),
            codeColor: c.accent,
            codeBackground: c.surfaceHigh,
          ),
          if (message.code != null) ...<Widget>[
            const SizedBox(height: 12),
            SukoonCodeBlock(
              code: message.code!,
              language: message.codeLanguage ?? 'dart',
              dark: c.dark,
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (final IconData icon in const <IconData>[
                Icons.copy_rounded,
                Icons.thumb_up_outlined,
                Icons.thumb_down_outlined,
                Icons.volume_up_outlined,
                Icons.share_outlined,
                Icons.refresh_rounded,
              ])
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: SukoonPressable(
                    onTap: () {
                      if (icon == Icons.copy_rounded) {
                        Clipboard.setData(
                            ClipboardData(text: message.text));
                      }
                      HapticFeedback.selectionClick();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(7),
                      child: Icon(icon, size: 18, color: c.muted),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final _AIColors c = _AIColors.of(widget.style);
    final bool empty =
        _messages.isEmpty && !_thinking && _streaming.isEmpty;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: c.dark
              ? <Color>[c.bg, const Color(0xFF1E1B16), c.bg]
              : <Color>[
                  c.bg,
                  const Color(0xFFF4F7F2),
                  const Color(0xFFDCEEE8),
                ],
          stops: const <double>[0, 0.62, 1],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            _header(c),
            Expanded(
              child: empty
                  ? _greetingHero(c)
                  : ListView(
                      controller: _scroll,
                      padding:
                          const EdgeInsets.fromLTRB(22, 18, 22, 12),
                      children: <Widget>[
                        for (final SukoonAIMessage m in _messages)
                          _messageBubble(c, m),
                        if (_thinking)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: SukoonThinkingIndicator(dark: c.dark),
                          ),
                        if (_streaming.isNotEmpty)
                          _messageBubble(
                            c,
                            SukoonAIMessage(
                                text: _streaming, isUser: false),
                          ),
                        if (!_thinking && _streaming.isEmpty) ...<Widget>[
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              for (final String follow in const <String>[
                                'اشرح أكثر',
                                'مثال عملي',
                                'لخّص في نقاط',
                              ])
                                SukoonPressable(
                                  onTap: () => _handleSend(follow),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 9),
                                    decoration: BoxDecoration(
                                      color: c.surface,
                                      borderRadius:
                                          BorderRadius.circular(999),
                                      border: Border.all(
                                          color: c.ink
                                              .withValues(alpha: 0.08)),
                                    ),
                                    child: Text(follow,
                                        style: _aiText(c, 13.5,
                                            weight: FontWeight.w700)),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 118),
              child: SukoonAIComposer(
                style: widget.style,
                modelName: sukoonAIModels[_model].name,
                onSend: _handleSend,
                onModelTap: () => SukoonModelPickerSheet.show(context,
                    style: widget.style,
                    selected: _model,
                    onSelected: (int i) =>
                        setState(() => _model = i)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedSeed extends StatefulWidget {
  const _AnimatedSeed({required this.style});
  final SukoonAIStyle style;

  @override
  State<_AnimatedSeed> createState() => _AnimatedSeedState();
}

class _AnimatedSeedState extends State<_AnimatedSeed>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _AIColors c = _AIColors.of(widget.style);
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double t = reduced ? 0.5 : _controller.value;
        return Transform.rotate(
          angle: (t - 0.5) * 0.35,
          child: Transform.scale(
            scale: 0.94 + 0.10 * Curves.easeInOut.transform(t),
            child: child,
          ),
        );
      },
      child: SukoonSeedEmblem(size: 62, color: c.gold),
    );
  }
}

// ---------------------------------------------------------------------------
// One-liner apps + template gallery
// ---------------------------------------------------------------------------

/// One-liner AI chat app — gorgeous by default, zero design decisions.
///
/// ```dart
/// void main() => runApp(const SukoonAIChatApp(userName: 'مصطفى'));
/// ```
class SukoonAIChatApp extends StatelessWidget {
  const SukoonAIChatApp({
    super.key,
    this.userName = 'مصطفى',
    this.dark = false,
  });

  final String userName;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: 'سكون AI',
      preset: SukoonPreset.sukoon,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      island: true,
      home: Scaffold(
        body: SukoonAIChatScreen(
          userName: userName,
          style: dark ? SukoonAIStyle.warmDark : SukoonAIStyle.calmLight,
        ),
      ),
    );
  }
}

/// One-liner wallet app in the Onyx Olive flagship preset.
///
/// ```dart
/// void main() => runApp(const SukoonWalletApp());
/// ```
class SukoonWalletApp extends StatelessWidget {
  const SukoonWalletApp({super.key, this.dark = true});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: 'محفظة سكون',
      preset: SukoonPreset.onyxOlive,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      island: true,
      home: const Scaffold(body: SukoonWalletScreen()),
    );
  }
}

/// Template gallery: pick a template, get an instant gorgeous screen.
/// Built for beginners — every template is production-styled.
class SukoonTemplateGallery extends StatelessWidget {
  const SukoonTemplateGallery({super.key, this.onPick});

  /// Called with the template id: ai, wallet, shop, music, settings.
  final ValueChanged<String>? onPick;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    const List<
        ({String id, IconData icon, String title, String sub, Color color})>
        templates =
        <({String id, IconData icon, String title, String sub, Color color})>[
      (
        id: 'ai',
        icon: Icons.auto_awesome_rounded,
        title: 'محادثة ذكاء اصطناعي',
        sub: 'ترحيب هادئ ومؤلّف ونماذج',
        color: Color(0xFFB57E24)
      ),
      (
        id: 'wallet',
        icon: Icons.account_balance_wallet_rounded,
        title: 'محفظة مالية',
        sub: 'رصيد وأصول ومكافآت',
        color: Color(0xFF4ADE9E)
      ),
      (
        id: 'shop',
        icon: Icons.shopping_bag_rounded,
        title: 'متجر',
        sub: 'منتجات وسلة ودفع',
        color: Color(0xFF7FD1B9)
      ),
      (
        id: 'music',
        icon: Icons.music_note_rounded,
        title: 'موسيقى',
        sub: 'مشغّل وكلمات وقوائم',
        color: Color(0xFF9DB38A)
      ),
      (
        id: 'settings',
        icon: Icons.settings_rounded,
        title: 'إعدادات',
        sub: 'قوائم مجمعة أنيقة',
        color: Color(0xFFD9B36A)
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
      children: <Widget>[
        Text('قوالب جاهزة',
            style: TextStyle(
              fontFamily: SukoonType.arabicFamily,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            )),
        const SizedBox(height: 6),
        Text('اختر قالبًا واحصل على شاشة احترافية فورًا، بدون أي قرارات تصميم',
            style: TextStyle(
              fontFamily: SukoonType.arabicFamily,
              fontSize: 14.5,
              color: scheme.onSurfaceVariant,
            )),
        const SizedBox(height: 20),
        for (final ({String id, IconData icon, String title, String sub, Color color}) t
            in templates)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SukoonPressable(
              onTap: () => onPick?.call(t.id),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.55)),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: t.color.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(t.icon, size: 27, color: t.color),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(t.title,
                              style: TextStyle(
                                fontFamily: SukoonType.arabicFamily,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: scheme.onSurface,
                              )),
                          Text(t.sub,
                              style: TextStyle(
                                fontFamily: SukoonType.arabicFamily,
                                fontSize: 13,
                                color: scheme.onSurfaceVariant,
                              )),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        color: scheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
