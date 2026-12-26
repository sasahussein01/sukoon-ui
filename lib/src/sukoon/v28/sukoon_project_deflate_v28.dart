// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v28 (part C) — project generator, compressed and
/// actually built.
///
/// v27 shipped a stored-entry ZIP (pure Dart, web-safe). v28 adds:
///
///  * [SukoonDeflateZipWriter] / [SukoonDeflateZipReader] — real
///    DEFLATE entries (method 8) via `dart:io`'s raw [ZLibEncoder],
///    per-entry fallback to stored when compression would grow the
///    file, CRC-verified reading, and an honest size comparison
///    against the v27 stored archive. Because this uses `dart:io`
///    it runs on mobile/desktop/CLI, **not web** — web hosts keep
///    using the v27 stored writer.
///  * [SukoonFlutterCreatePlan] — the automation v27 documented as
///    a manual step, generated as a reviewed shell script: unzip,
///    `flutter create` platform folders, pub get, analyze, test,
///    debug APK build, and an adb install/launch smoke attempt.
///  * [SukoonApkSmokeResult] — the honest result model for that
///    smoke attempt: not-run is never reported as passed, and each
///    stage's exit code maps to a specific Arabic verdict.
///
/// The library still never shells out by itself: it generates the
/// script and interprets results the host/tool actually produced.
/// Design: calm identity, solid panel, ledger rows, Arabic 1.8.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../v26/sukoon_project_gen_v26.dart';
import '../v27/sukoon_project_zip_v27.dart';

/// Version stamp for v28 deflate artifacts.
const String sukoonProjectDeflateV28Version = '28.0.0';

// Palette (file-local, mirrors v27 anti-slop tokens) -------------------------

const Color _ink = Color(0xFF15231A);
const Color _sage = Color(0xFF3E5C48);
const Color _muted = Color(0xFF5A6A5C);
const Color _gold = Color(0xFFC9A86A);
const Color _hairline = Color(0xFFD8D2BE);
const Color _surface = Color(0xFFFBF8EE);
const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

TextStyle _body(double size, FontWeight w, Color c) => TextStyle(
  fontFamilyFallback: _fontFallback,
  fontSize: size,
  fontWeight: w,
  color: c,
  height: 1.8,
);

// DEFLATE ZIP writer / reader -------------------------------------------------

/// Per-entry outcome of a deflate write (for the size ledger).
@immutable
class SukoonDeflateEntryReport {
  const SukoonDeflateEntryReport({
    required this.path,
    required this.rawBytes,
    required this.storedBytes,
    required this.method,
  });

  final String path;
  final int rawBytes;

  /// Bytes actually written for the entry payload.
  final int storedBytes;

  /// 8 = deflate, 0 = stored (compression would not have helped).
  final int method;

  double get ratio => rawBytes == 0 ? 1 : storedBytes / rawBytes;
  String get methodLabelAr => method == 8 ? 'مضغوط' : 'مخزّن زي ما هو';
}

/// A deflate ZIP plus its per-entry report.
@immutable
class SukoonDeflateZipResult {
  const SukoonDeflateZipResult({required this.zipBytes, required this.entries});

  final Uint8List zipBytes;
  final List<SukoonDeflateEntryReport> entries;

  int get rawTotal => entries.fold(0, (sum, e) => sum + e.rawBytes);
  int get deflatedCount => entries.where((e) => e.method == 8).length;

  String get summaryAr =>
      '${entries.length} ملف ($deflatedCount مضغوط DEFLATE)، '
      'الأصل ${(rawTotal / 1024).toStringAsFixed(0)} كيلوبايت '
      'والـZIP ${(zipBytes.length / 1024).toStringAsFixed(0)} كيلوبايت';
}

/// Writes a ZIP with DEFLATE-compressed entries (method 8, raw
/// deflate stream as ZIP requires — no zlib wrapper). Entries that
/// do not shrink (already-compressed PNGs, tiny files) are stored
/// instead, per entry, and the report says which. Fixed timestamp
/// (2026-12-26, as v27) so identical input gives identical bytes
/// at the same compression level.
class SukoonDeflateZipWriter {
  const SukoonDeflateZipWriter._();

