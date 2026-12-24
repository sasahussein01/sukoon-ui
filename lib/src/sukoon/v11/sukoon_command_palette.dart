// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// لوحة أوامر سكون وبحثه الذكي (v11) — مكوّنات مكتبة جاهزة للإسقاط في
// أي تطبيق: نموذج أمر نظيف، محرّك بحث ضبابي يفهم العربية (تشكيل،
// ة/ه، ي/ى، همزات)، لوحة زجاجية ببحث فوري وتنقّل بلوحة المفاتيح
// وأقسام «الأخيرة»، بحث شامل مصنّف، وورقة اختصارات.
// Sukoon Command Palette + Smart Search (v11): drop-in library
// components for any app — a clean command model, an Arabic-aware
// fuzzy engine (diacritics, ة/ه, ي/ى, hamza variants), a glass palette
// with instant search, keyboard navigation and recents, categorized
// global search, and a shortcuts help sheet.
//
// ```dart
// final picked = await showSukoonCommandPalette(context, commands: [
//   SukoonCommand(
//     id: 'new-doc',
//     titleAr: 'مستند جديد',
//     titleEn: 'New document',
//     icon: Icons.note_add_rounded,
//     categoryAr: 'إنشاء',
//     shortcut: '⌘N',
//     action: () => createDocument(),
//   ),
// ]);
// ```
//
// Or bind ⌘K / Ctrl+K around your app shell:
//
// ```dart
// SukoonCommandPaletteShortcut(commands: myCommands, child: home)
// ```

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../bottom_sheet.dart';
import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../text_field.dart';
import '../../theme.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

/// أمر واحد في لوحة الأوامر — بيانات + فعل اختياري.
/// One command in the palette: data plus an optional [action]. When the
/// user picks it, the palette records it in recents, calls
/// `onSelected`, closes (if shown as a sheet), then runs [action].
class SukoonCommand {
  const SukoonCommand({
    required this.id,
    required this.titleAr,
    this.titleEn,
    this.subtitleAr,
    this.subtitleEn,
    this.icon = Icons.bolt_rounded,
    this.categoryAr = 'عام',
    this.categoryEn,
    this.keywords = const <String>[],
    this.shortcut,
    this.enabled = true,
    this.action,
  });

  /// Stable unique id — used for recents and identity.
  final String id;

  /// Arabic title (primary; Sukoon is Arabic-first).
  final String titleAr;

  /// English title, shown when the locale is not Arabic.
  final String? titleEn;

  /// Optional Arabic subtitle (context, path, hint…).
  final String? subtitleAr;

  /// Optional English subtitle.
  final String? subtitleEn;

  /// Leading icon.
  final IconData icon;

  /// Arabic group label the command is listed under.
  final String categoryAr;

  /// English group label.
  final String? categoryEn;

  /// Extra search terms (synonyms, transliterations) that match but
  /// are never displayed.
  final List<String> keywords;

  /// Display shortcut, e.g. `⌘K` or `Ctrl+Shift+P`. Display only —
  /// bind real keys with [SukoonCommandPaletteShortcut] or your own
  /// `Shortcuts`.
  final String? shortcut;

  /// Disabled commands render dimmed and cannot be picked.
  final bool enabled;

  /// Runs after the palette closes. May be null if the host prefers
  /// handling selection through `onSelected` / the returned future.
  final VoidCallback? action;

  /// Title for the given language direction of the UI.
  String titleFor({required bool arabic}) =>
      arabic ? titleAr : (titleEn ?? titleAr);

  /// Subtitle for the given language, or null.
  String? subtitleFor({required bool arabic}) =>
      arabic ? subtitleAr : (subtitleEn ?? subtitleAr);

  /// Category label for the given language.
  String categoryFor({required bool arabic}) =>
      arabic ? categoryAr : (categoryEn ?? categoryAr);

  @override
  bool operator ==(Object other) => other is SukoonCommand && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// مدى نصي [start, end) داخل عنوان — لإبراز التطابق.
/// A half-open text range inside a title, for match highlighting.
/// Indices refer to the *original* (un-normalized) string.
class SukoonTextRange {
  const SukoonTextRange(this.start, this.end)
    : assert(start >= 0),
      assert(end >= start);

  final int start;
  final int end;

  @override
  bool operator ==(Object other) =>
      other is SukoonTextRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'SukoonTextRange($start, $end)';
}

/// نوع التطابق الضبابي، من الأقوى إلى الأضعف.
/// How a query matched a target, strongest first.
enum SukoonMatchKind {
  /// Query is a prefix of the target.
  prefix,

  /// Query starts at a word boundary inside the target.
  wordStart,

  /// Query appears as a contiguous substring.
  substring,

  /// Query characters appear in order but scattered.
  subsequence,
}

/// نتيجة تطابق واحدة: درجة ومديات إبراز.
/// One fuzzy match: a [score] (higher is better) and the highlight
/// [ranges] in the original string.
class SukoonFuzzyMatch {
  const SukoonFuzzyMatch({
    required this.score,
    required this.kind,
    required this.ranges,
  });

  final double score;
  final SukoonMatchKind kind;
  final List<SukoonTextRange> ranges;
}

/// أمر مع درجة بحثه ومديات إبراز عنوانه.
/// A command plus its search score and title highlight ranges.
class SukoonCommandResult {
  const SukoonCommandResult({
    required this.command,
    required this.score,
    required this.titleRanges,
  });

  final SukoonCommand command;
  final double score;

