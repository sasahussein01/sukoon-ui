// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v24 — music depth II: translated lyrics, duet singing,
/// and smart playlists that learn from your skips.
///
/// * [SukoonLyricTranslation] + [SukoonBilingualLyricsView]: a whole
///   per-line translation track (language, coverage, JSON) shown under
///   the sung line, with a quiet toggle and karaoke word highlighting
///   from the v23 sync engine.
/// * [SukoonDuetLyricsView] + [SukoonDuetScorer]: two singers
///   («أنت» / «شريكك») on opposite sides, a turn indicator, and pure,
///   testable tap scoring — perfect / good / miss, combo, Arabic grade.
/// * [SukoonSkipLearner] + [SukoonSkipAwarePlaylistGenerator] +
///   [SukoonSkipLearningPanel]: skip / complete / like signals with
///   time decay per track, artist, mood and hour; penalty scores with
///   plain-Arabic reasons re-rank the v23 smart playlist.
///
/// Honesty: nothing here plays audio, translates, or persists by
/// itself. Feed positions from your player, supply translations you
/// have the rights to show, and store [SukoonSkipLearner.encode]
/// wherever your app keeps preferences. Sample data is simulated.
///
/// Calm frosted glass, black island, petal corners, one gold seed,
/// Arabic RTL first, **no glow anywhere**.
library;

import 'dart:convert' show jsonDecode, jsonEncode;
import 'dart:math' show max, min, pow;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';

import '../v23/sukoon_music_v23.dart';

// ---------------------------------------------------------------------------
// Shared calm-glass chrome (file-local, mirrors the v20–v23 palette)
// ---------------------------------------------------------------------------

const Color _gold = Color(0xFFC9A86A);
const Color _deep = Color(0xFF3E5C48);
const Color _clay = Color(0xFF8C4A3C);
const Color _island = Color(0xFF0B0F0C);
const Color _ivory = Color(0xFFF4F1E6);
const Color _inkDark = Color(0xFF15231A);

TextStyle _style(double size, FontWeight w, Color c, {double height = 1.4}) =>
    TextStyle(
      fontFamilyFallback: const <String>[
        'packages/sukoon_ui/SukoonArabic',
        'SukoonArabic',
      ],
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
}) => Text(
  text,
  textAlign: align,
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
    return ClipRRect(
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

/// Black island pill with the gold seed: every v24 header rests here.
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
        _txt(label, 13.5, FontWeight.w700, _ivory, height: 1.1),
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
    final Color fg = filled ? _inkDark : ink.withValues(alpha: 0.78);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: filled ? _gold : ink.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: filled ? _gold : ink.withValues(alpha: 0.14),
          ),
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
      ),
    );
  }
}

/// Flat hairline progress: gold fill on a quiet track, never glowing.
class _Hairline extends StatelessWidget {
  const _Hairline({required this.progress, this.dark = true});

  final double progress;
  final bool dark;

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
              widthFactor: progress.clamp(0.0, 1.0),
              child: const ColoredBox(color: _gold),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Synced lyrics translation — model
// ---------------------------------------------------------------------------

/// A whole translation track for one song: the translated text of each
/// lyric line, aligned by line index with the original
/// [SukoonLyricLine] list, plus the language it is in.
///
/// Sparse on purpose: untranslated lines are simply absent from
/// [lines], so a half-finished fan translation still works and
/// [coverageOf] can say honestly how much is translated. Build one
/// from a map, lift the inline `translation` fields of v23 lines with
/// [SukoonLyricTranslation.fromLines], or round-trip it through JSON.
@immutable
class SukoonLyricTranslation {
  SukoonLyricTranslation({
    required this.languageCode,
    required this.languageLabelAr,
    Map<int, String> lines = const <int, String>{},
    this.translatorNote,
  }) : lines = Map<int, String>.unmodifiable(<int, String>{
         for (final MapEntry<int, String> e in lines.entries)
           if (e.key >= 0 && e.value.trim().isNotEmpty) e.key: e.value.trim(),
       });

  /// BCP-47-ish code of the translation language: `'ar'`, `'en'`, …
  final String languageCode;

  /// Arabic display name of that language: «العربية», «الإنجليزية».
  final String languageLabelAr;

  /// Line index → translated text. Only translated lines are present.
  final Map<int, String> lines;

  /// Optional credit / note, e.g. «ترجمة فريق سكون».
  final String? translatorNote;

  /// Whether the translation reads right-to-left (Arabic, Hebrew, …).
  bool get isRtl => const <String>{
    'ar',
    'he',
    'fa',
    'ur',
  }.contains(languageCode.toLowerCase().split('-').first);

  TextDirection get textDirection =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;

  bool hasLine(int index) => lines.containsKey(index);

  /// Translated text for line [index], or null when untranslated.
  String? textFor(int index) => lines[index];

  int get translatedCount => lines.length;
  bool get isEmpty => lines.isEmpty;

  /// 0–1 share of [totalLines] that carries a translation.
  double coverageOf(int totalLines) =>
      totalLines <= 0 ? 0 : (translatedCount / totalLines).clamp(0.0, 1.0);

  /// «مترجم ٥ من ٦ أسطر» style label (western digits, scans fast).
  String coverageLabelAr(int totalLines) =>
      'مترجم $translatedCount من $totalLines أسطر';

  /// Lifts the inline [SukoonLyricLine.translation] fields of v23
  /// lines into a track, so existing bilingual data upgrades in place.
  factory SukoonLyricTranslation.fromLines(
    List<SukoonLyricLine> source, {
    required String languageCode,
    required String languageLabelAr,
    String? translatorNote,
  }) => SukoonLyricTranslation(
    languageCode: languageCode,
    languageLabelAr: languageLabelAr,
    translatorNote: translatorNote,
    lines: <int, String>{
      for (int i = 0; i < source.length; i++)
        if (source[i].hasTranslation) i: source[i].translation!,
    },
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'languageCode': languageCode,
    'languageLabelAr': languageLabelAr,
    if (translatorNote != null) 'translatorNote': translatorNote,
    'lines': <String, String>{
      for (final MapEntry<int, String> e in lines.entries) '${e.key}': e.value,
    },
  };

  factory SukoonLyricTranslation.fromJson(Map<String, Object?> json) {
    final Object? raw = json['lines'];
    final Map<int, String> parsed = <int, String>{};
    if (raw is Map) {
      raw.forEach((Object? k, Object? v) {
        final int? index = int.tryParse('$k');
        if (index != null && v is String) parsed[index] = v;
      });
    }
    return SukoonLyricTranslation(
      languageCode: json['languageCode'] as String? ?? 'ar',
      languageLabelAr: json['languageLabelAr'] as String? ?? 'العربية',
      translatorNote: json['translatorNote'] as String?,
      lines: parsed,
    );
  }

