// Sukoon UI v23 part C — system bundle generator.
//
// Pure Dart string generation: no widgets, no platform channels.
// Imports the v23 source directly because the public exports in
// lib/sukoon_ui.dart are added by the parent integration step.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v23/sukoon_system_bundle_v23.dart';

void main() {
  const SukoonSystemBundleConfig defaults = SukoonSystemBundleConfig();

  group('v23 system bundle — default config', () {
    final Map<String, String> files = SukoonSystemBundleGenerator.generate(
      defaults,
    );

    test('produces the full ordered file set, listener excluded', () {
      expect(files.keys.toList(), <String>[
        'android/AndroidManifest.sukoon.xml',
        'ios/Info.plist.sukoon.xml',
        'android/app/src/main/kotlin/com/example/sukoon/'
            'SukoonMediaSessionService.kt',
        'ios/SukoonLiveActivity.swift',
        'sukoon/notification_channels.json',
        'sukoon/app_icon_seed_spec.json',
        'sukoon/ic_sukoon_seed.svg',
        'README_SUKOON_SYSTEM.md',
        'sukoon/system_bundle.json',
      ]);
      // The sensitive listener is opt-in: no stub, no declaration.
      expect(
        files.keys.any((String k) => k.contains('NotificationListener')),
        isFalse,
      );
      expect(
        files['android/AndroidManifest.sukoon.xml'],
        isNot(contains('BIND_NOTIFICATION_LISTENER_SERVICE')),
      );
    });

    test('manifest declares media session, FGS type, permissions', () {
      final String manifest = files['android/AndroidManifest.sukoon.xml']!;
      expect(manifest, contains('android.permission.POST_NOTIFICATIONS'));
      expect(
        manifest,
        contains('android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK'),
      );
      expect(
        manifest,
        contains('android:foregroundServiceType="mediaPlayback"'),
      );
      expect(manifest, contains('androidx.media3.session.MediaSessionService'));
      expect(manifest, contains('android:name=".SukoonMediaSessionService"'));
      expect(manifest, contains('android:label="سكون"'));
      expect(manifest, contains('@drawable/ic_sukoon_seed'));
      expect(manifest, contains('#C9A86A'));
    });

    test('plist declares background audio + Live Activities', () {
      final String plist = files['ios/Info.plist.sukoon.xml']!;
      expect(plist, contains('<key>UIBackgroundModes</key>'));
      expect(plist, contains('<string>audio</string>'));
      expect(plist, contains('<key>NSSupportsLiveActivities</key>'));
      expect(plist, contains('<true/>'));
      expect(plist, contains('com.example.sukoon.morning-summary'));
      // Push is off by default: no remote-notification mode.
      expect(plist, isNot(contains('remote-notification')));
    });

    test('Swift stub has attributes, island regions, controller', () {
      final String swift = files['ios/SukoonLiveActivity.swift']!;
      expect(
        swift,
        contains('struct SukoonLiveAttributes: ActivityAttributes'),
      );
      expect(
        swift,
        contains('ActivityConfiguration(for: SukoonLiveAttributes.self)'),
      );
      expect(swift, contains('DynamicIslandExpandedRegion(.leading)'));
      expect(swift, contains('compactLeading'));
      expect(swift, contains('minimal:'));
      expect(swift, contains('enum SukoonLiveActivityController'));
      expect(swift, contains('areActivitiesEnabled'));
      expect(swift, contains('appName: "سكون"'));
      // Seed color #C9A86A as 0...1 components.
      expect(swift, contains('red: 0.788'));
      expect(swift, isNot(contains('__')));
    });

    test('Kotlin stub has package, session service, all channels', () {
      final String kotlin = files.values.firstWhere(
        (String v) => v.contains('class SukoonMediaSessionService'),
      );
      expect(kotlin, startsWith('package com.example.sukoon'));
      expect(kotlin, contains(': MediaSessionService()'));
      expect(kotlin, contains('override fun onGetSession'));
      expect(kotlin, contains('object SukoonChannels'));
      for (final SukoonBundleChannel channel in SukoonBundleChannel.defaults) {
        expect(kotlin, contains('= "${channel.id}"'), reason: channel.id);
        expect(kotlin, contains(channel.nameAr), reason: channel.id);
        expect(
          kotlin,
          contains('NotificationManager.${channel.importance.androidName}'),
          reason: channel.id,
        );
      }
      expect(kotlin, isNot(contains('__CHANNEL')));
    });

    test('channel JSON parses and mirrors quiet/digest config', () {
      final Map<String, Object?> json =
          (jsonDecode(files['sukoon/notification_channels.json']!)!
                  as Map<Object?, Object?>)
              .cast<String, Object?>();
      expect(json['sukoonSystemBundleVersion'], '23.0.0');
      final Map<String, Object?> quiet =
          (json['quietHours']! as Map<Object?, Object?>)
              .cast<String, Object?>();
      expect(quiet['startHour'], 23);
      expect(quiet['endHour'], 7);
      expect(quiet['wrapsMidnight'], isTrue);
      expect(quiet['urgentBypasses'], isTrue);
      final List<Object?> channels = json['channels']! as List<Object?>;
      expect(channels.length, SukoonBundleChannel.defaults.length);
      final Map<String, Object?> promo = channels
          .map(
            (Object? c) =>
                (c! as Map<Object?, Object?>).cast<String, Object?>(),
          )
          .firstWhere((Map<String, Object?> c) => c['id'] == 'promo');
      expect(promo['digest'], isTrue);
      expect(promo['androidImportance'], 2);
      expect(promo['iosInterruptionLevel'], 'passive');
    });

    test('icon spec + SVG carry the calm seed rules', () {
      final Map<String, Object?> spec =
          (jsonDecode(files['sukoon/app_icon_seed_spec.json']!)!
                  as Map<Object?, Object?>)
              .cast<String, Object?>();
      final Map<String, Object?> mark = (spec['mark']! as Map<Object?, Object?>)
          .cast<String, Object?>();
      expect(mark['petalCornerRatio'], 0.32);
      expect((mark['colors']! as Map<Object?, Object?>)['seed'], '#C9A86A');
      expect((spec['doNot']! as List<Object?>).join(), contains('no glow'));
      final String svg = files['sukoon/ic_sukoon_seed.svg']!;
      expect(svg, contains('viewBox="0 0 108 108"'));
      expect(svg, contains('fill="#C9A86A"'));
      expect(svg, isNot(contains('__')));
    });

    test('README is bilingual and lists every file', () {
      final String readme = files['README_SUKOON_SYSTEM.md']!;
      expect(readme, contains('خطوات الإعداد'));
      expect(readme, contains('## Setup (Android)'));
      expect(readme, contains('## Setup (iOS)'));
      expect(readme, contains('بدون توهج'));
      expect(readme, contains('no glow'));
      for (final String name in files.keys) {
        expect(readme, contains(name), reason: name);
      }
    });

    test('bundle index parses, echoes config, lists files in order', () {
      final Map<String, Object?> index =
          (jsonDecode(files['sukoon/system_bundle.json']!)!
                  as Map<Object?, Object?>)
              .cast<String, Object?>();
      expect(index['deterministic'], isTrue);
      expect(index['files'], files.keys.toList());
      final Map<String, Object?> config =
          (index['config']! as Map<Object?, Object?>).cast<String, Object?>();
      expect(config['packageId'], 'com.example.sukoon');
      final Map<String, Object?> features =
          (config['features']! as Map<Object?, Object?>)
              .cast<String, Object?>();
      expect(features['notificationListener'], isFalse);
    });

    test('generation is deterministic and the map is unmodifiable', () {
      final Map<String, String> again = SukoonSystemBundleGenerator.generate(
        defaults,
      );
      expect(again, files);
      expect(() => files['x'] = 'y', throwsUnsupportedError);
      final SukoonSystemBundle bundle = SukoonSystemBundleGenerator.bundle(
        defaults,
      );
      expect(bundle.fileCount, files.length);
      expect(bundle.totalLines, greaterThan(500));
      expect(bundle.totalBytes, greaterThan(bundle.totalLines));
      expect(bundle['README_SUKOON_SYSTEM.md'], isNotNull);
    });
  });

  group('v23 system bundle — toggles', () {
    test('listener opt-in adds stub + manifest declaration', () {
      final Map<String, String> files = SukoonSystemBundleGenerator.generate(
        defaults.copyWith(notificationListener: true),
      );
      final String listener = files.values.firstWhere(
        (String v) => v.contains('class SukoonNotificationListenerService'),
      );
      expect(listener, contains('NotificationListenerService()'));
      expect(listener, contains('ON DEVICE'));
      expect(
        files['android/AndroidManifest.sukoon.xml'],
        contains('BIND_NOTIFICATION_LISTENER_SERVICE'),
      );
      expect(files['README_SUKOON_SYSTEM.md'], contains('الوصول للإشعارات'));
    });

    test('disabling features removes files and declarations', () {
      final Map<String, String> files = SukoonSystemBundleGenerator.generate(
        defaults.copyWith(
          mediaSession: false,
          foregroundService: false,
          backgroundAudio: false,
          notifications: false,
          smartNotifications: false,
          liveActivities: false,
          appIcon: false,
        ),
      );
      expect(files.keys.toList(), <String>[
        'android/AndroidManifest.sukoon.xml',
        'ios/Info.plist.sukoon.xml',
        'README_SUKOON_SYSTEM.md',
        'sukoon/system_bundle.json',
      ]);
      final String manifest = files['android/AndroidManifest.sukoon.xml']!;
      expect(manifest, isNot(contains('POST_NOTIFICATIONS')));
      expect(manifest, isNot(contains('FOREGROUND_SERVICE')));
      expect(manifest, isNot(contains('MediaSessionService')));
      final String plist = files['ios/Info.plist.sukoon.xml']!;
      expect(plist, isNot(contains('UIBackgroundModes')));
      expect(plist, isNot(contains('NSSupportsLiveActivities')));
      expect(plist, contains('CFBundleDisplayName'));
    });

    test('push toggle adds only the remote-notification mode', () {
      final String plist = SukoonSystemBundleGenerator.iosInfoPlist(
        defaults.copyWith(pushNotifications: true),
      );
      expect(plist, contains('<string>remote-notification</string>'));
      expect(plist, contains('<string>audio</string>'));
    });

    test('custom identity flows into paths, types and snippets', () {
      const SukoonSystemBundleConfig config = SukoonSystemBundleConfig(
        appName: 'ليالي',
        appNameEn: 'Layali Music',
        packageId: 'app.layali.player',
        iosBundleId: 'app.layali.ios',
        quietStartHour: 22,
        quietEndHour: 6,
        digestHour: 7,
        seedColorHex: '#D4AF37',
      );
      final Map<String, String> files = SukoonSystemBundleGenerator.generate(
        config,
      );
      expect(
        files.keys,
        contains(
          'android/app/src/main/kotlin/app/layali/player/'
          'SukoonMediaSessionService.kt',
        ),
      );
      expect(
        files['ios/SukoonLiveActivity.swift'],
        contains('struct LayaliMusicLiveAttributes'),
      );
      expect(
        files['ios/Info.plist.sukoon.xml'],
        contains('app.layali.ios.morning-summary'),
      );
      expect(
        files['android/AndroidManifest.sukoon.xml'],
        contains('android:label="ليالي"'),
      );
      expect(files['sukoon/ic_sukoon_seed.svg'], contains('#D4AF37'));
      expect(files['README_SUKOON_SYSTEM.md'], contains('22:00'));
    });
  });

  group('v23 system bundle — escaping + validation', () {
    test('XML and code string escaping', () {
      const SukoonSystemBundleConfig config = SukoonSystemBundleConfig(
        appName: 'A & B <"Sukoon"> \$x',
        appNameEn: 'A&B',
      );
      final Map<String, String> files = SukoonSystemBundleGenerator.generate(
        config,
      );
      expect(
        files['android/AndroidManifest.sukoon.xml'],
        contains('A &amp; B &lt;&quot;Sukoon&quot;&gt;'),
      );
      expect(files['ios/Info.plist.sukoon.xml'], contains('A &amp; B'));
      // Swift literal: quote and dollar escaped, no raw interpolation.
      expect(
        files['ios/SukoonLiveActivity.swift'],
        contains(r'appName: "A & B <\"Sukoon\"> \$x"'),
      );
      expect(files['sukoon/ic_sukoon_seed.svg'], contains('A&amp;B'));
    });

    test('invalid configs throw ArgumentError with the field name', () {
      expect(
        () => SukoonSystemBundleGenerator.generate(
          defaults.copyWith(packageId: 'Not A Package'),
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonSystemBundleGenerator.generate(
          defaults.copyWith(packageId: 'nodot'),
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonSystemBundleGenerator.generate(
          defaults.copyWith(appName: '  '),
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonSystemBundleGenerator.generate(
          defaults.copyWith(seedColorHex: 'gold'),
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonSystemBundleGenerator.generate(
          defaults.copyWith(quietStartHour: 24),
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonSystemBundleGenerator.generate(
          defaults.copyWith(
            channels: const <SukoonBundleChannel>[
              SukoonBundleChannel(id: 'a', nameAr: 'أ', nameEn: 'A'),
              SukoonBundleChannel(id: 'a', nameAr: 'ب', nameEn: 'B'),
            ],
          ),
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonSystemBundleGenerator.generate(
          defaults.copyWith(channels: const <SukoonBundleChannel>[]),
        ),
        throwsArgumentError,
      );
      // Empty channels are fine when notifications are off.
      expect(
        SukoonSystemBundleGenerator.generate(
          defaults.copyWith(
            notifications: false,
            channels: const <SukoonBundleChannel>[],
          ),
        ),
        isNotEmpty,
      );
    });

    test('config JSON round-trips', () {
      final SukoonSystemBundleConfig config = defaults.copyWith(
        appName: 'ليالي',
        packageId: 'app.layali.player',
        notificationListener: true,
        digestHour: 9,
      );
      final SukoonSystemBundleConfig restored =
          SukoonSystemBundleConfig.fromJson(
            (jsonDecode(jsonEncode(config.toJson()))! as Map<Object?, Object?>)
                .cast<String, Object?>(),
          );
      expect(restored.appName, 'ليالي');
      expect(restored.packageId, 'app.layali.player');
      expect(restored.notificationListener, isTrue);
      expect(restored.digestHour, 9);
      expect(restored.channels, config.channels);
      // And the restored config generates the identical bundle.
      expect(
        SukoonSystemBundleGenerator.generate(restored),
        SukoonSystemBundleGenerator.generate(config),
      );
    });

    test('typePrefix sanitizes odd app names', () {
      expect(defaults.typePrefix, 'Sukoon');
      expect(
        defaults.copyWith(appNameEn: 'my cool-app!').typePrefix,
        'MyCoolApp',
      );
      expect(defaults.copyWith(appNameEn: '123').typePrefix, 'SukoonApp');
      expect(defaults.copyWith(appNameEn: '!!!').typePrefix, 'SukoonApp');
    });
  });
}
