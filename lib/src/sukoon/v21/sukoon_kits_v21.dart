// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v21 — kits v6: podcast, radio and audiobook, bigger.
///
/// Three full calm-glass listening screens. Each floats the black
/// island music mirror (v20) over an animated calm backdrop (v19),
/// builds its panels from frosted refraction glass (v18 tokens), and
/// reuses the v21 media family — output picker, sleep timer, badges —
/// instead of reinventing them:
///
///  * [SukoonPodcastKitV21] — show header with follow toggle, episode
///    list with listened progress + download marks, playback-speed
///    selector, and chapter marks that seek.
///  * [SukoonRadioKitV21] — live station hero with a calm «مباشر»
///    badge, genre filters, and a stations grid with favourites.
///  * [SukoonAudiobookKitV21] — book hero with overall progress,
///    chapter player with ±skip and speed, chapter list, and
///    bookmarks you can add at the current position.
///
/// One-liner shells: `const SukoonPodcastKitV21()` renders a complete
/// screen with simulated data; pass `preset` / `dark` to restyle and
/// `onAction` to observe every tap.
///
/// Honesty: shows, episodes, stations, books and listener counts are
/// *simulated* sample data (marked `SIMULATED`). Nothing is streamed,
/// fetched or sent; playback is local state plus `onAction` callbacks
/// your app wires to a real player.
///
/// House rules as v14–v20: frosted matte glass, black island, petal
/// corners, one subtle gold seed, Arabic RTL first, **no glow**.
library;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_refraction.dart';
import '../v18/sukoon_photo_theme_v18.dart';
import '../v19/sukoon_photo_theme_ext_v19.dart';
import '../v20/sukoon_media_playback_v20.dart';
import 'sukoon_media_notif_v21.dart';

// ---------------------------------------------------------------------------
// Shared kit chrome (mirrors the v20 kits theme)
// ---------------------------------------------------------------------------

class _KitTheme {
  _KitTheme(this.preset, {required this.dark});

  final SukoonPhotoThemePreset preset;
  final bool dark;

  Color get ink => dark ? preset.inkDark : preset.inkLight;
  Color get muted => ink.withValues(alpha: 0.66);
  Color get primary => dark ? preset.primaryDark : preset.primary;
  Color get accent => dark ? preset.accentDark : preset.accent;

  TextStyle title([double size = 26]) => TextStyle(
    fontFamilyFallback: const <String>[
      'packages/sukoon_ui/SukoonArabic',
      'SukoonArabic',
    ],
    fontSize: size,
    fontWeight: FontWeight.w800,
    color: ink,
    height: 1.3,
  );

  TextStyle body([double size = 14]) => TextStyle(
    fontFamilyFallback: const <String>[
      'packages/sukoon_ui/SukoonArabic',
      'SukoonArabic',
    ],
    fontSize: size,
    fontWeight: FontWeight.w500,
    color: muted,
    height: 1.5,
  );

  TextStyle strong([double size = 15]) => TextStyle(
    fontFamilyFallback: const <String>[
      'packages/sukoon_ui/SukoonArabic',
      'SukoonArabic',
    ],
    fontSize: size,
    fontWeight: FontWeight.w800,
    color: ink,
    height: 1.4,
  );

  Widget glass({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(18),
    VoidCallback? onTap,
  }) {
    return SukoonGlassRefraction(
      petal: true,
      seedDot: true,
      depthLevel: 2,
      tokens: preset.glassTokens(dark: dark),
      padding: padding,
      onTap: onTap,
      child: child,
    );
  }
}

BorderRadius _petal(double r) => BorderRadius.only(
  topRight: Radius.circular(r),
  topLeft: Radius.circular(r),
  bottomLeft: Radius.circular(r),
  bottomRight: Radius.circular(r * 0.32),
);

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.theme, this.text, {this.trailing});

  final _KitTheme theme;
  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 4),
      child: Row(
        children: <Widget>[
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: theme.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: theme.title(19))),
          if (trailing != null) Text(trailing!, style: theme.body(12.5)),
        ],
      ),
    );
  }
}

class _KitChip extends StatelessWidget {
  const _KitChip({
    required this.theme,
    required this.label,
    this.icon,
    this.selected = false,
    this.onTap,
  });

  final _KitTheme theme;
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color fg = selected ? const Color(0xFFF7F5EC) : theme.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? theme.primary : theme.ink.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected
                  ? theme.primary
                  : theme.ink.withValues(alpha: 0.10),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 6),
              ],
              Text(label, style: theme.strong(13).copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}

class _KitIconBtn extends StatelessWidget {
  const _KitIconBtn({
    required this.theme,
    required this.icon,
    required this.label,
    this.onTap,
    this.size = 42,
    this.filled = false,
  });

  final _KitTheme theme;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: filled ? theme.primary : theme.ink.withValues(alpha: 0.08),
            borderRadius: _petal(size * 0.38),
          ),
          child: Icon(
            icon,
            size: size * 0.52,
            color: filled ? const Color(0xFFF7F5EC) : theme.ink,
          ),
        ),
      ),
    );
  }
}

/// Hairline progress with gold fill (listened / overall progress).
class _KitProgress extends StatelessWidget {
  const _KitProgress({required this.theme, required this.value});

  final _KitTheme theme;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: theme.ink.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(99),
      ),
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: value.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: theme.accent,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
      ),
    );
  }
}

/// Seek slider for kit players (RTL-aware).
class _KitSlider extends StatelessWidget {
  const _KitSlider({
    required this.theme,
    required this.value,
    required this.onChanged,
    this.label,
  });

  final _KitTheme theme;
  final double value;
  final ValueChanged<double> onChanged;
  final String? label;

  void _set(BuildContext context, double dx, double width) {
    if (width <= 0) return;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    double f = (dx / width).clamp(0.0, 1.0);
    if (rtl) f = 1 - f;
    onChanged(f);
  }

