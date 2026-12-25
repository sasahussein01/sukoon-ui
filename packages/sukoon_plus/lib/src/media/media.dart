// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// الوسائط والنظام — مشغّل فيديو Chewie، هيكل صوت خلفي audio_service،
// جسر ودجت الشاشة الرئيسية، اختصارات سريعة، وخدمة خلفية محمية.
// Media & system — Chewie video player, audio_service background
// handler skeleton, home-widget bridge, quick actions and a guarded
// background-service bridge. All default to safe mock/no-op behavior.

import 'dart:async';

import 'package:audio_service/audio_service.dart' as audio;
import 'package:chewie/chewie.dart' as chewie;
import 'package:flutter_background_service/flutter_background_service.dart'
    as bg;
import 'package:home_widget/home_widget.dart' as hw;
import 'package:material_ui/material_ui.dart' as mui;
import 'package:quick_actions/quick_actions.dart' as qa;
import 'package:sukoon_ui/sukoon_ui.dart';
import 'package:video_player/video_player.dart' as vp;

import '../common/guarded.dart';

// ---------------------------------------------------------------------------
// Video (chewie + video_player)
// ---------------------------------------------------------------------------

/// مصدر فيديو.
sealed class SukoonVideoSource {
  const SukoonVideoSource();
}

class SukoonNetworkVideo extends SukoonVideoSource {
  const SukoonNetworkVideo(this.url);
  final String url;
}

class SukoonAssetVideo extends SukoonVideoSource {
  const SukoonAssetVideo(this.assetPath);
  final String assetPath;
}

/// مشغّل فيديو سكون: Chewie فوق video_player، بزاوية بتلة وعنوان
/// عربي وبديل هادئ عند الخطأ أو تعطيل المشغّل (اختبارات/معاينة).
/// Sukoon video player: Chewie over video_player with a petal corner,
/// Arabic title and a calm fallback on error or when disabled.
class SukoonVideoPlayer extends StatefulWidget {
  const SukoonVideoPlayer({
    super.key,
    required this.source,
    this.titleAr,
    this.aspectRatio = 16 / 9,
    this.autoPlay = false,
    this.looping = false,
    this.enablePlayer = true,
  });

  final SukoonVideoSource source;
  final String? titleAr;
  final double aspectRatio;
  final bool autoPlay;
  final bool looping;

  /// عطّله للاختبارات/المعاينة فيعرض ملصقًا هادئًا بدل المنصة.
  final bool enablePlayer;

  @override
  State<SukoonVideoPlayer> createState() => _SukoonVideoPlayerState();
}

