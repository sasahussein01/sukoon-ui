// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// SukoonMediaSession + SukoonRichNotifications — real system media
/// controls and rich notifications, Sukoon-styled (v21).
///
/// Android: a `MediaSession` + `Notification.MediaStyle` foreground
/// notification (square album art, title/artist, play/pause/next/
/// previous, seek progress, favorite custom action, queue metadata,
/// playback speed, shuffle/repeat state) so background playback looks
/// spectacular in the shade and on the lock screen. Rich notifications
/// add channels, badge counts, reply actions (RemoteInput), progress,
/// group summaries and full-screen incoming-call notifications.
/// iOS: `MPNowPlayingInfoCenter` + remote commands, with a Live
/// Activity / Dynamic Island template.
///
/// This Dart side talks to the platform through the
/// `sukoon/media_session` and `sukoon/rich_notifications`
/// MethodChannels. Copy the native templates from `native_templates/`
/// in this package into your app (Android Kotlin + RemoteViews XML;
/// iOS Swift handler + Widget Extension) — see
/// `docs/MEDIA_NOTIFICATIONS.md` in the repo root.
///
/// Honesty: no app can fully restyle the Android shade or iOS lock
/// screen; the OS owns those surfaces. This adapter maximises the
/// platform APIs (art, actions, progress, custom actions) and every
/// call is guarded — a missing native side degrades to a calm no-op
/// returning false / an empty list, never a crash.
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'device_common.dart';

/// Transport commands coming back from system controls.
enum SukoonMediaCommand {
  play,
  pause,
  next,
  previous,
  favorite,
  stop,

  /// v21: system shuffle toggle (Android `onSetShuffleMode`,
  /// iOS `changeShuffleModeCommand`).
  shuffle,

  /// v21: system repeat-mode change (`onSetRepeatMode` /
  /// `changeRepeatModeCommand`).
  repeat,
}

/// v21: repeat state published with the now-playing card.
enum SukoonRepeatMode { off, all, one }

/// One item of the playback queue (v21 queue metadata).
class SukoonMediaQueueItem {
  const SukoonMediaQueueItem({
    required this.id,
    required this.title,
    this.artist,
    this.album,
    this.duration,
    this.artUrl,
  });

  /// Stable id (your track id); Android uses it as the queue item id
  /// hash, iOS only counts items.
  final String id;
  final String title;
  final String? artist;
  final String? album;
  final Duration? duration;
  final String? artUrl;

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'title': title,
    'artist': artist,
    'album': album,
    'durationMs': duration?.inMilliseconds,
    'artUrl': artUrl,
  };
}

/// The playback queue published alongside the current track (v21):
/// Android `MediaSession.setQueue`, iOS queue index/count keys.
class SukoonMediaQueue {
  const SukoonMediaQueue({
    this.title,
    this.items = const <SukoonMediaQueueItem>[],
    this.currentIndex = 0,
  });

  /// Queue title, e.g. «قائمة المساء» (Android queue title).
  final String? title;
  final List<SukoonMediaQueueItem> items;

  /// Index of the playing item inside [items] (clamped when sent).
  final int currentIndex;

  Map<String, Object?> toMap() => <String, Object?>{
    'queueTitle': title,
    'queueItems': items.map((SukoonMediaQueueItem i) => i.toMap()).toList(),
    'queueIndex': items.isEmpty ? 0 : currentIndex.clamp(0, items.length - 1),
    'queueCount': items.length,
  };
}

/// Background-playback media session adapter.
abstract final class SukoonMediaSession {
  static const MethodChannel _channel = MethodChannel('sukoon/media_session');

  static void Function(SukoonMediaCommand command)? _onCommand;
  static void Function(Duration position)? _onSeek;

  /// Register handlers for system transport buttons + scrubbing.
  static void listen({
    void Function(SukoonMediaCommand command)? onCommand,
    void Function(Duration position)? onSeek,
  }) {
    _onCommand = onCommand;
    _onSeek = onSeek;
    _channel.setMethodCallHandler((MethodCall call) async {
      switch (call.method) {
        case 'command':
          final String name = call.arguments as String? ?? '';
          for (final SukoonMediaCommand c in SukoonMediaCommand.values) {
            if (c.name == name) _onCommand?.call(c);
          }
        case 'seek':
          final int ms = (call.arguments as num?)?.toInt() ?? 0;
          _onSeek?.call(Duration(milliseconds: ms));
      }
      return null;
    });
  }

