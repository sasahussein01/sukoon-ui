// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v23 (part B) — music depth: synced lyrics with karaoke,
/// smart playlists, and a live-activity style share card.
///
/// * [SukoonLyricLine] + [SukoonLyricsSync]: a pure, testable sync
///   engine — active line by playback position, per-word karaoke
///   progress (line time shared between words in proportion to word
///   length), and an LRC parser for real lyric files.
/// * [SukoonSyncedLyricsView]: calm frosted-glass lyrics that highlight
///   the active line, paint sung words as they pass, show the optional
///   translation under the active line, and auto-scroll to keep the
///   active line centred. Tap a line to seek (your player decides).
/// * [SukoonSmartPlaylistRules] + [SukoonSmartPlaylistGenerator]:
///   deterministic smart playlists over [SukoonSmartTrack]s — filter by
///   mood, energy band, time of day ([SukoonDaypart]) and genre, score
///   what survives, explain the result in Arabic.
/// * [SukoonMusicShareCard] + [SukoonMusicSharePayload]: a square,
///   album-art style card (song, artist, progress, gold seed mark) and
///   the JSON / plain-text payload to hand to any share sheet.
///
/// Honesty: nothing here plays audio or shares anything by itself.
/// Feed positions from your player (just_audio, audio_service, …),
/// seek in [SukoonSyncedLyricsView.onLineTap], and pass the payload to
/// your share plugin. Sample data is simulated demo content.
///
/// Calm frosted glass, black island, petal corners, one gold seed,
/// Arabic RTL first, **no glow anywhere**.
library;

import 'dart:convert' show jsonEncode;
import 'dart:math' show max, min;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';

// ---------------------------------------------------------------------------
// Shared calm-glass chrome (file-local, mirrors the v20–v22 palette)
// ---------------------------------------------------------------------------

const Color _gold = Color(0xFFC9A86A);
const Color _deep = Color(0xFF3E5C48);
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

/// Petal corner: three generous corners, one quiet small corner.
BorderRadius _petal(double r) => BorderRadius.only(
  topRight: Radius.circular(r),
  topLeft: Radius.circular(r),
  bottomLeft: Radius.circular(r),
  bottomRight: Radius.circular(r * 0.32),
);

String _fmtDuration(Duration d) {
  final int s = max(0, d.inSeconds);
  final int h = s ~/ 3600;
  final int m = (s % 3600) ~/ 60;
  final int sec = s % 60;
  if (h > 0) {
    return '$h:${m.toString().padLeft(2, '0')}:'
        '${sec.toString().padLeft(2, '0')}';
  }
  return '$m:${sec.toString().padLeft(2, '0')}';
}

/// Arabic duration words for playlist totals: «ساعة و٢٠ دقيقة» style,
/// kept with western digits so it scans next to timers.
String _fmtDurationAr(Duration d) {
  final int minutes = d.inMinutes;
  if (minutes < 1) return 'أقل من دقيقة';
  if (minutes < 60) return '$minutes دقيقة';
  final int h = minutes ~/ 60;
  final int m = minutes % 60;
  final String hours = h == 1 ? 'ساعة' : '$h ساعات';
  return m == 0 ? hours : '$hours و$m دقيقة';
}

