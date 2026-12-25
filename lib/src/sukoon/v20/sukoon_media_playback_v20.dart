// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v20 — iPhone-like media playback + rich notifications.
///
/// When a Sukoon music app plays in the background, the song deserves
/// better than a grey default: a spectacular **square album-art card**
/// with song + artist, progress and transport controls on the lock
/// screen, mirrored into the black island, and a media notification
/// in the shade. This file is the in-app/design half:
///
///  * [SukoonNowPlaying] — track model (title, artist, album, square
///    art colours or image, position/duration, playing state).
///  * [SukoonLockScreenMusicCard] — iPhone-grade lock-screen card:
///    big square petal-corner art, title/artist, scrubber, controls,
///    AirPlay-style output + lyrics buttons.
///  * [SukoonIslandMusicMirror] — the same song as a black island
///    pill with mini square art and calm waveform bars.
///  * [SukoonMediaNotificationCard] — Android shade media card
///    preview (what MediaStyle renders, Sukoon-tinted).
///  * [SukoonRichNotificationCard] — BigPicture / BigText / progress /
///    messaging / call notification designs in Sukoon identity.
///
/// The *system* half lives in `sukoon_device`
/// (`SukoonMediaSession` platform-channel adapter + copy-in Android
/// Kotlin `MediaSession`/`MediaStyle` service template + iOS
/// Now Playing / Live Activity Swift template) and
/// `docs/MEDIA_NOTIFICATIONS.md`.
///
/// Honesty: no app can fully restyle the Android notification shade
/// or iOS lock screen — the OS owns those surfaces. Sukoon maximises
/// what platform APIs allow (MediaStyle art/actions/progress,
/// BigPicture, MessagingStyle, CallStyle, custom RemoteViews within
/// Android limits, Live Activities + Dynamic Island on iOS) and
/// mirrors everything beautifully inside the app. Album art here is
/// procedural duotone unless you pass a real [ImageProvider].
/// Calm frosted glass, petal + gold seed, **no glow**, Arabic RTL.
library;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';

/// One now-playing track.
@immutable
class SukoonNowPlaying {
  const SukoonNowPlaying({
    required this.title,
    required this.artist,
    this.album,
    this.artImage,
    this.artColors = const <Color>[Color(0xFF3E5C48), Color(0xFFC9A86A)],
    this.position = Duration.zero,
    this.duration = const Duration(minutes: 3, seconds: 42),
    this.isPlaying = true,
    this.isFavorite = false,
  });

  final String title;
  final String artist;
  final String? album;

  /// Real square album art; procedural duotone when null.
  final ImageProvider<Object>? artImage;

  /// Duotone for procedural art (deep → gold by default).
  final List<Color> artColors;
  final Duration position;
  final Duration duration;
  final bool isPlaying;
  final bool isFavorite;

  double get progress => duration.inMilliseconds == 0
      ? 0
      : (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);

  SukoonNowPlaying copyWith({
    Duration? position,
    bool? isPlaying,
    bool? isFavorite,
  }) => SukoonNowPlaying(
    title: title,
    artist: artist,
    album: album,
    artImage: artImage,
    artColors: artColors,
    position: position ?? this.position,
    duration: duration,
    isPlaying: isPlaying ?? this.isPlaying,
    isFavorite: isFavorite ?? this.isFavorite,
  );

  static String formatTime(Duration d) {
    final int m = d.inMinutes;
    final int s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}

const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

TextStyle _style(double size, FontWeight w, Color c) => TextStyle(
  fontFamilyFallback: _fontFallback,
  fontSize: size,
  fontWeight: w,
  color: c,
  height: 1.35,
);

BorderRadius _petal(double r) => BorderRadius.only(
  topRight: Radius.circular(r),
  topLeft: Radius.circular(r),
  bottomLeft: Radius.circular(r),
  bottomRight: Radius.circular(r * 0.32),
);

/// Square album art: real image or calm procedural duotone with a
/// gold seed and petal corner. Always square, like iPhone.
class SukoonAlbumArt extends StatelessWidget {
  const SukoonAlbumArt({
    super.key,
    required this.track,
    this.size = 260,
    this.radius = 28,
  });