  static SukoonDeflateZipResult write(
    List<SukoonZipEntryV27> entries, {
    int level = 6,
  }) {
    assert(level >= 0 && level <= 9);
    final ZLibEncoder encoder = ZLibEncoder(raw: true, level: level);
    final BytesBuilder out = BytesBuilder();
    final List<SukoonDeflateEntryReport> reports = <SukoonDeflateEntryReport>[];
    final List<(SukoonZipEntryV27, int, int, int, int)> central =
        <(SukoonZipEntryV27, int, int, int, int)>[];
    // (entry, crc, offset, method, compressedSize)
    for (final SukoonZipEntryV27 entry in entries) {
      final List<int> name = utf8.encode(entry.path);
      final int crc = sukoonCrc32(entry.bytes);
      final List<int> compressed = encoder.convert(entry.bytes);
      final bool useDeflate = compressed.length < entry.bytes.length;
      final int method = useDeflate ? 8 : 0;
      final List<int> payload = useDeflate ? compressed : entry.bytes;
      final int offset = out.length;
      central.add((entry, crc, offset, method, payload.length));
      reports.add(
        SukoonDeflateEntryReport(
          path: entry.path,
          rawBytes: entry.bytes.length,
          storedBytes: payload.length,
          method: method,
        ),
      );
      out.add(_u32(0x04034b50));
      out.add(_u16(20)); // version needed (deflate)
      out.add(_u16(0x0800)); // UTF-8 filename flag
      out.add(_u16(method));
      out.add(_u16(0));
      out.add(_u16(_dosDate(2026, 12, 26)));
      out.add(_u32(crc));
      out.add(_u32(payload.length));
      out.add(_u32(entry.bytes.length));
      out.add(_u16(name.length));
      out.add(_u16(0));
      out.add(name);
      out.add(payload);
    }
    final int centralStart = out.length;
    for (final (
          SukoonZipEntryV27 entry,
          int crc,
          int offset,
          int method,
          int compressedSize,
        )
        in central) {
      final List<int> name = utf8.encode(entry.path);
      out.add(_u32(0x02014b50));
      out.add(_u16(20));
      out.add(_u16(20));
      out.add(_u16(0x0800));
      out.add(_u16(method));
      out.add(_u16(0));
      out.add(_u16(_dosDate(2026, 12, 26)));
      out.add(_u32(crc));
      out.add(_u32(compressedSize));
      out.add(_u32(entry.bytes.length));
      out.add(_u16(name.length));
      out.add(_u16(0));
      out.add(_u16(0));
      out.add(_u16(0));
      out.add(_u16(0));
      out.add(_u32(0));
      out.add(_u32(offset));
      out.add(name);
    }
    final int centralSize = out.length - centralStart;
    out.add(_u32(0x06054b50));
    out.add(_u16(0));
    out.add(_u16(0));
    out.add(_u16(central.length));
    out.add(_u16(central.length));
    out.add(_u32(centralSize));
    out.add(_u32(centralStart));
    out.add(_u16(0));
    return SukoonDeflateZipResult(
      zipBytes: out.toBytes(),
      entries: List<SukoonDeflateEntryReport>.unmodifiable(reports),
    );
  }

  static int _dosDate(int year, int month, int day) =>
      ((year - 1980) << 9) | (month << 5) | day;
  static List<int> _u16(int v) => <int>[v & 0xff, (v >> 8) & 0xff];
  static List<int> _u32(int v) => <int>[
    v & 0xff,
    (v >> 8) & 0xff,
    (v >> 16) & 0xff,
    (v >> 24) & 0xff,
  ];
}

/// Verification report for a ZIP archive (either writer's).
@immutable
class SukoonZipVerifyReport {
  const SukoonZipVerifyReport({
    required this.ok,
    required this.entryCount,
    required this.deflatedCount,
    required this.problemsAr,
  });

  final bool ok;
  final int entryCount;
  final int deflatedCount;
  final List<String> problemsAr;

  String get summaryAr => ok
      ? 'الـZIP سليم: $entryCount ملف ($deflatedCount مضغوط)، '
            'كل CRC والأحجام مطابقة'
      : 'الـZIP فيه مشاكل: ${problemsAr.join('؛ ')}';
}

/// Reads stored (method 0) and deflate (method 8) entries back,
/// verifying CRC-32 and uncompressed size per entry, and that the
/// end-of-central-directory count matches what was read.
class SukoonDeflateZipReader {
  const SukoonDeflateZipReader._();

  /// Path → bytes, or null when malformed/CRC mismatch. Never throws.
  static Map<String, Uint8List>? read(List<int> zip) {
    final (Map<String, Uint8List>?, SukoonZipVerifyReport) result = _read(zip);
    return result.$1;
  }