class _Glass extends StatelessWidget {
  const _Glass({
    required this.child,
    this.dark = true,
    this.radius = 26,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final bool dark;
  final double radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    return ClipRRect(
      borderRadius: _petal(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: dark
                ? const Color(0xFF1C241C).withValues(alpha: 0.82)
                : const Color(0xFFFBF9F1).withValues(alpha: 0.85),
            borderRadius: _petal(radius),
            border: Border.all(color: ink.withValues(alpha: 0.10)),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// The Sukoon seed mark: one gold petal leaning over a quiet dot.
/// Flat colour only — the seed never glows.
class _SeedMark extends StatelessWidget {
  const _SeedMark({this.size = 22, this.color = _gold});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _SeedPainter(color)),
  );
}

class _SeedPainter extends CustomPainter {
  const _SeedPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    final double w = size.width;
    final double h = size.height;
    // Petal: a teardrop from the bottom-start corner to the top-end.
    final Path petal = Path()
      ..moveTo(w * 0.18, h * 0.86)
      ..quadraticBezierTo(w * 0.10, h * 0.30, w * 0.62, h * 0.10)
      ..quadraticBezierTo(w * 0.94, h * 0.02, w * 0.90, h * 0.38)
      ..quadraticBezierTo(w * 0.84, h * 0.82, w * 0.42, h * 0.90)
      ..quadraticBezierTo(w * 0.26, h * 0.94, w * 0.18, h * 0.86)
      ..close();
    canvas.drawPath(petal, paint);
    canvas.drawCircle(
      Offset(w * 0.20, h * 0.88),
      w * 0.09,
      Paint()..color = color.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(_SeedPainter oldDelegate) => oldDelegate.color != color;
}

// ---------------------------------------------------------------------------
// Synced lyrics — model + sync engine
// ---------------------------------------------------------------------------

/// One synced lyric line: when it starts, what is sung, and an optional
/// translation shown quietly under it while it is active.
///
/// Named exactly as in v21 on purpose for the v23 API; when both are
/// exported together the integrator should hide the v21 one
/// (`hide SukoonLyricLine`) or prefix one import.
@immutable
class SukoonLyricLine {
  const SukoonLyricLine({
    required this.time,
    required this.text,
    this.translation,
    this.endTime,
  });

  /// Playback position at which this line becomes active.
  final Duration time;

  /// The sung text (any language; Arabic RTL renders naturally).
  final String text;

  /// Optional translation, e.g. the Arabic meaning of a foreign line.
  final String? translation;

  /// Optional explicit end. When null the line ends where the next
  /// line begins (or after [SukoonLyricsSync.fallbackLineDuration]
  /// for the last line).
  final Duration? endTime;

  /// Words of [text], split on whitespace, empties dropped.
  List<String> get words =>
      text.split(RegExp(r'\s+')).where((String w) => w.isNotEmpty).toList();

  bool get hasTranslation => translation != null && translation!.isNotEmpty;

  SukoonLyricLine copyWith({
    Duration? time,
    String? text,
    String? translation,
    Duration? endTime,
  }) => SukoonLyricLine(
    time: time ?? this.time,
    text: text ?? this.text,
    translation: translation ?? this.translation,
    endTime: endTime ?? this.endTime,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'timeMs': time.inMilliseconds,
    'text': text,
    if (translation != null) 'translation': translation,
    if (endTime != null) 'endTimeMs': endTime!.inMilliseconds,
  };

  factory SukoonLyricLine.fromJson(Map<String, Object?> json) =>
      SukoonLyricLine(
        time: Duration(milliseconds: (json['timeMs'] as num).toInt()),
        text: json['text'] as String,
        translation: json['translation'] as String?,
        endTime: json['endTimeMs'] == null
            ? null
            : Duration(milliseconds: (json['endTimeMs'] as num).toInt()),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonLyricLine &&
      other.time == time &&
      other.text == text &&
      other.translation == translation &&
      other.endTime == endTime;

  @override
  int get hashCode => Object.hash(time, text, translation, endTime);

  /// SIMULATED sample lyrics (original lines written for the demo),
  /// with translations so the bilingual layout can be seen at once.
  static const List<SukoonLyricLine> samples = <SukoonLyricLine>[
    SukoonLyricLine(
      time: Duration.zero,
      text: 'على مهلٍ يمشي الليلُ في الحارة',
      translation: 'Slowly, the night walks through the alley',
    ),
    SukoonLyricLine(
      time: Duration(seconds: 14),
      text: 'وزيتونةٌ تحفظُ للدارِ أسراره',
      translation: 'And an olive tree keeps the house its secrets',
    ),
    SukoonLyricLine(
      time: Duration(seconds: 28),
      text: 'نسيمُ البحرِ يطرقُ بابَنا خفيفًا',
      translation: 'The sea breeze knocks softly at our door',
    ),
    SukoonLyricLine(
      time: Duration(seconds: 42),
      text: 'ويتركُ عندَ العتبةِ أخباره',
      translation: 'And leaves its news upon the threshold',
    ),
    SukoonLyricLine(
      time: Duration(seconds: 56),
      text: 'يا ليلُ كنْ هادئًا كما عهدناك',
      translation: 'O night, be calm as we have known you',
    ),
    SukoonLyricLine(
      time: Duration(minutes: 1, seconds: 10),
      text: 'فالقلبُ تعلّمَ أن يسكنَ جواره',
      translation: 'For the heart has learned to rest beside it',
    ),
  ];
}

/// Karaoke state at one playback position: which line, which word of
/// that line is being sung, and how far through that word we are.
@immutable
class SukoonKaraokeProgress {
  const SukoonKaraokeProgress({
    required this.lineIndex,
    required this.wordIndex,
    required this.wordProgress,
    required this.lineProgress,
  });

  /// Index into [SukoonLyricsSync.lines]; -1 before the first line.
  final int lineIndex;

  /// Index into the active line's words; -1 when no line is active.
  final int wordIndex;

  /// 0–1 through the current word.
  final double wordProgress;

  /// 0–1 through the whole active line.
  final double lineProgress;

  /// Words fully sung already (everything before [wordIndex]).
  int get sungWords => max(0, wordIndex);

  bool get hasActiveLine => lineIndex >= 0;

  static const SukoonKaraokeProgress none = SukoonKaraokeProgress(
    lineIndex: -1,
    wordIndex: -1,
    wordProgress: 0,
    lineProgress: 0,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonKaraokeProgress &&
      other.lineIndex == lineIndex &&
      other.wordIndex == wordIndex &&
      other.wordProgress == wordProgress &&
      other.lineProgress == lineProgress;

  @override
  int get hashCode =>
      Object.hash(lineIndex, wordIndex, wordProgress, lineProgress);
}

/// Pure synced-lyrics engine. Construct once per track; ask it about
/// any [Duration] position as often as your player reports one.
///
/// Lines are sorted by [SukoonLyricLine.time] on construction, so
/// unsorted input (a hand-written LRC file, an API response) is safe.
/// Karaoke timing shares a line's duration between its words in
/// proportion to word length (longer words get more time), which reads
/// far more naturally than equal slices.
@immutable
class SukoonLyricsSync {
  SukoonLyricsSync(
    List<SukoonLyricLine> lines, {
    this.trackDuration,
    this.fallbackLineDuration = const Duration(seconds: 6),
  }) : lines = List<SukoonLyricLine>.unmodifiable(
         List<SukoonLyricLine>.of(lines)..sort(
           (SukoonLyricLine a, SukoonLyricLine b) => a.time.compareTo(b.time),
         ),
       );

  /// Lines in singing order (unmodifiable, sorted by time).
  final List<SukoonLyricLine> lines;

  /// Total track length when known; bounds the last line's end.
  final Duration? trackDuration;

  /// How long the last line stays "singing" when neither it nor the
  /// track declares an end.
  final Duration fallbackLineDuration;

  bool get isEmpty => lines.isEmpty;
  int get length => lines.length;

  /// Index of the line active at [position], or -1 before the first
  /// line starts (intro) / when there are no lines.
  int activeIndexAt(Duration position) {
    if (lines.isEmpty || position < lines.first.time) return -1;
    int lo = 0;
    int hi = lines.length - 1;
    while (lo < hi) {
      final int mid = (lo + hi + 1) ~/ 2;
      if (lines[mid].time <= position) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }

  /// The line active at [position], or null during the intro.
  SukoonLyricLine? activeLineAt(Duration position) {
    final int i = activeIndexAt(position);
    return i < 0 ? null : lines[i];
  }

  /// The next line after [position] (the upcoming line during the
  /// intro is the first line), or null past the last line.
  SukoonLyricLine? nextLineAt(Duration position) {
    final int i = activeIndexAt(position);
    final int next = i + 1;
    return next < lines.length ? lines[next] : null;
  }

  /// When line [index] stops being sung: its explicit end, else the
  /// next line's start, else the track end, else start + fallback.
  Duration endOfLine(int index) {
    final SukoonLyricLine line = lines[index];
    if (line.endTime != null && line.endTime! > line.time) {
      return line.endTime!;
    }
    if (index + 1 < lines.length) return lines[index + 1].time;
    if (trackDuration != null && trackDuration! > line.time) {
      return trackDuration!;
    }
    return line.time + fallbackLineDuration;
  }

  /// 0–1 through the line active at [position] (0 during the intro,
  /// clamped to 1 once the line has fully passed).
  double lineProgressAt(Duration position) {
    final int i = activeIndexAt(position);
    if (i < 0) return 0;
    final Duration start = lines[i].time;
    final Duration end = endOfLine(i);
    final int span = end.inMilliseconds - start.inMilliseconds;
    if (span <= 0) return 1;
    final double p = (position.inMilliseconds - start.inMilliseconds) / span;
    return p.clamp(0.0, 1.0);
  }

  /// Full karaoke state at [position]: active line, current word and
  /// progress through that word. Word spans are proportional to word
  /// length + 1 (the breath after it), so short words flash by and
  /// long held words linger.
  SukoonKaraokeProgress karaokeAt(Duration position) {
    final int i = activeIndexAt(position);
    if (i < 0) return SukoonKaraokeProgress.none;
    final List<String> words = lines[i].words;
    final double lineP = lineProgressAt(position);
    if (words.isEmpty) {
      return SukoonKaraokeProgress(
        lineIndex: i,
        wordIndex: -1,
        wordProgress: 0,
        lineProgress: lineP,
      );
    }
    final List<int> weights = words
        .map((String w) => w.runes.length + 1)
        .toList();
    final int total = weights.fold<int>(0, (int a, int b) => a + b);
    double cursor = 0;
    for (int w = 0; w < words.length; w++) {
      final double span = weights[w] / total;
      if (lineP < cursor + span || w == words.length - 1) {
        final double wordP = span <= 0
            ? 1
            : ((lineP - cursor) / span).clamp(0.0, 1.0);
        return SukoonKaraokeProgress(
          lineIndex: i,
          wordIndex: w,
          wordProgress: wordP,
          lineProgress: lineP,
        );
      }
      cursor += span;
    }
    // Unreachable: the loop always returns on the last word.
    return SukoonKaraokeProgress(
      lineIndex: i,
      wordIndex: words.length - 1,
      wordProgress: 1,
      lineProgress: lineP,
    );
  }

  /// Parses LRC text (`[mm:ss.xx] line`) into synced lines.
  ///
  /// * Multiple timestamps on one line (`[00:10][01:10] chorus`)
  ///   produce one line per timestamp.
  /// * A ` | ` separator splits text from translation:
  ///   `[00:14] على مهل | Slowly now`.
  /// * Metadata tags (`[ti:…]`, `[ar:…]`, `[offset:…]`) and blank or
  ///   untimed lines are ignored, except `[offset:±ms]` which shifts
  ///   every line (positive offset = lyrics earlier, per LRC custom).
  static List<SukoonLyricLine> parseLrc(String source) {
    final RegExp stamp = RegExp(r'\[(\d{1,3}):(\d{2})(?:[.:](\d{1,3}))?\]');
    final RegExp offsetTag = RegExp(r'\[offset:\s*([+-]?\d+)\s*\]');
    int offsetMs = 0;
    final RegExpMatch? offsetMatch = offsetTag.firstMatch(source);
    if (offsetMatch != null) {
      offsetMs = int.tryParse(offsetMatch.group(1)!) ?? 0;
    }
    final List<SukoonLyricLine> out = <SukoonLyricLine>[];
    for (final String raw in source.split('\n')) {
      final List<RegExpMatch> stamps = stamp.allMatches(raw).toList();
      if (stamps.isEmpty) continue;
      String body = raw.replaceAll(stamp, '').trim();
      if (body.isEmpty) continue;
      String? translation;
      final int sep = body.indexOf(' | ');
      if (sep >= 0) {
        translation = body.substring(sep + 3).trim();
        body = body.substring(0, sep).trim();
        if (translation.isEmpty) translation = null;
      }
      if (body.isEmpty) continue;
      for (final RegExpMatch m in stamps) {
        final int minutes = int.parse(m.group(1)!);
        final int seconds = int.parse(m.group(2)!);
        String frac = m.group(3) ?? '0';
        frac = frac.padRight(3, '0').substring(0, 3);
        int ms = ((minutes * 60) + seconds) * 1000 + int.parse(frac);
        ms = max(0, ms - offsetMs);
        out.add(
          SukoonLyricLine(
            time: Duration(milliseconds: ms),
            text: body,
            translation: translation,
          ),
        );
      }
    }
    out.sort(
      (SukoonLyricLine a, SukoonLyricLine b) => a.time.compareTo(b.time),
    );
    return out;
  }

  /// Serialises back to LRC (centisecond stamps, ` | ` translations).
  String toLrc() {
    final StringBuffer b = StringBuffer();
    for (final SukoonLyricLine line in lines) {
      final int ms = line.time.inMilliseconds;
      final String mm = (ms ~/ 60000).toString().padLeft(2, '0');
      final String ss = ((ms % 60000) ~/ 1000).toString().padLeft(2, '0');
      final String cs = ((ms % 1000) ~/ 10).toString().padLeft(2, '0');
      b.write('[$mm:$ss.$cs]${line.text}');
      if (line.hasTranslation) b.write(' | ${line.translation}');
      b.writeln();
    }
    return b.toString();
  }
}

// ---------------------------------------------------------------------------
// Synced lyrics — glass view
// ---------------------------------------------------------------------------

/// Frosted-glass synced lyrics: the active line is large and ivory
/// with its sung words lit and the current word in gold, neighbours
/// rest quietly, and the list auto-scrolls to keep the active line
/// centred. The optional translation appears under the active line.
///
/// Drive [position] from your player (a `StreamBuilder` over its
/// position stream is ideal). Tapping a line calls [onLineTap] —
/// seek your player there. Nothing here plays audio by itself.
class SukoonSyncedLyricsView extends StatefulWidget {
  const SukoonSyncedLyricsView({
    super.key,
    this.lines = SukoonLyricLine.samples,
    required this.position,
    this.trackDuration,
    this.isPlaying = true,
    this.showTranslation = true,
    this.autoScroll = true,
    this.dark = true,
    this.height = 380,
    this.onLineTap,
  });

  final List<SukoonLyricLine> lines;

  /// Current playback position; rebuild with a new value as it moves.
  final Duration position;
  final Duration? trackDuration;

  /// When false the header seed rests (dimmed) — a quiet paused cue.
  final bool isPlaying;
  final bool showTranslation;

  /// Keep the active line centred as playback advances.
  final bool autoScroll;
  final bool dark;
  final double height;

  /// Called with the tapped line and its index (seek target).
  final void Function(SukoonLyricLine line, int index)? onLineTap;

  @override
  State<SukoonSyncedLyricsView> createState() => _SukoonSyncedLyricsViewState();
}

class _SukoonSyncedLyricsViewState extends State<SukoonSyncedLyricsView> {
  final ScrollController _scroll = ScrollController();
  late SukoonLyricsSync _sync;
  List<GlobalKey> _keys = <GlobalKey>[];
  int _lastScrolledTo = -2;

  @override
  void initState() {
    super.initState();
    _rebuildSync();
  }

  @override
  void didUpdateWidget(SukoonSyncedLyricsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.lines, widget.lines) ||
        oldWidget.trackDuration != widget.trackDuration) {
      _rebuildSync();
      _lastScrolledTo = -2;
    }
  }

  void _rebuildSync() {
    _sync = SukoonLyricsSync(widget.lines, trackDuration: widget.trackDuration);
    _keys = List<GlobalKey>.generate(_sync.length, (_) => GlobalKey());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _maybeScroll(int active) {
    if (!widget.autoScroll || active < 0 || active == _lastScrolledTo) {
      return;
    }
    _lastScrolledTo = active;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || active >= _keys.length) return;
      final BuildContext? ctx = _keys[active].currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.42,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color ink = widget.dark ? _ivory : _inkDark;
    final SukoonKaraokeProgress karaoke = _sync.karaokeAt(widget.position);
    final int active = karaoke.lineIndex;
    _maybeScroll(active);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: _Glass(
        dark: widget.dark,
        radius: 30,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Opacity(
                  opacity: widget.isPlaying ? 1 : 0.4,
                  child: const _SeedMark(size: 20),
                ),
                const SizedBox(width: 10),
                Text('كلمات متزامنة', style: _style(15, FontWeight.w700, ink)),
                const Spacer(),
                Text(
                  _fmtDuration(widget.position),
                  style: _style(
                    12.5,
                    FontWeight.w600,
                    ink.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_sync.isEmpty)
              SizedBox(
                height: widget.height,
                child: Center(
                  child: Text(
                    'لا كلمات لهذه الأغنية بعد',
                    style: _style(
                      15,
                      FontWeight.w500,
                      ink.withValues(alpha: 0.55),
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                height: widget.height,
                child: ListView.builder(
                  controller: _scroll,
                  padding: EdgeInsets.symmetric(vertical: widget.height * 0.32),
                  itemCount: _sync.length,
                  itemBuilder: (BuildContext context, int i) =>
                      _lineTile(i, active, karaoke, ink),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _lineTile(
    int i,
    int active,
    SukoonKaraokeProgress karaoke,
    Color ink,
  ) {
    final SukoonLyricLine line = _sync.lines[i];
    final bool isActive = i == active;
    final bool isPast = active >= 0 && i < active;
    final int distance = active < 0 ? i + 1 : (i - active).abs();
    final double alpha = isActive
        ? 1
        : (isPast ? 0.42 : max(0.24, 0.62 - distance * 0.13));

    final Widget text;
    if (isActive) {
      // Karaoke: sung words ivory, the word being sung gold, the rest
      // resting — flat colour only, no glow.
      final List<String> words = line.words;
      text = RichText(
        textAlign: TextAlign.right,
        text: TextSpan(
          children: <InlineSpan>[
            for (int w = 0; w < words.length; w++)
              TextSpan(
                text: w == words.length - 1 ? words[w] : '${words[w]} ',
                style: _style(
                  24,
                  w == karaoke.wordIndex ? FontWeight.w800 : FontWeight.w700,
                  w < karaoke.wordIndex
                      ? ink
                      : w == karaoke.wordIndex
                      ? _gold
                      : ink.withValues(alpha: 0.45),
                  height: 1.5,
                ),
              ),
          ],
        ),
      );
    } else {
      text = Text(
        line.text,
        textAlign: TextAlign.right,
        style: _style(
          19,
          FontWeight.w600,
          ink.withValues(alpha: alpha),
          height: 1.5,
        ),
      );
    }

    return GestureDetector(
      key: _keys[i],
      behavior: HitTestBehavior.opaque,
      onTap: widget.onLineTap == null ? null : () => widget.onLineTap!(line, i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: isActive ? 12 : 8,
        ),
        decoration: BoxDecoration(
          color: isActive
              ? ink.withValues(alpha: widget.dark ? 0.07 : 0.05)
              : const Color(0x00000000),
          borderRadius: _petal(20),
          border: Border.all(
            color: isActive
                ? _gold.withValues(alpha: 0.35)
                : const Color(0x00000000),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (isActive) ...<Widget>[
                  const Padding(
                    padding: EdgeInsets.only(top: 9),
                    child: _SeedMark(size: 15),
                  ),
                  const SizedBox(width: 9),
                ],
                Expanded(child: text),
              ],
            ),
            if (isActive && widget.showTranslation && line.hasTranslation)
              Padding(
                padding: const EdgeInsets.only(top: 5, right: 24),
                child: Text(
                  line.translation!,
                  textAlign: TextAlign.right,
                  style: _style(
                    13.5,
                    FontWeight.w500,
                    ink.withValues(alpha: 0.62),
                  ),
                ),
              ),
            if (isActive)
              Padding(
                padding: const EdgeInsets.only(top: 10, right: 24),
                child: _ProgressHairline(progress: karaoke.lineProgress),
              ),
          ],
        ),
      ),
    );
  }
}

/// Thin progress track with a gold seed riding its leading edge.
class _ProgressHairline extends StatelessWidget {
  const _ProgressHairline({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final double p = progress.clamp(0.0, 1.0);
    const Color base = _ivory;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) => SizedBox(
        height: 8,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned.fill(
              top: 3,
              bottom: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: base.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Positioned(
              top: 3,
              bottom: 3,
              right: 0,
              width: c.maxWidth * p,
              child: Container(
                decoration: BoxDecoration(
                  color: _gold,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: max(0, c.maxWidth * p - 4),
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: _gold,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Smart playlists — track model, rules, generator
// ---------------------------------------------------------------------------

/// The mood a track carries / a playlist asks for.
enum SukoonTrackMood {
  calm('هادئ'),
  focus('تركيز'),
  joyful('مبهج'),
  melancholy('شجيّ'),
  energetic('نشيط'),
  romantic('رومانسي');

  const SukoonTrackMood(this.labelAr);

  final String labelAr;
}

/// Time-of-day buckets a track fits and a playlist can ask for.
/// [night] wraps past midnight (22:00–04:59).
enum SukoonDaypart {
  dawn('الفجر', 5, 8),
  morning('الصباح', 8, 12),
  afternoon('الظهيرة', 12, 17),
  evening('المساء', 17, 22),
  night('الليل', 22, 5);

  const SukoonDaypart(this.labelAr, this.startHour, this.endHour);

  final String labelAr;

  /// Inclusive start hour (0–23).
  final int startHour;

  /// Exclusive end hour (0–23); less than [startHour] when wrapping.
  final int endHour;

  bool containsHour(int hour) {
    final int h = hour % 24;
    if (startHour <= endHour) return h >= startHour && h < endHour;
    return h >= startHour || h < endHour;
  }

  static SukoonDaypart fromHour(int hour) => SukoonDaypart.values.firstWhere(
    (SukoonDaypart d) => d.containsHour(hour),
    orElse: () => SukoonDaypart.night,
  );

  static SukoonDaypart of(DateTime time) => fromHour(time.hour);
}

/// One track as the smart-playlist engine sees it. Map your library's
/// own model into this (or fill it from your audio metadata / tags).
@immutable
class SukoonSmartTrack {
  const SukoonSmartTrack({
    required this.id,
    required this.title,
    required this.artist,
    this.genre = '',
    this.moods = const <SukoonTrackMood>{},
    this.dayparts = const <SukoonDaypart>{},
    this.energy = 0.5,
    this.tempoBpm,
    this.duration = const Duration(minutes: 3, seconds: 30),
    this.playCount = 0,
    this.lastPlayedAt,
    this.seedColor = _deep,
  }) : assert(energy >= 0 && energy <= 1, 'energy is 0–1');

  final String id;
  final String title;
  final String artist;

  /// Free-form genre tag, matched case-insensitively («طرب», "jazz"…).
  final String genre;
  final Set<SukoonTrackMood> moods;

  /// Times of day this track suits; empty = suits any time.
  final Set<SukoonDaypart> dayparts;

  /// 0 (barely breathing) – 1 (full sprint).
  final double energy;
  final int? tempoBpm;
  final Duration duration;
  final int playCount;
  final DateTime? lastPlayedAt;

  /// Procedural-art seed colour for cards.
  final Color seedColor;

  @override
  bool operator ==(Object other) =>
      other is SukoonSmartTrack &&
      other.id == id &&
      other.title == title &&
      other.artist == artist &&
      other.genre == genre &&
      other.energy == energy &&
      other.duration == duration &&
      other.playCount == playCount;

  @override
  int get hashCode =>
      Object.hash(id, title, artist, genre, energy, duration, playCount);

  /// SIMULATED sample library spanning moods, energy and dayparts.
  static const List<SukoonSmartTrack> samples = <SukoonSmartTrack>[
    SukoonSmartTrack(
      id: 't1',
      title: 'نسيم الفجر',
      artist: 'ليان الحارة',
      genre: 'طرب',
      moods: <SukoonTrackMood>{SukoonTrackMood.calm},
      dayparts: <SukoonDaypart>{SukoonDaypart.dawn, SukoonDaypart.morning},
      energy: 0.22,
      tempoBpm: 72,
      duration: Duration(minutes: 4, seconds: 12),
      playCount: 31,
    ),
    SukoonSmartTrack(
      id: 't2',
      title: 'مكتب هادئ',
      artist: 'أوتار المدينة',
      genre: 'بيانو',
      moods: <SukoonTrackMood>{SukoonTrackMood.focus, SukoonTrackMood.calm},
      dayparts: <SukoonDaypart>{SukoonDaypart.morning, SukoonDaypart.afternoon},
      energy: 0.35,
      tempoBpm: 84,
      duration: Duration(minutes: 3, seconds: 48),
      playCount: 54,
    ),
    SukoonSmartTrack(
      id: 't3',
      title: 'ركضة الصباح',
      artist: 'نبض الشارع',
      genre: 'بوب',
      moods: <SukoonTrackMood>{
        SukoonTrackMood.energetic,
        SukoonTrackMood.joyful,
      },
      dayparts: <SukoonDaypart>{SukoonDaypart.morning},
      energy: 0.88,
      tempoBpm: 128,
      duration: Duration(minutes: 3, seconds: 5),
      playCount: 19,
    ),
    SukoonSmartTrack(
      id: 't4',
      title: 'قهوة المساء',
      artist: 'ليان الحارة',
      genre: 'جاز',
      moods: <SukoonTrackMood>{SukoonTrackMood.calm, SukoonTrackMood.romantic},
      dayparts: <SukoonDaypart>{SukoonDaypart.evening},
      energy: 0.41,
      tempoBpm: 92,
      duration: Duration(minutes: 4, seconds: 40),
      playCount: 42,
      seedColor: _clay,
    ),
    SukoonSmartTrack(
      id: 't5',
      title: 'ليل طويل',
      artist: 'سهر النيل',
      genre: 'طرب',
      moods: <SukoonTrackMood>{
        SukoonTrackMood.melancholy,
        SukoonTrackMood.calm,
      },
      dayparts: <SukoonDaypart>{SukoonDaypart.night},
      energy: 0.28,
      tempoBpm: 68,
      duration: Duration(minutes: 5, seconds: 20),
      playCount: 27,
    ),
    SukoonSmartTrack(
      id: 't6',
      title: 'شمس الظهيرة',
      artist: 'نبض الشارع',
      genre: 'بوب',
      moods: <SukoonTrackMood>{SukoonTrackMood.joyful},
      dayparts: <SukoonDaypart>{SukoonDaypart.afternoon},
      energy: 0.72,
      tempoBpm: 116,
      duration: Duration(minutes: 3, seconds: 22),
      playCount: 12,
    ),
    SukoonSmartTrack(
      id: 't7',
      title: 'تركيز عميق',
      artist: 'أوتار المدينة',
      genre: 'بيانو',
      moods: <SukoonTrackMood>{SukoonTrackMood.focus},
      dayparts: <SukoonDaypart>{SukoonDaypart.afternoon, SukoonDaypart.evening},
      energy: 0.3,
      tempoBpm: 78,
      duration: Duration(minutes: 6, seconds: 2),
      playCount: 63,
    ),
    SukoonSmartTrack(
      id: 't8',
      title: 'نبض الليل',
      artist: 'دي جي سكون',
      genre: 'إلكتروني',
      moods: <SukoonTrackMood>{SukoonTrackMood.energetic},
      dayparts: <SukoonDaypart>{SukoonDaypart.night, SukoonDaypart.evening},
      energy: 0.94,
      tempoBpm: 132,
      duration: Duration(minutes: 3, seconds: 44),
      playCount: 8,
    ),
  ];
}

/// How a generated playlist is ordered. [bestMatch] is the engine's
/// score; the rest are plain, predictable orderings.
enum SukoonSmartSort {
  bestMatch('الأقرب لطلبك'),
  energyAsc('من الأهدأ للأنشط'),
  energyDesc('من الأنشط للأهدأ'),
  mostPlayed('الأكثر استماعًا'),
  title('أبجدي');

  const SukoonSmartSort(this.labelAr);

  final String labelAr;
}

/// The recipe for a smart playlist. Every empty filter means "any";
/// set only what you care about. All filters combine with AND.
@immutable
class SukoonSmartPlaylistRules {
  const SukoonSmartPlaylistRules({
    this.name,
    this.moods = const <SukoonTrackMood>{},
    this.genres = const <String>{},
    this.minEnergy = 0,
    this.maxEnergy = 1,
    this.targetEnergy,
    this.dayparts = const <SukoonDaypart>{},
    this.maxTracks = 25,
    this.minPlayCount = 0,
    this.excludePlayedWithin,
    this.sort = SukoonSmartSort.bestMatch,
  }) : assert(minEnergy >= 0 && minEnergy <= 1),
       assert(maxEnergy >= 0 && maxEnergy <= 1),
       assert(maxTracks > 0);

  /// Display name; the generator derives an Arabic one when null.
  final String? name;

  /// Track must carry at least one of these moods (empty = any).
  final Set<SukoonTrackMood> moods;

  /// Track genre must be one of these, case-insensitive (empty = any).
  final Set<String> genres;

  /// Inclusive energy band, 0–1.
  final double minEnergy;
  final double maxEnergy;

  /// Energy the score gravitates toward; defaults to the band centre.
  final double? targetEnergy;

  /// Track must suit at least one of these times of day. Tracks with
  /// no declared dayparts suit any time and always pass.
  final Set<SukoonDaypart> dayparts;

  final int maxTracks;

  /// Only tracks played at least this often (0 = include unplayed).
  final int minPlayCount;

  /// Skip tracks played more recently than this (freshness guard).
  final Duration? excludePlayedWithin;

  final SukoonSmartSort sort;

  double get effectiveTargetEnergy =>
      targetEnergy ?? (minEnergy + maxEnergy) / 2;

  /// Whether [track] passes every filter at moment [now].
  bool matches(SukoonSmartTrack track, {DateTime? now}) {
    if (moods.isNotEmpty && track.moods.intersection(moods).isEmpty) {
      return false;
    }
    if (genres.isNotEmpty &&
        !genres.any(
          (String g) => g.trim().toLowerCase() == track.genre.toLowerCase(),
        )) {
      return false;
    }
    if (track.energy < minEnergy || track.energy > maxEnergy) return false;
    if (dayparts.isNotEmpty &&
        track.dayparts.isNotEmpty &&
        track.dayparts.intersection(dayparts).isEmpty) {
      return false;
    }
    if (track.playCount < minPlayCount) return false;
    if (excludePlayedWithin != null && track.lastPlayedAt != null) {
      final DateTime at = now ?? DateTime.now();
      if (at.difference(track.lastPlayedAt!) < excludePlayedWithin!) {
        return false;
      }
    }
    return true;
  }

  /// 0–100 closeness score for a track that already [matches]:
  /// mood overlap, energy closeness to target, daypart fit, genre
  /// hit and a small familiarity lift from play count.
  double score(SukoonSmartTrack track) {
    double s = 0;
    s += moods.isEmpty
        ? 25
        : 35 * (track.moods.intersection(moods).length / moods.length);
    s += 30 * (1 - (track.energy - effectiveTargetEnergy).abs());
    s += dayparts.isEmpty ? 10 : (track.dayparts.isEmpty ? 8 : 15);
    s += genres.isEmpty ? 5 : 10;
    s += min(10, track.playCount / 5);
    return s.clamp(0, 100);
  }

  /// Calm start: dawn/morning, low energy, gentle moods.
  static const SukoonSmartPlaylistRules morningCalm = SukoonSmartPlaylistRules(
    name: 'صباح هادئ',
    moods: <SukoonTrackMood>{SukoonTrackMood.calm, SukoonTrackMood.joyful},
    maxEnergy: 0.55,
    dayparts: <SukoonDaypart>{SukoonDaypart.dawn, SukoonDaypart.morning},
  );

  /// Deep-work flow: focus mood, low-mid energy, most-played first
  /// among equals via the score's familiarity lift.
  static const SukoonSmartPlaylistRules focusFlow = SukoonSmartPlaylistRules(
    name: 'تدفّق التركيز',
    moods: <SukoonTrackMood>{SukoonTrackMood.focus},
    minEnergy: 0.15,
    maxEnergy: 0.55,
  );

  /// Evening wind-down: calm/romantic/melancholy, evening + night.
  static const SukoonSmartPlaylistRules eveningWindDown =
      SukoonSmartPlaylistRules(
        name: 'سكون المساء',
        moods: <SukoonTrackMood>{
          SukoonTrackMood.calm,
          SukoonTrackMood.romantic,
          SukoonTrackMood.melancholy,
        },
        maxEnergy: 0.6,
        dayparts: <SukoonDaypart>{SukoonDaypart.evening, SukoonDaypart.night},
      );

  /// Workout: high energy only, hottest first.
  static const SukoonSmartPlaylistRules workout = SukoonSmartPlaylistRules(
    name: 'نبض التمرين',
    moods: <SukoonTrackMood>{SukoonTrackMood.energetic},
    minEnergy: 0.7,
    sort: SukoonSmartSort.energyDesc,
  );

  /// Rules for "right now": the current daypart with a sensible
  /// energy band for it (quiet at dawn/night, brighter midday).
  factory SukoonSmartPlaylistRules.forNow(DateTime now) {
    final SukoonDaypart part = SukoonDaypart.of(now);
    return switch (part) {
      SukoonDaypart.dawn || SukoonDaypart.night => SukoonSmartPlaylistRules(
        name: 'لوقت ${part.labelAr}',
        moods: const <SukoonTrackMood>{SukoonTrackMood.calm},
        maxEnergy: 0.5,
        dayparts: <SukoonDaypart>{part},
      ),
      SukoonDaypart.morning => SukoonSmartPlaylistRules(
        name: 'لوقت ${part.labelAr}',
        maxEnergy: 0.75,
        dayparts: <SukoonDaypart>{part},
      ),
      SukoonDaypart.afternoon => SukoonSmartPlaylistRules(
        name: 'لوقت ${part.labelAr}',
        moods: const <SukoonTrackMood>{SukoonTrackMood.focus},
        maxEnergy: 0.65,
        dayparts: <SukoonDaypart>{part},
      ),
      SukoonDaypart.evening => SukoonSmartPlaylistRules(
        name: 'لوقت ${part.labelAr}',
        maxEnergy: 0.7,
        dayparts: <SukoonDaypart>{part},
      ),
    };
  }
}

/// A generated smart playlist: the surviving tracks in order, plus a
/// plain-Arabic explanation of why they are there.
@immutable
class SukoonSmartPlaylist {
  const SukoonSmartPlaylist({
    required this.name,
    required this.rules,
    required this.tracks,
    required this.generatedAt,
    required this.reasonAr,
  });

  final String name;
  final SukoonSmartPlaylistRules rules;
  final List<SukoonSmartTrack> tracks;
  final DateTime generatedAt;

  /// «موسيقى هادئة لوقت المساء، طاقة منخفضة» — shown on the card.
  final String reasonAr;

  bool get isEmpty => tracks.isEmpty;
  int get trackCount => tracks.length;

  Duration get totalDuration => tracks.fold<Duration>(
    Duration.zero,
    (Duration sum, SukoonSmartTrack t) => sum + t.duration,
  );

  /// Mean energy 0–1 (0 for an empty playlist).
  double get averageEnergy => tracks.isEmpty
      ? 0
      : tracks.fold<double>(
              0,
              (double sum, SukoonSmartTrack t) => sum + t.energy,
            ) /
            tracks.length;

  String get summaryAr =>
      '$trackCount أغنية • ${_fmtDurationAr(totalDuration)}';
}

/// Deterministic smart-playlist generator: filter, score, order, cap.
/// Same library + same rules + same [now] = same playlist, always.
abstract final class SukoonSmartPlaylistGenerator {
  static SukoonSmartPlaylist generate(
    List<SukoonSmartTrack> library,
    SukoonSmartPlaylistRules rules, {
    DateTime? now,
  }) {
    final DateTime at = now ?? DateTime.now();
    final List<SukoonSmartTrack> kept =
        library
            .where((SukoonSmartTrack t) => rules.matches(t, now: at))
            .toList()
          ..sort((SukoonSmartTrack a, SukoonSmartTrack b) {
            final int primary = switch (rules.sort) {
              SukoonSmartSort.bestMatch =>
                rules.score(b).compareTo(rules.score(a)),
              SukoonSmartSort.energyAsc => a.energy.compareTo(b.energy),
              SukoonSmartSort.energyDesc => b.energy.compareTo(a.energy),
              SukoonSmartSort.mostPlayed => b.playCount.compareTo(a.playCount),
              SukoonSmartSort.title => a.title.compareTo(b.title),
            };
            if (primary != 0) return primary;
            final int byTitle = a.title.compareTo(b.title);
            return byTitle != 0 ? byTitle : a.id.compareTo(b.id);
          });
    final List<SukoonSmartTrack> capped = kept.length > rules.maxTracks
        ? kept.sublist(0, rules.maxTracks)
        : kept;
    return SukoonSmartPlaylist(
      name: rules.name ?? _deriveName(rules),
      rules: rules,
      tracks: List<SukoonSmartTrack>.unmodifiable(capped),
      generatedAt: at,
      reasonAr: _explain(rules),
    );
  }

  static String _deriveName(SukoonSmartPlaylistRules rules) {
    if (rules.dayparts.length == 1) {
      return 'موسيقى ${rules.dayparts.first.labelAr}';
    }
    if (rules.moods.length == 1) {
      return 'مزاج ${rules.moods.first.labelAr}';
    }
    return 'قائمة ذكية';
  }

  static String _explain(SukoonSmartPlaylistRules rules) {
    final List<String> parts = <String>[];
    if (rules.moods.isNotEmpty) {
      parts.add(
        'مزاج ${rules.moods.map((SukoonTrackMood m) => m.labelAr).join(' و')}',
      );
    }
    if (rules.dayparts.isNotEmpty) {
      parts.add(
        'لوقت ${rules.dayparts.map((SukoonDaypart d) => d.labelAr).join(' و')}',
      );
    }
    if (rules.genres.isNotEmpty) {
      parts.add('من ${rules.genres.join(' و')}');
    }
    final double target = rules.effectiveTargetEnergy;
    parts.add(
      target < 0.4
          ? 'طاقة منخفضة وهادئة'
          : target > 0.7
          ? 'طاقة عالية'
          : 'طاقة متوسطة متوازنة',
    );
    return parts.join('، ');
  }
}

/// Glass card for a [SukoonSmartPlaylist]: name, Arabic reason, track
/// count + total time, an average-energy meter and the first tracks.
/// [onPlay] / [onTap] are yours to wire to a real player.
class SukoonSmartPlaylistCard extends StatelessWidget {
  const SukoonSmartPlaylistCard({
    super.key,
    required this.playlist,
    this.dark = true,
    this.previewCount = 3,
    this.onPlay,
    this.onTap,
  });

  final SukoonSmartPlaylist playlist;
  final bool dark;

  /// How many leading tracks to list under the header.
  final int previewCount;
  final VoidCallback? onPlay;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    final List<SukoonSmartTrack> preview = playlist.tracks
        .take(max(0, previewCount))
        .toList();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: GestureDetector(
        onTap: onTap,
        child: _Glass(
          dark: dark,
          radius: 28,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const _SeedMark(size: 24),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          playlist.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _style(18, FontWeight.w800, ink),
                        ),
                        Text(
                          playlist.reasonAr,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _style(
                            12.5,
                            FontWeight.w500,
                            ink.withValues(alpha: 0.62),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onPlay != null)
                    GestureDetector(
                      onTap: onPlay,
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: const BoxDecoration(
                          color: _island,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: _gold,
                          size: 26,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.queue_music_rounded,
                    size: 16,
                    color: ink.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    playlist.summaryAr,
                    style: _style(
                      12.5,
                      FontWeight.w600,
                      ink.withValues(alpha: 0.75),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'الطاقة',
                    style: _style(
                      12,
                      FontWeight.w500,
                      ink.withValues(alpha: 0.55),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _EnergyDots(energy: playlist.averageEnergy, ink: ink),
                ],
              ),
              if (preview.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                for (int i = 0; i < preview.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == preview.length - 1 ? 0 : 8,
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: preview[i].seedColor,
                            borderRadius: _petal(11),
                          ),
                          child: const Center(child: _SeedMark(size: 15)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            preview[i].title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _style(14, FontWeight.w600, ink),
                          ),
                        ),
                        Text(
                          preview[i].artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _style(
                            12,
                            FontWeight.w500,
                            ink.withValues(alpha: 0.55),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _fmtDuration(preview[i].duration),
                          style: _style(
                            12,
                            FontWeight.w600,
                            ink.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              if (playlist.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'لا أغاني تطابق هذه القواعد بعد — جرّب تخفيف شرط',
                    style: _style(
                      13,
                      FontWeight.w500,
                      ink.withValues(alpha: 0.6),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Five quiet dots; filled count = energy, gold for the filled ones.
class _EnergyDots extends StatelessWidget {
  const _EnergyDots({required this.energy, required this.ink});

  final double energy;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final int filled = (energy.clamp(0.0, 1.0) * 5).round();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < 5; i++)
          Container(
            width: 7,
            height: 7,
            margin: EdgeInsets.only(left: i == 4 ? 0 : 4),
            decoration: BoxDecoration(
              color: i < filled ? _gold : ink.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Live-activity share — payload + square card
// ---------------------------------------------------------------------------

/// Everything needed to share "what I'm listening to" — as data.
/// [toJsonString] for APIs / deep links, [toShareText] for the system
/// share sheet. Sukoon builds the payload; your app shares it.
@immutable
class SukoonMusicSharePayload {
  const SukoonMusicSharePayload({
    required this.title,
    required this.artist,
    this.album,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.lyricLine,
    this.url,
    this.seedColor = _deep,
  });

  final String title;
  final String artist;
  final String? album;
  final Duration position;
  final Duration duration;

  /// The lyric line being sung right now, quoted on the card/text.
  final String? lyricLine;

  /// Optional deep link to the track in your app / store.
  final String? url;

  /// Album-art seed colour carried into the card.
  final Color seedColor;

  /// 0–1 playback progress (0 when duration is unknown).
  double get progress => duration.inMilliseconds <= 0
      ? 0
      : (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);

  String get progressLabel =>
      '${_fmtDuration(position)} / ${_fmtDuration(duration)}';

  Map<String, Object?> toJson() => <String, Object?>{
    'type': 'sukoon.music.share',
    'version': 23,
    'title': title,
    'artist': artist,
    if (album != null && album!.isNotEmpty) 'album': album,
    'positionMs': position.inMilliseconds,
    'durationMs': duration.inMilliseconds,
    'progress': double.parse(progress.toStringAsFixed(4)),
    if (lyricLine != null && lyricLine!.isNotEmpty) 'lyricLine': lyricLine,
    if (url != null && url!.isNotEmpty) 'url': url,
    'seedColor': seedColor.toARGB32(),
  };

  String toJsonString() => jsonEncode(toJson());

  factory SukoonMusicSharePayload.fromJson(Map<String, Object?> json) =>
      SukoonMusicSharePayload(
        title: json['title'] as String,
        artist: json['artist'] as String,
        album: json['album'] as String?,
        position: Duration(
          milliseconds: (json['positionMs'] as num?)?.toInt() ?? 0,
        ),
        duration: Duration(
          milliseconds: (json['durationMs'] as num?)?.toInt() ?? 0,
        ),
        lyricLine: json['lyricLine'] as String?,
        url: json['url'] as String?,
        seedColor: json['seedColor'] == null
            ? _deep
            : Color((json['seedColor'] as num).toInt()),
      );

  /// Plain-text share body, Arabic first:
  /// «أستمع الآن إلى …» + progress + lyric quote + link.
  String toShareText() {
    final StringBuffer b = StringBuffer()
      ..writeln('أستمع الآن إلى «$title» — $artist');
    if (album != null && album!.isNotEmpty) b.writeln('من ألبوم «$album»');
    if (duration > Duration.zero) b.writeln('عند $progressLabel');
    if (lyricLine != null && lyricLine!.isNotEmpty) {
      b.writeln('«$lyricLine»');
    }
    if (url != null && url!.isNotEmpty) b.writeln(url);
    b.write('— عبر سكون');
    return b.toString();
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonMusicSharePayload &&
      other.title == title &&
      other.artist == artist &&
      other.album == album &&
      other.position == position &&
      other.duration == duration &&
      other.lyricLine == lyricLine &&
      other.url == url &&
      other.seedColor == seedColor;

  @override
  int get hashCode => Object.hash(
    title,
    artist,
    album,
    position,
    duration,
    lyricLine,
    url,
    seedColor,
  );
}

/// Builds [SukoonMusicSharePayload]s from whatever your player knows.
abstract final class SukoonMusicShareGenerator {
  static SukoonMusicSharePayload payload({
    required String title,
    required String artist,
    String? album,
    Duration position = Duration.zero,
    Duration duration = Duration.zero,
    String? lyricLine,
    String? url,
    Color seedColor = _deep,
  }) => SukoonMusicSharePayload(
    title: title,
    artist: artist,
    album: album,
    position: position,
    duration: duration,
    lyricLine: lyricLine,
    url: url,
    seedColor: seedColor,
  );

  /// From a smart-playlist track + current position.
  static SukoonMusicSharePayload fromTrack(
    SukoonSmartTrack track, {
    Duration position = Duration.zero,
    String? lyricLine,
    String? url,
  }) => SukoonMusicSharePayload(
    title: track.title,
    artist: track.artist,
    position: position,
    duration: track.duration,
    lyricLine: lyricLine,
    url: url,
    seedColor: track.seedColor,
  );

  static String json({
    required String title,
    required String artist,
    String? album,
    Duration position = Duration.zero,
    Duration duration = Duration.zero,
    String? lyricLine,
    String? url,
  }) => payload(
    title: title,
    artist: artist,
    album: album,
    position: position,
    duration: duration,
    lyricLine: lyricLine,
    url: url,
  ).toJsonString();

  static String text({
    required String title,
    required String artist,
    String? album,
    Duration position = Duration.zero,
    Duration duration = Duration.zero,
    String? lyricLine,
    String? url,
  }) => payload(
    title: title,
    artist: artist,
    album: album,
    position: position,
    duration: duration,
    lyricLine: lyricLine,
    url: url,
  ).toShareText();
}

/// Square album-art style share card: matte duotone art with the gold
/// seed, song + artist, a progress hairline with times, the current
/// lyric as a quiet quote, and the Sukoon mark. Screenshot it, or
/// pair it with [SukoonMusicSharePayload.toShareText] in a share
/// sheet — [onShare] fires when the share chip is tapped.
class SukoonMusicShareCard extends StatelessWidget {
  const SukoonMusicShareCard({
    super.key,
    required this.payload,
    this.size,
    this.onShare,
  });

  final SukoonMusicSharePayload payload;

  /// Card edge length; null = fill the available width (still square).
  final double? size;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final Widget card = AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: _petal(34),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: <Color>[
                payload.seedColor,
                Color.lerp(payload.seedColor, _island, 0.55)!,
              ],
            ),
          ),
          child: Stack(
            children: <Widget>[
              // Oversized resting petal, flat and matte.
              Positioned(
                left: -46,
                top: -46,
                child: Opacity(
                  opacity: 0.16,
                  child: _SeedMark(size: 190, color: _ivory),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const _SeedMark(size: 22),
                          const SizedBox(width: 8),
                          Text(
                            'سكون',
                            style: _style(14, FontWeight.w800, _ivory),
                          ),
                          const Spacer(),
                          Text(
                            'أستمع الآن',
                            style: _style(
                              12,
                              FontWeight.w600,
                              _ivory.withValues(alpha: 0.72),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      if (payload.lyricLine != null &&
                          payload.lyricLine!.isNotEmpty) ...<Widget>[
                        Text(
                          '«${payload.lyricLine}»',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _style(
                            17,
                            FontWeight.w600,
                            _ivory.withValues(alpha: 0.88),
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      Text(
                        payload.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: _style(27, FontWeight.w800, _ivory, height: 1.3),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        payload.album == null || payload.album!.isEmpty
                            ? payload.artist
                            : '${payload.artist} • ${payload.album}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _style(
                          15,
                          FontWeight.w500,
                          _ivory.withValues(alpha: 0.75),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _ProgressHairline(progress: payload.progress),
                      const SizedBox(height: 7),
                      Row(
                        children: <Widget>[
                          Text(
                            _fmtDuration(payload.position),
                            style: _style(
                              12,
                              FontWeight.w600,
                              _ivory.withValues(alpha: 0.8),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _fmtDuration(payload.duration),
                            style: _style(
                              12,
                              FontWeight.w600,
                              _ivory.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                      if (onShare != null) ...<Widget>[
                        const SizedBox(height: 16),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: GestureDetector(
                            onTap: onShare,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: _island.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: _ivory.withValues(alpha: 0.16),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    Icons.ios_share_rounded,
                                    size: 16,
                                    color: _gold,
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    'مشاركة',
                                    style: _style(13, FontWeight.w700, _ivory),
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
              ),
            ],
          ),
        ),
      ),
    );
    return size == null
        ? card
        : SizedBox(width: size, height: size, child: card);
  }
}
