// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Audio: just_audio bound to Sukoon music UI. The controller
// mirrors player streams into one calm state object; the view renders a
// petal player card (or the core SukoonMusicWidget in compact mode);
// showInIsland() puts a live activity on the Sukoon Island.
//
//   final player = SukoonAudioPlayer(title: 'ليلة هادئة', artist: 'سارة');
//   await player.loadUrl(url);
//   SukoonAudioPlayerView(controller: player)
//   player.showInIsland(context);

import 'dart:async';

import 'package:just_audio/just_audio.dart' as ja;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_media_common.dart';
import 'sukoon_network_image.dart';

/// حالة المشغّل — one immutable snapshot of playback state.
class SukoonAudioState {
  const SukoonAudioState({
    this.playing = false,
    this.processing = ja.ProcessingState.idle,
    this.position = Duration.zero,
    this.duration,
    this.buffered = Duration.zero,
    this.speed = 1,
    this.volume = 1,
    this.error,
  });

  final bool playing;
  final ja.ProcessingState processing;
  final Duration position;
  final Duration? duration;
  final Duration buffered;
  final double speed;
  final double volume;

  /// Arabic, user-safe error message (never a raw exception).
  final String? error;

  bool get isLoading =>
      processing == ja.ProcessingState.loading ||
      processing == ja.ProcessingState.buffering;
  bool get isCompleted => processing == ja.ProcessingState.completed;
  bool get hasError => error != null;

  /// 0..1 progress for seek bars.
  double get fraction =>
      sukoonProgressFraction(position, duration ?? Duration.zero);

