import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_project_gen_v26.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_project_deflate_v28.dart';
import 'package:sukoon_ui/src/sukoon/v30/sukoon_templates_v30.dart';
import 'package:sukoon_ui/src/sukoon/v31/sukoon_templates_v31.dart';
import 'package:sukoon_ui/src/sukoon/v32/sukoon_templates_v32.dart';
import 'package:sukoon_ui/src/sukoon/v33/sukoon_templates_v33.dart';
import 'package:sukoon_ui/src/sukoon/v34/sukoon_templates_v34.dart';

// Sukoon UI v34 template tests: complete deterministic file
// sets for finance / productivity, exact integer math in the
// generated domain code strings (budget basis points summing
// to 10000, weighted completion permille), deflate ZIP
// round-trip with CRC verification, the twelve-kit map
// registry cross-checked against the real v30–v34 template
// catalogues (12/12), pre-publish v34 (layered on v33)
// catching planted secrets / stale refs / vague domains, and
// the APK smoke model never claiming a built APK it did not
// build.

void main() {
  group('template catalogue', () {
    test('finance + productivity, pinned v34 ref, honest kits', () {
      expect(SukoonAppTemplateV34.values, hasLength(2));
      expect(
        SukoonAppTemplateV34.byId('finance'),
        SukoonAppTemplateV34.finance,
      );
      expect(
        SukoonAppTemplateV34.byId('productivity'),
        SukoonAppTemplateV34.productivity,
      );
      expect(SukoonAppTemplateV34.byId('news'), isNull);
      expect(sukoonTemplatesV34GitRef, 'v34.0.0');
      expect(sukoonTemplatesV34Version, '34.0.0');
      // Finance honestly matches the banking recipe kit;
      // productivity has no v26 glass kit and claims none.
      expect(SukoonAppTemplateV34.finance.kit, SukoonProjectKit.banking);
      expect(SukoonAppTemplateV34.productivity.kit, isNull);
      for (final SukoonAppTemplateV34 t in SukoonAppTemplateV34.values) {
        expect(t.mediaSession, isFalse, reason: t.id);
        expect(t.screenFiles, hasLength(3), reason: t.id);
        expect(t.screenClasses, hasLength(3), reason: t.id);
      }
      expect(SukoonAppTemplateV34.finance.appNameAr, 'سكون مالية');
      expect(SukoonAppTemplateV34.productivity.appNameAr, 'سكون إنتاجية');
    });
  });

  group('twelve-kit map registry', () {
    test('12 kits, 12 templates, coverage stated exactly', () {
      expect(SukoonKitMapV34.entries, hasLength(12));
      expect(SukoonKitMapV34.totalKits, 12);
      expect(SukoonKitMapV34.templatedKits, 12);
      expect(SukoonKitMapV34.missingTemplates, isEmpty);
      expect(SukoonKitMapV34.isComplete, isTrue);
      expect(SukoonKitMapV34.coveragePermille, 1000);
      expect(SukoonKitMapV34.coverageLabel, '12/12');
      expect(SukoonKitMapV34.summaryAr, contains('12/12'));
      final Set<String> kitIds = SukoonKitMapV34.entries
          .map((SukoonKitMapEntryV34 e) => e.kitId)
          .toSet();
      expect(kitIds, hasLength(12));
      final Map<String, Object?> json = SukoonKitMapV34.toJson();
      expect(json['coverage'], '12/12');
      expect(json['isComplete'], isTrue);
      expect(json['entries'], hasLength(12));
    });

    test('finance + productivity are the v34 completions', () {
      final SukoonKitMapEntryV34 finance = SukoonKitMapV34.byKitId('finance')!;
      expect(finance.kitVersion, '31.0.0');
      expect(finance.templateId, 'finance');
      expect(finance.templateVersion, '34.0.0');
      expect(finance.completedInV34, isTrue);
      expect(finance.hasTemplate, isTrue);
      final SukoonKitMapEntryV34 productivity = SukoonKitMapV34.byKitId(
        'productivity',
      )!;
      expect(productivity.kitVersion, '31.0.0');
      expect(productivity.templateId, 'productivity');
      expect(productivity.templateVersion, '34.0.0');
      expect(productivity.completedInV34, isTrue);
      expect(SukoonKitMapV34.byKitId('wallet'), isNull);
      // Exactly two entries were completed by v34.
      expect(
        SukoonKitMapV34.entries
            .where((SukoonKitMapEntryV34 e) => e.completedInV34)
            .length,
        2,
      );
    });

    test('every registry template id exists in its real catalogue', () {
      // Cross-check against the shipped catalogues, not just
      // the registry's own claims.
      final Set<String> shippedTemplateIds = <String>{
        for (final SukoonAppTemplateV30 t in SukoonAppTemplateV30.values) t.id,
        for (final SukoonAppTemplateV31 t in SukoonAppTemplateV31.values) t.id,
        for (final SukoonAppTemplateV32 t in SukoonAppTemplateV32.values) t.id,
        for (final SukoonAppTemplateV33 t in SukoonAppTemplateV33.values) t.id,
        for (final SukoonAppTemplateV34 t in SukoonAppTemplateV34.values) t.id,
      };
      for (final SukoonKitMapEntryV34 e in SukoonKitMapV34.entries) {
        expect(
          shippedTemplateIds,
          contains(e.templateId),
          reason: '${e.kitId} -> ${e.templateId}',
        );
      }
      // The ten pre-v34 kit templates, by name.
      expect(
        shippedTemplateIds,
        containsAll(<String>[
          'education',
          'health',
          'travel',
          'food',
          'social',
          'commerce',
          'media',
          'news',
          'sports',
          'real-estate',
        ]),
      );
    });
  });

  group('generated file sets', () {
    for (final SukoonAppTemplateV34 template in SukoonAppTemplateV34.values) {
      test('${template.id}: complete runnable project, 22 files', () {
        final SukoonTemplateProjectV34 project = SukoonTemplatesV34.generate(
          template,
        );
        final List<String> required = <String>[
          'pubspec.yaml',
          'analysis_options.yaml',
          '.gitignore',
          'lib/main.dart',
          template.domainFile,
          ...template.screenFiles,
          'test/widget_test.dart',
          'test/domain_test.dart',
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
        // 16 text + 6 PNG icons = 22 files.
        expect(project.textFiles, hasLength(16));
        expect(project.iconPngs, hasLength(6));
        expect(project.fileCount, 22);
        expect(project.iconPngs.keys, contains('store/icon-512.png'));
        for (final Uint8List png in project.iconPngs.values) {
          expect(png.sublist(0, 8), <int>[137, 80, 78, 71, 13, 10, 26, 10]);
        }
        // Pubspec pinned to the exact v34 ref, no stale refs.
        final String pubspec = project.textFiles['pubspec.yaml']!;
        expect(pubspec, contains('ref: v34.0.0'));
        expect(pubspec, isNot(contains('v26.0.0')));
        expect(pubspec, isNot(contains('v33.0.0')));
        expect(pubspec, contains('name: ${project.spec.dartPackageName}'));
        // Arabic README: permissions, privacy, smoke honesty.
        final String readme = project.textFiles['README.md']!;
        expect(readme, contains('الأذونات وليه'));
        expect(readme, contains('سياسة الخصوصية'));
        expect(readme, contains('v34.0.0'));
        expect(readme, contains('12/12'));
        expect(readme, contains('flutter build apk --debug'));
        // Template metadata agrees with the pin and the map.
        final Map<String, Object?> meta = jsonDecode(
          project.textFiles['sukoon/template.json']!,
        ) as Map<String, Object?>;
        expect(meta['template'], template.id);
        expect(meta['sukoonVersion'], '34.0.0');
        expect(meta['sukoonGitRef'], 'v34.0.0');
        expect(meta['domainFile'], template.domainFile);
        expect(meta['kitMapCoverage'], '12/12');
        expect(project.summaryAr, contains('22 ملف'));
        expect(project.summaryAr, contains('12/12'));
      });

      test('${template.id}: generated code uses real Sukoon APIs', () {
        final SukoonTemplateProjectV34 project = SukoonTemplatesV34.generate(
          template,
        );
        final String main = project.textFiles['lib/main.dart']!;
        expect(main, contains("import 'package:sukoon_ui/sukoon_ui.dart';"));
        expect(main, contains('void main()'));
        expect(main, contains('SukoonApp('));
        expect(main, contains('preset: SukoonPreset.sukoon'));
        expect(main, contains('island: true'));
        for (int i = 0; i < 3; i++) {
          expect(main, contains('${template.screenClasses[i]}()'));
          final String screen = project.textFiles[template.screenFiles[i]]!;
          expect(screen, contains('SukoonEditorialHeader('));
          expect(screen, contains('SukoonSpecimenRow('));
          expect(
            screen,
            contains(
              "import '../domain/${template.domainFile.split('/').last}';",
            ),
          );
          expect(screen, contains('تجريبية'));
        }
        final String allDart = project.textFiles.entries
            .where((MapEntry<String, String> e) => e.key.endsWith('.dart'))
            .map((MapEntry<String, String> e) => e.value)
            .join('\n');
        expect(allDart, isNot(contains('letterSpacing')));
        expect(allDart, isNot(contains('ShaderMask')));
        expect(allDart, isNot(contains('LinearGradient')));
        expect(allDart, contains('height: 1.8'));
        // No stale version stamps anywhere in generated text.
        final String allText = project.textFiles.values.join('\n');
        expect(allText, isNot(contains('v33.0.0')));
        expect(allText, isNot(contains('v26.0.0')));
      });

      test('${template.id}: deterministic files and ZIP bytes', () {
        final SukoonTemplateProjectV34 a = SukoonTemplatesV34.generate(
          template,
        );
        final SukoonTemplateProjectV34 b = SukoonTemplatesV34.generate(
          template,
        );
        expect(a.textFiles, b.textFiles);
        expect(a.zipBytes, b.zipBytes);
        expect(a.zipFileName, endsWith('-sukoon-v34.zip'));
      });

      test('${template.id}: ZIP round-trips with CRC verification', () {
        final SukoonTemplateProjectV34 project = SukoonTemplatesV34.generate(
          template,
        );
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
          utf8.decode(back['$root/${template.domainFile}']!),
          project.textFiles[template.domainFile],
        );
        expect(
          back['$root/store/icon-512.png'],
          project.iconPngs['store/icon-512.png'],
        );
        final Uint8List broken = Uint8List.fromList(project.zipBytes);
        broken[broken.length ~/ 2] ^= 0xFF;
        expect(SukoonDeflateZipReader.verify(broken).ok, isFalse);
      });
    }

    test('custom spec renames the app, template keeps its screens', () {
      final SukoonTemplateProjectV34 project =
          SukoonTemplatesV34.generateProductivity(
            spec: const SukoonProjectRecipeSpec(
              appNameAr: 'مهام الحي',
              appNameEn: 'Home Tasks',
              packageId: 'com.example.tasks',
              kits: <SukoonProjectKit>[],
            ),
          );
      expect(project.textFiles['lib/main.dart'], contains('مهام الحي'));
      expect(project.zipFileName, contains('home_tasks'));
      expect(project.fileCount, 22);
    });
  });

  group('exact math in generated domain code', () {
    test('finance: piasters, basis points sum 10000, overspend', () {
      final SukoonTemplateProjectV34 project =
          SukoonTemplatesV34.generateFinance();
      final String domain =
          project.textFiles['lib/domain/finance_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('basisPointShares'));
      expect(domain, contains('10000'));
      expect(domain, contains('plannedPiasters'));
      expect(domain, contains('تجريبية'));
      // The generated tests pin the exact arithmetic: planned
      // shares and spent shares each sum to exactly 10000.
      expect(domainTest, contains('[3237, 2518, 899, 648, 540, 2158]'));
      expect(domainTest, contains('[3898, 1529, 460, 769, 745, 2599]'));
      expect(domainTest, contains('891300'));
      expect(domainTest, contains('1146'));
      expect(domainTest, contains('22000'));
    });

    test('productivity: weighted completion permille, focus', () {
      final SukoonTemplateProjectV34 project =
          SukoonTemplatesV34.generateProductivity();
      final String domain =
          project.textFiles['lib/domain/productivity_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('weightedCompletionPermille'));
      expect(domain, contains('permille'));
      expect(domain, contains('تجريبية'));
      // Weighted 333 vs by-count 375, focus 633 — pinned.
      expect(domainTest, contains('333'));
      expect(domainTest, contains('375'));
      expect(domainTest, contains('633'));
      expect(domainTest, contains('task-review'));
    });
  });

  group('pre-publish check v34', () {
    test('clean templates pass with a high score', () {
      for (final SukoonTemplateProjectV34 project
          in SukoonTemplatesV34.generateAll()) {
        final SukoonPrePublishReportV34 report = project.prePublish();
        expect(
          report.readyToPublish,
          isTrue,
          reason:
              '${project.template.id}: '
              '${report.findings.map((SukoonPublishFinding f) => f.titleAr).join('؛ ')}',
        );
        expect(report.errors, 0);
        expect(report.score, greaterThanOrEqualTo(95));
        expect(report.antiSlopFindings, isEmpty);
        expect(report.extraFindings, isEmpty);
        expect(report.summaryAr, contains('${report.score}/100'));
        final Map<String, Object?> json = report.toJson();
        expect(json['checkVersion'], '34.0.0');
        expect(json['kitMapCoverage'], '12/12');
        expect(json['score'], report.score);
      }
    });

    test('planted secrets are caught through the inherited layers', () {
      final SukoonTemplateProjectV34 project =
          SukoonTemplatesV34.generateFinance();
      final Map<String, String> dirty = <String, String>{
        ...project.textFiles,
        'lib/config.dart': "const String apiKey = 'abcd1234efgh5678';\n",
      };
      final SukoonPrePublishReportV34 report =
          SukoonPrePublishCheckV34.checkFiles(
            dirty,
            binaryPaths: project.iconPngs.keys,
          );
      expect(report.readyToPublish, isFalse);
      expect(report.errors, greaterThanOrEqualTo(1));
      expect(
        report.findings.any(
          (SukoonPublishFinding f) => f.id.startsWith('secret-scan'),
        ),
        isTrue,
      );
    });

    test('v34 layer: stale v33 ref, vague domains, undeclared map', () {
      final SukoonTemplateProjectV34 finance =
          SukoonTemplatesV34.generateFinance();
      final Map<String, String> stale = <String, String>{
        ...finance.textFiles,
        'README.md': '${finance.textFiles['README.md']}\nمثبتة على v33.0.0\n',
      };
      final SukoonPrePublishReportV34 staleReport =
          SukoonPrePublishCheckV34.checkFiles(
            stale,
            binaryPaths: finance.iconPngs.keys,
          );
      expect(
        staleReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'stale-ref-v34',
        ),
        isTrue,
      );

      final Map<String, String> vagueFinance = <String, String>{
        ...finance.textFiles,
        'lib/domain/finance_domain.dart':
            '// دومين مالية من غير قاعدة حصص\n'
            'class Budget { const Budget(); }\n',
      };
      final SukoonPrePublishReportV34 vagueFinanceReport =
          SukoonPrePublishCheckV34.checkFiles(
            vagueFinance,
            binaryPaths: finance.iconPngs.keys,
          );
      expect(
        vagueFinanceReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'finance-basis-points-v34',
        ),
        isTrue,
      );

      final SukoonTemplateProjectV34 productivity =
          SukoonTemplatesV34.generateProductivity();
      final Map<String, String> vagueProductivity = <String, String>{
        ...productivity.textFiles,
        'lib/domain/productivity_domain.dart':
            '// دومين إنتاجية بالعدد بس\n'
            'class Board { const Board(); }\n',
      };
      final SukoonPrePublishReportV34 vagueProductivityReport =
          SukoonPrePublishCheckV34.checkFiles(
            vagueProductivity,
            binaryPaths: productivity.iconPngs.keys,
          );
      expect(
        vagueProductivityReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'productivity-weighted-v34',
        ),
        isTrue,
      );

      final Map<String, String> undeclared = <String, String>{
        ...finance.textFiles,
        'sukoon/template.json': finance.textFiles['sukoon/template.json']!
            .replaceAll('12/12', '10/12'),
      };
      final SukoonPrePublishReportV34 undeclaredReport =
          SukoonPrePublishCheckV34.checkFiles(
            undeclared,
            binaryPaths: finance.iconPngs.keys,
          );
      expect(
        undeclaredReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'kit-map-v34',
        ),
        isTrue,
      );
    });

    test('moving ref is caught', () {
      final SukoonTemplateProjectV34 project =
          SukoonTemplatesV34.generateProductivity();
      final Map<String, String> unpinned = <String, String>{
        ...project.textFiles,
        'pubspec.yaml': project.textFiles['pubspec.yaml']!.replaceAll(
          'ref: v34.0.0',
          'ref: main',
        ),
      };
      final SukoonPrePublishReportV34 report =
          SukoonPrePublishCheckV34.checkFiles(
            unpinned,
            binaryPaths: project.iconPngs.keys,
          );
      expect(report.readyToPublish, isFalse);
      expect(
        report.findings.any(
          (SukoonPublishFinding f) => f.id.startsWith('unpinned-ref'),
        ),
        isTrue,
      );
    });
  });

  group('APK smoke plan / result model', () {
    test('plan has the six stages with exact commands', () {
      final SukoonTemplateProjectV34 project =
          SukoonTemplatesV34.generateFinance();
      final SukoonApkSmokePlanV34 plan = project.smokePlan;
      expect(plan.steps, hasLength(6));
      expect(
        plan.steps.map((SukoonApkSmokeStepV34 s) => s.stage).toList(),
        SukoonApkSmokeStageV34.values,
      );
      expect(plan.steps.last.command, 'flutter build apk --debug');
      expect(plan.steps[1].command, contains('--project-name sukoon_finance'));
      expect(plan.summaryAr, contains('مش إثبات'));
    });

    test('not-run and blocked results never claim a built APK', () {
      final SukoonApkSmokePlanV34 plan =
          SukoonTemplatesV34.generateProductivity().smokePlan;
      final SukoonApkSmokeResultV34 notRun = SukoonApkSmokeResultV34.notRun(
        plan,
      );
      expect(notRun.apkBuilt, isFalse);
      expect(notRun.summaryAr, contains('مفيش APK مبني'));

      final List<SukoonApkSmokeStepV34> steps = <SukoonApkSmokeStepV34>[
        for (final SukoonApkSmokeStepV34 s in plan.steps)
          switch (s.stage) {
            SukoonApkSmokeStageV34.buildApk => s.copyWith(
              status: SukoonApkSmokeStatusV34.blocked,
              exitCode: 1,
              detailAr: 'Gradle: Connection refused (sandbox)',
            ),
            SukoonApkSmokeStageV34.analyze || SukoonApkSmokeStageV34.test =>
              s.copyWith(status: SukoonApkSmokeStatusV34.passed, exitCode: 0),
            _ => s.copyWith(status: SukoonApkSmokeStatusV34.passed),
          },
      ];
      final SukoonApkSmokeResultV34 blocked = SukoonApkSmokeResultV34(
        templateId: plan.templateId,
        steps: steps,
      );
      expect(blocked.apkBuilt, isFalse);
      expect(blocked.analyzePassed, isTrue);
      expect(blocked.testsPassed, isTrue);
      expect(blocked.summaryAr, contains('اتحجب'));
      expect(blocked.summaryAr, contains('Connection refused'));
      expect(blocked.toJson()['apkBuilt'], isFalse);
    });

    test('apkBuilt only when the build step passed', () {
      final SukoonApkSmokePlanV34 plan =
          SukoonTemplatesV34.generateFinance().smokePlan;
      final SukoonApkSmokeResultV34 done = SukoonApkSmokeResultV34(
        templateId: plan.templateId,
        steps: <SukoonApkSmokeStepV34>[
          for (final SukoonApkSmokeStepV34 s in plan.steps)
            s.copyWith(status: SukoonApkSmokeStatusV34.passed, exitCode: 0),
        ],
      );
      expect(done.apkBuilt, isTrue);
      expect(done.summaryAr, contains('اتبنى فعلًا'));
    });
  });

  group('ledger cards', () {
    testWidgets('templates card lists both templates with scores', (
      WidgetTester tester,
    ) async {
      final List<SukoonTemplateProjectV34> projects =
          SukoonTemplatesV34.generateAll();
      SukoonAppTemplateV34? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SukoonTemplatesCardV34(
            projects: projects,
            onTemplateTap: (SukoonAppTemplateV34 t) => tapped = t,
          ),
        ),
      );
      expect(find.textContaining('تطبيق مالية'), findsOneWidget);
      expect(find.textContaining('تطبيق إنتاجية'), findsOneWidget);
      expect(find.textContaining('12/12'), findsWidgets);
      expect(find.textContaining('/100'), findsNWidgets(2));
      await tester.tap(find.textContaining('تطبيق إنتاجية'));
      expect(tapped, SukoonAppTemplateV34.productivity);
      expect(tester.takeException(), isNull);
    });

    testWidgets('kit map card lists all twelve kits as templated', (
      WidgetTester tester,
    ) async {
      SukoonKitMapEntryV34? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            child: SukoonKitMapCardV34(
              onEntryTap: (SukoonKitMapEntryV34 e) => tapped = e,
            ),
          ),
        ),
      );
      expect(find.textContaining('خريطة الكيتس 12/12'), findsOneWidget);
      expect(find.text('قالب كامل'), findsNWidgets(12));
      expect(find.text('ناقص'), findsNothing);
      expect(find.textContaining('اكتملت الخريطة بيه'), findsNWidgets(2));
      await tester.ensureVisible(find.text('المالية'));
      await tester.tap(find.text('المالية'));
      expect(tapped?.kitId, 'finance');
      expect(tester.takeException(), isNull);
    });
  });
}
