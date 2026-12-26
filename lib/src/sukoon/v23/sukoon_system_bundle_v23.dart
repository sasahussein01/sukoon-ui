// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v23 — system bundle generator ("studio generates the
/// whole system half").
///
/// v22's studio generated one notification's code. v23 generates the
/// *entire native setup* an app needs before any of that can run:
/// [SukoonSystemBundleGenerator.generate] takes a
/// [SukoonSystemBundleConfig] (app name, package id, feature toggles,
/// notification channels, calm seed colors) and returns an ordered
/// `Map<String, String>` of filename → file content:
///
///  * `android/AndroidManifest.sukoon.xml` — merge-ready snippet:
///    permissions, Media3 `MediaSessionService`, foreground-service
///    type, and (only when explicitly enabled) the notification
///    listener service declaration.
///  * `ios/Info.plist.sukoon.xml` — merge-ready snippet:
///    `UIBackgroundModes` (audio), `NSSupportsLiveActivities`,
///    morning-summary background task identifier.
///  * `ios/SukoonLiveActivity.swift` — ActivityKit widget-extension
///    stub: attributes, lock-screen view, Dynamic Island regions,
///    start/update/end helpers. Calm black island, one gold seed,
///    **no glow**.
///  * `android/.../SukoonMediaSessionService.kt` — Media3
///    `MediaSessionService` stub wired to the configured channels.
///  * `android/.../SukoonNotificationListenerService.kt` — only when
///    the (sensitive, opt-in) listener toggle is on.
///  * `sukoon/notification_channels.json` — channel config shared by
///    Android importance / iOS interruption level / quiet + digest.
///  * `sukoon/app_icon_seed_spec.json` + `sukoon/ic_sukoon_seed.svg`
///    — adaptive-icon / AppIcon sizes and the petal + gold-seed mark.
///  * `sukoon/system_bundle.json` — machine-readable bundle index.
///  * `README_SUKOON_SYSTEM.md` — setup steps in Arabic and English.
///
/// Honesty: this is pure Dart string generation. It writes nothing,
/// requests no permission, and signs nothing. The generated native
/// code is a correct, compilable-shaped starting point — your app
/// still owns the player, artwork loading, entitlements, store
/// declarations (foreground service, notification listener) and the
/// runtime permission prompts. Generation is deterministic: the same
/// config always produces byte-identical files (no timestamps), so
/// bundles can be diffed and golden-tested.
library;

import 'dart:convert';

/// Bundle format / generator version stamped into generated files.
const String sukoonSystemBundleVersion = '23.0.0';

/// Android notification importance, mirrored to iOS interruption
/// levels in the generated channel JSON.
enum SukoonBundleImportance {
  low(androidValue: 2, androidName: 'IMPORTANCE_LOW', iosLevel: 'passive'),
  defaultImportance(
    androidValue: 3,
    androidName: 'IMPORTANCE_DEFAULT',
    iosLevel: 'active',
  ),
  high(androidValue: 4, androidName: 'IMPORTANCE_HIGH', iosLevel: 'active'),
  urgent(
    androidValue: 5,
    androidName: 'IMPORTANCE_HIGH',
    iosLevel: 'timeSensitive',
  );

  const SukoonBundleImportance({
    required this.androidValue,
    required this.androidName,
    required this.iosLevel,
  });

  /// `NotificationManager.IMPORTANCE_*` integer value.
  final int androidValue;

  /// `NotificationManager.IMPORTANCE_*` constant name. Android has no
  /// level above HIGH for channels; [urgent] therefore maps to HIGH
  /// on Android and `timeSensitive` on iOS.
  final String androidName;

  /// `UNNotificationInterruptionLevel` case name.
  final String iosLevel;
}

/// One notification channel in the generated bundle.
class SukoonBundleChannel {
  const SukoonBundleChannel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    this.importance = SukoonBundleImportance.defaultImportance,
    this.descriptionAr = '',
    this.descriptionEn = '',
    this.sound = true,
    this.vibration = false,
    this.quietAtNight = false,
    this.digest = false,
    this.showBadge = true,
  });

  /// Stable channel id, e.g. `messages`. Lowercase letters, digits
  /// and underscores; never reuse an id for a different meaning —
  /// Android freezes a channel's importance after first creation.
  final String id;

  /// User-visible Arabic name (shown in system settings).
  final String nameAr;

  /// User-visible English name.
  final String nameEn;

  final SukoonBundleImportance importance;
  final String descriptionAr;
  final String descriptionEn;
  final bool sound;
  final bool vibration;

  /// Deliver silently inside the config's quiet window.
  final bool quietAtNight;

  /// Hold for the morning summary instead of arriving live.
  final bool digest;

  final bool showBadge;

  /// The calm default channel set shared with v21/v22.
  static const List<SukoonBundleChannel> defaults = <SukoonBundleChannel>[
    SukoonBundleChannel(
      id: 'messages',
      nameAr: 'الرسائل',
      nameEn: 'Messages',
      importance: SukoonBundleImportance.high,
      descriptionAr: 'رسائل جديدة من الناس اللي يهموك',
      descriptionEn: 'New messages from people who matter',
      vibration: true,
      quietAtNight: true,
    ),
    SukoonBundleChannel(
      id: 'calls',
      nameAr: 'المكالمات',
      nameEn: 'Calls',
      importance: SukoonBundleImportance.urgent,
      descriptionAr: 'مكالمات واردة — تتجاوز الوضع الهادئ',
      descriptionEn: 'Incoming calls — bypass quiet hours',
      vibration: true,
    ),
    SukoonBundleChannel(
      id: 'media',
      nameAr: 'الوسائط',
      nameEn: 'Media',
      importance: SukoonBundleImportance.low,
      descriptionAr: 'تشغيل الصوت والفيديو والكلمات المتزامنة',
      descriptionEn: 'Audio/video playback and synced lyrics',
      sound: false,
    ),
    SukoonBundleChannel(
      id: 'delivery',
      nameAr: 'التوصيل',
      nameEn: 'Delivery',
      importance: SukoonBundleImportance.high,
      descriptionAr: 'حالة الطلب والمندوب لحظة بلحظة',
      descriptionEn: 'Live order and courier status',
    ),
    SukoonBundleChannel(
      id: 'health',
      nameAr: 'الصحة والتمرين',
      nameEn: 'Health & workout',
      descriptionAr: 'تمرين جارٍ وتذكيرات هادئة',
      descriptionEn: 'Ongoing workouts and calm reminders',
      quietAtNight: true,
    ),
    SukoonBundleChannel(
      id: 'promo',
      nameAr: 'العروض',
      nameEn: 'Offers',
      importance: SukoonBundleImportance.low,
      descriptionAr: 'عروض تُجمَّع في ملخص الصباح، لا تزعجك ليلاً',
      descriptionEn: 'Offers collected into the morning summary',
      sound: false,
      quietAtNight: true,
      digest: true,
      showBadge: false,
    ),
    SukoonBundleChannel(
      id: 'system',
      nameAr: 'النظام',
      nameEn: 'System',
      importance: SukoonBundleImportance.low,
      descriptionAr: 'تنبيهات النظام والنسخ الاحتياطي',
      descriptionEn: 'System and backup notices',
      sound: false,
    ),
  ];

  SukoonBundleChannel copyWith({
    String? id,
    String? nameAr,
    String? nameEn,
    SukoonBundleImportance? importance,
    String? descriptionAr,
    String? descriptionEn,
    bool? sound,
    bool? vibration,
    bool? quietAtNight,
    bool? digest,
    bool? showBadge,
  }) => SukoonBundleChannel(
    id: id ?? this.id,
    nameAr: nameAr ?? this.nameAr,
    nameEn: nameEn ?? this.nameEn,
    importance: importance ?? this.importance,
    descriptionAr: descriptionAr ?? this.descriptionAr,
    descriptionEn: descriptionEn ?? this.descriptionEn,
    sound: sound ?? this.sound,
    vibration: vibration ?? this.vibration,
    quietAtNight: quietAtNight ?? this.quietAtNight,
    digest: digest ?? this.digest,
    showBadge: showBadge ?? this.showBadge,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'nameAr': nameAr,
    'nameEn': nameEn,
    'importance': importance.name,
    'androidImportance': importance.androidValue,
    'androidImportanceName': importance.androidName,
    'iosInterruptionLevel': importance.iosLevel,
    'descriptionAr': descriptionAr,
    'descriptionEn': descriptionEn,
    'sound': sound,
    'vibration': vibration,
    'quietAtNight': quietAtNight,
    'digest': digest,
    'showBadge': showBadge,
  };

  factory SukoonBundleChannel.fromJson(Map<String, Object?> json) =>
      SukoonBundleChannel(
        id: json['id']! as String,
        nameAr: json['nameAr']! as String,
        nameEn: json['nameEn']! as String,
        importance: SukoonBundleImportance.values.byName(
          json['importance']! as String,
        ),
        descriptionAr: (json['descriptionAr'] as String?) ?? '',
        descriptionEn: (json['descriptionEn'] as String?) ?? '',
        sound: (json['sound'] as bool?) ?? true,
        vibration: (json['vibration'] as bool?) ?? false,
        quietAtNight: (json['quietAtNight'] as bool?) ?? false,
        digest: (json['digest'] as bool?) ?? false,
        showBadge: (json['showBadge'] as bool?) ?? true,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonBundleChannel &&
      other.id == id &&
      other.nameAr == nameAr &&
      other.nameEn == nameEn &&
      other.importance == importance &&
      other.descriptionAr == descriptionAr &&
      other.descriptionEn == descriptionEn &&
      other.sound == sound &&
      other.vibration == vibration &&
      other.quietAtNight == quietAtNight &&
      other.digest == digest &&
      other.showBadge == showBadge;

  @override
  int get hashCode => Object.hash(
    id,
    nameAr,
    nameEn,
    importance,
    descriptionAr,
    descriptionEn,
    sound,
    vibration,
    quietAtNight,
    digest,
    showBadge,
  );
}

