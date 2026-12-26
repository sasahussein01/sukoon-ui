// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v27 (part B) — project generator that actually ships.
///
/// v26 generated a file *map*. v27 turns it into deliverables:
///
///  * [SukoonZipWriterV27] — a real ZIP archive (stored entries, CRC-32,
///    central directory) written in pure Dart, no `dart:io`, so it
///    runs on web too. [SukoonZipReaderV27] parses it back for checks.
///  * [SukoonPngIcon] — real PNG launcher icons (48…512) encoded in
///    pure Dart: petal corner + gold seed on deep sage, drawn per
///    pixel, zlib stored blocks, correct CRCs. Not a placeholder.
///  * [SukoonProjectPackageV27] — v26 recipe → files pinned to
///    `ref: v27.0.0` + PNG icons + one ZIP byte list, ready for the
///    host to save/share through its own file adapter.
///  * [SukoonProjectBuildCheck] — structural build check: required
///    files, pinned ref, main imports, icon PNG signatures/sizes,
///    ZIP round-trip. It is honest about its limit: it does not run
///    `dart analyze` (a library cannot shell out); `tool/` ships a
///    script that analyzes a generated project for real, and its
///    result is recorded in docs/V27.md.
///
/// Anti-slop: solid panel, one accent, ledger rows, Arabic 1.8.
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../v26/sukoon_project_gen_v26.dart';

/// Version stamp + git ref generated projects pin to.
const String sukoonProjectZipV27Version = '27.0.0';
const String sukoonProjectZipV27GitRef = 'v27.0.0';

// Palette --------------------------------------------------------------------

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

// CRC-32 (IEEE) ---------------------------------------------------------------

final Uint32List _crcTable = _buildCrcTable();

Uint32List _buildCrcTable() {
  final Uint32List table = Uint32List(256);
  for (int n = 0; n < 256; n++) {
    int c = n;
    for (int k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? 0xedb88320 ^ (c >> 1) : c >> 1;
    }
    table[n] = c;
  }
  return table;
}

/// CRC-32 of [bytes] — shared by ZIP entries and PNG chunks.
int sukoonCrc32(List<int> bytes) {
  int crc = 0xffffffff;
  for (final int b in bytes) {
    crc = _crcTable[(crc ^ b) & 0xff] ^ (crc >> 8);
  }
  return (crc ^ 0xffffffff) & 0xffffffff;
}

// ZIP writer / reader ---------------------------------------------------------

/// One file to place in a ZIP archive.
@immutable
class SukoonZipEntryV27 {
  const SukoonZipEntryV27({required this.path, required this.bytes});
  factory SukoonZipEntryV27.text(String path, String text) =>
      SukoonZipEntryV27(path: path, bytes: utf8.encode(text));
  final String path;
  final List<int> bytes;
}

/// Writes a valid ZIP (stored/uncompressed entries — deterministic,
/// dependency-free, opens in every unzip tool). Fixed timestamp
/// (2026-12-26) so identical input gives identical bytes.
class SukoonZipWriterV27 {
  const SukoonZipWriterV27._();