  /// Ranges to highlight inside the displayed title (may be empty when
  /// the match came from keywords/subtitle only).
  final List<SukoonTextRange> titleRanges;
}

// ---------------------------------------------------------------------------
// Fuzzy engine (pure Dart, Arabic-aware)
// ---------------------------------------------------------------------------

/// محرّك البحث الضبابي — نقي وقابل للاختبار بدون واجهة.
/// The fuzzy search engine: pure Dart, no widgets, fully testable.
///
/// Normalization folds Arabic spelling variants so «مدرسه» finds
/// «مدرسة», «على» finds «علي», «احمد» finds «أحمد», and diacritics /
/// tatweel are ignored. Latin text is lower-cased. Scoring ranks
/// prefix > word-start > substring > subsequence, with small penalties
/// for length difference and scatter.
abstract final class SukoonFuzzy {
  /// يطوي الحروف العربية المتكافئة ويزيل التشكيل والتطويل.
  /// Folds Arabic variants (ة→ه, ى→ي, أ/إ/آ→ا, ؤ→و, ئ→ي), strips
  /// diacritics and tatweel, lower-cases Latin, collapses whitespace.
  static String normalize(String input) => _normalizeMapped(input).text;

  /// يطابق [query] مع [target]؛ يعيد null عند عدم التطابق.
  /// Matches [query] against [target]; null when there is no match.
  /// An empty query matches everything with score 0 and no ranges.
  static SukoonFuzzyMatch? match(String query, String target) {
    final _Normalized q = _normalizeMapped(query);
    if (q.text.isEmpty) {
      return const SukoonFuzzyMatch(
        score: 0,
        kind: SukoonMatchKind.prefix,
        ranges: <SukoonTextRange>[],
      );
    }
    final _Normalized t = _normalizeMapped(target);
    if (t.text.isEmpty) {
      return null;
    }
    return _matchNormalized(q.text, t);
  }

  /// يبحث في قائمة أوامر ويرتّبها بالأقوى تطابقًا.
  /// Searches [commands] for [query] across title, subtitle, category
  /// and keywords, returning matches sorted best-first. Multi-word
  /// queries require every word to match somewhere in the command.
  static List<SukoonCommandResult> searchCommands(
    List<SukoonCommand> commands,
    String query, {
    bool arabic = true,
  }) {
    final List<SukoonCommandResult> results = <SukoonCommandResult>[];
    for (final SukoonCommand command in commands) {
      final SukoonCommandResult? result = _scoreCommand(
        command,
        query,
        arabic: arabic,
      );
      if (result != null) {
        results.add(result);
      }
    }
    results.sort(
      (SukoonCommandResult a, SukoonCommandResult b) =>
          b.score.compareTo(a.score),
    );
    return results;
  }

  static SukoonCommandResult? _scoreCommand(
    SukoonCommand command,
    String query, {
    required bool arabic,
  }) {
    final String title = command.titleFor(arabic: arabic);
    final String otherTitle = command.titleFor(arabic: !arabic);
    final List<(String, double)> fields = <(String, double)>[
      (title, 1.0),
      if (otherTitle != title) (otherTitle, 0.92),
      if (command.subtitleFor(arabic: arabic) != null)
        (command.subtitleFor(arabic: arabic)!, 0.55),
      (command.categoryFor(arabic: arabic), 0.45),
      for (final String k in command.keywords) (k, 0.5),
    ];

    // Whole-query match against the best single field.
    double best = -1;
    List<SukoonTextRange> titleRanges = const <SukoonTextRange>[];
    for (int i = 0; i < fields.length; i++) {
      final SukoonFuzzyMatch? m = match(query, fields[i].$1);
      if (m == null) {
        continue;
      }
      final double weighted = m.score * fields[i].$2;
      if (weighted > best) {
        best = weighted;
        titleRanges = i == 0 ? m.ranges : const <SukoonTextRange>[];
      }
    }
    if (best >= 0) {
      return SukoonCommandResult(
        command: command,
        score: best,
        titleRanges: titleRanges,
      );
    }

    // Multi-word: every token must match some field.
    final List<String> tokens = normalize(query)
        .split(' ')
        .where((String s) => s.isNotEmpty)
        .toList();
    if (tokens.length < 2) {
      return null;
    }
    double total = 0;
    final List<SukoonTextRange> ranges = <SukoonTextRange>[];
    for (final String token in tokens) {
      double tokenBest = -1;
      List<SukoonTextRange> tokenRanges = const <SukoonTextRange>[];
      for (int i = 0; i < fields.length; i++) {
        final SukoonFuzzyMatch? m = match(token, fields[i].$1);
        if (m == null) {
          continue;
        }
        final double weighted = m.score * fields[i].$2;
        if (weighted > tokenBest) {
          tokenBest = weighted;
          tokenRanges = i == 0 ? m.ranges : const <SukoonTextRange>[];
        }
      }
      if (tokenBest < 0) {
        return null;
      }
      total += tokenBest;
      ranges.addAll(tokenRanges);
    }
    return SukoonCommandResult(
      command: command,
      score: total / tokens.length,
      titleRanges: _mergeRanges(ranges),
    );
  }

  static SukoonFuzzyMatch? _matchNormalized(String q, _Normalized t) {
    final String target = t.text;
    final int index = target.indexOf(q);
    if (index >= 0) {
      final SukoonMatchKind kind;
      final double base;
      if (index == 0) {
        kind = SukoonMatchKind.prefix;
        base = 100;
      } else if (target[index - 1] == ' ') {
        kind = SukoonMatchKind.wordStart;
        base = 84;
      } else {
        kind = SukoonMatchKind.substring;
        base = 64;
      }
      // Prefer tight fits and early hits.
      final double score =
          base -
          (target.length - q.length) * 0.35 -
          index * 0.6 +
          (target.length == q.length ? 12 : 0);
      return SukoonFuzzyMatch(
        score: score,
        kind: kind,
        ranges: <SukoonTextRange>[t.range(index, index + q.length)],
      );
    }

    // Subsequence: greedy scan, rewarding consecutive runs and
    // word-boundary starts, penalizing scatter.
    final List<int> hits = <int>[];
    int qi = 0;
    for (int ti = 0; ti < target.length && qi < q.length; ti++) {
      if (target[ti] == q[qi]) {
        hits.add(ti);
        qi++;
      }
    }
    if (qi < q.length) {
      return null;
    }
    int consecutive = 0;
    int boundaryStarts = 0;
    for (int i = 0; i < hits.length; i++) {
      if (i > 0 && hits[i] == hits[i - 1] + 1) {
        consecutive++;
      }
      if (hits[i] == 0 || target[hits[i] - 1] == ' ') {
        boundaryStarts++;
      }
    }
    final int span = hits.last - hits.first + 1;
    final double score =
        40 +
        consecutive * 3.0 +
        boundaryStarts * 2.5 -
        (span - q.length) * 1.1 -
        hits.first * 0.5;
    return SukoonFuzzyMatch(
      score: math.max(score, 1),
      kind: SukoonMatchKind.subsequence,
      ranges: _mergeRanges(<SukoonTextRange>[
        for (final int h in hits) t.range(h, h + 1),
      ]),
    );
  }