  /// Publish/update the now-playing card (art, title, artist,
  /// progress, playing state). [artUrl] or [artBytes] feed the
  /// square album art in the system notification/lock screen.
  ///
  /// v21 additions, all sent in the same payload: [queue] metadata
  /// (queue title + items + current index), [playbackSpeed]
  /// (1.0 = normal; Android `PlaybackState` speed, iOS
  /// `MPNowPlayingInfoPropertyPlaybackRate`), [shuffle] and
  /// [repeatMode] state.
  static Future<bool> update(
    SukoonNowPlaying track, {
    String? artUrl,
    Uint8List? artBytes,
    SukoonMediaQueue? queue,
    double playbackSpeed = 1.0,
    bool shuffle = false,
    SukoonRepeatMode repeatMode = SukoonRepeatMode.off,
  }) {
    return sukoonDeviceGuard(() async {
      final Object? ok = await _channel.invokeMethod<Object?>(
        'update',
        <String, Object?>{
          'title': track.title,
          'artist': track.artist,
          'album': track.album,
          'artUrl': artUrl,
          'artBytes': artBytes,
          'positionMs': track.position.inMilliseconds,
          'durationMs': track.duration.inMilliseconds,
          'isPlaying': track.isPlaying,
          'isFavorite': track.isFavorite,
          'playbackSpeed': playbackSpeed.clamp(0.25, 4.0),
          'shuffle': shuffle,
          'repeatMode': repeatMode.name,
          if (queue != null) ...queue.toMap(),
        },
      );
      return ok == true;
    }, false);
  }

  /// Stop playback UI (removes the media notification).
  static Future<bool> stop() {
    return sukoonDeviceGuard(() async {
      final Object? ok = await _channel.invokeMethod<Object?>('stop');
      return ok == true;
    }, false);
  }
}

/// Android notification-channel importance (mirrors
/// `NotificationManager.IMPORTANCE_*`). iOS has no channels; the spec
/// is accepted and ignored there except for badge/sound intent.
enum SukoonChannelImportance {
  none(0),
  min(1),
  low(2),
  defaultImportance(3),
  high(4),
  max(5);

  const SukoonChannelImportance(this.androidValue);

  /// `NotificationManager.IMPORTANCE_*` value.
  final int androidValue;

  static SukoonChannelImportance fromAndroidValue(int value) =>
      SukoonChannelImportance.values.firstWhere(
        (SukoonChannelImportance i) => i.androidValue == value,
        orElse: () => SukoonChannelImportance.defaultImportance,
      );
}

/// A notification channel specification (v21 channels API).
///
/// Android note: after a channel is first created, the *user* owns
/// its importance/sound/vibration in system settings — re-creating
/// with different values only updates name/description. Pick values
/// deliberately the first time.
class SukoonNotificationChannelSpec {
  const SukoonNotificationChannelSpec({
    required this.id,
    required this.name,
    this.description,
    this.importance = SukoonChannelImportance.defaultImportance,
    this.soundUri,
    this.enableVibration = true,
    this.vibrationPattern,
    this.showBadge = true,
    this.enableLights = false,
    this.lightColor,
    this.bypassDnd = false,
    this.groupId,
  });

  /// Stable channel id, e.g. `sukoon_messages`. Never reuse an id
  /// for a different purpose.
  final String id;

  /// User-visible name in system settings (Arabic by default in the
  /// presets below).
  final String name;
  final String? description;
  final SukoonChannelImportance importance;

  /// Custom sound `content://` / `android.resource://` URI; null =
  /// system default sound for the importance level.
  final String? soundUri;
  final bool enableVibration;

  /// Vibration pattern in milliseconds (wait, vibrate, wait, …);
  /// null = system default. Ignored when [enableVibration] is false.
  final List<int>? vibrationPattern;

  /// Whether notifications on this channel contribute to the
  /// launcher badge / notification dot.
  final bool showBadge;
  final bool enableLights;

  /// ARGB light colour when [enableLights] is true.
  final int? lightColor;

  /// Ask to bypass Do Not Disturb (user must still grant it in
  /// settings; only sensible for calls/alarms).
  final bool bypassDnd;