  /// Same read, with named Arabic problems instead of a bare null.
  static SukoonZipVerifyReport verify(List<int> zip) => _read(zip).$2;

  static (Map<String, Uint8List>?, SukoonZipVerifyReport) _read(List<int> zip) {
    final List<String> problems = <String>[];
    try {
      final Uint8List bytes = zip is Uint8List ? zip : Uint8List.fromList(zip);
      final ByteData data = ByteData.sublistView(bytes);
      final Map<String, Uint8List> out = <String, Uint8List>{};
      int deflated = 0;
      int pos = 0;
      int? declaredCount;
      while (pos + 4 <= bytes.length) {
        final int sig = data.getUint32(pos, Endian.little);
        if (sig == 0x02014b50) break; // central directory: done below
        if (sig == 0x06054b50) break;
        if (sig != 0x04034b50) {
          problems.add('توقيع ملف غريب عند بايت $pos');
          break;
        }
        if (pos + 30 > bytes.length) {
          problems.add('ترويسة ملف مقطوعة');
          break;
        }
        final int method = data.getUint16(pos + 8, Endian.little);
        final int crc = data.getUint32(pos + 14, Endian.little);
        final int compressedSize = data.getUint32(pos + 18, Endian.little);
        final int rawSize = data.getUint32(pos + 22, Endian.little);
        final int nameLen = data.getUint16(pos + 26, Endian.little);
        final int extraLen = data.getUint16(pos + 28, Endian.little);
        final int nameStart = pos + 30;
        final int dataStart = nameStart + nameLen + extraLen;
        if (dataStart + compressedSize > bytes.length) {
          problems.add('بيانات ملف مقطوعة');
          break;
        }
        final String name = utf8.decode(
          bytes.sublist(nameStart, nameStart + nameLen),
        );
        final Uint8List payload = Uint8List.sublistView(
          bytes,
          dataStart,
          dataStart + compressedSize,
        );
        final Uint8List raw;
        if (method == 0) {
          raw = Uint8List.fromList(payload);
        } else if (method == 8) {
          deflated++;
          raw = Uint8List.fromList(ZLibDecoder(raw: true).convert(payload));
        } else {
          problems.add('طريقة ضغط مش مدعومة ($method) في $name');
          break;
        }
        if (raw.length != rawSize) {
          problems.add('حجم $name بعد الفك ${raw.length} مش $rawSize');
          break;
        }
        if (sukoonCrc32(raw) != crc) {
          problems.add('CRC واقع في $name');
          break;
        }
        out[name] = raw;
        pos = dataStart + compressedSize;
      }
      // Cross-check the end-of-central-directory entry count.
      for (int i = bytes.length - 22; i >= 0; i--) {
        if (data.getUint32(i, Endian.little) == 0x06054b50) {
          declaredCount = data.getUint16(i + 10, Endian.little);
          break;
        }
      }
      if (declaredCount == null) {
        problems.add('مفيش نهاية دليل مركزي — الأرشيف مقطوع');
      } else if (declaredCount != out.length && problems.isEmpty) {
        problems.add('الدليل بيقول $declaredCount ملف وقرينا ${out.length}');
      }
      final bool ok = problems.isEmpty && out.isNotEmpty;
      return (
        ok ? out : null,
        SukoonZipVerifyReport(
          ok: ok,
          entryCount: out.length,
          deflatedCount: deflated,
          problemsAr: List<String>.unmodifiable(problems),
        ),
      );
    } on Object catch (e) {
      return (
        null,
        SukoonZipVerifyReport(
          ok: false,
          entryCount: 0,
          deflatedCount: 0,
          problemsAr: <String>['الأرشيف ما اتقراش: $e'],
        ),
      );
    }
  }
}

/// Stored (v27) vs deflate (v28) size comparison for the same files.
@immutable
class SukoonZipSizeComparison {
  const SukoonZipSizeComparison({
    required this.storedBytes,
    required this.deflateBytes,
    required this.deflateResult,
  });

  final int storedBytes;
  final int deflateBytes;
  final SukoonDeflateZipResult deflateResult;

  int get savedBytes => storedBytes - deflateBytes;
  double get savedPercent =>
      storedBytes == 0 ? 0 : savedBytes / storedBytes * 100;

  String get summaryAr =>
      'مخزّن زي v27: ${(storedBytes / 1024).toStringAsFixed(0)} كيلوبايت، '
      'مضغوط DEFLATE: ${(deflateBytes / 1024).toStringAsFixed(0)} كيلوبايت — '
      'وفّرنا ${(savedBytes / 1024).toStringAsFixed(0)} كيلوبايت '
      '(${savedPercent.toStringAsFixed(0)}٪)';

