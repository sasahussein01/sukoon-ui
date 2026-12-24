// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// SukoonSystemNotifications — OS notifications that mirror into
// Sukoon: showing one also files it in your SukoonNotifyCenter, and
// tapping it marks it read and pops the Island. Scheduling included;
// everything guarded.

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sukoon_ui/sukoon_ui.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'device_common.dart';

/// A tap on a system notification.
class SukoonSystemNotificationTap {
  const SukoonSystemNotificationTap({
    this.id,
    this.payload,
    this.actionId,
    this.title,
    this.body,
  });

  /// Notification id, when the platform reports it.
  final int? id;

  /// Payload handed to [SukoonSystemNotifications.show]/schedule.
  final String? payload;

  /// Action button id, when an action (not the body) was tapped.
  final String? actionId;

  /// Title/body as shown (recovered from the in-memory registry;
  /// null after a cold start from the notification).
  final String? title;

  /// See [title].
  final String? body;
}

class _MirrorEntry {
  const _MirrorEntry(this.title, this.body, this.category, this.payload);

  final String title;
  final String body;
  final String category;
  final String? payload;
}

/// System notifications in a few lines:
///
/// ```dart
/// await SukoonSystemNotifications.init(
///   center: center,
///   contextProvider: () => navigatorKey.currentContext,
///   onTap: (tap) => router.go(tap.payload ?? '/'),
/// );
/// await SukoonSystemNotifications.show(title: 'طلبك وصل', body: '…');
/// await SukoonSystemNotifications.schedule(
///   at: DateTime.now().add(Duration(hours: 1)),
///   title: 'تذكير', body: 'موعدك بعد ساعة',
/// );
/// ```
abstract final class SukoonSystemNotifications {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;
  static bool _tzReady = false;
  static String _channelId = 'sukoon_default';
  static String _channelName = 'إشعارات سكون';
  static String? _channelDescription = 'تنبيهات التطبيق المهمة';
  static SukoonNotifyCenter? _center;
  static BuildContext? Function()? _contextProvider;
  static void Function(SukoonSystemNotificationTap tap)? _onTap;
  static final Map<int, _MirrorEntry> _registry = <int, _MirrorEntry>{};
  static int _nextId = 7000;

  /// Whether [init] has completed (successfully or as a guarded
  /// no-op on an unsupported platform).
  static bool get isInitialized => _initialized;

  /// Initialises the plugin (Android icon, Arabic channel, iOS/macOS
  /// presentation, Linux action name) and wires tap mirroring:
  /// taps mark the center entry read and pop the Island through
  /// [contextProvider] (typically your navigator key's context).
  /// Safe to call more than once; later calls update the wiring.
  /// Guarded — returns false where notifications are unavailable.
  static Future<bool> init({
    String androidIcon = '@mipmap/ic_launcher',
    String channelId = 'sukoon_default',
    String channelName = 'إشعارات سكون',
    String? channelDescription = 'تنبيهات التطبيق المهمة',
    bool requestPermission = true,
    SukoonNotifyCenter? center,
    BuildContext? Function()? contextProvider,
    void Function(SukoonSystemNotificationTap tap)? onTap,
  }) async {
    _channelId = channelId;
    _channelName = channelName;
    _channelDescription = channelDescription;
    if (center != null) _center = center;
    if (contextProvider != null) _contextProvider = contextProvider;
    if (onTap != null) _onTap = onTap;
    if (_initialized) return true;
    final bool ok = await sukoonDeviceGuard(() async {
      final bool? result = await _plugin.initialize(
        settings: InitializationSettings(
          android: AndroidInitializationSettings(androidIcon),
          iOS: const DarwinInitializationSettings(),
          macOS: const DarwinInitializationSettings(),
          linux: const LinuxInitializationSettings(
            defaultActionName: 'فتح الإشعار',
          ),
        ),
        onDidReceiveNotificationResponse: _handleTap,
      );
      return result ?? true;
    }, false);
    _initialized = true;
    if (ok && requestPermission) await requestPermissionNow();
    return ok;
  }