  /// Optional channel-group id (Android settings grouping).
  final String? groupId;

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'name': name,
    'description': description,
    'importance': importance.androidValue,
    'soundUri': soundUri,
    'enableVibration': enableVibration,
    'vibrationPattern': vibrationPattern,
    'showBadge': showBadge,
    'enableLights': enableLights,
    'lightColor': lightColor,
    'bypassDnd': bypassDnd,
    'groupId': groupId,
  };

  static SukoonNotificationChannelSpec fromMap(Map<Object?, Object?> map) {
    final Object? pattern = map['vibrationPattern'];
    return SukoonNotificationChannelSpec(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      description: map['description'] as String?,
      importance: SukoonChannelImportance.fromAndroidValue(
        (map['importance'] as num?)?.toInt() ?? 3,
      ),
      soundUri: map['soundUri'] as String?,
      enableVibration: map['enableVibration'] as bool? ?? true,
      vibrationPattern: pattern is List<Object?>
          ? pattern.map((Object? e) => (e as num).toInt()).toList()
          : null,
      showBadge: map['showBadge'] as bool? ?? true,
      enableLights: map['enableLights'] as bool? ?? false,
      lightColor: (map['lightColor'] as num?)?.toInt(),
      bypassDnd: map['bypassDnd'] as bool? ?? false,
      groupId: map['groupId'] as String?,
    );
  }
}

/// Ready-made Sukoon channel presets (Arabic names, calm defaults).
/// Create them once at startup with
/// [SukoonRichNotifications.createChannels].
abstract final class SukoonNotificationChannels {
  static const SukoonNotificationChannelSpec defaultChannel =
      SukoonNotificationChannelSpec(
        id: 'sukoon_default',
        name: 'إشعارات سكون',
        description: 'تنبيهات التطبيق المهمة',
      );

  static const SukoonNotificationChannelSpec media =
      SukoonNotificationChannelSpec(
        id: 'sukoon_media',
        name: 'تشغيل الموسيقى',
        description: 'بطاقة الأغنية أثناء التشغيل في الخلفية',
        importance: SukoonChannelImportance.low,
        enableVibration: false,
        showBadge: false,
      );

  static const SukoonNotificationChannelSpec messages =
      SukoonNotificationChannelSpec(
        id: 'sukoon_messages',
        name: 'الرسائل',
        description: 'رسائل جديدة مع رد سريع من الإشعار',
        importance: SukoonChannelImportance.high,
      );

  static const SukoonNotificationChannelSpec calls =
      SukoonNotificationChannelSpec(
        id: 'sukoon_calls',
        name: 'المكالمات',
        description: 'مكالمات واردة بملء الشاشة',
        importance: SukoonChannelImportance.max,
        bypassDnd: true,
      );

  static const SukoonNotificationChannelSpec downloads =
      SukoonNotificationChannelSpec(
        id: 'sukoon_downloads',
        name: 'التنزيلات',
        description: 'تقدّم التنزيل والرفع',
        importance: SukoonChannelImportance.low,
        enableVibration: false,
        showBadge: false,
      );

  /// All presets, ready for `createChannels`.
  static const List<SukoonNotificationChannelSpec> presets =
      <SukoonNotificationChannelSpec>[
        defaultChannel,
        media,
        messages,
        calls,
        downloads,
      ];
}

/// One notification action button (v21). With [replyInput] true the
/// action carries an Android `RemoteInput` (inline reply field in
/// the shade / iOS text-input action); the typed text arrives on
/// [SukoonRichNotifications.actionEvents].
class SukoonRichNotificationAction {
  const SukoonRichNotificationAction({
    required this.id,
    required this.label,
    this.replyInput = false,
    this.replyHint = 'اكتب ردّك…',
    this.iconName,
    this.destructive = false,
    this.showsUserInterface = true,
  });

  /// Stable action id reported back in the event.
  final String id;
  final String label;

  /// Inline reply field (RemoteInput / UNTextInputNotificationAction).
  final bool replyInput;
  final String replyHint;

  /// Optional native drawable / SF Symbol name for the button icon.
  final String? iconName;

  /// iOS destructive styling hint.
  final bool destructive;

  /// Bring the app to the foreground when tapped (false = handle
  /// silently in the background, e.g. «تمت القراءة»).
  final bool showsUserInterface;

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'label': label,
    'replyInput': replyInput,
    'replyHint': replyHint,
    'iconName': iconName,
    'destructive': destructive,
    'showsUserInterface': showsUserInterface,
  };
}

/// A tapped notification action (or inline reply) coming back from
/// the system shade / lock screen (v21).
class SukoonNotificationActionEvent {
  const SukoonNotificationActionEvent({
    required this.notificationId,
    required this.actionId,
    this.replyText,
    this.payload,
  });

  final int notificationId;
  final String actionId;

  /// Typed reply text when the action had a reply input; else null.
  final String? replyText;
  final String? payload;

  bool get isReply => replyText != null && replyText!.isNotEmpty;

