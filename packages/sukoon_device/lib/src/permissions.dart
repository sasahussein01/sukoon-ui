// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// SukoonPermissions — permission requests the calm way: a Sukoon
// sheet first explains *why* (Arabic), then the OS dialog appears,
// and a permanent denial offers a trip to Settings instead of a
// dead end.

import 'package:permission_handler/permission_handler.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'device_common.dart';

/// Arabic presentation for one [Permission]: icon, title and a
/// one-sentence rationale shown before the OS dialog.
class SukoonPermissionInfo {
  const SukoonPermissionInfo({
    required this.permission,
    required this.icon,
    required this.title,
    required this.rationale,
  });

  /// The permission this describes.
  final Permission permission;

  /// Sheet medallion icon.
  final IconData icon;

  /// Sheet headline, e.g. «السماح بالكاميرا».
  final String title;

  /// Why the app needs it, one calm sentence.
  final String rationale;
}

/// Permissions in two lines:
///
/// ```dart
/// final status = await SukoonPermissions.request(context, Permission.camera);
/// if (status.isGranted) { … }
/// ```
abstract final class SukoonPermissions {
  /// Built-in Arabic info for common permissions; anything else gets
  /// a generic «السماح بالوصول». Pure.
  static SukoonPermissionInfo infoFor(Permission permission) {
    SukoonPermissionInfo info(IconData icon, String title, String why) =>
        SukoonPermissionInfo(
          permission: permission,
          icon: icon,
          title: title,
          rationale: why,
        );
    if (permission == Permission.camera) {
      return info(
        Icons.photo_camera_rounded,
        'السماح بالكاميرا',
        'نحتاج الكاميرا لالتقاط الصور ومسح الرموز داخل التطبيق فقط.',
      );
    }
    if (permission == Permission.photos ||
        permission == Permission.photosAddOnly ||
        permission == Permission.mediaLibrary ||
        permission == Permission.videos) {
      return info(
        Icons.photo_library_rounded,
        'السماح بالصور',
        'نحتاج الوصول إلى صورك لاختيار ما تريد مشاركته أو حفظه.',
      );
    }
    if (permission == Permission.microphone) {
      return info(
        Icons.mic_rounded,
        'السماح بالميكروفون',
        'نحتاج الميكروفون لتسجيل الرسائل الصوتية والمكالمات.',
      );
    }
    if (permission == Permission.location ||
        permission == Permission.locationWhenInUse ||
        permission == Permission.locationAlways) {
      return info(
        Icons.location_on_rounded,
        'السماح بالموقع',
        'نستخدم موقعك لعرض ما هو قريب منك وتحسين التجربة، ولا نشاركه مع أحد.',
      );
    }
    if (permission == Permission.notification) {
      return info(
        Icons.notifications_rounded,
        'السماح بالإشعارات',
        'نرسل لك تنبيهات مهمة فقط، ويمكنك إيقافها في أي وقت.',
      );
    }
    if (permission == Permission.contacts) {
      return info(
        Icons.contacts_rounded,
        'السماح بجهات الاتصال',
        'نساعدك على العثور على أصدقائك ودعوتهم بسهولة.',
      );
    }
    if (permission == Permission.calendarFullAccess ||
        permission == Permission.calendarWriteOnly ||
        permission == Permission.reminders) {
      return info(
        Icons.calendar_month_rounded,
        'السماح بالتقويم',
        'نضيف مواعيدك ونذكّرك بها في الوقت المناسب.',
      );
    }
    if (permission == Permission.bluetooth ||
        permission == Permission.bluetoothScan ||
        permission == Permission.bluetoothConnect ||
        permission == Permission.bluetoothAdvertise ||
        permission == Permission.nearbyWifiDevices) {
      return info(
        Icons.bluetooth_rounded,
        'السماح بالأجهزة القريبة',
        'نبحث عن الأجهزة القريبة للاتصال بها بأمان.',
      );
    }
    if (permission == Permission.storage ||
        permission == Permission.manageExternalStorage ||
        permission == Permission.accessMediaLocation) {
      return info(
        Icons.folder_rounded,
        'السماح بالملفات',
        'نحتاج الوصول إلى ملفاتك لفتح ما تختاره وحفظ ما تنزّله.',
      );
    }
    if (permission == Permission.speech) {
      return info(
        Icons.record_voice_over_rounded,
        'السماح بالتعرف على الصوت',
        'نحوّل صوتك إلى نص لتسهيل الكتابة والبحث.',
      );
    }
    if (permission == Permission.activityRecognition ||
        permission == Permission.sensors ||
        permission == Permission.sensorsAlways) {
      return info(
        Icons.directions_run_rounded,
        'السماح بالنشاط البدني',
        'نتتبع نشاطك وخطواتك لعرض تقدمك الصحي.',
      );
    }
    if (permission == Permission.phone || permission == Permission.sms) {
      return info(
        Icons.phone_rounded,
        'السماح بالمكالمات والرسائل',
        'نحتاج هذا الإذن لإتمام المكالمات والرسائل من داخل التطبيق.',
      );
    }
    if (permission == Permission.scheduleExactAlarm) {
      return info(
        Icons.alarm_rounded,
        'السماح بالتنبيهات الدقيقة',
        'نحتاج هذا الإذن لتذكيرك في الوقت المحدد تمامًا.',
      );
    }
    return info(
      Icons.lock_open_rounded,
      'السماح بالوصول',
      'نحتاج هذا الإذن لإكمال الميزة التي طلبتها.',
    );
  }

