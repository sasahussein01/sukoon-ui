// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v25 (part B) — music & live depth III.
///
/// * **Translation alignment editor** — [SukoonLyricsAlignmentEditor]:
///   bilingual lines with a per-line time offset (nudge ±100 ms),
///   split / merge, per-line confidence, honest coverage, and JSON +
///   LRC-like export/import that round-trips. Glass editor widget
///   included: [SukoonLyricsAlignmentEditorView].
/// * **Remote duet** — [SukoonRemoteDuetSession]: two singers over a
///   simulated-latency link. Clock offset is estimated from ping
///   samples (outlier-trimmed median), partner taps are corrected for
///   latency before the v24 [SukoonDuetScorer] judges them, and the
///   session walks invite → waiting → countdown → singing → results.
///   Transport is an interface/callback only — nothing here opens a
///   socket; [SukoonSimulatedDuetTransport] is a deterministic fake.
/// * **Weekly taste profile** — [SukoonWeeklyTasteProfile]: plays,
///   skips and likes aggregated by weekday / hour / genre / mood with
///   half-life decay, an Arabic weekly summary card, and a smart
///   queue ordering for a given context. JSON in/out.
/// * **Live activities v25** — [SukoonMapEtaLive] (ETA with a
///   confidence interval that widens with traffic variance),
///   [SukoonHeartRateLive] (v24 zones, resting/current, trend
///   sparkline data, alert threshold) and [SukoonCookingVoiceLive]
///   (hands-free step-by-step cooking with Arabic voice-command
///   intent parsing). Each ships a black-island pill + card.
///
/// Honesty: no audio, no network, no maps, no health kit, no speech
/// recognition. Feed positions/samples/transcripts from your host;
/// sample data is simulated. Calm frosted glass, black island, petal
/// corners, one gold seed, Arabic RTL first, **no glow anywhere**.
library;

import 'dart:convert' show jsonDecode, jsonEncode;
import 'dart:math' show max, min, pow;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';

import '../v23/sukoon_music_v23.dart';
import '../v24/sukoon_live_bundle_v24.dart';
import '../v24/sukoon_music_v24.dart';

/// Version stamp for v25 music/live artifacts.
const String sukoonMusicLiveVersion = '25.0.0';

// ---------------------------------------------------------------------------
// Shared calm-glass chrome (file-local, mirrors the v20–v24 palette)
// ---------------------------------------------------------------------------

const Color _gold = Color(0xFFC9A86A);
const Color _deep = Color(0xFF3E5C48);
const Color _sage = Color(0xFF9DB8A4);
const Color _clay = Color(0xFF8C4A3C);
const Color _island = Color(0xFF0B0F0C);
const Color _ivory = Color(0xFFF4F1E6);
const Color _inkDark = Color(0xFF15231A);
const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

TextStyle _style(double size, FontWeight w, Color c, {double height = 1.4}) =>
    TextStyle(
      fontFamilyFallback: _fontFallback,
      fontSize: size,
      fontWeight: w,
      color: c,
      height: height,
    );

Widget _txt(
  String text,
  double size,
  FontWeight w,
  Color c, {
  TextAlign? align,
  double height = 1.4,
  int? maxLines,
}) => Text(
  text,
  textAlign: align,
  maxLines: maxLines,
  overflow: maxLines == null ? null : TextOverflow.ellipsis,
  style: _style(size, w, c, height: height),
);

/// Petal corner: three generous corners, one quiet small corner.
BorderRadius _petal(double r) => BorderRadius.only(
  topRight: Radius.circular(r),
  topLeft: Radius.circular(r),
  bottomLeft: Radius.circular(r),
  bottomRight: Radius.circular(r * 0.32),
);

class _Glass extends StatelessWidget {
  const _Glass({required this.child, this.dark = true});

  final Widget child;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ClipRRect(
        borderRadius: _petal(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
            decoration: BoxDecoration(
              color: dark
                  ? const Color(0xFF1C241C).withValues(alpha: 0.82)
                  : const Color(0xFFFBF9F1).withValues(alpha: 0.85),
              borderRadius: _petal(30),
              border: Border.all(color: ink.withValues(alpha: 0.10)),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The Sukoon seed mark: one gold petal over a quiet dot, flat only.
class _SeedMark extends StatelessWidget {
  const _SeedMark({this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: const CustomPaint(painter: _SeedPainter()),
  );
}

class _SeedPainter extends CustomPainter {
  const _SeedPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path petal = Path()
      ..moveTo(w * 0.18, h * 0.86)
      ..quadraticBezierTo(w * 0.10, h * 0.30, w * 0.62, h * 0.10)
      ..quadraticBezierTo(w * 0.94, h * 0.02, w * 0.90, h * 0.38)
      ..quadraticBezierTo(w * 0.84, h * 0.82, w * 0.42, h * 0.90)
      ..quadraticBezierTo(w * 0.26, h * 0.94, w * 0.18, h * 0.86)
      ..close();
    canvas.drawPath(petal, Paint()..color = _gold);
    canvas.drawCircle(
      Offset(w * 0.20, h * 0.88),
      w * 0.09,
      Paint()..color = _gold.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(_SeedPainter oldDelegate) => false;
}

/// Black island pill with the gold seed: every v25 header rests here.
class _Island extends StatelessWidget {
  const _Island(this.label, {this.dimSeed = false});

  final String label;
  final bool dimSeed;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: _island,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: _ivory.withValues(alpha: 0.10)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Opacity(opacity: dimSeed ? 0.4 : 1, child: const _SeedMark(size: 17)),
        const SizedBox(width: 9),
        Flexible(
          child: _txt(
            label,
            13.5,
            FontWeight.w700,
            _ivory,
            height: 1.1,
            maxLines: 1,
          ),
        ),
      ],
    ),
  );
}

/// Small flat chip; [filled] paints it gold with dark ink.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    this.icon,
    this.filled = false,
    this.dark = true,
    this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool filled;
  final bool dark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    final Color fg = filled ? _inkDark : ink.withValues(alpha: 0.80);
    final Widget body = Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: filled ? _gold : ink.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: filled ? _gold : ink.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 5),
          ],
          _txt(label, 12, FontWeight.w700, fg, height: 1.1),
        ],
      ),
    );
    return onTap == null ? body : GestureDetector(onTap: onTap, child: body);
  }
}

/// Flat hairline progress: gold fill on a quiet track, never glowing.
class _Hairline extends StatelessWidget {
  const _Hairline({required this.progress, this.dark = true, this.color});

  final double progress;
  final bool dark;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 3,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: ColoredBox(color: ink.withValues(alpha: 0.12)),
            ),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: progress.clamp(0.0, 1.0),
              child: ColoredBox(color: color ?? _gold),
            ),
          ],
        ),
      ),
    );
  }
}

/// Black island shell shared by every expanded live card in this file.
class _IslandShell extends StatelessWidget {
  const _IslandShell({required this.child, this.semanticLabelAr});

  final Widget child;
  final String? semanticLabelAr;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Semantics(
      label: semanticLabelAr,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
        decoration: BoxDecoration(
          color: _island,
          borderRadius: _petal(32),
          border: Border.all(color: _ivory.withValues(alpha: 0.08)),
        ),
        child: child,
      ),
    ),
  );
}

/// Compact black pill: the island at rest, one line of truth.
class _PillShell extends StatelessWidget {
  const _PillShell({required this.child, this.onTap, this.semanticLabelAr});

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabelAr;

  @override
  Widget build(BuildContext context) {
    final Widget body = Directionality(
      textDirection: TextDirection.rtl,
      child: Semantics(
        label: semanticLabelAr,
        button: onTap != null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: _island,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: _ivory.withValues(alpha: 0.08)),
          ),
          child: child,
        ),
      ),
    );
    return onTap == null ? body : GestureDetector(onTap: onTap, child: body);
  }
}

Widget _livePill({
  required IconData icon,
  required String labelAr,
  String? trailing,
  Color trailingColor = _gold,
  VoidCallback? onTap,
}) => _PillShell(
  onTap: onTap,
  semanticLabelAr: labelAr,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      const _SeedMark(size: 15),
      const SizedBox(width: 8),
      Icon(icon, size: 17, color: _sage),
      const SizedBox(width: 7),
      Flexible(
        child: _txt(
          labelAr,
          13.5,
          FontWeight.w700,
          _ivory,
          height: 1.15,
          maxLines: 1,
        ),
      ),
      if (trailing != null) ...<Widget>[
        const SizedBox(width: 9),
        Container(
          width: 5,
          height: 5,
          decoration: const BoxDecoration(color: _gold, shape: BoxShape.circle),
        ),
        const SizedBox(width: 9),
        _txt(trailing, 13, FontWeight.w800, trailingColor, height: 1.1),
      ],
    ],
  ),
);

Widget _liveHeader({
  required IconData icon,
  required String labelAr,
  required String trailingAr,
  Color trailingColor = _gold,
}) => Row(
  children: <Widget>[
    const _SeedMark(size: 16),
    const SizedBox(width: 8),
    Icon(icon, size: 16, color: _sage),
    const SizedBox(width: 6),
    Expanded(
      child: _txt(
        labelAr,
        13,
        FontWeight.w600,
        _ivory.withValues(alpha: 0.78),
        height: 1.2,
        maxLines: 1,
      ),
    ),
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: trailingColor.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(99),
      ),
      child: _txt(trailingAr, 12, FontWeight.w700, trailingColor, height: 1.15),
    ),
  ],
);

Widget _statColumn(String labelAr, String value, {Color? valueColor}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  mainAxisSize: MainAxisSize.min,
  children: <Widget>[
    _txt(value, 16.5, FontWeight.w800, valueColor ?? _ivory, height: 1.15),
    const SizedBox(height: 1),
    _txt(
      labelAr,
      11.5,
      FontWeight.w600,
      _ivory.withValues(alpha: 0.60),
      height: 1.2,
    ),
  ],
);