/// Everything the studio needs to generate a full system bundle.
///
/// Defaults describe a calm media + notifications app. The sensitive
/// [notificationListener] toggle defaults to **off**: reading other
/// apps' notifications needs an explicit user grant in system
/// settings and a store-policy declaration, so it is never bundled
/// by accident.
class SukoonSystemBundleConfig {
  const SukoonSystemBundleConfig({
    this.appName = 'سكون',
    this.appNameEn = 'Sukoon',
    this.packageId = 'com.example.sukoon',
    this.iosBundleId,
    this.mediaSession = true,
    this.foregroundService = true,
    this.backgroundAudio = true,
    this.notifications = true,
    this.smartNotifications = true,
    this.notificationListener = false,
    this.liveActivities = true,
    this.pushNotifications = false,
    this.appIcon = true,
    this.channels = SukoonBundleChannel.defaults,
    this.quietStartHour = 23,
    this.quietEndHour = 7,
    this.digestHour = 8,
    this.seedColorHex = '#C9A86A',
    this.deepColorHex = '#3E5C48',
    this.islandColorHex = '#0B0F0C',
    this.ivoryColorHex = '#F4F1E6',
  });

  /// Display name, Arabic first (used as the Android label / iOS
  /// `CFBundleDisplayName` in the snippets).
  final String appName;

  /// Latin display name; also seeds generated type names.
  final String appNameEn;

  /// Android application id / Kotlin package, e.g. `com.acme.app`.
  final String packageId;

  /// iOS bundle id; defaults to [packageId] when null.
  final String? iosBundleId;

  /// Media3 media session (lock-screen / shade transport controls).
  final bool mediaSession;

  /// Foreground service so playback survives backgrounding.
  final bool foregroundService;

  /// iOS `UIBackgroundModes: audio` + Android wake handling notes.
  final bool backgroundAudio;

  /// Notification channels + `POST_NOTIFICATIONS` permission.
  final bool notifications;

  /// Quiet hours + morning-summary digest wiring (background task
  /// identifier on iOS, boot receiver note on Android).
  final bool smartNotifications;

  /// Read other apps' notifications (smart center). **Opt-in only.**
  final bool notificationListener;

  /// iOS Live Activities / Dynamic Island (ActivityKit stub).
  final bool liveActivities;

  /// Remote push (`remote-notification` background mode). Needs your
  /// own APNs/FCM setup; the bundle only declares the mode.
  final bool pushNotifications;

  /// App-icon / gold-seed asset spec + SVG mark.
  final bool appIcon;

  final List<SukoonBundleChannel> channels;

  /// Quiet window start hour (0–23, local). Wraps past midnight.
  final int quietStartHour;

  /// Quiet window end hour (0–23, local). Equal to
  /// [quietStartHour] disables the window.
  final int quietEndHour;

  /// Hour the morning summary is delivered (0–23, local).
  final int digestHour;

  /// Gold seed color, `#RRGGBB`.
  final String seedColorHex;

  /// Deep calm green, `#RRGGBB`.
  final String deepColorHex;

  /// Island black, `#RRGGBB`.
  final String islandColorHex;

  /// Ivory surface, `#RRGGBB`.
  final String ivoryColorHex;

  String get effectiveIosBundleId => iosBundleId ?? packageId;

  /// Kotlin package path fragment, e.g. `com/example/sukoon`.
  String get packagePath => packageId.replaceAll('.', '/');

  /// PascalCase prefix for generated Swift/Kotlin types, derived
  /// from [appNameEn] (`Sukoon` by default, `SukoonApp` fallback).
  String get typePrefix {
    final String cleaned = appNameEn
        .split(RegExp('[^A-Za-z0-9]+'))
        .where((String part) => part.isNotEmpty)
        .map((String part) => part[0].toUpperCase() + part.substring(1))
        .join();
    if (cleaned.isEmpty || RegExp('^[0-9]').hasMatch(cleaned)) {
      return 'SukoonApp';
    }
    return cleaned;
  }

