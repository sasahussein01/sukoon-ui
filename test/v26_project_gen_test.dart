// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/foundation/sukoon_presets.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_project_gen_v26.dart';

const SukoonProjectRecipeSpec _spec = SukoonProjectRecipeSpec(
  appNameAr: 'محفظتي الهادية',
  appNameEn: 'Calm Wallet',
  packageId: 'com.calmwallet.app',
  preset: SukoonPreset.onyxOlive,
  kits: <SukoonProjectKit>[SukoonProjectKit.banking, SukoonProjectKit.music],
);

void main() {
  group('SukoonFlutterProjectGenerator', () {
    final SukoonGeneratedProject project =
        SukoonFlutterProjectGenerator.generateFrom(_spec);

    test('generates the full project file map', () {
      expect(
        project.fileNames,
        containsAll(<String>[
          'pubspec.yaml',
          'analysis_options.yaml',
          '.gitignore',
          'lib/main.dart',
          'test/widget_test.dart',
          'android/AndroidManifest.sukoon-patch.xml',
          'ios/Info.plist.sukoon-patch.xml',
          'sukoon/icon_spec.json',
          'sukoon/recipe.json',
          'README.md',
        ]),
      );
      expect(project.totalBytes, greaterThan(0));
      expect(project.summaryAr, contains('محفظتي الهادية'));
    });

    test('pubspec pins sukoon_ui to the v26.0.0 git ref', () {
      final String pubspec = project.textFile('pubspec.yaml')!;
      expect(pubspec, contains('name: calm_wallet'));
      expect(pubspec, contains('sukoon_ui:'));
      expect(pubspec, contains('url: $sukoonProjectGenGitUrl'));
      expect(pubspec, contains('ref: v26.0.0'));
      expect(pubspec, contains('version: 1.0.0+1'));
    });

    test('main.dart is a runnable Sukoon app with the chosen kits', () {
      final String main = project.textFile('lib/main.dart')!;
      expect(main, contains("import 'package:sukoon_ui/sukoon_ui.dart';"));
      expect(main, contains('void main() => runApp(const CalmWalletApp());'));
      expect(main, contains('SukoonApp('));
      expect(main, contains('preset: SukoonPreset.onyxOlive'));
      expect(main, contains('island: true'));
      expect(main, contains('SukoonGlassBankingKit()'));
      expect(main, contains('SukoonGlassMusicKit()'));
      expect(main, contains('محفظتي الهادية'));
      // The generated code must never carry the pinned ref as a
      // moving branch or a leftover marker.
      expect(main, isNot(contains('TODO')));
    });

    test('README is Arabic setup with privacy + honest limits', () {
      final String readme = project.textFile('README.md')!;
      expect(readme, contains('flutter create'));
      expect(readme, contains('سياسة الخصوصية'));
      expect(readme, contains('v26.0.0'));
      expect(readme, contains('com.calmwallet.app'));
    });

    test('icon spec covers android + ios sizes', () {
      final String iconSpec = project.textFile('sukoon/icon_spec.json')!;
      for (final int size in <int>[48, 72, 96, 144, 192, 512, 1024]) {
        expect(iconSpec, contains('$size'), reason: 'missing $size');
      }
    });

    test('generation is deterministic and spec JSON round-trips', () {
      final SukoonGeneratedProject again =
          SukoonFlutterProjectGenerator.generateFrom(_spec);
      expect(again.files, project.files);
      final SukoonProjectRecipeSpec restored = SukoonProjectRecipeSpec.fromJson(
        _spec.toJson(),
      );
      expect(restored, _spec);
    });

    test('invalid recipes are refused', () {
      expect(
        () => SukoonFlutterProjectGenerator.generateFrom(
          _spec.copyWith(packageId: 'Not A Package'),
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonFlutterProjectGenerator.generateFrom(
          _spec.copyWith(version: 'v1'),
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonFlutterProjectGenerator.generateFrom(
          _spec.copyWith(
            kits: const <SukoonProjectKit>[
              SukoonProjectKit.music,
              SukoonProjectKit.music,
            ],
          ),
        ),
        throwsArgumentError,
      );
    });
  });

  group('SukoonPrePublishCheck', () {
    final SukoonGeneratedProject project =
        SukoonFlutterProjectGenerator.generateFrom(_spec);

    test('a clean generated project passes', () {
      final SukoonPrePublishReport report = SukoonPrePublishCheck.checkFiles(
        project.files,
      );
      expect(report.errors, 0, reason: report.summaryAr);
      expect(report.readyToPublish, isTrue);
      expect(report.score, greaterThanOrEqualTo(90));
      expect(report.summaryAr, contains('جاهز'));
    });

    test('flags TODO and placeholder leftovers with file + line', () {
      final Map<String, String> dirty = Map<String, String>.of(project.files);
      dirty['lib/main.dart'] =
          '${dirty['lib/main.dart']}\n// TODO: wire the real backend\n';
      final SukoonPrePublishReport report = SukoonPrePublishCheck.checkFiles(
        dirty,
      );
      final SukoonPublishFinding finding = report.findings.firstWhere(
        (SukoonPublishFinding f) => f.id == 'placeholder-scan',
      );
      expect(finding.file, 'lib/main.dart');
      expect(finding.line, isNotNull);
      expect(finding.fixAr, isNotEmpty);
      expect(report.score, lessThan(100));
    });

    test('flags leaked secrets as blocking errors', () {
      final Map<String, String> dirty = Map<String, String>.of(project.files);
      dirty['lib/main.dart'] =
          '${dirty['lib/main.dart']}\n'
          "const String k = 'ghp_0123456789abcdefghijklmnopqrstuv';\n";
      final SukoonPrePublishReport report = SukoonPrePublishCheck.checkFiles(
        dirty,
      );
      expect(report.readyToPublish, isFalse);
      expect(
        report.findings.any(
          (SukoonPublishFinding f) =>
              f.id == 'secret-scan' &&
              f.severity == SukoonPublishSeverity.error,
        ),
        isTrue,
      );
    });

    test('flags an unpinned sukoon ref', () {
      final Map<String, String> dirty = Map<String, String>.of(project.files);
      dirty['pubspec.yaml'] = dirty['pubspec.yaml']!.replaceAll(
        'ref: v26.0.0',
        'ref: main',
      );
      final SukoonPrePublishReport report = SukoonPrePublishCheck.checkFiles(
        dirty,
      );
      expect(
        report.findings.any(
          (SukoonPublishFinding f) =>
              f.id == 'ref-pinned' && f.severity == SukoonPublishSeverity.error,
        ),
        isTrue,
      );
    });

    test('flags unjustified sensitive permissions + missing privacy', () {
      final Map<String, String> dirty = Map<String, String>.of(project.files);
      dirty['android/AndroidManifest.sukoon-patch.xml'] =
          '${dirty['android/AndroidManifest.sukoon-patch.xml']}'
          '    <uses-permission android:name="android.permission.CAMERA" />\n';
      final SukoonPrePublishReport report = SukoonPrePublishCheck.checkFiles(
        dirty,
      );
      expect(
        report.findings.any(
          (SukoonPublishFinding f) =>
              f.id == 'manifest-permissions' &&
              f.severity == SukoonPublishSeverity.error,
        ),
        isTrue,
      );
      expect(
        report.findings.any(
          (SukoonPublishFinding f) =>
              f.id == 'privacy-strings' &&
              f.titleAr.contains('NSCameraUsageDescription'),
        ),
        isTrue,
      );
      // Justifying it clears the permission error (privacy remains).
      final SukoonPrePublishReport justified = SukoonPrePublishCheck.checkFiles(
        dirty,
        justifiedPermissions: const <String>{'android.permission.CAMERA'},
      );
      expect(
        justified.findings.any(
          (SukoonPublishFinding f) => f.id == 'manifest-permissions',
        ),
        isFalse,
      );
    });

    test('flags missing icon sizes and missing required files', () {
      final Map<String, String> dirty = Map<String, String>.of(project.files)
        ..remove('README.md');
      dirty['sukoon/icon_spec.json'] = '{"android": {"mipmap-mdpi": 48}}\n';
      final SukoonPrePublishReport report = SukoonPrePublishCheck.checkFiles(
        dirty,
      );
      expect(
        report.findings.any((SukoonPublishFinding f) => f.id == 'icon-sizes'),
        isTrue,
      );
      expect(
        report.findings.any(
          (SukoonPublishFinding f) => f.id == 'required-files',
        ),
        isTrue,
      );
      expect(report.readyToPublish, isFalse);
    });

    test('report JSON carries score + Arabic findings', () {
      final Map<String, Object?> json = SukoonPrePublishCheck.checkFiles(
        project.files,
      ).toJson();
      expect(json['readyToPublish'], isTrue);
      expect(json['score'], isA<int>());
      expect(json['summaryAr'], contains('الدرجة'));
    });
  });

  group('glass cards', () {
    testWidgets('project + pre-publish cards render', (tester) async {
      final SukoonGeneratedProject project =
          SukoonFlutterProjectGenerator.generateFrom(_spec);
      final SukoonPrePublishReport report = SukoonPrePublishCheck.checkFiles(
        project.files,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  SukoonProjectGenCard(project: project),
                  SukoonPrePublishCard(report: report),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining('مولّد المشروع'), findsOneWidget);
      expect(find.textContaining('فحص ما قبل النشر'), findsOneWidget);
      expect(find.text('${report.score}'), findsOneWidget);
      // Tapping a file row swaps the preview.
      await tester.tap(find.text('lib/main.dart'));
      await tester.pump();
      expect(find.textContaining('SukoonApp'), findsWidgets);
    });
  });
}