  static SukoonNotificationActionEvent fromMap(Map<Object?, Object?> map) =>
      SukoonNotificationActionEvent(
        notificationId: (map['notificationId'] as num?)?.toInt() ?? 0,
        actionId: map['actionId'] as String? ?? '',
        replyText: map['replyText'] as String?,
        payload: map['payload'] as String?,
      );

  @override
  String toString() =>
      'SukoonNotificationActionEvent(id: $notificationId, '
      'action: $actionId, reply: $replyText)';
}

/// Rich system notifications beyond the default look, within what
/// Android/iOS APIs allow: BigPicture, BigText, progress, messaging
/// and call styles, actions with inline reply, channels, badge
/// counts, groups and full-screen calls. Dart side sends a spec over
/// `sukoon/rich_notifications`; the native templates in
/// `native_templates/` render them with Sukoon colours/icons.
///
/// Every method is guarded: with no native side registered it
/// returns false (or an empty list / null) instead of throwing.
abstract final class SukoonRichNotifications {
  static const MethodChannel _channel = MethodChannel(
    'sukoon/rich_notifications',
  );

  static final StreamController<SukoonNotificationActionEvent> _actions =
      StreamController<SukoonNotificationActionEvent>.broadcast();
  static bool _handlerInstalled = false;

  /// Action taps + inline replies from the system (v21). Listening
  /// installs the platform handler; events also fire for actions on
  /// progress/group/call notifications.
  static Stream<SukoonNotificationActionEvent> get actionEvents {
    _installHandler();
    return _actions.stream;
  }