class _SukoonVideoPlayerState extends State<SukoonVideoPlayer> {
  vp.VideoPlayerController? _video;
  chewie.ChewieController? _chewie;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.enablePlayer) {
      _init();
    }
  }

  Future<void> _init() async {
    try {
      final vp.VideoPlayerController video = switch (widget.source) {
        SukoonNetworkVideo(:final String url) =>
          vp.VideoPlayerController.networkUrl(Uri.parse(url)),
        SukoonAssetVideo(:final String assetPath) =>
          vp.VideoPlayerController.asset(assetPath),
      };
      _video = video;
      await video.initialize();
      if (!mounted) return;
      setState(() {
        _chewie = chewie.ChewieController(
          videoPlayerController: video,
          aspectRatio: widget.aspectRatio,
          autoPlay: widget.autoPlay,
          looping: widget.looping,
          showControls: true,
        );
        _ready = true;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _chewie?.dispose();
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ClipRRect(
            borderRadius: SukoonRadius.petalLarge,
            child: AspectRatio(
              aspectRatio: widget.aspectRatio,
              child: _ready && _chewie != null
                  ? _themedChewie(context)
                  : _poster(context),
            ),
          ),
          if (widget.titleAr != null) ...<Widget>[
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Icon(
                  Icons.play_circle_rounded,
                  size: 18,
                  color: scheme.primary,
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(widget.titleAr!)),
                if (!widget.enablePlayer)
                  const SukoonPlusStatusChip(
                    status: SukoonPlusStatus.mockReady,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// Chewie مبني على material_ui؛ نغلّفه بثيم material_ui مشتق من
  /// ألوان سكون حتى لا يبحث عن Theme غير موجود في شجرة سكون.
  Widget _themedChewie(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Brightness brightness = Theme.of(context).brightness;
    return mui.Theme(
      data: mui.ThemeData(
        brightness: brightness,
        colorScheme: mui.ColorScheme(
          brightness: brightness,
          primary: scheme.primary,
          onPrimary: scheme.onPrimary,
          secondary: scheme.secondary,
          onSecondary: scheme.onSecondary,
          error: scheme.error,
          onError: scheme.onError,
          surface: scheme.surface,
          onSurface: scheme.onSurface,
        ),
      ),
      child: chewie.Chewie(controller: _chewie!),
    );
  }

  Widget _poster(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              _failed
                  ? Icons.videocam_off_rounded
                  : Icons.play_circle_filled_rounded,
              size: 56,
              color: scheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              _failed
                  ? 'تعذّر تشغيل هذا الفيديو الآن'
                  : widget.enablePlayer
                  ? 'جارٍ تجهيز الفيديو…'
                  : 'معاينة فيديو (المشغّل معطّل)',
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Background audio (audio_service skeleton)
// ---------------------------------------------------------------------------

/// مقطع صوتي لقائمة التشغيل الخلفية.
class SukoonAudioTrack {
  const SukoonAudioTrack({
    required this.id,
    required this.titleAr,
    this.artistAr,
    this.artUri,
    this.duration,
  });

  final String id;
  final String titleAr;
  final String? artistAr;
  final Uri? artUri;
  final Duration? duration;

  audio.MediaItem toMediaItem() => audio.MediaItem(
    id: id,
    title: titleAr,
    artist: artistAr,
    artUri: artUri,
    duration: duration,
  );
}

/// هيكل معالج صوت خلفي: يدير القائمة وحالة التشغيل وإشعار الوسائط،
/// ويترك فكّ الترميز الفعلي لمشغّلك (مثل just_audio في sukoon_media)
/// عبر كولباكات. بدون تهيئة منصّة يعمل كحالة محلية آمنة.
/// Background-audio handler skeleton: owns queue/playback state and
/// the media notification, delegating actual decoding to your player
/// (e.g. just_audio from sukoon_media) via callbacks.
class SukoonAudioHandler extends audio.BaseAudioHandler {
  SukoonAudioHandler({
    this.onPlayTrack,
    this.onPauseTrack,
    this.onStopTrack,
    this.onSeekTrack,
  });

  final Future<void> Function(SukoonAudioTrack track)? onPlayTrack;
  final Future<void> Function()? onPauseTrack;
  final Future<void> Function()? onStopTrack;
  final Future<void> Function(Duration position)? onSeekTrack;

  List<SukoonAudioTrack> _tracks = const <SukoonAudioTrack>[];
  int _index = 0;

  SukoonAudioTrack? get currentTrack =>
      _tracks.isEmpty ? null : _tracks[_index];

  /// تحميل قائمة تشغيل وبثّ حالتها.
  Future<void> loadQueue(
    List<SukoonAudioTrack> tracks, {
    int startIndex = 0,
  }) async {
    _tracks = tracks;
    _index = tracks.isEmpty ? 0 : startIndex.clamp(0, tracks.length - 1);
    queue.add(tracks.map((SukoonAudioTrack t) => t.toMediaItem()).toList());
    if (currentTrack != null) {
      mediaItem.add(currentTrack!.toMediaItem());
    }
    _broadcast(playing: false);
  }

  void _broadcast({required bool playing, Duration position = Duration.zero}) {
    playbackState.add(
      playbackState.value.copyWith(
        controls: <audio.MediaControl>[
          audio.MediaControl.skipToPrevious,
          if (playing) audio.MediaControl.pause else audio.MediaControl.play,
          audio.MediaControl.stop,
          audio.MediaControl.skipToNext,
        ],
        systemActions: const <audio.MediaAction>{
          audio.MediaAction.seek,
          audio.MediaAction.seekForward,
          audio.MediaAction.seekBackward,
        },
        androidCompactActionIndices: const <int>[0, 1, 3],
        processingState: audio.AudioProcessingState.ready,
        playing: playing,
        updatePosition: position,
        queueIndex: _tracks.isEmpty ? null : _index,
      ),
    );
  }

  @override
  Future<void> play() async {
    final SukoonAudioTrack? track = currentTrack;
    if (track == null) return;
    await onPlayTrack?.call(track);
    _broadcast(playing: true);
  }

  @override
  Future<void> pause() async {
    await onPauseTrack?.call();
    _broadcast(playing: false, position: playbackState.value.updatePosition);
  }

  @override
  Future<void> stop() async {
    await onStopTrack?.call();
    playbackState.add(
      playbackState.value.copyWith(
        processingState: audio.AudioProcessingState.idle,
        playing: false,
      ),
    );
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) async {
    await onSeekTrack?.call(position);
    _broadcast(playing: playbackState.value.playing, position: position);
  }

  @override
  Future<void> skipToNext() async {
    if (_index < _tracks.length - 1) {
      _index++;
      mediaItem.add(currentTrack!.toMediaItem());
      await play();
    }
  }

  @override
  Future<void> skipToPrevious() async {
    if (_index > 0) {
      _index--;
      mediaItem.add(currentTrack!.toMediaItem());
      await play();
    }
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index >= 0 && index < _tracks.length) {
      _index = index;
      mediaItem.add(currentTrack!.toMediaItem());
      await play();
    }
  }
}

/// تهيئة audio_service محمية (مرة واحدة عند بدء التطبيق).
/// Guarded one-time audio_service init. Returns null instead of
/// crashing when the platform setup (manifest/activity) is missing.
Future<SukoonAudioHandler?> sukoonInitBackgroundAudio({
  SukoonAudioHandler Function()? builder,
  String channelId = 'com.sukoon.audio',
  String channelNameAr = 'تشغيل سكون',
}) async {
  try {
    return await audio.AudioService.init<SukoonAudioHandler>(
      builder: builder ?? SukoonAudioHandler.new,
      config: audio.AudioServiceConfig(
        androidNotificationChannelId: channelId,
        androidNotificationChannelName: channelNameAr,
        androidNotificationOngoing: true,
      ),
    );
  } catch (_) {
    return null;
  }
}

// ---------------------------------------------------------------------------
// Home widget bridge
// ---------------------------------------------------------------------------

/// جسر بيانات ودجت الشاشة الرئيسية مع مرآة ذاكرة تجريبية.
/// Home-screen widget data bridge with an in-memory mock mirror.
class SukoonHomeWidget {
  SukoonHomeWidget({
    this.mode = SukoonPlusMode.mock,
    this.appGroupId,
    this.androidWidgetName,
    this.iOSWidgetName,
  });

  final SukoonPlusMode mode;

  /// معرّف App Group في iOS (مطلوب هناك).
  final String? appGroupId;
  final String? androidWidgetName;
  final String? iOSWidgetName;

  final Map<String, Object?> _mirror = <String, Object?>{};

  Map<String, Object?> get mirror => Map<String, Object?>.unmodifiable(_mirror);

  /// حفظ قيم وتحديث الودجت. يعيد false بهدوء عند التعذّر.
  Future<bool> saveAndUpdate(Map<String, Object?> values) async {
    _mirror.addAll(values);
    if (mode == SukoonPlusMode.mock) return true;
    try {
      if (appGroupId != null) {
        await hw.HomeWidget.setAppGroupId(appGroupId!);
      }
      for (final MapEntry<String, Object?> entry in values.entries) {
        await hw.HomeWidget.saveWidgetData<Object?>(entry.key, entry.value);
      }
      final bool? updated = await hw.HomeWidget.updateWidget(
        androidName: androidWidgetName,
        iOSName: iOSWidgetName,
      );
      return updated ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<Object?> read(String key) async {
    if (mode == SukoonPlusMode.mock) return _mirror[key];
    try {
      return await hw.HomeWidget.getWidgetData<Object?>(key);
    } catch (_) {
      return _mirror[key];
    }
  }
}

// ---------------------------------------------------------------------------
// Quick actions
// ---------------------------------------------------------------------------

/// اختصار سريع على أيقونة التطبيق.
class SukoonQuickAction {
  const SukoonQuickAction({
    required this.type,
    required this.titleAr,
    this.subtitleAr,
    this.iconName,
  });

  final String type;
  final String titleAr;
  final String? subtitleAr;

  /// اسم أيقونة أصلية (Android drawable / iOS asset).
  final String? iconName;
}

/// جسر الاختصارات السريعة المحمي مع قائمة عربية افتراضية.
/// Guarded quick-actions bridge with Arabic defaults.
class SukoonQuickActions {
  SukoonQuickActions({this.mode = SukoonPlusMode.mock});

  final SukoonPlusMode mode;
  final qa.QuickActions _plugin = const qa.QuickActions();
  List<SukoonQuickAction> _installed = const <SukoonQuickAction>[];

  List<SukoonQuickAction> get installed =>
      List<SukoonQuickAction>.unmodifiable(_installed);

  static const List<SukoonQuickAction> defaultsAr = <SukoonQuickAction>[
    SukoonQuickAction(type: 'new_note', titleAr: 'ملاحظة جديدة'),
    SukoonQuickAction(type: 'search', titleAr: 'بحث سريع'),
    SukoonQuickAction(type: 'voice', titleAr: 'مساعد صوتي'),
  ];

  Future<bool> install(
    List<SukoonQuickAction> actions, {
    required void Function(String type) onAction,
  }) async {
    _installed = actions;
    if (mode == SukoonPlusMode.mock) return true;
    try {
      await _plugin.initialize(onAction);
      await _plugin.setShortcutItems(
        actions
            .map(
              (SukoonQuickAction a) => qa.ShortcutItem(
                type: a.type,
                localizedTitle: a.titleAr,
                localizedSubtitle: a.subtitleAr,
                icon: a.iconName,
              ),
            )
            .toList(),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> clear() async {
    _installed = const <SukoonQuickAction>[];
    if (mode == SukoonPlusMode.mock) return;
    try {
      await _plugin.clearShortcutItems();
    } catch (_) {}
  }
}

// ---------------------------------------------------------------------------
// Background service bridge
// ---------------------------------------------------------------------------

/// جسر خدمة الخلفية المحمي. نقطة الدخول يجب أن تكون دالة top-level
/// في تطبيقك مع `@pragma('vm:entry-point')` (انظر README)؛ بدونها
/// يبقى الجسر تجريبيًا ولا ينهار.
/// Guarded background-service bridge. The entry point must be a
/// top-level function in your app with `@pragma('vm:entry-point')`
/// (README); without it this stays a safe mock.
class SukoonBackgroundService {
  SukoonBackgroundService({this.mode = SukoonPlusMode.mock});

  final SukoonPlusMode mode;
  bool _mockRunning = false;

  Future<bool> configure({
    required void Function(bg.ServiceInstance service) onStart,
    FutureOr<bool> Function(bg.ServiceInstance service)? onIosBackground,
    String notificationTitleAr = 'سكون يعمل في الخلفية',
    String notificationContentAr = 'مزامنة هادئة بدون إزعاج',
    bool autoStart = false,
  }) async {
    if (mode == SukoonPlusMode.mock) return true;
    try {
      return await bg.FlutterBackgroundService().configure(
        iosConfiguration: bg.IosConfiguration(
          autoStart: autoStart,
          onForeground: onStart,
          onBackground: onIosBackground,
        ),
        androidConfiguration: bg.AndroidConfiguration(
          onStart: onStart,
          autoStart: autoStart,
          isForegroundMode: true,
          initialNotificationTitle: notificationTitleAr,
          initialNotificationContent: notificationContentAr,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> start() async {
    if (mode == SukoonPlusMode.mock) {
      _mockRunning = true;
      return true;
    }
    try {
      return await bg.FlutterBackgroundService().startService();
    } catch (_) {
      return false;
    }
  }

  Future<bool> isRunning() async {
    if (mode == SukoonPlusMode.mock) return _mockRunning;
    try {
      return await bg.FlutterBackgroundService().isRunning();
    } catch (_) {
      return false;
    }
  }

  void invoke(String method, [Map<String, dynamic>? args]) {
    if (mode == SukoonPlusMode.mock) return;
    try {
      bg.FlutterBackgroundService().invoke(method, args);
    } catch (_) {}
  }

  Stream<Map<String, dynamic>?> on(String method) {
    if (mode == SukoonPlusMode.mock) {
      return const Stream<Map<String, dynamic>?>.empty();
    }
    try {
      return bg.FlutterBackgroundService().on(method);
    } catch (_) {
      return const Stream<Map<String, dynamic>?>.empty();
    }
  }
}
