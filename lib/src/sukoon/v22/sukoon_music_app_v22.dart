// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v22 — the complete music player app kit.
///
/// [SukoonMusicPlayerApp] is a full, ready-made music screen a
/// beginner can drop in and get a luxurious result: searchable
/// library, home sections, a square-art now-playing card with
/// scrubber and transport, an up-next queue, a mini-player, and live
/// previews of the black island + system media notification — all
/// wired to one [SukoonMusicController].
///
/// Honesty: playback here is SIMULATED (a timer advances the
/// position; no audio is decoded or played). Wire
/// [SukoonMusicPlayerApp.onPlayPause] / `onNext` / `onPrevious` /
/// `onSeek` to your real player (just_audio, audio_service, …) and
/// mirror controller state into a MediaSession / Now Playing info —
/// `templates/music_player_app.dart` carries the Android foreground
/// service + iOS background-audio / Live Activity setup snippets.
/// Sample tracks are simulated demo data; pass your own library via
/// [SukoonMusicController.tracks].
///
/// Calm frosted glass, black island, petal corners, one gold seed,
/// Arabic RTL first, **no glow anywhere**.
library;

import 'dart:async' show Timer;
import 'dart:math' show Random;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart'
    show
        HSLColor,
        Icons,
        InputDecoration,
        Material,
        MaterialType,
        OutlineInputBorder,
        TextField;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalMaterialLocalizations, GlobalWidgetsLocalizations;

import '../v20/sukoon_media_playback_v20.dart';

// ---------------------------------------------------------------------------
// Shared calm-glass chrome (file-local, mirrors the v20/v21 palette)
// ---------------------------------------------------------------------------

const Color _gold = Color(0xFFC9A86A);
const Color _deep = Color(0xFF3E5C48);
const Color _island = Color(0xFF0B0F0C);
const Color _ivory = Color(0xFFF4F1E6);
const Color _inkDark = Color(0xFF15231A);

const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

TextStyle _style(double size, FontWeight w, Color c, {double height = 1.35}) =>
    TextStyle(
      fontFamilyFallback: _fontFallback,
      fontSize: size,
      fontWeight: w,
      color: c,
      height: height,
    );

BorderRadius _petal(double r) => BorderRadius.only(
  topRight: Radius.circular(r),
  topLeft: Radius.circular(r),
  bottomLeft: Radius.circular(r),
  bottomRight: Radius.circular(r * 0.32),
);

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

