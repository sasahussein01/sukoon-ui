// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v25 — bundle studio: a downloadable project package and
/// an idempotent manifest patcher.
///
///  * **Project package** — [SukoonProjectPackageBuilder] assembles a
///    ready-to-unzip starter package entirely in memory: real PNG app
///    icons (v24 [SukoonPngIconGenerator]), AndroidManifest / Info.plist
///    patch snippets, a pubspec snippet, an Arabic setup README and a
///    `sukoon_config.json`. [SukoonProjectPackage] exposes the file map,
///    a deterministic file list with sizes, and real ZIP bytes written
///    by [SukoonZipWriter] (stored entries, CRC32, fixed timestamps —
///    same input, same bytes, every run).
///  * **Manifest patcher** — [SukoonManifestPatcher] takes an existing
///    `AndroidManifest.xml` / `Info.plist` as text and inserts only the
///    Sukoon entries that are missing. It never duplicates an entry,
///    never rewrites what is already there, and is idempotent:
///    patching its own output returns that output unchanged. Every
///    result carries an Arabic diff summary.
///  * **Glass card** — [SukoonBundleStudioCard] shows the package tree,
///    total size and a patch-preview toggle.
///
/// Honesty: ZIP entries are *stored* (method 0, no compression) and PNG
/// icons use stored zlib blocks, so the package is larger than a
/// compressed one — valid everywhere, optimize before shipping if size
/// matters. The package checksum is FNV-1a/CRC32 hex for spotting
/// accidental changes; it is **not** cryptographic and proves nothing
/// about authenticity. The patcher is regex/text based (no XML parser):
/// it understands the shapes real manifests and the Sukoon bundle use,
/// and refuses (throws) rather than guessing when the document has no
/// `<application>` / root `<dict>` to patch into. Calm frosted glass,
/// petal corners, one gold seed, Arabic RTL first, **no glow**.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';

import '../v23/sukoon_system_bundle_v23.dart';
import '../v24/sukoon_live_bundle_v24.dart';

/// Version stamp for v25 bundle-studio artifacts.
const String sukoonBundleStudioVersion = '25.0.0';

// Shared chrome (file-local, mirrors the v20–v24 palette) --------------------

const Color _gold = Color(0xFFC9A86A);
const Color _deep = Color(0xFF3E5C48);
const Color _sage = Color(0xFF9DB8A4);
const Color _island = Color(0xFF0B0F0C);
const Color _ivory = Color(0xFFF4F1E6);
const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

TextStyle _style(double size, FontWeight w, Color c, {double height = 1.35}) =>
    TextStyle(
      fontFamilyFallback: _fontFallback,
      fontSize: size,
      fontWeight: w,
      color: c,
      height: height,
    );

BorderRadius _petal(double r) => BorderRadius.only(
      topRight: Radius.circular(r),
      topLeft: Radius.circular(r),
      bottomLeft: Radius.circular(r),
      bottomRight: Radius.circular(r * 0.32),
    );

/// Human size in Arabic units: «٩٫٤ كيلوبايت» style digits stay Latin
/// for copy-paste friendliness, the unit word is Arabic.
String sukoonFormatBytesAr(int bytes) {
  if (bytes < 1024) return '$bytes بايت';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} كيلوبايت';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} ميجابايت';
}

// 1. Checksums (honestly non-cryptographic) -----------------------------------