  @override
  Widget build(BuildContext context) {
    final double v = value.clamp(0.0, 1.0);
    return Semantics(
      slider: true,
      label: label,
      value: '${(v * 100).round()}٪',
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails d) =>
                _set(context, d.localPosition.dx, c.maxWidth),
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                _set(context, d.localPosition.dx, c.maxWidth),
            child: SizedBox(
              height: 28,
              child: Stack(
                alignment: AlignmentDirectional.centerStart,
                children: <Widget>[
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: theme.ink.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: v,
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: theme.accent,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional(v * 2 - 1, 0),
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F5EC),
                        borderRadius: _petal(10),
                        border: Border.all(
                          color: theme.ink.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: theme.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Base state for the three kits: preset theme + backdrop scaffold
/// with the black island music mirror floating on top.
abstract class _MediaKitState<T extends StatefulWidget> extends State<T> {
  SukoonPhotoThemePreset? get preset;
  bool get dark;
  bool get animateBackdrop;
  DateTime? get nowOverride;
  ValueChanged<String>? get onAction;

  /// Track mirrored into the island (current episode / station / chapter).
  SukoonNowPlaying get islandTrack;

  late _KitTheme theme;

  SukoonPhotoThemePreset get presetOrDefault =>
      preset ?? SukoonPhotoThemeSamples.sageGarden.preset;

  @override
  void initState() {
    super.initState();
    theme = _KitTheme(presetOrDefault, dark: dark);
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    theme = _KitTheme(presetOrDefault, dark: dark);
  }

  void act(String action) => onAction?.call(action);

  Widget scaffold(List<Widget> children) {
    return SukoonAnimatedCalmBackdrop(
      preset: theme.preset,
      dark: theme.dark,
      animate: animateBackdrop,
      now: nowOverride,
      child: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 48),
            children: <Widget>[
              Center(
                child: SukoonIslandMusicMirror(
                  track: islandTrack,
                  expanded: true,
                  onPlayPause: () => act('islandPlayPause'),
                ),
              ),
              const SizedBox(height: 22),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  /// Output + sleep-timer buttons wired to the v21 sheets.
  Widget outputSleepRow() {
    return Row(
      children: <Widget>[
        Expanded(
          child: _KitChip(
            theme: theme,
            label: 'إخراج الصوت',
            icon: Icons.airplay_rounded,
            onTap: () {
              act('output');
              SukoonOutputPicker.show(
                context,
                dark: dark,
                onSelect: (SukoonOutputDevice d) => act('output:${d.id}'),
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _KitChip(
            theme: theme,
            label: 'مؤقّت النوم',
            icon: Icons.bedtime_rounded,
            onTap: () {
              act('sleepTimer');
              SukoonSleepTimerSheet.show(
                context,
                dark: dark,
                onSelect: (Duration? d, bool fade) {
                  act('sleep:${d?.inMinutes ?? -1}');
                  Navigator.of(context).pop();
                },
              );
            },
          ),
        ),
      ],
    );
  }

  /// Speed selector shared by podcast + audiobook.
  Widget speedRow(double speed, ValueChanged<double> onSpeed) {
    const List<double> speeds = <double>[0.75, 1, 1.25, 1.5, 2];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final double s in speeds)
          _KitChip(
            theme: theme,
            label: s == 1 ? '١× عادية' : '${s}×',
            icon: s == speed ? Icons.speed_rounded : null,
            selected: s == speed,
            onTap: () {
              onSpeed(s);
              act('speed:$s');
            },
          ),
      ],
    );
  }
}

String _fmtLong(Duration d) {
  if (d.inHours > 0) {
    final int m = d.inMinutes % 60;
    return '${d.inHours} س ${m > 0 ? '$m د' : ''}'.trim();
  }
  if (d.inMinutes > 0) return '${d.inMinutes} د';
  return '${d.inSeconds} ث';
}

// ---------------------------------------------------------------------------
// Models (SIMULATED sample data)
// ---------------------------------------------------------------------------

/// A chapter mark inside an episode / audiobook chapter.
@immutable
class SukoonChapterMark {
  const SukoonChapterMark({required this.at, required this.title});

  final Duration at;
  final String title;
}

/// One podcast episode.
@immutable
class SukoonPodcastEpisode {
  const SukoonPodcastEpisode({
    required this.id,
    required this.title,
    required this.descriptionAr,
    required this.duration,
    required this.publishedLabel,
    this.listenedProgress = 0,
    this.isNew = false,
    this.chapters = const <SukoonChapterMark>[],
  });

  final String id;
  final String title;
  final String descriptionAr;
  final Duration duration;
  final String publishedLabel;

  /// 0–1 already listened.
  final double listenedProgress;
  final bool isNew;
  final List<SukoonChapterMark> chapters;

  Duration get remaining => Duration(
    milliseconds:
        (duration.inMilliseconds * (1 - listenedProgress.clamp(0.0, 1.0)))
            .round(),
  );

  /// SIMULATED episodes of the house show.
  static const List<SukoonPodcastEpisode> samples = <SukoonPodcastEpisode>[
    SukoonPodcastEpisode(
      id: 'ep12',
      title: 'الحلقة ١٢ — بيوت تتنفّس',
      descriptionAr: 'كيف تصمَّم البيوت العربية لتتنفّس: ظلّ، وهواء، وهدوء.',
      duration: Duration(minutes: 42, seconds: 18),
      publishedLabel: 'اليوم',
      listenedProgress: 0.38,
      isNew: true,
      chapters: <SukoonChapterMark>[
        SukoonChapterMark(at: Duration.zero, title: 'مقدّمة هادئة'),
        SukoonChapterMark(
          at: Duration(minutes: 6, seconds: 40),
          title: 'الفناء الداخلي',
        ),
        SukoonChapterMark(
          at: Duration(minutes: 18, seconds: 5),
          title: 'المشربيّة والضوء',
        ),
        SukoonChapterMark(
          at: Duration(minutes: 31, seconds: 22),
          title: 'أسئلة المستمعين',
        ),
      ],
    ),
    SukoonPodcastEpisode(
      id: 'ep11',
      title: 'الحلقة ١١ — قهوة على مهل',
      descriptionAr: 'طقوس القهوة العربية من التحميص إلى أول رشفة.',
      duration: Duration(minutes: 35, seconds: 47),
      publishedLabel: 'قبل أسبوع',
      listenedProgress: 1,
      chapters: <SukoonChapterMark>[
        SukoonChapterMark(at: Duration.zero, title: 'حكاية البنّ'),
        SukoonChapterMark(at: Duration(minutes: 14), title: 'الدلة والفنجان'),
      ],
    ),
    SukoonPodcastEpisode(
      id: 'ep10',
      title: 'الحلقة ١٠ — مكتبات الليل',
      descriptionAr: 'مكتبات تفتح أبوابها بعد منتصف الليل، ولماذا نحبّها.',
      duration: Duration(minutes: 48, seconds: 3),
      publishedLabel: 'قبل أسبوعين',
      listenedProgress: 0.12,
    ),
    SukoonPodcastEpisode(
      id: 'ep9',
      title: 'الحلقة ٩ — البحر في الأغنية',
      descriptionAr: 'من أغاني الصيّادين إلى فرقة الساحل: البحر صديقًا.',
      duration: Duration(minutes: 39, seconds: 29),
      publishedLabel: 'قبل ٣ أسابيع',
    ),
  ];
}

/// One radio station.
@immutable
class SukoonRadioStation {
  const SukoonRadioStation({
    required this.id,
    required this.nameAr,
    required this.frequency,
    required this.genreAr,
    this.nowPlayingAr,
    this.isLive = true,
    this.listenersLabel,
    this.artColors = const <Color>[Color(0xFF3E5C48), Color(0xFFC9A86A)],
  });

  final String id;
  final String nameAr;

  /// e.g. `٩٨٫٥ FM` (display string, simulated).
  final String frequency;
  final String genreAr;
  final String? nowPlayingAr;
  final bool isLive;
  final String? listenersLabel;
  final List<Color> artColors;

  /// SIMULATED stations.
  static const List<SukoonRadioStation> samples = <SukoonRadioStation>[
    SukoonRadioStation(
      id: 'sukoon-fm',
      nameAr: 'سكون FM',
      frequency: '٩٨٫٥ FM',
      genreAr: 'هادئ',
      nowPlayingAr: 'ليل الزيتون — فرقة الساحل',
      listenersLabel: '١٢ ألف يستمع الآن',
    ),
    SukoonRadioStation(
      id: 'sahil',
      nameAr: 'راديو الساحل',
      frequency: '١٠١٫٢ FM',
      genreAr: 'طرب',
      nowPlayingAr: 'موج خفيف — ليان حدّاد',
      listenersLabel: '٨ آلاف يستمع الآن',
      artColors: <Color>[Color(0xFF2F4A4A), Color(0xFF9DB8A4)],
    ),
    SukoonRadioStation(
      id: 'sabah',
      nameAr: 'صباح المدينة',
      frequency: '٩٢٫٧ FM',
      genreAr: 'أخبار',
      nowPlayingAr: 'نشرة الصباح والطقس',
      listenersLabel: '٢٠ ألف يستمع الآن',
      artColors: <Color>[Color(0xFF5A4A2F), Color(0xFFC9A86A)],
    ),
    SukoonRadioStation(
      id: 'qahwa',
      nameAr: 'قهوة وعود',
      frequency: '١٠٥٫٩ FM',
      genreAr: 'طرب',
      nowPlayingAr: 'تقاسيم عود — عمر ناصر',
      listenersLabel: '٥ آلاف يستمع الآن',
      artColors: <Color>[Color(0xFF4A3428), Color(0xFFB98A5E)],
    ),
    SukoonRadioStation(
      id: 'layl',
      nameAr: 'ليل هادئ',
      frequency: '٨٩٫١ FM',
      genreAr: 'هادئ',
      nowPlayingAr: 'بيانو وبحر — بثّ ليلي',
      listenersLabel: '٣ آلاف يستمع الآن',
      artColors: <Color>[Color(0xFF26332B), Color(0xFF8FA98F)],
    ),
    SukoonRadioStation(
      id: 'riada',
      nameAr: 'راديو الرياضة',
      frequency: '٩٥٫٣ FM',
      genreAr: 'رياضة',
      nowPlayingAr: 'تحليل ما قبل المباراة',
      isLive: false,
      listenersLabel: 'يبدأ البثّ ٧ مساءً',
      artColors: <Color>[Color(0xFF33413A), Color(0xFF7A9B76)],
    ),
  ];
}

/// One audiobook chapter.
@immutable
class SukoonBookChapter {
  const SukoonBookChapter({
    required this.id,
    required this.title,
    required this.duration,
    this.listenedProgress = 0,
  });

  final String id;
  final String title;
  final Duration duration;

  /// 0–1 listened (1 = finished).
  final double listenedProgress;

  bool get finished => listenedProgress >= 1;
}

/// A saved audiobook bookmark.
@immutable
class SukoonBookmark {
  const SukoonBookmark({
    required this.id,
    required this.chapterTitle,
    required this.at,
    this.noteAr,
  });

  final String id;
  final String chapterTitle;
  final Duration at;
  final String? noteAr;
}

/// The house audiobook (SIMULATED).
@immutable
class SukoonAudiobook {
  const SukoonAudiobook({
    required this.title,
    required this.authorAr,
    required this.narratorAr,
    required this.chapters,
    this.artColors = const <Color>[Color(0xFF3E5C48), Color(0xFFC9A86A)],
  });

  final String title;
  final String authorAr;
  final String narratorAr;
  final List<SukoonBookChapter> chapters;
  final List<Color> artColors;

  Duration get totalDuration => chapters.fold(
    Duration.zero,
    (Duration sum, SukoonBookChapter c) => sum + c.duration,
  );

  double get overallProgress {
    final int total = totalDuration.inMilliseconds;
    if (total == 0) return 0;
    final double done = chapters.fold(
      0.0,
      (double sum, SukoonBookChapter c) =>
          sum + c.duration.inMilliseconds * c.listenedProgress.clamp(0.0, 1.0),
    );
    return (done / total).clamp(0.0, 1.0);
  }

  static const SukoonAudiobook sample = SukoonAudiobook(
    title: 'بيت على الساحل',
    authorAr: 'نورا الحداد',
    narratorAr: 'بصوت: كريم سليم',
    chapters: <SukoonBookChapter>[
      SukoonBookChapter(
        id: 'ch1',
        title: 'الفصل الأول — الوصول',
        duration: Duration(minutes: 24, seconds: 10),
        listenedProgress: 1,
      ),
      SukoonBookChapter(
        id: 'ch2',
        title: 'الفصل الثاني — الحديقة',
        duration: Duration(minutes: 28, seconds: 44),
        listenedProgress: 1,
      ),
      SukoonBookChapter(
        id: 'ch3',
        title: 'الفصل الثالث — رسائل قديمة',
        duration: Duration(minutes: 31, seconds: 5),
        listenedProgress: 0.46,
      ),
      SukoonBookChapter(
        id: 'ch4',
        title: 'الفصل الرابع — عاصفة خفيفة',
        duration: Duration(minutes: 26, seconds: 38),
      ),
      SukoonBookChapter(
        id: 'ch5',
        title: 'الفصل الخامس — ضوء الصباح',
        duration: Duration(minutes: 29, seconds: 52),
      ),
      SukoonBookChapter(
        id: 'ch6',
        title: 'الفصل السادس — الباب المفتوح',
        duration: Duration(minutes: 33, seconds: 17),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Podcast kit v21
// ---------------------------------------------------------------------------

/// Podcast kit v6: show header, now-playing episode with chapters
/// and speed, episode list with progress + downloads.
///
/// SIMULATED data; `const SukoonPodcastKitV21()` is a complete screen.
class SukoonPodcastKitV21 extends StatefulWidget {
  const SukoonPodcastKitV21({
    super.key,
    this.preset,
    this.dark = false,
    this.animateBackdrop = true,
    this.now,
    this.showTitle = 'بودكاست سكون',
    this.showDescriptionAr =
        'حكايات هادئة عن البيوت والبحر والقهوة — حلقة كل خميس.',
    this.episodes = SukoonPodcastEpisode.samples,
    this.onAction,
  });

  final SukoonPhotoThemePreset? preset;
  final bool dark;
  final bool animateBackdrop;
  final DateTime? now;
  final String showTitle;
  final String showDescriptionAr;
  final List<SukoonPodcastEpisode> episodes;
  final ValueChanged<String>? onAction;

  @override
  State<SukoonPodcastKitV21> createState() => _SukoonPodcastKitV21State();
}

class _SukoonPodcastKitV21State extends _MediaKitState<SukoonPodcastKitV21> {
  int _current = 0;
  bool _playing = true;
  bool _following = true;
  double _speed = 1;
  late Duration _position;
  final Set<String> _downloaded = <String>{'ep11'};

  @override
  SukoonPhotoThemePreset? get preset => widget.preset;
  @override
  bool get dark => widget.dark;
  @override
  bool get animateBackdrop => widget.animateBackdrop;
  @override
  DateTime? get nowOverride => widget.now;
  @override
  ValueChanged<String>? get onAction => widget.onAction;

  SukoonPodcastEpisode get _episode => widget.episodes[_current];

  @override
  SukoonNowPlaying get islandTrack => SukoonNowPlaying(
    title: _episode.title,
    artist: widget.showTitle,
    position: _position,
    duration: _episode.duration,
    isPlaying: _playing,
  );

  @override
  void initState() {
    super.initState();
    _position = Duration(
      milliseconds:
          (_episode.duration.inMilliseconds * _episode.listenedProgress)
              .round(),
    );
  }

  void _playEpisode(int index) {
    setState(() {
      _current = index;
      _playing = true;
      final SukoonPodcastEpisode e = widget.episodes[index];
      _position = e.listenedProgress >= 1
          ? Duration.zero
          : Duration(
              milliseconds: (e.duration.inMilliseconds * e.listenedProgress)
                  .round(),
            );
    });
    act('playEpisode:${widget.episodes[index].id}');
  }

  Widget _showHeader() {
    return theme.glass(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonAlbumArt(
            track: SukoonNowPlaying(title: widget.showTitle, artist: 'سكون'),
            size: 96,
            radius: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(widget.showTitle, style: theme.title(23)),
                    ),
                    SukoonCountBadge(
                      spec: SukoonBadgeSpec(
                        count: widget.episodes
                            .where((SukoonPodcastEpisode e) => e.isNew)
                            .length,
                      ),
                      dark: dark,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(widget.showDescriptionAr, style: theme.body(13.5)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _KitChip(
                      theme: theme,
                      label: _following ? 'تتابع البرنامج' : 'تابع البرنامج',
                      icon: _following
                          ? Icons.check_rounded
                          : Icons.add_rounded,
                      selected: _following,
                      onTap: () {
                        setState(() => _following = !_following);
                        act(_following ? 'follow' : 'unfollow');
                      },
                    ),
                    _KitChip(
                      theme: theme,
                      label: '${widget.episodes.length} حلقات',
                      icon: Icons.podcasts_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _player() {
    final SukoonPodcastEpisode e = _episode;
    final double progress = e.duration.inMilliseconds == 0
        ? 0
        : (_position.inMilliseconds / e.duration.inMilliseconds).clamp(
            0.0,
            1.0,
          );
    final Duration remainingAtSpeed = Duration(
      milliseconds: ((e.duration - _position).inMilliseconds / _speed).round(),
    );
    return theme.glass(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(e.title, style: theme.title(19))),
              if (e.isNew)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.accent.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'جديدة',
                    style: theme.strong(11.5).copyWith(color: theme.accent),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(e.descriptionAr, style: theme.body(13.5)),
          const SizedBox(height: 14),
          _KitSlider(
            theme: theme,
            value: progress,
            label: 'موضع الحلقة',
            onChanged: (double v) {
              setState(
                () => _position = Duration(
                  milliseconds: (e.duration.inMilliseconds * v).round(),
                ),
              );
              act('seek');
            },
          ),
          Row(
            children: <Widget>[
              Text(
                SukoonNowPlaying.formatTime(_position),
                style: theme.body(12.5),
              ),
              const Spacer(),
              Text(
                'المتبقّي ${_fmtLong(remainingAtSpeed)} بسرعة ${_speed}×',
                style: theme.body(12.5),
              ),
              const Spacer(),
              Text(
                SukoonNowPlaying.formatTime(e.duration),
                style: theme.body(12.5),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _KitIconBtn(
                theme: theme,
                icon: Icons.replay_10_rounded,
                label: 'رجوع ١٠ ثوانٍ',
                size: 48,
                onTap: () {
                  setState(() {
                    final Duration p = _position - const Duration(seconds: 10);
                    _position = p.isNegative ? Duration.zero : p;
                  });
                  act('back10');
                },
              ),
              const SizedBox(width: 14),
              GestureDetector(
                onTap: () {
                  setState(() => _playing = !_playing);
                  act(_playing ? 'play' : 'pause');
                },
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: theme.primary,
                    borderRadius: _petal(24),
                  ),
                  child: Icon(
                    _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 36,
                    color: const Color(0xFFF7F5EC),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              _KitIconBtn(
                theme: theme,
                icon: Icons.forward_30_rounded,
                label: 'تقديم ٣٠ ثانية',
                size: 48,
                onTap: () {
                  setState(() {
                    final Duration p = _position + const Duration(seconds: 30);
                    _position = p > e.duration ? e.duration : p;
                  });
                  act('forward30');
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('سرعة التشغيل', style: theme.strong(13.5)),
          const SizedBox(height: 8),
          speedRow(_speed, (double s) => setState(() => _speed = s)),
          if (e.chapters.isNotEmpty) ...<Widget>[
            const SizedBox(height: 18),
            Text('فصول الحلقة', style: theme.strong(13.5)),
            const SizedBox(height: 8),
            for (final SukoonChapterMark ch in e.chapters)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _position = ch.at;
                      _playing = true;
                    });
                    act('chapter:${ch.title}');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: _position >= ch.at
                          ? theme.accent.withValues(alpha: 0.14)
                          : theme.ink.withValues(alpha: 0.045),
                      borderRadius: _petal(16),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.bookmark_rounded,
                          size: 17,
                          color: theme.accent,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(ch.title, style: theme.strong(14)),
                        ),
                        Text(
                          SukoonNowPlaying.formatTime(ch.at),
                          style: theme.body(12.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 8),
          outputSleepRow(),
        ],
      ),
    );
  }

  Widget _episodeRow(SukoonPodcastEpisode e, int index) {
    final bool isCurrent = index == _current;
    final bool downloaded = _downloaded.contains(e.id);
    return theme.glass(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      onTap: () => _playEpisode(index),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: isCurrent
                      ? theme.primary
                      : theme.ink.withValues(alpha: 0.08),
                  borderRadius: _petal(16),
                ),
                child: Icon(
                  isCurrent && _playing
                      ? Icons.graphic_eq_rounded
                      : Icons.play_arrow_rounded,
                  size: 24,
                  color: isCurrent ? const Color(0xFFF7F5EC) : theme.ink,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            e.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.strong(15.5),
                          ),
                        ),
                        if (e.isNew) ...<Widget>[
                          const SizedBox(width: 8),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: theme.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      e.descriptionAr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.body(13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${e.publishedLabel} · ${_fmtLong(e.duration)}'
                      '${e.listenedProgress >= 1
                          ? ' · سمعتها كاملة'
                          : e.listenedProgress > 0
                          ? ' · تبقّى ${_fmtLong(e.remaining)}'
                          : ''}',
                      style: theme.body(12),
                    ),
                  ],
                ),
              ),
              _KitIconBtn(
                theme: theme,
                icon: downloaded
                    ? Icons.download_done_rounded
                    : Icons.download_rounded,
                label: downloaded ? 'منزّلة' : 'تنزيل الحلقة',
                size: 38,
                filled: downloaded,
                onTap: () {
                  setState(() {
                    if (downloaded) {
                      _downloaded.remove(e.id);
                    } else {
                      _downloaded.add(e.id);
                    }
                  });
                  act(
                    downloaded ? 'removeDownload:${e.id}' : 'download:${e.id}',
                  );
                },
              ),
            ],
          ),
          if (e.listenedProgress > 0 && e.listenedProgress < 1) ...<Widget>[
            const SizedBox(height: 12),
            _KitProgress(theme: theme, value: e.listenedProgress),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return scaffold(<Widget>[
      _showHeader(),
      const SizedBox(height: 20),
      _SectionTitle(theme, 'تُشغَّل الآن'),
      _player(),
      const SizedBox(height: 20),
      _SectionTitle(theme, 'الحلقات', trailing: '${_downloaded.length} منزّلة'),
      for (int i = 0; i < widget.episodes.length; i++) ...<Widget>[
        _episodeRow(widget.episodes[i], i),
        const SizedBox(height: 12),
      ],
    ]);
  }
}

// ---------------------------------------------------------------------------
// Radio kit v21
// ---------------------------------------------------------------------------

/// Radio kit v6: live station hero, genre filters, stations grid
/// with favourites, volume + output + sleep timer.
///
/// SIMULATED stations; `const SukoonRadioKitV21()` is complete.
class SukoonRadioKitV21 extends StatefulWidget {
  const SukoonRadioKitV21({
    super.key,
    this.preset,
    this.dark = false,
    this.animateBackdrop = true,
    this.now,
    this.stations = SukoonRadioStation.samples,
    this.onAction,
  });

  final SukoonPhotoThemePreset? preset;
  final bool dark;
  final bool animateBackdrop;
  final DateTime? now;
  final List<SukoonRadioStation> stations;
  final ValueChanged<String>? onAction;

  @override
  State<SukoonRadioKitV21> createState() => _SukoonRadioKitV21State();
}

class _SukoonRadioKitV21State extends _MediaKitState<SukoonRadioKitV21> {
  int _current = 0;
  bool _playing = true;
  double _volume = 0.6;
  String _genre = 'الكل';
  final Set<String> _favorites = <String>{'sukoon-fm', 'layl'};

  @override
  SukoonPhotoThemePreset? get preset => widget.preset;
  @override
  bool get dark => widget.dark;
  @override
  bool get animateBackdrop => widget.animateBackdrop;
  @override
  DateTime? get nowOverride => widget.now;
  @override
  ValueChanged<String>? get onAction => widget.onAction;

  SukoonRadioStation get _station => widget.stations[_current];

  @override
  SukoonNowPlaying get islandTrack => SukoonNowPlaying(
    title: _station.nowPlayingAr ?? _station.nameAr,
    artist: '${_station.nameAr} · ${_station.frequency}',
    artColors: _station.artColors,
    isPlaying: _playing,
  );

  List<String> get _genres => <String>[
    'الكل',
    ...<String>{for (final SukoonRadioStation s in widget.stations) s.genreAr},
    'المفضّلة',
  ];

  List<SukoonRadioStation> get _visible {
    if (_genre == 'الكل') return widget.stations;
    if (_genre == 'المفضّلة') {
      return widget.stations
          .where((SukoonRadioStation s) => _favorites.contains(s.id))
          .toList();
    }
    return widget.stations
        .where((SukoonRadioStation s) => s.genreAr == _genre)
        .toList();
  }

  Widget _liveBadge(bool live) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: live
            ? const Color(0xFF8C4A3C).withValues(alpha: 0.16)
            : theme.ink.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: live
                  ? const Color(0xFF8C4A3C)
                  : theme.muted.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            live ? 'مباشر' : 'غير مباشر',
            style: theme
                .strong(11.5)
                .copyWith(color: live ? const Color(0xFF8C4A3C) : theme.muted),
          ),
        ],
      ),
    );
  }

  Widget _hero() {
    final SukoonRadioStation s = _station;
    final bool fav = _favorites.contains(s.id);
    return theme.glass(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SukoonAlbumArt(
                track: SukoonNowPlaying(
                  title: s.nameAr,
                  artist: s.frequency,
                  artColors: s.artColors,
                ),
                size: 104,
                radius: 26,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        _liveBadge(s.isLive),
                        const SizedBox(width: 8),
                        Text(s.frequency, style: theme.body(12.5)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(s.nameAr, style: theme.title(24)),
                    const SizedBox(height: 3),
                    Text(s.nowPlayingAr ?? s.genreAr, style: theme.body(14)),
                    if (s.listenersLabel != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.headphones_rounded,
                            size: 15,
                            color: theme.muted,
                          ),
                          const SizedBox(width: 5),
                          Text(s.listenersLabel!, style: theme.body(12.5)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              _KitIconBtn(
                theme: theme,
                icon: fav
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                label: 'المفضّلة',
                filled: fav,
                onTap: () {
                  setState(() {
                    if (fav) {
                      _favorites.remove(s.id);
                    } else {
                      _favorites.add(s.id);
                    }
                  });
                  act(fav ? 'unfavorite:${s.id}' : 'favorite:${s.id}');
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _KitIconBtn(
                theme: theme,
                icon: Icons.skip_previous_rounded,
                label: 'المحطة السابقة',
                size: 48,
                onTap: () {
                  setState(
                    () => _current =
                        (_current - 1 + widget.stations.length) %
                        widget.stations.length,
                  );
                  act('station:${_station.id}');
                },
              ),
              const SizedBox(width: 14),
              GestureDetector(
                onTap: () {
                  setState(() => _playing = !_playing);
                  act(_playing ? 'play' : 'pause');
                },
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: theme.primary,
                    borderRadius: _petal(24),
                  ),
                  child: Icon(
                    _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 36,
                    color: const Color(0xFFF7F5EC),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              _KitIconBtn(
                theme: theme,
                icon: Icons.skip_next_rounded,
                label: 'المحطة التالية',
                size: 48,
                onTap: () {
                  setState(
                    () => _current = (_current + 1) % widget.stations.length,
                  );
                  act('station:${_station.id}');
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Icon(
                _volume == 0
                    ? Icons.volume_off_rounded
                    : Icons.volume_up_rounded,
                size: 20,
                color: theme.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KitSlider(
                  theme: theme,
                  value: _volume,
                  label: 'مستوى الصوت',
                  onChanged: (double v) => setState(() => _volume = v),
                ),
              ),
              const SizedBox(width: 10),
              Text('${(_volume * 100).round()}٪', style: theme.strong(13)),
            ],
          ),
          const SizedBox(height: 10),
          outputSleepRow(),
        ],
      ),
    );
  }

  Widget _stationCard(SukoonRadioStation s) {
    final int index = widget.stations.indexOf(s);
    final bool isCurrent = index == _current;
    final bool fav = _favorites.contains(s.id);
    return theme.glass(
      padding: const EdgeInsets.all(14),
      onTap: () {
        setState(() {
          _current = index;
          _playing = true;
        });
        act('station:${s.id}');
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              SukoonAlbumArt(
                track: SukoonNowPlaying(
                  title: s.nameAr,
                  artist: s.frequency,
                  artColors: s.artColors,
                ),
                size: 52,
                radius: 16,
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (fav) {
                      _favorites.remove(s.id);
                    } else {
                      _favorites.add(s.id);
                    }
                  });
                  act(fav ? 'unfavorite:${s.id}' : 'favorite:${s.id}');
                },
                child: Icon(
                  fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  size: 20,
                  color: fav ? theme.accent : theme.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              if (isCurrent) ...<Widget>[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: theme.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  s.nameAr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.strong(15.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text('${s.frequency} · ${s.genreAr}', style: theme.body(12.5)),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _liveBadge(s.isLive),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<SukoonRadioStation> visible = _visible;
    return scaffold(<Widget>[
      Text('الراديو', style: theme.title(28)),
      const SizedBox(height: 4),
      Text(
        'محطات هادئة على مدار اليوم — اختر وابثّ بهدوء.',
        style: theme.body(14),
      ),
      const SizedBox(height: 18),
      _hero(),
      const SizedBox(height: 20),
      _SectionTitle(
        theme,
        'المحطات',
        trailing: '${visible.length} من ${widget.stations.length}',
      ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          for (final String g in _genres)
            _KitChip(
              theme: theme,
              label: g,
              icon: g == 'المفضّلة' ? Icons.favorite_rounded : null,
              selected: _genre == g,
              onTap: () {
                setState(() => _genre = g);
                act('genre:$g');
              },
            ),
        ],
      ),
      const SizedBox(height: 14),
      if (visible.isEmpty)
        theme.glass(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Column(
            children: <Widget>[
              Icon(Icons.radio_rounded, size: 34, color: theme.muted),
              const SizedBox(height: 10),
              Text('لا محطات هنا بعد', style: theme.title(17)),
              const SizedBox(height: 4),
              Text(
                'اضغط قلب أي محطة لتظهر في المفضّلة.',
                style: theme.body(13),
              ),
            ],
          ),
        )
      else
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final int cols = c.maxWidth >= 640 ? 3 : 2;
            const double gap = 12;
            final double w = (c.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: <Widget>[
                for (final SukoonRadioStation s in visible)
                  SizedBox(width: w, child: _stationCard(s)),
              ],
            );
          },
        ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Audiobook kit v21
// ---------------------------------------------------------------------------

/// Audiobook kit v6: book hero with overall progress, chapter player
/// with ±skip and speed, chapter list, and bookmarks.
///
/// SIMULATED book; `const SukoonAudiobookKitV21()` is complete.
class SukoonAudiobookKitV21 extends StatefulWidget {
  const SukoonAudiobookKitV21({
    super.key,
    this.preset,
    this.dark = false,
    this.animateBackdrop = true,
    this.now,
    this.book = SukoonAudiobook.sample,
    this.onAction,
  });

  final SukoonPhotoThemePreset? preset;
  final bool dark;
  final bool animateBackdrop;
  final DateTime? now;
  final SukoonAudiobook book;
  final ValueChanged<String>? onAction;

  @override
  State<SukoonAudiobookKitV21> createState() => _SukoonAudiobookKitV21State();
}

class _SukoonAudiobookKitV21State
    extends _MediaKitState<SukoonAudiobookKitV21> {
  late int _current;
  bool _playing = true;
  double _speed = 1;
  late Duration _position;
  late List<SukoonBookmark> _bookmarks;
  int _bookmarkSeq = 2;

  @override
  SukoonPhotoThemePreset? get preset => widget.preset;
  @override
  bool get dark => widget.dark;
  @override
  bool get animateBackdrop => widget.animateBackdrop;
  @override
  DateTime? get nowOverride => widget.now;
  @override
  ValueChanged<String>? get onAction => widget.onAction;

  SukoonBookChapter get _chapter => widget.book.chapters[_current];

  @override
  SukoonNowPlaying get islandTrack => SukoonNowPlaying(
    title: _chapter.title,
    artist: widget.book.title,
    artColors: widget.book.artColors,
    position: _position,
    duration: _chapter.duration,
    isPlaying: _playing,
  );

  @override
  void initState() {
    super.initState();
    final int firstUnfinished = widget.book.chapters.indexWhere(
      (SukoonBookChapter c) => !c.finished,
    );
    _current = firstUnfinished < 0 ? 0 : firstUnfinished;
    _position = Duration(
      milliseconds:
          (_chapter.duration.inMilliseconds * _chapter.listenedProgress)
              .round(),
    );
    _bookmarks = <SukoonBookmark>[
      const SukoonBookmark(
        id: 'bm1',
        chapterTitle: 'الفصل الثاني — الحديقة',
        at: Duration(minutes: 12, seconds: 8),
        noteAr: 'وصف الياسمين عند الباب',
      ),
      const SukoonBookmark(
        id: 'bm2',
        chapterTitle: 'الفصل الثالث — رسائل قديمة',
        at: Duration(minutes: 4, seconds: 51),
        noteAr: 'الرسالة الأولى',
      ),
    ];
  }

  void _playChapter(int index) {
    setState(() {
      _current = index;
      _playing = true;
      final SukoonBookChapter c = widget.book.chapters[index];
      _position = c.finished
          ? Duration.zero
          : Duration(
              milliseconds: (c.duration.inMilliseconds * c.listenedProgress)
                  .round(),
            );
    });
    act('playChapter:${widget.book.chapters[index].id}');
  }

  void _skip(Duration delta) {
    setState(() {
      final Duration p = _position + delta;
      _position = p.isNegative
          ? Duration.zero
          : p > _chapter.duration
          ? _chapter.duration
          : p;
    });
  }

  Widget _hero() {
    final SukoonAudiobook book = widget.book;
    final double overall = book.overallProgress;
    final Duration remaining = Duration(
      milliseconds: (book.totalDuration.inMilliseconds * (1 - overall)).round(),
    );
    return theme.glass(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SukoonAlbumArt(
                track: SukoonNowPlaying(
                  title: book.title,
                  artist: book.authorAr,
                  artColors: book.artColors,
                ),
                size: 112,
                radius: 26,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(book.title, style: theme.title(24)),
                    const SizedBox(height: 3),
                    Text('تأليف: ${book.authorAr}', style: theme.body(14)),
                    Text(book.narratorAr, style: theme.body(13)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        _KitChip(
                          theme: theme,
                          label: '${book.chapters.length} فصول',
                          icon: Icons.menu_book_rounded,
                        ),
                        _KitChip(
                          theme: theme,
                          label: _fmtLong(book.totalDuration),
                          icon: Icons.schedule_rounded,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _KitProgress(theme: theme, value: overall),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text(
                'سمعت ${(overall * 100).round()}٪ من الكتاب',
                style: theme.strong(13),
              ),
              const Spacer(),
              Text('المتبقّي ${_fmtLong(remaining)}', style: theme.body(12.5)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _player() {
    final SukoonBookChapter c = _chapter;
    final double progress = c.duration.inMilliseconds == 0
        ? 0
        : (_position.inMilliseconds / c.duration.inMilliseconds).clamp(
            0.0,
            1.0,
          );
    return theme.glass(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(c.title, style: theme.title(19)),
          const SizedBox(height: 12),
          _KitSlider(
            theme: theme,
            value: progress,
            label: 'موضع الفصل',
            onChanged: (double v) {
              setState(
                () => _position = Duration(
                  milliseconds: (c.duration.inMilliseconds * v).round(),
                ),
              );
              act('seek');
            },
          ),
          Row(
            children: <Widget>[
              Text(
                SukoonNowPlaying.formatTime(_position),
                style: theme.body(12.5),
              ),
              const Spacer(),
              Text(
                '-${SukoonNowPlaying.formatTime(c.duration - _position)}',
                style: theme.body(12.5),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _KitIconBtn(
                theme: theme,
                icon: Icons.skip_previous_rounded,
                label: 'الفصل السابق',
                size: 46,
                onTap: _current == 0 ? null : () => _playChapter(_current - 1),
              ),
              const SizedBox(width: 10),
              _KitIconBtn(
                theme: theme,
                icon: Icons.replay_10_rounded,
                label: 'رجوع ١٥ ثانية',
                size: 48,
                onTap: () {
                  _skip(const Duration(seconds: -15));
                  act('back15');
                },
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () {
                  setState(() => _playing = !_playing);
                  act(_playing ? 'play' : 'pause');
                },
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: theme.primary,
                    borderRadius: _petal(24),
                  ),
                  child: Icon(
                    _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 36,
                    color: const Color(0xFFF7F5EC),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _KitIconBtn(
                theme: theme,
                icon: Icons.forward_30_rounded,
                label: 'تقديم ٣٠ ثانية',
                size: 48,
                onTap: () {
                  _skip(const Duration(seconds: 30));
                  act('forward30');
                },
              ),
              const SizedBox(width: 10),
              _KitIconBtn(
                theme: theme,
                icon: Icons.skip_next_rounded,
                label: 'الفصل التالي',
                size: 46,
                onTap: _current >= widget.book.chapters.length - 1
                    ? null
                    : () => _playChapter(_current + 1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(child: Text('سرعة السرد', style: theme.strong(13.5))),
              _KitChip(
                theme: theme,
                label: 'علامة هنا',
                icon: Icons.bookmark_add_rounded,
                onTap: () {
                  setState(() {
                    _bookmarkSeq += 1;
                    _bookmarks = <SukoonBookmark>[
                      SukoonBookmark(
                        id: 'bm$_bookmarkSeq',
                        chapterTitle: c.title,
                        at: _position,
                        noteAr:
                            'علامة عند ${SukoonNowPlaying.formatTime(_position)}',
                      ),
                      ..._bookmarks,
                    ];
                  });
                  act('addBookmark');
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          speedRow(_speed, (double s) => setState(() => _speed = s)),
          const SizedBox(height: 14),
          outputSleepRow(),
        ],
      ),
    );
  }

  Widget _chapterRow(SukoonBookChapter c, int index) {
    final bool isCurrent = index == _current;
    return theme.glass(
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
      onTap: () => _playChapter(index),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isCurrent
                  ? theme.primary
                  : c.finished
                  ? theme.accent.withValues(alpha: 0.22)
                  : theme.ink.withValues(alpha: 0.08),
              borderRadius: _petal(15),
            ),
            child: Icon(
              isCurrent && _playing
                  ? Icons.graphic_eq_rounded
                  : c.finished
                  ? Icons.check_rounded
                  : Icons.play_arrow_rounded,
              size: 22,
              color: isCurrent ? const Color(0xFFF7F5EC) : theme.ink,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  c.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.strong(15),
                ),
                const SizedBox(height: 3),
                if (c.listenedProgress > 0 && !c.finished)
                  _KitProgress(theme: theme, value: c.listenedProgress)
                else
                  Text(
                    c.finished ? 'سمعته كاملًا' : 'لم يبدأ بعد',
                    style: theme.body(12),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(_fmtLong(c.duration), style: theme.body(12.5)),
        ],
      ),
    );
  }

  Widget _bookmarksSection() {
    if (_bookmarks.isEmpty) {
      return theme.glass(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
        child: Column(
          children: <Widget>[
            Icon(Icons.bookmark_border_rounded, size: 32, color: theme.muted),
            const SizedBox(height: 10),
            Text('لا علامات بعد', style: theme.title(16)),
            const SizedBox(height: 4),
            Text(
              'اضغط «علامة هنا» أثناء الاستماع لحفظ الموضع.',
              style: theme.body(13),
            ),
          ],
        ),
      );
    }
    return Column(
      children: <Widget>[
        for (final SukoonBookmark b in _bookmarks) ...<Widget>[
          theme.glass(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            onTap: () {
              final int idx = widget.book.chapters.indexWhere(
                (SukoonBookChapter c) => c.title == b.chapterTitle,
              );
              if (idx >= 0) {
                setState(() {
                  _current = idx;
                  _position = b.at;
                  _playing = true;
                });
              }
              act('bookmark:${b.id}');
            },
            child: Row(
              children: <Widget>[
                Icon(Icons.bookmark_rounded, size: 20, color: theme.accent),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        b.noteAr ?? b.chapterTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.strong(14.5),
                      ),
                      Text(
                        '${b.chapterTitle} · ${SukoonNowPlaying.formatTime(b.at)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.body(12),
                      ),
                    ],
                  ),
                ),
                _KitIconBtn(
                  theme: theme,
                  icon: Icons.close_rounded,
                  label: 'حذف العلامة',
                  size: 36,
                  onTap: () {
                    setState(
                      () => _bookmarks.removeWhere(
                        (SukoonBookmark x) => x.id == b.id,
                      ),
                    );
                    act('removeBookmark:${b.id}');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return scaffold(<Widget>[
      _hero(),
      const SizedBox(height: 20),
      _SectionTitle(theme, 'تستمع الآن'),
      _player(),
      const SizedBox(height: 20),
      _SectionTitle(
        theme,
        'الفصول',
        trailing:
            '${widget.book.chapters.where((SukoonBookChapter c) => c.finished).length} من ${widget.book.chapters.length} اكتملت',
      ),
      for (int i = 0; i < widget.book.chapters.length; i++) ...<Widget>[
        _chapterRow(widget.book.chapters[i], i),
        const SizedBox(height: 10),
      ],
      const SizedBox(height: 10),
      _SectionTitle(theme, 'العلامات', trailing: '${_bookmarks.length} علامات'),
      _bookmarksSection(),
    ]);
  }
}