String _fmtSeconds(num seconds) {
  final int s = seconds.round().clamp(0, 1 << 31);
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

// ---------------------------------------------------------------------------
// Track + controller
// ---------------------------------------------------------------------------

/// One track in the library. Artwork is procedural duotone from
/// [seedColor] (or [hue], 0–360, when given) unless your app swaps in
/// real art through [SukoonNowPlaying.artImage].
@immutable
class SukoonTrack {
  const SukoonTrack({
    required this.id,
    required this.title,
    required this.artist,
    this.album = '',
    required this.durationSeconds,
    this.seedColor = _deep,
    this.hue,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final int durationSeconds;
  final Color seedColor;

  /// Optional hue (0–360); when set it wins over [seedColor].
  final double? hue;

  Color get color => hue == null
      ? seedColor
      : HSLColor.fromAHSL(1, hue! % 360, 0.32, 0.34).toColor();

  /// Procedural square-art duotone: seed deepening into the gold seed.
  List<Color> get artColors => <Color>[color, _gold];

  Duration get duration => Duration(seconds: durationSeconds);

  SukoonNowPlaying toNowPlaying({
    required double positionSeconds,
    required bool isPlaying,
  }) => SukoonNowPlaying(
    title: title,
    artist: artist,
    album: album.isEmpty ? null : album,
    artColors: artColors,
    position: Duration(milliseconds: (positionSeconds * 1000).round()),
    duration: duration,
    isPlaying: isPlaying,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonTrack &&
      other.id == id &&
      other.title == title &&
      other.artist == artist &&
      other.album == album &&
      other.durationSeconds == durationSeconds &&
      other.seedColor == seedColor &&
      other.hue == hue;

  @override
  int get hashCode =>
      Object.hash(id, title, artist, album, durationSeconds, seedColor, hue);

  /// SIMULATED sample library (demo data; pass your own tracks).
  static const List<SukoonTrack> samples = <SukoonTrack>[
    SukoonTrack(
      id: 't1',
      title: 'ليل الزيتون',
      artist: 'فرقة الساحل',
      album: 'ألبوم الهدوء',
      durationSeconds: 222,
      seedColor: Color(0xFF3E5C48),
    ),
    SukoonTrack(
      id: 't2',
      title: 'بيانو الغروب',
      artist: 'سارة الحلبي',
      album: 'ألبوم الهدوء',
      durationSeconds: 195,
      hue: 32,
    ),
    SukoonTrack(
      id: 't3',
      title: 'قهوة الصباح',
      artist: 'يوسف النجار',
      album: 'يوميات',
      durationSeconds: 184,
      hue: 24,
    ),
    SukoonTrack(
      id: 't4',
      title: 'مطر خفيف',
      artist: 'ليان عودة',
      album: 'شتاء دافئ',
      durationSeconds: 243,
      hue: 205,
    ),
    SukoonTrack(
      id: 't5',
      title: 'طريق البحر',
      artist: 'فرقة الساحل',
      album: 'رحلات',
      durationSeconds: 210,
      hue: 168,
    ),
    SukoonTrack(
      id: 't6',
      title: 'عود ونجوم',
      artist: 'كريم الشامي',
      album: 'ليالٍ',
      durationSeconds: 268,
      hue: 262,
    ),
    SukoonTrack(
      id: 't7',
      title: 'حديقة البيت',
      artist: 'سارة الحلبي',
      album: 'يوميات',
      durationSeconds: 176,
      hue: 96,
    ),
    SukoonTrack(
      id: 't8',
      title: 'آخر القطار',
      artist: 'يوسف النجار',
      album: 'رحلات',
      durationSeconds: 231,
      hue: 12,
    ),
  ];
}

/// Playback state + transport logic for [SukoonMusicPlayerApp].
///
/// SIMULATED playback: [tick] advances the position (the app widget
/// calls it once a second); no audio is produced. Mirror state
/// changes into your real player via listeners, or drive your player
/// from the widget callbacks and keep this as the UI source of truth.
class SukoonMusicController extends ChangeNotifier {
  SukoonMusicController({
    List<SukoonTrack>? tracks,
    int initialIndex = 0,
    int? randomSeed,
  }) : tracks = List<SukoonTrack>.unmodifiable(tracks ?? SukoonTrack.samples),
       _random = Random(randomSeed) {
    assert(this.tracks.isNotEmpty, 'A music controller needs tracks');
    currentIndex = initialIndex.clamp(0, this.tracks.length - 1);
  }

  final List<SukoonTrack> tracks;
  final Random _random;

  int currentIndex = 0;
  bool isPlaying = false;
  double positionSeconds = 0;
  bool shuffle = false;
  bool repeat = false;

  SukoonTrack get current => tracks[currentIndex];

  double get progress => current.durationSeconds == 0
      ? 0
      : (positionSeconds / current.durationSeconds).clamp(0.0, 1.0);

  /// Tracks after the current one (wraps; empty for a single track).
  List<SukoonTrack> get queue => <SukoonTrack>[
    for (int i = 1; i < tracks.length; i++)
      tracks[(currentIndex + i) % tracks.length],
  ];

  SukoonNowPlaying get nowPlaying => current.toNowPlaying(
    positionSeconds: positionSeconds,
    isPlaying: isPlaying,
  );

  void play() {
    if (isPlaying) return;
    isPlaying = true;
    notifyListeners();
  }

  void pause() {
    if (!isPlaying) return;
    isPlaying = false;
    notifyListeners();
  }

  void togglePlayPause() => isPlaying ? pause() : play();

  /// Jump to [index] and play it (library tap).
  void select(int index) {
    if (index < 0 || index >= tracks.length) return;
    currentIndex = index;
    positionSeconds = 0;
    isPlaying = true;
    notifyListeners();
  }

  /// Next track (wraps). With shuffle, a random different track.
  void next() {
    if (tracks.length == 1) {
      positionSeconds = 0;
    } else if (shuffle) {
      int pick = currentIndex;
      while (pick == currentIndex) {
        pick = _random.nextInt(tracks.length);
      }
      currentIndex = pick;
      positionSeconds = 0;
    } else {
      currentIndex = (currentIndex + 1) % tracks.length;
      positionSeconds = 0;
    }
    notifyListeners();
  }

  /// Previous track; restarts the current one if past 3 seconds
  /// (the behaviour every player taught users to expect).
  void previous() {
    if (positionSeconds > 3 || tracks.length == 1) {
      positionSeconds = 0;
    } else {
      currentIndex = (currentIndex - 1 + tracks.length) % tracks.length;
      positionSeconds = 0;
    }
    notifyListeners();
  }

  void seek(double seconds) {
    positionSeconds = seconds.clamp(0.0, current.durationSeconds.toDouble());
    notifyListeners();
  }

  void toggleShuffle() {
    shuffle = !shuffle;
    notifyListeners();
  }

  void toggleRepeat() {
    repeat = !repeat;
    notifyListeners();
  }

  /// Advance simulated playback by [seconds] (default 1). At track
  /// end: repeat restarts it, otherwise the next track plays, and at
  /// the end of the queue playback stops calmly.
  void tick([double seconds = 1]) {
    if (!isPlaying) return;
    positionSeconds += seconds;
    if (positionSeconds < current.durationSeconds) {
      notifyListeners();
      return;
    }
    if (repeat) {
      positionSeconds = 0;
    } else if (shuffle || currentIndex < tracks.length - 1) {
      next();
      return; // next() already notified; isPlaying stays true.
    } else {
      positionSeconds = current.durationSeconds.toDouble();
      isPlaying = false;
    }
    notifyListeners();
  }
}

// ---------------------------------------------------------------------------
// Home sections (kits polish)
// ---------------------------------------------------------------------------

/// Two calm horizontal shelves — "أُضيفت حديثًا" and "لأجلك" — built
/// from the same library. Tap a card to play it via [onSelect]
/// (index into [tracks]).
class SukoonMusicHomeSections extends StatelessWidget {
  const SukoonMusicHomeSections({
    super.key,
    required this.tracks,
    this.currentIndex = -1,
    this.onSelect,
    this.dark = true,
  });

  final List<SukoonTrack> tracks;
  final int currentIndex;
  final ValueChanged<int>? onSelect;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    if (tracks.isEmpty) return const SizedBox.shrink();
    final Color ink = dark ? _ivory : _inkDark;
    final List<int> recent = <int>[
      for (int i = tracks.length - 1; i >= 0 && i >= tracks.length - 5; i--) i,
    ];
    final List<int> forYou = <int>[
      for (int i = 0; i < tracks.length && i < 5; i++) i,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text('أُضيفت حديثًا', style: _style(17, FontWeight.w800, ink)),
        const SizedBox(height: 10),
        _shelf(recent, ink),
        const SizedBox(height: 18),
        Text('لأجلك', style: _style(17, FontWeight.w800, ink)),
        const SizedBox(height: 10),
        _shelf(forYou, ink),
      ],
    );
  }

  Widget _shelf(List<int> indexes, Color ink) {
    final Color muted = ink.withValues(alpha: 0.64);
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: indexes.length,
        separatorBuilder: (BuildContext _, int _) => const SizedBox(width: 12),
        itemBuilder: (BuildContext context, int i) {
          final int index = indexes[i];
          final SukoonTrack track = tracks[index];
          final bool active = index == currentIndex;
          return GestureDetector(
            onTap: () => onSelect?.call(index),
            child: SizedBox(
              width: 118,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Stack(
                    children: <Widget>[
                      SukoonAlbumArt(
                        track: track.toNowPlaying(
                          positionSeconds: 0,
                          isPlaying: active,
                        ),
                        size: 118,
                        radius: 24,
                      ),
                      if (active)
                        PositionedDirectional(
                          start: 10,
                          top: 10,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: _gold,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _style(14.5, FontWeight.w800, ink),
                  ),
                  Text(
                    track.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _style(12.5, FontWeight.w500, muted),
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

// ---------------------------------------------------------------------------
// Full music player app screen
// ---------------------------------------------------------------------------

/// The complete music app screen: island preview, search, home
/// shelves, library, square-art now playing with scrubber/transport,
/// up-next queue, system media-notification preview, and a sticky
/// mini-player — all driven by one [SukoonMusicController].
///
/// Playback is simulated (see [SukoonMusicController]); the optional
/// callbacks fire alongside every transport action so your app can
/// drive a real player / MediaSession in parallel.
class SukoonMusicPlayerApp extends StatefulWidget {
  const SukoonMusicPlayerApp({
    super.key,
    this.controller,
    this.onPlayPause,
    this.onNext,
    this.onPrevious,
    this.onSeek,
    this.dark = true,
  });

  /// Bring your own controller (your library, your state) or let the
  /// app own one seeded with the simulated sample library.
  final SukoonMusicController? controller;
  final VoidCallback? onPlayPause;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final ValueChanged<double>? onSeek;
  final bool dark;

  @override
  State<SukoonMusicPlayerApp> createState() => _SukoonMusicPlayerAppState();
}

class _SukoonMusicPlayerAppState extends State<SukoonMusicPlayerApp> {
  late final SukoonMusicController _controller;
  late final bool _ownsController;
  final TextEditingController _search = TextEditingController();
  Timer? _timer;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SukoonMusicController();
    _controller.addListener(_onController);
    // Simulated playback clock: advances position once a second.
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer _) {
      _controller.tick();
    });
  }

  void _onController() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.removeListener(_onController);
    if (_ownsController) _controller.dispose();
    _search.dispose();
    super.dispose();
  }

  void _playPause() {
    _controller.togglePlayPause();
    widget.onPlayPause?.call();
  }

  void _next() {
    _controller.next();
    widget.onNext?.call();
  }

  void _previous() {
    _controller.previous();
    widget.onPrevious?.call();
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    final Color ink = dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.64);
    final SukoonTrack current = _controller.current;
    final List<int> visible = <int>[
      for (int i = 0; i < _controller.tracks.length; i++)
        if (_query.isEmpty ||
            _controller.tracks[i].title.contains(_query) ||
            _controller.tracks[i].artist.contains(_query) ||
            _controller.tracks[i].album.contains(_query))
          i,
    ];

    // Self-contained Arabic localizations so the search TextField
    // works even when the host provides none (v21 studio pattern).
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
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark
                    ? const <Color>[Color(0xFF141B14), Color(0xFF0B0F0C)]
                    : const <Color>[Color(0xFFF3EFE0), Color(0xFFE7E2CF)],
              ),
            ),
            child: Column(
              children: <Widget>[
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                    children: <Widget>[
                      // Black island preview, wired to the controller.
                      Center(
                        child: SukoonIslandMusicMirror(
                          track: _controller.nowPlaying,
                          onPlayPause: _playPause,
                          expanded: true,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: <Widget>[
                          Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: _gold,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Text(
                            'سكون ميوزك',
                            style: _style(26, FontWeight.w800, ink),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'مكتبتك، بهدوء — ${current.album.isEmpty ? current.artist : 'من ${current.album}'}',
                        style: _style(14, FontWeight.w500, muted),
                      ),
                      const SizedBox(height: 16),
                      _searchField(dark),
                      const SizedBox(height: 22),
                      SukoonMusicHomeSections(
                        tracks: _controller.tracks,
                        currentIndex: _controller.currentIndex,
                        dark: dark,
                        onSelect: _controller.select,
                      ),
                      const SizedBox(height: 24),
                      Text('المكتبة', style: _style(17, FontWeight.w800, ink)),
                      const SizedBox(height: 10),
                      if (visible.isEmpty)
                        _Glass(
                          dark: dark,
                          child: Text(
                            'لا نتائج عن «$_query»',
                            style: _style(15, FontWeight.w600, muted),
                          ),
                        )
                      else
                        for (final int i in visible) ...<Widget>[
                          _libraryRow(i, dark),
                          const SizedBox(height: 8),
                        ],
                      const SizedBox(height: 20),
                      _nowPlayingCard(dark),
                      const SizedBox(height: 22),
                      Text(
                        'التالي في القائمة',
                        style: _style(17, FontWeight.w800, ink),
                      ),
                      const SizedBox(height: 10),
                      for (final SukoonTrack track in _controller.queue.take(4))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _queueRow(track, dark),
                        ),
                      const SizedBox(height: 14),
                      Text(
                        'إشعار الوسائط في النظام',
                        style: _style(17, FontWeight.w800, ink),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'هكذا يظهر في درج الإشعارات وشاشة القفل',
                        style: _style(13.5, FontWeight.w500, muted),
                      ),
                      const SizedBox(height: 10),
                      SukoonMediaNotificationCard(
                        track: _controller.nowPlaying,
                        dark: dark,
                        onPlayPause: _playPause,
                        onNext: _next,
                        onPrevious: _previous,
                      ),
                    ],
                  ),
                ),
                _miniPlayer(dark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchField(bool dark) {
    final Color ink = dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.55);
    return _Glass(
      dark: dark,
      radius: 22,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Row(
        children: <Widget>[
          Icon(Icons.search_rounded, size: 21, color: muted),
          const SizedBox(width: 10),
          Expanded(
            child: Material(
              type: MaterialType.transparency,
              child: TextField(
                controller: _search,
                onChanged: (String v) => setState(() => _query = v.trim()),
                style: _style(15.5, FontWeight.w600, ink),
                cursorColor: _gold,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'ابحث عن أغنية أو فنان أو ألبوم',
                  hintStyle: _style(15, FontWeight.w500, muted),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              onTap: () {
                _search.clear();
                setState(() => _query = '');
              },
              child: Icon(Icons.close_rounded, size: 20, color: muted),
            ),
        ],
      ),
    );
  }

  Widget _libraryRow(int index, bool dark) {
    final Color ink = dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.64);
    final SukoonTrack track = _controller.tracks[index];
    final bool active = index == _controller.currentIndex;
    return GestureDetector(
      onTap: () => _controller.select(index),
      child: _Glass(
        dark: dark,
        radius: 22,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: <Widget>[
            SukoonAlbumArt(
              track: track.toNowPlaying(
                positionSeconds: 0,
                isPlaying: active && _controller.isPlaying,
              ),
              size: 52,
              radius: 16,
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
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _style(16, FontWeight.w800, ink),
                        ),
                      ),
                      if (active) ...<Widget>[
                        const SizedBox(width: 8),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: _gold,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    '${track.artist}'
                    '${track.album.isEmpty ? '' : ' · ${track.album}'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _style(13.5, FontWeight.w500, muted),
                  ),
                ],
              ),
            ),
            Text(
              _fmtSeconds(track.durationSeconds),
              style: _style(13, FontWeight.w600, muted),
            ),
            const SizedBox(width: 10),
            Icon(
              active && _controller.isPlaying
                  ? Icons.pause_circle_filled_rounded
                  : Icons.play_circle_fill_rounded,
              size: 30,
              color: active ? _gold : muted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _queueRow(SukoonTrack track, bool dark) {
    final Color ink = dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.64);
    final int index = _controller.tracks.indexOf(track);
    return GestureDetector(
      onTap: () => _controller.select(index),
      child: Row(
        children: <Widget>[
          Icon(Icons.queue_music_rounded, size: 20, color: muted),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              '${track.title} — ${track.artist}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _style(14.5, FontWeight.w600, ink),
            ),
          ),
          Text(
            _fmtSeconds(track.durationSeconds),
            style: _style(13, FontWeight.w500, muted),
          ),
        ],
      ),
    );
  }

  Widget _nowPlayingCard(bool dark) {
    final Color ink = dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.64);
    final SukoonTrack current = _controller.current;
    return _Glass(
      dark: dark,
      radius: 32,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Square album art, iPhone-style, procedural duotone.
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double size = constraints.maxWidth.clamp(0.0, 300.0);
              return SukoonAlbumArt(
                track: _controller.nowPlaying,
                size: size,
                radius: 30,
              );
            },
          ),
          const SizedBox(height: 18),
          Text(
            current.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _style(23, FontWeight.w800, ink),
          ),
          const SizedBox(height: 2),
          Text(
            '${current.artist}'
            '${current.album.isEmpty ? '' : ' · ${current.album}'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _style(15, FontWeight.w500, muted),
          ),
          const SizedBox(height: 18),
          _Scrubber(
            progress: _controller.progress,
            dark: dark,
            onSeekFraction: (double f) {
              final double seconds = f * current.durationSeconds;
              _controller.seek(seconds);
              widget.onSeek?.call(seconds);
            },
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                _fmtSeconds(_controller.positionSeconds),
                style: _style(13, FontWeight.w600, muted),
              ),
              Text(
                _fmtSeconds(current.durationSeconds),
                style: _style(13, FontWeight.w600, muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              _transportButton(
                icon: Icons.shuffle_rounded,
                active: _controller.shuffle,
                dark: dark,
                label: 'خلط',
                onTap: _controller.toggleShuffle,
              ),
              _transportButton(
                icon: Icons.skip_next_rounded,
                dark: dark,
                size: 34,
                label: 'التالي',
                onTap: _next,
              ),
              GestureDetector(
                onTap: _playPause,
                child: Semantics(
                  button: true,
                  label: _controller.isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: const BoxDecoration(
                      color: _gold,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _controller.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 38,
                      color: _inkDark,
                    ),
                  ),
                ),
              ),
              _transportButton(
                icon: Icons.skip_previous_rounded,
                dark: dark,
                size: 34,
                label: 'السابق',
                onTap: _previous,
              ),
              _transportButton(
                icon: Icons.repeat_rounded,
                active: _controller.repeat,
                dark: dark,
                label: 'تكرار',
                onTap: _controller.toggleRepeat,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _transportButton({
    required IconData icon,
    required bool dark,
    required String label,
    required VoidCallback onTap,
    bool active = false,
    double size = 25,
  }) {
    final Color ink = dark ? _ivory : _inkDark;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active
                ? _gold.withValues(alpha: 0.20)
                : ink.withValues(alpha: 0.06),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: size, color: active ? _gold : ink),
        ),
      ),
    );
  }

  Widget _miniPlayer(bool dark) {
    final SukoonTrack current = _controller.current;
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 14),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: _island,
        borderRadius: _petal(28),
        border: Border.all(color: _ivory.withValues(alpha: 0.08)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              SukoonAlbumArt(
                track: _controller.nowPlaying,
                size: 46,
                radius: 14,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      current.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(15.5, FontWeight.w800, _ivory),
                    ),
                    Text(
                      current.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(
                        12.5,
                        FontWeight.w500,
                        _ivory.withValues(alpha: 0.62),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _next,
                child: const Icon(
                  Icons.skip_next_rounded,
                  size: 28,
                  color: _ivory,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _playPause,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: _gold,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _controller.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 26,
                    color: _inkDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _previous,
                child: const Icon(
                  Icons.skip_previous_rounded,
                  size: 28,
                  color: _ivory,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Container(
            height: 3.5,
            decoration: BoxDecoration(
              color: _ivory.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(99),
            ),
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: _controller.progress,
              child: Container(
                decoration: BoxDecoration(
                  color: _gold,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Calm scrubber: gold seed thumb on a hairline track, tap/drag to
/// seek. RTL-aware (start = right in Arabic).
class _Scrubber extends StatelessWidget {
  const _Scrubber({
    required this.progress,
    required this.onSeekFraction,
    required this.dark,
  });

  final double progress;
  final ValueChanged<double> onSeekFraction;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        void handle(double dx) {
          final double f = (dx / constraints.maxWidth).clamp(0.0, 1.0);
          onSeekFraction(rtl ? 1 - f : f);
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (TapDownDetails d) => handle(d.localPosition.dx),
          onHorizontalDragUpdate: (DragUpdateDetails d) =>
              handle(d.localPosition.dx),
          child: SizedBox(
            height: 28,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: ink.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: progress.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: _gold,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional(
                    progress.clamp(0.0, 1.0) * 2 - 1,
                    0,
                  ),
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: _gold,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: dark ? _island : _ivory,
                        width: 2.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