  static List<SukoonTextRange> _mergeRanges(List<SukoonTextRange> ranges) {
    if (ranges.length < 2) {
      return ranges;
    }
    final List<SukoonTextRange> sorted = List<SukoonTextRange>.of(ranges)
      ..sort((SukoonTextRange a, SukoonTextRange b) => a.start - b.start);
    final List<SukoonTextRange> merged = <SukoonTextRange>[sorted.first];
    for (final SukoonTextRange r in sorted.skip(1)) {
      final SukoonTextRange last = merged.last;
      if (r.start <= last.end) {
        merged[merged.length - 1] = SukoonTextRange(
          last.start,
          math.max(last.end, r.end),
        );
      } else {
        merged.add(r);
      }
    }
    return merged;
  }

  static _Normalized _normalizeMapped(String input) {
    final StringBuffer out = StringBuffer();
    final List<int> map = <int>[];
    bool lastWasSpace = true; // trims leading space
    for (int i = 0; i < input.length; i++) {
      final int code = input.codeUnitAt(i);
      // Diacritics (harakat), superscript alef, tatweel: dropped.
      if ((code >= 0x064B && code <= 0x0652) ||
          code == 0x0670 ||
          code == 0x0640) {
        continue;
      }
      String ch = input[i];
      switch (ch) {
        case 'ة':
          ch = 'ه';
        case 'ى':
          ch = 'ي';
        case 'أ':
        case 'إ':
        case 'آ':
        case 'ٱ':
          ch = 'ا';
        case 'ؤ':
          ch = 'و';
        case 'ئ':
          ch = 'ي';
        default:
          ch = ch.toLowerCase();
      }
      if (ch.trim().isEmpty) {
        if (lastWasSpace) {
          continue;
        }
        ch = ' ';
        lastWasSpace = true;
      } else {
        lastWasSpace = false;
      }
      out.write(ch);
      map.add(i);
    }
    String text = out.toString();
    if (text.endsWith(' ')) {
      text = text.substring(0, text.length - 1);
      map.removeLast();
    }
    return _Normalized(text, map, input.length);
  }
}

/// Normalized text plus a map back to original indices, so highlight
/// ranges land on the string the user actually sees.
class _Normalized {
  const _Normalized(this.text, this.map, this.originalLength);

  final String text;
  final List<int> map;
  final int originalLength;

  SukoonTextRange range(int start, int end) {
    final int s = map[start];
    int e = map[end - 1] + 1;
    // Swallow trailing diacritics so the highlight covers the letter.
    if (e > originalLength) {
      e = originalLength;
    }
    return SukoonTextRange(s, e);
  }
}

// ---------------------------------------------------------------------------
// Recents
// ---------------------------------------------------------------------------

/// مخزن «الأوامر الأخيرة» في الذاكرة.
/// In-memory recents store. Pass your own instance to persist/share it
/// across palettes, or use the process-wide [SukoonCommandRecents.shared].
/// Hosts that need durability can listen and mirror [ids] to storage.
class SukoonCommandRecents extends ChangeNotifier {
  SukoonCommandRecents({this.maxEntries = 6, List<String>? initial})
    : _ids = <String>[...?initial];

  /// Process-wide default store used when none is supplied.
  static final SukoonCommandRecents shared = SukoonCommandRecents();

  /// Maximum remembered commands.
  final int maxEntries;

  final List<String> _ids;

  /// Recent command ids, most recent first (unmodifiable).
  List<String> get ids => List<String>.unmodifiable(_ids);

  /// Records [id] as most-recent, de-duplicated and capped.
  void record(String id) {
    _ids
      ..remove(id)
      ..insert(0, id);
    if (_ids.length > maxEntries) {
      _ids.removeRange(maxEntries, _ids.length);
    }
    notifyListeners();
  }

  /// Forgets everything.
  void clear() {
    if (_ids.isEmpty) {
      return;
    }
    _ids.clear();
    notifyListeners();
  }

  /// Resolves stored ids against [commands], skipping unknown ids.
  List<SukoonCommand> resolve(List<SukoonCommand> commands) {
    final Map<String, SukoonCommand> byId = <String, SukoonCommand>{
      for (final SukoonCommand c in commands) c.id: c,
    };
    return <SukoonCommand>[
      for (final String id in _ids)
        if (byId[id] != null) byId[id]!,
    ];
  }
}

// ---------------------------------------------------------------------------
// Highlighted text
// ---------------------------------------------------------------------------

/// نص مع إبراز مديات التطابق بلون البذرة الذهبي.
/// Text with match [ranges] highlighted in the golden seed color.
/// Reusable anywhere search results are shown.
class SukoonHighlightedText extends StatelessWidget {
  const SukoonHighlightedText({
    super.key,
    required this.text,
    this.ranges = const <SukoonTextRange>[],
    this.style,
    this.highlightStyle,
    this.maxLines = 1,
  });

  final String text;
  final List<SukoonTextRange> ranges;
  final TextStyle? style;