  static void _installHandler() {
    if (_handlerInstalled) return;
    _handlerInstalled = true;
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'action' && call.arguments is Map<Object?, Object?>) {
        _actions.add(
          SukoonNotificationActionEvent.fromMap(
            call.arguments as Map<Object?, Object?>,
          ),
        );
      }
      return null;
    });
  }

  static Future<bool> _invokeBool(String method, [Object? arguments]) {
    _installHandler();
    return sukoonDeviceGuard(() async {
      final Object? ok = await _channel.invokeMethod<Object?>(
        method,
        arguments,
      );
      return ok == true;
    }, false);
  }

  // ---- Channels (v21) -------------------------------------------------

  /// Create (or update name/description of) one channel.
  static Future<bool> createChannel(SukoonNotificationChannelSpec spec) =>
      _invokeBool('createChannel', spec.toMap());

  /// Create several channels at once — call at startup with
  /// [SukoonNotificationChannels.presets] plus your own.
  static Future<bool> createChannels(
    List<SukoonNotificationChannelSpec> specs,
  ) => _invokeBool(
    'createChannels',
    specs.map((SukoonNotificationChannelSpec s) => s.toMap()).toList(),
  );

  /// Channels the OS currently has for this app (empty when the
  /// native side is absent or on iOS, which has no channels).
  static Future<List<SukoonNotificationChannelSpec>> listChannels() {
    _installHandler();
    return sukoonDeviceGuard(() async {
      final Object? raw = await _channel.invokeMethod<Object?>('listChannels');
      if (raw is! List<Object?>) return const <SukoonNotificationChannelSpec>[];
      return raw
          .whereType<Map<Object?, Object?>>()
          .map(SukoonNotificationChannelSpec.fromMap)
          .toList();
    }, const <SukoonNotificationChannelSpec>[]);
  }

  /// Delete a channel by id. Android keeps a tombstone: recreating
  /// the same id later restores the user's old settings.
  static Future<bool> deleteChannel(String channelId) =>
      _invokeBool('deleteChannel', channelId);

  // ---- Badge (v21 clear/read alongside the existing set) ---------------

  /// Set the launcher badge count (iOS app icon badge; Android:
  /// notification number / dot — launchers vary, see docs).
  static Future<bool> setBadgeCount(int count) =>
      _invokeBool('setBadgeCount', count < 0 ? 0 : count);

  /// Clear the badge count.
  static Future<bool> clearBadge() => _invokeBool('clearBadgeCount');

  /// Current badge count, or null when unavailable/no native side.
  static Future<int?> badgeCount() {
    _installHandler();
    return sukoonDeviceGuard(() async {
      final Object? raw = await _channel.invokeMethod<Object?>('badgeCount');
      return (raw as num?)?.toInt();
    }, null);
  }

  // ---- Show ------------------------------------------------------------

  /// Show a rich notification. [actions] is the legacy label-only
  /// list; prefer [richActions] for ids + inline reply. [groupKey]
  /// files it under a group (pair with [showGroupSummary]).
  static Future<bool> show({
    required int id,
    required SukoonRichNotificationKind kind,
    required String title,
    required String body,
    String channelId = 'sukoon_default',
    String channelName = 'إشعارات سكون',
    String? bigPictureUrl,
    double? progress,
    List<String> actions = const <String>[],
    List<SukoonRichNotificationAction> richActions =
        const <SukoonRichNotificationAction>[],
    String? groupKey,
    String? payload,
  }) {
    return _invokeBool('show', <String, Object?>{
      'id': id,
      'kind': kind.name,
      'title': title,
      'body': body,
      'channelId': channelId,
      'channelName': channelName,
      'bigPictureUrl': bigPictureUrl,
      'progress': progress?.clamp(0.0, 1.0),
      'actions': actions,
      'richActions': richActions
          .map((SukoonRichNotificationAction a) => a.toMap())
          .toList(),
      'groupKey': groupKey,
      'payload': payload,
    });
  }

  // ---- Progress (v21) ---------------------------------------------------

  /// Show or update a progress notification (download/upload).
  /// [progress] is 0..1; null = indeterminate. Reuse the same [id]
  /// to update in place; finish with [cancelProgress] (or a final
  /// [show] «اكتمل»).
  static Future<bool> showProgress({
    required int id,
    required String title,
    String body = '',
    double? progress,
    String channelId = 'sukoon_downloads',
    List<SukoonRichNotificationAction> richActions =
        const <SukoonRichNotificationAction>[],
    bool ongoing = true,
    String? payload,
  }) {
    return _invokeBool('showProgress', <String, Object?>{
      'id': id,
      'title': title,
      'body': body,
      'progress': progress?.clamp(0.0, 1.0),
      'indeterminate': progress == null,
      'channelId': channelId,
      'richActions': richActions
          .map((SukoonRichNotificationAction a) => a.toMap())
          .toList(),
      'ongoing': ongoing,
      'payload': payload,
    });
  }

  /// Update an existing progress notification's fraction/text.
  /// Same wire call as [showProgress] (Android re-notifies the id).
  static Future<bool> updateProgress({
    required int id,
    required String title,
    String body = '',
    double? progress,
    String channelId = 'sukoon_downloads',
  }) => showProgress(
    id: id,
    title: title,
    body: body,
    progress: progress,
    channelId: channelId,
  );

  /// Remove a progress notification.
  static Future<bool> cancelProgress(int id) => cancel(id);

  // ---- Groups (v21) ------------------------------------------------------

  /// Post the group summary for [groupKey] (Android
  /// `setGroupSummary(true)`; children are [show] calls with the
  /// same [groupKey]). [summaryText] e.g. «٥ رسائل جديدة».
  static Future<bool> showGroupSummary({
    required int id,
    required String groupKey,
    required String title,
    String body = '',
    String? summaryText,
    String channelId = 'sukoon_default',
    String? payload,
  }) {
    return _invokeBool('showGroupSummary', <String, Object?>{
      'id': id,
      'groupKey': groupKey,
      'title': title,
      'body': body,
      'summaryText': summaryText,
      'channelId': channelId,
      'payload': payload,
    });
  }

  // ---- Full-screen call (v21) ---------------------------------------------

  /// Incoming-call notification: Android `CallStyle` +
  /// full-screen intent (needs `USE_FULL_SCREEN_INTENT`, granted
  /// automatically only to calling/alarm apps on Android 14+ — the
  /// user can revoke it), iOS CallKit-style presentation is the
  /// host app's job; this posts the rich fallback notification.
  /// Answer/decline arrive on [actionEvents] as `answer`/`decline`.
  static Future<bool> showIncomingCall({
    required int id,
    required String callerName,
    String? callerNumber,
    String? avatarUrl,
    bool isVideo = false,
    bool fullScreen = true,
    String channelId = 'sukoon_calls',
    Duration? timeout,
    String? payload,
  }) {
    return _invokeBool('showIncomingCall', <String, Object?>{
      'id': id,
      'callerName': callerName,
      'callerNumber': callerNumber,
      'avatarUrl': avatarUrl,
      'isVideo': isVideo,
      'fullScreen': fullScreen,
      'channelId': channelId,
      'timeoutMs': timeout?.inMilliseconds,
      'payload': payload,
    });
  }

  /// Dismiss the incoming-call notification (answered/declined/
  /// timed out elsewhere).
  static Future<bool> cancelCall(int id) => cancel(id);

  // ---- Cancel --------------------------------------------------------------

  /// Cancel one rich notification by id.
  static Future<bool> cancel(int id) => _invokeBool('cancel', id);

  /// Cancel every rich notification this adapter posted.
  static Future<bool> cancelAll() => _invokeBool('cancelAll');
}