  final SukoonNowPlaying track;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: _petal(radius),
        gradient: track.artImage == null
            ? LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: track.artColors,
              )
            : null,
        image: track.artImage == null
            ? null
            : DecorationImage(image: track.artImage!, fit: BoxFit.cover),
        border: Border.all(color: const Color(0xFFFFFFFF).withValues(alpha: 0.18)),
      ),
      child: track.artImage == null
          ? Stack(
              children: <Widget>[
                Center(
                  child: Icon(
                    Icons.music_note_rounded,
                    size: size * 0.34,
                    color: const Color(0xFFF7F5EC).withValues(alpha: 0.92),
                  ),
                ),
                PositionedDirectional(
                  end: size * 0.08,
                  bottom: size * 0.08,
                  child: Container(
                    width: size * 0.045,
                    height: size * 0.045,
                    decoration: const BoxDecoration(
                      color: Color(0xFFC9A86A),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            )
          : null,
    );
  }
}

/// iPhone-grade lock-screen music card: square art, song + artist,
/// scrubber with times, transport, output + lyrics + favorite.
class SukoonLockScreenMusicCard extends StatelessWidget {
  const SukoonLockScreenMusicCard({
    super.key,
    required this.track,
    this.onPlayPause,
    this.onNext,
    this.onPrevious,
    this.onSeek,
    this.onFavorite,
    this.dark = true,
  });

  final SukoonNowPlaying track;
  final VoidCallback? onPlayPause;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final ValueChanged<double>? onSeek;
  final VoidCallback? onFavorite;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? const Color(0xFFF4F1E6) : const Color(0xFF15231A);
    final Color muted = ink.withValues(alpha: 0.66);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: (dark ? const Color(0xFF1C241C) : const Color(0xFFFBF9F1))
            .withValues(alpha: 0.82),
        borderRadius: _petal(36),
        border: Border.all(color: ink.withValues(alpha: 0.10)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SukoonAlbumArt(track: track, size: 248),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(21, FontWeight.w800, ink),
                    ),
                    Text(
                      track.album == null
                          ? track.artist
                          : '${track.artist} — ${track.album}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(15, FontWeight.w500, muted),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onFavorite,
                child: Icon(
                  track.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: track.isFavorite
                      ? const Color(0xFFC9A86A)
                      : muted,
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _Scrubber(track: track, ink: ink, muted: muted, onSeek: onSeek),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _Transport(
                icon: Icons.skip_next_rounded,
                size: 40,
                color: ink,
                onTap: onNext,
                label: 'التالي',
              ),
              const SizedBox(width: 26),
              _Transport(
                icon: track.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                size: 62,
                color: ink,
                onTap: onPlayPause,
                label: track.isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
              ),
              const SizedBox(width: 26),
              _Transport(
                icon: Icons.skip_previous_rounded,
                size: 40,
                color: ink,
                onTap: onPrevious,
                label: 'السابق',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Icon(Icons.lyrics_rounded, color: muted, size: 21),
              Icon(Icons.volume_down_rounded, color: muted, size: 21),
              Expanded(
                child: Container(
                  height: 4,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: muted.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: 0.62,
                    child: Container(
                      decoration: BoxDecoration(
                        color: ink,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),
              ),
              Icon(Icons.volume_up_rounded, color: muted, size: 21),
              const SizedBox(width: 18),
              Icon(Icons.airplay_rounded, color: muted, size: 21),
            ],
          ),
        ],
      ),
    );
  }
}

class _Transport extends StatelessWidget {
  const _Transport({
    required this.icon,
    required this.size,
    required this.color,
    required this.onTap,
    required this.label,
  });

  final IconData icon;
  final double size;
  final Color color;
  final VoidCallback? onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Icon(icon, size: size, color: color),
      ),
    );
  }
}

class _Scrubber extends StatelessWidget {
  const _Scrubber({
    required this.track,
    required this.ink,
    required this.muted,
    required this.onSeek,
  });

  final SukoonNowPlaying track;
  final Color ink;
  final Color muted;
  final ValueChanged<double>? onSeek;

