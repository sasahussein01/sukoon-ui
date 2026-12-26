import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_project_gen_v26.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_project_deflate_v28.dart';
import 'package:sukoon_ui/src/sukoon/v31/sukoon_templates_v31.dart';

// Sukoon UI v31 template tests: complete deterministic file
// sets for health / travel / food, exact integer math in the
// generated domain code strings, deflate ZIP round-trip with CRC
// verification, pre-publish v31 (layered on v30) catching planted
// secrets / stale refs / unlabelled samples, and the APK smoke
// model never claiming a built APK it did not build.

void main() {
  group('template catalogue', () {
    test('health + travel + food, pinned v31 ref, real kits', () {
      expect(SukoonAppTemplateV31.values, hasLength(3));
      expect(SukoonAppTemplateV31.byId('health'), SukoonAppTemplateV31.health);
      expect(SukoonAppTemplateV31.byId('travel'), SukoonAppTemplateV31.travel);
      expect(SukoonAppTemplateV31.byId('food'), SukoonAppTemplateV31.food);
      expect(SukoonAppTemplateV31.byId('store'), isNull);
      expect(sukoonTemplatesV31GitRef, 'v31.0.0');
      expect(sukoonTemplatesV31Version, '31.0.0');
      expect(SukoonAppTemplateV31.health.kit, SukoonProjectKit.health);
      expect(SukoonAppTemplateV31.travel.kit, SukoonProjectKit.travel);
      expect(SukoonAppTemplateV31.food.kit, SukoonProjectKit.food);
    });
  });

  group('generated file sets', () {
    for (final SukoonAppTemplateV31 template in SukoonAppTemplateV31.values) {
      test('${template.id}: complete runnable project, ~22 files', () {
        final SukoonTemplateProjectV31 project = SukoonTemplatesV31.generate(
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
        // Pubspec pinned to the exact v31 ref, no stale refs.
        final String pubspec = project.textFiles['pubspec.yaml']!;
        expect(pubspec, contains('ref: v31.0.0'));
        expect(pubspec, isNot(contains('v26.0.0')));
        expect(pubspec, isNot(contains('v30.0.0')));
        expect(pubspec, contains('name: ${project.spec.dartPackageName}'));
        // Arabic README: permissions, privacy, smoke honesty.
        final String readme = project.textFiles['README.md']!;
        expect(readme, contains('الأذونات وليه'));
        expect(readme, contains('سياسة الخصوصية'));
        expect(readme, contains('v31.0.0'));
        expect(readme, contains('flutter build apk --debug'));
        // Template metadata agrees with the pin.
        final Map<String, Object?> meta = jsonDecode(
          project.textFiles['sukoon/template.json']!,
        ) as Map<String, Object?>;
        expect(meta['template'], template.id);
        expect(meta['sukoonGitRef'], 'v31.0.0');
        expect(meta['domainFile'], template.domainFile);
        expect(project.summaryAr, contains('22 ملف'));
      });

      test('${template.id}: generated code uses real Sukoon APIs', () {
        final SukoonTemplateProjectV31 project = SukoonTemplatesV31.generate(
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
      });

      test('${template.id}: deterministic files and ZIP bytes', () {
        final SukoonTemplateProjectV31 a = SukoonTemplatesV31.generate(
          template,
        );
        final SukoonTemplateProjectV31 b = SukoonTemplatesV31.generate(
          template,
        );
        expect(a.textFiles, b.textFiles);
        expect(a.zipBytes, b.zipBytes);
        expect(a.zipFileName, endsWith('-sukoon-v31.zip'));
      });

      test('${template.id}: ZIP round-trips with CRC verification', () {
        final SukoonTemplateProjectV31 project = SukoonTemplatesV31.generate(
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
      final SukoonTemplateProjectV31 project = SukoonTemplatesV31.generateFood(
        spec: const SukoonProjectRecipeSpec(
          appNameAr: 'مطبخ البيت',
          appNameEn: 'Home Kitchen',
          packageId: 'com.example.kitchen',
          kits: <SukoonProjectKit>[SukoonProjectKit.food],
        ),
      );
      expect(project.textFiles['lib/main.dart'], contains('مطبخ البيت'));
      expect(project.zipFileName, contains('home_kitchen'));
      expect(project.fileCount, 22);
    });
  });

  group('exact math in generated domain code', () {
    test('health: integer permille, streak, doses in code + test', () {
      final SukoonTemplateProjectV31 project =
          SukoonTemplatesV31.generateHealth();
      final String domain = project.textFiles['lib/domain/health_domain.dart']!;
      expect(domain, contains('part * 1000 ~/ whole'));
      expect(domain, contains('steps: 7340'));
      expect(domain, contains('sleepMinutes: 440'));
      expect(domain, isNot(contains('double ')));
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(
        domainTest,
        contains('expect(HealthMath.stepsPermille(today), 734);'),
      );
      expect(
        domainTest,
        contains('expect(HealthMath.sleepPermille(today), 916);'),
      );
      expect(
        domainTest,
        contains('expect(HealthMath.averageSteps(week), 9497);'),
      );
      expect(domainTest, contains('expect(HealthMath.stepsStreak(week), 3);'));
      expect(
        domainTest,
        contains('expect(HealthMath.totalWaterMl(week), 15600);'),
      );
    });

    test('travel: piasters, shares sum 10000, exact split', () {
      final SukoonTemplateProjectV31 project =
          SukoonTemplatesV31.generateTravel();
      final String domain = project.textFiles['lib/domain/travel_domain.dart']!;
      expect(domain, contains('plannedPiasters: 1850000'));
      expect(domain, contains('spentPiasters: 125050'));
      expect(domain, contains('w * 10000 ~/ total'));
      expect(domain, isNot(contains('double ')));
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(
        domainTest,
        contains('expect(TravelMath.plannedTotal(lines), 4000000);'),
      );
      expect(
        domainTest,
        contains('expect(TravelMath.spentTotal(lines), 2375050);'),
      );
      expect(
        domainTest,
        contains('expect(shares, <int>[4625, 3000, 875, 1500]);'),
      );
      expect(
        domainTest,
        contains('expect(parts, <int>[1333334, 1333333, 1333333]);'),
      );
      expect(
        domainTest,
        contains(
          'expect(TravelMath.packingPermille(TravelSample.packing), 666);',
        ),
      );
    });

    test('food: integer piasters, exact cart totals, order steps', () {
      final SukoonTemplateProjectV31 project =
          SukoonTemplatesV31.generateFood();
      final String domain = project.textFiles['lib/domain/food_domain.dart']!;
      expect(domain, contains('pricePiasters: 14500'));
      expect(domain, contains('freeDeliveryThresholdPiasters = 40000'));
      expect(domain, contains('vatPercent = 14'));
      expect(domain, contains('(piasters * percent + 50) ~/ 100'));
      expect(domain, isNot(contains('double ')));
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      // 2×14500 + 2×4500 + 6000 = 44000; free delivery; VAT 6160.
      expect(domainTest, contains('expect(t.subtotalPiasters, 44000);'));
      expect(domainTest, contains('expect(t.vatPiasters, 6160);'));
      expect(domainTest, contains('expect(t.totalPiasters, 50160);'));
      expect(domainTest, contains("'501.60 ج.م'"));
      expect(domainTest, contains('expect(small.totalPiasters, 9770);'));
    });
  });

  group('pre-publish check v31', () {
    test('clean templates pass with a high score', () {
      for (final SukoonTemplateProjectV31 project
          in SukoonTemplatesV31.generateAll()) {
        final SukoonPrePublishReportV31 report = project.prePublish();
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
        expect(json['checkVersion'], '31.0.0');
        expect(json['score'], report.score);
      }
    });

    test('planted secrets are caught through the inherited layers', () {
      final SukoonTemplateProjectV31 project =
          SukoonTemplatesV31.generateHealth();
      final Map<String, String> dirty = <String, String>{
        ...project.textFiles,
        'lib/config.dart': "const String apiKey = 'abcd1234efgh5678';\n",
      };
      final SukoonPrePublishReportV31 report =
          SukoonPrePublishCheckV31.checkFiles(
            dirty,
            binaryPaths: project.iconPngs.keys,
          );
      expect(report.readyToPublish, isFalse);
      expect(report.errors, greaterThanOrEqualTo(1));
      expect(
        report.findings.any(
          (SukoonPublishFinding f) => f.id == 'secret-scan-v30',
        ),
        isTrue,
      );
    });

    test('v31 layer: stale v30 ref, vague domain, unlabelled sample', () {
      final SukoonTemplateProjectV31 project =
          SukoonTemplatesV31.generateTravel();
      final Map<String, String> stale = <String, String>{
        ...project.textFiles,
        'README.md': '${project.textFiles['README.md']}\nمثبتة على v30.0.0\n',
      };
      final SukoonPrePublishReportV31 staleReport =
          SukoonPrePublishCheckV31.checkFiles(
            stale,
            binaryPaths: project.iconPngs.keys,
          );
      expect(
        staleReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'stale-ref-v31',
        ),
        isTrue,
      );

      final Map<String, String> vague = <String, String>{
        ...project.textFiles,
        'lib/domain/travel_domain.dart':
            '// دومين من غير حسابات دقيقة\nclass Trip { const Trip(); }\n',
      };
      final SukoonPrePublishReportV31 vagueReport =
          SukoonPrePublishCheckV31.checkFiles(
            vague,
            binaryPaths: project.iconPngs.keys,
          );
      final Set<String> ids = vagueReport.extraFindings
          .map((SukoonPublishFinding f) => f.id)
          .toSet();
      expect(ids, contains('domain-exact-v31'));
      // Screens still label the sample, so that check stays quiet.
      expect(ids, isNot(contains('sample-labelled-v31')));

      final Map<String, String> unlabelled = <String, String>{
        for (final MapEntry<String, String> e in project.textFiles.entries)
          e.key: e.value.replaceAll('تجريبية', 'حقيقية'),
      };
      final SukoonPrePublishReportV31 unlabelledReport =
          SukoonPrePublishCheckV31.checkFiles(
            unlabelled,
            binaryPaths: project.iconPngs.keys,
          );
      expect(
        unlabelledReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'sample-labelled-v31',
        ),
        isTrue,
      );
    });

    test('moving ref is caught', () {
      final SukoonTemplateProjectV31 project =
          SukoonTemplatesV31.generateFood();
      final Map<String, String> unpinned = <String, String>{
        ...project.textFiles,
        'pubspec.yaml': project.textFiles['pubspec.yaml']!.replaceAll(
          'ref: v31.0.0',
          'ref: main',
        ),
      };
      final SukoonPrePublishReportV31 report =
          SukoonPrePublishCheckV31.checkFiles(
            unpinned,
            binaryPaths: project.iconPngs.keys,
          );
      expect(report.readyToPublish, isFalse);
      expect(
        report.findings.any(
          (SukoonPublishFinding f) => f.id == 'unpinned-ref-v30',
        ),
        isTrue,
      );
    });
  });

  group('APK smoke plan / result model', () {
    test('plan has the six stages with exact commands', () {
      final SukoonTemplateProjectV31 project =
          SukoonTemplatesV31.generateHealth();
      final SukoonApkSmokePlanV31 plan = project.smokePlan;
      expect(plan.steps, hasLength(6));
      expect(
        plan.steps.map((SukoonApkSmokeStepV31 s) => s.stage).toList(),
        SukoonApkSmokeStageV31.values,
      );
      expect(plan.steps.last.command, 'flutter build apk --debug');
      expect(plan.steps[1].command, contains('--project-name sukoon_health'));
      expect(plan.summaryAr, contains('مش إثبات'));
    });

    test('not-run and blocked results never claim a built APK', () {
      final SukoonApkSmokePlanV31 plan =
          SukoonTemplatesV31.generateTravel().smokePlan;
      final SukoonApkSmokeResultV31 notRun = SukoonApkSmokeResultV31.notRun(
        plan,
      );
      expect(notRun.apkBuilt, isFalse);
      expect(notRun.summaryAr, contains('مفيش APK مبني'));

      final List<SukoonApkSmokeStepV31> steps = <SukoonApkSmokeStepV31>[
        for (final SukoonApkSmokeStepV31 s in plan.steps)
          switch (s.stage) {
            SukoonApkSmokeStageV31.buildApk => s.copyWith(
              status: SukoonApkSmokeStatusV31.blocked,
              exitCode: 1,
              detailAr: 'Gradle: Connection refused (sandbox)',
            ),
            SukoonApkSmokeStageV31.analyze || SukoonApkSmokeStageV31.test =>
              s.copyWith(status: SukoonApkSmokeStatusV31.passed, exitCode: 0),
            _ => s.copyWith(status: SukoonApkSmokeStatusV31.passed),
          },
      ];
      final SukoonApkSmokeResultV31 blocked = SukoonApkSmokeResultV31(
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
      final SukoonApkSmokePlanV31 plan =
          SukoonTemplatesV31.generateFood().smokePlan;
      final SukoonApkSmokeResultV31 done = SukoonApkSmokeResultV31(
        templateId: plan.templateId,
        steps: <SukoonApkSmokeStepV31>[
          for (final SukoonApkSmokeStepV31 s in plan.steps)
            s.copyWith(status: SukoonApkSmokeStatusV31.passed, exitCode: 0),
        ],
      );
      expect(done.apkBuilt, isTrue);
      expect(done.summaryAr, contains('اتبنى فعلًا'));
    });
  });

  group('templates card', () {
    testWidgets('ledger lists the three templates with scores', (
      WidgetTester tester,
    ) async {
      final List<SukoonTemplateProjectV31> projects =
          SukoonTemplatesV31.generateAll();
      SukoonAppTemplateV31? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SukoonTemplatesCardV31(
            projects: projects,
            onTemplateTap: (SukoonAppTemplateV31 t) => tapped = t,
          ),
        ),
      );
      expect(find.textContaining('تطبيق صحة'), findsOneWidget);
      expect(find.textContaining('تطبيق سفر'), findsOneWidget);
      expect(find.textContaining('تطبيق أكل'), findsOneWidget);
      expect(find.textContaining('/100'), findsNWidgets(3));
      await tester.tap(find.textContaining('تطبيق سفر'));
      expect(tapped, SukoonAppTemplateV31.travel);
      expect(tester.takeException(), isNull);
    });
  });
}