  /// Throws [ArgumentError] with a studio-friendly message when the
  /// config cannot produce a valid bundle. Called by the generator;
  /// call it yourself to validate a form before generating.
  void validate() {
    if (appName.trim().isEmpty) {
      throw ArgumentError.value(appName, 'appName', 'must not be empty');
    }
    if (appNameEn.trim().isEmpty) {
      throw ArgumentError.value(appNameEn, 'appNameEn', 'must not be empty');
    }
    final RegExp packagePattern = RegExp(
      r'^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$',
    );
    if (!packagePattern.hasMatch(packageId)) {
      throw ArgumentError.value(
        packageId,
        'packageId',
        'must be a reverse-domain id like com.example.app '
            '(lowercase segments, at least one dot)',
      );
    }
    final String bundleId = effectiveIosBundleId;
    if (!RegExp(r'^[A-Za-z0-9][A-Za-z0-9-]*(\.[A-Za-z0-9][A-Za-z0-9-]*)+$')
        .hasMatch(bundleId)) {
      throw ArgumentError.value(
        bundleId,
        'iosBundleId',
        'must be a reverse-domain id like com.example.app',
      );
    }
    for (final (String name, int hour) in <(String, int)>[
      ('quietStartHour', quietStartHour),
      ('quietEndHour', quietEndHour),
      ('digestHour', digestHour),
    ]) {
      if (hour < 0 || hour > 23) {
        throw ArgumentError.value(hour, name, 'must be an hour 0..23');
      }
    }
    final RegExp hexPattern = RegExp(r'^#[0-9A-Fa-f]{6}$');
    for (final (String name, String hex) in <(String, String)>[
      ('seedColorHex', seedColorHex),
      ('deepColorHex', deepColorHex),
      ('islandColorHex', islandColorHex),
      ('ivoryColorHex', ivoryColorHex),
    ]) {
      if (!hexPattern.hasMatch(hex)) {
        throw ArgumentError.value(hex, name, 'must look like #C9A86A');
      }
    }
    if (notifications && channels.isEmpty) {
      throw ArgumentError.value(
        channels,
        'channels',
        'at least one channel is required when notifications are on',
      );
    }
    final Set<String> seen = <String>{};
    for (final SukoonBundleChannel channel in channels) {
      if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(channel.id)) {
        throw ArgumentError.value(
          channel.id,
          'channels.id',
          'channel ids are lowercase letters, digits and underscores',
        );
      }
      if (!seen.add(channel.id)) {
        throw ArgumentError.value(
          channel.id,
          'channels.id',
          'duplicate channel id',
        );
      }
      if (channel.nameAr.trim().isEmpty || channel.nameEn.trim().isEmpty) {
        throw ArgumentError.value(
          channel.id,
          'channels',
          'every channel needs an Arabic and an English name',
        );
      }
    }
  }

  SukoonSystemBundleConfig copyWith({
    String? appName,
    String? appNameEn,
    String? packageId,
    String? iosBundleId,
    bool? mediaSession,
    bool? foregroundService,
    bool? backgroundAudio,
    bool? notifications,
    bool? smartNotifications,
    bool? notificationListener,
    bool? liveActivities,
    bool? pushNotifications,
    bool? appIcon,
    List<SukoonBundleChannel>? channels,
    int? quietStartHour,
    int? quietEndHour,
    int? digestHour,
    String? seedColorHex,
    String? deepColorHex,
    String? islandColorHex,
    String? ivoryColorHex,
  }) => SukoonSystemBundleConfig(
    appName: appName ?? this.appName,
    appNameEn: appNameEn ?? this.appNameEn,
    packageId: packageId ?? this.packageId,
    iosBundleId: iosBundleId ?? this.iosBundleId,
    mediaSession: mediaSession ?? this.mediaSession,
    foregroundService: foregroundService ?? this.foregroundService,
    backgroundAudio: backgroundAudio ?? this.backgroundAudio,
    notifications: notifications ?? this.notifications,
    smartNotifications: smartNotifications ?? this.smartNotifications,
    notificationListener: notificationListener ?? this.notificationListener,
    liveActivities: liveActivities ?? this.liveActivities,
    pushNotifications: pushNotifications ?? this.pushNotifications,
    appIcon: appIcon ?? this.appIcon,
    channels: channels ?? this.channels,
    quietStartHour: quietStartHour ?? this.quietStartHour,
    quietEndHour: quietEndHour ?? this.quietEndHour,
    digestHour: digestHour ?? this.digestHour,
    seedColorHex: seedColorHex ?? this.seedColorHex,
    deepColorHex: deepColorHex ?? this.deepColorHex,
    islandColorHex: islandColorHex ?? this.islandColorHex,
    ivoryColorHex: ivoryColorHex ?? this.ivoryColorHex,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'appName': appName,
    'appNameEn': appNameEn,
    'packageId': packageId,
    'iosBundleId': effectiveIosBundleId,
    'features': <String, Object?>{
      'mediaSession': mediaSession,
      'foregroundService': foregroundService,
      'backgroundAudio': backgroundAudio,
      'notifications': notifications,
      'smartNotifications': smartNotifications,
      'notificationListener': notificationListener,
      'liveActivities': liveActivities,
      'pushNotifications': pushNotifications,
      'appIcon': appIcon,
    },
    'quietHours': <String, Object?>{
      'startHour': quietStartHour,
      'endHour': quietEndHour,
      'digestHour': digestHour,
    },
    'colors': <String, Object?>{
      'seed': seedColorHex,
      'deep': deepColorHex,
      'island': islandColorHex,
      'ivory': ivoryColorHex,
    },
    'channels': channels
        .map((SukoonBundleChannel c) => c.toJson())
        .toList(growable: false),
  };

  factory SukoonSystemBundleConfig.fromJson(Map<String, Object?> json) {
    final Map<String, Object?> features =
        (json['features'] as Map<String, Object?>?) ??
        const <String, Object?>{};
    final Map<String, Object?> quiet =
        (json['quietHours'] as Map<String, Object?>?) ??
        const <String, Object?>{};
    final Map<String, Object?> colors =
        (json['colors'] as Map<String, Object?>?) ?? const <String, Object?>{};
    bool feature(String key, bool fallback) =>
        (features[key] as bool?) ?? fallback;
    return SukoonSystemBundleConfig(
      appName: (json['appName'] as String?) ?? 'سكون',
      appNameEn: (json['appNameEn'] as String?) ?? 'Sukoon',
      packageId: (json['packageId'] as String?) ?? 'com.example.sukoon',
      iosBundleId: json['iosBundleId'] as String?,
      mediaSession: feature('mediaSession', true),
      foregroundService: feature('foregroundService', true),
      backgroundAudio: feature('backgroundAudio', true),
      notifications: feature('notifications', true),
      smartNotifications: feature('smartNotifications', true),
      notificationListener: feature('notificationListener', false),
      liveActivities: feature('liveActivities', true),
      pushNotifications: feature('pushNotifications', false),
      appIcon: feature('appIcon', true),
      channels: ((json['channels'] as List<Object?>?) ?? const <Object?>[])
          .map(
            (Object? c) => SukoonBundleChannel.fromJson(
              (c! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
          )
          .toList(growable: false),
      quietStartHour: (quiet['startHour'] as int?) ?? 23,
      quietEndHour: (quiet['endHour'] as int?) ?? 7,
      digestHour: (quiet['digestHour'] as int?) ?? 8,
      seedColorHex: (colors['seed'] as String?) ?? '#C9A86A',
      deepColorHex: (colors['deep'] as String?) ?? '#3E5C48',
      islandColorHex: (colors['island'] as String?) ?? '#0B0F0C',
      ivoryColorHex: (colors['ivory'] as String?) ?? '#F4F1E6',
    );
  }
}

/// A generated bundle: the ordered filename → content map plus a
/// few conveniences for studio UIs (file list, sizes, lookup).
class SukoonSystemBundle {
  const SukoonSystemBundle({required this.config, required this.files});

  final SukoonSystemBundleConfig config;

  /// Ordered, unmodifiable by convention: insertion order is the
  /// order a human should apply the files (manifest → plist →
  /// native stubs → JSON → assets → README → index).
  final Map<String, String> files;

  List<String> get fileNames => files.keys.toList(growable: false);

  int get fileCount => files.length;

  int get totalLines => files.values.fold<int>(
    0,
    (int sum, String content) => sum + '\n'.allMatches(content).length + 1,
  );

  int get totalBytes => files.values.fold<int>(
    0,
    (int sum, String content) => sum + utf8.encode(content).length,
  );

  String? operator [](String fileName) => files[fileName];
}

// ---------------------------------------------------------------------------
// Generator
// ---------------------------------------------------------------------------

/// Turns a [SukoonSystemBundleConfig] into the full system bundle.
///
/// Every method is pure and deterministic. [generate] is the entry
/// point the studio calls; the per-file methods are public so a UI
/// can preview or copy a single file without building the bundle.
abstract final class SukoonSystemBundleGenerator {
  /// The whole bundle as an ordered filename → content map.
  ///
  /// Files for disabled features are omitted entirely (no listener
  /// stub, no ActivityKit file, no icon spec), and the manifest /
  /// plist snippets drop the matching declarations — a bundle never
  /// asks for a permission its features do not use.
  static Map<String, String> generate(SukoonSystemBundleConfig config) {
    config.validate();
    final Map<String, String> files = <String, String>{
      'android/AndroidManifest.sukoon.xml': androidManifest(config),
      'ios/Info.plist.sukoon.xml': iosInfoPlist(config),
    };
    if (config.mediaSession || config.foregroundService) {
      files['android/app/src/main/kotlin/${config.packagePath}/'
          'SukoonMediaSessionService.kt'] = kotlinMediaSessionService(
        config,
      );
    }
    if (config.notificationListener) {
      files['android/app/src/main/kotlin/${config.packagePath}/'
              'SukoonNotificationListenerService.kt'] =
          kotlinNotificationListenerService(config);
    }
    if (config.liveActivities) {
      files['ios/SukoonLiveActivity.swift'] = swiftLiveActivity(config);
    }
    if (config.notifications) {
      files['sukoon/notification_channels.json'] = notificationChannelsJson(
        config,
      );
    }
    if (config.appIcon) {
      files['sukoon/app_icon_seed_spec.json'] = appIconSeedSpecJson(config);
      files['sukoon/ic_sukoon_seed.svg'] = seedIconSvg(config);
    }
    files['README_SUKOON_SYSTEM.md'] = readme(config, files.keys.toList());
    files['sukoon/system_bundle.json'] = bundleIndexJson(config, <String>[
      ...files.keys,
      'sukoon/system_bundle.json',
    ]);
    return Map<String, String>.unmodifiable(files);
  }

  /// Same as [generate], wrapped with the config for studio UIs.
  static SukoonSystemBundle bundle(SukoonSystemBundleConfig config) =>
      SukoonSystemBundle(config: config, files: generate(config));

  // ---------------------------------------------------------- Android

  /// Merge-ready `AndroidManifest.xml` snippet.
  ///
  /// Permissions sit at `<manifest>` level, services at
  /// `<application>` level; the comments mark exactly where each
  /// block goes. Nothing here replaces your launcher activity.
  static String androidManifest(SukoonSystemBundleConfig config) {
    config.validate();
    final StringBuffer b = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="utf-8"?>')
      ..writeln(
        '<!-- Sukoon UI v23 system bundle for ${_xml(config.appName)} '
        '(${_xml(config.packageId)}).',
      )
      ..writeln(
        '     Merge the blocks below into android/app/src/main/'
        'AndroidManifest.xml:',
      )
      ..writeln(
        '     permissions under <manifest>, services under '
        '<application>. -->',
      )
      ..writeln(
        '<manifest xmlns:android="http://schemas.android.com/apk/res/android">',
      )
      ..writeln();
    if (config.notifications) {
      b
        ..writeln(
          '    <!-- Runtime permission on Android 13+; ask in context, '
          'never at first launch. -->',
        )
        ..writeln(
          '    <uses-permission '
          'android:name="android.permission.POST_NOTIFICATIONS" />',
        );
    }
    if (config.foregroundService) {
      b..writeln(
        '    <uses-permission '
        'android:name="android.permission.FOREGROUND_SERVICE" />',
      );
      if (config.mediaSession) {
        b.writeln(
          '    <!-- Android 14+: the type must match '
          'android:foregroundServiceType below, and Play Console '
          'needs a foreground-service declaration for it. -->',
        );
        b.writeln(
          '    <uses-permission android:name="android.permission.'
          'FOREGROUND_SERVICE_MEDIA_PLAYBACK" />',
        );
      }
    }
    if (config.backgroundAudio) {
      b.writeln(
        '    <!-- Keeps playback alive with the screen off; '
        'Media3 acquires it for you when wake mode is set. -->',
      );
      b.writeln(
        '    <uses-permission android:name="android.permission.WAKE_LOCK" />',
      );
    }
    if (config.smartNotifications) {
      b
        ..writeln(
          '    <!-- Reschedule the morning summary after reboot. '
          'Exact-alarm permissions are intentionally NOT requested: '
          'a digest can arrive in a window, it is not an alarm. -->',
        )
        ..writeln(
          '    <uses-permission android:name="android.permission.'
          'RECEIVE_BOOT_COMPLETED" />',
        );
    }
    b
      ..writeln()
      ..writeln(
        '    <!-- Merge into your existing <application> element; '
        'keep your launcher activity. -->',
      )
      ..writeln('    <application')
      ..writeln('        android:label="${_xml(config.appName)}"')
      ..writeln(
        '        android:icon="@mipmap/ic_launcher" '
        'android:roundIcon="@mipmap/ic_launcher_round">',
      );
    if (config.notifications) {
      b
        ..writeln()
        ..writeln(
          '        <!-- Default small icon + accent for notifications '
          'that do not set their own. -->',
        )
        ..writeln('        <meta-data android:name="sukoon.notification.icon"')
        ..writeln('            android:resource="@drawable/ic_sukoon_seed" />')
        ..writeln('        <meta-data android:name="sukoon.notification.color"')
        ..writeln(
          '            android:value="${_xml(config.seedColorHex)}" />',
        );
    }
    if (config.mediaSession || config.foregroundService) {
      b
        ..writeln()
        ..writeln(
          '        <!-- Media session + foreground playback service '
          '(Media3). Exported so the system UI, Bluetooth and '
          'Android Auto can bind to it. -->',
        )
        ..writeln('        <service')
        ..writeln('            android:name=".SukoonMediaSessionService"')
        ..writeln('            android:exported="true"');
      if (config.foregroundService && config.mediaSession) {
        b.writeln('            android:foregroundServiceType="mediaPlayback"');
      }
      b
        ..writeln('            android:label="${_xml(config.appName)}">')
        ..writeln('            <intent-filter>')
        ..writeln(
          '                <action android:name="androidx.media3.session.'
          'MediaSessionService" />',
        )
        ..writeln(
          '                <action android:name="android.media.session.'
          'MediaSessionService" />',
        )
        ..writeln('            </intent-filter>')
        ..writeln('        </service>');
    }
    if (config.notificationListener) {
      b
        ..writeln()
        ..writeln(
          '        <!-- Smart center: reads other apps\' notifications. '
          'The user must grant this in Settings > Notification '
          'access; it cannot be requested at runtime. Play policy '
          'requires a declaration + a core-function justification. -->',
        )
        ..writeln('        <service')
        ..writeln(
          '            android:name=".SukoonNotificationListenerService"',
        )
        ..writeln('            android:exported="true"')
        ..writeln(
          '            android:label="${_xml(config.appName)} '
          'smart center"',
        )
        ..writeln(
          '            android:permission="android.permission.'
          'BIND_NOTIFICATION_LISTENER_SERVICE">',
        )
        ..writeln('            <intent-filter>')
        ..writeln(
          '                <action android:name="android.service.'
          'notification.NotificationListenerService" />',
        )
        ..writeln('            </intent-filter>')
        ..writeln(
          '            <meta-data android:name="android.service.'
          'notification.default_filter_types"',
        )
        ..writeln('                android:value="alerting|conversations" />')
        ..writeln('        </service>');
    }
    b
      ..writeln('    </application>')
      ..writeln('</manifest>');
    return b.toString();
  }

  // -------------------------------------------------------------- iOS

  /// Merge-ready `Info.plist` snippet (keys to paste into the
  /// existing `<dict>`; not a whole plist).
  static String iosInfoPlist(SukoonSystemBundleConfig config) {
    config.validate();
    final List<String> modes = <String>[
      if (config.backgroundAudio) 'audio',
      if (config.pushNotifications) 'remote-notification',
      if (config.smartNotifications) 'fetch',
    ];
    final StringBuffer b = StringBuffer()
      ..writeln(
        '<!-- Sukoon UI v23 system bundle for ${_xml(config.appName)} '
        '(${_xml(config.effectiveIosBundleId)}).',
      )
      ..writeln(
        '     Paste these keys into ios/Runner/Info.plist inside the '
        'top-level <dict>. -->',
      )
      ..writeln('<key>CFBundleDisplayName</key>')
      ..writeln('<string>${_xml(config.appName)}</string>');
    if (modes.isNotEmpty) {
      b
        ..writeln()
        ..writeln(
          '<!-- Background modes: declare only what the app really '
          'does; App Review checks each one. -->',
        )
        ..writeln('<key>UIBackgroundModes</key>')
        ..writeln('<array>');
      for (final String mode in modes) {
        b.writeln('    <string>$mode</string>');
      }
      b.writeln('</array>');
    }
    if (config.liveActivities) {
      b
        ..writeln()
        ..writeln(
          '<!-- Live Activities / Dynamic Island (iOS 16.1+). '
          'Also add a Widget Extension target containing '
          'SukoonLiveActivity.swift. -->',
        )
        ..writeln('<key>NSSupportsLiveActivities</key>')
        ..writeln('<true/>')
        ..writeln(
          '<!-- Frequent updates need a real need (live scores, '
          'delivery ETAs); leave off for calm media/digest use. -->',
        )
        ..writeln('<key>NSSupportsLiveActivitiesFrequentUpdates</key>')
        ..writeln('<false/>');
    }
    if (config.smartNotifications) {
      b
        ..writeln()
        ..writeln(
          '<!-- Morning summary refresh. Register this identifier '
          'with BGTaskScheduler in AppDelegate and schedule it for '
          'around ${_hour(config.digestHour)} local time; iOS '
          'decides the exact moment. -->',
        )
        ..writeln('<key>BGTaskSchedulerPermittedIdentifiers</key>')
        ..writeln('<array>')
        ..writeln(
          '    <string>${_xml(config.effectiveIosBundleId)}'
          '.morning-summary</string>',
        )
        ..writeln('</array>');
    }
    if (config.notifications) {
      b
        ..writeln()
        ..writeln(
          '<!-- Notification permission is requested at runtime via '
          'UNUserNotificationCenter; there is no plist key for it. '
          'Quiet hours ${_hour(config.quietStartHour)} → '
          '${_hour(config.quietEndHour)} and the digest are app '
          'logic, mirrored in sukoon/notification_channels.json. -->',
        );
    }
    return b.toString();
  }

  // ------------------------------------------------------------ Swift

  /// ActivityKit widget-extension stub for Live Activities +
  /// Dynamic Island. Add it to a Widget Extension target; the
  /// attributes type must be shared with the app target.
  static String swiftLiveActivity(SukoonSystemBundleConfig config) {
    config.validate();
    return _fill(_swiftTemplate, config);
  }

  static const String _swiftTemplate = r'''
// Sukoon UI v23 — Live Activity / Dynamic Island stub for __APP_NAME__.
// Add this file to a Widget Extension target (File > New > Target >
// Widget Extension, "Include Live Activity"), and share the
// __PREFIX__LiveAttributes type with the app target so the app can
// start/update/end the activity. Requires iOS 16.1+ and
// NSSupportsLiveActivities in Info.plist (see Info.plist.sukoon.xml).
//
// Calm black island, ivory text, one gold seed dot, hairline
// progress. No glow, no gradients shouting for attention.

import ActivityKit
import SwiftUI
import WidgetKit

// MARK: - Attributes (shared between app + widget extension)

@available(iOS 16.1, *)
struct __PREFIX__LiveAttributes: ActivityAttributes {
    enum Kind: String, Codable, Hashable {
        case media, call, delivery, workout, timer
    }

    struct ContentState: Codable, Hashable {
        var title: String
        var subtitle: String
        /// 0...1 for media/delivery/workout; nil for calls.
        var progress: Double?
        var isPlaying: Bool
        /// Epoch seconds when this state stops being true.
        var staleAt: Double?
    }

    var kind: Kind
    var appName: String
}

// MARK: - Calm palette (from the Sukoon seed spec)

private extension Color {
    static let sukoonSeed = Color(red: __SEED_R__, green: __SEED_G__, blue: __SEED_B__)
    static let sukoonIsland = Color(red: __ISLAND_R__, green: __ISLAND_G__, blue: __ISLAND_B__)
    static let sukoonIvory = Color(red: __IVORY_R__, green: __IVORY_G__, blue: __IVORY_B__)
}

private struct SeedDot: View {
    var body: some View {
        Circle().fill(Color.sukoonSeed).frame(width: 8, height: 8)
    }
}

private struct ProgressHairline: View {
    let progress: Double
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.sukoonIvory.opacity(0.18))
                Capsule().fill(Color.sukoonSeed)
                    .frame(width: geo.size.width * min(max(progress, 0), 1))
            }
        }
        .frame(height: 3)
    }
}

// MARK: - Widget

@available(iOS 16.1, *)
struct __PREFIX__LiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: __PREFIX__LiveAttributes.self) { context in
            // Lock screen / banner presentation.
            HStack(spacing: 12) {
                SeedDot()
                VStack(alignment: .leading, spacing: 2) {
                    Text(context.state.title)
                        .font(.headline)
                        .foregroundStyle(Color.sukoonIvory)
                        .lineLimit(1)
                    Text(context.state.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(Color.sukoonIvory.opacity(0.72))
                        .lineLimit(1)
                    if let progress = context.state.progress {
                        ProgressHairline(progress: progress)
                            .padding(.top, 4)
                    }
                }
                Spacer()
                Image(systemName: context.state.isPlaying ? "pause.fill" : "play.fill")
                    .foregroundStyle(Color.sukoonIvory)
            }
            .padding(16)
            .activityBackgroundTint(Color.sukoonIsland)
            .activitySystemActionForegroundColor(Color.sukoonIvory)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) {
                        SeedDot()
                        Text(context.attributes.appName)
                            .font(.caption)
                            .foregroundStyle(Color.sukoonIvory.opacity(0.72))
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Image(systemName: context.state.isPlaying ? "pause.fill" : "play.fill")
                        .foregroundStyle(Color.sukoonIvory)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 2) {
                        Text(context.state.title)
                            .font(.headline)
                            .foregroundStyle(Color.sukoonIvory)
                            .lineLimit(1)
                        Text(context.state.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(Color.sukoonIvory.opacity(0.72))
                            .lineLimit(1)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if let progress = context.state.progress {
                        ProgressHairline(progress: progress)
                    }
                }
            } compactLeading: {
                SeedDot()
            } compactTrailing: {
                Image(systemName: context.state.isPlaying ? "pause.fill" : "play.fill")
                    .foregroundStyle(Color.sukoonIvory)
            } minimal: {
                SeedDot()
            }
            .keylineTint(Color.sukoonSeed)
        }
    }
}

// MARK: - App-side controller (call from the app target)

@available(iOS 16.1, *)
enum __PREFIX__LiveActivityController {
    /// Live Activities are user-controlled; always check first and
    /// degrade calmly to a normal notification when disabled.
    static var isAvailable: Bool {
        ActivityAuthorizationInfo().areActivitiesEnabled
    }

    @discardableResult
    static func start(
        kind: __PREFIX__LiveAttributes.Kind,
        state: __PREFIX__LiveAttributes.ContentState
    ) -> Activity<__PREFIX__LiveAttributes>? {
        guard isAvailable else { return nil }
        let attributes = __PREFIX__LiveAttributes(kind: kind, appName: "__APP_NAME_SWIFT__")
        // TODO: pass a push token type only if your server updates
        // activities via APNs; local updates need no token.
        return try? Activity.request(
            attributes: attributes,
            content: .init(state: state, staleDate: staleDate(state)),
            pushType: nil
        )
    }

    static func update(
        _ activity: Activity<__PREFIX__LiveAttributes>,
        state: __PREFIX__LiveAttributes.ContentState
    ) async {
        await activity.update(.init(state: state, staleDate: staleDate(state)))
    }

    static func end(
        _ activity: Activity<__PREFIX__LiveAttributes>,
        finalState: __PREFIX__LiveAttributes.ContentState
    ) async {
        await activity.end(
            .init(state: finalState, staleDate: nil),
            dismissalPolicy: .default
        )
    }

    private static func staleDate(
        _ state: __PREFIX__LiveAttributes.ContentState
    ) -> Date? {
        state.staleAt.map { Date(timeIntervalSince1970: $0) }
    }
}
''';

  // ----------------------------------------------------------- Kotlin

  /// Media3 `MediaSessionService` stub with the configured
  /// notification channels created on service start.
  static String kotlinMediaSessionService(SukoonSystemBundleConfig config) {
    config.validate();
    final String channelCode = config.notifications
        ? config.channels.map(_kotlinChannel).join('\n')
        : '        // Notifications are disabled in this bundle; '
              'no channels to create.';
    final String channelIds = config.notifications
        ? config.channels
              .map(
                (SukoonBundleChannel c) =>
                    '    const val ${_kotlinConst(c.id)} = "${c.id}"',
              )
              .join('\n')
        : '    // No channels in this bundle.';
    return _fill(_kotlinMediaTemplate, config)
        .replaceAll('__CHANNEL_CODE__', channelCode)
        .replaceAll('__CHANNEL_IDS__', channelIds);
  }

  static String _kotlinChannel(SukoonBundleChannel c) {
    final StringBuffer b = StringBuffer()
      ..writeln('        createChannel(')
      ..writeln('            id = SukoonChannels.${_kotlinConst(c.id)},')
      ..writeln('            name = "${_escCode(c.nameAr)}",')
      ..writeln(
        '            importance = NotificationManager.${c.importance.androidName},',
      )
      ..writeln('            description = "${_escCode(c.descriptionAr)}",')
      ..writeln('            sound = ${c.sound},')
      ..writeln('            vibration = ${c.vibration},')
      ..writeln('            badge = ${c.showBadge},')
      ..write('        )');
    return b.toString();
  }

  static const String _kotlinMediaTemplate = r'''
package __PACKAGE_ID__

// Sukoon UI v23 — media session + foreground playback service for
// __APP_NAME__ (__PACKAGE_ID__).
//
// Dependencies (app/build.gradle): androidx.media3:media3-session
// and androidx.media3:media3-exoplayer (same version). Declare the
// service in AndroidManifest.xml — see AndroidManifest.sukoon.xml in
// this bundle. Media3 builds the media notification and promotes
// the service to foreground while playing; your job is the player,
// the queue, and artwork.
//
// Honest limits: this stub plays nothing by itself. Feed it media
// items from your app (see TODOs), and keep a single player instance
// owned by this service so lock-screen, shade, Bluetooth and the
// in-app UI never disagree about what is playing.

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.media.AudioAttributes
import android.os.Build
import androidx.annotation.RequiresApi
import androidx.core.app.NotificationCompat
import androidx.media3.common.AudioAttributes as Media3AudioAttributes
import androidx.media3.common.C
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.session.MediaSession
import androidx.media3.session.MediaSessionService

/** Notification channel ids — stable forever once shipped. */
object SukoonChannels {
__CHANNEL_IDS__
}

class SukoonMediaSessionService : MediaSessionService() {

    private var mediaSession: MediaSession? = null

    override fun onCreate() {
        super.onCreate()
        createNotificationChannels()

        val player = ExoPlayer.Builder(this)
            .setAudioAttributes(
                Media3AudioAttributes.Builder()
                    .setUsage(C.USAGE_MEDIA)
                    .setContentType(C.AUDIO_CONTENT_TYPE_MUSIC)
                    .build(),
                /* handleAudioFocus = */ true,
            )
            .setHandleAudioBecomingNoisy(true)
            .setWakeMode(C.WAKE_MODE_NETWORK)
            .build()

        // TODO: restore the queue here (your repository / DataStore),
        // e.g. player.setMediaItems(items); player.prepare()
        // TODO: attach a Player.Listener to persist position and to
        // update the Live Activity / island state on track change.

        mediaSession = MediaSession.Builder(this, player)
            // TODO: set a session activity PendingIntent that opens
            // your now-playing screen when the notification is tapped.
            .build()
    }

    override fun onGetSession(
        controllerInfo: MediaSession.ControllerInfo,
    ): MediaSession? = mediaSession

    override fun onDestroy() {
        mediaSession?.run {
            player.release()
            release()
        }
        mediaSession = null
        super.onDestroy()
    }

    // Channels are created once; Android freezes importance/sound
    // after first creation, so ship the right values the first time.
    // Quiet hours (__QUIET_START__:00 -> __QUIET_END__:00) and the
    // morning digest (__DIGEST_HOUR__:00) are app logic layered on
    // top — see sukoon/notification_channels.json.
    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
__CHANNEL_CODE__
    }

    @RequiresApi(Build.VERSION_CODES.O)
    private fun createChannel(
        id: String,
        name: String,
        importance: Int,
        description: String,
        sound: Boolean,
        vibration: Boolean,
        badge: Boolean,
    ) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager =
            getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (manager.getNotificationChannel(id) != null) return
        val channel = NotificationChannel(id, name, importance).apply {
            this.description = description
            setShowBadge(badge)
            enableVibration(vibration)
            if (!sound) setSound(null, null)
            lockscreenVisibility = NotificationCompat.VISIBILITY_PUBLIC
            if (sound) {
                setSound(
                    android.provider.Settings.System.DEFAULT_NOTIFICATION_URI,
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build(),
                )
            }
        }
        manager.createNotificationChannel(channel)
    }
}
''';

  /// Notification-listener stub. Only generated when the opt-in
  /// [SukoonSystemBundleConfig.notificationListener] toggle is on.
  static String kotlinNotificationListenerService(
    SukoonSystemBundleConfig config,
  ) {
    config.validate();
    return _fill(_kotlinListenerTemplate, config);
  }

  static const String _kotlinListenerTemplate = r'''
package __PACKAGE_ID__

// Sukoon UI v23 — notification listener for __APP_NAME__
// (__PACKAGE_ID__), feeding the smart notification center.
//
// PRIVACY CONTRACT (keep it, and say it in your store listing):
// notifications are processed ON DEVICE to group, quiet and digest
// them. Nothing here uploads titles or bodies anywhere. The user
// grants access manually in Settings > Notification access and can
// revoke it at any time; handle revocation by falling back to your
// own app's notifications only.
//
// Declare the service in AndroidManifest.xml — see
// AndroidManifest.sukoon.xml in this bundle. Google Play requires a
// declaration and a core-function justification for this permission.

import android.app.Notification
import android.os.Build
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

/** One captured notification, reduced to what the rules engine needs. */
data class SukoonCapturedNotification(
    val key: String,
    val packageName: String,
    val title: String,
    val body: String,
    val channelId: String?,
    val postedAtMillis: Long,
    val isOngoing: Boolean,
)

class SukoonNotificationListenerService : NotificationListenerService() {

    override fun onListenerConnected() {
        super.onListenerConnected()
        // TODO: seed the smart center from activeNotifications so a
        // reboot does not empty the morning summary.
        // val existing = activeNotifications.mapNotNull { it.toCaptured() }
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val captured = sbn.toCaptured() ?: return
        // TODO: hand `captured` to your Sukoon smart-rules engine
        // (quiet hours __QUIET_START__:00 -> __QUIET_END__:00, digest
        // at __DIGEST_HOUR__:00). Never log title/body in release
        // builds — they are other apps' private content.
        onCaptured(captured)
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification) {
        // TODO: drop sbn.key from the smart center so dismissed
        // notifications do not reappear in the morning summary.
    }

    /** Replace with your bridge (MethodChannel / repository call). */
    private fun onCaptured(notification: SukoonCapturedNotification) {
        // Intentionally empty in the stub.
    }

    private fun StatusBarNotification.toCaptured():
        SukoonCapturedNotification? {
        // Skip our own notifications to avoid feedback loops.
        if (packageName == "__PACKAGE_ID__") return null
        val extras = notification.extras
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)
            ?.toString().orEmpty()
        val body = extras.getCharSequence(Notification.EXTRA_BIG_TEXT)
            ?.toString()
            ?: extras.getCharSequence(Notification.EXTRA_TEXT)
                ?.toString().orEmpty()
        if (title.isBlank() && body.isBlank()) return null
        return SukoonCapturedNotification(
            key = key,
            packageName = packageName,
            title = title,
            body = body,
            // Notification.channelId needs API 26+; guard or
            // raise minSdk if you support older devices.
            channelId = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                notification.channelId
            } else {
                null
            },
            postedAtMillis = postTime,
            isOngoing = isOngoing,
        )
    }
}
''';

  // ------------------------------------------------------------- JSON

  /// Shared channel configuration: one source for Android channel
  /// creation, iOS interruption levels and the smart-rules engine.
  static String notificationChannelsJson(SukoonSystemBundleConfig config) {
    config.validate();
    final Map<String, Object?> json = <String, Object?>{
      'sukoonSystemBundleVersion': sukoonSystemBundleVersion,
      'appName': config.appName,
      'appNameEn': config.appNameEn,
      'packageId': config.packageId,
      'iosBundleId': config.effectiveIosBundleId,
      'quietHours': <String, Object?>{
        'startHour': config.quietStartHour,
        'endHour': config.quietEndHour,
        'wrapsMidnight': config.quietStartHour > config.quietEndHour,
        'enabled':
            config.smartNotifications &&
            config.quietStartHour != config.quietEndHour,
        'urgentBypasses': true,
      },
      'morningSummary': <String, Object?>{
        'enabled': config.smartNotifications,
        'digestHour': config.digestHour,
        'iosBackgroundTaskId': '${config.effectiveIosBundleId}.morning-summary',
      },
      'channels': config.channels
          .map((SukoonBundleChannel c) => c.toJson())
          .toList(growable: false),
    };
    return '${const JsonEncoder.withIndent('  ').convert(json)}\n';
  }

  /// App-icon / gold-seed asset specification: every size both
  /// stores ask for, the petal geometry, and the calm rules
  /// (matte, one seed, no glow) a designer or generator must keep.
  static String appIconSeedSpecJson(SukoonSystemBundleConfig config) {
    config.validate();
    final Map<String, Object?> json = <String, Object?>{
      'sukoonSystemBundleVersion': sukoonSystemBundleVersion,
      'appName': config.appName,
      'appNameEn': config.appNameEn,
      'mark': <String, Object?>{
        'descriptionAr':
            'بتلة هادئة بزاوية حادة واحدة وبذرة ذهبية واحدة — '
            'بدون توهج وبدون تدرجات صارخة',
        'descriptionEn':
            'One calm petal with a single sharp corner and one gold '
            'seed — no glow, no loud gradients',
        'sourceSvg': 'sukoon/ic_sukoon_seed.svg',
        'petalCornerRatio': 0.32,
        'seedDiameterRatio': 0.16,
        'safeZoneRatio': 0.66,
        'colors': <String, Object?>{
          'seed': config.seedColorHex,
          'deep': config.deepColorHex,
          'island': config.islandColorHex,
          'ivory': config.ivoryColorHex,
          'background': config.islandColorHex,
          'foreground': config.ivoryColorHex,
        },
      },
      'android': <String, Object?>{
        'adaptiveIcon': <String, Object?>{
          'foreground':
              'ic_launcher_foreground (petal + seed, '
              'transparent, inside the 66% safe zone)',
          'background':
              'ic_launcher_background (flat '
              '${config.islandColorHex})',
          'monochrome':
              'ic_launcher_monochrome (single-color petal '
              '+ seed for themed icons, Android 13+)',
          'canvasDp': 108,
          'safeZoneDp': 72,
        },
        'legacySizesPx': <String, Object?>{
          'mdpi': 48,
          'hdpi': 72,
          'xhdpi': 96,
          'xxhdpi': 144,
          'xxxhdpi': 192,
        },
        'notificationSmallIcon': <String, Object?>{
          'resource': 'drawable/ic_sukoon_seed',
          'rule':
              'white silhouette on transparent; Android tints '
              'it with sukoon.notification.color',
          'sizesPx': <int>[24, 36, 48, 72, 96],
        },
        'playStoreIconPx': 512,
      },
      'ios': <String, Object?>{
        'appIconSizesPx': <int>[
          20,
          29,
          40,
          58,
          60,
          76,
          80,
          87,
          120,
          152,
          167,
          180,
          1024,
        ],
        'appStoreIconPx': 1024,
        'rules': <String>[
          'no alpha channel',
          'no pre-rounded corners (iOS masks them)',
          'keep the seed inside the center 66% safe zone',
        ],
      },
      'doNot': <String>[
        'no glow or outer shadow behind the seed',
        'no more than one gold element',
        'no text inside the icon',
        'do not stretch the petal; scale uniformly',
      ],
    };
    return '${const JsonEncoder.withIndent('  ').convert(json)}\n';
  }

  /// The petal + gold-seed mark as a standalone SVG (also the
  /// source for generating every icon size in the spec).
  static String seedIconSvg(SukoonSystemBundleConfig config) {
    config.validate();
    return _fill(_seedSvgTemplate, config);
  }

  static const String _seedSvgTemplate = r'''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108" role="img" aria-label="__APP_NAME_EN_XML__ seed mark">
  <!-- Sukoon UI v23 seed mark for __APP_NAME_EN_XML__: calm island
       ground, ivory petal (one sharp corner, ratio 0.32), one gold
       seed. No glow. Foreground lives inside the 66% safe zone so
       adaptive-icon masks never crop it. -->
  <rect width="108" height="108" fill="__ISLAND_HEX__"/>
  <path d="M30 30 H66 Q78 30 78 42 V62 Q78 78 62 78 H42 Q30 78 30 66 Z"
        fill="__IVORY_HEX__"/>
  <circle cx="63" cy="63" r="8.6" fill="__SEED_HEX__"/>
</svg>
''';

  /// Machine-readable bundle index (config echo + file list), for
  /// studio UIs and CI checks that a bundle was applied completely.
  static String bundleIndexJson(
    SukoonSystemBundleConfig config,
    List<String> fileNames,
  ) {
    config.validate();
    final Map<String, Object?> json = <String, Object?>{
      'sukoonSystemBundleVersion': sukoonSystemBundleVersion,
      'generatedBy': 'SukoonSystemBundleGenerator (Sukoon UI v23)',
      'deterministic': true,
      'config': config.toJson(),
      'files': fileNames,
      'applyOrderNoteAr':
          'طبّق الملفات بالترتيب: المانيفست ثم Info.plist ثم '
          'الأكواد الأصلية ثم JSON ثم الأيقونة ثم README',
      'applyOrderNoteEn':
          'Apply in order: manifest, Info.plist, native stubs, '
          'JSON, icon assets, README.',
    };
    return '${const JsonEncoder.withIndent('  ').convert(json)}\n';
  }

  // ----------------------------------------------------------- README

  /// Bilingual (Arabic first, then English) setup guide listing
  /// exactly the files this config produced.
  static String readme(
    SukoonSystemBundleConfig config,
    List<String> filesSoFar,
  ) {
    config.validate();
    final List<String> files = <String>[
      ...filesSoFar,
      'README_SUKOON_SYSTEM.md',
      'sukoon/system_bundle.json',
    ];
    final StringBuffer b = StringBuffer()
      ..writeln(
        '# حزمة نظام سكون — ${config.appName} '
        '(${config.packageId})',
      )
      ..writeln()
      ..writeln(
        'اتولّدت بـ Sukoon UI v23 (`SukoonSystemBundleGenerator`). '
        'الحزمة دي هي «نص النظام» اللي أي تطبيق محتاجه قبل ما '
        'الإشعارات والوسائط والجزيرة الحية يشتغلوا: مانيفست، '
        'Info.plist، أكواد Kotlin/Swift جاهزة للتعديل، إعدادات '
        'قنوات، ومواصفات أيقونة. زجاج هادئ، جزيرة سوداء، بذرة '
        'ذهبية واحدة، **بدون توهج**.',
      )
      ..writeln()
      ..writeln('## الملفات')
      ..writeln();
    for (final String file in files) {
      b.writeln('- `$file`');
    }
    b
      ..writeln()
      ..writeln('## خطوات الإعداد (Android)')
      ..writeln()
      ..writeln(
        '1. ادمج `android/AndroidManifest.sukoon.xml` في '
        '`android/app/src/main/AndroidManifest.xml` (الصلاحيات تحت '
        '`<manifest>` والخدمات تحت `<application>`).',
      );
    if (config.mediaSession || config.foregroundService) {
      b.writeln(
        '2. انسخ `SukoonMediaSessionService.kt` لمساره داخل '
        '`android/app/src/main/kotlin/${config.packagePath}/` '
        'وضيف اعتماديات Media3 (`media3-session` + '
        '`media3-exoplayer`) ووصّل المشغّل وقائمة التشغيل '
        'والأغلفة (أماكن TODO في الملف).',
      );
    }
    if (config.notifications) {
      b.writeln(
        '3. اطلب صلاحية `POST_NOTIFICATIONS` وقت الحاجة مش أول '
        'تشغيل، واعمل أيقونة `drawable/ic_sukoon_seed` بيضاء '
        'شفافة حسب مواصفات الأيقونة.',
      );
    }
    if (config.notificationListener) {
      b.writeln(
        '4. مستمع الإشعارات اختياري وحساس: المستخدم لازم يفعّله '
        'بنفسه من الإعدادات > الوصول للإشعارات، وGoogle Play '
        'بيطلب تصريح وسبب أساسي. المعالجة على الجهاز فقط — '
        'متطلّعش عناوين أو نصوص إشعارات بره الجهاز.',
      );
    }
    if (config.smartNotifications) {
      b.writeln(
        '5. الوضع الهادئ ${_hour(config.quietStartHour)} ← '
        '${_hour(config.quietEndHour)} وملخص الصباح '
        '${_hour(config.digestHour)} منطق تطبيق فوق القنوات في '
        '`sukoon/notification_channels.json`؛ العاجل دايماً '
        'بيعدّي الوضع الهادئ.',
      );
    }
    b
      ..writeln()
      ..writeln('## خطوات الإعداد (iOS)')
      ..writeln()
      ..writeln(
        '1. الصق مفاتيح `ios/Info.plist.sukoon.xml` داخل '
        '`ios/Runner/Info.plist`.',
      );
    if (config.liveActivities) {
      b.writeln(
        '2. اعمل Widget Extension target وحط فيه '
        '`ios/SukoonLiveActivity.swift`، وشارك نوع '
        '`${config.typePrefix}LiveAttributes` مع التطبيق الأساسي. '
        'الأنشطة الحية iOS 16.1+ والمستخدم يقدر يقفلها — '
        'اتعامل مع غيابها بهدوء بإشعار عادي.',
      );
    }
    if (config.backgroundAudio) {
      b.writeln(
        '3. الصوت في الخلفية محتاج `UIBackgroundModes: audio` '
        '(موجود في المقتطف) وجلسة صوت مظبوطة في التطبيق.',
      );
    }
    if (config.pushNotifications) {
      b.writeln(
        '4. الإشعارات البعيدة محتاجة إعداد APNs/FCM الخاص بيك؛ '
        'الحزمة بتعلن الوضع بس ومبتبعتش حاجة.',
      );
    }
    b
      ..writeln()
      ..writeln('## حدود صريحة')
      ..writeln()
      ..writeln(
        '- الكود المتولّد نقطة بداية صحيحة الشكل، مش تطبيق '
        'جاهز: المشغّل والأغلفة والصلاحيات وتصاريح المتاجر '
        'مسؤوليتك.',
      )
      ..writeln(
        '- قنوات أندرويد بتتجمّد أهميتها بعد أول إنشاء؛ اختار '
        'القيم الصح من أول إصدار.',
      )
      ..writeln(
        '- توليد الحزمة حتمي (نفس الإعدادات = نفس الملفات '
        'بالحرف)، فتقدر تراجع الفرق قبل ما تطبّق أي تحديث.',
      )
      ..writeln()
      ..writeln('---')
      ..writeln()
      ..writeln(
        '# Sukoon system bundle — ${config.appNameEn} '
        '(${config.packageId})',
      )
      ..writeln()
      ..writeln(
        'Generated by Sukoon UI v23 (`SukoonSystemBundleGenerator`). '
        'This bundle is the system half an app needs before '
        'notifications, media playback and the live island can run: '
        'manifest + Info.plist snippets, editable Kotlin/Swift '
        'stubs, channel configuration and icon specs. Calm glass, '
        'black island, one gold seed, **no glow**.',
      )
      ..writeln()
      ..writeln('## Files')
      ..writeln();
    for (final String file in files) {
      b.writeln('- `$file`');
    }
    b
      ..writeln()
      ..writeln('## Setup (Android)')
      ..writeln()
      ..writeln(
        '1. Merge `android/AndroidManifest.sukoon.xml` into '
        '`android/app/src/main/AndroidManifest.xml` (permissions '
        'under `<manifest>`, services under `<application>`).',
      );
    if (config.mediaSession || config.foregroundService) {
      b.writeln(
        '2. Copy `SukoonMediaSessionService.kt` to '
        '`android/app/src/main/kotlin/${config.packagePath}/`, add '
        'the Media3 dependencies (`media3-session` + '
        '`media3-exoplayer`), and wire your player, queue and '
        'artwork at the TODOs.',
      );
    }
    if (config.notifications) {
      b.writeln(
        '3. Request `POST_NOTIFICATIONS` in context (never at '
        'first launch) and add the white-on-transparent '
        '`drawable/ic_sukoon_seed` small icon from the icon spec.',
      );
    }
    if (config.notificationListener) {
      b.writeln(
        '4. The notification listener is opt-in and sensitive: the '
        'user grants it in Settings > Notification access, and '
        'Google Play requires a declaration with a core-function '
        'justification. Process on device only — never upload '
        'other apps\' notification titles or bodies.',
      );
    }
    if (config.smartNotifications) {
      b.writeln(
        '5. Quiet hours ${_hour(config.quietStartHour)} → '
        '${_hour(config.quietEndHour)} and the '
        '${_hour(config.digestHour)} morning summary are app logic '
        'over `sukoon/notification_channels.json`; urgent items '
        'always bypass quiet hours.',
      );
    }
    b
      ..writeln()
      ..writeln('## Setup (iOS)')
      ..writeln()
      ..writeln(
        '1. Paste the keys from `ios/Info.plist.sukoon.xml` into '
        '`ios/Runner/Info.plist`.',
      );
    if (config.liveActivities) {
      b.writeln(
        '2. Create a Widget Extension target containing '
        '`ios/SukoonLiveActivity.swift` and share the '
        '`${config.typePrefix}LiveAttributes` type with the app '
        'target. Live Activities need iOS 16.1+ and can be turned '
        'off by the user — fall back calmly to a notification.',
      );
    }
    if (config.backgroundAudio) {
      b.writeln(
        '3. Background audio needs `UIBackgroundModes: audio` '
        '(in the snippet) plus a correctly configured audio '
        'session in the app.',
      );
    }
    if (config.pushNotifications) {
      b.writeln(
        '4. Remote push needs your own APNs/FCM setup; this bundle '
        'only declares the background mode and sends nothing.',
      );
    }
    b
      ..writeln()
      ..writeln('## Honest limits')
      ..writeln()
      ..writeln(
        '- Generated code is a correct-shaped starting point, not '
        'a finished app: player, artwork, runtime permissions and '
        'store declarations are yours.',
      )
      ..writeln(
        '- Android freezes a channel\'s importance after first '
        'creation; ship the right values first time.',
      )
      ..writeln(
        '- Generation is deterministic (same config, byte-identical '
        'files), so bundle updates can be diffed before applying.',
      );
    return b.toString();
  }

  // ---------------------------------------------------------- helpers

  static String _hour(int hour) => '${hour.toString().padLeft(2, '0')}:00';

  /// XML text/attribute escaping for names landing in snippets.
  static String _xml(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  /// Escapes a value for a double-quoted Kotlin/Swift string
  /// literal (including `$`, which starts interpolation in both).
  static String _escCode(String value) => value
      .replaceAll(r'\', r'\\')
      .replaceAll('"', r'\"')
      .replaceAll(r'$', r'\$')
      .replaceAll('\n', r'\n')
      .replaceAll('\r', r'\r')
      .replaceAll('\t', r'\t');

  /// `messages` → `MESSAGES`, `health_care` → `HEALTH_CARE`.
  static String _kotlinConst(String channelId) => channelId.toUpperCase();

  static (String, String, String) _rgbParts(String hex) {
    String part(int start) =>
        (int.parse(hex.substring(start, start + 2), radix: 16) / 255)
            .toStringAsFixed(3);
    return (part(1), part(3), part(5));
  }

  /// Fills `__PLACEHOLDER__` tokens in the raw native templates.
  /// Raw templates keep generated `$`/interpolation syntax literal;
  /// every substituted value is escaped for its target language.
  static String _fill(String template, SukoonSystemBundleConfig config) {
    final (String seedR, String seedG, String seedB) = _rgbParts(
      config.seedColorHex,
    );
    final (String islandR, String islandG, String islandB) = _rgbParts(
      config.islandColorHex,
    );
    final (String ivoryR, String ivoryG, String ivoryB) = _rgbParts(
      config.ivoryColorHex,
    );
    return template
        .replaceAll('__APP_NAME_SWIFT__', _escCode(config.appName))
        .replaceAll('__APP_NAME_EN_XML__', _xml(config.appNameEn))
        .replaceAll('__APP_NAME__', config.appName)
        .replaceAll('__PACKAGE_ID__', config.packageId)
        .replaceAll('__BUNDLE_ID__', config.effectiveIosBundleId)
        .replaceAll('__PREFIX__', config.typePrefix)
        .replaceAll('__SEED_HEX__', config.seedColorHex)
        .replaceAll('__ISLAND_HEX__', config.islandColorHex)
        .replaceAll('__IVORY_HEX__', config.ivoryColorHex)
        .replaceAll('__SEED_R__', seedR)
        .replaceAll('__SEED_G__', seedG)
        .replaceAll('__SEED_B__', seedB)
        .replaceAll('__ISLAND_R__', islandR)
        .replaceAll('__ISLAND_G__', islandG)
        .replaceAll('__ISLAND_B__', islandB)
        .replaceAll('__IVORY_R__', ivoryR)
        .replaceAll('__IVORY_G__', ivoryG)
        .replaceAll('__IVORY_B__', ivoryB)
        .replaceAll(
          '__QUIET_START__',
          config.quietStartHour.toString().padLeft(2, '0'),
        )
        .replaceAll(
          '__QUIET_END__',
          config.quietEndHour.toString().padLeft(2, '0'),
        )
        .replaceAll(
          '__DIGEST_HOUR__',
          config.digestHour.toString().padLeft(2, '0'),
        );
  }
}