  /// SIMULATED sample: English rendering of [SukoonLyricLine.samples].
  static SukoonLyricTranslation get sampleEnglish =>
      SukoonLyricTranslation.fromLines(
        SukoonLyricLine.samples,
        languageCode: 'en',
        languageLabelAr: 'الإنجليزية',
        translatorNote: 'ترجمة تجريبية',
      );
}

// ---------------------------------------------------------------------------
// Bilingual lyrics — glass view
// ---------------------------------------------------------------------------

/// Frosted-glass bilingual lyrics: the current line large with
/// karaoke word highlighting, its translation resting directly under
/// it, and the neighbouring lines quiet above and below. The header
/// island carries the translation toggle («الترجمة») and coverage is
/// stated honestly («مترجم ٥ من ٦»). Drive [position] from your
/// player; tapping a line calls [onLineTap] so you can seek.
class SukoonBilingualLyricsView extends StatefulWidget {
  const SukoonBilingualLyricsView({
    super.key,
    this.lines = SukoonLyricLine.samples,
    this.translation,
    required this.position,
    this.trackDuration,
    this.isPlaying = true,
    this.initiallyShowTranslation = true,
    this.dark = true,
    this.height = 320,
    this.onLineTap,
    this.onTranslationToggled,
  });

  final List<SukoonLyricLine> lines;

  /// Translation track aligned with [lines]; null falls back to each
  /// line's inline [SukoonLyricLine.translation].
  final SukoonLyricTranslation? translation;
  final Duration position;
  final Duration? trackDuration;

  /// When false the header seed rests (dimmed) — a quiet paused cue.
  final bool isPlaying;
  final bool initiallyShowTranslation;
  final bool dark;
  final double height;
  final void Function(SukoonLyricLine line, int index)? onLineTap;
  final void Function(bool showing)? onTranslationToggled;

  @override
  State<SukoonBilingualLyricsView> createState() =>
      _SukoonBilingualLyricsViewState();
}

class _SukoonBilingualLyricsViewState extends State<SukoonBilingualLyricsView> {
  late bool _show = widget.initiallyShowTranslation;

  SukoonLyricTranslation get _track =>
      widget.translation ??
      SukoonLyricTranslation.fromLines(
        widget.lines,
        languageCode: 'en',
        languageLabelAr: 'الإنجليزية',
      );