/// FNV-1a 32-bit + CRC32 checksums, hex encoded.
///
/// These detect accidental corruption / "did the file change?" only.
/// They are **not** cryptographic hashes: anyone can forge a collision,
/// so never use them for signatures, passwords or trust decisions.
abstract final class SukoonChecksum {
  /// FNV-1a 32-bit of [bytes] as 8 lowercase hex chars.
  static String fnv1a32Hex(List<int> bytes) {
    int hash = 0x811C9DC5;
    for (final int byte in bytes) {
      hash ^= byte & 0xFF;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  /// CRC32 (IEEE, same table as the v24 PNG encoder) as 8 hex chars.
  static String crc32Hex(List<int> bytes) =>
      SukoonPngIconGenerator.crc32(bytes).toRadixString(16).padLeft(8, '0');

  /// Combined `fnv1a32:crc32` fingerprint, e.g. `811c9dc5:00000000`
  /// for empty input. Labelled non-cryptographic wherever shown.
  static String fingerprint(List<int> bytes) =>
      '${fnv1a32Hex(bytes)}:${crc32Hex(bytes)}';

  /// Arabic label that must travel with the fingerprint in UI/docs.
  static const String labelAr =
      'بصمة FNV-1a/CRC32 للتحقق من التغيّر فقط — مش تشفير ومش توقيع';
}

// 2. Pure-Dart ZIP writer (stored entries) ------------------------------------

/// One file inside a ZIP archive.
@immutable
class SukoonZipEntry {
  const SukoonZipEntry({required this.name, required this.bytes});

  /// Archive path, forward slashes, relative (e.g. `icons/icon-192.png`).
  final String name;
  final Uint8List bytes;

  int get size => bytes.length;
  int get crc32 => SukoonPngIconGenerator.crc32(bytes);
}

/// Minimal, deterministic ZIP writer: stored (uncompressed) entries,
/// CRC32 per entry, UTF-8 filename flag, and a fixed DOS timestamp
/// (1980-01-01 00:00, the earliest ZIP can express) so identical input
/// produces byte-identical archives. No `dart:io`, no packages — the
/// bytes can be saved/shared by whatever platform code the app has.
///
/// Stored entries are valid in every unzipper; the trade-off is size
/// (no deflate). Entry names must be relative, use `/`, and contain
/// no `..` segment — anything else throws [ArgumentError] instead of
/// writing an archive that could escape its extraction folder.
abstract final class SukoonZipWriter {
  static const int _dosTime = 0;
  static const int _dosDate = 0x21; // 1980-01-01
  static const int _utf8Flag = 0x0800;
  static const int _versionNeeded = 20;
  static const int _versionMadeBy = 20;

  static void _validateName(String name) {
    if (name.isEmpty ||
        name.startsWith('/') ||
        name.contains('\\') ||
        name.split('/').contains('..') ||
        name.split('/').contains('')) {
      throw ArgumentError.value(
        name,
        'name',
        'zip entry names must be relative, non-empty, use "/" and '
            'contain no ".." or empty segment',
      );
    }
  }

  /// Write [entries] (in the given order) as one ZIP archive.
  /// Duplicate names throw — a package must never shadow its own file.
  static Uint8List write(List<SukoonZipEntry> entries) {
    final Set<String> seen = <String>{};
    for (final SukoonZipEntry e in entries) {
      _validateName(e.name);
      if (!seen.add(e.name)) {
        throw ArgumentError.value(e.name, 'entries', 'duplicate zip entry');
      }
    }
    final BytesBuilder out = BytesBuilder(copy: false);
    final List<({SukoonZipEntry entry, List<int> nameBytes, int offset})>
        central = <({SukoonZipEntry entry, List<int> nameBytes, int offset})>[];
    int offset = 0;
    void add(List<int> bytes) {
      out.add(bytes);
      offset += bytes.length;
    }

    for (final SukoonZipEntry e in entries) {
      final List<int> nameBytes = utf8.encode(e.name);
      central.add((entry: e, nameBytes: nameBytes, offset: offset));
      add(<int>[
        ..._le32(0x04034B50), // local file header signature PK\x03\x04
        ..._le16(_versionNeeded),
        ..._le16(_utf8Flag),
        ..._le16(0), // method 0 = stored
        ..._le16(_dosTime),
        ..._le16(_dosDate),
        ..._le32(e.crc32),
        ..._le32(e.size), // compressed size == stored size
        ..._le32(e.size), // uncompressed size
        ..._le16(nameBytes.length),
        ..._le16(0), // extra field length
        ...nameBytes,
      ]);
      add(e.bytes);
    }
    final int centralStart = offset;
    for (final ({SukoonZipEntry entry, List<int> nameBytes, int offset}) c
        in central) {
      add(<int>[
        ..._le32(0x02014B50), // central directory signature PK\x01\x02
        ..._le16(_versionMadeBy),
        ..._le16(_versionNeeded),
        ..._le16(_utf8Flag),
        ..._le16(0),
        ..._le16(_dosTime),
        ..._le16(_dosDate),
        ..._le32(c.entry.crc32),
        ..._le32(c.entry.size),
        ..._le32(c.entry.size),
        ..._le16(c.nameBytes.length),
        ..._le16(0), // extra
        ..._le16(0), // comment
        ..._le16(0), // disk number start
        ..._le16(0), // internal attributes
        ..._le32(0), // external attributes
        ..._le32(c.offset),
        ...c.nameBytes,
      ]);
    }
    final int centralSize = offset - centralStart;
    add(<int>[
      ..._le32(0x06054B50), // end of central directory PK\x05\x06
      ..._le16(0), // this disk
      ..._le16(0), // central directory disk
      ..._le16(entries.length),
      ..._le16(entries.length),
      ..._le32(centralSize),
      ..._le32(centralStart),
      ..._le16(0), // comment length
    ]);
    return out.toBytes();
  }

  static List<int> _le16(int v) => <int>[v & 0xFF, (v >> 8) & 0xFF];
  static List<int> _le32(int v) => <int>[
        v & 0xFF,
        (v >> 8) & 0xFF,
        (v >> 16) & 0xFF,
        (v >> 24) & 0xFF,
      ];
}

// 3. Idempotent manifest patcher ----------------------------------------------

/// Outcome of one [SukoonManifestPatcher] run.
@immutable
class SukoonPatchResult {
  const SukoonPatchResult({
    required this.patchedText,
    required this.addedEntries,
    required this.modifiedEntries,
    required this.alreadyPresentEntries,
    required this.platformAr,
  });

  /// The full patched document. When nothing was missing this is the
  /// input text, byte for byte.
  final String patchedText;

  /// Entry ids inserted by this run (e.g. `POST_NOTIFICATIONS`,
  /// `meta:sukoon.notification.icon`, `NSSupportsLiveActivities`).
  final List<String> addedEntries;

  /// Entries whose existing value had to be corrected in place
  /// (currently only `NSSupportsLiveActivities: false → true`).
  final List<String> modifiedEntries;

  /// Required entries that were already there and left untouched.
  final List<String> alreadyPresentEntries;

  /// «AndroidManifest.xml» or «Info.plist».
  final String platformAr;

  bool get changed => addedEntries.isNotEmpty || modifiedEntries.isNotEmpty;

  /// Arabic diff summary, one line per change (or «مفيش تغيير»).
  String get diffSummaryAr {
    if (!changed) {
      return '$platformAr: مفيش تغيير — كل إدخالات سكون موجودة أصلًا '
          '(${alreadyPresentEntries.length} إدخال)، ومفيش حاجة اتكررت.';
    }
    final StringBuffer b = StringBuffer('$platformAr: ');
    if (addedEntries.isNotEmpty) {
      b.write('أضفنا ${addedEntries.length} إدخال ناقص '
          '(${addedEntries.join('، ')})');
    }
    if (modifiedEntries.isNotEmpty) {
      if (addedEntries.isNotEmpty) b.write('، و');
      b.write('صحّحنا ${modifiedEntries.join('، ')}');
    }
    b.write('، وسيبنا ${alreadyPresentEntries.length} إدخال موجود زي ما هو '
        'من غير تكرار.');
    return b.toString();
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'platformAr': platformAr,
        'changed': changed,
        'addedEntries': addedEntries,
        'modifiedEntries': modifiedEntries,
        'alreadyPresentEntries': alreadyPresentEntries,
        'diffSummaryAr': diffSummaryAr,
      };
}

/// Inserts the Sukoon entries a [SukoonSystemBundleConfig] needs into
/// an existing manifest, and nothing else.
///
/// Guarantees, all covered by tests:
///  * **Idempotent** — `patch(patch(x)) == patch(x)`, and the second
///    run reports no additions.
///  * **No duplicates** — an entry that already exists (any attribute
///    order, self-closing or paired tag, fully-qualified service name)
///    is never inserted again. Pre-existing duplicates in the input
///    are left as-is for the v24 checker to flag; the patcher does
///    not silently delete user declarations.
///  * **Preserving** — existing text is never reformatted or moved;
///    insertions are whole new lines at one anchor point. Entries
///    mentioned only inside XML comments do **not** count as present
///    (comments are stripped for detection, kept in the output).
///  * **Refusing** — a document with no `<application>`/`<manifest>`
///    (Android) or no root `</dict>` (iOS) throws [FormatException]
///    instead of producing a silently broken file.
abstract final class SukoonManifestPatcher {
  static String _stripComments(String xml) =>
      xml.replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');

  static String _esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');

  // -- Android ---------------------------------------------------------------

  /// Permissions the config requires, in insertion order.
  static List<String> androidPermissions(SukoonSystemBundleConfig config) =>
      <String>[
        if (config.notifications) 'android.permission.POST_NOTIFICATIONS',
        if (config.foregroundService) 'android.permission.FOREGROUND_SERVICE',
        if (config.foregroundService && config.mediaSession)
          'android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK',
        if (config.backgroundAudio) 'android.permission.WAKE_LOCK',
        if (config.smartNotifications)
          'android.permission.RECEIVE_BOOT_COMPLETED',
      ];

  /// Paste-ready snippet of every Android entry (permissions first,
  /// then the inside-`<application>` block), for docs/manual merges.
  /// The patcher itself inserts each piece at its proper anchor.
  static String androidManifestPatchSnippet(
    SukoonSystemBundleConfig config,
  ) {
    final StringBuffer b = StringBuffer()
      ..writeln('<!-- Sukoon UI v$sukoonBundleStudioVersion — '
          'AndroidManifest patch: permissions go before <application>, '
          'the rest inside it. Prefer SukoonManifestPatcher: it inserts '
          'only what is missing and never duplicates. -->');
    for (final String p in androidPermissions(config)) {
      b.writeln('    <uses-permission android:name="$p" />');
    }
    b.write(_androidApplicationBlock(config));
    return b.toString();
  }

  static String _androidApplicationBlock(SukoonSystemBundleConfig config) {
    final StringBuffer b = StringBuffer();
    if (config.notifications) {
      b
        ..writeln('        <meta-data '
            'android:name="sukoon.notification.icon"')
        ..writeln('            android:resource="@drawable/ic_sukoon_seed" />')
        ..writeln('        <meta-data '
            'android:name="sukoon.notification.color"')
        ..writeln('            android:value="${_esc(config.seedColorHex)}" />');
    }
    if (config.mediaSession || config.foregroundService) {
      b
        ..writeln('        <service')
        ..writeln('            android:name=".SukoonMediaSessionService"')
        ..writeln('            android:exported="true"');
      if (config.foregroundService && config.mediaSession) {
        b.writeln(
            '            android:foregroundServiceType="mediaPlayback"');
      }
      b
        ..writeln('            android:label="${_esc(config.appName)}">')
        ..writeln('            <intent-filter>')
        ..writeln('                <action android:name='
            '"androidx.media3.session.MediaSessionService" />')
        ..writeln('                <action android:name='
            '"android.media.session.MediaSessionService" />')
        ..writeln('            </intent-filter>')
        ..writeln('        </service>');
    }
    if (config.notificationListener) {
      b
        ..writeln('        <service')
        ..writeln(
            '            android:name=".SukoonNotificationListenerService"')
        ..writeln('            android:exported="true"')
        ..writeln('            android:permission='
            '"android.permission.BIND_NOTIFICATION_LISTENER_SERVICE">')
        ..writeln('            <intent-filter>')
        ..writeln('                <action android:name='
            '"android.service.notification.NotificationListenerService" />')
        ..writeln('            </intent-filter>')
        ..writeln('        </service>');
    }
    return b.toString();
  }

  static SukoonPatchResult patchAndroidManifest(
    String xml, {
    SukoonSystemBundleConfig config = const SukoonSystemBundleConfig(),
  }) {
    config.validate();
    final String detection = _stripComments(xml);
    if (!detection.contains('<manifest')) {
      throw const FormatException(
        'مش لاقي عنصر <manifest> — ده مش AndroidManifest كامل، '
        'فمش هنخمّن مكان الإدخال.',
      );
    }
    final List<String> added = <String>[];
    final List<String> present = <String>[];

    // Permissions: present when a uses-permission declares the name.
    final Set<String> declaredPermissions = <String>{
      for (final RegExpMatch m in RegExp(
        r'''<uses-permission(?:-sdk-\d+)?\b[^>]*?android:name\s*=\s*"([^"]+)"''',
      ).allMatches(detection))
        m.group(1)!,
      for (final RegExpMatch m in RegExp(
        r"""<uses-permission(?:-sdk-\d+)?\b[^>]*?android:name\s*=\s*'([^']+)'""",
      ).allMatches(detection))
        m.group(1)!,
    };
    final List<String> missingPermissions = <String>[];
    for (final String p in androidPermissions(config)) {
      final String id = p.split('.').last;
      if (declaredPermissions.contains(p)) {
        present.add(id);
      } else {
        missingPermissions.add(p);
        added.add(id);
      }
    }

    // Inside-<application> entries.
    bool hasMeta(String name) => RegExp(
          '<meta-data\\b[^>]*?android:name\\s*=\\s*["\']'
          '${RegExp.escape(name)}["\']',
        ).hasMatch(detection);
    bool hasService(String simpleName) => RegExp(
          '<service\\b[^>]*?android:name\\s*=\\s*["\']'
          '(?:[\\w.]*\\.)?${RegExp.escape(simpleName)}["\']',
        ).hasMatch(detection);

    final StringBuffer appBlock = StringBuffer();
    if (config.notifications) {
      for (final String name in <String>[
        'sukoon.notification.icon',
        'sukoon.notification.color',
      ]) {
        if (hasMeta(name)) {
          present.add('meta:$name');
        } else {
          added.add('meta:$name');
          appBlock
            ..writeln('        <meta-data android:name="$name"')
            ..writeln(name.endsWith('icon')
                ? '            android:resource="@drawable/ic_sukoon_seed" />'
                : '            android:value="${_esc(config.seedColorHex)}" />');
        }
      }
    }
    if (config.mediaSession || config.foregroundService) {
      if (hasService('SukoonMediaSessionService')) {
        present.add('service:SukoonMediaSessionService');
      } else {
        added.add('service:SukoonMediaSessionService');
        appBlock.write(_serviceBlock(
          config,
          name: '.SukoonMediaSessionService',
          foregroundType:
              config.foregroundService && config.mediaSession,
          actions: const <String>[
            'androidx.media3.session.MediaSessionService',
            'android.media.session.MediaSessionService',
          ],
        ));
      }
    }
    if (config.notificationListener) {
      if (hasService('SukoonNotificationListenerService')) {
        present.add('service:SukoonNotificationListenerService');
      } else {
        added.add('service:SukoonNotificationListenerService');
        appBlock.write(_serviceBlock(
          config,
          name: '.SukoonNotificationListenerService',
          permission:
              'android.permission.BIND_NOTIFICATION_LISTENER_SERVICE',
          actions: const <String>[
            'android.service.notification.NotificationListenerService',
          ],
        ));
      }
    }

    if (added.isEmpty) {
      return SukoonPatchResult(
        patchedText: xml,
        addedEntries: const <String>[],
        modifiedEntries: const <String>[],
        alreadyPresentEntries: List<String>.unmodifiable(present),
        platformAr: 'AndroidManifest.xml',
      );
    }

    String patched = xml;
    // Insert application children first (later anchor), then
    // permissions, so offsets never invalidate each other.
    if (appBlock.isNotEmpty) {
      final int close = patched.lastIndexOf('</application>');
      if (close < 0) {
        throw const FormatException(
          'مش لاقي </application> — مش هنضيف خدمات وmeta-data '
          'في مكان غلط.',
        );
      }
      final String insertion =
          '        <!-- Sukoon UI v$sukoonBundleStudioVersion -->\n'
          '$appBlock';
      patched = patched.replaceRange(close, close, insertion);
    }
    if (missingPermissions.isNotEmpty) {
      final StringBuffer permBlock = StringBuffer()
        ..writeln('    <!-- Sukoon UI v$sukoonBundleStudioVersion '
            'permissions -->');
      for (final String p in missingPermissions) {
        permBlock.writeln('    <uses-permission android:name="$p" />');
      }
      final int appAt = patched.indexOf('<application');
      final int anchor = appAt >= 0
          ? appAt
          : patched.lastIndexOf('</manifest>');
      if (anchor < 0) {
        throw const FormatException(
          'مش لاقي <application> ولا </manifest> كمرساة للتصاريح.',
        );
      }
      patched = patched.replaceRange(anchor, anchor, permBlock.toString());
    }
    return SukoonPatchResult(
      patchedText: patched,
      addedEntries: List<String>.unmodifiable(added),
      modifiedEntries: const <String>[],
      alreadyPresentEntries: List<String>.unmodifiable(present),
      platformAr: 'AndroidManifest.xml',
    );
  }

  static String _serviceBlock(
    SukoonSystemBundleConfig config, {
    required String name,
    required List<String> actions,
    bool foregroundType = false,
    String? permission,
  }) {
    final StringBuffer b = StringBuffer()
      ..writeln('        <service')
      ..writeln('            android:name="$name"')
      ..writeln('            android:exported="true"');
    if (foregroundType) {
      b.writeln('            android:foregroundServiceType="mediaPlayback"');
    }
    if (permission != null) {
      b.writeln('            android:permission="$permission"');
    }
    b
      ..writeln('            android:label="${_esc(config.appName)}">')
      ..writeln('            <intent-filter>');
    for (final String a in actions) {
      b.writeln('                <action android:name="$a" />');
    }
    b
      ..writeln('            </intent-filter>')
      ..writeln('        </service>');
    return b.toString();
  }

  // -- iOS -------------------------------------------------------------------

  /// Background modes the config requires, in insertion order.
  static List<String> iosBackgroundModes(SukoonSystemBundleConfig config) =>
      <String>[
        if (config.backgroundAudio) 'audio',
        if (config.pushNotifications) 'remote-notification',
        if (config.smartNotifications) 'fetch',
      ];

  /// Paste-ready Info.plist snippet (for docs/manual merges).
  static String infoPlistPatchSnippet(SukoonSystemBundleConfig config) {
    final StringBuffer b = StringBuffer()
      ..writeln('<!-- Sukoon UI v$sukoonBundleStudioVersion — Info.plist '
          'patch: paste inside the root <dict>. Prefer '
          'SukoonManifestPatcher: it merges arrays and never '
          'duplicates keys. -->')
      ..writeln('\t<key>CFBundleDisplayName</key>')
      ..writeln('\t<string>${_esc(config.appName)}</string>');
    final List<String> modes = iosBackgroundModes(config);
    if (modes.isNotEmpty) {
      b.writeln('\t<key>UIBackgroundModes</key>');
      b.writeln('\t<array>');
      for (final String mode in modes) {
        b.writeln('\t\t<string>$mode</string>');
      }
      b.writeln('\t</array>');
    }
    if (config.liveActivities) {
      b
        ..writeln('\t<key>NSSupportsLiveActivities</key>')
        ..writeln('\t<true/>')
        ..writeln('\t<key>NSSupportsLiveActivitiesFrequentUpdates</key>')
        ..writeln('\t<false/>');
    }
    if (config.smartNotifications) {
      b
        ..writeln('\t<key>BGTaskSchedulerPermittedIdentifiers</key>')
        ..writeln('\t<array>')
        ..writeln('\t\t<string>'
            '${_esc(config.effectiveIosBundleId)}.morning-summary</string>')
        ..writeln('\t</array>');
    }
    return b.toString();
  }

  static SukoonPatchResult patchInfoPlist(
    String plist, {
    SukoonSystemBundleConfig config = const SukoonSystemBundleConfig(),
  }) {
    config.validate();
    if (!plist.contains('</dict>')) {
      throw const FormatException(
        'مش لاقي </dict> في Info.plist — مش هنخمّن مكان الإدخال.',
      );
    }
    String detection = _stripComments(plist);
    final List<String> added = <String>[];
    final List<String> modified = <String>[];
    final List<String> present = <String>[];
    String patched = plist;

    bool hasKey(String key) =>
        RegExp('<key>\\s*${RegExp.escape(key)}\\s*</key>')
            .hasMatch(detection);

    // Array-valued keys merge into the existing array when present,
    // so a key is never duplicated just to add one string.
    void ensureArrayValues(String key, List<String> values) {
      if (values.isEmpty) return;
      final RegExp arrayPattern = RegExp(
        '<key>\\s*${RegExp.escape(key)}\\s*</key>\\s*<array>(.*?)</array>',
        dotAll: true,
      );
      final RegExpMatch? match = arrayPattern.firstMatch(detection);
      if (match == null) {
        if (hasKey(key)) {
          // Key exists but is not an array — leave it for the checker
          // to flag rather than duplicating or rewriting user data.
          present.add(key);
          return;
        }
        final StringBuffer block = StringBuffer()
          ..writeln('\t<key>$key</key>')
          ..writeln('\t<array>');
        for (final String v in values) {
          block.writeln('\t\t<string>${_esc(v)}</string>');
          added.add('$key:$v');
        }
        block.writeln('\t</array>');
        patched = _insertBeforeRootDictClose(patched, block.toString());
        detection = _stripComments(patched);
        return;
      }
      final String body = match.group(1)!;
      final Set<String> existing = <String>{
        for (final RegExpMatch m
            in RegExp(r'<string>([^<]*)</string>').allMatches(body))
          m.group(1)!.trim(),
      };
      final List<String> missing = <String>[
        for (final String v in values)
          if (!existing.contains(v)) v,
      ];
      for (final String v in values) {
        if (existing.contains(v)) present.add('$key:$v');
      }
      if (missing.isEmpty) return;
      // Re-find the array in the real (unstripped) text and insert
      // before its closing tag; comments elsewhere stay untouched.
      final RegExpMatch real = arrayPattern.firstMatch(patched)!;
      final int arrayClose = patched.indexOf('</array>', real.start);
      final String insertion = <String>[
        for (final String v in missing) '\t\t<string>${_esc(v)}</string>\n',
      ].join();
      patched = patched.replaceRange(arrayClose, arrayClose, insertion);
      for (final String v in missing) {
        added.add('$key:$v');
      }
      detection = _stripComments(patched);
    }

    void ensureEntry(String key, String valueXml, {String? id}) {
      if (hasKey(key)) {
        present.add(id ?? key);
        return;
      }
      patched = _insertBeforeRootDictClose(
        patched,
        '\t<key>$key</key>\n\t$valueXml\n',
      );
      added.add(id ?? key);
      detection = _stripComments(patched);
    }

    ensureEntry(
      'CFBundleDisplayName',
      '<string>${_esc(config.appName)}</string>',
    );
    ensureArrayValues('UIBackgroundModes', iosBackgroundModes(config));
    if (config.liveActivities) {
      final RegExp livePattern = RegExp(
        r'<key>\s*NSSupportsLiveActivities\s*</key>\s*<(true|false)\s*/>',
      );
      final RegExpMatch? live = livePattern.firstMatch(detection);
      if (live == null) {
        ensureEntry('NSSupportsLiveActivities', '<true/>');
      } else if (live.group(1) == 'false') {
        // Correct in place: replace only this key's <false/>.
        final RegExpMatch real = livePattern.firstMatch(patched)!;
        final String fixed = real
            .group(0)!
            .replaceFirst(RegExp(r'<false\s*/>'), '<true/>');
        patched = patched.replaceRange(real.start, real.end, fixed);
        modified.add('NSSupportsLiveActivities');
        detection = _stripComments(patched);
      } else {
        present.add('NSSupportsLiveActivities');
      }
      ensureEntry('NSSupportsLiveActivitiesFrequentUpdates', '<false/>');
    }
    if (config.smartNotifications) {
      ensureArrayValues(
        'BGTaskSchedulerPermittedIdentifiers',
        <String>['${config.effectiveIosBundleId}.morning-summary'],
      );
    }

    return SukoonPatchResult(
      patchedText: patched,
      addedEntries: List<String>.unmodifiable(added),
      modifiedEntries: List<String>.unmodifiable(modified),
      alreadyPresentEntries: List<String>.unmodifiable(present),
      platformAr: 'Info.plist',
    );
  }

  static String _insertBeforeRootDictClose(String plist, String block) {
    final int close = plist.lastIndexOf('</dict>');
    if (close < 0) {
      throw const FormatException('مش لاقي </dict> في Info.plist.');
    }
    return plist.replaceRange(close, close, block);
  }
}

// 4. Project package ----------------------------------------------------------

/// One file in a [SukoonProjectPackage], with its size + fingerprint.
@immutable
class SukoonPackageFile {
  const SukoonPackageFile({
    required this.path,
    required this.sizeBytes,
    required this.fingerprint,
  });
  final String path;
  final int sizeBytes;

  /// [SukoonChecksum.fingerprint] of the file bytes (non-crypto).
  final String fingerprint;

  Map<String, Object?> toJson() => <String, Object?>{
        'path': path,
        'bytes': sizeBytes,
        'fingerprintFnv1a32Crc32': fingerprint,
      };
}

/// A built project package: in-memory files + deterministic ZIP bytes.
@immutable
class SukoonProjectPackage {
  SukoonProjectPackage({
    required this.config,
    required Map<String, Uint8List> files,
  })  : files = Map<String, Uint8List>.unmodifiable(files),
        fileList = List<SukoonPackageFile>.unmodifiable(<SukoonPackageFile>[
          for (final MapEntry<String, Uint8List> e in files.entries)
            SukoonPackageFile(
              path: e.key,
              sizeBytes: e.value.length,
              fingerprint: SukoonChecksum.fingerprint(e.value),
            ),
        ]);

  final SukoonSystemBundleConfig config;

  /// Path → bytes, sorted by path (insertion order is the sort order).
  final Map<String, Uint8List> files;

  /// Deterministic listing: same order as [files] keys.
  final List<SukoonPackageFile> fileList;

  List<String> get fileNames =>
      List<String>.unmodifiable(files.keys.toList(growable: false));

  int get totalBytes =>
      fileList.fold<int>(0, (int sum, SukoonPackageFile f) => sum + f.sizeBytes);

  /// Suggested download name, e.g. `sukoon-sukoon-v25.zip`.
  String get zipFileName =>
      'sukoon-${config.typePrefix.toLowerCase()}-v25.zip';

  /// Real ZIP bytes (stored entries, fixed timestamps), built once
  /// and cached; identical file maps give byte-identical archives.
  late final Uint8List zipBytes = SukoonZipWriter.write(<SukoonZipEntry>[
    for (final MapEntry<String, Uint8List> e in files.entries)
      SukoonZipEntry(name: e.key, bytes: e.value),
  ]);

  /// Fingerprint of the ZIP bytes — see [SukoonChecksum.labelAr].
  late final String checksumHex = SukoonChecksum.fingerprint(zipBytes);

  /// Decode a text file from the package, or null when absent/binary.
  String? textFile(String path) {
    final Uint8List? bytes = files[path];
    if (bytes == null) return null;
    try {
      return utf8.decode(bytes);
    } on FormatException {
      return null;
    }
  }

  String get summaryAr =>
      'حزمة مشروع ${config.appName} (سكون v$sukoonBundleStudioVersion): '
      '${fileList.length} ملف، ${sukoonFormatBytesAr(totalBytes)} قبل الضغط، '
      'وZIP جاهز للتنزيل باسم $zipFileName. '
      '${SukoonChecksum.labelAr}: $checksumHex';
}

/// Builds the downloadable starter package for one bundle config.
///
/// Contents (paths are stable and sorted):
///  * `README.md` — Arabic setup steps.
///  * `pubspec.sukoon.yaml` — dependency snippet to merge (never a
///    replacement pubspec, so nothing of yours is overwritten).
///  * `sukoon_config.json` — the config, machine-readable.
///  * `android/AndroidManifest.sukoon-patch.xml` +
///    `ios/Info.plist.sukoon-patch.xml` — patch snippets (or run
///    [SukoonManifestPatcher] on the real files instead).
///  * Android `mipmap-*/ic_launcher.png` (48–192) + seed drawable,
///    iOS `AppIcon.appiconset` PNGs (opaque) + `Contents.json`.
///  * `PACKAGE_MANIFEST.json` — every other file with size +
///    fingerprint (it cannot list itself, and says so).
///
/// Icons are real PNGs from [SukoonPngIconGenerator] with stored zlib
/// blocks: correct pixels, generous bytes. The 1024px App Store icon
/// (~4.2 MB stored) is opt-in via [includeAppStoreIcon].
class SukoonProjectPackageBuilder {
  const SukoonProjectPackageBuilder({
    this.config = const SukoonSystemBundleConfig(),
    this.includeAppStoreIcon = false,
    this.iconStyle,
  });

  final SukoonSystemBundleConfig config;
  final bool includeAppStoreIcon;

  /// Defaults to the config palette via
  /// [SukoonPngIconStyle.fromBundleConfig].
  final SukoonPngIconStyle? iconStyle;

  static const Map<String, int> _mipmaps = <String, int>{
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192,
  };

  SukoonProjectPackage build() {
    config.validate();
    final SukoonPngIconStyle style =
        iconStyle ?? SukoonPngIconStyle.fromBundleConfig(config);
    final Map<String, Uint8List> files = <String, Uint8List>{};
    void putText(String path, String text) =>
        files[path] = Uint8List.fromList(utf8.encode(text));

    putText('README.md', _readmeAr());
    putText('pubspec.sukoon.yaml', _pubspecSnippet());
    putText(
      'sukoon_config.json',
      '${const JsonEncoder.withIndent('  ').convert(_configJson())}\n',
    );
    putText(
      'android/AndroidManifest.sukoon-patch.xml',
      SukoonManifestPatcher.androidManifestPatchSnippet(config),
    );
    for (final MapEntry<String, int> m in _mipmaps.entries) {
      files['android/app/src/main/res/${m.key}/ic_launcher.png'] =
          SukoonPngIconGenerator.generate(m.value, style: style);
    }
    files['android/app/src/main/res/drawable/ic_sukoon_seed.png'] =
        SukoonPngIconGenerator.generate(96, style: style);
    putText(
      'ios/Info.plist.sukoon-patch.xml',
      SukoonManifestPatcher.infoPlistPatchSnippet(config),
    );
    const String appIconDir =
        'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    files['$appIconDir/Icon-512.png'] =
        SukoonPngIconGenerator.generate(512, style: style, opaque: true);
    if (includeAppStoreIcon) {
      files['$appIconDir/Icon-1024.png'] =
          SukoonPngIconGenerator.generate(1024, style: style, opaque: true);
    }
    putText('$appIconDir/Contents.json', _contentsJson());

    // Manifest last: it lists everything above (not itself).
    final List<String> sorted = files.keys.toList()..sort();
    final Map<String, Object?> manifest = <String, Object?>{
      'generator': 'SukoonProjectPackageBuilder (Sukoon UI '
          'v$sukoonBundleStudioVersion)',
      'appName': config.appName,
      'packageId': config.packageId,
      'iosBundleId': config.effectiveIosBundleId,
      'checksumNoteAr': SukoonChecksum.labelAr,
      'note': 'PACKAGE_MANIFEST.json lists every other file; it cannot '
          'list itself. ZIP entries are stored (uncompressed) with a '
          'fixed 1980-01-01 timestamp for determinism.',
      'files': <Map<String, Object?>>[
        for (final String path in sorted)
          SukoonPackageFile(
            path: path,
            sizeBytes: files[path]!.length,
            fingerprint: SukoonChecksum.fingerprint(files[path]!),
          ).toJson(),
      ],
    };
    putText(
      'PACKAGE_MANIFEST.json',
      '${const JsonEncoder.withIndent('  ').convert(manifest)}\n',
    );

    final List<String> order = files.keys.toList()..sort();
    return SukoonProjectPackage(
      config: config,
      files: <String, Uint8List>{
        for (final String path in order) path: files[path]!,
      },
    );
  }

  Map<String, Object?> _configJson() => <String, Object?>{
        'sukoonVersion': sukoonBundleStudioVersion,
        'appName': config.appName,
        'appNameEn': config.appNameEn,
        'packageId': config.packageId,
        'iosBundleId': config.effectiveIosBundleId,
        'features': <String, bool>{
          'mediaSession': config.mediaSession,
          'foregroundService': config.foregroundService,
          'backgroundAudio': config.backgroundAudio,
          'notifications': config.notifications,
          'smartNotifications': config.smartNotifications,
          'notificationListener': config.notificationListener,
          'liveActivities': config.liveActivities,
          'pushNotifications': config.pushNotifications,
          'appIcon': config.appIcon,
        },
        'quietHours': <String, int>{
          'startHour': config.quietStartHour,
          'endHour': config.quietEndHour,
          'digestHour': config.digestHour,
        },
        'colors': <String, String>{
          'seed': config.seedColorHex,
          'deep': config.deepColorHex,
          'island': config.islandColorHex,
          'ivory': config.ivoryColorHex,
        },
        'androidPermissions':
            SukoonManifestPatcher.androidPermissions(config),
        'iosBackgroundModes':
            SukoonManifestPatcher.iosBackgroundModes(config),
      };

  String _contentsJson() {
    final Map<String, Object?> contents = <String, Object?>{
      'images': <Map<String, String>>[
        <String, String>{
          'filename': 'Icon-512.png',
          'idiom': 'iphone',
          'scale': '2x',
          'size': '256x256',
        },
        if (includeAppStoreIcon)
          <String, String>{
            'filename': 'Icon-1024.png',
            'idiom': 'ios-marketing',
            'scale': '1x',
            'size': '1024x1024',
          },
      ],
      'info': <String, Object?>{'author': 'sukoon-ui', 'version': 1},
    };
    return '${const JsonEncoder.withIndent('  ').convert(contents)}\n';
  }

  String _pubspecSnippet() => '''
# Sukoon UI v$sukoonBundleStudioVersion — ادمج السطر ده في pubspec.yaml بتاعك
# (ده مقتطف للدمج، مش بديل عن ملفك — مش هنكتب فوق حاجة عندك).
dependencies:
  sukoon_ui: ^$sukoonBundleStudioVersion

# بعد الدمج شغّل: flutter pub get
# ملحوظة صادقة: الحزمة لسه مش منشورة على pub.dev؛ لو بتستخدمها من
# الريبو مباشرة استبدل السطر بـ path أو git حسب مكان نسختك.
''';

  String _readmeAr() => '''
# حزمة مشروع ${config.appName} — سكون UI v$sukoonBundleStudioVersion

حزمة جاهزة للفك والتركيب: أيقونات حقيقية، مقتطفات مانيفست،
وإعدادات سكون — كلها مولّدة من إعداد واحد (`sukoon_config.json`).

## خطوات التركيب

1. **الأيقونات (أندرويد):** انسخ مجلدات `android/app/src/main/res/mipmap-*`
   فوق مجلد `res` في مشروعك، و`drawable/ic_sukoon_seed.png` معاهم.
2. **الأيقونات (iOS):** انسخ `ios/Runner/Assets.xcassets/AppIcon.appiconset`
   فوق اللي عندك. أيقونة المتجر 1024 اختيارية في المولّد
   (`includeAppStoreIcon`) لأنها كبيرة بصيغة PNG غير المضغوطة.
3. **المانيفست:** الأفضل تشغّل `SukoonManifestPatcher.patchAndroidManifest`
   و`patchInfoPlist` على ملفاتك الحقيقية — بيضيف الناقص بس، من غير
   تكرار، وتشغيله مرتين = نفس النتيجة. أو الصق المقتطفات الجاهزة في
   `android/` و`ios/` يدويًا.
4. **الاعتمادية:** ادمج سطر `pubspec.sukoon.yaml` في `pubspec.yaml`
   وشغّل `flutter pub get`. (لسه مش على pub.dev — من الريبو بـ path/git.)
5. **التحقق:** شغّل فاحص v24 (`SukoonManifestMergeChecker`) على
   الملفات بعد التركيب عشان تتأكد إن مفيش حاجة ناقصة أو متكررة.

## ملحوظات صادقة

- ملفات ZIP مخزّنة من غير ضغط (stored) وبوقت ثابت، فالحزمة أكبر
  من المضغوطة لكنها حتمية: نفس الإعداد = نفس البايتات بالظبط.
- أيقونات PNG ببكسلات نهائية لكن بكتل zlib غير مضغوطة؛ حسّن
  حجمها قبل النشر لو الحجم يهمك.
- ${SukoonChecksum.labelAr}. راجع `PACKAGE_MANIFEST.json` لأحجام
  وبصمات كل ملف.
- الحزمة دي ملفات وإعدادات بس؛ خدمات النظام الحقيقية (إشعارات،
  Live Activities، جلسة وسائط) محتاجة إعداد المنصة وحساباتك.
''';
}

// 5. Glass studio card --------------------------------------------------------

/// Frosted card for a built package: contents tree grouped by folder,
/// total size, checksum (labelled non-cryptographic) and a toggle that
/// previews the manifest patch text. The package is built by the
/// caller — this widget never generates icons during `build`.
class SukoonBundleStudioCard extends StatefulWidget {
  const SukoonBundleStudioCard({
    super.key,
    required this.package,
    this.patchResult,
    this.initiallyShowPatch = false,
    this.maxTreeRows = 14,
  });

  final SukoonProjectPackage package;

  /// When given, the preview shows its patched text + Arabic summary;
  /// otherwise it shows the package's Android patch snippet.
  final SukoonPatchResult? patchResult;
  final bool initiallyShowPatch;
  final int maxTreeRows;

  @override
  State<SukoonBundleStudioCard> createState() => _SukoonBundleStudioCardState();
}

class _SukoonBundleStudioCardState extends State<SukoonBundleStudioCard> {
  late bool _showPatch = widget.initiallyShowPatch;

  String get _patchPreview =>
      widget.patchResult?.patchedText ??
      widget.package.textFile('android/AndroidManifest.sukoon-patch.xml') ??
      '';

  @override
  Widget build(BuildContext context) {
    final SukoonProjectPackage pkg = widget.package;
    final List<SukoonPackageFile> shown =
        pkg.fileList.take(widget.maxTreeRows).toList(growable: false);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _ivory.withValues(alpha: 0.72),
          borderRadius: _petal(28),
          border: Border.all(color: _sage.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.inventory_2_rounded, size: 20, color: _deep),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'استوديو الحزمة — ${pkg.config.appName}',
                    style: _style(15.5, FontWeight.w800, _island),
                  ),
                ),
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: _gold,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              '${pkg.fileList.length} ملف · '
              '${sukoonFormatBytesAr(pkg.totalBytes)} · ${pkg.zipFileName}',
              style: _style(13, FontWeight.w700, _deep),
            ),
            const SizedBox(height: 4),
            Text(
              '${SukoonChecksum.labelAr}: ${pkg.checksumHex}',
              style: _style(11, FontWeight.w600, _deep.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 12),
            for (final SukoonPackageFile file in shown) ...<Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    file.path.endsWith('.png')
                        ? Icons.image_rounded
                        : Icons.description_rounded,
                    size: 15,
                    color: _deep.withValues(alpha: 0.75),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      file.path,
                      style: _style(11.5, FontWeight.w600, _island),
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    sukoonFormatBytesAr(file.sizeBytes),
                    style: _style(11, FontWeight.w700, _deep),
                  ),
                ],
              ),
              const SizedBox(height: 5),
            ],
            if (pkg.fileList.length > shown.length)
              Text(
                'و${pkg.fileList.length - shown.length} ملف كمان…',
                style: _style(12, FontWeight.w700, _deep),
              ),
            const SizedBox(height: 10),
            Semantics(
              button: true,
              label: _showPatch ? 'إخفاء معاينة التصحيح' : 'معاينة التصحيح',
              child: GestureDetector(
                onTap: () => setState(() => _showPatch = !_showPatch),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: _deep.withValues(alpha: 0.10),
                    borderRadius: _petal(16),
                    border: Border.all(color: _sage.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        _showPatch
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        size: 16,
                        color: _deep,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        _showPatch ? 'إخفاء المعاينة' : 'معاينة تصحيح المانيفست',
                        style: _style(12.5, FontWeight.w800, _deep),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_showPatch) ...<Widget>[
              const SizedBox(height: 10),
              if (widget.patchResult != null)
                Text(
                  widget.patchResult!.diffSummaryAr,
                  style: _style(12, FontWeight.w700, _deep),
                ),
              const SizedBox(height: 6),
              Container(
                constraints: const BoxConstraints(maxHeight: 220),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _island.withValues(alpha: 0.92),
                  borderRadius: _petal(18),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _patchPreview,
                    style: _style(10.5, FontWeight.w500, _ivory, height: 1.45),
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