  /// Style for matched spans; defaults to bold seed-gold on a soft
  /// seed container wash.
  final TextStyle? highlightStyle;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    final TextStyle base = style ?? const TextStyle(fontSize: 16);
    final TextStyle hi =
        highlightStyle ??
        base.copyWith(
          color: dark ? SukoonColors.darkSeed : SukoonColors.lightSeed,
          fontWeight: FontWeight.w800,
          backgroundColor:
              (dark
                      ? SukoonColors.darkSeedContainer
                      : SukoonColors.lightSeedContainer)
                  .withValues(alpha: 0.65),
        );
    if (ranges.isEmpty) {
      return Text(
        text,
        style: base,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
      );
    }
    final List<TextSpan> spans = <TextSpan>[];
    int cursor = 0;
    for (final SukoonTextRange r in ranges) {
      final int start = r.start.clamp(0, text.length);
      final int end = r.end.clamp(start, text.length);
      if (start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, start)));
      }
      if (end > start) {
        spans.add(TextSpan(text: text.substring(start, end), style: hi));
      }
      cursor = math.max(cursor, end);
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }
    return Text.rich(
      TextSpan(style: base, children: spans),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}

// ---------------------------------------------------------------------------
// Command palette
// ---------------------------------------------------------------------------

/// لوحة الأوامر الزجاجية — بحث فوري، أقسام، أخيرة، تنقّل بالمفاتيح.
/// The glass command palette. Embed it directly, or present it with
/// [showSukoonCommandPalette]. Arrow keys move, Enter picks, Esc
/// closes (when presented). Honors RTL and reduced motion.
class SukoonCommandPalette extends StatefulWidget {
  const SukoonCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.onClose,
    this.recents,
    this.hintAr = 'ابحث عن أمر أو اكتب ما تريد…',
    this.hintEn = 'Search commands…',
    this.autofocus = true,
    this.maxHeight = 520,
    this.showShortcutChips = true,
  });

  /// All commands the palette can run.
  final List<SukoonCommand> commands;

  /// Called with the picked command (before its [SukoonCommand.action]).
  final ValueChanged<SukoonCommand>? onSelected;

  /// Called to dismiss the host sheet/dialog with the picked command
  /// (or null on Esc). Supplied by [showSukoonCommandPalette].
  final ValueChanged<SukoonCommand?>? onClose;

  /// Recents store; defaults to [SukoonCommandRecents.shared].
  final SukoonCommandRecents? recents;

  final String hintAr;
  final String hintEn;
  final bool autofocus;

  /// Cap on palette height; the list scrolls inside.
  final double maxHeight;

  /// Show each command's shortcut chip on the trailing edge.
  final bool showShortcutChips;

  @override
  State<SukoonCommandPalette> createState() => _SukoonCommandPaletteState();
}

class _PaletteSection {
  const _PaletteSection(this.title, this.results, {this.isRecents = false});

  final String title;
  final List<SukoonCommandResult> results;
  final bool isRecents;
}