  /// Requests the OS notification permission (Android 13+ / iOS).
  /// Guarded; true when granted or not required.
  static Future<bool> requestPermissionNow() => sukoonDeviceGuard(() async {
    final AndroidFlutterLocalNotificationsPlugin? android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? true;
    }
    final IOSFlutterLocalNotificationsPlugin? ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          true;
    }
    return true;
  }, false);

  static NotificationDetails _details({required bool highPriority}) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: highPriority
            ? Importance.high
            : Importance.defaultImportance,
        priority: highPriority ? Priority.high : Priority.defaultPriority,
        icon: null,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
      macOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
      linux: const LinuxNotificationDetails(),
    );
  }

  static int _resolveId(int? id) => id ?? _nextId++;

  static void _mirror(
    int id,
    String title,
    String body,
    String category,
    String? payload,
  ) {
    _registry[id] = _MirrorEntry(title, body, category, payload);
    _center?.add(
      SukoonNotification(
        id: 'sukoon-system-$id',
        title: title,
        body: body,
        icon: Icons.notifications_rounded,
        category: category,
        appName: 'سكون',
        onTap: () => _onTap?.call(
          SukoonSystemNotificationTap(
            id: id,
            payload: payload,
            title: title,
            body: body,
          ),
        ),
      ),
    );
  }

  /// Shows a system notification now and mirrors it into the center
  /// (when one was given to [init]). Returns whether the OS accepted
  /// it. Guarded.
  static Future<bool> show({
    int? id,
    required String title,
    String body = '',
    String? payload,
    String category = 'عام',
    bool highPriority = false,
  }) async {
    if (!_initialized) await init(requestPermission: false);
    final int nid = _resolveId(id);
    _mirror(nid, title, body, category, payload);
    return sukoonDeviceGuard(() async {
      await _plugin.show(
        id: nid,
        title: title,
        body: body.isEmpty ? null : body,
        notificationDetails: _details(highPriority: highPriority),
        payload: payload,
      );
      return true;
    }, false);
  }

  /// Schedules a system notification for [at] (local wall-clock as
  /// given; the instant is preserved exactly). Inexact by default so
  /// no exact-alarm permission is needed; pass [exact] for
  /// minute-critical reminders (Android: needs SCHEDULE_EXACT_ALARM
  /// or USE_EXACT_ALARM — see README). Guarded.
  static Future<bool> schedule({
    int? id,
    required DateTime at,
    required String title,
    String body = '',
    String? payload,
    String category = 'عام',
    bool highPriority = false,
    bool exact = false,
  }) async {
    if (!_initialized) await init(requestPermission: false);
    final int nid = _resolveId(id);
    _mirror(nid, title, body, category, payload);
    return sukoonDeviceGuard(() async {
      if (!_tzReady) {
        tz_data.initializeTimeZones();
        _tzReady = true;
      }
      await _plugin.zonedSchedule(
        id: nid,
        title: title,
        body: body.isEmpty ? null : body,
        scheduledDate: tz.TZDateTime.from(at, tz.local),
        notificationDetails: _details(highPriority: highPriority),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );
      return true;
    }, false);
  }

  /// Cancels one notification (and its center mirror). Guarded.
  static Future<bool> cancel(int id) async {
    _registry.remove(id);
    _center?.remove('sukoon-system-$id');
    return sukoonDeviceGuard(() async {
      await _plugin.cancel(id: id);
      return true;
    }, false);
  }

  /// Cancels every scheduled/shown notification. Guarded.
  static Future<bool> cancelAll() async {
    _registry.clear();
    return sukoonDeviceGuard(() async {
      await _plugin.cancelAll();
      return true;
    }, false);
  }

  /// Ids of notifications still pending with the OS. Guarded.
  static Future<List<int>> pendingIds() => sukoonDeviceGuard(() async {
    final List<PendingNotificationRequest> pending = await _plugin
        .pendingNotificationRequests();
    return pending.map((PendingNotificationRequest p) => p.id).toList();
  }, const <int>[]);

  static void _handleTap(NotificationResponse response) {
    final int? id = response.id;
    final _MirrorEntry? entry = id == null ? null : _registry[id];
    final SukoonSystemNotificationTap tap = SukoonSystemNotificationTap(
      id: id,
      payload: response.payload ?? entry?.payload,
      actionId: response.actionId,
      title: entry?.title,
      body: entry?.body,
    );
    if (id != null) _center?.markRead('sukoon-system-$id');
    final BuildContext? context = sukoonDeviceGuardSync<BuildContext?>(
      () => _contextProvider?.call(),
      null,
    );
    if (context != null && context.mounted && entry != null) {
      sukoonDeviceNotify(
        context,
        id: 'sukoon-system-tap-$id',
        title: entry.title,
        body: entry.body,
        icon: Icons.notifications_active_rounded,
        category: entry.category,
        duration: const Duration(seconds: 4),
      );
    }
    _onTap?.call(tap);
  }
}
