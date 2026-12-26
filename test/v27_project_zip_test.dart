// Sukoon UI v27 project package tests: real ZIP round-trip, real PNG
// icons (signature + IHDR sizes), pinned v27 ref, structural check.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  group('zip writer/reader', () {
    test('round-trips text + binary entries with CRCs', () {
      final Uint8List zip = SukoonZipWriterV27.write(<SukoonZipEntryV27>[
        SukoonZipEntryV27.text('app/pubspec.yaml', 'name: hedoo\n'),
        SukoonZipEntryV27(
          path: 'app/icon.png',
          bytes: SukoonPngIcon.render(48),
        ),
        SukoonZipEntryV27.text('app/ملف عربي.txt', 'محتوى عربي'),
      ]);
      // ZIP local header magic.
      expect(zip.sublist(0, 4), <int>[0x50, 0x4B, 0x03, 0x04]);
      final Map<String, Uint8List>? back = SukoonZipReaderV27.read(zip);
      expect(back, isNotNull);
      expect(back!.length, 3);
      expect(utf8.decode(back['app/pubspec.yaml']!), 'name: hedoo\n');
      expect(utf8.decode(back['app/ملف عربي.txt']!), 'محتوى عربي');
    });

    test('deterministic: same input, same bytes', () {
      List<SukoonZipEntryV27> entries() => <SukoonZipEntryV27>[
        SukoonZipEntryV27.text('a.txt', 'hello'),
      ];
      expect(
        SukoonZipWriterV27.write(entries()),
        SukoonZipWriterV27.write(entries()),
      );
    });

    test('corrupt archive returns null, never throws', () {
      final Uint8List zip = SukoonZipWriterV27.write(<SukoonZipEntryV27>[
        SukoonZipEntryV27.text('a.txt', 'hello world hello'),
      ]);
      final Uint8List broken = Uint8List.fromList(zip);
      broken[broken.length - 30] ^= 0xFF;
      // Either CRC or structure catches it; must not throw.
      expect(() => SukoonZipReaderV27.read(broken), returnsNormally);
      expect(SukoonZipReaderV27.read(<int>[1, 2, 3]), isNull);
      expect(SukoonZipReaderV27.read(const <int>[]), isNull);
    });

    test('crc32 matches known vector', () {
      expect(sukoonCrc32(utf8.encode('123456789')), 0xCBF43926);
    });
  });

  group('png icons', () {
    test('every size is a valid PNG with matching IHDR', () {
      for (final int size in SukoonPngIcon.sizes) {
        final Uint8List png = SukoonPngIcon.render(size);
        expect(png.sublist(0, 8), <int>[
          137,
          80,
          78,
          71,
          13,
          10,
          26,
          10,
        ], reason: 'size $size signature');
        expect(SukoonPngIcon.pngSize(png), (size, size));
        expect(png.length, greaterThan(100));
      }
    });

    test('non-png rejected by pngSize', () {
      expect(
        SukoonPngIcon.pngSize(utf8.encode('not a png at all.....')),
        isNull,
      );
    });
  });

  group('project package v27', () {
    SukoonProjectPackageV27 pkg() => SukoonProjectPackagerV27.generate(
      const SukoonProjectRecipeSpec(
        appNameAr: 'هدوء',
        appNameEn: 'Hedoo',
        packageId: 'com.example.hedoo',
        kits: <SukoonProjectKit>[
          SukoonProjectKit.music,
          SukoonProjectKit.health,
        ],
      ),
    );

    test('pins v27.0.0 everywhere, no v26 leftovers', () {
      final SukoonProjectPackageV27 p = pkg();
      expect(p.textFiles['pubspec.yaml'], contains('ref: v27.0.0'));
      for (final String text in p.textFiles.values) {
        expect(text, isNot(contains('v26.0.0')));
      }
      expect(p.zipFileName, 'hedoo-sukoon-v27.zip');
    });

    test('zip contains text files + 6 png icons under root folder', () {
      final SukoonProjectPackageV27 p = pkg();
      final Map<String, Uint8List>? back = SukoonZipReaderV27.read(p.zipBytes);
      expect(back, isNotNull);
      expect(back!.length, p.fileCount);
      expect(back.keys, contains('hedoo/pubspec.yaml'));
      expect(back.keys, contains('hedoo/lib/main.dart'));
      expect(back.keys, contains('hedoo/store/icon-512.png'));
      expect(
        back.keys.where((String k) => k.endsWith('ic_launcher.png')).length,
        5,
      );
      expect(SukoonPngIcon.pngSize(back['hedoo/store/icon-512.png']!), (
        512,
        512,
      ));
    });

    test('structural build check passes all findings', () {
      final SukoonBuildCheckReport report = SukoonProjectBuildCheck.check(
        pkg(),
      );
      expect(report.passed, isTrue, reason: report.summaryAr);
      expect(report.passedCount, report.findings.length);
      expect(report.findings.length, greaterThanOrEqualTo(6));
    });

    test('summary is specific Arabic with sizes', () {
      expect(pkg().summaryAr, contains('أيقونة PNG'));
      expect(pkg().summaryAr, contains('v27.0.0'));
    });
  });
}