  /// Arabic label for a [PermissionStatus]. Pure.
  static String statusLabel(PermissionStatus status) => switch (status) {
    PermissionStatus.granted => 'مسموح',
    PermissionStatus.denied => 'غير مسموح',
    PermissionStatus.permanentlyDenied => 'مرفوض نهائيًا',
    PermissionStatus.restricted => 'مقيّد من النظام',
    PermissionStatus.limited => 'وصول محدود',
    PermissionStatus.provisional => 'مسموح مؤقتًا',
  };

  /// Current status, guarded (denied when the platform won't say).
  static Future<PermissionStatus> status(Permission permission) =>
      sukoonDeviceGuard(() => permission.status, PermissionStatus.denied);

  /// Whether [permission] is already granted (limited/provisional
  /// count as usable). Guarded.
  static Future<bool> isGranted(Permission permission) async {
    final PermissionStatus s = await status(permission);
    return s.isGranted || s.isLimited || s.isProvisional;
  }

  /// Opens the OS app-settings page. Guarded.
  static Future<bool> openSettings() =>
      sukoonDeviceGuard(() => openAppSettings(), false);

  /// The calm request flow:
  ///
  /// 1. already granted → returns immediately, no UI;
  /// 2. otherwise (with a [context] and [explain]) a Sukoon sheet
  ///    explains why, in Arabic;
  /// 3. the OS dialog runs;
  /// 4. a permanent denial offers «فتح الإعدادات» instead of a
  ///    dead end.
  ///
  /// Pass `context: null` (or `explain: false`) for a bare OS request.
  /// Never throws.
  static Future<PermissionStatus> request(
    BuildContext? context,
    Permission permission, {
    bool explain = true,
    String? title,
    String? rationale,
    IconData? icon,
    bool islandFeedback = false,
    SukoonNotifyCenter? center,
  }) async {
    final PermissionStatus current = await status(permission);
    if (current.isGranted || current.isLimited || current.isProvisional) {
      return current;
    }

    final SukoonPermissionInfo info = infoFor(permission);
    if (explain && context != null && context.mounted) {
      final bool proceed = await sukoonDeviceShowSheet(
        context,
        builder: (BuildContext sheetContext) => SukoonDeviceSheet(
          icon: icon ?? info.icon,
          title: title ?? info.title,
          body: rationale ?? info.rationale,
          primaryLabel: 'السماح',
          secondaryLabel: 'ليس الآن',
          onPrimary: () => Navigator.of(sheetContext).pop(true),
        ),
      );
      if (!proceed) return current;
    }

    final PermissionStatus result = await sukoonDeviceGuard(
      () => permission.request(),
      PermissionStatus.denied,
    );

    if (context != null && context.mounted) {
      if (result.isPermanentlyDenied || result.isRestricted) {
        final bool open = await sukoonDeviceShowSheet(
          context,
          builder: (BuildContext sheetContext) => SukoonDeviceSheet(
            icon: Icons.settings_rounded,
            title: 'الإذن مرفوض نهائيًا',
            body:
                'يمكنك تفعيل «${title ?? info.title}» من إعدادات الجهاز '
                'في أي وقت.',
            primaryLabel: 'فتح الإعدادات',
            secondaryLabel: 'لاحقًا',
            onPrimary: () => Navigator.of(sheetContext).pop(true),
          ),
        );
        if (open) await openSettings();
      } else if (islandFeedback) {
        sukoonDeviceNotify(
          context,
          id: 'sukoon-device-permission-${permission.value}',
          title: result.isGranted ? 'تم السماح' : 'لم يتم السماح',
          body: title ?? info.title,
          icon: icon ?? info.icon,
          category: 'الأذونات',
          center: center,
          duration: const Duration(seconds: 3),
        );
      }
    }
    return result;
  }

  /// Requests several permissions one calm sheet at a time (skipping
  /// already-granted ones). Returns the final status per permission.
  static Future<Map<Permission, PermissionStatus>> requestAll(
    BuildContext? context,
    List<Permission> permissions, {
    bool explain = true,
  }) async {
    final Map<Permission, PermissionStatus> out =
        <Permission, PermissionStatus>{};
    for (final Permission permission in permissions) {
      out[permission] = await request(context, permission, explain: explain);
    }
    return out;
  }
}