  /// Builds both archives from [entries] and compares real sizes.
  static SukoonZipSizeComparison compare(
    List<SukoonZipEntryV27> entries, {
    int level = 6,
  }) {
    final Uint8List stored = SukoonZipWriterV27.write(entries);
    final SukoonDeflateZipResult deflate = SukoonDeflateZipWriter.write(
      entries,
      level: level,
    );
    return SukoonZipSizeComparison(
      storedBytes: stored.length,
      deflateBytes: deflate.zipBytes.length,
      deflateResult: deflate,
    );
  }
}

// flutter create automation plan ----------------------------------------------

/// One step of the generated build script.
@immutable
class SukoonShellStep {
  const SukoonShellStep({
    required this.titleAr,
    required this.command,
    required this.purposeAr,
    this.optional = false,
  });

  final String titleAr;
  final String command;
  final String purposeAr;

  /// Optional steps are guarded in the script (e.g. adb smoke runs
  /// only when a device is actually attached).
  final bool optional;
}

/// Generated automation for a generated project: the exact commands
/// a human would run, as a reviewable plan plus a bash script.
/// The library generates text; running it is the host's/tool's job.
@immutable
class SukoonFlutterCreatePlan {
  const SukoonFlutterCreatePlan({
    required this.projectDir,
    required this.dartPackageName,
    required this.org,
    required this.steps,
    required this.scriptText,
  });

  final String projectDir;
  final String dartPackageName;
  final String org;
  final List<SukoonShellStep> steps;
  final String scriptText;

  String get summaryAr =>
      'خطة ${steps.length} خطوات لمشروع $dartPackageName: '
      'فك الـZIP، مجلدات منصات بـ flutter create، تحليل واختبار، '
      'بناء APK، ومحاولة تشغيل على جهاز لو موجود';

  static String _quote(String value) => "'${value.replaceAll("'", "'\\''")}'";

  /// Builds the plan for a v26/v27 recipe [spec]. [zipFileName] is
  /// the archive to unpack (inside [projectDir]'s parent), or null
  /// when the project files are already on disk.
  static SukoonFlutterCreatePlan generate(
    SukoonProjectRecipeSpec spec, {
    String projectDir = '.',
    String? zipFileName,
    List<String> platforms = const <String>['android', 'ios'],
    bool buildApk = true,
    bool smokeOnDevice = true,
  }) {
    final String packageName = spec.dartPackageName;
    final String org = spec.packageId.contains('.')
        ? spec.packageId.substring(0, spec.packageId.lastIndexOf('.'))
        : 'com.example';
    final List<SukoonShellStep> steps = <SukoonShellStep>[
      const SukoonShellStep(
        titleAr: 'التأكد من Flutter',
        command: 'flutter --version',
        purposeAr: 'من غير Flutter مفيش خطوة هتكمل — نفشل بدري وبوضوح',
      ),
      if (zipFileName != null)
        SukoonShellStep(
          titleAr: 'فك أرشيف المشروع',
          command: 'unzip -o ${_quote(zipFileName)}',
          purposeAr: 'الملفات المولّدة والأيقونات تطلع على القرص',
        ),
      SukoonShellStep(
        titleAr: 'مجلدات المنصات',
        command:
            'flutter create --platforms=${platforms.join(',')} '
            '--org $org --project-name $packageName .',
        purposeAr: 'يولّد android/ios من غير ما يلمس lib و pubspec المولّدين',
      ),
      const SukoonShellStep(
        titleAr: 'جلب الحزم',
        command: 'flutter pub get',
        purposeAr: 'سكون مثبّتة على إصدارها في pubspec',
      ),
      const SukoonShellStep(
        titleAr: 'تحليل ثابت',
        command: 'flutter analyze',
        purposeAr: 'أي خطأ Dart يوقف البناء هنا مش على جهاز المستخدم',
      ),
      const SukoonShellStep(
        titleAr: 'اختبارات المشروع',
        command: 'flutter test',
        purposeAr: 'اختبار الويدجت المولّد يعدي قبل أي APK',
      ),
      if (buildApk)
        const SukoonShellStep(
          titleAr: 'بناء APK تجريبي',
          command: 'flutter build apk --debug',
          purposeAr: 'APK debug قابل للتثبيت للتجربة، مش للنشر',
        ),
      if (buildApk && smokeOnDevice)
        SukoonShellStep(
          titleAr: 'محاولة تشغيل على جهاز',
          command:
              'adb install -r build/app/outputs/flutter-apk/app-debug.apk && '
              'adb shell monkey -p ${spec.packageId} '
              '-c android.intent.category.LAUNCHER 1',
          purposeAr:
              'تثبيت وإطلاق فعلي لو فيه جهاز متوصل — '
              'غياب الجهاز مش نجاح، بيترصد كده في النتيجة',
          optional: true,
        ),
    ];

    final StringBuffer script = StringBuffer()
      ..writeln('#!/usr/bin/env bash')
      ..writeln('# Sukoon UI v28 — أتمتة بناء المشروع المولّد $packageName')
      ..writeln('# راجع السكربت قبل التشغيل. بيقف عند أول خطوة واقعة.')
      ..writeln('set -euo pipefail')
      ..writeln('cd ${_quote(projectDir)}')
      ..writeln(
        'command -v flutter >/dev/null || '
        '{ echo "flutter مش موجود في PATH"; exit 127; }',
      );
    for (final SukoonShellStep step in steps) {
      script
        ..writeln()
        ..writeln('# ${step.titleAr}: ${step.purposeAr}');
      if (step.optional) {
        script
          ..writeln(
            'if command -v adb >/dev/null && '
            '[ -n "\$(adb devices | sed -n \'2p\' | cut -f1)" ]; then',
          )
          ..writeln('  ${step.command}')
          ..writeln('else')
          ..writeln('  echo "SMOKE: no-device — ما اتجرّبش على جهاز"')
          ..writeln('fi');
      } else {
        script.writeln(step.command);
      }
    }
    script
      ..writeln()
      ..writeln('echo "DONE: $packageName اتبنى وعدّى التحليل والاختبار"');

    return SukoonFlutterCreatePlan(
      projectDir: projectDir,
      dartPackageName: packageName,
      org: org,
      steps: List<SukoonShellStep>.unmodifiable(steps),
      scriptText: script.toString(),
    );
  }
}

