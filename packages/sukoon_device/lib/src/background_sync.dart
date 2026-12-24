// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// SukoonBackgroundSync — periodic / one-off background work through
// workmanager, with an Island «اكتملت المزامنة» when the app next
// hears about it. Registration is guarded: unsupported platforms
// report false instead of crashing.

import 'package:sukoon_ui/sukoon_ui.dart';
import 'package:workmanager/workmanager.dart';

import 'device_common.dart';
import 'system_notifications.dart';

/// Your background job: receives the task name and input data,
/// returns true on success (false asks the OS to retry with
/// backoff). Runs in a background isolate — no UI, no Island there.
typedef SukoonSyncHandler = Future<bool> Function(
  String taskName,
  Map<String, dynamic>? inputData,
);

/// Background sync in a few lines:
///
/// ```dart
/// // Top level, outside any class:
/// @pragma('vm:entry-point')
/// void sukoonSyncDispatcher() {
///   SukoonBackgroundSync.dispatcher((task, input) async {
///     await MySync.run();
///     return true;
///   });
/// }
///
/// // In main():
/// await SukoonBackgroundSync.initialize(sukoonSyncDispatcher);
/// await SukoonBackgroundSync.registerPeriodic();
/// ```
abstract final class SukoonBackgroundSync {
  /// Default unique work name.
  static const String defaultUniqueName = 'sukoon-background-sync';

  /// Default task name handed to your handler.
  static const String defaultTaskName = 'sukoon.sync';

  /// Call inside your top-level `@pragma('vm:entry-point')`
  /// dispatcher function. Wires [handler] into workmanager and
  /// guards it: a throwing handler reports failure (retry) instead
  /// of killing the isolate.
  static void dispatcher(SukoonSyncHandler handler) {
    sukoonDeviceGuardSync(() {
      Workmanager().executeTask((
        String taskName,
        Map<String, dynamic>? inputData,
      ) async {
        try {
          return await handler(taskName, inputData);
        } catch (_) {
          return false;
        }
      });
      return true;
    }, false);
  }

  /// Registers [callbackDispatcher] (your top-level dispatcher) with
  /// the OS. Call once in `main()`. Guarded.
  static Future<bool> initialize(Function callbackDispatcher) =>
      sukoonDeviceGuard(() async {
        await Workmanager().initialize(callbackDispatcher);
        return true;
      }, false);

  /// Periodic sync (Android WorkManager / iOS BGTaskScheduler).
  /// Defaults are battery-kind: network required, battery not low,
  /// every 6 hours. The OS may defer; [frequency] is a floor, and
  /// Android enforces a 15-minute minimum. Guarded.
  static Future<bool> registerPeriodic({
    String uniqueName = defaultUniqueName,
    String taskName = defaultTaskName,
    Duration frequency = const Duration(hours: 6),
    Duration? initialDelay,
    bool requiresNetwork = true,
    bool unmeteredOnly = false,
    bool requiresBatteryNotLow = true,
    bool requiresCharging = false,
    Map<String, dynamic>? inputData,
  }) => sukoonDeviceGuard(() async {
    await Workmanager().registerPeriodicTask(
      uniqueName,
      taskName,
      frequency: frequency,
      initialDelay: initialDelay,
      inputData: inputData,
      constraints: Constraints(
        networkType: requiresNetwork
            ? (unmeteredOnly ? NetworkType.unmetered : NetworkType.connected)
            : NetworkType.notRequired,
        requiresBatteryNotLow: requiresBatteryNotLow,
        requiresCharging: requiresCharging,
      ),
    );
    return true;
  }, false);

  /// One-off sync (e.g. «زامن الآن» that survives the app closing).
  /// [expedited] asks Android for expedited work (quota permitting).
  /// Guarded.
  static Future<bool> registerOnce({
    String uniqueName = '$defaultUniqueName-once',
    String taskName = defaultTaskName,
    Duration? initialDelay,
    bool requiresNetwork = true,
    bool expedited = false,
    Map<String, dynamic>? inputData,
  }) => sukoonDeviceGuard(() async {
    await Workmanager().registerOneOffTask(
      uniqueName,
      taskName,
      initialDelay: initialDelay,
      inputData: inputData,
      expedited: expedited,
      constraints: Constraints(
        networkType: requiresNetwork
            ? NetworkType.connected
            : NetworkType.notRequired,
      ),
    );
    return true;
  }, false);

  /// Whether work named [uniqueName] is currently scheduled. Guarded.
  static Future<bool> isScheduled({String uniqueName = defaultUniqueName}) =>
      sukoonDeviceGuard(
        () => Workmanager().isScheduledByUniqueName(uniqueName),
        false,
      );

  /// Cancels work named [uniqueName]. Guarded.
  static Future<bool> cancel({String uniqueName = defaultUniqueName}) =>
      sukoonDeviceGuard(() async {
        await Workmanager().cancelByUniqueName(uniqueName);
        return true;
      }, false);

  /// Cancels every scheduled Sukoon/host work item. Guarded.
  static Future<bool> cancelAll() => sukoonDeviceGuard(() async {
    await Workmanager().cancelAll();
    return true;
  }, false);

  /// Foreground announcement that a sync finished: Island pill +
  /// notification-center entry. Call when the app learns a sync
  /// completed (resume, foreground refresh, push, …).
  static void announceComplete(
    BuildContext? context, {
    String title = 'اكتملت المزامنة',
    String body = 'كل بياناتك محدّثة الآن',
    SukoonNotifyCenter? center,
  }) {
    sukoonDeviceNotify(
      context,
      id: 'sukoon-device-sync-complete',
      title: title,
      body: body,
      icon: Icons.cloud_done_rounded,
      category: 'المزامنة',
      center: center,
      duration: const Duration(seconds: 4),
    );
  }

  /// Background-safe completion notice via a system notification —
  /// callable from inside your sync handler (initialises the
  /// notification plugin in that isolate when needed). Guarded.
  static Future<bool> notifyComplete({
    String title = 'اكتملت المزامنة',
    String body = 'كل بياناتك محدّثة الآن',
    int id = 7101,
  }) async {
    await SukoonSystemNotifications.init(requestPermission: false);
    return SukoonSystemNotifications.show(
      id: id,
      title: title,
      body: body,
      category: 'المزامنة',
      payload: 'sukoon://sync/complete',
    );
  }
}