  static Uint8List write(List<SukoonZipEntryV27> entries) {
    final BytesBuilder out = BytesBuilder();
    final List<(SukoonZipEntryV27, int, int)> central =
        <(SukoonZipEntryV27, int, int)>[]; // entry, crc, offset
    for (final SukoonZipEntryV27 entry in entries) {
      final List<int> name = utf8.encode(entry.path);
      final int crc = sukoonCrc32(entry.bytes);
      final int offset = out.length;
      central.add((entry, crc, offset));
      out.add(_u32(0x04034b50)); // local file header
      out.add(_u16(20)); // version needed
      out.add(_u16(0x0800)); // UTF-8 filename flag
      out.add(_u16(0)); // stored
      out.add(_u16(0)); // mod time
      out.add(_u16(_dosDate(2026, 12, 26)));
      out.add(_u32(crc));
      out.add(_u32(entry.bytes.length));
      out.add(_u32(entry.bytes.length));
      out.add(_u16(name.length));
      out.add(_u16(0)); // extra
      out.add(name);
      out.add(entry.bytes);
    }
    final int centralStart = out.length;
    for (final (SukoonZipEntryV27 entry, int crc, int offset) in central) {
      final List<int> name = utf8.encode(entry.path);
      out.add(_u32(0x02014b50)); // central directory
      out.add(_u16(20)); // version made by
      out.add(_u16(20)); // version needed
      out.add(_u16(0x0800));
      out.add(_u16(0));
      out.add(_u16(0));
      out.add(_u16(_dosDate(2026, 12, 26)));
      out.add(_u32(crc));
      out.add(_u32(entry.bytes.length));
      out.add(_u32(entry.bytes.length));
      out.add(_u16(name.length));
      out.add(_u16(0)); // extra
      out.add(_u16(0)); // comment
      out.add(_u16(0)); // disk
      out.add(_u16(0)); // internal attrs
      out.add(_u32(0)); // external attrs
      out.add(_u32(offset));
      out.add(name);
    }
    final int centralSize = out.length - centralStart;
    out.add(_u32(0x06054b50)); // end of central directory
    out.add(_u16(0));
    out.add(_u16(0));
    out.add(_u16(central.length));
    out.add(_u16(central.length));
    out.add(_u32(centralSize));
    out.add(_u32(centralStart));
    out.add(_u16(0)); // comment length
    return out.toBytes();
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

/// Minimal ZIP reader for stored entries — enough to verify our own
/// archives (and any stored-entry ZIP) entry by entry with CRCs.
class SukoonZipReaderV27 {
  const SukoonZipReaderV27._();

  /// Returns path → bytes, or null when the archive is malformed or
  /// a CRC does not match. Never throws.
  static Map<String, Uint8List>? read(List<int> zip) {
    try {
      final ByteData data = ByteData.sublistView(
        zip is Uint8List ? zip : Uint8List.fromList(zip),
      );
      int pos = 0;
      final Map<String, Uint8List> out = <String, Uint8List>{};
      while (pos + 4 <= zip.length) {
        final int sig = data.getUint32(pos, Endian.little);
        if (sig == 0x02014b50 || sig == 0x06054b50) break;
        if (sig != 0x04034b50) return null;
        if (pos + 30 > zip.length) return null;
        final int method = data.getUint16(pos + 8, Endian.little);
        final int crc = data.getUint32(pos + 14, Endian.little);
        final int size = data.getUint32(pos + 18, Endian.little);
        final int nameLen = data.getUint16(pos + 26, Endian.little);
        final int extraLen = data.getUint16(pos + 28, Endian.little);
        final int nameStart = pos + 30;
        final int dataStart = nameStart + nameLen + extraLen;
        if (dataStart + size > zip.length) return null;
        if (method != 0) return null; // stored only, by design
        final String name = utf8.decode(
          zip.sublist(nameStart, nameStart + nameLen),
        );
        final Uint8List bytes = Uint8List.fromList(
          zip.sublist(dataStart, dataStart + size),
        );
        if (sukoonCrc32(bytes) != crc) return null;
        out[name] = bytes;
        pos = dataStart + size;
      }
      return out.isEmpty ? null : out;
    } on Object {
      return null;
    }
  }
}

// PNG icon --------------------------------------------------------------------

/// Real PNG launcher icon, drawn per pixel: deep sage field, cream
/// petal (three generous corners, one tight — the Sukoon mark), one
/// gold seed. Encoded with zlib stored blocks; valid PNG anywhere.
class SukoonPngIcon {
  const SukoonPngIcon._();

  static const List<int> sizes = <int>[48, 72, 96, 144, 192, 512];

  /// Android mipmap folder per size.
  static String mipmapFolder(int size) => switch (size) {
    48 => 'mipmap-mdpi',
    72 => 'mipmap-hdpi',
    96 => 'mipmap-xhdpi',
    144 => 'mipmap-xxhdpi',
    192 => 'mipmap-xxxhdpi',
    _ => 'mipmap-xxxhdpi',
  };

  static Uint8List render(int size) {
    assert(size >= 16 && size <= 1024);
    // 2-bit palette PNG (3 colors: deep, cream, gold) — a 512 icon
    // is ~66KB stored instead of 1MB RGBA, still a real PNG.
    final BytesBuilder raw = BytesBuilder();
    for (int y = 0; y < size; y++) {
      raw.addByte(0); // filter: none
      for (int x = 0; x < size; x += 4) {
        int packed = 0;
        for (int k = 0; k < 4; k++) {
          final int px = x + k < size ? x + k : size - 1;
          packed = (packed << 2) | _paletteIndex(px / size, y / size);
        }
        raw.addByte(packed);
      }
    }
    final Uint8List idat = _zlibStored(raw.toBytes());
    final BytesBuilder png = BytesBuilder()
      ..add(const <int>[137, 80, 78, 71, 13, 10, 26, 10])
      ..add(
        _chunk('IHDR', <int>[
          ..._be32(size),
          ..._be32(size),
          2, // bit depth (2-bit palette indices)
          3, // color type: palette
          0, 0, 0,
        ]),
      )
      ..add(
        _chunk('PLTE', const <int>[
          0x12, 0x20, 0x19, // 0 deep sage field
          0xF3, 0xEF, 0xE3, // 1 cream petal
          0xC9, 0xA8, 0x6A, // 2 gold seed
        ]),
      )
      ..add(_chunk('IDAT', idat))
      ..add(_chunk('IEND', const <int>[]));
    return png.toBytes();
  }

  static int _paletteIndex(double u, double v) {
    final (int, int, int) rgb = _pixel(u, v);
    if (rgb.$1 == 0xC9) return 2;
    if (rgb.$1 == 0xF3) return 1;
    return 0;
  }

  /// u,v in 0..1. Petal: rounded square inset 18% with the
  /// bottom-end corner tight; seed: gold disc offset toward it.
  static (int, int, int) _pixel(double u, double v) {
    const (int, int, int) deep = (0x12, 0x20, 0x19);
    const (int, int, int) cream = (0xF3, 0xEF, 0xE3);
    const (int, int, int) gold = (0xC9, 0xA8, 0x6A);
    // Seed disc first (sits on the petal).
    final double dx = u - 0.62;
    final double dy = v - 0.62;
    if (dx * dx + dy * dy < 0.085 * 0.085) return gold;
    if (_insidePetal(u, v)) return cream;
    return deep;
  }

  static bool _insidePetal(double u, double v) {
    const double inset = 0.18;
    const double rBig = 0.20;
    const double rTight = 0.05;
    if (u < inset || u > 1 - inset || v < inset || v > 1 - inset) {
      return false;
    }
    // Corner cut-outs (RTL: tight corner bottom-left in image space
    // is bottom-end; icon is symmetric enough to read either way).
    bool cut(double cx, double cy, double r) {
      final double dx = u - cx;
      final double dy = v - cy;
      return dx * dx + dy * dy > r * r;
    }

    if (u < inset + rBig && v < inset + rBig) {
      return !cut(inset + rBig, inset + rBig, rBig);
    }
    if (u > 1 - inset - rBig && v < inset + rBig) {
      return !cut(1 - inset - rBig, inset + rBig, rBig);
    }
    if (u > 1 - inset - rBig && v > 1 - inset - rBig) {
      return !cut(1 - inset - rBig, 1 - inset - rBig, rBig);
    }
    if (u < inset + rTight && v > 1 - inset - rTight) {
      return !cut(inset + rTight, 1 - inset - rTight, rTight);
    }
    return true;
  }

  static List<int> _be32(int v) => <int>[
    (v >> 24) & 0xff,
    (v >> 16) & 0xff,
    (v >> 8) & 0xff,
    v & 0xff,
  ];

  static List<int> _chunk(String type, List<int> data) {
    final List<int> typeBytes = ascii.encode(type);
    return <int>[
      ..._be32(data.length),
      ...typeBytes,
      ...data,
      ..._be32(sukoonCrc32(<int>[...typeBytes, ...data])),
    ];
  }

  /// zlib stream of stored (uncompressed) DEFLATE blocks + Adler-32.
  static Uint8List _zlibStored(Uint8List data) {
    final BytesBuilder out = BytesBuilder()..add(const <int>[0x78, 0x01]);
    int pos = 0;
    while (true) {
      final int remaining = data.length - pos;
      final int block = math.min(remaining, 65535);
      final bool last = pos + block >= data.length;
      out.addByte(last ? 1 : 0);
      out.add(<int>[block & 0xff, (block >> 8) & 0xff]);
      final int nlen = (~block) & 0xffff;
      out.add(<int>[nlen & 0xff, (nlen >> 8) & 0xff]);
      out.add(Uint8List.sublistView(data, pos, pos + block));
      pos += block;
      if (last) break;
    }
    out.add(_be32(_adler32(data)));
    return out.toBytes();
  }

  static int _adler32(Uint8List data) {
    int a = 1;
    int b = 0;
    for (final int byte in data) {
      a = (a + byte) % 65521;
      b = (b + a) % 65521;
    }
    return (b << 16) | a;
  }

  /// Parses IHDR: (width, height) or null when not a PNG we accept.
  static (int, int)? pngSize(List<int> png) {
    if (png.length < 24) return null;
    const List<int> sig = <int>[137, 80, 78, 71, 13, 10, 26, 10];
    for (int i = 0; i < 8; i++) {
      if (png[i] != sig[i]) return null;
    }
    int be(int at) =>
        (png[at] << 24) |
        (png[at + 1] << 16) |
        (png[at + 2] << 8) |
        png[at + 3];
    if (ascii.decode(png.sublist(12, 16)) != 'IHDR') return null;
    return (be(16), be(20));
  }
}

// Project package -------------------------------------------------------------

/// A generated project as a deliverable: text files, PNG icons, ZIP.
@immutable
class SukoonProjectPackageV27 {
  const SukoonProjectPackageV27({
    required this.spec,
    required this.textFiles,
    required this.iconPngs,
    required this.zipBytes,
  });

  final SukoonProjectRecipeSpec spec;

  /// Path → text (pubspec pinned to v27.0.0).
  final Map<String, String> textFiles;

  /// Path → PNG bytes (mipmap folders + 512 store icon).
  final Map<String, Uint8List> iconPngs;

  /// The whole project as one ZIP archive.
  final Uint8List zipBytes;

  String get zipFileName => '${spec.dartPackageName}-sukoon-v27.zip';
  int get fileCount => textFiles.length + iconPngs.length;

  String get summaryAr =>
      'مشروع ${spec.appNameAr}: $fileCount ملف '
      '(${iconPngs.length} أيقونة PNG حقيقية)، '
      'ZIP حجمه ${(zipBytes.length / 1024).toStringAsFixed(0)} كيلوبايت، '
      'وسكون مثبّتة على $sukoonProjectZipV27GitRef.';
}

/// Generates the package from a v26 recipe spec.
class SukoonProjectPackagerV27 {
  const SukoonProjectPackagerV27._();

  static SukoonProjectPackageV27 generate(SukoonProjectRecipeSpec spec) {
    final SukoonGeneratedProject base =
        SukoonFlutterProjectGenerator.generateFrom(spec);
    final Map<String, String> files = <String, String>{
      for (final MapEntry<String, String> e in base.files.entries)
        e.key: e.value
            .replaceAll('v26.0.0', sukoonProjectZipV27GitRef)
            .replaceAll('26.0.0', sukoonProjectZipV27Version),
    };
    files['sukoon/BUILD_CHECK.md'] =
        '# فحص بناء المشروع المولّد\n\n'
        '1. فك الـZIP، وشغّل `flutter create .` مرة واحدة لمجلدات المنصة.\n'
        '2. `flutter pub get` ثم `flutter analyze` — لازم يعدي من غير أخطاء.\n'
        '3. الأيقونات PNG جاهزة في `android/app/src/main/res/mipmap-*/`.\n'
        '4. سكون مثبّتة على `$sukoonProjectZipV27GitRef` في pubspec.\n';
    final Map<String, Uint8List> icons = <String, Uint8List>{
      for (final int size in SukoonPngIcon.sizes)
        if (size < 512)
          'android/app/src/main/res/${SukoonPngIcon.mipmapFolder(size)}'
              '/ic_launcher.png': SukoonPngIcon.render(
            size,
          ),
      'store/icon-512.png': SukoonPngIcon.render(512),
    };
    final String root = spec.dartPackageName;
    final Uint8List zip = SukoonZipWriterV27.write(<SukoonZipEntryV27>[
      for (final MapEntry<String, String> e in files.entries)
        SukoonZipEntryV27.text('$root/${e.key}', e.value),
      for (final MapEntry<String, Uint8List> e in icons.entries)
        SukoonZipEntryV27(path: '$root/${e.key}', bytes: e.value),
    ]);
    return SukoonProjectPackageV27(
      spec: spec,
      textFiles: Map<String, String>.unmodifiable(files),
      iconPngs: Map<String, Uint8List>.unmodifiable(icons),
      zipBytes: zip,
    );
  }
}

// Structural build check --------------------------------------------------------

@immutable
class SukoonBuildCheckFinding {
  const SukoonBuildCheckFinding({
    required this.ok,
    required this.labelAr,
    required this.detailAr,
  });
  final bool ok;
  final String labelAr;
  final String detailAr;
}

@immutable
class SukoonBuildCheckReport {
  const SukoonBuildCheckReport({required this.findings});
  final List<SukoonBuildCheckFinding> findings;
  bool get passed => findings.every((f) => f.ok);
  int get passedCount => findings.where((f) => f.ok).length;
  String get summaryAr =>
      'فحص بنيوي: $passedCount من ${findings.length} عدّوا'
      '${passed ? ' — المشروع جاهز لـ flutter analyze' : ' — فيه بنود واقعة تحت'}';
}

/// Structural check of a generated package. Honest limit: this does
/// not compile Dart. `tool/check_generated_project.py` in the repo
/// extracts the ZIP and runs the real analyzer; see docs/V27.md.
class SukoonProjectBuildCheck {
  const SukoonProjectBuildCheck._();

  static SukoonBuildCheckReport check(SukoonProjectPackageV27 pkg) {
    final List<SukoonBuildCheckFinding> out = <SukoonBuildCheckFinding>[];
    void add(bool ok, String label, String detail) => out.add(
      SukoonBuildCheckFinding(ok: ok, labelAr: label, detailAr: detail),
    );

    const List<String> required = <String>[
      'pubspec.yaml',
      'lib/main.dart',
      'test/widget_test.dart',
      'analysis_options.yaml',
      'README.md',
      'sukoon/recipe.json',
      'sukoon/BUILD_CHECK.md',
    ];
    final List<String> missing = required
        .where((p) => !pkg.textFiles.containsKey(p))
        .toList();
    add(
      missing.isEmpty,
      'ملفات أساسية',
      missing.isEmpty
          ? '${required.length} ملفات موجودة'
          : 'ناقص: ${missing.join('، ')}',
    );

    final String pubspec = pkg.textFiles['pubspec.yaml'] ?? '';
    add(
      pubspec.contains('ref: $sukoonProjectZipV27GitRef'),
      'تثبيت إصدار سكون',
      pubspec.contains('ref: $sukoonProjectZipV27GitRef')
          ? 'pubspec مثبّتة على $sukoonProjectZipV27GitRef'
          : 'pubspec مش مثبّتة على $sukoonProjectZipV27GitRef',
    );
    add(
      !pubspec.contains('v26.0.0'),
      'مفيش بقايا v26',
      pubspec.contains('v26.0.0') ? 'لسه فيه مرجع v26' : 'كل المراجع v27',
    );

    final String main = pkg.textFiles['lib/main.dart'] ?? '';
    add(
      main.contains("import 'package:sukoon_ui/sukoon_ui.dart'") &&
          main.contains('void main()'),
      'نقطة دخول قابلة للتشغيل',
      'main.dart بيستورد سكون وفيه void main',
    );

    bool iconsOk = pkg.iconPngs.length == SukoonPngIcon.sizes.length;
    String iconDetail = '${pkg.iconPngs.length} أيقونات PNG';
    for (final MapEntry<String, Uint8List> e in pkg.iconPngs.entries) {
      final (int, int)? size = SukoonPngIcon.pngSize(e.value);
      if (size == null || size.$1 != size.$2) {
        iconsOk = false;
        iconDetail = '${e.key} مش PNG سليمة';
        break;
      }
    }
    add(iconsOk, 'أيقونات PNG حقيقية', iconDetail);

    final Map<String, Uint8List>? roundTrip = SukoonZipReaderV27.read(
      pkg.zipBytes,
    );
    add(
      roundTrip != null && roundTrip.length == pkg.fileCount,
      'ZIP يفتح ويرجع',
      roundTrip == null
          ? 'الـZIP ما اتقراش أو CRC واقع'
          : '${roundTrip.length} ملف جوه الـZIP وCRCs سليمة',
    );

    final bool noSecrets = !pkg.textFiles.values.any(
      (t) => t.contains('ghp_') || t.contains('sk-') || t.contains('AKIA'),
    );
    add(
      noSecrets,
      'مفيش أسرار متسربة',
      noSecrets ? 'لا توكنات ولا مفاتيح في الملفات' : 'فيه شكل سر في ملف',
    );
    return SukoonBuildCheckReport(
      findings: List<SukoonBuildCheckFinding>.unmodifiable(out),
    );
  }
}

/// Package + build-check panel (solid, ledger rows).
class SukoonProjectPackageCard extends StatelessWidget {
  const SukoonProjectPackageCard({
    super.key,
    required this.package,
    required this.report,
    this.onSaveZip,
  });
  final SukoonProjectPackageV27 package;
  final SukoonBuildCheckReport report;
  final VoidCallback? onSaveZip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadiusDirectional.only(
          topStart: const Radius.circular(28),
          topEnd: const Radius.circular(28),
          bottomStart: const Radius.circular(28),
          bottomEnd: const Radius.circular(8.4),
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
                'مشروع جاهز للتنزيل',
                style: _body(12.5, FontWeight.w700, _sage),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            package.zipFileName,
            style: const TextStyle(
              fontFamilyFallback: _fontFallback,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _ink,
              height: 1.35,
            ),
          ),
          Text(package.summaryAr, style: _body(14, FontWeight.w500, _muted)),
          const SizedBox(height: 8),
          for (int i = 0; i < report.findings.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: i == report.findings.length - 1
                    ? null
                    : const Border(bottom: BorderSide(color: _hairline)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 32,
                    child: Text(
                      report.findings[i].ok ? 'عدّى' : 'واقع',
                      style: _body(
                        12.5,
                        FontWeight.w800,
                        report.findings[i].ok ? _sage : _gold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          report.findings[i].labelAr,
                          style: _body(15, FontWeight.w700, _ink),
                        ),
                        Text(
                          report.findings[i].detailAr,
                          style: _body(13, FontWeight.w500, _muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(report.summaryAr, style: _body(14, FontWeight.w700, _sage)),
          if (onSaveZip != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onSaveZip,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'احفظ الـZIP',
                    style: _body(14, FontWeight.w800, _sage),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