  @override
  Widget build(BuildContext context) {
    final Duration remaining = track.duration - track.position;
    return Column(
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            return GestureDetector(
              onTapDown: onSeek == null
                  ? null
                  : (TapDownDetails d) {
                      // RTL: start is the right edge.
                      final double f =
                          1 - (d.localPosition.dx / c.maxWidth).clamp(0.0, 1.0);
                      onSeek!(f);
                    },
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: muted.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(99),
                ),
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: track.progress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: ink,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 7),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              SukoonNowPlaying.formatTime(track.position),
              style: _style(12, FontWeight.w600, muted),
            ),
            Text(
              '-${SukoonNowPlaying.formatTime(remaining)}',
              style: _style(12, FontWeight.w600, muted),
            ),
          ],
        ),
      ],
    );
  }
}

/// The song mirrored into the black island: mini square art, title,
/// calm waveform bars, play/pause.
class SukoonIslandMusicMirror extends StatelessWidget {
  const SukoonIslandMusicMirror({
    super.key,
    required this.track,
    this.onPlayPause,
    this.expanded = false,
  });

  final SukoonNowPlaying track;
  final VoidCallback? onPlayPause;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    const Color ink = Color(0xFFF4F1E6);
    return Container(
      constraints: BoxConstraints(maxWidth: expanded ? 360 : 300),
      padding: EdgeInsets.fromLTRB(16, expanded ? 16 : 10, 12, expanded ? 16 : 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0F0C),
        borderRadius: BorderRadius.circular(expanded ? 32 : 99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SukoonAlbumArt(track: track, size: expanded ? 54 : 34, radius: 12),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _style(expanded ? 16 : 14, FontWeight.w700, ink),
                ),
                if (expanded)
                  Text(
                    track.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _style(13, FontWeight.w500, ink.withValues(alpha: 0.66)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _WaveBars(playing: track.isPlaying),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onPlayPause,
            child: Icon(
              track.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: ink,
              size: expanded ? 30 : 24,
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveBars extends StatelessWidget {
  const _WaveBars({required this.playing});

  final bool playing;

  @override
  Widget build(BuildContext context) {
    const List<double> heights = <double>[8, 15, 21, 12, 17];
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        for (final double h in heights)
          Container(
            width: 3.5,
            height: playing ? h : 6,
            margin: const EdgeInsetsDirectional.only(end: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFC9A86A),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
      ],
    );
  }
}

/// Android shade media-notification design preview: what a
/// MediaStyle notification shows, Sukoon-tinted (square art right,
/// title/artist, transport row, progress hairline).
class SukoonMediaNotificationCard extends StatelessWidget {
  const SukoonMediaNotificationCard({
    super.key,
    required this.track,
    this.appName = 'سكون ميوزك',
    this.onPlayPause,
    this.onNext,
    this.onPrevious,
    this.dark = true,
  });

  final SukoonNowPlaying track;
  final String appName;
  final VoidCallback? onPlayPause;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? const Color(0xFFF4F1E6) : const Color(0xFF15231A);
    final Color muted = ink.withValues(alpha: 0.64);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF20261C) : const Color(0xFFFBF9F1),
        borderRadius: _petal(28),
        border: Border.all(color: ink.withValues(alpha: 0.09)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFFC9A86A),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(appName, style: _style(12, FontWeight.w700, muted)),
              const Spacer(),
              Text('الآن', style: _style(12, FontWeight.w500, muted)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              SukoonAlbumArt(track: track, size: 64, radius: 16),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(17, FontWeight.w800, ink),
                    ),
                    Text(
                      track.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(14, FontWeight.w500, muted),
                    ),
                  ],
                ),
              ),
              _WaveBars(playing: track.isPlaying),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: muted.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(99),
            ),
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: track.progress,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFC9A86A),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              Icon(Icons.favorite_border_rounded, color: muted, size: 22),
              _Transport(
                icon: Icons.skip_next_rounded,
                size: 30,
                color: ink,
                onTap: onNext,
                label: 'التالي',
              ),
              _Transport(
                icon: track.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                size: 38,
                color: ink,
                onTap: onPlayPause,
                label: 'تشغيل أو إيقاف',
              ),
              _Transport(
                icon: Icons.skip_previous_rounded,
                size: 30,
                color: ink,
                onTap: onPrevious,
                label: 'السابق',
              ),
              Icon(Icons.close_rounded, color: muted, size: 22),
            ],
          ),
        ],
      ),
    );
  }
}

