// Sukoon UI v29 project template tests: complete deterministic
// file sets for the music + wallet templates, generated code that
// references real Sukoon APIs, deflate ZIP round-trip with CRC
// verification, and the v29 pre-publish check catching a planted
// secret / anti-slop hints while passing the clean templates.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v29/sukoon_project_templates_v29.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  group('template catalogue', () {
    test('music + wallet templates with real kit widgets', () {
      expect(SukoonAppTemplateV29.values, hasLength(2));
      expect(SukoonAppTemplateV29.music.kitWidgetName, 'SukoonGlassMusicKit');
      expect(
        SukoonAppTemplateV29.wallet.kitWidgetName,
        'SukoonGlassBankingKit',
      );
      expect(SukoonAppTemplateV29.byId('music'), SukoonAppTemplateV29.music);
      expect(SukoonAppTemplateV29.byId('nope'), isNull);
      expect(sukoonProjectTemplatesV29GitRef, 'v29.0.0');
    });
  });

  group('generated file sets', () {
    for (final SukoonAppTemplateV29 template in SukoonAppTemplateV29.values) {
      test('${template.id}: complete runnable project files', () {
        final SukoonTemplateProjectV29 project =
            SukoonProjectTemplatesV29.generate(template);
        const List<String> required = <String>[
          'pubspec.yaml',
          'analysis_options.yaml',
          '.gitignore',
          'lib/main.dart',
          'lib/screens/home_screen.dart',
          'lib/screens/ledger_screen.dart',
          'lib/screens/settings_screen.dart',
          'test/widget_test.dart',
          'android/AndroidManifest.sukoon-patch.xml',
          'ios/Info.plist.sukoon-patch.xml',
          'sukoon/icon_spec.json',
          'sukoon/recipe.json',
          'sukoon/template.json',
          'README.md',
        ];
        for (final String path in required) {
          expect(project.textFiles, contains(path), reason: path);
          expect(project.textFiles[path], isNotEmpty, reason: path);
        }
        // Pubspec pinned to the exact v29 ref, no stale v26/v27 refs.
        final String pubspec = project.textFiles['pubspec.yaml']!;
        expect(pubspec, contains('ref: v29.0.0'));
        expect(pubspec, isNot(contains('v26.0.0')));
        expect(pubspec, contains('name: ${project.spec.dartPackageName}'));
        // Real PNG icons: 5 mipmaps + 512 store icon.
        expect(project.iconPngs, hasLength(6));
        expect(project.iconPngs.keys, contains('store/icon-512.png'));
        for (final Uint8List png in project.iconPngs.values) {
          expect(png.sublist(0, 8), <int>[137, 80, 78, 71, 13, 10, 26, 10]);
        }
        // Arabic README with permissions + privacy sections.
        final String readme = project.textFiles['README.md']!;
        expect(readme, contains('الأذونات وليه'));
        expect(readme, contains('سياسة الخصوصية'));
        expect(readme, contains('v29.0.0'));
        // Manifest snippet declares the template permissions.
        final String manifest =
            project.textFiles['android/AndroidManifest.sukoon-patch.xml']!;
        expect(manifest, contains('POST_NOTIFICATIONS'));
        if (template.mediaSession) {
          expect(manifest, contains('FOREGROUND_SERVICE_MEDIA_PLAYBACK'));
        }
      });

      test('${template.id}: generated code uses real Sukoon APIs', () {
        final SukoonTemplateProjectV29 project =
            SukoonProjectTemplatesV29.generate(template);
        final String main = project.textFiles['lib/main.dart']!;
        expect(main, contains("import 'package:sukoon_ui/sukoon_ui.dart';"));
        expect(main, contains('void main()'));
        expect(main, contains('SukoonApp('));
        expect(main, contains('preset: SukoonPreset.sukoon'));
        expect(main, contains('island: true'));
        final String home = project.textFiles['lib/screens/home_screen.dart']!;
        expect(home, contains('${template.kitWidgetName}()'));
        final String ledger =
            project.textFiles['lib/screens/ledger_screen.dart']!;
        expect(ledger, contains('SukoonEditorialHeader('));
        expect(ledger, contains('SukoonSpecimenRow('));
        // Anti-slop discipline in the generated code itself.
        final String allDart = project.textFiles.entries
            .where((MapEntry<String, String> e) => e.key.endsWith('.dart'))
            .map((MapEntry<String, String> e) => e.value)
            .join('\n');
        expect(allDart, isNot(contains('letterSpacing')));
        expect(allDart, isNot(contains('ShaderMask')));
        expect(allDart, isNot(contains('LinearGradient')));
        expect(allDart, contains('height: 1.8'));
      });

      test('${template.id}: deterministic files and ZIP bytes', () {
        final SukoonTemplateProjectV29 a = SukoonProjectTemplatesV29.generate(
          template,
        );
        final SukoonTemplateProjectV29 b = SukoonProjectTemplatesV29.generate(
          template,
        );
        expect(a.textFiles, b.textFiles);
        expect(a.zipBytes, b.zipBytes);
        expect(a.zipFileName, endsWith('-sukoon-v29.zip'));
      });

      test('${template.id}: ZIP round-trips with CRC verification', () {
        final SukoonTemplateProjectV29 project =
            SukoonProjectTemplatesV29.generate(template);
        expect(project.zipBytes.sublist(0, 4), <int>[0x50, 0x4B, 0x03, 0x04]);
        final SukoonZipVerifyReport verify = SukoonDeflateZipReader.verify(
          project.zipBytes,
        );
        expect(verify.ok, isTrue, reason: verify.summaryAr);
        expect(verify.entryCount, project.fileCount);
        expect(verify.deflatedCount, greaterThan(0));
        final Map<String, Uint8List>? back = SukoonDeflateZipReader.read(
          project.zipBytes,
        );
        expect(back, isNotNull);
        final String root = project.spec.dartPackageName;
        expect(
          utf8.decode(back!['$root/pubspec.yaml']!),
          project.textFiles['pubspec.yaml'],
        );
        expect(
          back['$root/store/icon-512.png'],
          project.iconPngs['store/icon-512.png'],
        );
        // A flipped payload byte must fail CRC, not read silently.
        final Uint8List broken = Uint8List.fromList(project.zipBytes);
        broken[broken.length ~/ 2] ^= 0xFF;
        expect(SukoonDeflateZipReader.verify(broken).ok, isFalse);
      });
    }

    test('custom spec renames the app, template keeps its screens', () {
      final SukoonTemplateProjectV29 project =
          SukoonProjectTemplatesV29.generateMusic(
            spec: const SukoonProjectRecipeSpec(
              appNameAr: 'نغمة',
              appNameEn: 'Naghma',
              packageId: 'com.naghma.app',
              kits: <SukoonProjectKit>[SukoonProjectKit.music],
              mediaSession: true,
            ),
          );
      expect(project.textFiles['pubspec.yaml'], contains('name: naghma'));
      expect(project.textFiles['lib/main.dart'], contains('NaghmaApp'));
      expect(
        project.textFiles['lib/screens/home_screen.dart'],
        contains('SukoonGlassMusicKit()'),
      );
    });
  });

  group('pre-publish check v29', () {
    test('clean templates pass with a high score', () {
      for (final SukoonTemplateProjectV29 project
          in SukoonProjectTemplatesV29.generateAll()) {
        final SukoonPrePublishReportV29 report = project.prePublish();
        expect(
          report.readyToPublish,
          isTrue,
          reason:
              '${project.template.id}: '
              '${report.findings.map((f) => f.titleAr).join('؛ ')}',
        );
        expect(report.errors, 0);
        expect(report.score, greaterThanOrEqualTo(95));
        expect(report.antiSlopFindings, isEmpty);
        expect(report.summaryAr, contains('${report.score}/100'));
      }
    });

    test('planted secrets are caught (v26 shapes + v29 shapes)', () {
      final SukoonTemplateProjectV29 project =
          SukoonProjectTemplatesV29.generateWallet();
      final Map<String, String> dirty = <String, String>{
        ...project.textFiles,
        'lib/config.dart':
            "const String k = 'ghp_0123456789abcdefghij0123456789';\n"
            "const String s = 'sk_live_0123456789abcdefghij';\n",
        '.env': 'API_TOKEN=0123456789abcdef\n',
      };
      final SukoonPrePublishReportV29 report =
          SukoonPrePublishCheckV29.checkFiles(
            dirty,
            binaryPaths: project.iconPngs.keys,
          );
      expect(report.readyToPublish, isFalse);
      expect(report.errors, greaterThanOrEqualTo(3));
      expect(
        report.findings.where(
          (SukoonPublishFinding f) => f.id.startsWith('secret-scan'),
        ),
        isNotEmpty,
      );
      expect(report.score, lessThan(70));
    });

    test('unpinned ref and missing icon files are caught', () {
      final SukoonTemplateProjectV29 project =
          SukoonProjectTemplatesV29.generateMusic();
      final Map<String, String> unpinned = <String, String>{
        ...project.textFiles,
        'pubspec.yaml': project.textFiles['pubspec.yaml']!.replaceAll(
          'ref: v29.0.0',
          'ref: main',
        ),
      };
      final SukoonPrePublishReportV29 report =
          SukoonPrePublishCheckV29.checkFiles(unpinned);
      expect(report.readyToPublish, isFalse);
      expect(
        report.findings.any((SukoonPublishFinding f) => f.id == 'ref-pinned'),
        isTrue,
      );
      // Text-only map: icon files unverified (info, not silent).
      expect(
        report.findings.any(
          (SukoonPublishFinding f) => f.id == 'icon-files-v29',
        ),
        isTrue,
      );
      // Binary paths present but mipmaps missing: error.
      final SukoonPrePublishReportV29 noIcons =
          SukoonPrePublishCheckV29.checkFiles(
            project.textFiles,
            binaryPaths: const <String>['store/icon-512.png'],
          );
      expect(
        noIcons.findings.any(
          (SukoonPublishFinding f) =>
              f.id == 'icon-files-v29' &&
              f.severity == SukoonPublishSeverity.error,
        ),
        isTrue,
      );
    });

    test('anti-slop code hints are caught', () {
      final SukoonTemplateProjectV29 project =
          SukoonProjectTemplatesV29.generateMusic();
      final Map<String, String> sloppy = <String, String>{
        ...project.textFiles,
        'lib/screens/home_screen.dart':
            "import 'package:sukoon_ui/sukoon_ui.dart';\n"
            'const TextStyle s = TextStyle(letterSpacing: 2);\n'
            "const String title = 'عنوان عربي';\n"
            'Widget w() => ShaderMask(child: Text(title));\n',
      };
      final SukoonPrePublishReportV29 report =
          SukoonPrePublishCheckV29.checkFiles(
            sloppy,
            binaryPaths: project.iconPngs.keys,
          );
      final Set<String> ids = report.antiSlopFindings
          .map((SukoonPublishFinding f) => f.id)
          .toSet();
      expect(ids, contains('anti-slop-letter-spacing'));
      expect(ids, contains('anti-slop-gradient-text'));
      expect(report.warnings, greaterThanOrEqualTo(2));
    });

    test('report JSON carries score + Arabic findings', () {
      final Map<String, Object?> json =
          SukoonProjectTemplatesV29.generateWallet().prePublish().toJson();
      expect(json['checkVersion'], '29.0.0');
      expect(json['readyToPublish'], isTrue);
      expect(json['score'], isA<int>());
      expect(json['summaryAr'], isA<String>());
    });
  });

  group('templates card', () {
    testWidgets('ledger lists both templates with scores', (
      WidgetTester tester,
    ) async {
      final List<SukoonTemplateProjectV29> projects =
          SukoonProjectTemplatesV29.generateAll();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SukoonProjectTemplatesCardV29(projects: projects),
          ),
        ),
      );
      expect(find.textContaining('تطبيق موسيقى'), findsOneWidget);
      expect(find.textContaining('تطبيق محفظة'), findsOneWidget);
      expect(find.textContaining('/100'), findsNWidgets(2));
    });
  });
}
