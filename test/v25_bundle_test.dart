// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v23/sukoon_system_bundle_v23.dart';
import 'package:sukoon_ui/src/sukoon/v24/sukoon_live_bundle_v24.dart';
import 'package:sukoon_ui/src/sukoon/v25/sukoon_bundle_studio_v25.dart';

int _le16(Uint8List b, int o) => b[o] | (b[o + 1] << 8);
int _le32(Uint8List b, int o) =>
    b[o] | (b[o + 1] << 8) | (b[o + 2] << 16) | (b[o + 3] << 24);

const String _bareManifest = '''
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <application android:label="تطبيقي" android:icon="@mipmap/ic_launcher">
        <activity android:name=".MainActivity" android:exported="true" />
    </application>
</manifest>
''';

const String _barePlist = '''
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0">
<dict>
\t<key>CFBundleName</key>
\t<string>MyApp</string>
\t<key>UIBackgroundModes</key>
\t<array>
\t\t<string>location</string>
\t</array>
</dict>
</plist>
''';

void main() {
  group('SukoonZipWriter', () {
    test('local headers, names, CRCs and stored data round-trip', () {
      final Uint8List a = Uint8List.fromList(utf8.encode('هدوء'));
      final Uint8List b = Uint8List.fromList(<int>[1, 2, 3, 4, 5]);
      final Uint8List zip = SukoonZipWriter.write(<SukoonZipEntry>[
        SukoonZipEntry(name: 'README.md', bytes: a),
        SukoonZipEntry(name: 'icons/seed.bin', bytes: b),
      ]);

      // Walk local file headers.
      final Map<String, Uint8List> extracted = <String, Uint8List>{};
      int offset = 0;
      while (_le32(zip, offset) == 0x04034B50) {
        expect(_le16(zip, offset + 8), 0, reason: 'method 0 = stored');
        final int crc = _le32(zip, offset + 14);
        final int size = _le32(zip, offset + 18);
        expect(_le32(zip, offset + 22), size);
        final int nameLen = _le16(zip, offset + 26);
        final int extraLen = _le16(zip, offset + 28);
        final String name = utf8.decode(
          zip.sublist(offset + 30, offset + 30 + nameLen),
        );
        final Uint8List data = zip.sublist(
          offset + 30 + nameLen + extraLen,
          offset + 30 + nameLen + extraLen + size,
        );
        expect(SukoonPngIconGenerator.crc32(data), crc,
            reason: 'CRC32 of $name');
        extracted[name] = Uint8List.fromList(data);
        offset += 30 + nameLen + extraLen + size;
      }
      expect(extracted.keys, <String>['README.md', 'icons/seed.bin']);
      expect(extracted['README.md'], a);
      expect(extracted['icons/seed.bin'], b);

      // Central directory + end record.
      final int centralStart = offset;
      int centralCount = 0;
      while (_le32(zip, offset) == 0x02014B50) {
        centralCount++;
        offset += 46 + _le16(zip, offset + 28) + _le16(zip, offset + 30) +
            _le16(zip, offset + 32);
      }
      expect(centralCount, 2);
      expect(_le32(zip, offset), 0x06054B50, reason: 'EOCD signature');
      expect(_le16(zip, offset + 10), 2, reason: 'total entries');
      expect(_le32(zip, offset + 16), centralStart);
      expect(offset + 22, zip.length);
    });

    test('deterministic and rejects unsafe/duplicate names', () {
      List<SukoonZipEntry> entries() => <SukoonZipEntry>[
            SukoonZipEntry(
              name: 'a.txt',
              bytes: Uint8List.fromList(<int>[7]),
            ),
          ];
      expect(SukoonZipWriter.write(entries()),
          SukoonZipWriter.write(entries()));
      for (final String bad in <String>[
        '/abs.txt',
        '../escape.txt',
        'a/../b.txt',
        'a\\b.txt',
        '',
        'a//b.txt',
      ]) {
        expect(
          () => SukoonZipWriter.write(<SukoonZipEntry>[
            SukoonZipEntry(name: bad, bytes: Uint8List(0)),
          ]),
          throwsArgumentError,
          reason: bad,
        );
      }
      expect(
        () => SukoonZipWriter.write(<SukoonZipEntry>[
          SukoonZipEntry(name: 'a.txt', bytes: Uint8List(0)),
          SukoonZipEntry(name: 'a.txt', bytes: Uint8List(0)),
        ]),
        throwsArgumentError,
      );
    });

    test('checksum is FNV-1a/CRC32 hex, labelled non-cryptographic', () {
      expect(SukoonChecksum.fingerprint(const <int>[]), '811c9dc5:00000000');
      expect(SukoonChecksum.labelAr, contains('مش تشفير'));
    });
  });

  group('SukoonManifestPatcher — Android', () {
    test('inserts missing, preserves existing, never duplicates', () {
      final SukoonPatchResult result =
          SukoonManifestPatcher.patchAndroidManifest(_bareManifest);
      expect(result.changed, isTrue);
      expect(result.addedEntries, contains('POST_NOTIFICATIONS'));
      expect(result.addedEntries, contains('FOREGROUND_SERVICE'));
      expect(result.addedEntries, contains('meta:sukoon.notification.icon'));
      expect(result.addedEntries, contains('service:SukoonMediaSessionService'));
      // Existing user content survives verbatim.
      expect(result.patchedText, contains('android.permission.INTERNET'));
      expect(result.patchedText, contains('android:label="تطبيقي"'));
      expect(result.patchedText, contains('.MainActivity'));
      // Permissions land before <application>, services inside it.
      expect(
        result.patchedText.indexOf('POST_NOTIFICATIONS'),
        lessThan(result.patchedText.indexOf('<application')),
      );
      expect(
        result.patchedText.indexOf('SukoonMediaSessionService'),
        greaterThan(result.patchedText.indexOf('<application')),
      );
      expect(result.diffSummaryAr, contains('أضفنا'));
      // v24 checker agrees the patched manifest is clean of errors.
      final SukoonManifestCheckReport check =
          SukoonManifestMergeChecker.checkAndroidManifest(result.patchedText);
      expect(check.errors, isEmpty, reason: check.summaryAr);
    });

    test('idempotent: patching patched output changes nothing', () {
      final SukoonPatchResult once =
          SukoonManifestPatcher.patchAndroidManifest(_bareManifest);
      final SukoonPatchResult twice =
          SukoonManifestPatcher.patchAndroidManifest(once.patchedText);
      expect(twice.patchedText, once.patchedText);
      expect(twice.changed, isFalse);
      expect(twice.addedEntries, isEmpty);
      expect(twice.diffSummaryAr, contains('مفيش تغيير'));
      // Exactly one declaration of each inserted entry.
      for (final String needle in <String>[
        'android.permission.POST_NOTIFICATIONS',
        'sukoon.notification.icon',
        '.SukoonMediaSessionService',
      ]) {
        expect(needle.allMatches(twice.patchedText).length, 1,
            reason: needle);
      }
    });

    test('comment-only mentions do not count as present', () {
      const String commented = '''
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- <uses-permission android:name="android.permission.POST_NOTIFICATIONS" /> -->
    <application android:label="x" android:icon="@mipmap/ic_launcher">
    </application>
</manifest>
''';
      final SukoonPatchResult result =
          SukoonManifestPatcher.patchAndroidManifest(commented);
      expect(result.addedEntries, contains('POST_NOTIFICATIONS'));
      final SukoonPatchResult again =
          SukoonManifestPatcher.patchAndroidManifest(result.patchedText);
      expect(again.patchedText, result.patchedText);
    });

    test('refuses a non-manifest instead of guessing', () {
      expect(
        () => SukoonManifestPatcher.patchAndroidManifest('<html/>'),
        throwsFormatException,
      );
    });
  });

  group('SukoonManifestPatcher — iOS', () {
    test('merges background modes into the existing array', () {
      final SukoonPatchResult result =
          SukoonManifestPatcher.patchInfoPlist(_barePlist);
      expect(result.changed, isTrue);
      expect(result.addedEntries, contains('CFBundleDisplayName'));
      expect(result.addedEntries, contains('UIBackgroundModes:audio'));
      expect(result.addedEntries, contains('UIBackgroundModes:fetch'));
      expect(result.addedEntries, contains('NSSupportsLiveActivities'));
      // The user's own mode and name survive; the key is not duplicated.
      expect(result.patchedText, contains('<string>location</string>'));
      expect(result.patchedText, contains('<string>MyApp</string>'));
      expect('<key>UIBackgroundModes</key>'.allMatches(result.patchedText).length, 1);
      final SukoonManifestCheckReport check =
          SukoonManifestMergeChecker.checkInfoPlist(result.patchedText);
      expect(check.errors, isEmpty, reason: check.summaryAr);
    });

    test('idempotent, and false Live Activities is corrected once', () {
      const String plist = '''
<plist version="1.0">
<dict>
\t<key>CFBundleDisplayName</key>
\t<string>سكون</string>
\t<key>NSSupportsLiveActivities</key>
\t<false/>
</dict>
</plist>
''';
      final SukoonPatchResult once =
          SukoonManifestPatcher.patchInfoPlist(plist);
      expect(once.modifiedEntries, <String>['NSSupportsLiveActivities']);
      expect(once.patchedText, contains('<true/>'));
      final SukoonPatchResult twice =
          SukoonManifestPatcher.patchInfoPlist(once.patchedText);
      expect(twice.patchedText, once.patchedText);
      expect(twice.changed, isFalse);

      final SukoonPatchResult bare =
          SukoonManifestPatcher.patchInfoPlist(_barePlist);
      final SukoonPatchResult bareTwice =
          SukoonManifestPatcher.patchInfoPlist(bare.patchedText);
      expect(bareTwice.patchedText, bare.patchedText);
      expect(bareTwice.addedEntries, isEmpty);
    });

    test('refuses a plist with no root dict', () {
      expect(
        () => SukoonManifestPatcher.patchInfoPlist('<plist></plist>'),
        throwsFormatException,
      );
    });
  });

  group('SukoonProjectPackageBuilder', () {
    test('deterministic package: same config, same zip bytes', () {
      final SukoonProjectPackage a =
          const SukoonProjectPackageBuilder().build();
      final SukoonProjectPackage b =
          const SukoonProjectPackageBuilder().build();
      expect(a.fileNames, b.fileNames);
      expect(a.fileNames, List<String>.of(a.fileNames)..sort(),
          reason: 'file list is sorted');
      expect(a.zipBytes, b.zipBytes);
      expect(a.checksumHex, b.checksumHex);
      expect(a.totalBytes, b.totalBytes);
      expect(a.summaryAr, contains('مش تشفير'));
    });

    test('contains icons, patches, pubspec, README and config', () {
      final SukoonProjectPackage pkg =
          const SukoonProjectPackageBuilder().build();
      for (final String path in <String>[
        'README.md',
        'pubspec.sukoon.yaml',
        'sukoon_config.json',
        'PACKAGE_MANIFEST.json',
        'android/AndroidManifest.sukoon-patch.xml',
        'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png',
        'android/app/src/main/res/drawable/ic_sukoon_seed.png',
        'ios/Info.plist.sukoon-patch.xml',
        'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-512.png',
        'ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json',
      ]) {
        expect(pkg.files.containsKey(path), isTrue, reason: path);
      }
      // Icons are real PNGs of the promised size.
      final Uint8List icon =
          pkg.files['android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png']!;
      expect(SukoonPngIconGenerator.verify(icon, expectedSize: 192), isTrue);
      // Arabic README + honest pubspec note.
      expect(pkg.textFile('README.md'), contains('خطوات التركيب'));
      expect(pkg.textFile('pubspec.sukoon.yaml'), contains('pub.dev'));
      // Config JSON round-trips the identity.
      final Map<String, dynamic> config =
          jsonDecode(pkg.textFile('sukoon_config.json')!)
              as Map<String, dynamic>;
      expect(config['sukoonVersion'], '25.0.0');
      expect(config['packageId'], 'com.example.sukoon');
      // Package manifest lists every other file with matching sizes.
      final Map<String, dynamic> manifest =
          jsonDecode(pkg.textFile('PACKAGE_MANIFEST.json')!)
              as Map<String, dynamic>;
      final List<dynamic> listed = manifest['files'] as List<dynamic>;
      expect(listed.length, pkg.fileList.length - 1);
      for (final dynamic entry in listed) {
        final Map<String, dynamic> e = entry as Map<String, dynamic>;
        expect(pkg.files[e['path']]!.length, e['bytes']);
      }
      // Zip starts with a local header and ends with EOCD.
      expect(_le32(pkg.zipBytes, 0), 0x04034B50);
      expect(_le32(pkg.zipBytes, pkg.zipBytes.length - 22), 0x06054B50);
      expect(_le16(pkg.zipBytes, pkg.zipBytes.length - 12),
          pkg.fileList.length);
    });

    test('custom config flows into names and patches', () {
      final SukoonProjectPackage pkg = const SukoonProjectPackageBuilder(
        config: SukoonSystemBundleConfig(
          appName: 'هدوء',
          appNameEn: 'Hudu',
          packageId: 'com.acme.hudu',
          notificationListener: true,
        ),
      ).build();
      expect(pkg.zipFileName, 'sukoon-hudu-v25.zip');
      expect(
        pkg.textFile('android/AndroidManifest.sukoon-patch.xml'),
        contains('SukoonNotificationListenerService'),
      );
      expect(pkg.textFile('README.md'), contains('هدوء'));
    });
  });

  testWidgets('SukoonBundleStudioCard shows tree and toggles patch preview',
      (WidgetTester tester) async {
    final SukoonProjectPackage pkg =
        const SukoonProjectPackageBuilder().build();
    final SukoonPatchResult patch =
        SukoonManifestPatcher.patchAndroidManifest(_bareManifest);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SukoonBundleStudioCard(package: pkg, patchResult: patch),
          ),
        ),
      ),
    );
    expect(find.textContaining('استوديو الحزمة'), findsOneWidget);
    expect(find.textContaining('مش تشفير'), findsOneWidget);
    expect(find.text('README.md'), findsOneWidget);
    expect(find.textContaining('POST_NOTIFICATIONS'), findsNothing);
    await tester.tap(find.text('معاينة تصحيح المانيفست'));
    await tester.pump();
    expect(find.textContaining('أضفنا'), findsOneWidget);
    expect(find.textContaining('POST_NOTIFICATIONS'), findsWidgets);
    await tester.tap(find.text('إخفاء المعاينة'));
    await tester.pump();
    expect(find.textContaining('POST_NOTIFICATIONS'), findsNothing);
  });
}