/// Rich notification families Android/iOS allow apps to style.
enum SukoonRichNotificationKind { bigPicture, bigText, progress, messaging, call }

/// Sukoon rich-notification card (in-app design + shade preview):
/// big picture, long text, download progress, chat messages, or an
/// incoming-call card with answer/decline.
class SukoonRichNotificationCard extends StatelessWidget {
  const SukoonRichNotificationCard({
    super.key,
    required this.kind,
    required this.title,
    required this.body,
    this.appName = 'سكون',
    this.timeLabel = 'الآن',
    this.progress,
    this.actions = const <String>[],
    this.onAction,
    this.dark = true,
  });

  final SukoonRichNotificationKind kind;
  final String title;
  final String body;
  final String appName;
  final String timeLabel;

  /// 0–1 for [SukoonRichNotificationKind.progress].
  final double? progress;
  final List<String> actions;
  final ValueChanged<String>? onAction;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? const Color(0xFFF4F1E6) : const Color(0xFF15231A);
    final Color muted = ink.withValues(alpha: 0.64);
    final bool isCall = kind == SukoonRichNotificationKind.call;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF20261C) : const Color(0xFFFBF9F1),
        borderRadius: _petal(28),
        border: Border.all(color: ink.withValues(alpha: 0.09)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFFC9A86A),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(appName, style: _style(12, FontWeight.w700, muted)),
              const Spacer(),
              Text(timeLabel, style: _style(12, FontWeight.w500, muted)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (kind == SukoonRichNotificationKind.messaging || isCall) ...[
                CircleAvatarSeed(initial: title.characters.first),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: _style(16, FontWeight.w800, ink)),
                    const SizedBox(height: 3),
                    Text(
                      body,
                      maxLines: kind == SukoonRichNotificationKind.bigText
                          ? 4
                          : 2,
                      overflow: TextOverflow.ellipsis,
                      style: _style(14, FontWeight.w500, muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (kind == SukoonRichNotificationKind.bigPicture) ...[
            const SizedBox(height: 12),
            Container(
              height: 150,
              decoration: BoxDecoration(
                borderRadius: _petal(20),
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: <Color>[Color(0xFF3E5C48), Color(0xFF8FA98F)],
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.photo_rounded,
                  color: Color(0xFFF7F5EC),
                  size: 40,
                ),
              ),
            ),
          ],
          if (kind == SukoonRichNotificationKind.progress &&
              progress != null) ...[
            const SizedBox(height: 12),
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: muted.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(99),
              ),
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: progress!.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFC9A86A),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${(progress! * 100).round()}٪',
              style: _style(12, FontWeight.w700, muted),
            ),
          ],
          if (isCall) ...[
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: _CallButton(
                    label: 'رد',
                    icon: Icons.call_rounded,
                    color: const Color(0xFF3E5C48),
                    onTap: () => onAction?.call('answer'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CallButton(
                    label: 'رفض',
                    icon: Icons.call_end_rounded,
                    color: const Color(0xFF8C4A3C),
                    onTap: () => onAction?.call('decline'),
                  ),
                ),
              ],
            ),
          ] else if (actions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              children: <Widget>[
                for (final String a in actions)
                  GestureDetector(
                    onTap: () => onAction?.call(a),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: ink.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(a, style: _style(13.5, FontWeight.w700, ink)),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(color: color, borderRadius: _petal(20)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, color: const Color(0xFFF7F5EC), size: 20),
            const SizedBox(width: 8),
            Text(label, style: _style(15, FontWeight.w800, const Color(0xFFF7F5EC))),
          ],
        ),
      ),
    );
  }
}

/// Small seed avatar for messaging/call notifications.
class CircleAvatarSeed extends StatelessWidget {
  const CircleAvatarSeed({super.key, required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        color: Color(0xFF3E5C48),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: _style(18, FontWeight.w800, const Color(0xFFF7F5EC)),
      ),
    );
  }
}