class _SukoonCommandPaletteState extends State<SukoonCommandPalette> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  String _query = '';
  int _selected = 0;

  SukoonCommandRecents get _recents =>
      widget.recents ?? SukoonCommandRecents.shared;

  bool get _arabic =>
      Localizations.localeOf(context).languageCode == 'ar' ||
      Directionality.of(context) == TextDirection.rtl;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  List<_PaletteSection> _sections() {
    final bool arabic = _arabic;
    if (_query.trim().isEmpty) {
      final List<_PaletteSection> sections = <_PaletteSection>[];
      final List<SukoonCommand> recent = _recents.resolve(widget.commands);
      if (recent.isNotEmpty) {
        sections.add(
          _PaletteSection(arabic ? 'الأخيرة' : 'Recent', <SukoonCommandResult>[
            for (final SukoonCommand c in recent)
              SukoonCommandResult(
                command: c,
                score: 0,
                titleRanges: const <SukoonTextRange>[],
              ),
          ], isRecents: true),
        );
      }
      final Map<String, List<SukoonCommandResult>> grouped =
          <String, List<SukoonCommandResult>>{};
      for (final SukoonCommand c in widget.commands) {
        grouped
            .putIfAbsent(c.categoryFor(arabic: arabic), () => [])
            .add(
              SukoonCommandResult(
                command: c,
                score: 0,
                titleRanges: const <SukoonTextRange>[],
              ),
            );
      }
      grouped.forEach((String title, List<SukoonCommandResult> results) {
        sections.add(_PaletteSection(title, results));
      });
      return sections;
    }
    final List<SukoonCommandResult> results = SukoonFuzzy.searchCommands(
      widget.commands,
      _query,
      arabic: arabic,
    );
    // Group by category, groups ordered by their best score.
    final Map<String, List<SukoonCommandResult>> grouped =
        <String, List<SukoonCommandResult>>{};
    for (final SukoonCommandResult r in results) {
      grouped
          .putIfAbsent(r.command.categoryFor(arabic: arabic), () => [])
          .add(r);
    }
    return <_PaletteSection>[
      for (final MapEntry<String, List<SukoonCommandResult>> e
          in grouped.entries)
        _PaletteSection(e.key, e.value),
    ];
  }

  List<SukoonCommandResult> _flat(List<_PaletteSection> sections) =>
      <SukoonCommandResult>[
        for (final _PaletteSection s in sections) ...s.results,
      ];

  void _move(int delta, int count) {
    if (count == 0) {
      return;
    }
    setState(() => _selected = (_selected + delta) % count);
    if (_selected < 0) {
      setState(() => _selected += count);
    }
    // Keep the highlighted row roughly in view.
    if (_scroll.hasClients) {
      final double target = (_selected * 58.0).clamp(
        0.0,
        _scroll.position.maxScrollExtent,
      );
      final bool reduced = MediaQuery.disableAnimationsOf(context);
      if (reduced) {
        _scroll.jumpTo(target);
      } else {
        _scroll.animateTo(
          target,
          duration: SukoonMotion.quick,
          curve: SukoonMotion.travelCurve,
        );
      }
    }
  }

  void _pick(SukoonCommand command) {
    if (!command.enabled) {
      return;
    }
    _recents.record(command.id);
    widget.onSelected?.call(command);
    widget.onClose?.call(command);
    command.action?.call();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final List<SukoonCommandResult> flat = _flat(_sections());
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _move(1, flat.length);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        _move(-1, flat.length);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.numpadEnter:
        if (flat.isNotEmpty && _selected < flat.length) {
          _pick(flat[_selected].command);
        }
        return KeyEventResult.handled;
      case LogicalKeyboardKey.escape:
        widget.onClose?.call(null);
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic = _arabic;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    final List<_PaletteSection> sections = _sections();
    final List<SukoonCommandResult> flat = _flat(sections);
    if (_selected >= flat.length) {
      _selected = flat.isEmpty ? 0 : flat.length - 1;
    }
    int flatIndex = -1;

    final Widget panel = Container(
      constraints: BoxConstraints(maxHeight: widget.maxHeight),
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLowest.withValues(alpha: 0.88),
        shape: SukoonPetalBorder(
          radius: SukoonRadius.xl,
          seedRadius: SukoonRadius.sm,
          side: BorderSide(color: scheme.outlineVariant),
        ),
        shadows: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.18),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Search field.
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 18, 6),
            child: Row(
              children: <Widget>[
                Icon(Icons.search_rounded, color: scheme.primary, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    autofocus: widget.autofocus,
                    textInputAction: TextInputAction.search,
                    style: TextStyle(fontSize: 17, color: scheme.onSurface),
                    decoration: InputDecoration(
                      hintText: arabic ? widget.hintAr : widget.hintEn,
                      hintStyle: TextStyle(
                        fontSize: 16,
                        color: scheme.onSurfaceVariant,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    onChanged: (String v) => setState(() {
                      _query = v;
                      _selected = 0;
                    }),
                    onSubmitted: (_) {
                      if (flat.isNotEmpty) {
                        _pick(flat[_selected].command);
                      }
                    },
                  ),
                ),
                const SukoonSeedDot(size: 7),
              ],
            ),
          ),
          Container(height: 1, color: scheme.outlineVariant),
          Flexible(
            child: flat.isEmpty
                ? _EmptyState(query: _query, arabic: arabic)
                : ListView(
                    controller: _scroll,
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: <Widget>[
                      for (final _PaletteSection section
                          in sections) ...<Widget>[
                        _SectionHeader(
                          title: section.title,
                          icon: section.isRecents
                              ? Icons.history_rounded
                              : null,
                          onClear: section.isRecents
                              ? () => setState(_recents.clear)
                              : null,
                          arabic: arabic,
                        ),
                        for (final SukoonCommandResult result
                            in section.results)
                          Builder(
                            builder: (BuildContext context) {
                              flatIndex++;
                              final int index = flatIndex;
                              return _CommandRow(
                                result: result,
                                arabic: arabic,
                                selected: index == _selected,
                                showShortcut: widget.showShortcutChips,
                                onTap: () => _pick(result.command),
                                onHover: () =>
                                    setState(() => _selected = index),
                              );
                            },
                          ),
                      ],
                    ],
                  ),
          ),
          // Footer hints.
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 6, 18, 12),
            child: Wrap(
              spacing: 14,
              runSpacing: 6,
              children: <Widget>[
                _KbdHint(
                  keys: const <String>['↑', '↓'],
                  label: arabic ? 'تنقّل' : 'navigate',
                ),
                _KbdHint(
                  keys: const <String>['↵'],
                  label: arabic ? 'تنفيذ' : 'run',
                ),
                _KbdHint(
                  keys: const <String>['esc'],
                  label: arabic ? 'إغلاق' : 'close',
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final Widget glass = ClipRRect(
      borderRadius: SukoonRadius.petalLarge.resolve(Directionality.of(context)),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: panel,
      ),
    );

    return Focus(
      canRequestFocus: false,
      onKeyEvent: _onKey,
      child: Semantics(
        label: arabic ? 'لوحة الأوامر' : 'Command palette',
        child: reduced ? glass : SukoonBloomIn(child: glass),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.arabic,
    this.icon,
    this.onClear,
  });

  final String title;
  final bool arabic;
  final IconData? icon;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 10, 18, 4),
      child: Row(
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 15, color: scheme.onSurfaceVariant),
            const SizedBox(width: 6),
          ],
          Text(
            title,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          if (onClear != null)
            GestureDetector(
              onTap: onClear,
              child: Semantics(
                button: true,
                label: arabic ? 'مسح الأخيرة' : 'Clear recents',
                child: Text(
                  arabic ? 'مسح' : 'Clear',
                  style: TextStyle(fontSize: 12.5, color: scheme.primary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CommandRow extends StatelessWidget {
  const _CommandRow({
    required this.result,
    required this.arabic,
    required this.selected,
    required this.showShortcut,
    required this.onTap,
    required this.onHover,
  });

  final SukoonCommandResult result;
  final bool arabic;
  final bool selected;
  final bool showShortcut;
  final VoidCallback onTap;
  final VoidCallback onHover;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final SukoonCommand command = result.command;
    final String title = command.titleFor(arabic: arabic);
    final String? subtitle = command.subtitleFor(arabic: arabic);
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      enabled: command.enabled,
      selected: selected,
      label: subtitle == null ? title : '$title، $subtitle',
      child: MouseRegion(
        onEnter: (_) => onHover(),
        child: GestureDetector(
          onTap: command.enabled ? onTap : null,
          child: AnimatedContainer(
            duration: reduced ? Duration.zero : SukoonMotion.quick,
            curve: SukoonMotion.travelCurve,
            margin: const EdgeInsetsDirectional.fromSTEB(10, 1, 10, 1),
            padding: const EdgeInsetsDirectional.fromSTEB(12, 9, 12, 9),
            decoration: ShapeDecoration(
              color: selected
                  ? scheme.primaryContainer.withValues(alpha: 0.75)
                  : Colors.transparent,
              shape: const SukoonPetalBorder(radius: SukoonRadius.md),
            ),
            child: Opacity(
              opacity: command.enabled ? 1 : 0.45,
              child: Row(
                children: <Widget>[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: ShapeDecoration(
                      color: selected
                          ? scheme.surfaceContainerLowest
                          : scheme.surfaceContainer,
                      shape: const SukoonPetalBorder(radius: SukoonRadius.sm),
                    ),
                    child: Icon(command.icon, size: 20, color: scheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SukoonHighlightedText(
                          text: title,
                          ranges: result.titleRanges,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (selected) const SukoonSeedDot(size: 6),
                  if (showShortcut && command.shortcut != null) ...<Widget>[
                    const SizedBox(width: 10),
                    SukoonKbdChip(label: command.shortcut!),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.query, required this.arabic});

  final String query;
  final bool arabic;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.search_off_rounded,
            size: 36,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            arabic ? 'لا نتائج عن «$query»' : 'No results for "$query"',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            arabic
                ? 'جرّب كلمة أقصر أو مرادفًا آخر'
                : 'Try a shorter word or a synonym',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// شريحة مفتاح لوحة مفاتيح صغيرة مثل ⌘K.
/// A small keyboard-key chip, e.g. `⌘K`. Reusable in menus and help.
class SukoonKbdChip extends StatelessWidget {
  const SukoonKbdChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _KbdHint extends StatelessWidget {
  const _KbdHint({required this.keys, required this.label});

  final List<String> keys;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final String k in keys) ...<Widget>[
          SukoonKbdChip(label: k),
          const SizedBox(width: 4),
        ],
        Text(
          label,
          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// يعرض لوحة الأوامر كورقة زجاجية سفلية؛ يعيد الأمر المختار أو null.
/// Presents the palette as a glass bottom sheet and resolves with the
/// picked command (null if dismissed). One-liner drop-in:
///
/// ```dart
/// await showSukoonCommandPalette(context, commands: myCommands);
/// ```
Future<SukoonCommand?> showSukoonCommandPalette(
  BuildContext context, {
  required List<SukoonCommand> commands,
  ValueChanged<SukoonCommand>? onSelected,
  SukoonCommandRecents? recents,
}) {
  return showModalBottomSheet<SukoonCommand>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final double keyboard = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + keyboard),
        child: SukoonCommandPalette(
          commands: commands,
          onSelected: onSelected,
          recents: recents,
          onClose: (SukoonCommand? picked) =>
              Navigator.of(sheetContext).pop(picked),
        ),
      );
    },
  );
}

/// زر بحث حبّة يفتح لوحة الأوامر — ضعه في أعلى أي شاشة.
/// A pill search trigger that opens the palette; drop it at the top of
/// any screen.
class SukoonCommandPaletteTrigger extends StatelessWidget {
  const SukoonCommandPaletteTrigger({
    super.key,
    required this.commands,
    this.onSelected,
    this.recents,
    this.labelAr = 'ابحث أو نفّذ أمرًا…',
    this.labelEn = 'Search or run a command…',
  });

  final List<SukoonCommand> commands;
  final ValueChanged<SukoonCommand>? onSelected;
  final SukoonCommandRecents? recents;
  final String labelAr;
  final String labelEn;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic =
        Localizations.localeOf(context).languageCode == 'ar' ||
        Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      button: true,
      label: arabic ? labelAr : labelEn,
      child: GestureDetector(
        onTap: () => showSukoonCommandPalette(
          context,
          commands: commands,
          onSelected: onSelected,
          recents: recents,
        ),
        child: Container(
          height: 50,
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 12, 0),
          decoration: ShapeDecoration(
            color: scheme.surfaceContainerLowest,
            shape: SukoonPetalBorder(
              radius: SukoonRadius.lg,
              side: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.search_rounded, size: 21, color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  arabic ? labelAr : labelEn,
                  style: TextStyle(
                    fontSize: 15,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SukoonKbdChip(label: '⌘K'),
            ],
          ),
        ),
      ),
    );
  }
}

/// يربط ⌘K / Ctrl+K بفتح لوحة الأوامر حول أي شجرة ويدجت.
/// Binds ⌘K and Ctrl+K to open the palette around any subtree —
/// the web/desktop one-liner:
///
/// ```dart
/// SukoonCommandPaletteShortcut(commands: cmds, child: appShell)
/// ```
class SukoonCommandPaletteShortcut extends StatelessWidget {
  const SukoonCommandPaletteShortcut({
    super.key,
    required this.commands,
    required this.child,
    this.onSelected,
    this.recents,
  });

  final List<SukoonCommand> commands;
  final Widget child;
  final ValueChanged<SukoonCommand>? onSelected;
  final SukoonCommandRecents? recents;

  @override
  Widget build(BuildContext context) {
    void open() => showSukoonCommandPalette(
      context,
      commands: commands,
      onSelected: onSelected,
      recents: recents,
    );
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): open,
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): open,
      },
      child: Focus(autofocus: true, child: child),
    );
  }
}

// ---------------------------------------------------------------------------
// Global search
// ---------------------------------------------------------------------------

/// فئة نتيجة البحث الشامل.
/// Category of a global-search result.
enum SukoonSearchKind {
  /// شاشة أو صفحة.
  screen('شاشات', 'Screens', Icons.phone_iphone_rounded),

  /// مكوّن واجهة.
  component('مكوّنات', 'Components', Icons.widgets_rounded),

  /// إجراء قابل للتنفيذ.
  action('إجراءات', 'Actions', Icons.bolt_rounded),

  /// شخص.
  person('أشخاص', 'People', Icons.person_rounded);

  const SukoonSearchKind(this.labelAr, this.labelEn, this.icon);

  final String labelAr;
  final String labelEn;
  final IconData icon;

  String labelFor({required bool arabic}) => arabic ? labelAr : labelEn;
}

/// عنصر قابل للبحث الشامل.
/// One searchable item for [SukoonGlobalSearch].
class SukoonSearchItem {
  const SukoonSearchItem({
    required this.id,
    required this.titleAr,
    required this.kind,
    this.titleEn,
    this.subtitleAr,
    this.subtitleEn,
    this.icon,
    this.keywords = const <String>[],
    this.onTap,
  });

  final String id;
  final String titleAr;
  final String? titleEn;
  final SukoonSearchKind kind;
  final String? subtitleAr;
  final String? subtitleEn;

  /// Leading icon; defaults to the kind's icon.
  final IconData? icon;
  final List<String> keywords;
  final VoidCallback? onTap;

  String titleFor({required bool arabic}) =>
      arabic ? titleAr : (titleEn ?? titleAr);

  String? subtitleFor({required bool arabic}) =>
      arabic ? subtitleAr : (subtitleEn ?? subtitleAr);

  /// Adapts this item to a palette command (same fuzzy engine).
  SukoonCommand toCommand() => SukoonCommand(
    id: id,
    titleAr: titleAr,
    titleEn: titleEn,
    subtitleAr: subtitleAr,
    subtitleEn: subtitleEn,
    icon: icon ?? kind.icon,
    categoryAr: kind.labelAr,
    categoryEn: kind.labelEn,
    keywords: keywords,
    action: onTap,
  );
}

/// مجموعة نتائج بحث من فئة واحدة.
/// A category group of global-search results.
class SukoonSearchGroup {
  const SukoonSearchGroup({required this.kind, required this.results});

  final SukoonSearchKind kind;

  /// (item, title highlight ranges) pairs, best first.
  final List<(SukoonSearchItem, List<SukoonTextRange>)> results;
}

/// يبحث في عناصر البحث الشامل ويجمّعها حسب الفئة.
/// Searches [items] and groups matches by kind, groups ordered by
/// their best score. Pure Dart — reuse it behind any search UI.
List<SukoonSearchGroup> searchSukoonItems(
  List<SukoonSearchItem> items,
  String query, {
  bool arabic = true,
}) {
  final List<SukoonCommand> commands = <SukoonCommand>[
    for (final SukoonSearchItem item in items) item.toCommand(),
  ];
  final Map<String, SukoonSearchItem> byId = <String, SukoonSearchItem>{
    for (final SukoonSearchItem item in items) item.id: item,
  };
  final List<SukoonCommandResult> results = SukoonFuzzy.searchCommands(
    commands,
    query,
    arabic: arabic,
  );
  final Map<SukoonSearchKind, List<(SukoonSearchItem, List<SukoonTextRange>)>>
  grouped =
      <SukoonSearchKind, List<(SukoonSearchItem, List<SukoonTextRange>)>>{};
  for (final SukoonCommandResult r in results) {
    final SukoonSearchItem item = byId[r.command.id]!;
    grouped.putIfAbsent(item.kind, () => []).add((item, r.titleRanges));
  }
  return <SukoonSearchGroup>[
    for (final MapEntry<
          SukoonSearchKind,
          List<(SukoonSearchItem, List<SukoonTextRange>)>
        >
        e
        in grouped.entries)
      SukoonSearchGroup(kind: e.key, results: e.value),
  ];
}

/// بحث شامل مصنّف: شاشات، مكوّنات، إجراءات، أشخاص — مع إبراز التطابق.
/// Categorized global search with its own field: screens, components,
/// actions and people, matches highlighted, empty query shows all.
class SukoonGlobalSearch extends StatefulWidget {
  const SukoonGlobalSearch({
    super.key,
    required this.items,
    this.onSelected,
    this.hintAr = 'ابحث في كل شيء…',
    this.hintEn = 'Search everything…',
    this.autofocus = false,
  });

  final List<SukoonSearchItem> items;

  /// Called with the tapped item (its own `onTap` also runs).
  final ValueChanged<SukoonSearchItem>? onSelected;
  final String hintAr;
  final String hintEn;
  final bool autofocus;

  @override
  State<SukoonGlobalSearch> createState() => _SukoonGlobalSearchState();
}

class _SukoonGlobalSearchState extends State<SukoonGlobalSearch> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic =
        Localizations.localeOf(context).languageCode == 'ar' ||
        Directionality.of(context) == TextDirection.rtl;
    final List<SukoonSearchGroup> groups = searchSukoonItems(
      widget.items,
      _query,
      arabic: arabic,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          height: 52,
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 8, 0),
          decoration: ShapeDecoration(
            color: scheme.surfaceContainerLowest,
            shape: SukoonPetalBorder(
              radius: SukoonRadius.lg,
              side: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.search_rounded, size: 22, color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _controller,
                  autofocus: widget.autofocus,
                  textInputAction: TextInputAction.search,
                  style: TextStyle(fontSize: 16, color: scheme.onSurface),
                  decoration: InputDecoration(
                    hintText: arabic ? widget.hintAr : widget.hintEn,
                    hintStyle: TextStyle(
                      fontSize: 15.5,
                      color: scheme.onSurfaceVariant,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  onChanged: (String v) => setState(() => _query = v),
                ),
              ),
              if (_query.isNotEmpty)
                GestureDetector(
                  onTap: () => setState(() {
                    _controller.clear();
                    _query = '';
                  }),
                  child: Semantics(
                    button: true,
                    label: arabic ? 'مسح البحث' : 'Clear search',
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        Icons.close_rounded,
                        size: 19,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: groups.isEmpty
              ? _EmptyState(query: _query, arabic: arabic)
              : ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: <Widget>[
                    for (final SukoonSearchGroup group in groups) ...<Widget>[
                      _SectionHeader(
                        title: group.kind.labelFor(arabic: arabic),
                        icon: group.kind.icon,
                        arabic: arabic,
                      ),
                      for (final (
                            SukoonSearchItem item,
                            List<SukoonTextRange> ranges,
                          )
                          in group.results)
                        _SearchRow(
                          item: item,
                          ranges: ranges,
                          arabic: arabic,
                          onTap: () {
                            widget.onSelected?.call(item);
                            item.onTap?.call();
                          },
                        ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.item,
    required this.ranges,
    required this.arabic,
    required this.onTap,
  });

  final SukoonSearchItem item;
  final List<SukoonTextRange> ranges;
  final bool arabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String title = item.titleFor(arabic: arabic);
    final String? subtitle = item.subtitleFor(arabic: arabic);
    return Semantics(
      button: true,
      label: subtitle == null ? title : '$title، $subtitle',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsetsDirectional.fromSTEB(4, 2, 4, 2),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
          decoration: ShapeDecoration(
            color: scheme.surfaceContainerLowest,
            shape: SukoonPetalBorder(
              radius: SukoonRadius.md,
              side: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: ShapeDecoration(
                  color: scheme.primaryContainer,
                  shape: const SukoonPetalBorder(radius: SukoonRadius.sm),
                ),
                child: Icon(
                  item.icon ?? item.kind.icon,
                  size: 20,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SukoonHighlightedText(
                      text: title,
                      ranges: ranges,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                arabic
                    ? Icons.arrow_back_ios_new_rounded
                    : Icons.arrow_forward_ios_rounded,
                size: 15,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shortcuts help
// ---------------------------------------------------------------------------

/// سطر واحد في ورقة اختصارات لوحة المفاتيح.
/// One row in the shortcuts help sheet.
class SukoonShortcutEntry {
  const SukoonShortcutEntry({
    required this.keys,
    required this.labelAr,
    this.labelEn,
    this.categoryAr = 'عام',
    this.categoryEn,
  });

  /// Key labels rendered as chips, e.g. `['⌘', 'K']`.
  final List<String> keys;
  final String labelAr;
  final String? labelEn;
  final String categoryAr;
  final String? categoryEn;

  String labelFor({required bool arabic}) =>
      arabic ? labelAr : (labelEn ?? labelAr);

  String categoryFor({required bool arabic}) =>
      arabic ? categoryAr : (categoryEn ?? categoryAr);
}

/// ورقة مساعدة الاختصارات — مجمّعة حسب الفئة مع شرائح مفاتيح.
/// Shortcuts help sheet, grouped by category with key chips. Feed it
/// [entries] directly, or derive them from commands with
/// [SukoonShortcutsHelp.fromCommands].
class SukoonShortcutsHelp extends StatelessWidget {
  const SukoonShortcutsHelp({super.key, required this.entries});

  /// Builds entries from commands that declare a shortcut, plus the
  /// palette's own navigation keys.
  factory SukoonShortcutsHelp.fromCommands(List<SukoonCommand> commands) {
    return SukoonShortcutsHelp(
      entries: <SukoonShortcutEntry>[
        const SukoonShortcutEntry(
          keys: <String>['⌘', 'K'],
          labelAr: 'فتح لوحة الأوامر',
          labelEn: 'Open command palette',
          categoryAr: 'لوحة الأوامر',
          categoryEn: 'Command palette',
        ),
        const SukoonShortcutEntry(
          keys: <String>['↑', '↓'],
          labelAr: 'التنقّل بين النتائج',
          labelEn: 'Move between results',
          categoryAr: 'لوحة الأوامر',
          categoryEn: 'Command palette',
        ),
        const SukoonShortcutEntry(
          keys: <String>['↵'],
          labelAr: 'تنفيذ الأمر المحدد',
          labelEn: 'Run selected command',
          categoryAr: 'لوحة الأوامر',
          categoryEn: 'Command palette',
        ),
        const SukoonShortcutEntry(
          keys: <String>['esc'],
          labelAr: 'إغلاق اللوحة',
          labelEn: 'Close palette',
          categoryAr: 'لوحة الأوامر',
          categoryEn: 'Command palette',
        ),
        for (final SukoonCommand c in commands)
          if (c.shortcut != null)
            SukoonShortcutEntry(
              keys: <String>[c.shortcut!],
              labelAr: c.titleAr,
              labelEn: c.titleEn,
              categoryAr: c.categoryAr,
              categoryEn: c.categoryEn,
            ),
      ],
    );
  }

  final List<SukoonShortcutEntry> entries;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic =
        Localizations.localeOf(context).languageCode == 'ar' ||
        Directionality.of(context) == TextDirection.rtl;
    final Map<String, List<SukoonShortcutEntry>> grouped =
        <String, List<SukoonShortcutEntry>>{};
    for (final SukoonShortcutEntry e in entries) {
      grouped.putIfAbsent(e.categoryFor(arabic: arabic), () => []).add(e);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.keyboard_rounded, size: 22, color: scheme.primary),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                arabic ? 'اختصارات لوحة المفاتيح' : 'Keyboard shortcuts',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const SukoonSeedDot(size: 7),
          ],
        ),
        const SizedBox(height: 8),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: <Widget>[
              for (final MapEntry<String, List<SukoonShortcutEntry>> group
                  in grouped.entries) ...<Widget>[
                _SectionHeader(title: group.key, arabic: arabic),
                for (final SukoonShortcutEntry entry in group.value)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(18, 7, 18, 7),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            entry.labelFor(arabic: arabic),
                            style: TextStyle(
                              fontSize: 14.5,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        for (final String k in entry.keys) ...<Widget>[
                          SukoonKbdChip(label: k),
                          const SizedBox(width: 4),
                        ],
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// يعرض ورقة الاختصارات كورقة سفلية.
/// Presents the shortcuts help as a bottom sheet. Pass [entries], or
/// [commands] to derive them (palette keys included automatically).
Future<void> showSukoonShortcutsHelp(
  BuildContext context, {
  List<SukoonShortcutEntry>? entries,
  List<SukoonCommand>? commands,
}) {
  assert(
    entries != null || commands != null,
    'مرّر entries أو commands — pass entries or commands',
  );
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final ColorScheme scheme = Theme.of(sheetContext).colorScheme;
      return Container(
        margin: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 18),
        decoration: ShapeDecoration(
          color: scheme.surfaceContainerLowest,
          shape: SukoonPetalBorder(
            radius: SukoonRadius.xl,
            side: BorderSide(color: scheme.outlineVariant),
          ),
        ),
        child: entries != null
            ? SukoonShortcutsHelp(entries: entries)
            : SukoonShortcutsHelp.fromCommands(commands!),
      );
    },
  );
}
