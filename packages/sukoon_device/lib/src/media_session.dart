// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// SukoonMediaSession — real system media controls, Sukoon-styled.
///
/// Android: a `MediaSession` + `Notification.MediaStyle` foreground
/// notification (square album art, title/artist, play/pause/next/
/// previous, seek progress, favorite custom action) so background
/// playback looks spectacular in the shade and on the lock screen.
/// iOS: `MPNowPlayingInfoCenter` + remote commands, with a Live
/// Activity / Dynamic Island template.
///
/// This Dart side talks to the platform through the
/// `sukoon/media_session` MethodChannel. Copy the native templates
/// from `native_templates/` in this package into your app
/// (Android Kotlin service + manifest entries; iOS Swift handler) —
/// see `docs/MEDIA_NOTIFICATIONS.md` in the repo root.
///
/// Honesty: no app can fully restyle the Android shade or iOS lock
/// screen; the OS owns those surfaces. This adapter maximises the
/// platform APIs (art, actions, progress, custom actions) and every
/// call is guarded — missing native side degrades to a calm no-op
/// returning false, never a crash.
library;

import 'package:flutter/services.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'device_common.dart';

/// Transport commands coming back from system controls.
enum SukoonMediaCommand { play, pause, next, previous, favorite, stop }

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
  static Future<bool> update(
    SukoonNowPlaying track, {
    String? artUrl,
    Uint8List? artBytes,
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

/// Rich system notifications beyond the default look, within what
/// Android/iOS APIs allow: BigPicture, BigText, progress, messaging
/// and call styles, actions, channels, badge counts. Dart side sends
/// a spec over `sukoon/rich_notifications`; the native templates in
/// `native_templates/` render them with Sukoon colours/icons.
abstract final class SukoonRichNotifications {
  static const MethodChannel _channel = MethodChannel(
    'sukoon/rich_notifications',
  );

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
    String? payload,
  }) {
    return sukoonDeviceGuard(() async {
      final Object? ok = await _channel.invokeMethod<Object?>(
        'show',
        <String, Object?>{
          'id': id,
          'kind': kind.name,
          'title': title,
          'body': body,
          'channelId': channelId,
          'channelName': channelName,
          'bigPictureUrl': bigPictureUrl,
          'progress': progress,
          'actions': actions,
          'payload': payload,
        },
      );
      return ok == true;
    }, false);
  }

  static Future<bool> setBadgeCount(int count) {
    return sukoonDeviceGuard(() async {
      final Object? ok = await _channel.invokeMethod<Object?>(
        'setBadgeCount',
        count,
      );
      return ok == true;
    }, false);
  }
}