// APK smoke attempt result model ----------------------------------------------

/// How a smoke attempt actually ended. [notRun] is its own state —
/// it is never rounded up to [passed].
enum SukoonSmokeOutcome { notRun, passed, failed, noDevice, toolMissing }

extension SukoonSmokeOutcomeX on SukoonSmokeOutcome {
  String get labelAr => switch (this) {
    SukoonSmokeOutcome.notRun => 'ما اتشغّلش',
    SukoonSmokeOutcome.passed => 'عدّى',
    SukoonSmokeOutcome.failed => 'وقع',
    SukoonSmokeOutcome.noDevice => 'مفيش جهاز',
    SukoonSmokeOutcome.toolMissing => 'الأداة ناقصة',
  };
}

/// Exit codes of the stages the script runs. Null = stage not run.
@immutable
class SukoonSmokeStageCodes {
  const SukoonSmokeStageCodes({
    this.analyze,
    this.test,
    this.buildApk,
    this.install,
    this.launch,
  });

  final int? analyze;
  final int? test;
  final int? buildApk;
  final int? install;
  final int? launch;

  bool get anyRun =>
      analyze != null ||
      test != null ||
      buildApk != null ||
      install != null ||
      launch != null;
}

/// Honest verdict over [SukoonSmokeStageCodes], in Arabic, naming
/// the first stage that fell and what was never attempted.
@immutable
class SukoonApkSmokeResult {
  const SukoonApkSmokeResult({
    required this.outcome,
    required this.codes,
    required this.verdictAr,
    this.logExcerpt = '',
  });

  final SukoonSmokeOutcome outcome;
  final SukoonSmokeStageCodes codes;
  final String verdictAr;

  /// Short tail of the real log, when the host captured one.
  final String logExcerpt;