  void _toggle() {
    setState(() => _show = !_show);
    widget.onTranslationToggled?.call(_show);
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    final Color ink = dark ? _ivory : _inkDark;
    final SukoonLyricsSync sync = SukoonLyricsSync(
      widget.lines,
      trackDuration: widget.trackDuration,
    );
    final SukoonKaraokeProgress karaoke = sync.karaokeAt(widget.position);
    final int active = karaoke.lineIndex;
    final SukoonLyricTranslation track = _track;
    // A calm window around the active line keeps the card centred
    // and screenshot-stable; before the first line, the opening.
    final int centre = active < 0 ? 0 : active;
    final int from = max(0, min(centre - 2, max(0, sync.length - 5)));
    final int to = min(sync.length, from + 5);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: _Glass(
        dark: dark,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                _Island(
                  'كلمات وترجمتها • ${track.translatedCount}/${sync.length}',
                  dimSeed: !widget.isPlaying,
                ),
                const Spacer(),
                _Chip(
                  label: 'الترجمة • ${track.languageLabelAr}',
                  icon: Icons.translate_rounded,
                  filled: _show,
                  dark: dark,
                  onTap: _toggle,
                ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: widget.height,
              child: sync.isEmpty
                  ? Center(
                      child: _txt(
                        'لا كلمات لهذه الأغنية بعد',
                        15,
                        FontWeight.w500,
                        ink.withValues(alpha: 0.55),
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (int i = from; i < to; i++) ...<Widget>[
                          _row(sync, i, active, karaoke, track, ink),
                          if (i < to - 1) const SizedBox(height: 14),
                        ],
                      ],
                    ),
            ),
            _Hairline(progress: karaoke.lineProgress, dark: dark),
          ],
        ),
      ),
    );
  }

  Widget _row(
    SukoonLyricsSync sync,
    int index,
    int active,
    SukoonKaraokeProgress karaoke,
    SukoonLyricTranslation track,
    Color ink,
  ) {
    final SukoonLyricLine line = sync.lines[index];
    final bool isActive = index == active;
    final String? translated = track.textFor(index) ?? line.translation;
    final int distance = active < 0 ? index : (index - active).abs();
    final double fade = isActive ? 1 : (distance == 1 ? 0.52 : 0.3);
    return GestureDetector(
      onTap: () => widget.onLineTap?.call(line, index),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (isActive)
            _karaokeText(line, karaoke, ink)
          else
            _txt(
              line.text,
              16.5,
              FontWeight.w600,
              ink.withValues(alpha: fade),
              align: TextAlign.center,
              height: 1.45,
            ),
          if (_show && translated != null) ...<Widget>[
            const SizedBox(height: 3),
            Directionality(
              textDirection: track.textDirection,
              child: _txt(
                translated,
                isActive ? 14.5 : 12.5,
                isActive ? FontWeight.w600 : FontWeight.w500,
                (isActive ? _gold : ink).withValues(
                  alpha: isActive ? 0.95 : fade * 0.85,
                ),
                align: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Active line: sung words ivory, current word gold, rest resting.
  Widget _karaokeText(
    SukoonLyricLine line,
    SukoonKaraokeProgress karaoke,
    Color ink,
  ) {
    final List<String> words = line.words;
    if (words.isEmpty) {
      return _txt(
        line.text,
        21,
        FontWeight.w800,
        ink,
        align: TextAlign.center,
        height: 1.45,
      );
    }
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        children: <InlineSpan>[
          for (int w = 0; w < words.length; w++) ...<InlineSpan>[
            TextSpan(
              text: words[w],
              style: _style(
                21,
                FontWeight.w800,
                w < karaoke.wordIndex
                    ? ink
                    : w == karaoke.wordIndex
                    ? _gold
                    : ink.withValues(alpha: 0.38),
                height: 1.45,
              ),
            ),
            if (w < words.length - 1) const TextSpan(text: ' '),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Duet mode — singers, lines, pure tap scoring
// ---------------------------------------------------------------------------

/// Who sings a duet line. [you] rests on the start side (right in
/// RTL), [partner] on the opposite side, [together] in the middle.
enum SukoonDuetSinger {
  you('أنت'),
  partner('شريكك'),
  together('معًا');

  const SukoonDuetSinger(this.labelAr);

  final String labelAr;
}

/// One duet line: a v23-style timed line plus whose turn it is.
@immutable
class SukoonDuetLine {
  const SukoonDuetLine({
    required this.time,
    required this.text,
    required this.singer,
    this.endTime,
  });

  final Duration time;
  final String text;
  final SukoonDuetSinger singer;
  final Duration? endTime;

  SukoonLyricLine toLyricLine() =>
      SukoonLyricLine(time: time, text: text, endTime: endTime);

  /// SIMULATED sample duet (original lines written for the demo),
  /// alternating turns and landing together on the last line.
  static final List<SukoonDuetLine> samples =
      <(int, String, SukoonDuetSinger)>[
            (0, 'أفتحُ بابَ الصباحِ على مهل', SukoonDuetSinger.you),
            (8, 'وأنا أُكملُ لحنَكَ من حيثُ وصل', SukoonDuetSinger.partner),
            (16, 'نمشي معًا والطريقُ يضيءُ بنا', SukoonDuetSinger.you),
            (24, 'والقلبُ يعرفُ إيقاعَ قلبِك', SukoonDuetSinger.partner),
            (32, 'يا سكونُ اجمعْ صوتَينا في أغنية', SukoonDuetSinger.together),
            (40, 'تبقى على البالِ مهما طالَ الليل', SukoonDuetSinger.together),
          ]
          .map(
            ((int, String, SukoonDuetSinger) e) => SukoonDuetLine(
              time: Duration(seconds: e.$1),
              text: e.$2,
              singer: e.$3,
            ),
          )
          .toList();
}

/// How a timing tap landed. Windows live on [SukoonDuetScorer].
enum SukoonTapJudgement {
  perfect('مثالي', 300),
  good('جيد', 100),
  miss('فات', 0);

  const SukoonTapJudgement(this.labelAr, this.points);

  final String labelAr;

  /// Base points before the combo bonus.
  final int points;
}

/// The judged outcome of one tap (or one line that slipped by).
@immutable
class SukoonDuetTapResult {
  const SukoonDuetTapResult({
    required this.lineIndex,
    required this.singer,
    required this.offset,
    required this.judgement,
    required this.points,
    required this.comboAfter,
  });

  final int lineIndex;
  final SukoonDuetSinger singer;

  /// Tap time minus line time: negative = early, positive = late.
  final Duration offset;
  final SukoonTapJudgement judgement;

  /// Points actually awarded (base + combo bonus).
  final int points;

  /// Consecutive non-miss taps after this one (0 after a miss).
  final int comboAfter;

  bool get wasEarly => offset.isNegative;
  bool get isMiss => judgement == SukoonTapJudgement.miss;

  /// «مثالي • قبل الموعد بقليل» style feedback for the score strip.
  String get feedbackAr {
    if (isMiss) return 'فات السطر';
    final int ms = offset.inMilliseconds.abs();
    if (ms < 40) return '${judgement.labelAr} • على الموعد تمامًا';
    return '${judgement.labelAr} • ${wasEarly ? 'مبكر' : 'متأخر'} $ms مللي ثانية';
  }
}

/// Aggregated duet score with an Arabic grade. Pure value object.
@immutable
class SukoonDuetScore {
  const SukoonDuetScore({
    required this.perfectCount,
    required this.goodCount,
    required this.missCount,
    required this.maxCombo,
    required this.totalPoints,
  });

  final int perfectCount;
  final int goodCount;
  final int missCount;
  final int maxCombo;
  final int totalPoints;

  int get judgedCount => perfectCount + goodCount + missCount;

  /// Weighted accuracy 0–1 (perfect = 1, good = 0.5, miss = 0).
  double get accuracy =>
      judgedCount == 0 ? 0 : (perfectCount + goodCount * 0.5) / judgedCount;

  int get accuracyPercent => (accuracy * 100).round();

  /// «أسطوري / ممتاز / جيد جدًا / جيد / حاول مجددًا».
  String get gradeAr {
    if (judgedCount == 0) return 'لسه ما بدأنا';
    final double a = accuracy;
    if (a >= 0.95) return 'أسطوري';
    if (a >= 0.85) return 'ممتاز';
    if (a >= 0.7) return 'جيد جدًا';
    if (a >= 0.5) return 'جيد';
    return 'حاول مجددًا';
  }

  String get summaryAr =>
      '$totalPoints نقطة • دقة $accuracyPercent٪ • $gradeAr';

  static const SukoonDuetScore empty = SukoonDuetScore(
    perfectCount: 0,
    goodCount: 0,
    missCount: 0,
    maxCombo: 0,
    totalPoints: 0,
  );
}

/// Pure duet tap scorer: feed it tap offsets, read back judgements,
/// combo and grade. No clocks, no widgets — fully unit-testable.
///
/// A tap within [perfectWindow] of the line start is perfect, within
/// [goodWindow] is good, anything else (or a line nobody tapped,
/// via [expireLines]) is a miss and breaks the combo. Every 4 combo
/// steps add a small flat bonus, capped so timing stays king.
class SukoonDuetScorer {
  SukoonDuetScorer({
    this.perfectWindow = const Duration(milliseconds: 120),
    this.goodWindow = const Duration(milliseconds: 300),
  }) : assert(perfectWindow <= goodWindow);

  final Duration perfectWindow;
  final Duration goodWindow;

  final List<SukoonDuetTapResult> _results = <SukoonDuetTapResult>[];
  final Set<int> _judgedLines = <int>{};
  int _combo = 0;
  int _maxCombo = 0;
  int _totalPoints = 0;

  List<SukoonDuetTapResult> get results =>
      List<SukoonDuetTapResult>.unmodifiable(_results);
  SukoonDuetTapResult? get lastResult =>
      _results.isEmpty ? null : _results.last;
  int get combo => _combo;
  int get maxCombo => _maxCombo;
  int get totalPoints => _totalPoints;
  bool isJudged(int lineIndex) => _judgedLines.contains(lineIndex);

  /// Judgement for a raw [offset] (tap − line start), no side effects.
  SukoonTapJudgement judgeOffset(Duration offset) {
    final int ms = offset.inMilliseconds.abs();
    if (ms <= perfectWindow.inMilliseconds) {
      return SukoonTapJudgement.perfect;
    }
    if (ms <= goodWindow.inMilliseconds) return SukoonTapJudgement.good;
    return SukoonTapJudgement.miss;
  }

  /// Records a tap on line [lineIndex] sung by [singer], [offset]
  /// from the line's start. Returns null when the line was already
  /// judged (double-taps never double-count).
  SukoonDuetTapResult? recordTap({
    required int lineIndex,
    required SukoonDuetSinger singer,
    required Duration offset,
  }) {
    if (!_judgedLines.add(lineIndex)) return null;
    final SukoonTapJudgement judgement = judgeOffset(offset);
    return _apply(lineIndex, singer, offset, judgement);
  }

  /// Marks every unjudged line whose good window has fully passed at
  /// [position] as a miss. Returns how many lines expired.
  int expireLines(List<SukoonDuetLine> lines, Duration position) {
    int expired = 0;
    for (int i = 0; i < lines.length; i++) {
      if (_judgedLines.contains(i)) continue;
      if (position > lines[i].time + goodWindow) {
        _judgedLines.add(i);
        _apply(
          i,
          lines[i].singer,
          position - lines[i].time,
          SukoonTapJudgement.miss,
        );
        expired++;
      }
    }
    return expired;
  }

  SukoonDuetTapResult _apply(
    int lineIndex,
    SukoonDuetSinger singer,
    Duration offset,
    SukoonTapJudgement judgement,
  ) {
    if (judgement == SukoonTapJudgement.miss) {
      _combo = 0;
    } else {
      _combo++;
      _maxCombo = max(_maxCombo, _combo);
    }
    final int bonus = judgement == SukoonTapJudgement.miss
        ? 0
        : min(50, (_combo ~/ 4) * 10);
    final int points = judgement.points + bonus;
    _totalPoints += points;
    final SukoonDuetTapResult result = SukoonDuetTapResult(
      lineIndex: lineIndex,
      singer: singer,
      offset: offset,
      judgement: judgement,
      points: points,
      comboAfter: _combo,
    );
    _results.add(result);
    return result;
  }

  SukoonDuetScore get score => _scoreOf(_results);

  /// Score for one singer's lines only («أنت» vs «شريكك» bragging).
  SukoonDuetScore scoreFor(SukoonDuetSinger singer) =>
      _scoreOf(_results.where((SukoonDuetTapResult r) => r.singer == singer));

  SukoonDuetScore _scoreOf(Iterable<SukoonDuetTapResult> rs) {
    int perfect = 0;
    int good = 0;
    int miss = 0;
    int points = 0;
    for (final SukoonDuetTapResult r in rs) {
      switch (r.judgement) {
        case SukoonTapJudgement.perfect:
          perfect++;
        case SukoonTapJudgement.good:
          good++;
        case SukoonTapJudgement.miss:
          miss++;
      }
      points += r.points;
    }
    return SukoonDuetScore(
      perfectCount: perfect,
      goodCount: good,
      missCount: miss,
      maxCombo: _maxCombo,
      totalPoints: points,
    );
  }

  void reset() {
    _results.clear();
    _judgedLines.clear();
    _combo = 0;
    _maxCombo = 0;
    _totalPoints = 0;
  }
}

// ---------------------------------------------------------------------------
// Duet mode — glass view
// ---------------------------------------------------------------------------

/// Frosted-glass duet lyrics: your lines rest on the start side in
/// deep green, your partner's opposite in clay, shared lines centred
/// in gold tint. The black island announces whose turn it is, and
/// the big petal button judges your tap against the nearest line
/// start through [SukoonDuetScorer] (yours, or one kept inside).
/// Drive [position] from your player; untapped lines expire into
/// misses as playback passes them. Nothing here plays audio itself.
class SukoonDuetLyricsView extends StatefulWidget {
  const SukoonDuetLyricsView({
    super.key,
    this.lines,
    required this.position,
    this.scorer,
    this.youName = 'أنت',
    this.partnerName = 'شريكك',
    this.dark = true,
    this.height = 310,
    this.onTapJudged,
  });

  /// Defaults to [SukoonDuetLine.samples] when null.
  final List<SukoonDuetLine>? lines;
  final Duration position;

  /// External scorer (share it with a results screen); when null the
  /// view keeps its own.
  final SukoonDuetScorer? scorer;
  final String youName;
  final String partnerName;
  final bool dark;
  final double height;
  final void Function(SukoonDuetTapResult result)? onTapJudged;

  @override
  State<SukoonDuetLyricsView> createState() => _SukoonDuetLyricsViewState();
}

class _SukoonDuetLyricsViewState extends State<SukoonDuetLyricsView> {
  late SukoonDuetScorer _scorer = widget.scorer ?? SukoonDuetScorer();

  List<SukoonDuetLine> get _lines => widget.lines ?? SukoonDuetLine.samples;

  @override
  void didUpdateWidget(SukoonDuetLyricsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scorer != null && !identical(widget.scorer, _scorer)) {
      _scorer = widget.scorer!;
    }
    if (widget.position != oldWidget.position) {
      _scorer.expireLines(_lines, widget.position);
    }
  }

  String _nameOf(SukoonDuetSinger singer) => switch (singer) {
    SukoonDuetSinger.you => widget.youName,
    SukoonDuetSinger.partner => widget.partnerName,
    SukoonDuetSinger.together => 'معًا',
  };

  Color _colorOf(SukoonDuetSinger singer) => switch (singer) {
    SukoonDuetSinger.you => _deep,
    SukoonDuetSinger.partner => _clay,
    SukoonDuetSinger.together => _gold,
  };

  void _tap() {
    int best = -1;
    int bestMs = 1 << 62;
    for (int i = 0; i < _lines.length; i++) {
      if (_scorer.isJudged(i)) continue;
      final int ms = (widget.position - _lines[i].time).inMilliseconds.abs();
      if (ms < bestMs) {
        bestMs = ms;
        best = i;
      }
    }
    if (best < 0) return;
    final SukoonDuetTapResult? result = _scorer.recordTap(
      lineIndex: best,
      singer: _lines[best].singer,
      offset: widget.position - _lines[best].time,
    );
    if (result != null) {
      setState(() {});
      widget.onTapJudged?.call(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    final Color ink = dark ? _ivory : _inkDark;
    final SukoonLyricsSync sync = SukoonLyricsSync(
      _lines.map((SukoonDuetLine l) => l.toLyricLine()).toList(),
    );
    final int active = sync.activeIndexAt(widget.position);
    final SukoonDuetSinger? turn = active >= 0 && active < _lines.length
        ? _lines[active].singer
        : null;
    final SukoonDuetScore score = _scorer.score;
    final SukoonDuetTapResult? last = _scorer.lastResult;
    final int centre = active < 0 ? 0 : active;
    final int from = max(0, min(centre - 2, max(0, _lines.length - 5)));
    final int to = min(_lines.length, from + 5);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: _Glass(
        dark: dark,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                _badge(SukoonDuetSinger.you, turn),
                const SizedBox(width: 8),
                _Island(
                  turn == null
                      ? 'استعدّوا…'
                      : turn == SukoonDuetSinger.together
                      ? 'غنّوا معًا'
                      : 'دور ${_nameOf(turn)} الآن',
                ),
                const SizedBox(width: 8),
                _badge(SukoonDuetSinger.partner, turn),
              ],
            ),
            SizedBox(
              height: widget.height,
              child: _lines.isEmpty
                  ? Center(
                      child: _txt(
                        'لا أسطر دويتو بعد',
                        15,
                        FontWeight.w500,
                        ink.withValues(alpha: 0.55),
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (int i = from; i < to; i++) ...<Widget>[
                          _row(i, active, ink),
                          if (i < to - 1) const SizedBox(height: 10),
                        ],
                      ],
                    ),
            ),
            Row(
              children: <Widget>[
                _Chip(
                  label: '${score.totalPoints} نقطة',
                  icon: Icons.star_rounded,
                  dark: dark,
                ),
                const SizedBox(width: 7),
                _Chip(
                  label: 'كومبو ×${_scorer.combo}',
                  icon: Icons.bolt_rounded,
                  filled: _scorer.combo >= 4,
                  dark: dark,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: _txt(
                    last?.feedbackAr ?? 'انقر مع بداية كل سطر',
                    12.5,
                    FontWeight.w700,
                    last == null
                        ? ink.withValues(alpha: 0.5)
                        : last.isMiss
                        ? _clay
                        : _gold,
                    align: TextAlign.end,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _tap,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: _island,
                  borderRadius: _petal(22),
                  border: Border.all(color: _gold.withValues(alpha: 0.55)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(Icons.touch_app_rounded, size: 19, color: _gold),
                    const SizedBox(width: 8),
                    _txt(
                      'انقر على الإيقاع',
                      15.5,
                      FontWeight.w800,
                      _ivory,
                      height: 1.1,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(SukoonDuetSinger singer, SukoonDuetSinger? turn) {
    final bool isTurn = turn == singer || turn == SukoonDuetSinger.together;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: _colorOf(singer).withValues(alpha: isTurn ? 0.85 : 0.28),
          borderRadius: _petal(16),
          border: Border.all(
            color: isTurn ? _gold : _ivory.withValues(alpha: 0.10),
            width: isTurn ? 1.4 : 1,
          ),
        ),
        child: _txt(
          '${_nameOf(singer)} • ${_scorer.scoreFor(singer).totalPoints}',
          12.5,
          FontWeight.w700,
          _ivory,
          align: TextAlign.center,
          height: 1.1,
        ),
      ),
    );
  }

  Widget _row(int index, int active, Color ink) {
    final SukoonDuetLine line = _lines[index];
    final bool isActive = index == active;
    final AlignmentGeometry alignment = switch (line.singer) {
      SukoonDuetSinger.you => AlignmentDirectional.centerStart,
      SukoonDuetSinger.partner => AlignmentDirectional.centerEnd,
      SukoonDuetSinger.together => Alignment.center,
    };
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isActive ? 16 : 13,
            vertical: isActive ? 11 : 8,
          ),
          decoration: BoxDecoration(
            color: _colorOf(line.singer)
                .withValues(alpha: isActive ? 0.88 : 0.30),
            borderRadius: _petal(isActive ? 20 : 16),
            border: Border.all(
              color: isActive ? _gold : ink.withValues(alpha: 0.08),
              width: isActive ? 1.4 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: line.singer == SukoonDuetSinger.together
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _txt(
                    _nameOf(line.singer),
                    11,
                    FontWeight.w800,
                    _ivory.withValues(alpha: 0.9),
                    height: 1.1,
                  ),
                  if (_scorer.isJudged(index)) ...<Widget>[
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 13,
                      color: _gold,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 3),
              _txt(
                line.text,
                isActive ? 17 : 14.5,
                isActive ? FontWeight.w800 : FontWeight.w600,
                _ivory.withValues(alpha: isActive ? 1 : 0.72),
                align: line.singer == SukoonDuetSinger.together
                    ? TextAlign.center
                    : TextAlign.start,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Smart playlists learn skips — signals, learner, penalties
// ---------------------------------------------------------------------------

/// What the listener just told us about a track, without words.
enum SukoonListeningSignal {
  skip('تخطٍّ'),
  complete('إكمال'),
  like('إعجاب');

  const SukoonListeningSignal(this.labelAr);

  final String labelAr;
}

/// One listening signal, snapshotting the track facts the learner
/// generalises over (artist, moods, hour) so it survives library edits.
@immutable
class SukoonSkipEvent {
  const SukoonSkipEvent({
    required this.trackId,
    required this.artist,
    required this.signal,
    required this.at,
    this.moods = const <SukoonTrackMood>{},
    this.listenedFraction = 0,
  }) : assert(listenedFraction >= 0 && listenedFraction <= 1);

  final String trackId;
  final String artist;
  final SukoonListeningSignal signal;
  final DateTime at;
  final Set<SukoonTrackMood> moods;

  /// 0–1 of the track heard before the signal. An early skip
  /// (< 0.3) speaks louder than one near the final chorus.
  final double listenedFraction;

  int get hour => at.hour;
  bool get isEarlySkip =>
      signal == SukoonListeningSignal.skip && listenedFraction < 0.3;

  factory SukoonSkipEvent.fromTrack(
    SukoonSmartTrack track, {
    required SukoonListeningSignal signal,
    required DateTime at,
    double listenedFraction = 0,
  }) => SukoonSkipEvent(
    trackId: track.id,
    artist: track.artist,
    signal: signal,
    at: at,
    moods: track.moods,
    listenedFraction: listenedFraction,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'trackId': trackId,
    'artist': artist,
    'signal': signal.name,
    'atMs': at.millisecondsSinceEpoch,
    'moods': moods.map((SukoonTrackMood m) => m.name).toList(),
    'listenedFraction': listenedFraction,
  };

  factory SukoonSkipEvent.fromJson(Map<String, Object?> json) {
    final Object? rawMoods = json['moods'];
    return SukoonSkipEvent(
      trackId: json['trackId'] as String,
      artist: json['artist'] as String? ?? '',
      signal: SukoonListeningSignal.values.firstWhere(
        (SukoonListeningSignal s) => s.name == json['signal'],
        orElse: () => SukoonListeningSignal.skip,
      ),
      at: DateTime.fromMillisecondsSinceEpoch((json['atMs'] as num).toInt()),
      moods: <SukoonTrackMood>{
        if (rawMoods is List)
          for (final Object? name in rawMoods)
            ...SukoonTrackMood.values.where(
              (SukoonTrackMood m) => m.name == name,
            ),
      },
      listenedFraction: ((json['listenedFraction'] as num?)?.toDouble() ?? 0)
          .clamp(0, 1),
    );
  }
}

/// What kind of thing the learner has learned to avoid (or favour).
enum SukoonAvoidanceKind {
  track('أغنية'),
  artist('فنان'),
  mood('مزاج'),
  hour('وقت');

  const SukoonAvoidanceKind(this.labelAr);

  final String labelAr;
}

/// One learned avoidance, ready to show: «تتخطى ليان الحارة غالبًا».
@immutable
class SukoonLearnedAvoidance {
  const SukoonLearnedAvoidance({
    required this.kind,
    required this.key,
    required this.labelAr,
    required this.strength,
    required this.weightedSkips,
    required this.reasonAr,
  });

  final SukoonAvoidanceKind kind;

  /// Track id / artist name / mood name / hour as string.
  final String key;
  final String labelAr;

  /// 0–1 how strongly this is avoided right now (after decay).
  final double strength;

  /// Decay-weighted skip count behind [strength].
  final double weightedSkips;

  /// Plain-Arabic explanation, e.g. «تخطيتها ٤ مرات مؤخرًا».
  final String reasonAr;
}

/// Penalty (or boost, when negative) for one track, with the Arabic
/// reasons that produced it — never a silent demotion.
@immutable
class SukoonSkipPenalty {
  const SukoonSkipPenalty({required this.points, required this.reasonsAr});

  /// Points subtracted from the v23 score. Positive = demote,
  /// negative = the learner boosts a loved track.
  final double points;
  final List<String> reasonsAr;

  bool get isBoost => points < -0.5;
  bool get isDemotion => points > 0.5;
  String get summaryAr =>
      reasonsAr.isEmpty ? 'لا إشارات سابقة عنها' : reasonsAr.join('، ');

  static const SukoonSkipPenalty none = SukoonSkipPenalty(
    points: 0,
    reasonsAr: <String>[],
  );
}

/// Learns taste from skips: every signal decays with a half-life, so
/// last month's mood stops haunting today's playlist, while fresh
/// early skips speak loudest. Pure logic — persist [encode] yourself.
///
/// Signals generalise four ways: the track itself (strongest), its
/// artist, its moods, and the hour it was skipped at (weakest, and
/// only applied when ranking for that same hour).
class SukoonSkipLearner {
  SukoonSkipLearner({
    this.halfLife = const Duration(days: 14),
    List<SukoonSkipEvent> events = const <SukoonSkipEvent>[],
  }) : _events = List<SukoonSkipEvent>.of(events);

  /// Age at which a signal counts half as much.
  final Duration halfLife;
  final List<SukoonSkipEvent> _events;

  List<SukoonSkipEvent> get events =>
      List<SukoonSkipEvent>.unmodifiable(_events);
  bool get isEmpty => _events.isEmpty;

  int countOf(SukoonListeningSignal signal) =>
      _events.where((SukoonSkipEvent e) => e.signal == signal).length;

  void record(SukoonSkipEvent event) => _events.add(event);

  void recordSkip(
    SukoonSmartTrack track, {
    required DateTime at,
    double listenedFraction = 0,
  }) => record(
    SukoonSkipEvent.fromTrack(
      track,
      signal: SukoonListeningSignal.skip,
      at: at,
      listenedFraction: listenedFraction,
    ),
  );

  void recordComplete(SukoonSmartTrack track, {required DateTime at}) => record(
    SukoonSkipEvent.fromTrack(
      track,
      signal: SukoonListeningSignal.complete,
      at: at,
      listenedFraction: 1,
    ),
  );

  void recordLike(SukoonSmartTrack track, {required DateTime at}) => record(
    SukoonSkipEvent.fromTrack(
      track,
      signal: SukoonListeningSignal.like,
      at: at,
      listenedFraction: 1,
    ),
  );

  /// Forgets everything (the panel's «نسيان الكل»).
  void clear() => _events.clear();

  double _decay(SukoonSkipEvent e, DateTime now) {
    final double ageDays =
        max(0, now.difference(e.at).inMilliseconds) / 86400000;
    final double halfDays = max(0.01, halfLife.inMilliseconds / 86400000);
    return pow(0.5, ageDays / halfDays).toDouble();
  }

  /// Signed weight of one event: skips push down (early ones harder),
  /// completions and likes pull back up.
  double _weight(SukoonSkipEvent e, DateTime now) {
    final double base = switch (e.signal) {
      SukoonListeningSignal.skip => e.isEarlySkip ? 1.6 : 1.0,
      SukoonListeningSignal.complete => -0.7,
      SukoonListeningSignal.like => -1.4,
    };
    return base * _decay(e, now);
  }

  /// Penalty for [track] at moment [now] (ranking for [hour], which
  /// defaults to `now.hour`), with Arabic reasons for every part
  /// that actually moved the score.
  SukoonSkipPenalty penaltyFor(
    SukoonSmartTrack track, {
    required DateTime now,
    int? hour,
  }) {
    final int atHour = (hour ?? now.hour) % 24;
    double trackW = 0;
    double artistW = 0;
    double moodW = 0;
    double hourW = 0;
    int trackSkips = 0;
    for (final SukoonSkipEvent e in _events) {
      final double w = _weight(e, now);
      if (e.trackId == track.id) {
        trackW += w;
        if (e.signal == SukoonListeningSignal.skip) trackSkips++;
      } else if (e.artist.isNotEmpty && e.artist == track.artist) {
        artistW += w;
      }
      if (e.moods.intersection(track.moods).isNotEmpty) moodW += w * 0.5;
      if (e.hour == atHour) hourW += w * 0.35;
    }
    // Saturating curve: the first skips matter most, pile-ups cap out.
    double shape(double w, double scale) =>
        scale * (w / (1 + w.abs() / 3)).clamp(-1.6, 1.6);
    final double trackPts = shape(trackW, 26);
    final double artistPts = shape(artistW, 12);
    final double moodPts = shape(moodW, 8);
    final double hourPts = shape(hourW, 6);
    final double total = (trackPts + artistPts + moodPts + hourPts).clamp(
      -30.0,
      60.0,
    );

    final List<String> reasons = <String>[];
    if (trackPts > 2) {
      reasons.add(
        trackSkips > 0
            ? 'تخطيتها $trackSkips ${trackSkips == 1 ? 'مرة' : 'مرات'}'
            : 'تتجنبها مؤخرًا',
      );
    } else if (trackPts < -2) {
      reasons.add('تحبها وتكملها غالبًا');
    }
    if (artistPts > 2) reasons.add('تتخطى ${track.artist} كثيرًا');
    if (moodPts > 2 && track.moods.isNotEmpty) {
      reasons.add('مزاج ${track.moods.first.labelAr} لا يناسبك مؤخرًا');
    }
    if (hourPts > 2) {
      reasons.add(
        'تتخطى هذا النوع في ${SukoonDaypart.fromHour(atHour).labelAr}',
      );
    }
    if (total < -2 && reasons.isEmpty) reasons.add('ذوقك يميل لها');
    return SukoonSkipPenalty(
      points: total,
      reasonsAr: List<String>.unmodifiable(reasons),
    );
  }

  /// Strongest learned avoidances right now, for the panel. Only
  /// net-avoided things appear; loved artists never show as avoided.
  List<SukoonLearnedAvoidance> avoidances({
    required DateTime now,
    int limit = 6,
  }) {
    final Map<String, double> trackW = <String, double>{};
    final Map<String, double> artistW = <String, double>{};
    final Map<SukoonTrackMood, double> moodW = <SukoonTrackMood, double>{};
    final Map<int, double> hourW = <int, double>{};
    final Map<String, String> trackArtist = <String, String>{};
    for (final SukoonSkipEvent e in _events) {
      final double w = _weight(e, now);
      trackW[e.trackId] = (trackW[e.trackId] ?? 0) + w;
      trackArtist[e.trackId] = e.artist;
      if (e.artist.isNotEmpty) {
        artistW[e.artist] = (artistW[e.artist] ?? 0) + w;
      }
      for (final SukoonTrackMood m in e.moods) {
        moodW[m] = (moodW[m] ?? 0) + w * 0.5;
      }
      hourW[e.hour] = (hourW[e.hour] ?? 0) + w * 0.35;
    }

    final List<SukoonLearnedAvoidance> out = <SukoonLearnedAvoidance>[];
    void add(
      SukoonAvoidanceKind kind,
      String key,
      String label,
      double w,
      String reason,
    ) {
      if (w <= 0.55) return;
      out.add(
        SukoonLearnedAvoidance(
          kind: kind,
          key: key,
          labelAr: label,
          strength: (w / (w + 2.2)).clamp(0.0, 1.0),
          weightedSkips: w,
          reasonAr: reason,
        ),
      );
    }

    trackW.forEach((String id, double w) {
      final String artist = trackArtist[id] ?? '';
      add(
        SukoonAvoidanceKind.track,
        id,
        artist.isEmpty ? 'أغنية $id' : 'أغنية ل$artist',
        w,
        'تتخطاها قبل أن تكملها',
      );
    });
    artistW.forEach((String artist, double w) {
      add(SukoonAvoidanceKind.artist, artist, artist, w, 'تتخطى أغانيه غالبًا');
    });
    moodW.forEach((SukoonTrackMood mood, double w) {
      add(
        SukoonAvoidanceKind.mood,
        mood.name,
        'مزاج ${mood.labelAr}',
        w,
        'لا يناسبك في الفترة الأخيرة',
      );
    });
    hourW.forEach((int hour, double w) {
      add(
        SukoonAvoidanceKind.hour,
        '$hour',
        'وقت ${SukoonDaypart.fromHour(hour).labelAr}',
        w,
        'تتخطى أكثر في هذا الوقت',
      );
    });
    out.sort(
      (SukoonLearnedAvoidance a, SukoonLearnedAvoidance b) =>
          b.strength.compareTo(a.strength),
    );
    return out.length > limit ? out.sublist(0, limit) : out;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'halfLifeDays': halfLife.inMilliseconds / 86400000,
    'events': _events.map((SukoonSkipEvent e) => e.toJson()).toList(),
  };

  factory SukoonSkipLearner.fromJson(Map<String, Object?> json) {
    final Object? raw = json['events'];
    final double halfDays = (json['halfLifeDays'] as num?)?.toDouble() ?? 14;
    return SukoonSkipLearner(
      halfLife: Duration(milliseconds: (halfDays * 86400000).round()),
      events: <SukoonSkipEvent>[
        if (raw is List)
          for (final Object? e in raw)
            if (e is Map) SukoonSkipEvent.fromJson(e.cast<String, Object?>()),
      ],
    );
  }

  /// JSON string to store in preferences / a file; [decode] restores.
  String encode() => jsonEncode(toJson());

  static SukoonSkipLearner decode(String source) => SukoonSkipLearner.fromJson(
    (jsonDecode(source) as Map).cast<String, Object?>(),
  );

  /// SIMULATED sample learner seeded relative to [now], so the panel
  /// and re-ranking have something honest to show in demos/goldens.
  static SukoonSkipLearner sample({required DateTime now}) {
    final SukoonSkipLearner learner = SukoonSkipLearner();
    SukoonSmartTrack byId(String id) =>
        SukoonSmartTrack.samples.firstWhere((SukoonSmartTrack t) => t.id == id);
    // (track, signal, age, listened fraction)
    const List<(String, SukoonListeningSignal, Duration, double)> seed =
        <(String, SukoonListeningSignal, Duration, double)>[
          ('t8', SukoonListeningSignal.skip, Duration(days: 1, hours: 2), 0.08),
          ('t8', SukoonListeningSignal.skip, Duration(days: 3), 0.15),
          ('t3', SukoonListeningSignal.skip, Duration(days: 2), 0.2),
          ('t5', SukoonListeningSignal.skip, Duration(days: 20), 0.4),
          ('t1', SukoonListeningSignal.complete, Duration(hours: 5), 1),
          ('t4', SukoonListeningSignal.like, Duration(days: 1), 1),
          ('t7', SukoonListeningSignal.like, Duration(hours: 9), 1),
        ];
    for (final (String id, SukoonListeningSignal signal, Duration age, double f)
        in seed) {
      learner.record(
        SukoonSkipEvent.fromTrack(
          byId(id),
          signal: signal,
          at: now.subtract(age),
          listenedFraction: f,
        ),
      );
    }
    return learner;
  }
}

// ---------------------------------------------------------------------------
// Skip-aware playlist generation (re-ranks the v23 smart playlist)
// ---------------------------------------------------------------------------

/// One track after skip-aware re-ranking, with its full arithmetic.
@immutable
class SukoonRankedTrack {
  const SukoonRankedTrack({
    required this.track,
    required this.baseScore,
    required this.penalty,
    required this.dropped,
  });

  final SukoonSmartTrack track;

  /// v23 rules score, 0–100.
  final double baseScore;
  final SukoonSkipPenalty penalty;

  /// True when the penalty passed the drop threshold and the track
  /// was kept out of the playlist (still listed, never hidden).
  final bool dropped;

  double get finalScore => baseScore - penalty.points;
}

/// A skip-aware playlist: the v23 [SukoonSmartPlaylist] to play, plus
/// every ranked/dropped track and why, for honest UI.
@immutable
class SukoonSkipAwarePlaylist {
  const SukoonSkipAwarePlaylist({
    required this.playlist,
    required this.ranked,
    required this.dropped,
  });

  final SukoonSmartPlaylist playlist;

  /// Kept tracks in final order, with scores and reasons.
  final List<SukoonRankedTrack> ranked;

  /// Tracks the learner kept out, strongest penalty first.
  final List<SukoonRankedTrack> dropped;

  String get summaryAr => dropped.isEmpty
      ? playlist.summaryAr
      : '${playlist.summaryAr} • أبعدنا ${dropped.length} تتخطاها غالبًا';
}

/// Re-ranks the v23 smart playlist by what the learner knows:
/// final score = v23 score − skip penalty. Tracks penalised beyond
/// [dropThreshold] are kept out entirely (unless that would empty
/// the playlist — then the least-penalised ones return, demoted).
abstract final class SukoonSkipAwarePlaylistGenerator {
  static SukoonSkipAwarePlaylist generate(
    List<SukoonSmartTrack> library,
    SukoonSmartPlaylistRules rules,
    SukoonSkipLearner learner, {
    DateTime? now,
    double dropThreshold = 34,
  }) {
    final DateTime at = now ?? DateTime.now();
    // Ask v23 for every match (no cap), then re-rank and cap here,
    // so a demoted favourite can be replaced from beyond the cap.
    final SukoonSmartPlaylistRules uncapped = SukoonSmartPlaylistRules(
      name: rules.name,
      moods: rules.moods,
      genres: rules.genres,
      minEnergy: rules.minEnergy,
      maxEnergy: rules.maxEnergy,
      targetEnergy: rules.targetEnergy,
      dayparts: rules.dayparts,
      maxTracks: max(1, library.length),
      minPlayCount: rules.minPlayCount,
      excludePlayedWithin: rules.excludePlayedWithin,
      sort: rules.sort,
    );
    final SukoonSmartPlaylist base = SukoonSmartPlaylistGenerator.generate(
      library,
      uncapped,
      now: at,
    );

    final List<SukoonRankedTrack> all =
        <SukoonRankedTrack>[
          for (final SukoonSmartTrack track in base.tracks)
            SukoonRankedTrack(
              track: track,
              baseScore: rules.score(track),
              penalty: learner.penaltyFor(track, now: at),
              dropped: false,
            ),
        ]..sort((SukoonRankedTrack a, SukoonRankedTrack b) {
          final int byScore = b.finalScore.compareTo(a.finalScore);
          if (byScore != 0) return byScore;
          final int byTitle = a.track.title.compareTo(b.track.title);
          return byTitle != 0 ? byTitle : a.track.id.compareTo(b.track.id);
        });

    List<SukoonRankedTrack> kept = all
        .where((SukoonRankedTrack r) => r.penalty.points < dropThreshold)
        .toList();
    List<SukoonRankedTrack> dropped = all
        .where((SukoonRankedTrack r) => r.penalty.points >= dropThreshold)
        .map(
          (SukoonRankedTrack r) => SukoonRankedTrack(
            track: r.track,
            baseScore: r.baseScore,
            penalty: r.penalty,
            dropped: true,
          ),
        )
        .toList();
    if (kept.isEmpty && dropped.isNotEmpty) {
      // Never hand back silence: return the least-penalised tracks.
      kept = dropped.reversed.take(rules.maxTracks).toList();
      dropped = dropped.sublist(0, dropped.length - kept.length);
    }
    final List<SukoonRankedTrack> capped = kept.length > rules.maxTracks
        ? kept.sublist(0, rules.maxTracks)
        : kept;

    return SukoonSkipAwarePlaylist(
      playlist: SukoonSmartPlaylist(
        name: base.name,
        rules: rules,
        tracks: List<SukoonSmartTrack>.unmodifiable(
          capped.map((SukoonRankedTrack r) => r.track),
        ),
        generatedAt: at,
        reasonAr: '${base.reasonAr}، ورُتّبت حسب ما تعلّمناه من تخطّياتك',
      ),
      ranked: List<SukoonRankedTrack>.unmodifiable(capped),
      dropped: List<SukoonRankedTrack>.unmodifiable(dropped),
    );
  }
}

// ---------------------------------------------------------------------------
// Skip learning — glass panel
// ---------------------------------------------------------------------------

/// Frosted-glass panel showing what the learner has picked up:
/// signal counts, the strongest avoidances with flat strength bars
/// and Arabic reasons, and a quiet way to forgive («نسيان»). A view
/// only: mutate the [learner] through the callbacks and rebuild.
/// [now] is injectable so goldens and tests are deterministic.
class SukoonSkipLearningPanel extends StatelessWidget {
  const SukoonSkipLearningPanel({
    super.key,
    required this.learner,
    this.now,
    this.dark = true,
    this.maxAvoidances = 5,
    this.onForget,
    this.onClearAll,
  });

  final SukoonSkipLearner learner;
  final DateTime? now;
  final bool dark;
  final int maxAvoidances;
  final void Function(SukoonLearnedAvoidance avoidance)? onForget;

  /// Called for «نسيان الكل»; the chip hides when null.
  final VoidCallback? onClearAll;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    final List<SukoonLearnedAvoidance> avoidances = learner.avoidances(
      now: now ?? DateTime.now(),
      limit: maxAvoidances,
    );
    return Directionality(
      textDirection: TextDirection.rtl,
      child: _Glass(
        dark: dark,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const _Island('ماذا تعلّمنا من تخطّياتك'),
                const Spacer(),
                if (onClearAll != null && !learner.isEmpty)
                  _Chip(
                    label: 'نسيان الكل',
                    icon: Icons.restart_alt_rounded,
                    dark: dark,
                    onTap: onClearAll,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                _stat(
                  Icons.skip_next_rounded,
                  'تخطٍّ',
                  SukoonListeningSignal.skip,
                  ink,
                ),
                const SizedBox(width: 8),
                _stat(
                  Icons.check_circle_outline_rounded,
                  'إكمال',
                  SukoonListeningSignal.complete,
                  ink,
                ),
                const SizedBox(width: 8),
                _stat(
                  Icons.favorite_border_rounded,
                  'إعجاب',
                  SukoonListeningSignal.like,
                  ink,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (avoidances.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: <Widget>[
                    Icon(
                      Icons.spa_outlined,
                      size: 30,
                      color: ink.withValues(alpha: 0.4),
                    ),
                    const SizedBox(height: 8),
                    _txt(
                      'لسه بنتعلّم ذوقك بهدوء',
                      14.5,
                      FontWeight.w600,
                      ink.withValues(alpha: 0.6),
                    ),
                    _txt(
                      'كل تخطٍّ أو إكمال يعلّمنا ما يناسبك',
                      12.5,
                      FontWeight.w500,
                      ink.withValues(alpha: 0.45),
                    ),
                  ],
                ),
              )
            else
              for (int i = 0; i < avoidances.length; i++) ...<Widget>[
                _avoidanceRow(avoidances[i], ink),
                if (i < avoidances.length - 1) const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }

  Widget _stat(
    IconData icon,
    String label,
    SukoonListeningSignal signal,
    Color ink,
  ) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.07),
        borderRadius: _petal(16),
        border: Border.all(color: ink.withValues(alpha: 0.10)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 16, color: _gold),
          const SizedBox(width: 6),
          _txt(
            '$label ${learner.countOf(signal)}',
            12.5,
            FontWeight.w700,
            ink,
            height: 1.1,
          ),
        ],
      ),
    ),
  );

  Widget _avoidanceRow(SukoonLearnedAvoidance avoidance, Color ink) {
    final IconData icon = switch (avoidance.kind) {
      SukoonAvoidanceKind.track => Icons.music_note_rounded,
      SukoonAvoidanceKind.artist => Icons.person_rounded,
      SukoonAvoidanceKind.mood => Icons.mood_rounded,
      SukoonAvoidanceKind.hour => Icons.schedule_rounded,
    };
    return Row(
      children: <Widget>[
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: _clay.withValues(alpha: 0.85),
            borderRadius: _petal(13),
          ),
          child: Icon(icon, size: 18, color: _ivory),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: _txt(
                      avoidance.labelAr,
                      13.5,
                      FontWeight.w700,
                      ink,
                      height: 1.2,
                    ),
                  ),
                  _txt(
                    avoidance.kind.labelAr,
                    11,
                    FontWeight.w600,
                    ink.withValues(alpha: 0.45),
                    height: 1.1,
                  ),
                ],
              ),
              _txt(
                avoidance.reasonAr,
                12,
                FontWeight.w500,
                ink.withValues(alpha: 0.55),
                height: 1.25,
              ),
              const SizedBox(height: 6),
              _Hairline(progress: avoidance.strength, dark: dark),
            ],
          ),
        ),
        if (onForget != null) ...<Widget>[
          const SizedBox(width: 9),
          _Chip(label: 'نسيان', dark: dark, onTap: () => onForget!(avoidance)),
        ],
      ],
    );
  }
}