  SukoonAudioState copyWith({
    bool? playing,
    ja.ProcessingState? processing,
    Duration? position,
    Duration? duration,
    Duration? buffered,
    double? speed,
    double? volume,
    String? error,
    bool clearError = false,
  }) {
    return SukoonAudioState(
      playing: playing ?? this.playing,
      processing: processing ?? this.processing,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      buffered: buffered ?? this.buffered,
      speed: speed ?? this.speed,
      volume: volume ?? this.volume,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// مشغّل صوت سكون — just_audio wrapper with guarded, Arabic-error
/// failure handling. Every method is safe to call in any state.
class SukoonAudioPlayer extends ChangeNotifier {
  SukoonAudioPlayer({
    this.title = 'بدون عنوان',
    this.artist = '',
    this.artworkUrl,
    this.onError,
  }) {
    _subscriptions.addAll(<StreamSubscription<dynamic>>[
      _player.playerStateStream.listen(
        (ja.PlayerState s) => _update(
          _state.copyWith(playing: s.playing, processing: s.processingState),
        ),
        onError: _fail,
      ),
      _player.positionStream.listen(
        (Duration p) => _update(_state.copyWith(position: p)),
        onError: _fail,
      ),
      _player.durationStream.listen(
        (Duration? d) => _update(_state.copyWith(duration: d)),
        onError: _fail,
      ),
      _player.bufferedPositionStream.listen(
        (Duration b) => _update(_state.copyWith(buffered: b)),
        onError: _fail,
      ),
    ]);
  }

  String title;
  String artist;
  String? artworkUrl;

  /// Called with an Arabic message whenever playback fails.
  final ValueChanged<String>? onError;

  final ja.AudioPlayer _player = ja.AudioPlayer();
  final List<StreamSubscription<dynamic>> _subscriptions =
      <StreamSubscription<dynamic>>[];
  SukoonAudioState _state = const SukoonAudioState();
  // Dismiss callback, not the Island handle itself: sukoon_ui hides
  // that handle type from its export (the v18 data class reuses the
  // name SukoonLiveActivity), so it cannot be named here.
  void Function()? _dismissIslandActivity;
  bool _disposed = false;

  /// Current playback snapshot (listen to this controller for changes).
  SukoonAudioState get state => _state;

  /// The raw just_audio player, for playlists / advanced use.
  ja.AudioPlayer get raw => _player;

  void _update(SukoonAudioState next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  void _fail(Object error) {
    const String message = 'تعذّر تشغيل الصوت بهدوء';
    _update(_state.copyWith(error: message, playing: false));
    onError?.call(message);
  }

  Future<void> _guard(Future<void> Function() action) async {
    if (_disposed) return;
    try {
      _update(_state.copyWith(clearError: true));
      await action();
    } catch (e) {
      _fail(e);
    }
  }

  /// تحميل من رابط — load (and optionally autoplay) a network track.
  Future<void> loadUrl(
    String url, {
    String? title,
    String? artist,
    String? artworkUrl,
    bool autoPlay = false,
    Map<String, String>? headers,
  }) async {
    if (title != null) this.title = title;
    if (artist != null) this.artist = artist;
    if (artworkUrl != null) this.artworkUrl = artworkUrl;
    await _guard(() async {
      await _player.setUrl(url, headers: headers);
      if (autoPlay) await _player.play();
    });
  }

  /// تحميل من أصل — load a bundled asset track.
  Future<void> loadAsset(String asset, {bool autoPlay = false}) =>
      _guard(() async {
        await _player.setAsset(asset);
        if (autoPlay) await _player.play();
      });

  /// تحميل من ملف — load a local file track.
  Future<void> loadFile(String path, {bool autoPlay = false}) =>
      _guard(() async {
        await _player.setFilePath(path);
        if (autoPlay) await _player.play();
      });

  /// تشغيل / إيقاف مؤقت / تبديل.
  Future<void> play() => _guard(() async {
    if (_state.isCompleted) await _player.seek(Duration.zero);
    await _player.play();
  });
  Future<void> pause() => _guard(_player.pause);
  Future<void> toggle() => _state.playing ? pause() : play();
  Future<void> stop() => _guard(_player.stop);

  /// الانتقال لموضع — seek, clamped inside the track when known.
  Future<void> seek(Duration position) => _guard(() async {
    Duration target = position.isNegative ? Duration.zero : position;
    final Duration? total = _state.duration;
    if (total != null && target > total) target = total;
    await _player.seek(target);
  });

  /// تقديم/تأخير نسبي — skip forward/back by [delta] (default ١٠ ثوانٍ).
  Future<void> seekBy(Duration delta) => seek(_state.position + delta);

  /// سرعة التشغيل — playback speed, clamped to a sane 0.25..3 range.
  Future<void> setSpeed(double speed) => _guard(() async {
    final double clamped = speed.clamp(0.25, 3).toDouble();
    await _player.setSpeed(clamped);
    _update(_state.copyWith(speed: clamped));
  });

  /// مستوى الصوت ٠..١.
  Future<void> setVolume(double volume) => _guard(() async {
    final double clamped = volume.clamp(0, 1).toDouble();
    await _player.setVolume(clamped);
    _update(_state.copyWith(volume: clamped));
  });

  /// التكرار — loop the current track (or not).
  Future<void> setLoop(bool loop) => _guard(
    () => _player.setLoopMode(loop ? ja.LoopMode.one : ja.LoopMode.off),
  );

  /// إظهار في الجزيرة — put a now-playing live activity on the Sukoon
  /// Island (requires SukoonApp(island: true) / SukoonIslandHost).
  /// Call [hideFromIsland] to end it. (No handle is returned: the core
  /// Island handle type is not part of sukoon_ui's public export.)
  void showInIsland(BuildContext context) {
    _dismissIslandActivity = SukoonIsland.music(
      context,
      title: title,
      artist: artist,
      playing: _state.playing,
      onPlayPause: () => unawaited(toggle()),
      onNext: () => unawaited(seekBy(const Duration(seconds: 10))),
      onPrevious: () => unawaited(seekBy(const Duration(seconds: -10))),
    ).dismiss;
  }

  /// إنهاء نشاط الجزيرة.
  void hideFromIsland() {
    _dismissIslandActivity?.call();
    _dismissIslandActivity = null;
  }

  @override
  void dispose() {
    _disposed = true;
    hideFromIsland();
    for (final StreamSubscription<dynamic> s in _subscriptions) {
      unawaited(s.cancel());
    }
    unawaited(_player.dispose());
    super.dispose();
  }
}

/// واجهة مشغّل سكون — petal player card bound to a [SukoonAudioPlayer]:
/// artwork, title/artist, seek bar with times, skip ±10s, play/pause,
/// speed chips. With [compact] it renders the core [SukoonMusicWidget]
/// home-widget instead, still driven by the real player state.
class SukoonAudioPlayerView extends StatefulWidget {
  const SukoonAudioPlayerView({
    super.key,
    required this.controller,
    this.compact = false,
    this.showSpeed = true,
    this.onNext,
    this.onPrevious,
  });

  final SukoonAudioPlayer controller;
  final bool compact;
  final bool showSpeed;

  /// Playlist hooks; default to ±10s skips.
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  @override
  State<SukoonAudioPlayerView> createState() => _SukoonAudioPlayerViewState();
}

class _SukoonAudioPlayerViewState extends State<SukoonAudioPlayerView> {
  double? _scrub;

  SukoonAudioPlayer get controller => widget.controller;
  bool get compact => widget.compact;
  bool get showSpeed => widget.showSpeed;
  VoidCallback? get onNext => widget.onNext;
  VoidCallback? get onPrevious => widget.onPrevious;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final SukoonAudioState state = controller.state;
        if (compact) {
          // SukoonMusicWidget keeps its own play state; keying by the real
          // playing flag re-syncs it whenever playback changes externally.
          return SukoonMusicWidget(
            key: ValueKey<bool>(state.playing),
            title: controller.title,
            artist: controller.artist,
            progress: state.fraction,
            initiallyPlaying: state.playing,
            onPlayPause: (_) => unawaited(controller.toggle()),
            onNext:
                onNext ??
                () => unawaited(controller.seekBy(const Duration(seconds: 10))),
            onPrevious:
                onPrevious ??
                () =>
                    unawaited(controller.seekBy(const Duration(seconds: -10))),
          );
        }
        final ColorScheme colors = context.colors;
        return Container(
          padding: const EdgeInsets.all(SukoonSpacing.md),
          decoration: ShapeDecoration(
            color: colors.surfaceContainerLow,
            shape: SukoonPetalBorder(
              radius: SukoonRadius.lg,
              seedRadius: SukoonRadius.xs,
              side: BorderSide(color: colors.outlineVariant),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  if (controller.artworkUrl != null)
                    SukoonNetworkImage(
                      url: controller.artworkUrl!,
                      width: 64,
                      height: 64,
                      showRetry: false,
                      semanticsLabel: 'غلاف ${controller.title}',
                    )
                  else
                    Container(
                      width: 64,
                      height: 64,
                      decoration: ShapeDecoration(
                        color: colors.primaryContainer,
                        shape: const SukoonPetalBorder(
                          radius: 20,
                          seedRadius: 9,
                        ),
                      ),
                      child: Icon(
                        Icons.music_note_rounded,
                        color: colors.onPrimaryContainer,
                        size: 30,
                      ),
                    ),
                  const SizedBox(width: SukoonSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          controller.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (controller.artist.isNotEmpty)
                          Text(
                            controller.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodySmall,
                          ),
                        if (state.hasError)
                          Text(
                            state.error!,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: colors.error,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SukoonSeedDot(size: 7),
                ],
              ),
              const SizedBox(height: SukoonSpacing.sm),
              Slider(
                value: _scrub ?? state.fraction,
                semanticFormatterCallback: (double v) =>
                    'الموضع ${sukoonFormatDuration(state.position)} من '
                    '${sukoonFormatDuration(state.duration ?? Duration.zero)}',
                onChanged: state.duration == null
                    ? null
                    : (double v) => setState(() => _scrub = v),
                onChangeEnd: state.duration == null
                    ? null
                    : (double v) {
                        setState(() => _scrub = null);
                        unawaited(
                          controller.seek(
                            Duration(
                              milliseconds: (state.duration!.inMilliseconds * v)
                                  .round(),
                            ),
                          ),
                        );
                      },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    sukoonFormatDuration(state.position),
                    style: context.textTheme.labelMedium,
                  ),
                  Text(
                    sukoonFormatDuration(state.duration ?? Duration.zero),
                    style: context.textTheme.labelMedium,
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  IconButton(
                    tooltip: 'السابق',
                    icon: const Icon(Icons.skip_previous_rounded),
                    onPressed:
                        onPrevious ??
                        () => unawaited(
                          controller.seekBy(const Duration(seconds: -10)),
                        ),
                  ),
                  IconButton(
                    tooltip: 'تأخير ١٠ ثوانٍ',
                    icon: const Icon(Icons.replay_10_rounded),
                    onPressed: () => unawaited(
                      controller.seekBy(const Duration(seconds: -10)),
                    ),
                  ),
                  const SizedBox(width: SukoonSpacing.xs),
                  FilledButton(
                    onPressed: () => unawaited(controller.toggle()),
                    style: FilledButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(16),
                    ),
                    child: state.isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : Icon(
                            state.playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 28,
                            semanticLabel: state.playing
                                ? 'إيقاف مؤقت'
                                : 'تشغيل',
                          ),
                  ),
                  const SizedBox(width: SukoonSpacing.xs),
                  IconButton(
                    tooltip: 'تقديم ١٠ ثوانٍ',
                    icon: const Icon(Icons.forward_10_rounded),
                    onPressed: () => unawaited(
                      controller.seekBy(const Duration(seconds: 10)),
                    ),
                  ),
                  IconButton(
                    tooltip: 'التالي',
                    icon: const Icon(Icons.skip_next_rounded),
                    onPressed:
                        onNext ??
                        () => unawaited(
                          controller.seekBy(const Duration(seconds: 10)),
                        ),
                  ),
                ],
              ),
              if (showSpeed) ...<Widget>[
                const SizedBox(height: SukoonSpacing.xs),
                Wrap(
                  spacing: SukoonSpacing.xs,
                  children: <Widget>[
                    for (final double speed in const <double>[
                      0.75,
                      1,
                      1.25,
                      1.5,
                      2,
                    ])
                      ChoiceChip(
                        label: Text('${speed}x'),
                        selected: state.speed == speed,
                        onSelected: (_) =>
                            unawaited(controller.setSpeed(speed)),
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