  /// Interprets real exit codes. [deviceAttached] distinguishes
  /// «no device to try on» from a genuine install failure; exit
  /// code 127 anywhere means a missing tool (flutter/adb).
  static SukoonApkSmokeResult fromExitCodes(
    SukoonSmokeStageCodes codes, {
    bool deviceAttached = false,
    String logExcerpt = '',
  }) {
    SukoonApkSmokeResult make(SukoonSmokeOutcome o, String v) =>
        SukoonApkSmokeResult(
          outcome: o,
          codes: codes,
          verdictAr: v,
          logExcerpt: logExcerpt,
        );

    if (!codes.anyRun) {
      return make(
        SukoonSmokeOutcome.notRun,
        'محاولة التشغيل ما اتعملتش أصلًا — ده مش نجاح، '
        'ده غياب دليل. شغّل السكربت المولّد الأول',
      );
    }
    final List<(String, int?)> stages = <(String, int?)>[
      ('التحليل', codes.analyze),
      ('الاختبارات', codes.test),
      ('بناء الـAPK', codes.buildApk),
      ('التثبيت على الجهاز', codes.install),
      ('الإطلاق', codes.launch),
    ];
    for (final (String label, int? code) in stages) {
      if (code == 127) {
        return make(
          SukoonSmokeOutcome.toolMissing,
          'مرحلة $label وقفت: أداة ناقصة (exit 127) — '
          'ثبّت Flutter/adb وجرّب تاني',
        );
      }
      if (code != null && code != 0) {
        if ((label == 'التثبيت على الجهاز' || label == 'الإطلاق') &&
            !deviceAttached) {
          return make(
            SukoonSmokeOutcome.noDevice,
            'البناء عدّى لحد هنا، بس مفيش جهاز متوصل فـ$label '
            'ما اتجرّبش فعليًا (exit $code)',
          );
        }
        return make(
          SukoonSmokeOutcome.failed,
          'مرحلة $label وقعت (exit $code) — '
          'المراحل اللي قبلها عدّت، واللي بعدها ما اتشغّلتش',
        );
      }
    }
    final bool deviceProven = codes.install == 0 && codes.launch == 0;
    if (deviceProven) {
      return make(
        SukoonSmokeOutcome.passed,
        'عدّى كله: تحليل واختبار وبناء وتثبيت وإطلاق على جهاز فعلي',
      );
    }
    return make(
      SukoonSmokeOutcome.passed,
      'اللي اتشغّل عدّى (تحليل/اختبار/بناء)، بس التثبيت والإطلاق '
      'على جهاز ما اتجرّبوش — الحكم النهائي تجربة على جهاز',
    );
  }
}

/// Deflate + plan panel: size ledger, script steps, smoke verdict.
class SukoonProjectDeflateCard extends StatelessWidget {
  const SukoonProjectDeflateCard({
    super.key,
    required this.comparison,
    required this.plan,
    required this.smoke,
    this.onSaveZip,
  });

  final SukoonZipSizeComparison comparison;
  final SukoonFlutterCreatePlan plan;
  final SukoonApkSmokeResult smoke;
  final VoidCallback? onSaveZip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: const BorderRadiusDirectional.only(
          topStart: Radius.circular(28),
          topEnd: Radius.circular(28),
          bottomStart: Radius.circular(28),
          bottomEnd: Radius.circular(8.4),
        ),
        border: Border.all(color: _hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: _gold,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'مشروع مضغوط وخطة بناء',
                style: _body(12.5, FontWeight.w700, _sage),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${plan.dartPackageName}-sukoon-v28.zip',
            style: const TextStyle(
              fontFamilyFallback: _fontFallback,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _ink,
              height: 1.35,
            ),
          ),
          Text(comparison.summaryAr, style: _body(14, FontWeight.w500, _muted)),
          const SizedBox(height: 8),
          for (int i = 0; i < comparison.deflateResult.entries.length; i++)
            _entryRow(
              comparison.deflateResult.entries[i],
              last: i == comparison.deflateResult.entries.length - 1,
            ),
          const SizedBox(height: 8),
          Text(plan.summaryAr, style: _body(14, FontWeight.w500, _muted)),
          Text(
            'محاولة التشغيل: ${smoke.outcome.labelAr} — ${smoke.verdictAr}',
            style: _body(14, FontWeight.w700, _sage),
          ),
          if (onSaveZip != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onSaveZip,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'احفظ الـZIP المضغوط',
                  style: _body(14, FontWeight.w800, _sage),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _entryRow(SukoonDeflateEntryReport entry, {required bool last}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: _hairline)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 64,
            child: Text(
              entry.methodLabelAr,
              style: _body(12.5, FontWeight.w800, _sage),
            ),
          ),
          Expanded(
            child: Text(entry.path, style: _body(13.5, FontWeight.w600, _ink)),
          ),
          const SizedBox(width: 12),
          Text(
            '${(entry.rawBytes / 1024).toStringAsFixed(1)} ← '
            '${(entry.storedBytes / 1024).toStringAsFixed(1)} ك.ب',
            style: _body(13.5, FontWeight.w800, _ink),
          ),
        ],
      ),
    );
  }
}