String _fmtClock(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// «07:24» under an hour, «1:05:20» beyond; overdue gets a «+».
String _fmtDuration(Duration d) {
  final Duration a = d.isNegative ? -d : d;
  final String mm = (a.inMinutes % 60).toString().padLeft(2, '0');
  final String ss = (a.inSeconds % 60).toString().padLeft(2, '0');
  final String core = a.inHours > 0 ? '${a.inHours}:$mm:$ss' : '$mm:$ss';
  return d.isNegative ? '+$core' : core;
}

/// «+200 مللي» / «−100 مللي» / «على الموعد» for an offset chip.
String _offsetLabelAr(int offsetMs) {
  if (offsetMs == 0) return 'على الموعد';
  final String sign = offsetMs > 0 ? '+' : '−';
  return '$sign${offsetMs.abs()} مللي';
}

double _median(List<double> values) {
  if (values.isEmpty) return 0;
  final List<double> sorted = List<double>.of(values)..sort();
  final int mid = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[mid]
      : (sorted[mid - 1] + sorted[mid]) / 2;
}

// ---------------------------------------------------------------------------
// 1. Translation alignment editor — model
// ---------------------------------------------------------------------------

/// One bilingual lyric line being aligned: the sung [original], its
/// [translation] (null while untranslated), where the line sits in the
/// song ([baseTime]), how far the editor has nudged it ([offsetMs],
/// ±100 ms steps), and how much we trust the pairing ([confidence]
/// 0–1 — from an aligner, a fan translator, or your own judgement).
@immutable
class SukoonAlignedLyricLine {
  const SukoonAlignedLyricLine({
    required this.original,
    required this.baseTime,
    this.translation,
    this.offsetMs = 0,
    this.confidence = 1,
    this.endTime,
  }) : assert(confidence >= 0 && confidence <= 1, 'confidence is 0–1');

  final String original;
  final String? translation;

  /// Where the line starts before the editor's nudge.
  final Duration baseTime;

  /// Editor nudge in milliseconds: positive = show it later.
  final int offsetMs;

  /// 0–1 trust in this line's translation + timing.
  final double confidence;

  final Duration? endTime;

  bool get isTranslated =>
      translation != null && translation!.trim().isNotEmpty;

  /// Where the line actually shows: base + nudge, never before zero.
  Duration get effectiveTime {
    final int ms = baseTime.inMilliseconds + offsetMs;
    return Duration(milliseconds: ms < 0 ? 0 : ms);
  }

  /// Untranslated, or trusted too little to ship without a look.
  bool get needsReview => !isTranslated || confidence < 0.6;

  String get offsetLabelAr => _offsetLabelAr(offsetMs);
  int get confidencePercent => (confidence * 100).round();

  /// «ثقة عالية / متوسطة / محتاجة مراجعة».
  String get confidenceLabelAr {
    if (!isTranslated) return 'بدون ترجمة';
    if (confidence >= 0.85) return 'ثقة عالية';
    if (confidence >= 0.6) return 'ثقة متوسطة';
    return 'محتاجة مراجعة';
  }

  SukoonAlignedLyricLine copyWith({
    String? original,
    String? translation,
    bool clearTranslation = false,
    Duration? baseTime,
    int? offsetMs,
    double? confidence,
    Duration? endTime,
  }) => SukoonAlignedLyricLine(
    original: original ?? this.original,
    translation: clearTranslation ? null : (translation ?? this.translation),
    baseTime: baseTime ?? this.baseTime,
    offsetMs: offsetMs ?? this.offsetMs,
    confidence: (confidence ?? this.confidence).clamp(0.0, 1.0),
    endTime: endTime ?? this.endTime,
  );

  /// Back to a plain v23 line at the nudged time, for playback views.
  SukoonLyricLine toLyricLine() => SukoonLyricLine(
    time: effectiveTime,
    text: original,
    translation: isTranslated ? translation : null,
    endTime: endTime,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'original': original,
    if (translation != null) 'translation': translation,
    'baseMs': baseTime.inMilliseconds,
    'offsetMs': offsetMs,
    'confidence': confidence,
    if (endTime != null) 'endMs': endTime!.inMilliseconds,
  };

  factory SukoonAlignedLyricLine.fromJson(
    Map<String, Object?> json,
  ) => SukoonAlignedLyricLine(
    original: json['original'] as String? ?? '',
    translation: json['translation'] as String?,
    baseTime: Duration(milliseconds: (json['baseMs'] as num?)?.toInt() ?? 0),
    offsetMs: (json['offsetMs'] as num?)?.toInt() ?? 0,
    confidence: ((json['confidence'] as num?)?.toDouble() ?? 1).clamp(0.0, 1.0),
    endTime: json['endMs'] == null
        ? null
        : Duration(milliseconds: (json['endMs'] as num).toInt()),
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonAlignedLyricLine &&
      other.original == original &&
      other.translation == translation &&
      other.baseTime == baseTime &&
      other.offsetMs == offsetMs &&
      other.confidence == confidence &&
      other.endTime == endTime;

  @override
  int get hashCode => Object.hash(
    original,
    translation,
    baseTime,
    offsetMs,
    confidence,
    endTime,
  );
}

/// Mutable alignment session over bilingual lines: nudge a line
/// ±100 ms at a time, split a line that carries two phrases, merge
/// two lines that belong together, fix a translation, and watch
/// coverage / mean confidence move honestly. Export as JSON (lossless)
/// or LRC-like text (timestamps carry the nudged time; a
/// `# sukoon:` comment line before each entry preserves offset and
/// confidence so our own import round-trips, while plain LRC players
/// still read the timestamps and text).
class SukoonLyricsAlignmentEditor {
  SukoonLyricsAlignmentEditor({
    required List<SukoonAlignedLyricLine> lines,
    this.titleAr = 'محاذاة الترجمة',
    this.languageCode = 'ar',
    this.languageLabelAr = 'العربية',
    this.maxOffsetMs = 5000,
  }) : _lines = List<SukoonAlignedLyricLine>.of(lines);

  /// Song / session title shown on the island.
  final String titleAr;

  /// Translation language (BCP-47-ish) and its Arabic display name.
  final String languageCode;
  final String languageLabelAr;

  /// A nudge can never push a line further than this from its base.
  final int maxOffsetMs;

  final List<SukoonAlignedLyricLine> _lines;

  /// One nudge step: 100 ms, the smallest move ears reliably hear.
  static const int nudgeStepMs = 100;

  List<SukoonAlignedLyricLine> get lines =>
      List<SukoonAlignedLyricLine>.unmodifiable(_lines);
  int get lineCount => _lines.length;
  bool get isEmpty => _lines.isEmpty;

  SukoonAlignedLyricLine lineAt(int index) => _lines[index];

  int get translatedCount =>
      _lines.where((SukoonAlignedLyricLine l) => l.isTranslated).length;

  /// 0–1 share of lines carrying a translation.
  double get coverage => _lines.isEmpty ? 0 : translatedCount / _lines.length;
  int get coveragePercent => (coverage * 100).round();
  String get coverageLabelAr =>
      'مترجم $translatedCount من ${_lines.length} أسطر • $coveragePercent٪';

  /// Mean confidence across translated lines (0 when none).
  double get meanConfidence {
    final List<SukoonAlignedLyricLine> done = _lines
        .where((SukoonAlignedLyricLine l) => l.isTranslated)
        .toList();
    if (done.isEmpty) return 0;
    return done.fold<double>(
          0,
          (double s, SukoonAlignedLyricLine l) => s + l.confidence,
        ) /
        done.length;
  }

  int get reviewCount =>
      _lines.where((SukoonAlignedLyricLine l) => l.needsReview).length;

  /// «جاهزة للنشر» only when every line is translated and trusted.
  String get readinessLabelAr {
    if (_lines.isEmpty) return 'لسه ما فيش أسطر';
    if (reviewCount == 0) return 'جاهزة للنشر';
    return '$reviewCount ${reviewCount == 1 ? 'سطر محتاج' : 'أسطر محتاجة'} مراجعة';
  }

  bool _valid(int index) => index >= 0 && index < _lines.length;

  int _clampOffset(int ms) => ms.clamp(-maxOffsetMs, maxOffsetMs);

  /// Nudges line [index] by [steps] × 100 ms (negative = earlier).
  /// Returns the new offset, or null for a bad index.
  int? nudge(int index, {int steps = 1}) =>
      nudgeBy(index, Duration(milliseconds: nudgeStepMs * steps));

  /// Nudges line [index] by an arbitrary [delta], clamped to
  /// ±[maxOffsetMs]. Returns the new offset, or null for a bad index.
  int? nudgeBy(int index, Duration delta) {
    if (!_valid(index)) return null;
    final int next = _clampOffset(
      _lines[index].offsetMs + delta.inMilliseconds,
    );
    _lines[index] = _lines[index].copyWith(offsetMs: next);
    return next;
  }

  /// Sets line [index]'s offset directly (clamped). Null if bad index.
  int? setOffsetMs(int index, int offsetMs) {
    if (!_valid(index)) return null;
    final int next = _clampOffset(offsetMs);
    _lines[index] = _lines[index].copyWith(offsetMs: next);
    return next;
  }

  /// Back to the base timing for one line.
  void resetOffset(int index) {
    if (_valid(index)) {
      _lines[index] = _lines[index].copyWith(offsetMs: 0);
    }
  }

  /// Shifts every line by the same [delta] — the whole track was
  /// recorded a beat late. Each line still clamps individually.
  void shiftAll(Duration delta) {
    for (int i = 0; i < _lines.length; i++) {
      nudgeBy(i, delta);
    }
  }

  /// Replaces (or clears, with null/empty) a line's translation.
  /// A fresh human translation defaults to full confidence.
  bool setTranslation(int index, String? text, {double? confidence}) {
    if (!_valid(index)) return false;
    final String? clean = (text == null || text.trim().isEmpty)
        ? null
        : text.trim();
    _lines[index] = clean == null
        ? _lines[index].copyWith(clearTranslation: true, confidence: 0)
        : _lines[index].copyWith(
            translation: clean,
            confidence: confidence ?? 1,
          );
    return true;
  }

  bool setConfidence(int index, double confidence) {
    if (!_valid(index)) return false;
    _lines[index] = _lines[index].copyWith(confidence: confidence);
    return true;
  }

  static List<String> _words(String text) =>
      text.split(RegExp(r'\s+')).where((String w) => w.isNotEmpty).toList();

  /// Splits line [index] into two at word [atWord] of the original
  /// (default: halfway). The translation splits at the same fraction
  /// of its words. The second half starts halfway to the next line
  /// (or 2 s later for the last line) and both halves lose a little
  /// confidence — a split is a guess until a human checks it.
  /// Returns false when the line has fewer than two words.
  bool splitLine(int index, {int? atWord}) {
    if (!_valid(index)) return false;
    final SukoonAlignedLyricLine line = _lines[index];
    final List<String> words = _words(line.original);
    if (words.length < 2) return false;
    final int cut = (atWord ?? (words.length / 2).ceil()).clamp(
      1,
      words.length - 1,
    );
    final List<String> tWords = line.isTranslated
        ? _words(line.translation!)
        : const <String>[];
    final int tCut = tWords.length < 2
        ? tWords.length
        : (tWords.length * cut / words.length).round().clamp(
            1,
            tWords.length - 1,
          );
    final Duration gap = index + 1 < _lines.length
        ? _lines[index + 1].baseTime - line.baseTime
        : const Duration(seconds: 4);
    final Duration secondBase =
        line.baseTime +
        Duration(
          milliseconds: max(
            200,
            (gap.inMilliseconds * cut / words.length).round(),
          ),
        );
    final double conf = (line.confidence - 0.05).clamp(0.0, 1.0);
    final SukoonAlignedLyricLine first = line.copyWith(
      original: words.sublist(0, cut).join(' '),
      translation: tWords.isEmpty ? null : tWords.sublist(0, tCut).join(' '),
      clearTranslation: tWords.isEmpty,
      confidence: conf,
      endTime: secondBase,
    );
    final SukoonAlignedLyricLine second = SukoonAlignedLyricLine(
      original: words.sublist(cut).join(' '),
      translation: tCut >= tWords.length
          ? null
          : tWords.sublist(tCut).join(' '),
      baseTime: secondBase,
      offsetMs: line.offsetMs,
      confidence: conf,
      endTime: line.endTime,
    );
    _lines.replaceRange(index, index + 1, <SukoonAlignedLyricLine>[
      first,
      second,
    ]);
    return true;
  }

  /// Merges line [index] with the next one: texts join with a space,
  /// the first line's timing/offset win, confidence takes the lower
  /// of the two (the merged line is only as trusted as its weakest
  /// half). Returns false at the last line / bad index.
  bool mergeWithNext(int index) {
    if (!_valid(index) || index + 1 >= _lines.length) return false;
    final SukoonAlignedLyricLine a = _lines[index];
    final SukoonAlignedLyricLine b = _lines[index + 1];
    final String? translation = <String?>[a.translation, b.translation]
        .whereType<String>()
        .map((String t) => t.trim())
        .where((String t) => t.isNotEmpty)
        .join(' ');
    _lines.replaceRange(index, index + 2, <SukoonAlignedLyricLine>[
      SukoonAlignedLyricLine(
        original: '${a.original.trim()} ${b.original.trim()}'.trim(),
        translation: translation == null || translation.isEmpty
            ? null
            : translation,
        baseTime: a.baseTime,
        offsetMs: a.offsetMs,
        confidence: min(a.confidence, b.confidence),
        endTime: b.endTime,
      ),
    ]);
    return true;
  }

  /// Lines as plain v23 lyric lines at their nudged times.
  List<SukoonLyricLine> toLyricLines() =>
      _lines.map((SukoonAlignedLyricLine l) => l.toLyricLine()).toList();

  /// The translation track alone, in v24 shape.
  SukoonLyricTranslation toTranslation({String? translatorNote}) =>
      SukoonLyricTranslation(
        languageCode: languageCode,
        languageLabelAr: languageLabelAr,
        translatorNote: translatorNote,
        lines: <int, String>{
          for (int i = 0; i < _lines.length; i++)
            if (_lines[i].isTranslated) i: _lines[i].translation!,
        },
      );

  /// Lifts v23 lines (+ an optional v24 translation track) into an
  /// editor. Inline `translation` fields win over the track.
  factory SukoonLyricsAlignmentEditor.fromLines(
    List<SukoonLyricLine> source, {
    SukoonLyricTranslation? translation,
    String titleAr = 'محاذاة الترجمة',
    double defaultConfidence = 0.9,
  }) => SukoonLyricsAlignmentEditor(
    titleAr: titleAr,
    languageCode: translation?.languageCode ?? 'ar',
    languageLabelAr: translation?.languageLabelAr ?? 'العربية',
    lines: <SukoonAlignedLyricLine>[
      for (int i = 0; i < source.length; i++)
        SukoonAlignedLyricLine(
          original: source[i].text,
          translation: source[i].hasTranslation
              ? source[i].translation
              : translation?.textFor(i),
          baseTime: source[i].time,
          confidence:
              (source[i].hasTranslation || (translation?.hasLine(i) ?? false))
              ? defaultConfidence
              : 0,
          endTime: source[i].endTime,
        ),
    ],
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonMusicLiveVersion,
    'titleAr': titleAr,
    'languageCode': languageCode,
    'languageLabelAr': languageLabelAr,
    'maxOffsetMs': maxOffsetMs,
    'lines': _lines.map((SukoonAlignedLyricLine l) => l.toJson()).toList(),
  };

  factory SukoonLyricsAlignmentEditor.fromJson(Map<String, Object?> json) {
    final List<SukoonAlignedLyricLine> parsed =
        ((json['lines'] as List<Object?>?) ?? const <Object?>[])
            .whereType<Map<Object?, Object?>>()
            .map(
              (Map<Object?, Object?> e) =>
                  SukoonAlignedLyricLine.fromJson(e.cast<String, Object?>()),
            )
            .toList();
    return SukoonLyricsAlignmentEditor(
      lines: parsed,
      titleAr: json['titleAr'] as String? ?? 'محاذاة الترجمة',
      languageCode: json['languageCode'] as String? ?? 'ar',
      languageLabelAr: json['languageLabelAr'] as String? ?? 'العربية',
      maxOffsetMs: (json['maxOffsetMs'] as num?)?.toInt() ?? 5000,
    );
  }

  String encode() => jsonEncode(toJson());

  static SukoonLyricsAlignmentEditor decode(String encoded) =>
      SukoonLyricsAlignmentEditor.fromJson(
        (jsonDecode(encoded) as Map<Object?, Object?>).cast<String, Object?>(),
      );

  static String _lrcStamp(Duration t) {
    final int ms = max(0, t.inMilliseconds);
    final int minutes = ms ~/ 60000;
    final int seconds = (ms % 60000) ~/ 1000;
    final int centis = (ms % 1000) ~/ 10;
    return '[${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}.'
        '${centis.toString().padLeft(2, '0')}]';
  }

  /// LRC-like export. Timestamps carry the *effective* (nudged) time
  /// so any LRC player shows lines where the editor put them; the
  /// translation rides on a second line with the same stamp, prefixed
  /// «ترجمة:». A `# sukoon:` comment before each entry preserves the
  /// offset + confidence for [importLrc]; other players ignore it.
  String exportLrc({bool includeTranslation = true}) {
    final StringBuffer out = StringBuffer()
      ..writeln('[ti:$titleAr]')
      ..writeln('[la:$languageCode]')
      ..writeln(
        '# sukoon-ui v25 alignment export — simulated sample data '
        'unless replaced by the host',
      );
    for (final SukoonAlignedLyricLine line in _lines) {
      out.writeln(
        '# sukoon: offset=${line.offsetMs} '
        'conf=${line.confidence.toStringAsFixed(3)}',
      );
      out.writeln('${_lrcStamp(line.effectiveTime)}${line.original}');
      if (includeTranslation && line.isTranslated) {
        out.writeln(
          '${_lrcStamp(line.effectiveTime)}ترجمة: ${line.translation}',
        );
      }
    }
    return out.toString();
  }

  /// Parses [exportLrc] output (or plain LRC: `[mm:ss.xx]text` lines,
  /// `[ti:]` / `[la:]` tags, «ترجمة:»-prefixed lines attach to the
  /// previous entry). Base time is recovered as stamp − offset.
  static SukoonLyricsAlignmentEditor importLrc(
    String text, {
    String languageLabelAr = 'العربية',
  }) {
    final RegExp stampRe = RegExp(r'^\[(\d+):(\d{1,2})(?:\.(\d{1,3}))?\](.*)$');
    final RegExp metaRe = RegExp(
      r'^#\s*sukoon:\s*offset=(-?\d+)\s+conf=([0-9.]+)',
    );
    String title = 'محاذاة الترجمة';
    String language = 'ar';
    final List<SukoonAlignedLyricLine> parsed = <SukoonAlignedLyricLine>[];
    int pendingOffset = 0;
    double pendingConf = 0.9;
    bool hasPending = false;
    for (final String raw in text.split('\n')) {
      final String line = raw.trim();
      if (line.isEmpty) continue;
      final RegExpMatch? meta = metaRe.firstMatch(line);
      if (meta != null) {
        pendingOffset = int.parse(meta.group(1)!);
        pendingConf = double.parse(meta.group(2)!).clamp(0.0, 1.0);
        hasPending = true;
        continue;
      }
      if (line.startsWith('#')) continue;
      if (line.startsWith('[ti:')) {
        title = line.substring(4, line.length - 1);
        continue;
      }
      if (line.startsWith('[la:')) {
        language = line.substring(4, line.length - 1);
        continue;
      }
      final RegExpMatch? m = stampRe.firstMatch(line);
      if (m == null) continue;
      final int minutes = int.parse(m.group(1)!);
      final int seconds = int.parse(m.group(2)!);
      final String frac = (m.group(3) ?? '0').padRight(3, '0');
      final int stampMs = minutes * 60000 + seconds * 1000 + int.parse(frac);
      final String body = m.group(4)!.trim();
      if (body.startsWith('ترجمة:') && parsed.isNotEmpty) {
        final SukoonAlignedLyricLine last = parsed.removeLast();
        parsed.add(
          last.copyWith(
            translation: body.substring('ترجمة:'.length).trim(),
            confidence: last.confidence,
          ),
        );
        continue;
      }
      final int offset = hasPending ? pendingOffset : 0;
      parsed.add(
        SukoonAlignedLyricLine(
          original: body,
          baseTime: Duration(milliseconds: max(0, stampMs - offset)),
          offsetMs: offset,
          confidence: hasPending ? pendingConf : 0,
        ),
      );
      hasPending = false;
      pendingOffset = 0;
      pendingConf = 0.9;
    }
    // A line that ended up translated but carried no confidence
    // metadata (plain LRC) is trusted at the default, not zero.
    for (int i = 0; i < parsed.length; i++) {
      if (parsed[i].isTranslated && parsed[i].confidence == 0) {
        parsed[i] = parsed[i].copyWith(confidence: 0.9);
      }
    }
    return SukoonLyricsAlignmentEditor(
      lines: parsed,
      titleAr: title,
      languageCode: language,
      languageLabelAr: languageLabelAr,
    );
  }

  /// SIMULATED sample: v23 sample lyrics, English translations, one
  /// line nudged late, one shaky, one still untranslated.
  static SukoonLyricsAlignmentEditor get sample {
    final SukoonLyricsAlignmentEditor editor =
        SukoonLyricsAlignmentEditor.fromLines(
          SukoonLyricLine.samples,
          titleAr: 'على مهلٍ يمشي الليل',
          defaultConfidence: 0.92,
        );
    // Re-label: the sample translations are English.
    final SukoonLyricsAlignmentEditor relabelled = SukoonLyricsAlignmentEditor(
      lines: editor.lines,
      titleAr: editor.titleAr,
      languageCode: 'en',
      languageLabelAr: 'الإنجليزية',
    );
    relabelled.nudge(1, steps: 2);
    relabelled.nudge(3, steps: -1);
    relabelled.setConfidence(4, 0.45);
    relabelled.setTranslation(5, null);
    return relabelled;
  }
}

/// Frosted-glass alignment editor: black island header with coverage,
/// a coverage hairline, then one row per line — original, translation
/// (or «بدون ترجمة»), offset chip, confidence, and −100 / +100 nudge
/// chips plus split/merge. Mutates [editor] in place and reports
/// every change through [onChanged] so the host can persist/export.
class SukoonLyricsAlignmentEditorView extends StatefulWidget {
  const SukoonLyricsAlignmentEditorView({
    super.key,
    required this.editor,
    this.onChanged,
    this.dark = true,
  });

  final SukoonLyricsAlignmentEditor editor;
  final ValueChanged<SukoonLyricsAlignmentEditor>? onChanged;
  final bool dark;

  @override
  State<SukoonLyricsAlignmentEditorView> createState() =>
      _SukoonLyricsAlignmentEditorViewState();
}

class _SukoonLyricsAlignmentEditorViewState
    extends State<SukoonLyricsAlignmentEditorView> {
  int _selected = 0;

  void _mutate(void Function() change) {
    setState(change);
    widget.onChanged?.call(widget.editor);
  }

  @override
  Widget build(BuildContext context) {
    final SukoonLyricsAlignmentEditor editor = widget.editor;
    final Color ink = widget.dark ? _ivory : _inkDark;
    return _Glass(
      dark: widget.dark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: _Island(editor.titleAr)),
              const SizedBox(width: 8),
              _Chip(
                label: editor.readinessLabelAr,
                icon: editor.reviewCount == 0
                    ? Icons.check_circle_rounded
                    : Icons.rate_review_rounded,
                filled: editor.reviewCount == 0,
                dark: widget.dark,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _txt(
                editor.coverageLabelAr,
                12.5,
                FontWeight.w700,
                ink.withValues(alpha: 0.85),
              ),
              const Spacer(),
              _txt(
                'متوسط الثقة ${(editor.meanConfidence * 100).round()}٪',
                12,
                FontWeight.w600,
                ink.withValues(alpha: 0.60),
              ),
            ],
          ),
          const SizedBox(height: 7),
          _Hairline(progress: editor.coverage, dark: widget.dark),
          const SizedBox(height: 6),
          for (int i = 0; i < editor.lineCount; i++)
            _lineRow(context, editor, i, ink),
        ],
      ),
    );
  }

  Widget _lineRow(
    BuildContext context,
    SukoonLyricsAlignmentEditor editor,
    int i,
    Color ink,
  ) {
    final SukoonAlignedLyricLine line = editor.lineAt(i);
    final bool selected = i == _selected;
    final Color confColor = !line.isTranslated
        ? _clay
        : line.confidence >= 0.85
        ? _sage
        : line.confidence >= 0.6
        ? _gold
        : _clay;
    return GestureDetector(
      onTap: () => setState(() => _selected = i),
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: BoxDecoration(
          color: ink.withValues(alpha: selected ? 0.10 : 0.05),
          borderRadius: _petal(20),
          border: Border.all(
            color: selected
                ? _gold.withValues(alpha: 0.55)
                : ink.withValues(alpha: 0.08),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                _Chip(
                  label: _fmtDuration(line.effectiveTime),
                  icon: Icons.schedule_rounded,
                  dark: widget.dark,
                ),
                const SizedBox(width: 7),
                _Chip(
                  label: line.offsetLabelAr,
                  filled: line.offsetMs != 0,
                  dark: widget.dark,
                ),
                const Spacer(),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: confColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                _txt(
                  line.isTranslated
                      ? '${line.confidenceLabelAr} ${line.confidencePercent}٪'
                      : line.confidenceLabelAr,
                  11.5,
                  FontWeight.w700,
                  confColor,
                ),
              ],
            ),
            const SizedBox(height: 7),
            _txt(line.original, 15.5, FontWeight.w700, ink, height: 1.35),
            const SizedBox(height: 2),
            _txt(
              line.isTranslated ? line.translation! : 'بدون ترجمة لسه',
              13,
              FontWeight.w500,
              line.isTranslated
                  ? ink.withValues(alpha: 0.68)
                  : _clay.withValues(alpha: 0.9),
              height: 1.35,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: <Widget>[
                _Chip(
                  label: '−100 مللي',
                  icon: Icons.fast_rewind_rounded,
                  dark: widget.dark,
                  onTap: () => _mutate(() => editor.nudge(i, steps: -1)),
                ),
                _Chip(
                  label: '+100 مللي',
                  icon: Icons.fast_forward_rounded,
                  dark: widget.dark,
                  onTap: () => _mutate(() => editor.nudge(i)),
                ),
                _Chip(
                  label: 'تقسيم',
                  icon: Icons.call_split_rounded,
                  dark: widget.dark,
                  onTap: () => _mutate(() => editor.splitLine(i)),
                ),
                _Chip(
                  label: 'دمج مع اللي بعده',
                  icon: Icons.merge_rounded,
                  dark: widget.dark,
                  onTap: () => _mutate(() => editor.mergeWithNext(i)),
                ),
                if (line.offsetMs != 0)
                  _Chip(
                    label: 'رجوع للأصل',
                    icon: Icons.restart_alt_rounded,
                    dark: widget.dark,
                    onTap: () => _mutate(() => editor.resetOffset(i)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Remote duet — clock sync, transport interface, session
// ---------------------------------------------------------------------------

/// One ping round-trip between the two singers' clocks.
/// [sentAtMs]/[receivedAtMs] are local-clock milliseconds;
/// [remoteStampMs] is the partner clock's reading stamped on the
/// reply. The classic NTP estimate: offset = remote − midpoint.
@immutable
class SukoonPingSample {
  const SukoonPingSample({
    required this.sentAtMs,
    required this.receivedAtMs,
    required this.remoteStampMs,
  });

  final int sentAtMs;
  final int receivedAtMs;
  final int remoteStampMs;

  int get rttMs => max(0, receivedAtMs - sentAtMs);
  int get oneWayMs => rttMs ~/ 2;

  /// Remote clock minus local clock, estimated at the midpoint.
  double get offsetEstimateMs => remoteStampMs - (sentAtMs + receivedAtMs) / 2;

  Map<String, Object?> toJson() => <String, Object?>{
    'sentAtMs': sentAtMs,
    'receivedAtMs': receivedAtMs,
    'remoteStampMs': remoteStampMs,
  };

  factory SukoonPingSample.fromJson(Map<String, Object?> json) =>
      SukoonPingSample(
        sentAtMs: (json['sentAtMs'] as num?)?.toInt() ?? 0,
        receivedAtMs: (json['receivedAtMs'] as num?)?.toInt() ?? 0,
        remoteStampMs: (json['remoteStampMs'] as num?)?.toInt() ?? 0,
      );
}

/// The distilled clock estimate a session actually uses.
@immutable
class SukoonClockEstimate {
  const SukoonClockEstimate({
    required this.offsetMs,
    required this.rttMs,
    required this.jitterMs,
    required this.sampleCount,
    required this.usedCount,
  });

  /// Remote − local clock offset (median of the kept samples).
  final double offsetMs;

  /// Median round-trip time of the kept samples.
  final double rttMs;

  /// Mean absolute deviation of the offset estimates: how much the
  /// link wobbles. Low jitter = trustworthy correction.
  final double jitterMs;

  final int sampleCount;
  final int usedCount;

  double get oneWayMs => rttMs / 2;

  /// Enough samples and a steady enough link to correct taps fairly.
  bool get isUsable => usedCount >= 3 && jitterMs <= 60;

  /// «ممتاز / كويس / مهتز / لسه بنقيس».
  String get qualityLabelAr {
    if (usedCount < 3) return 'لسه بنقيس الاتصال';
    if (jitterMs <= 15 && rttMs <= 160) return 'اتصال ممتاز';
    if (jitterMs <= 40) return 'اتصال كويس';
    if (jitterMs <= 60) return 'اتصال مهتز شوية';
    return 'اتصال مهتز — التصحيح تقريبي';
  }

  String get latencyLabelAr =>
      'زمن وصول ${oneWayMs.round()} مللي • فرق ساعة ${offsetMs.round()} مللي';

  static const SukoonClockEstimate none = SukoonClockEstimate(
    offsetMs: 0,
    rttMs: 0,
    jitterMs: 0,
    sampleCount: 0,
    usedCount: 0,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'offsetMs': offsetMs,
    'rttMs': rttMs,
    'jitterMs': jitterMs,
    'sampleCount': sampleCount,
    'usedCount': usedCount,
  };
}

/// Estimates clock offset from ping samples: samples whose RTT is a
/// wild outlier (> 2× median RTT + 50 ms — a retransmit, a hiccup)
/// are dropped, then offset/RTT are medians, never means, so one bad
/// packet cannot drag the correction. Pure and unit-testable.
class SukoonClockSync {
  SukoonClockSync([List<SukoonPingSample> samples = const <SukoonPingSample>[]])
    : _samples = List<SukoonPingSample>.of(samples);

  final List<SukoonPingSample> _samples;

  List<SukoonPingSample> get samples =>
      List<SukoonPingSample>.unmodifiable(_samples);
  int get sampleCount => _samples.length;

  void addSample(SukoonPingSample sample) => _samples.add(sample);
  void clear() => _samples.clear();

  SukoonClockEstimate get estimate => estimateOf(_samples);

  static SukoonClockEstimate estimateOf(List<SukoonPingSample> samples) {
    if (samples.isEmpty) return SukoonClockEstimate.none;
    final double medianRtt = _median(
      samples.map((SukoonPingSample s) => s.rttMs.toDouble()).toList(),
    );
    final double ceiling = medianRtt * 2 + 50;
    final List<SukoonPingSample> kept = samples
        .where((SukoonPingSample s) => s.rttMs <= ceiling)
        .toList();
    final List<SukoonPingSample> used = kept.isEmpty ? samples : kept;
    final List<double> offsets = used
        .map((SukoonPingSample s) => s.offsetEstimateMs)
        .toList();
    final double offset = _median(offsets);
    // Mean absolute deviation (not MAD): a link that is exact half
    // the time and 60ms off the other half is still jittery.
    final double jitter =
        offsets.fold<double>(
          0,
          (double sum, double o) => sum + (o - offset).abs(),
        ) /
        offsets.length;
    return SukoonClockEstimate(
      offsetMs: offset,
      rttMs: _median(
        used.map((SukoonPingSample s) => s.rttMs.toDouble()).toList(),
      ),
      jitterMs: jitter,
      sampleCount: samples.length,
      usedCount: used.length,
    );
  }

  /// Remote-clock stamp → the same instant on the local clock.
  int toLocalMs(int remoteStampMs) =>
      (remoteStampMs - estimate.offsetMs).round();

  /// Local-clock instant → remote clock reading.
  int toRemoteMs(int localMs) => (localMs + estimate.offsetMs).round();
}

/// What travels over the (host-owned) wire between the two singers.
enum SukoonRemoteDuetMessageKind {
  invite('دعوة'),
  joined('انضم'),
  ready('جاهز'),
  startAt('ابدأ عند'),
  ping('نبضة قياس'),
  pong('رد القياس'),
  tap('نقرة'),
  finish('خلصنا'),
  cancel('إلغاء');

  const SukoonRemoteDuetMessageKind(this.labelAr);

  final String labelAr;
}

/// One wire message. The library defines the shape and JSON; moving
/// bytes is the host's job (WebSocket, WebRTC data channel, …).
@immutable
class SukoonRemoteDuetMessage {
  const SukoonRemoteDuetMessage({
    required this.kind,
    required this.sessionId,
    this.lineIndex,
    this.stampMs,
    this.payload = const <String, Object?>{},
  });

  final SukoonRemoteDuetMessageKind kind;
  final String sessionId;
  final int? lineIndex;

  /// Sender-clock stamp for ping/pong/tap/startAt messages.
  final int? stampMs;
  final Map<String, Object?> payload;

  Map<String, Object?> toJson() => <String, Object?>{
    'kind': kind.name,
    'sessionId': sessionId,
    if (lineIndex != null) 'lineIndex': lineIndex,
    if (stampMs != null) 'stampMs': stampMs,
    if (payload.isNotEmpty) 'payload': payload,
  };

  factory SukoonRemoteDuetMessage.fromJson(Map<String, Object?> json) =>
      SukoonRemoteDuetMessage(
        kind: SukoonRemoteDuetMessageKind.values.firstWhere(
          (SukoonRemoteDuetMessageKind k) => k.name == json['kind'],
          orElse: () => SukoonRemoteDuetMessageKind.ping,
        ),
        sessionId: json['sessionId'] as String? ?? '',
        lineIndex: (json['lineIndex'] as num?)?.toInt(),
        stampMs: (json['stampMs'] as num?)?.toInt(),
        payload:
            (json['payload'] as Map<Object?, Object?>?)
                ?.cast<String, Object?>() ??
            const <String, Object?>{},
      );

  String encode() => jsonEncode(toJson());

  static SukoonRemoteDuetMessage decode(String encoded) =>
      SukoonRemoteDuetMessage.fromJson(
        (jsonDecode(encoded) as Map<Object?, Object?>).cast<String, Object?>(),
      );
}

/// Transport is an interface only: implement [send] over whatever
/// channel your app already has, and feed inbound messages back into
/// the session. The library never opens a socket itself.
abstract interface class SukoonRemoteDuetTransport {
  void send(SukoonRemoteDuetMessage message);
}

/// Callback transport for hosts that already have a send function.
class SukoonCallbackDuetTransport implements SukoonRemoteDuetTransport {
  const SukoonCallbackDuetTransport(this.onSend);

  final void Function(SukoonRemoteDuetMessage message) onSend;

  @override
  void send(SukoonRemoteDuetMessage message) => onSend(message);
}

/// Deterministic fake transport for demos/tests: records everything
/// sent and fabricates ping replies for a link with a fixed one-way
/// latency and clock offset. **Simulated** — no network anywhere.
class SukoonSimulatedDuetTransport implements SukoonRemoteDuetTransport {
  SukoonSimulatedDuetTransport({
    this.oneWayLatencyMs = 90,
    this.clockOffsetMs = 240,
  });

  final int oneWayLatencyMs;

  /// Partner clock minus local clock, as the fake link presents it.
  final int clockOffsetMs;

  final List<SukoonRemoteDuetMessage> sent = <SukoonRemoteDuetMessage>[];

  @override
  void send(SukoonRemoteDuetMessage message) => sent.add(message);

  /// The ping sample this fake link would produce for a ping sent at
  /// local [sentAtMs], optionally with deterministic [jitterMs] added
  /// to the return leg (so tests can wobble the link on purpose).
  SukoonPingSample pingReply(int sentAtMs, {int jitterMs = 0}) {
    final int remoteStamp = sentAtMs + oneWayLatencyMs + clockOffsetMs;
    final int received = sentAtMs + oneWayLatencyMs * 2 + jitterMs;
    return SukoonPingSample(
      sentAtMs: sentAtMs,
      receivedAtMs: received,
      remoteStampMs: remoteStamp,
    );
  }
}

/// Session lifecycle, in the order two singers actually walk it.
enum SukoonRemoteDuetState {
  invite('الدعوة', 'ابعت الدعوة لشريكك وابدأوا القياس'),
  waiting('مستنيين الشريك', 'مستني شريكك ينضم ويجهز'),
  countdown('استعدوا', 'العد التنازلي شغال — خليك جاهز'),
  singing('بنغني دلوقتي', 'دورك ودوره بيتبدلوا على السطور'),
  results('النتيجة', 'خلصت الأغنية — دي النتيجة بعد تصحيح التأخير'),
  cancelled('اتلغت الجلسة', 'الجلسة وقفت قبل ما تكمل');

  const SukoonRemoteDuetState(this.labelAr, this.descriptionAr);

  final String labelAr;
  final String descriptionAr;

  bool get isLive =>
      this == SukoonRemoteDuetState.countdown ||
      this == SukoonRemoteDuetState.singing;
}

/// One singer's turn in the schedule: which line, who, when.
@immutable
class SukoonDuetTurn {
  const SukoonDuetTurn({
    required this.lineIndex,
    required this.singer,
    required this.start,
    required this.end,
    required this.text,
  });

  final int lineIndex;
  final SukoonDuetSinger singer;
  final Duration start;
  final Duration end;
  final String text;

  Duration get length => end - start;
  bool contains(Duration position) => position >= start && position < end;

  String labelAr(String youName, String partnerName) => switch (singer) {
    SukoonDuetSinger.you => 'دور $youName',
    SukoonDuetSinger.partner => 'دور $partnerName',
    SukoonDuetSinger.together => 'معًا',
  };
}

/// A judged tap after latency correction, with the raw numbers kept
/// so the UI can explain itself («وصلت متأخرة ١٨٠ مللي، صححناها»).
@immutable
class SukoonRemoteTapOutcome {
  const SukoonRemoteTapOutcome({
    required this.singer,
    required this.rawOffset,
    required this.adjustedOffset,
    required this.correctionMs,
    required this.result,
  });

  final SukoonDuetSinger singer;

  /// Tap − line start before any correction.
  final Duration rawOffset;

  /// Tap − line start after clock/latency correction; this is what
  /// the scorer judged.
  final Duration adjustedOffset;

  /// Milliseconds the correction removed (positive = tap was really
  /// earlier than it looked).
  final int correctionMs;

  /// Null when the line was already judged (double-tap).
  final SukoonDuetTapResult? result;

  bool get wasCorrected => correctionMs != 0;

  String get explanationAr {
    final SukoonDuetTapResult? r = result;
    if (r == null) return 'السطر ده اتحسب قبل كده';
    if (!wasCorrected) return r.feedbackAr;
    return '${r.feedbackAr} • صححنا تأخير $correctionMs مللي';
  }
}

/// A remote duet session: two singers, one song, an honest clock.
///
/// Flow: [invite] → partner [partnerJoined] → [tickCountdown] down
/// to zero → singing → [finish] → results. Feed ping samples into
/// [clockSync] (from your transport's pong replies, or the simulated
/// transport in demos); partner taps are corrected by the estimated
/// offset/latency before the v24 scorer judges them, so a singer on
/// a slow link is scored on when they sang, not when the packet
/// landed. Your own taps need no correction — you hear your own
/// playback locally — but [fairnessWindowMs] says how much extra
/// slack a wobbly link earns everyone.
class SukoonRemoteDuetSession {
  SukoonRemoteDuetSession({
    required this.sessionId,
    required List<SukoonDuetLine> lines,
    this.youName = 'أنت',
    this.partnerName = 'شريكك',
    this.transport,
    SukoonDuetScorer? scorer,
    this.countdownSeconds = 3,
  }) : lines = List<SukoonDuetLine>.unmodifiable(lines),
       scorer = scorer ?? SukoonDuetScorer();

  final String sessionId;
  final List<SukoonDuetLine> lines;
  final String youName;
  final String partnerName;
  final SukoonRemoteDuetTransport? transport;
  final SukoonDuetScorer scorer;
  final int countdownSeconds;

  final SukoonClockSync clockSync = SukoonClockSync();

  SukoonRemoteDuetState _state = SukoonRemoteDuetState.invite;
  int _countdownLeft = 0;
  bool _partnerReady = false;

  SukoonRemoteDuetState get state => _state;
  int get countdownLeft => _countdownLeft;
  bool get partnerReady => _partnerReady;

  SukoonClockEstimate get clock => clockSync.estimate;

  /// Extra judging slack (ms) a jittery link earns: half the jitter,
  /// capped, so correction uncertainty never becomes a miss.
  int get fairnessWindowMs =>
      clock.isUsable ? min(120, (clock.jitterMs / 2).round()) : 0;

  String get statusAr => switch (_state) {
    SukoonRemoteDuetState.invite => 'ابعت الدعوة لـ$partnerName',
    SukoonRemoteDuetState.waiting =>
      _partnerReady
          ? '$partnerName جاهز — هنبدأ العد'
          : 'مستني $partnerName ينضم…',
    SukoonRemoteDuetState.countdown => 'استعد… $_countdownLeft',
    SukoonRemoteDuetState.singing => 'بنغني مع $partnerName دلوقتي',
    SukoonRemoteDuetState.results => 'خلصنا — شوف النتيجة',
    SukoonRemoteDuetState.cancelled => 'الجلسة اتلغت',
  };

  String get latencyLabelAr => clock.sampleCount == 0
      ? 'لسه ما قسناش الاتصال'
      : '${clock.qualityLabelAr} • ${clock.latencyLabelAr}';

  void _send(SukoonRemoteDuetMessageKind kind, {int? lineIndex, int? stampMs}) {
    transport?.send(
      SukoonRemoteDuetMessage(
        kind: kind,
        sessionId: sessionId,
        lineIndex: lineIndex,
        stampMs: stampMs,
      ),
    );
  }

  /// Sends the invite and moves to waiting. No-op past invite.
  bool invite() {
    if (_state != SukoonRemoteDuetState.invite) return false;
    _state = SukoonRemoteDuetState.waiting;
    _send(SukoonRemoteDuetMessageKind.invite);
    return true;
  }

  /// Partner accepted and is measuring the link with us.
  bool partnerJoined() {
    if (_state != SukoonRemoteDuetState.waiting) return false;
    _partnerReady = true;
    return true;
  }

  /// Both sides ready + clock measured: start the countdown.
  /// Refuses to start on an unmeasured clock unless [force].
  bool beginCountdown({bool force = false}) {
    if (_state != SukoonRemoteDuetState.waiting || !_partnerReady) {
      return false;
    }
    if (!force && !clock.isUsable) return false;
    _state = SukoonRemoteDuetState.countdown;
    _countdownLeft = countdownSeconds;
    _send(SukoonRemoteDuetMessageKind.ready);
    return true;
  }

  /// One countdown second. At zero the singing starts; returns the
  /// seconds left (0 once singing).
  int tickCountdown() {
    if (_state != SukoonRemoteDuetState.countdown) return _countdownLeft;
    _countdownLeft = max(0, _countdownLeft - 1);
    if (_countdownLeft == 0) _state = SukoonRemoteDuetState.singing;
    return _countdownLeft;
  }

  void cancel() {
    if (_state == SukoonRemoteDuetState.results) return;
    _state = SukoonRemoteDuetState.cancelled;
    _send(SukoonRemoteDuetMessageKind.cancel);
  }

  /// Ends the song: unjudged lines expire as misses, state → results.
  SukoonDuetScore finish() {
    if (_state == SukoonRemoteDuetState.singing ||
        _state == SukoonRemoteDuetState.countdown) {
      scorer.expireLines(
        lines,
        lines.isEmpty
            ? Duration.zero
            : lines.last.time + const Duration(seconds: 30),
      );
      _state = SukoonRemoteDuetState.results;
      _send(SukoonRemoteDuetMessageKind.finish);
    }
    return scorer.score;
  }

  /// The turn schedule: each line with its singer and window (a line
  /// ends where the next begins; the last gets 8 s).
  List<SukoonDuetTurn> get schedule => <SukoonDuetTurn>[
    for (int i = 0; i < lines.length; i++)
      SukoonDuetTurn(
        lineIndex: i,
        singer: lines[i].singer,
        start: lines[i].time,
        end:
            lines[i].endTime ??
            (i + 1 < lines.length
                ? lines[i + 1].time
                : lines[i].time + const Duration(seconds: 8)),
        text: lines[i].text,
      ),
  ];

  /// Whose turn contains [position], or null between/after lines.
  SukoonDuetTurn? turnAt(Duration position) {
    for (final SukoonDuetTurn turn in schedule) {
      if (turn.contains(position)) return turn;
    }
    return null;
  }

  /// The next turn belonging to [singer] at/after [position]
  /// (shared «معًا» lines count for both).
  SukoonDuetTurn? nextTurnFor(SukoonDuetSinger singer, Duration position) {
    for (final SukoonDuetTurn turn in schedule) {
      final bool mine =
          turn.singer == singer || turn.singer == SukoonDuetSinger.together;
      if (mine && turn.end > position) return turn;
    }
    return null;
  }

  /// «دورك بعد ٦ ثواني» / «دورك دلوقتي» / «خلصت سطورك».
  String turnHintAr(SukoonDuetSinger singer, Duration position) {
    final SukoonDuetTurn? turn = nextTurnFor(singer, position);
    if (turn == null) return 'خلصت سطورك — اسمع واستمتع';
    if (turn.contains(position)) {
      return turn.singer == SukoonDuetSinger.together
          ? 'غنوا معًا دلوقتي'
          : 'دورك دلوقتي';
    }
    final int seconds = (turn.start - position).inSeconds;
    return 'دورك بعد $seconds ${seconds == 1 ? 'ثانية' : 'ثواني'}';
  }

  SukoonRemoteTapOutcome _judge(
    int lineIndex,
    SukoonDuetSinger singer,
    Duration rawOffset,
    int correctionMs,
  ) {
    final Duration adjusted = rawOffset - Duration(milliseconds: correctionMs);
    // Fairness: a jittery link widens the good window a touch by
    // pulling borderline misses back inside it — never perfect.
    Duration judged = adjusted;
    final int slack = fairnessWindowMs;
    if (slack > 0 &&
        adjusted.inMilliseconds.abs() > scorer.goodWindow.inMilliseconds &&
        adjusted.inMilliseconds.abs() <=
            scorer.goodWindow.inMilliseconds + slack) {
      judged = Duration(
        milliseconds:
            scorer.goodWindow.inMilliseconds * (adjusted.isNegative ? -1 : 1),
      );
    }
    final SukoonDuetTapResult? result = scorer.recordTap(
      lineIndex: lineIndex,
      singer: singer,
      offset: judged,
    );
    return SukoonRemoteTapOutcome(
      singer: singer,
      rawOffset: rawOffset,
      adjustedOffset: adjusted,
      correctionMs: correctionMs,
      result: result,
    );
  }

  /// Your tap at local playback [position]. No latency correction —
  /// your clock and your ears share a device.
  SukoonRemoteTapOutcome recordLocalTap(int lineIndex, Duration position) {
    final Duration raw = position - lines[lineIndex].time;
    _send(
      SukoonRemoteDuetMessageKind.tap,
      lineIndex: lineIndex,
      stampMs: position.inMilliseconds,
    );
    return _judge(lineIndex, SukoonDuetSinger.you, raw, 0);
  }

  /// Partner tap stamped on *their* clock ([remoteTapStampMs], with
  /// the song having started at local [songStartLocalMs]). The clock
  /// offset converts their stamp to our timeline, so network delay
  /// in delivering the message does not punish them at all.
  SukoonRemoteTapOutcome recordPartnerStampedTap({
    required int lineIndex,
    required int remoteTapStampMs,
    required int songStartLocalMs,
  }) {
    final int localTapMs = clockSync.toLocalMs(remoteTapStampMs);
    final int positionMs = localTapMs - songStartLocalMs;
    final int rawMs =
        remoteTapStampMs -
        (songStartLocalMs + lines[lineIndex].time.inMilliseconds);
    final Duration raw = Duration(milliseconds: rawMs);
    final int correction =
        rawMs - (positionMs - lines[lineIndex].time.inMilliseconds);
    return _judge(lineIndex, SukoonDuetSinger.partner, raw, correction);
  }

  /// Partner tap known only by when it *arrived* here
  /// ([arrivedAtLocalMs]): subtract the estimated one-way latency —
  /// they sang one trip earlier than the packet landed.
  SukoonRemoteTapOutcome recordPartnerArrivedTap({
    required int lineIndex,
    required int arrivedAtLocalMs,
    required int songStartLocalMs,
  }) {
    final int rawPositionMs = arrivedAtLocalMs - songStartLocalMs;
    final int correction = clock.oneWayMs.round();
    final Duration raw = Duration(
      milliseconds: rawPositionMs - lines[lineIndex].time.inMilliseconds,
    );
    return _judge(lineIndex, SukoonDuetSinger.partner, raw, correction);
  }

  SukoonDuetScore get yourScore => scorer.scoreFor(SukoonDuetSinger.you);
  SukoonDuetScore get partnerScore => scorer.scoreFor(SukoonDuetSinger.partner);
  SukoonDuetScore get togetherScore =>
      scorer.scoreFor(SukoonDuetSinger.together);
  SukoonDuetScore get totalScore => scorer.score;

  /// «أنت كسبت» / «شريكك كسب» / «تعادل — أحلى نتيجة في الدويتو».
  String get winnerLabelAr {
    final int you = yourScore.totalPoints;
    final int partner = partnerScore.totalPoints;
    if (you == partner) return 'تعادل — أحلى نتيجة في الدويتو';
    return you > partner ? '$youName كسبت الجولة' : '$partnerName كسب الجولة';
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonMusicLiveVersion,
    'sessionId': sessionId,
    'youName': youName,
    'partnerName': partnerName,
    'state': _state.name,
    'clock': clock.toJson(),
    'yourPoints': yourScore.totalPoints,
    'partnerPoints': partnerScore.totalPoints,
    'totalPoints': totalScore.totalPoints,
    'gradeAr': totalScore.gradeAr,
  };

  /// SIMULATED demo session on the v24 sample duet, clock already
  /// measured over a fake 90 ms / +240 ms link.
  static SukoonRemoteDuetSession sample() {
    final SukoonSimulatedDuetTransport transport =
        SukoonSimulatedDuetTransport();
    final SukoonRemoteDuetSession session = SukoonRemoteDuetSession(
      sessionId: 'duet-demo',
      lines: SukoonDuetLine.samples,
      partnerName: 'ليان',
      transport: transport,
    );
    for (int i = 0; i < 6; i++) {
      session.clockSync.addSample(transport.pingReply(100000 + i * 1000));
    }
    return session;
  }
}

/// Glass session card: island status, latency truth, both scores.
class SukoonRemoteDuetCard extends StatelessWidget {
  const SukoonRemoteDuetCard({
    super.key,
    required this.session,
    this.position = Duration.zero,
    this.dark = true,
  });

  final SukoonRemoteDuetSession session;
  final Duration position;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    final SukoonDuetTurn? turn = session.turnAt(position);
    return _Glass(
      dark: dark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _Island(
                  session.statusAr,
                  dimSeed:
                      session.state == SukoonRemoteDuetState.invite ||
                      session.state == SukoonRemoteDuetState.cancelled,
                ),
              ),
              const SizedBox(width: 8),
              _Chip(
                label: session.state.labelAr,
                icon: Icons.mic_rounded,
                filled: session.state == SukoonRemoteDuetState.singing,
                dark: dark,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Icon(Icons.wifi_tethering_rounded, size: 16, color: _sage),
              const SizedBox(width: 6),
              Expanded(
                child: _txt(
                  session.latencyLabelAr,
                  12.5,
                  FontWeight.w600,
                  ink.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
          if (turn != null) ...<Widget>[
            const SizedBox(height: 10),
            _txt(
              turn.labelAr(session.youName, session.partnerName),
              12,
              FontWeight.w700,
              _gold,
            ),
            const SizedBox(height: 2),
            _txt(turn.text, 16, FontWeight.w700, ink, height: 1.35),
          ],
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _scoreBox(
                  session.youName,
                  session.yourScore,
                  _deep,
                  ink,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _scoreBox(
                  session.partnerName,
                  session.partnerScore,
                  _clay,
                  ink,
                ),
              ),
            ],
          ),
          if (session.state == SukoonRemoteDuetState.results) ...<Widget>[
            const SizedBox(height: 10),
            _txt(
              session.winnerLabelAr,
              13.5,
              FontWeight.w800,
              _gold,
              align: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _scoreBox(String name, SukoonDuetScore score, Color tint, Color ink) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.18),
          borderRadius: _petal(18),
          border: Border.all(color: tint.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _txt(name, 12.5, FontWeight.w700, ink.withValues(alpha: 0.80)),
            const SizedBox(height: 2),
            _txt(
              '${score.totalPoints} نقطة',
              17,
              FontWeight.w800,
              ink,
              height: 1.15,
            ),
            _txt(
              'دقة ${score.accuracyPercent}٪ • ${score.gradeAr}',
              11.5,
              FontWeight.w600,
              ink.withValues(alpha: 0.62),
            ),
          ],
        ),
      );
}

// ---------------------------------------------------------------------------
// 3. Weekly taste profile
// ---------------------------------------------------------------------------

/// One listening moment as the taste profile remembers it: the track
/// facts it generalises over (genre, moods) snapshotted at play time,
/// reusing the v24 [SukoonListeningSignal] vocabulary.
@immutable
class SukoonTasteEvent {
  const SukoonTasteEvent({
    required this.trackId,
    required this.title,
    required this.artist,
    required this.signal,
    required this.at,
    this.genre = '',
    this.moods = const <SukoonTrackMood>{},
    this.listenedFraction = 1,
  }) : assert(listenedFraction >= 0 && listenedFraction <= 1);

  final String trackId;
  final String title;
  final String artist;
  final String genre;
  final Set<SukoonTrackMood> moods;
  final SukoonListeningSignal signal;
  final DateTime at;

  /// 0–1 heard before the signal; an early skip speaks louder.
  final double listenedFraction;

  int get weekday => at.weekday; // Mon=1 … Sun=7
  int get hour => at.hour;
  bool get isPlay => signal != SukoonListeningSignal.skip;
  bool get isEarlySkip =>
      signal == SukoonListeningSignal.skip && listenedFraction < 0.3;

  factory SukoonTasteEvent.fromTrack(
    SukoonSmartTrack track, {
    required SukoonListeningSignal signal,
    required DateTime at,
    double listenedFraction = 1,
  }) => SukoonTasteEvent(
    trackId: track.id,
    title: track.title,
    artist: track.artist,
    genre: track.genre,
    moods: track.moods,
    signal: signal,
    at: at,
    listenedFraction: listenedFraction,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'trackId': trackId,
    'title': title,
    'artist': artist,
    'genre': genre,
    'moods': moods.map((SukoonTrackMood m) => m.name).toList(),
    'signal': signal.name,
    'atMs': at.millisecondsSinceEpoch,
    'listenedFraction': listenedFraction,
  };

  factory SukoonTasteEvent.fromJson(Map<String, Object?> json) =>
      SukoonTasteEvent(
        trackId: json['trackId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        artist: json['artist'] as String? ?? '',
        genre: json['genre'] as String? ?? '',
        moods: <SukoonTrackMood>{
          if (json['moods'] is List)
            for (final Object? name in json['moods']! as List<Object?>)
              ...SukoonTrackMood.values.where(
                (SukoonTrackMood m) => m.name == name,
              ),
        },
        signal: SukoonListeningSignal.values.firstWhere(
          (SukoonListeningSignal s) => s.name == json['signal'],
          orElse: () => SukoonListeningSignal.complete,
        ),
        at: DateTime.fromMillisecondsSinceEpoch(
          (json['atMs'] as num?)?.toInt() ?? 0,
        ),
        listenedFraction: ((json['listenedFraction'] as num?)?.toDouble() ?? 1)
            .clamp(0.0, 1.0),
      );
}

/// The moment a smart queue is being built for: which weekday, what
/// hour, and optionally a mood/genre the listener asked for.
@immutable
class SukoonTasteContext {
  const SukoonTasteContext({
    required this.weekday,
    required this.hour,
    this.mood,
    this.genre,
  }) : assert(weekday >= 1 && weekday <= 7),
       assert(hour >= 0 && hour <= 23);

  final int weekday; // Mon=1 … Sun=7
  final int hour;
  final SukoonTrackMood? mood;
  final String? genre;

  factory SukoonTasteContext.of(
    DateTime at, {
    SukoonTrackMood? mood,
    String? genre,
  }) => SukoonTasteContext(
    weekday: at.weekday,
    hour: at.hour,
    mood: mood,
    genre: genre,
  );

  SukoonDaypart get daypart => SukoonDaypart.fromHour(hour);

  String get labelAr =>
      '${SukoonWeeklyTasteProfile.weekdayLabelAr(weekday)} • ${daypart.labelAr}'
      '${mood == null ? '' : ' • مزاج ${mood!.labelAr}'}';
}

/// One track's place in a smart queue, with the Arabic reasons that
/// put it there — never a silent ranking.
@immutable
class SukoonTasteMatch {
  const SukoonTasteMatch({
    required this.track,
    required this.score,
    required this.reasonsAr,
  });

  final SukoonSmartTrack track;

  /// Affinity score; higher plays sooner. Roughly −10…+10.
  final double score;
  final List<String> reasonsAr;

  String get reasonAr =>
      reasonsAr.isEmpty ? 'اختيار هادئ من مكتبتك' : reasonsAr.join('، ');
}

/// The Arabic weekly summary card, as data: headline, lines, peaks,
/// and normalised bars for the weekday/hour charts.
@immutable
class SukoonWeeklyTasteSummary {
  const SukoonWeeklyTasteSummary({
    required this.headlineAr,
    required this.linesAr,
    required this.topGenre,
    required this.topMood,
    required this.peakWeekday,
    required this.peakHour,
    required this.totalPlays,
    required this.totalSkips,
    required this.totalLikes,
    required this.skipRate,
    required this.weekdayBars,
    required this.hourBars,
  });

  final String headlineAr;
  final List<String> linesAr;
  final String? topGenre;
  final SukoonTrackMood? topMood;

  /// Mon=1 … Sun=7, null when nothing was played.
  final int? peakWeekday;
  final int? peakHour;
  final int totalPlays;
  final int totalSkips;
  final int totalLikes;

  /// 0–1 share of signals that were skips.
  final double skipRate;

  /// 7 bars (Mon…Sun), normalised 0–1 by weighted plays.
  final List<double> weekdayBars;

  /// 24 bars normalised 0–1 by weighted plays.
  final List<double> hourBars;

  String get peakDayLabelAr => peakWeekday == null
      ? 'لسه ما فيش يوم مفضل'
      : SukoonWeeklyTasteProfile.weekdayLabelAr(peakWeekday!);

  String get peakHourLabelAr =>
      peakHour == null ? '—' : '${peakHour.toString().padLeft(2, '0')}:00';

  Map<String, Object?> toJson() => <String, Object?>{
    'headlineAr': headlineAr,
    'linesAr': linesAr,
    'topGenre': topGenre,
    'topMood': topMood?.name,
    'peakWeekday': peakWeekday,
    'peakHour': peakHour,
    'totalPlays': totalPlays,
    'totalSkips': totalSkips,
    'totalLikes': totalLikes,
    'skipRate': skipRate,
    'weekdayBars': weekdayBars,
    'hourBars': hourBars,
  };
}

/// Learns the week's shape of your listening: plays/skips/likes
/// aggregated by weekday, hour, genre and mood, every event decaying
/// with a half-life so last month's phase stops steering today's
/// queue. Produces the Arabic weekly summary and orders a smart
/// queue for a [SukoonTasteContext]. Pure logic — persist [encode]
/// wherever your app keeps preferences.
class SukoonWeeklyTasteProfile {
  SukoonWeeklyTasteProfile({
    this.halfLife = const Duration(days: 21),
    List<SukoonTasteEvent> events = const <SukoonTasteEvent>[],
  }) : _events = List<SukoonTasteEvent>.of(events);

  /// Age at which an event counts half as much.
  final Duration halfLife;
  final List<SukoonTasteEvent> _events;

  List<SukoonTasteEvent> get events =>
      List<SukoonTasteEvent>.unmodifiable(_events);
  int get eventCount => _events.length;
  bool get isEmpty => _events.isEmpty;

  static const List<String> _weekdayNamesAr = <String>[
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  /// «الاثنين»…«الأحد» for Mon=1…Sun=7.
  static String weekdayLabelAr(int weekday) =>
      _weekdayNamesAr[(weekday - 1).clamp(0, 6)];

  void record(SukoonTasteEvent event) => _events.add(event);

  void recordTrack(
    SukoonSmartTrack track, {
    required SukoonListeningSignal signal,
    required DateTime at,
    double listenedFraction = 1,
  }) => record(
    SukoonTasteEvent.fromTrack(
      track,
      signal: signal,
      at: at,
      listenedFraction: listenedFraction,
    ),
  );

  /// Signed, decayed weight of one event at [now]: a like speaks
  /// loudest (+1.6), a completion +1, a skip −1.2 (early −1.8).
  double weightOf(SukoonTasteEvent event, DateTime now) {
    final double base = switch (event.signal) {
      SukoonListeningSignal.like => 1.6,
      SukoonListeningSignal.complete => 1.0,
      SukoonListeningSignal.skip => event.isEarlySkip ? -1.8 : -1.2,
    };
    final int ageMs = max(0, now.difference(event.at).inMilliseconds);
    final double halfMs = max(1, halfLife.inMilliseconds).toDouble();
    return base * pow(0.5, ageMs / halfMs).toDouble();
  }

  int countOf(SukoonListeningSignal signal) =>
      _events.where((SukoonTasteEvent e) => e.signal == signal).length;

  Map<K, double> _aggregate<K>(
    DateTime now,
    Iterable<K> Function(SukoonTasteEvent event) keysOf,
  ) {
    final Map<K, double> out = <K, double>{};
    for (final SukoonTasteEvent e in _events) {
      final double w = weightOf(e, now);
      for (final K key in keysOf(e)) {
        out[key] = (out[key] ?? 0) + w;
      }
    }
    return out;
  }

  /// Decayed affinity by weekday (Mon=1…Sun=7); missing = no signal.
  Map<int, double> affinityByWeekday(DateTime now) =>
      _aggregate<int>(now, (SukoonTasteEvent e) => <int>[e.weekday]);

  /// Decayed affinity by hour of day (0–23).
  Map<int, double> affinityByHour(DateTime now) =>
      _aggregate<int>(now, (SukoonTasteEvent e) => <int>[e.hour]);

  /// Decayed affinity by genre tag (case-insensitive keys kept as
  /// first written; empty genres ignored).
  Map<String, double> affinityByGenre(DateTime now) => _aggregate<String>(
    now,
    (SukoonTasteEvent e) =>
        e.genre.trim().isEmpty ? const <String>[] : <String>[e.genre.trim()],
  );

  /// Decayed affinity by mood.
  Map<SukoonTrackMood, double> affinityByMood(DateTime now) =>
      _aggregate<SukoonTrackMood>(now, (SukoonTasteEvent e) => e.moods);

  /// Decayed affinity by artist.
  Map<String, double> affinityByArtist(DateTime now) =>
      _aggregate<String>(now, (SukoonTasteEvent e) => <String>[e.artist]);

  static K? _topKey<K>(Map<K, double> map) {
    K? best;
    double bestValue = 0;
    map.forEach((K key, double value) {
      if (value > bestValue) {
        bestValue = value;
        best = key;
      }
    });
    return best;
  }

  String? topGenre(DateTime now) => _topKey(affinityByGenre(now));
  SukoonTrackMood? topMood(DateTime now) => _topKey(affinityByMood(now));
  String? topArtist(DateTime now) => _topKey(affinityByArtist(now));

  /// Weekday with the strongest *positive* affinity, if any.
  int? peakWeekday(DateTime now) => _topKey(affinityByWeekday(now));

  /// Hour with the strongest positive affinity, if any.
  int? peakHour(DateTime now) => _topKey(affinityByHour(now));

  double genreAffinity(String genre, DateTime now) {
    final String wanted = genre.trim().toLowerCase();
    if (wanted.isEmpty) return 0;
    double total = 0;
    affinityByGenre(now).forEach((String key, double value) {
      if (key.toLowerCase() == wanted) total += value;
    });
    return total;
  }

  double moodAffinity(SukoonTrackMood mood, DateTime now) =>
      affinityByMood(now)[mood] ?? 0;

  /// Hour affinity smoothed over neighbours (±1 h at half weight,
  /// wrapping midnight): taste does not switch off on the hour.
  double hourAffinity(int hour, DateTime now) {
    final Map<int, double> byHour = affinityByHour(now);
    double at(int h) => byHour[((h % 24) + 24) % 24] ?? 0;
    return at(hour) + 0.5 * at(hour - 1) + 0.5 * at(hour + 1);
  }

  double weekdayAffinity(int weekday, DateTime now) =>
      affinityByWeekday(now)[weekday] ?? 0;

  /// Soft squash so one heavy genre cannot drown every other signal.
  static double _squash(double value) =>
      value.sign * (1 - pow(0.5, value.abs() / 3).toDouble());

  /// Scores one track for [context] at [now], with Arabic reasons.
  SukoonTasteMatch matchFor(
    SukoonSmartTrack track,
    SukoonTasteContext context, {
    required DateTime now,
  }) {
    double score = 0;
    final List<String> reasons = <String>[];

    final double genre = _squash(genreAffinity(track.genre, now));
    if (genre.abs() > 0.15) {
      score += 3 * genre;
      reasons.add(
        genre > 0
            ? '${track.genre} من أكتر ما بتسمعه مؤخرًا'
            : 'بتتخطى ${track.genre} مؤخرًا',
      );
    }

    if (track.moods.isNotEmpty) {
      final double mood =
          track.moods
              .map((SukoonTrackMood m) => _squash(moodAffinity(m, now)))
              .fold<double>(0, (double s, double v) => s + v) /
          track.moods.length;
      if (mood.abs() > 0.15) {
        score += 2.5 * mood;
        final SukoonTrackMood best = track.moods.reduce(
          (SukoonTrackMood a, SukoonTrackMood b) =>
              moodAffinity(a, now) >= moodAffinity(b, now) ? a : b,
        );
        reasons.add(
          mood > 0
              ? 'مزاج ${best.labelAr} ماشي مع أسبوعك'
              : 'مزاج ${best.labelAr} مش وقتُه',
        );
      }
    }

    final double hour = _squash(hourAffinity(context.hour, now));
    if (hour > 0.2) {
      score += 1.2 * hour;
      reasons.add('ده وقت سماعك المفضل');
    }

    final double weekday = _squash(weekdayAffinity(context.weekday, now));
    if (weekday > 0.2) {
      score += 0.8 * weekday;
      reasons.add('${weekdayLabelAr(context.weekday)} يومك الموسيقي');
    }

    if (context.mood != null) {
      if (track.moods.contains(context.mood)) {
        score += 2;
        reasons.add('على مزاج ${context.mood!.labelAr} اللي طلبته');
      } else {
        score -= 1;
      }
    }
    if (context.genre != null && context.genre!.trim().isNotEmpty) {
      if (track.genre.trim().toLowerCase() ==
          context.genre!.trim().toLowerCase()) {
        score += 2;
        reasons.add('من ${context.genre} زي ما طلبت');
      } else {
        score -= 0.5;
      }
    }
    if (track.dayparts.contains(context.daypart)) {
      score += 0.6;
      reasons.add('مناسبة لـ${context.daypart.labelAr}');
    }
    // A whisper of familiarity, never the whole argument.
    score += min(0.5, track.playCount / 100);

    return SukoonTasteMatch(
      track: track,
      score: score,
      reasonsAr: List<String>.unmodifiable(reasons),
    );
  }

  /// Smart queue for [context]: best affinity first, ties broken by
  /// play count then title so the order is stable and explainable.
  List<SukoonTasteMatch> smartQueue(
    List<SukoonSmartTrack> tracks,
    SukoonTasteContext context, {
    required DateTime now,
    int? limit,
  }) {
    final List<SukoonTasteMatch> ranked =
        tracks
            .map((SukoonSmartTrack t) => matchFor(t, context, now: now))
            .toList()
          ..sort((SukoonTasteMatch a, SukoonTasteMatch b) {
            final int byScore = b.score.compareTo(a.score);
            if (byScore != 0) return byScore;
            final int byPlays = b.track.playCount.compareTo(a.track.playCount);
            if (byPlays != 0) return byPlays;
            return a.track.title.compareTo(b.track.title);
          });
    if (limit != null && limit >= 0 && ranked.length > limit) {
      return ranked.sublist(0, limit);
    }
    return ranked;
  }

  List<double> _bars(int buckets, Map<int, double> values, int offset) {
    double peak = 0;
    for (int i = 0; i < buckets; i++) {
      peak = max(peak, values[i + offset] ?? 0);
    }
    return <double>[
      for (int i = 0; i < buckets; i++)
        peak <= 0 ? 0 : max(0, (values[i + offset] ?? 0) / peak),
    ];
  }

  /// The Arabic weekly summary card data at [now].
  SukoonWeeklyTasteSummary summary(DateTime now) {
    final int plays =
        countOf(SukoonListeningSignal.complete) +
        countOf(SukoonListeningSignal.like);
    final int skips = countOf(SukoonListeningSignal.skip);
    final int likes = countOf(SukoonListeningSignal.like);
    final int total = plays + skips;
    final String? genre = topGenre(now);
    final SukoonTrackMood? mood = topMood(now);
    final int? peakDay = peakWeekday(now);
    final int? peakH = peakHour(now);
    final List<String> lines = <String>[];
    if (total == 0) {
      lines.add('لسه ما سمعناش حاجة معاك — شغّل أول أغنية وهنبدأ نتعلم ذوقك');
    } else {
      lines.add(
        'سمعت $plays ${plays == 1 ? 'أغنية' : 'أغنية'} '
        'وتخطيت $skips${likes > 0 ? ' وأعجبتك $likes' : ''}',
      );
      if (genre != null) lines.add('أكتر نوع بيرجعلك: $genre');
      if (mood != null) lines.add('مزاج أسبوعك: ${mood.labelAr}');
      if (peakDay != null) {
        lines.add(
          'يومك الموسيقي: ${weekdayLabelAr(peakDay)}'
          '${peakDay == DateTime.friday ? ' — بداية الويك إند على أصولها' : ''}',
        );
      }
      if (peakH != null) {
        lines.add(
          'ذروة سماعك حوالين ${peakH.toString().padLeft(2, '0')}:00 '
          '(${SukoonDaypart.fromHour(peakH).labelAr})',
        );
      }
      final String? artist = topArtist(now);
      if (artist != null) lines.add('صوت الأسبوع: $artist');
    }
    return SukoonWeeklyTasteSummary(
      headlineAr: total == 0
          ? 'أسبوعك الموسيقي لسه بيبدأ'
          : 'أسبوعك على إيقاع ${genre ?? mood?.labelAr ?? 'ذوقك'}',
      linesAr: List<String>.unmodifiable(lines),
      topGenre: genre,
      topMood: mood,
      peakWeekday: peakDay,
      peakHour: peakH,
      totalPlays: plays,
      totalSkips: skips,
      totalLikes: likes,
      skipRate: total == 0 ? 0 : skips / total,
      weekdayBars: _bars(7, affinityByWeekday(now), 1),
      hourBars: _bars(24, affinityByHour(now), 0),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonMusicLiveVersion,
    'halfLifeDays': halfLife.inDays,
    'events': _events.map((SukoonTasteEvent e) => e.toJson()).toList(),
  };

  factory SukoonWeeklyTasteProfile.fromJson(Map<String, Object?> json) =>
      SukoonWeeklyTasteProfile(
        halfLife: Duration(days: (json['halfLifeDays'] as num?)?.toInt() ?? 21),
        events: ((json['events'] as List<Object?>?) ?? const <Object?>[])
            .whereType<Map<Object?, Object?>>()
            .map(
              (Map<Object?, Object?> e) =>
                  SukoonTasteEvent.fromJson(e.cast<String, Object?>()),
            )
            .toList(),
      );

  String encode() => jsonEncode(toJson());

  static SukoonWeeklyTasteProfile decode(String encoded) =>
      SukoonWeeklyTasteProfile.fromJson(
        (jsonDecode(encoded) as Map<Object?, Object?>).cast<String, Object?>(),
      );

  /// SIMULATED week: طرب-heavy Friday evenings, calm piano mornings,
  /// a couple of early skips on loud electronic tracks.
  static SukoonWeeklyTasteProfile sample(DateTime now) {
    final SukoonWeeklyTasteProfile profile = SukoonWeeklyTasteProfile();
    final List<SukoonSmartTrack> tracks = SukoonSmartTrack.samples;
    SukoonSmartTrack byGenre(String genre, int fallback) => tracks.firstWhere(
      (SukoonSmartTrack t) => t.genre == genre,
      orElse: () => tracks[fallback % tracks.length],
    );
    final SukoonSmartTrack tarab = byGenre('طرب', 0);
    final SukoonSmartTrack piano = byGenre('بيانو', 1);
    final SukoonSmartTrack electronic = byGenre('إلكتروني', 7);
    for (int d = 1; d <= 14; d++) {
      final DateTime day = now.subtract(Duration(days: d));
      DateTime at(int hour) => DateTime(day.year, day.month, day.day, hour);
      profile.recordTrack(
        piano,
        signal: SukoonListeningSignal.complete,
        at: at(8),
      );
      if (day.weekday == DateTime.friday || day.weekday == DateTime.saturday) {
        for (int i = 0; i < 3; i++) {
          profile.recordTrack(
            tarab,
            signal: i == 0
                ? SukoonListeningSignal.like
                : SukoonListeningSignal.complete,
            at: at(20 + i),
          );
        }
      } else {
        profile.recordTrack(
          tarab,
          signal: SukoonListeningSignal.complete,
          at: at(21),
        );
      }
      if (d % 3 == 0) {
        profile.recordTrack(
          electronic,
          signal: SukoonListeningSignal.skip,
          at: at(9),
          listenedFraction: 0.12,
        );
      }
    }
    return profile;
  }
}

/// Glass weekly summary card: island headline, summary lines, and
/// seven weekday bars (gold on the peak day).
class SukoonWeeklyTasteCard extends StatelessWidget {
  const SukoonWeeklyTasteCard({
    super.key,
    required this.profile,
    required this.now,
    this.dark = true,
  });

  final SukoonWeeklyTasteProfile profile;
  final DateTime now;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final SukoonWeeklyTasteSummary summary = profile.summary(now);
    final Color ink = dark ? _ivory : _inkDark;
    return _Glass(
      dark: dark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: _Island(summary.headlineAr)),
              const SizedBox(width: 8),
              _Chip(
                label: '${summary.totalPlays} تشغيل',
                icon: Icons.headphones_rounded,
                dark: dark,
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final String line in summary.linesAr)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.only(top: 7),
                    decoration: const BoxDecoration(
                      color: _gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _txt(
                      line,
                      13.5,
                      FontWeight.w600,
                      ink.withValues(alpha: 0.88),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (int i = 0; i < 7; i++)
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Container(
                        height: 8 + 44 * summary.weekdayBars[i],
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: summary.peakWeekday == i + 1
                              ? _gold
                              : ink.withValues(alpha: 0.22),
                          borderRadius: _petal(8),
                        ),
                      ),
                      const SizedBox(height: 5),
                      _txt(
                        SukoonWeeklyTasteProfile.weekdayLabelAr(i + 1)
                            .substring(0, 3),
                        10.5,
                        FontWeight.w700,
                        summary.peakWeekday == i + 1
                            ? _gold
                            : ink.withValues(alpha: 0.55),
                        height: 1.1,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4a. Live: map ETA with a confidence interval
// ---------------------------------------------------------------------------

/// A trip ETA that admits its uncertainty: the expected arrival plus
/// a confidence interval whose half-width grows with traffic
/// variance and with the remaining drive, and narrows as you get
/// closer — «الوصول 18:24 ± 6 دقائق» instead of a false-precision
/// single minute. The host feeds fresh estimates via [withTraffic];
/// no maps SDK lives here.
@immutable
class SukoonMapEtaLive {
  const SukoonMapEtaLive({
    required this.id,
    required this.destinationAr,
    required this.expectedArrival,
    required this.etaMinutes,
    this.originAr,
    this.trafficVariance = 0.3,
    this.distanceKm = 0,
    this.remainingKm,
    this.isArrived = false,
  }) : assert(trafficVariance >= 0 && trafficVariance <= 1),
       assert(etaMinutes >= 0);

  final String id;
  final String destinationAr;
  final String? originAr;

  /// Best single guess of arrival, from the host's router.
  final DateTime expectedArrival;

  /// Expected minutes still to drive.
  final double etaMinutes;

  /// 0 (empty roads, predictable) – 1 (chaotic traffic).
  final double trafficVariance;

  final double distanceKm;
  final double? remainingKm;
  final bool isArrived;

  /// Half-width of the interval in minutes: a 2-minute floor of
  /// honesty, plus a share of the remaining drive scaled by how
  /// unpredictable traffic is. Longer + messier = wider.
  double get intervalHalfWidthMinutes =>
      isArrived ? 0 : 2 + etaMinutes * (0.04 + 0.31 * trafficVariance);

  double get earliestEtaMinutes =>
      max(0, etaMinutes - intervalHalfWidthMinutes);
  double get latestEtaMinutes => etaMinutes + intervalHalfWidthMinutes;

  DateTime get earliestArrival => expectedArrival.subtract(
    Duration(minutes: intervalHalfWidthMinutes.round()),
  );
  DateTime get latestArrival =>
      expectedArrival.add(Duration(minutes: intervalHalfWidthMinutes.round()));

  /// How much to trust the single number: 95% on empty roads,
  /// sliding down as variance climbs.
  int get confidencePercent =>
      isArrived ? 100 : (95 - 45 * trafficVariance).round().clamp(40, 95);

  /// «حركة خفيفة / متوسطة / زحمة تقيلة».
  String get trafficLabelAr {
    if (trafficVariance < 0.25) return 'حركة خفيفة';
    if (trafficVariance < 0.55) return 'حركة متوسطة';
    if (trafficVariance < 0.8) return 'زحمة';
    return 'زحمة تقيلة ومتقلبة';
  }

  String get headlineAr => isArrived
      ? 'وصلت $destinationAr — بالسلامة'
      : 'الوصول ${_fmtClock(expectedArrival)} ± '
            '${intervalHalfWidthMinutes.round()} دقيقة';

  String get rangeLabelAr => isArrived
      ? 'تم الوصول'
      : 'بين ${_fmtClock(earliestArrival)} و${_fmtClock(latestArrival)} '
            '• ثقة $confidencePercent٪';

  String get etaLabelAr {
    if (isArrived) return 'وصلت';
    final int minutes = etaMinutes.round();
    if (minutes < 60) return 'باقي $minutes دقيقة';
    final int hours = minutes ~/ 60;
    final int rest = minutes % 60;
    return rest == 0
        ? 'باقي ${hours == 1 ? 'ساعة' : '$hours ساعات'}'
        : 'باقي ${hours == 1 ? 'ساعة' : '$hours ساعات'} و$rest دقيقة';
  }

  /// 0–1 of the route behind you (needs both distances).
  double get progress {
    if (isArrived) return 1;
    final double? remaining = remainingKm;
    if (remaining == null || distanceKm <= 0) return 0;
    return (1 - remaining / distanceKm).clamp(0.0, 1.0);
  }

  SukoonLiveUrgency get urgency {
    if (isArrived) return SukoonLiveUrgency.calm;
    if (etaMinutes <= 3) return SukoonLiveUrgency.urgent;
    if (etaMinutes <= 10) return SukoonLiveUrgency.soon;
    return SukoonLiveUrgency.calm;
  }

  /// Fresh router estimate: new ETA/variance recompute the interval,
  /// which is exactly how it narrows as traffic settles.
  SukoonMapEtaLive withTraffic({
    double? etaMinutes,
    double? trafficVariance,
    DateTime? expectedArrival,
    double? remainingKm,
    bool? isArrived,
  }) => SukoonMapEtaLive(
    id: id,
    destinationAr: destinationAr,
    originAr: originAr,
    expectedArrival: expectedArrival ?? this.expectedArrival,
    etaMinutes: etaMinutes ?? this.etaMinutes,
    trafficVariance: (trafficVariance ?? this.trafficVariance).clamp(0.0, 1.0),
    distanceKm: distanceKm,
    remainingKm: remainingKm ?? this.remainingKm,
    isArrived: isArrived ?? this.isArrived,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'destinationAr': destinationAr,
    'originAr': originAr,
    'expectedArrival': expectedArrival.toIso8601String(),
    'etaMinutes': etaMinutes,
    'trafficVariance': trafficVariance,
    'distanceKm': distanceKm,
    'remainingKm': remainingKm,
    'isArrived': isArrived,
  };

  factory SukoonMapEtaLive.fromJson(Map<String, Object?> json) =>
      SukoonMapEtaLive(
        id: json['id'] as String? ?? '',
        destinationAr: json['destinationAr'] as String? ?? 'الوجهة',
        originAr: json['originAr'] as String?,
        expectedArrival:
            DateTime.tryParse(json['expectedArrival'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        etaMinutes: ((json['etaMinutes'] as num?)?.toDouble() ?? 0).clamp(
          0,
          double.infinity,
        ),
        trafficVariance: ((json['trafficVariance'] as num?)?.toDouble() ?? 0.3)
            .clamp(0.0, 1.0),
        distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0,
        remainingKm: (json['remainingKm'] as num?)?.toDouble(),
        isArrived: json['isArrived'] as bool? ?? false,
      );

  /// SIMULATED demo trip: 24 minutes out, middling traffic.
  factory SukoonMapEtaLive.sample(DateTime now) => SukoonMapEtaLive(
    id: 'eta-1',
    destinationAr: 'بيت ماما',
    originAr: 'المكتب',
    expectedArrival: now.add(const Duration(minutes: 24)),
    etaMinutes: 24,
    trafficVariance: 0.45,
    distanceKm: 14.5,
    remainingKm: 9.2,
  );
}

/// Compact ETA pill: destination + arrival ± interval.
class SukoonMapEtaPill extends StatelessWidget {
  const SukoonMapEtaPill({super.key, required this.eta, this.onTap});

  final SukoonMapEtaLive eta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => _livePill(
    icon: Icons.navigation_rounded,
    labelAr: eta.isArrived
        ? 'وصلت ${eta.destinationAr}'
        : 'إلى ${eta.destinationAr} • ${_fmtClock(eta.expectedArrival)}',
    trailing: eta.isArrived
        ? 'بالسلامة'
        : '±${eta.intervalHalfWidthMinutes.round()} د',
    trailingColor: eta.urgency.color,
    onTap: onTap,
  );
}

/// Expanded ETA island card with the interval drawn as a quiet band:
/// the gold segment is where arrival honestly lives.
class SukoonMapEtaCard extends StatelessWidget {
  const SukoonMapEtaCard({super.key, required this.eta});

  final SukoonMapEtaLive eta;

  @override
  Widget build(BuildContext context) {
    // Band geometry over a window of ±(halfWidth + eta/2) minutes.
    final double half = eta.intervalHalfWidthMinutes;
    final double window = max(10.0, half * 2 + eta.etaMinutes / 2);
    final double bandStart = ((window / 2 - half) / window).clamp(0.0, 1.0);
    final double bandWidth = ((half * 2) / window).clamp(0.0, 1.0);
    return _IslandShell(
      semanticLabelAr: eta.headlineAr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _liveHeader(
            icon: Icons.navigation_rounded,
            labelAr: eta.originAr == null
                ? 'إلى ${eta.destinationAr}'
                : 'من ${eta.originAr} إلى ${eta.destinationAr}',
            trailingAr: eta.trafficLabelAr,
            trailingColor: eta.urgency.color,
          ),
          const SizedBox(height: 12),
          _txt(eta.headlineAr, 19, FontWeight.w800, _ivory, height: 1.25),
          const SizedBox(height: 3),
          _txt(
            eta.rangeLabelAr,
            12.5,
            FontWeight.w600,
            _ivory.withValues(alpha: 0.68),
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 6,
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double width = constraints.maxWidth;
                  return Stack(
                    children: <Widget>[
                      const Positioned.fill(
                        child: ColoredBox(color: Color(0x1FFFFFFF)),
                      ),
                      PositionedDirectional(
                        start: bandStart * width,
                        width: bandWidth * width,
                        top: 0,
                        bottom: 0,
                        child: ColoredBox(color: _gold.withValues(alpha: 0.75)),
                      ),
                      // Centre tick: the single expected minute.
                      PositionedDirectional(
                        start: width / 2 - 1,
                        width: 2,
                        top: 0,
                        bottom: 0,
                        child: const ColoredBox(color: _ivory),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              _txt(
                _fmtClock(eta.earliestArrival),
                11.5,
                FontWeight.w700,
                _sage,
                height: 1.1,
              ),
              const Spacer(),
              _txt(
                'المتوقع ${_fmtClock(eta.expectedArrival)}',
                11.5,
                FontWeight.w700,
                _gold,
                height: 1.1,
              ),
              const Spacer(),
              _txt(
                _fmtClock(eta.latestArrival),
                11.5,
                FontWeight.w700,
                _clay,
                height: 1.1,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _statColumn('المتبقي', eta.etaLabelAr.replaceFirst('باقي ', '')),
              const SizedBox(width: 26),
              _statColumn(
                'المسافة المتبقية',
                eta.remainingKm == null
                    ? '—'
                    : '${eta.remainingKm!.toStringAsFixed(1)} كم',
              ),
              const SizedBox(width: 26),
              _statColumn('الثقة', '${eta.confidencePercent}٪'),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4b. Live: heart rate with zones, trend, alert threshold
// ---------------------------------------------------------------------------

/// Which way the pulse is heading, from the sample history.
enum SukoonHrTrend {
  rising('بيعلى', Icons.trending_up_rounded),
  falling('بيهدى', Icons.trending_down_rounded),
  steady('ثابت', Icons.trending_flat_rounded);

  const SukoonHrTrend(this.labelAr, this.icon);

  final String labelAr;
  final IconData icon;
}

/// A live heart-rate mirror: current vs resting, v24 zone, a trend
/// and sparkline from the recent sample history, and an alert
/// threshold the host can act on. Feed samples from your watch /
/// health kit via [withSample]; nothing here reads a sensor, and
/// this is a display model, not a medical device.
@immutable
class SukoonHeartRateLive {
  const SukoonHeartRateLive({
    required this.id,
    required this.currentBpm,
    this.restingBpm = 62,
    this.maxHeartRate = 190,
    this.samples = const <int>[],
    this.alertThresholdBpm = 170,
  });

  final String id;
  final int currentBpm;
  final int restingBpm;
  final int maxHeartRate;

  /// Recent readings, oldest first (host keeps the window sane;
  /// [withSample] caps it at 60).
  final List<int> samples;

  /// At/above this, [isAboveAlert] — the host decides what to do.
  final int alertThresholdBpm;

  SukoonHeartRateZone get zone =>
      SukoonHeartRateZone.fromBpm(currentBpm, maxHeartRate: maxHeartRate);

  double get percentOfMax =>
      maxHeartRate <= 0 ? 0 : (currentBpm / maxHeartRate).clamp(0.0, 1.2);

  bool get isAboveAlert => currentBpm >= alertThresholdBpm;

  /// How far above resting we are — recovery reads this number.
  int get aboveRestingBpm => currentBpm - restingBpm;

  int get minBpm => samples.isEmpty
      ? currentBpm
      : samples.reduce((int a, int b) => min(a, b));
  int get maxBpm => samples.isEmpty
      ? currentBpm
      : samples.reduce((int a, int b) => max(a, b));
  double get averageBpm => samples.isEmpty
      ? currentBpm.toDouble()
      : samples.fold<int>(0, (int s, int v) => s + v) / samples.length;

  /// Last-third average vs first-third average; ±4 bpm of wobble is
  /// still «ثابت» — hearts are not metronomes.
  SukoonHrTrend get trend {
    if (samples.length < 6) return SukoonHrTrend.steady;
    final int third = samples.length ~/ 3;
    double avg(Iterable<int> xs) =>
        xs.fold<int>(0, (int s, int v) => s + v) / xs.length;
    final double delta =
        avg(samples.sublist(samples.length - third)) -
        avg(samples.sublist(0, third));
    if (delta >= 4) return SukoonHrTrend.rising;
    if (delta <= -4) return SukoonHrTrend.falling;
    return SukoonHrTrend.steady;
  }

  /// Normalised 0–1 sparkline points over the sample window
  /// (flat history → a calm midline, never a divide-by-zero).
  List<double> get sparklinePoints {
    if (samples.isEmpty) return const <double>[];
    final int lo = minBpm;
    final int hi = maxBpm;
    if (hi == lo) return List<double>.filled(samples.length, 0.5);
    return samples.map((int v) => (v - lo) / (hi - lo)).toList();
  }

  String get headlineAr =>
      '$currentBpm نبضة • ${zone.labelAr} • ${trend.labelAr}';

  String get alertLabelAr => isAboveAlert
      ? 'فوق حد التنبيه ($alertThresholdBpm) — هدّي الإيقاع'
      : 'تحت حد التنبيه ($alertThresholdBpm)';

  SukoonLiveUrgency get urgency {
    if (isAboveAlert) return SukoonLiveUrgency.urgent;
    if (zone.isHard) return SukoonLiveUrgency.soon;
    return SukoonLiveUrgency.calm;
  }

  /// One new reading: becomes current, joins the history (capped).
  SukoonHeartRateLive withSample(int bpm) {
    final List<int> next = <int>[...samples, bpm];
    return SukoonHeartRateLive(
      id: id,
      currentBpm: bpm,
      restingBpm: restingBpm,
      maxHeartRate: maxHeartRate,
      samples: next.length > 60 ? next.sublist(next.length - 60) : next,
      alertThresholdBpm: alertThresholdBpm,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'currentBpm': currentBpm,
    'restingBpm': restingBpm,
    'maxHeartRate': maxHeartRate,
    'samples': samples,
    'alertThresholdBpm': alertThresholdBpm,
  };

  factory SukoonHeartRateLive.fromJson(Map<String, Object?> json) =>
      SukoonHeartRateLive(
        id: json['id'] as String? ?? '',
        currentBpm: (json['currentBpm'] as num?)?.toInt() ?? 0,
        restingBpm: (json['restingBpm'] as num?)?.toInt() ?? 62,
        maxHeartRate: (json['maxHeartRate'] as num?)?.toInt() ?? 190,
        samples: ((json['samples'] as List<Object?>?) ?? const <Object?>[])
            .whereType<num>()
            .map((num v) => v.toInt())
            .toList(),
        alertThresholdBpm: (json['alertThresholdBpm'] as num?)?.toInt() ?? 170,
      );

  /// SIMULATED demo pulse: settling after a run, trend falling.
  static const SukoonHeartRateLive sample = SukoonHeartRateLive(
    id: 'hr-1',
    currentBpm: 118,
    restingBpm: 61,
    samples: <int>[142, 148, 151, 149, 144, 138, 133, 128, 124, 121, 119, 118],
    alertThresholdBpm: 170,
  );
}

/// Compact heart-rate pill: bpm + zone.
class SukoonHeartRatePill extends StatelessWidget {
  const SukoonHeartRatePill({super.key, required this.heartRate, this.onTap});

  final SukoonHeartRateLive heartRate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => _livePill(
    icon: Icons.favorite_rounded,
    labelAr: '${heartRate.currentBpm} نبضة • ${heartRate.zone.labelAr}',
    trailing: heartRate.trend.labelAr,
    trailingColor: heartRate.urgency.color,
    onTap: onTap,
  );
}

/// Expanded heart-rate island card: big bpm, zone strip, sparkline.
class SukoonHeartRateCard extends StatelessWidget {
  const SukoonHeartRateCard({super.key, required this.heartRate});

  final SukoonHeartRateLive heartRate;

  @override
  Widget build(BuildContext context) {
    final SukoonHeartRateLive hr = heartRate;
    return _IslandShell(
      semanticLabelAr: hr.headlineAr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _liveHeader(
            icon: Icons.favorite_rounded,
            labelAr: 'نبض القلب',
            trailingAr: hr.isAboveAlert ? 'تنبيه' : hr.zone.labelAr,
            trailingColor: hr.urgency.color,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              _txt(
                '${hr.currentBpm}',
                34,
                FontWeight.w800,
                _ivory,
                height: 1.05,
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: _txt(
                  'نبضة/دقيقة',
                  12.5,
                  FontWeight.w600,
                  _ivory.withValues(alpha: 0.65),
                ),
              ),
              const Spacer(),
              Icon(hr.trend.icon, size: 18, color: _gold),
              const SizedBox(width: 5),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _txt(hr.trend.labelAr, 12.5, FontWeight.w700, _gold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 44,
            child: CustomPaint(
              painter: _SparklinePainter(hr.sparklinePoints),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              for (final SukoonHeartRateZone zone in SukoonHeartRateZone.values)
                Expanded(
                  child: Container(
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: zone == hr.zone
                          ? zone.color
                          : _ivory.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              _txt(
                hr.zone.rangeLabelAr,
                11.5,
                FontWeight.w700,
                hr.zone.color,
                height: 1.1,
              ),
              const Spacer(),
              _txt(
                hr.alertLabelAr,
                11.5,
                FontWeight.w600,
                hr.isAboveAlert ? _clay : _ivory.withValues(alpha: 0.55),
                height: 1.1,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _statColumn('وقت الراحة', '${hr.restingBpm}'),
              const SizedBox(width: 26),
              _statColumn('فوق الراحة', '+${hr.aboveRestingBpm}'),
              const SizedBox(width: 26),
              _statColumn('المتوسط', '${hr.averageBpm.round()}'),
              const SizedBox(width: 26),
              _statColumn('الأعلى', '${hr.maxBpm}'),
            ],
          ),
        ],
      ),
    );
  }
}

/// Flat gold sparkline with a seed dot on the latest point. No glow.
class _SparklinePainter extends CustomPainter {
  const _SparklinePainter(this.points);

  final List<double> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final double stepX = size.width / (points.length - 1);
    final Path path = Path();
    for (int i = 0; i < points.length; i++) {
      final double x = i * stepX;
      final double y = size.height - 4 - points[i] * (size.height - 8);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = _gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final double lastY = size.height - 4 - points.last * (size.height - 8);
    canvas.drawCircle(Offset(size.width, lastY), 3.5, Paint()..color = _gold);
  }

  @override
  bool shouldRepaint(_SparklinePainter oldDelegate) =>
      oldDelegate.points != points;
}

// ---------------------------------------------------------------------------
// 4c. Live: voice-guided cooking, hands-free
// ---------------------------------------------------------------------------

/// What the cook just asked for, hands covered in flour.
enum SukoonCookingVoiceIntent {
  next('الخطوة التالية'),
  previous('الخطوة السابقة'),
  repeat('كرر الخطوة'),
  pause('إيقاف مؤقت'),
  resume('استئناف'),
  startTimer('تشغيل المؤقت'),
  howLong('فاضل قد إيه'),
  currentStep('إحنا فين'),
  finish('خلصنا'),
  unknown('مش مفهومة');

  const SukoonCookingVoiceIntent(this.labelAr);

  final String labelAr;
}

/// A parsed voice command: the intent plus what was actually heard,
/// so the UI can echo it back («سمعتك: اللي بعده»).
@immutable
class SukoonCookingVoiceCommand {
  const SukoonCookingVoiceCommand({
    required this.intent,
    required this.rawText,
    required this.normalizedText,
    this.matchedPhrase,
  });

  final SukoonCookingVoiceIntent intent;
  final String rawText;
  final String normalizedText;

  /// The keyword phrase that decided the intent, if any.
  final String? matchedPhrase;

  bool get isUnderstood => intent != SukoonCookingVoiceIntent.unknown;
}

/// Arabic intent parsing for the kitchen: normalises diacritics,
/// tatweel, ة/ه, ى/ي and hamza forms, then matches Egyptian-leaning
/// phrases in a deliberate order (timer phrases before bare «كمّل»,
/// «فاضل قد إيه» before anything). This parses a transcript your
/// speech recogniser produced — it does not listen itself.
abstract final class SukoonCookingVoiceParser {
  static String normalize(String text) {
    String out = text.toLowerCase().trim();
    // Strip Arabic diacritics + tatweel.
    out = out.replaceAll(RegExp(r'[ً-ٰٟـ]'), '');
    out = out
        .replaceAll(RegExp(r'[إأآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll(RegExp(r'[؟?!.،,]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return out;
  }

  /// Ordered phrase table: earlier intents win ties. Timer-specific
  /// phrases precede the bare verbs they contain («كمّل المؤقت» is
  /// resume, not next; «شغّل المؤقت» is start, not anything else).
  static const List<(SukoonCookingVoiceIntent, List<String>)> _phrases =
      <(SukoonCookingVoiceIntent, List<String>)>[
        (
          SukoonCookingVoiceIntent.howLong,
          <String>[
            'فاضل قد ايه',
            'فاضل اد ايه',
            'كم باقي',
            'باقي قد ايه',
            'باقي اد ايه',
            'الوقت فاضل',
            'فاضل وقت',
            'امتي يخلص',
            'امتى يخلص',
          ],
        ),
        (
          SukoonCookingVoiceIntent.resume,
          <String>[
            'كمل المؤقت',
            'شغل المؤقت تاني',
            'استأنف',
            'استئناف',
            'رجع المؤقت',
            'كمل العد',
          ],
        ),
        (
          SukoonCookingVoiceIntent.startTimer,
          <String>[
            'شغل المؤقت',
            'ابدأ المؤقت',
            'ابدا المؤقت',
            'شغل التايمر',
            'ابدأ التايمر',
            'ابدا التايمر',
            'احسب الوقت',
          ],
        ),
        (
          SukoonCookingVoiceIntent.pause,
          <String>[
            'وقف المؤقت',
            'ايقاف مؤقت',
            'إيقاف مؤقت',
            'استني شويه',
            'استنى شوية',
            'وقف العد',
            'خد استراحه',
            'وقف',
            'استني',
          ],
        ),
        (
          SukoonCookingVoiceIntent.repeat,
          <String>[
            'كرر',
            'عيد الخطوه',
            'عيد',
            'قول تاني',
            'قولها تاني',
            'سمعني تاني',
            'تاني',
          ],
        ),
        (
          SukoonCookingVoiceIntent.previous,
          <String>[
            'اللي قبله',
            'الخطوه السابقه',
            'السابق',
            'السابقه',
            'ارجع',
            'رجعني',
            'قبل كده',
          ],
        ),
        (
          SukoonCookingVoiceIntent.finish,
          <String>['خلصنا', 'انتهينا', 'خلصت الوصفه', 'بالهنا', 'تمت'],
        ),
        (
          SukoonCookingVoiceIntent.currentStep,
          <String>[
            'احنا فين',
            'إحنا فين',
            'الخطوه الحاليه',
            'انا فين',
            'وصلنا لفين',
            'ايه الخطوه',
          ],
        ),
        (
          SukoonCookingVoiceIntent.next,
          <String>[
            'اللي بعده',
            'الخطوه التاليه',
            'التالي',
            'التاليه',
            'اللي بعدها',
            'كمل',
            'بعد كده',
            'الخطوه الجايه',
            'الجايه',
          ],
        ),
      ];

  static SukoonCookingVoiceCommand parse(String rawText) {
    final String normalized = normalize(rawText);
    if (normalized.isNotEmpty) {
      for (final (SukoonCookingVoiceIntent intent, List<String> phrases)
          in _phrases) {
        for (final String phrase in phrases) {
          if (normalized.contains(normalize(phrase))) {
            return SukoonCookingVoiceCommand(
              intent: intent,
              rawText: rawText,
              normalizedText: normalized,
              matchedPhrase: phrase,
            );
          }
        }
      }
    }
    return SukoonCookingVoiceCommand(
      intent: SukoonCookingVoiceIntent.unknown,
      rawText: rawText,
      normalizedText: normalized,
    );
  }
}

/// The result of applying a voice command: the new live state, what
/// to speak back, and whether anything actually changed.
@immutable
class SukoonCookingVoiceOutcome {
  const SukoonCookingVoiceOutcome({
    required this.live,
    required this.command,
    required this.spokenReplyAr,
    required this.handled,
  });

  final SukoonCookingVoiceLive live;
  final SukoonCookingVoiceCommand command;

  /// Hand this to your TTS: «الخطوة ٢ من ٤: سيّب الصوص يتسبّك…».
  final String spokenReplyAr;
  final bool handled;
}

/// Hands-free cooking session over v24 [SukoonCookingStep]s: current
/// step + its timer, next/previous/repeat by voice, a spoken reply
/// for every intent, and a hands-free flag the island can show.
/// Immutable transitions — [applyVoiceText] returns the outcome with
/// the next state inside, like the v24 cooking timer it extends.
@immutable
class SukoonCookingVoiceLive {
  const SukoonCookingVoiceLive({
    required this.id,
    required this.recipeAr,
    required this.steps,
    this.currentStepIndex = 0,
    this.stepEndsAt,
    this.pausedRemaining,
    this.isFinished = false,
    this.handsFree = true,
    this.lastIntent,
    this.repeatCount = 0,
  }) : assert(steps.length > 0, 'a recipe needs at least one step');

  final String id;
  final String recipeAr;
  final List<SukoonCookingStep> steps;
  final int currentStepIndex;
  final DateTime? stepEndsAt;
  final Duration? pausedRemaining;
  final bool isFinished;

  /// Voice control armed («بدون لمس») vs touch-only.
  final bool handsFree;

  final SukoonCookingVoiceIntent? lastIntent;

  /// How many times the cook asked «كرر» — noisy kitchen metric.
  final int repeatCount;

  bool get isPaused => pausedRemaining != null && !isFinished;
  bool get isTimerRunning => stepEndsAt != null && !isFinished;
  SukoonCookingStep get currentStep =>
      steps[currentStepIndex.clamp(0, steps.length - 1)];
  SukoonCookingStep? get nextStep =>
      currentStepIndex + 1 < steps.length ? steps[currentStepIndex + 1] : null;
  SukoonCookingStep? get previousStep =>
      currentStepIndex > 0 ? steps[currentStepIndex - 1] : null;
  bool get isLastStep => nextStep == null;
  bool get isFirstStep => currentStepIndex <= 0;

  Duration get totalDuration => steps.fold<Duration>(
    Duration.zero,
    (Duration s, SukoonCookingStep e) => s + e.duration,
  );

  Duration remainingAt(DateTime now) {
    if (isFinished) return Duration.zero;
    if (pausedRemaining != null) return pausedRemaining!;
    return stepEndsAt?.difference(now) ?? currentStep.duration;
  }

  double progressAt(DateTime now) {
    if (isFinished) return 1;
    final int total = totalDuration.inMilliseconds;
    if (total <= 0) return 0;
    final int doneBefore = steps
        .take(currentStepIndex.clamp(0, steps.length))
        .fold<int>(
          0,
          (int s, SukoonCookingStep e) => s + e.duration.inMilliseconds,
        );
    final int stepDone = (currentStep.duration - remainingAt(now))
        .inMilliseconds
        .clamp(0, currentStep.duration.inMilliseconds);
    return ((doneBefore + stepDone) / total).clamp(0.0, 1.0);
  }

  SukoonLiveUrgency urgencyAt(DateTime now) {
    if (isFinished || isPaused) return SukoonLiveUrgency.calm;
    final Duration left = remainingAt(now);
    if (left.isNegative) return SukoonLiveUrgency.overdue;
    if (left <= const Duration(minutes: 1)) return SukoonLiveUrgency.urgent;
    if (left <= const Duration(minutes: 3)) return SukoonLiveUrgency.soon;
    return SukoonLiveUrgency.calm;
  }

  String get headlineAr =>
      '$recipeAr • خطوة ${currentStepIndex + 1} من ${steps.length}';

  String timerLabelAt(DateTime now) =>
      isFinished ? 'خلصنا' : _fmtDuration(remainingAt(now));

  /// What TTS should read for the current step.
  String get spokenStepAr {
    final SukoonCookingStep step = currentStep;
    final StringBuffer out = StringBuffer(
      'الخطوة ${currentStepIndex + 1} من ${steps.length}: ${step.titleAr}',
    );
    if (step.noteAr != null) out.write('. ${step.noteAr}');
    if (step.temperatureC != null) {
      out.write('. الحرارة ${step.temperatureC} درجة');
    }
    out.write('. المؤقت ${step.durationLabelAr}');
    return out.toString();
  }

  String remainingSpokenAr(DateTime now) {
    if (isFinished) return 'الوصفة خلصت، بالهنا والشفا';
    final Duration left = remainingAt(now);
    if (left.isNegative) {
      return 'الخطوة دي خلص وقتها من ${_fmtDuration(-left)}، '
          'قول اللي بعده لما تجهز';
    }
    final int minutes = left.inMinutes;
    final int seconds = left.inSeconds % 60;
    if (minutes == 0) return 'فاضل $seconds ثانية على ${currentStep.titleAr}';
    return 'فاضل $minutes ${minutes == 1 ? 'دقيقة' : 'دقائق'}'
        '${seconds > 0 ? ' و$seconds ثانية' : ''} على ${currentStep.titleAr}';
  }

  SukoonCookingVoiceLive copyWith({
    int? currentStepIndex,
    DateTime? stepEndsAt,
    Duration? pausedRemaining,
    bool? isFinished,
    bool? handsFree,
    SukoonCookingVoiceIntent? lastIntent,
    int? repeatCount,
    bool clearEndsAt = false,
    bool clearPaused = false,
  }) => SukoonCookingVoiceLive(
    id: id,
    recipeAr: recipeAr,
    steps: steps,
    currentStepIndex: currentStepIndex ?? this.currentStepIndex,
    stepEndsAt: clearEndsAt ? null : (stepEndsAt ?? this.stepEndsAt),
    pausedRemaining: clearPaused
        ? null
        : (pausedRemaining ?? this.pausedRemaining),
    isFinished: isFinished ?? this.isFinished,
    handsFree: handsFree ?? this.handsFree,
    lastIntent: lastIntent ?? this.lastIntent,
    repeatCount: repeatCount ?? this.repeatCount,
  );

  SukoonCookingVoiceLive startedAt(DateTime now) => copyWith(
    stepEndsAt: now.add(currentStep.duration),
    clearPaused: true,
    isFinished: false,
  );

  SukoonCookingVoiceLive _goToStep(int index, DateTime now) {
    final int clamped = index.clamp(0, steps.length - 1);
    return copyWith(
      currentStepIndex: clamped,
      stepEndsAt: now.add(steps[clamped].duration),
      clearPaused: true,
      isFinished: false,
    );
  }

  /// Applies a parsed [command] at [now]. Unknown intents change
  /// nothing but still answer politely with the options.
  SukoonCookingVoiceOutcome applyCommand(
    SukoonCookingVoiceCommand command,
    DateTime now,
  ) {
    SukoonCookingVoiceOutcome outcome(
      SukoonCookingVoiceLive live,
      String reply,
      bool handled,
    ) => SukoonCookingVoiceOutcome(
      live: live.copyWith(lastIntent: command.intent),
      command: command,
      spokenReplyAr: reply,
      handled: handled,
    );

    switch (command.intent) {
      case SukoonCookingVoiceIntent.next:
        if (isFinished)
          return outcome(this, 'الوصفة خلصت أصلًا، بالهنا والشفا', false);
        if (isLastStep) {
          return outcome(
            copyWith(isFinished: true, clearEndsAt: true, clearPaused: true),
            'دي كانت آخر خطوة. بالهنا والشفا!',
            true,
          );
        }
        final SukoonCookingVoiceLive next = _goToStep(
          currentStepIndex + 1,
          now,
        );
        return outcome(next, next.spokenStepAr, true);
      case SukoonCookingVoiceIntent.previous:
        if (isFirstStep) {
          return outcome(this, 'إحنا في أول خطوة أصلًا. $spokenStepAr', false);
        }
        final SukoonCookingVoiceLive prev = _goToStep(
          currentStepIndex - 1,
          now,
        );
        return outcome(prev, prev.spokenStepAr, true);
      case SukoonCookingVoiceIntent.repeat:
        return outcome(
          copyWith(repeatCount: repeatCount + 1),
          spokenStepAr,
          true,
        );
      case SukoonCookingVoiceIntent.pause:
        if (isFinished || isPaused) {
          return outcome(this, 'المؤقت واقف أصلًا', false);
        }
        return outcome(
          copyWith(pausedRemaining: remainingAt(now), clearEndsAt: true),
          'وقفنا المؤقت. قول كمّل المؤقت لما تجهز',
          true,
        );
      case SukoonCookingVoiceIntent.resume:
        if (pausedRemaining == null) {
          return outcome(this, 'المؤقت شغال أصلًا', false);
        }
        return outcome(
          copyWith(stepEndsAt: now.add(pausedRemaining!), clearPaused: true),
          'كمّلنا العد. ${remainingSpokenAr(now)}',
          true,
        );
      case SukoonCookingVoiceIntent.startTimer:
        if (isFinished) return outcome(this, 'الوصفة خلصت أصلًا', false);
        final SukoonCookingVoiceLive started = startedAt(now);
        return outcome(
          started,
          'شغّلت مؤقت ${currentStep.titleAr}: ${currentStep.durationLabelAr}',
          true,
        );
      case SukoonCookingVoiceIntent.howLong:
        return outcome(this, remainingSpokenAr(now), true);
      case SukoonCookingVoiceIntent.currentStep:
        return outcome(this, '$spokenStepAr. ${remainingSpokenAr(now)}', true);
      case SukoonCookingVoiceIntent.finish:
        return outcome(
          copyWith(isFinished: true, clearEndsAt: true, clearPaused: true),
          'تمام، خلصنا $recipeAr. بالهنا والشفا!',
          true,
        );
      case SukoonCookingVoiceIntent.unknown:
        return outcome(
          this,
          'معلش ما فهمتش. قول: اللي بعده، كرر، فاضل قد إيه، أو وقّف المؤقت',
          false,
        );
    }
  }

  /// Parse + apply in one call, for a recogniser transcript.
  SukoonCookingVoiceOutcome applyVoiceText(String transcript, DateTime now) =>
      applyCommand(SukoonCookingVoiceParser.parse(transcript), now);

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'recipeAr': recipeAr,
    'steps': steps.map((SukoonCookingStep s) => s.toJson()).toList(),
    'currentStepIndex': currentStepIndex,
    'stepEndsAt': stepEndsAt?.toIso8601String(),
    'pausedRemainingSeconds': pausedRemaining?.inSeconds,
    'isFinished': isFinished,
    'handsFree': handsFree,
    'lastIntent': lastIntent?.name,
    'repeatCount': repeatCount,
  };

  factory SukoonCookingVoiceLive.fromJson(Map<String, Object?> json) {
    final List<SukoonCookingStep> steps =
        ((json['steps'] as List<Object?>?) ?? const <Object?>[])
            .whereType<Map<Object?, Object?>>()
            .map(
              (Map<Object?, Object?> s) =>
                  SukoonCookingStep.fromJson(s.cast<String, Object?>()),
            )
            .toList(growable: false);
    return SukoonCookingVoiceLive(
      id: json['id'] as String? ?? '',
      recipeAr: json['recipeAr'] as String? ?? 'وصفة',
      steps: steps.isEmpty
          ? const <SukoonCookingStep>[
              SukoonCookingStep(
                titleAr: 'خطوة',
                duration: Duration(minutes: 5),
              ),
            ]
          : steps,
      currentStepIndex: (json['currentStepIndex'] as num?)?.toInt() ?? 0,
      stepEndsAt: DateTime.tryParse(json['stepEndsAt'] as String? ?? ''),
      pausedRemaining: json['pausedRemainingSeconds'] == null
          ? null
          : Duration(seconds: (json['pausedRemainingSeconds'] as num).toInt()),
      isFinished: json['isFinished'] as bool? ?? false,
      handsFree: json['handsFree'] as bool? ?? true,
      lastIntent: SukoonCookingVoiceIntent.values
          .where((SukoonCookingVoiceIntent i) => i.name == json['lastIntent'])
          .firstOrNull,
      repeatCount: (json['repeatCount'] as num?)?.toInt() ?? 0,
    );
  }

  /// SIMULATED demo recipe, simmering step with ~7 minutes left.
  factory SukoonCookingVoiceLive.sample(DateTime now) => SukoonCookingVoiceLive(
    id: 'voice-recipe-1',
    recipeAr: 'مكرونة بالصوص الأحمر',
    steps: const <SukoonCookingStep>[
      SukoonCookingStep(
        titleAr: 'اسلق المكرونة',
        duration: Duration(minutes: 9),
        noteAr: 'ملح في المية، وسيّب كبشة من مية السلق',
      ),
      SukoonCookingStep(
        titleAr: 'سيّب الصوص يتسبّك',
        duration: Duration(minutes: 12),
        noteAr: 'نار هادية وقلّب كل شوية',
        temperatureC: 160,
      ),
      SukoonCookingStep(
        titleAr: 'اخلط وسيّبها ترتاح',
        duration: Duration(minutes: 3),
        noteAr: 'رشة ريحان على الوش',
      ),
    ],
    currentStepIndex: 1,
    stepEndsAt: now.add(const Duration(minutes: 7, seconds: 24)),
  );
}

/// Compact cooking pill: step + countdown + hands-free mark.
class SukoonCookingVoicePill extends StatelessWidget {
  const SukoonCookingVoicePill({
    super.key,
    required this.cooking,
    this.now,
    this.onTap,
  });

  final SukoonCookingVoiceLive cooking;
  final DateTime? now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final DateTime at = now ?? DateTime.now();
    return _livePill(
      icon: Icons.soup_kitchen_rounded,
      labelAr: cooking.isFinished
          ? '${cooking.recipeAr} خلصت'
          : '${cooking.currentStep.titleAr} • '
                'خطوة ${cooking.currentStepIndex + 1}/${cooking.steps.length}',
      trailing: cooking.timerLabelAt(at),
      trailingColor: cooking.urgencyAt(at).color,
      onTap: onTap,
    );
  }
}

/// Expanded cooking island card: current step, timer, next step,
/// hands-free state, and touch fallbacks for prev/repeat/next.
class SukoonCookingVoiceCard extends StatelessWidget {
  const SukoonCookingVoiceCard({
    super.key,
    required this.cooking,
    this.now,
    this.onPrevious,
    this.onRepeat,
    this.onNext,
  });

  final SukoonCookingVoiceLive cooking;
  final DateTime? now;
  final VoidCallback? onPrevious;
  final VoidCallback? onRepeat;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final DateTime at = now ?? DateTime.now();
    final SukoonCookingVoiceLive c = cooking;
    return _IslandShell(
      semanticLabelAr: c.headlineAr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _liveHeader(
            icon: Icons.soup_kitchen_rounded,
            labelAr: c.recipeAr,
            trailingAr: c.handsFree ? 'بدون لمس' : 'باللمس',
            trailingColor: c.handsFree ? _gold : _sage,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _txt(
                      'خطوة ${c.currentStepIndex + 1} من ${c.steps.length}',
                      12,
                      FontWeight.w700,
                      _gold,
                    ),
                    const SizedBox(height: 2),
                    _txt(
                      c.currentStep.titleAr,
                      18,
                      FontWeight.w800,
                      _ivory,
                      height: 1.3,
                    ),
                    if (c.currentStep.noteAr != null) ...<Widget>[
                      const SizedBox(height: 2),
                      _txt(
                        c.currentStep.noteAr!,
                        12.5,
                        FontWeight.w500,
                        _ivory.withValues(alpha: 0.68),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  _txt(
                    c.timerLabelAt(at),
                    24,
                    FontWeight.w800,
                    c.urgencyAt(at).color,
                    height: 1.1,
                  ),
                  _txt(
                    c.isFinished
                        ? 'بالهنا والشفا'
                        : c.isPaused
                        ? 'المؤقت واقف'
                        : 'المتبقي',
                    11.5,
                    FontWeight.w600,
                    _ivory.withValues(alpha: 0.60),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Hairline(progress: c.progressAt(at), color: c.urgencyAt(at).color),
          if (c.nextStep != null) ...<Widget>[
            const SizedBox(height: 9),
            Row(
              children: <Widget>[
                Icon(Icons.skip_next_rounded, size: 15, color: _sage),
                const SizedBox(width: 5),
                Expanded(
                  child: _txt(
                    'اللي بعده: ${c.nextStep!.titleAr} '
                    '(${c.nextStep!.durationLabelAr})',
                    12.5,
                    FontWeight.w600,
                    _ivory.withValues(alpha: 0.72),
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _voiceButton(Icons.skip_previous_rounded, 'السابق', onPrevious),
              const SizedBox(width: 9),
              _voiceButton(Icons.replay_rounded, 'كرر', onRepeat),
              const SizedBox(width: 9),
              _voiceButton(
                Icons.skip_next_rounded,
                c.isLastStep ? 'خلصنا' : 'اللي بعده',
                onNext,
                filled: true,
              ),
              const Spacer(),
              Icon(
                c.handsFree ? Icons.mic_rounded : Icons.mic_off_rounded,
                size: 17,
                color: c.handsFree ? _gold : _ivory.withValues(alpha: 0.4),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: _txt(
                  c.lastIntent == null
                      ? 'قول: اللي بعده'
                      : 'آخر أمر: ${c.lastIntent!.labelAr}',
                  11.5,
                  FontWeight.w600,
                  _ivory.withValues(alpha: 0.62),
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _voiceButton(
    IconData icon,
    String label,
    VoidCallback? onTap, {
    bool filled = false,
  }) {
    final Widget body = Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: filled ? _gold : _gold.withValues(alpha: 0.16),
        borderRadius: filled ? _petal(15) : BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 17, color: filled ? _island : _gold),
          const SizedBox(width: 5),
          _txt(
            label,
            12.5,
            FontWeight.w800,
            filled ? _island : _gold,
            height: 1.1,
          ),
        ],
      ),
    );
    return onTap == null ? body : GestureDetector(onTap: onTap, child: body);
  }
}
