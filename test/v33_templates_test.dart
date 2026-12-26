import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_project_gen_v26.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_project_deflate_v28.dart';
import 'package:sukoon_ui/src/sukoon/v33/sukoon_templates_v33.dart';

// Sukoon UI v33 template tests: complete deterministic file
// sets for news / sports / real-estate, exact integer math in
// the generated domain code strings, deflate ZIP round-trip with
// CRC verification, pre-publish v33 (layered on v32) catching
// planted secrets / stale refs / unlabelled samples, and the
// APK smoke model never claiming a built APK it did not build.

void main() {
  group('template catalogue', () {
    test('news + sports + real-estate, pinned v33 ref, honest kits', () {
      expect(SukoonAppTemplateV33.values, hasLength(3));
      expect(SukoonAppTemplateV33.byId('news'), SukoonAppTemplateV33.news);
      expect(SukoonAppTemplateV33.byId('sports'), SukoonAppTemplateV33.sports);
      expect(
        SukoonAppTemplateV33.byId('real-estate'),
        SukoonAppTemplateV33.realEstate,
      );
      expect(SukoonAppTemplateV33.byId('social'), isNull);
      expect(sukoonTemplatesV33GitRef, 'v33.0.0');
      expect(sukoonTemplatesV33Version, '33.0.0');
      // No v26 recipe kit honestly matches these domains.
      for (final SukoonAppTemplateV33 t in SukoonAppTemplateV33.values) {
        expect(t.kit, isNull, reason: t.id);
        expect(t.mediaSession, isFalse, reason: t.id);
        expect(t.screenFiles, hasLength(3), reason: t.id);
        expect(t.screenClasses, hasLength(3), reason: t.id);
      }
      expect(SukoonAppTemplateV33.news.appNameAr, 'سكون أخبار');
      expect(SukoonAppTemplateV33.sports.appNameAr, 'سكون رياضة');
      expect(SukoonAppTemplateV33.realEstate.appNameAr, 'سكون عقارات');
    });
  });

  group('generated file sets', () {
    for (final SukoonAppTemplateV33 template in SukoonAppTemplateV33.values) {
      test('${template.id}: complete runnable project, 22 files', () {
        final SukoonTemplateProjectV33 project = SukoonTemplatesV33.generate(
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
        // Pubspec pinned to the exact v33 ref, no stale refs.
        final String pubspec = project.textFiles['pubspec.yaml']!;
        expect(pubspec, contains('ref: v33.0.0'));
        expect(pubspec, isNot(contains('v26.0.0')));
        expect(pubspec, isNot(contains('v32.0.0')));
        expect(pubspec, contains('name: ${project.spec.dartPackageName}'));
        // Arabic README: permissions, privacy, smoke honesty.
        final String readme = project.textFiles['README.md']!;
        expect(readme, contains('الأذونات وليه'));
        expect(readme, contains('سياسة الخصوصية'));
        expect(readme, contains('v33.0.0'));
        expect(readme, contains('flutter build apk --debug'));
        // Template metadata agrees with the pin.
        final Map<String, Object?> meta = jsonDecode(
          project.textFiles['sukoon/template.json']!,
        ) as Map<String, Object?>;
        expect(meta['template'], template.id);
        expect(meta['sukoonVersion'], '33.0.0');
        expect(meta['sukoonGitRef'], 'v33.0.0');
        expect(meta['domainFile'], template.domainFile);
        expect(project.summaryAr, contains('22 ملف'));
      });

      test('${template.id}: generated code uses real Sukoon APIs', () {
        final SukoonTemplateProjectV33 project = SukoonTemplatesV33.generate(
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
        expect(allText, isNot(contains('v32.0.0')));
        expect(allText, isNot(contains('v26.0.0')));
      });

      test('${template.id}: deterministic files and ZIP bytes', () {
        final SukoonTemplateProjectV33 a = SukoonTemplatesV33.generate(
          template,
        );
        final SukoonTemplateProjectV33 b = SukoonTemplatesV33.generate(
          template,
        );
        expect(a.textFiles, b.textFiles);
        expect(a.zipBytes, b.zipBytes);
        expect(a.zipFileName, endsWith('-sukoon-v33.zip'));
      });

      test('${template.id}: ZIP round-trips with CRC verification', () {
        final SukoonTemplateProjectV33 project = SukoonTemplatesV33.generate(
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
      final SukoonTemplateProjectV33 project =
          SukoonTemplatesV33.generateRealEstate(
            spec: const SukoonProjectRecipeSpec(
              appNameAr: 'عقارات الحي',
              appNameEn: 'Home Estates',
              packageId: 'com.example.estates',
              kits: <SukoonProjectKit>[],
            ),
          );
      expect(project.textFiles['lib/main.dart'], contains('عقارات الحي'));
      expect(project.zipFileName, contains('home_estates'));
      expect(project.fileCount, 22);
    });
  });

  group('exact math in generated domain code', () {
    test('news: derived counts, permille progress, digest minutes', () {
      final SukoonTemplateProjectV33 project =
          SukoonTemplatesV33.generateNews();
      final String domain = project.textFiles['lib/domain/news_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('permille'));
      expect(domain, contains('تجريبية'));
      expect(domain, contains('غير مؤكد'));
      // The generated tests pin the exact arithmetic.
      expect(domainTest, contains('8301'));
      expect(domainTest, contains('48201'));
      expect(domainTest, contains('375'));
      expect(domainTest, contains('digestRemainingMinutes'));
    });

    test('sports: scores from events, standings, scorers', () {
      final SukoonTemplateProjectV33 project =
          SukoonTemplatesV33.generateSports();
      final String domain = project.textFiles['lib/domain/sports_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('ownGoal'));
      expect(domain, contains('goalDifference'));
      expect(domain, contains('تجريبية'));
      expect(domainTest, contains('finishedGoals'));
      expect(domainTest, contains('912001'));
      expect(domainTest, contains('pointsPermille'));
    });

    test('real-estate: piasters, metre remainder, integer mortgage', () {
      final SukoonTemplateProjectV33 project =
          SukoonTemplatesV33.generateRealEstate();
      final String domain =
          project.textFiles['lib/domain/real_estate_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('pricePiasters'));
      expect(domain, contains('pricePerSqmRemainderPiasters'));
      expect(domain, contains('monthlyPaymentPiasters'));
      expect(domain, contains('تجريبية'));
      // Exact monthly payment for the sample loan, pinned.
      expect(domainTest, contains('4221753'));
      expect(domainTest, contains('3344827'));
      expect(domainTest, contains('337'));
    });
  });

  group('pre-publish check v33', () {
    test('clean templates pass with a high score', () {
      for (final SukoonTemplateProjectV33 project
          in SukoonTemplatesV33.generateAll()) {
        final SukoonPrePublishReportV33 report = project.prePublish();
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
        expect(json['checkVersion'], '33.0.0');
        expect(json['score'], report.score);
      }
    });

    test('planted secrets are caught through the inherited layers', () {
      final SukoonTemplateProjectV33 project =
          SukoonTemplatesV33.generateNews();
      final Map<String, String> dirty = <String, String>{
        ...project.textFiles,
        'lib/config.dart': "const String apiKey = 'abcd1234efgh5678';\n",
      };
      final SukoonPrePublishReportV33 report =
          SukoonPrePublishCheckV33.checkFiles(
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

    test('v33 layer: stale v32 ref, vague domain, unlabelled sample', () {
      final SukoonTemplateProjectV33 project =
          SukoonTemplatesV33.generateSports();
      final Map<String, String> stale = <String, String>{
        ...project.textFiles,
        'README.md': '${project.textFiles['README.md']}\nمثبتة على v32.0.0\n',
      };
      final SukoonPrePublishReportV33 staleReport =
          SukoonPrePublishCheckV33.checkFiles(
            stale,
            binaryPaths: project.iconPngs.keys,
          );
      expect(
        staleReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'stale-ref-v33',
        ),
        isTrue,
      );

      final Map<String, String> vague = <String, String>{
        ...project.textFiles,
        'lib/domain/sports_domain.dart':
            '// دومين من غير حسابات دقيقة\nclass League { const League(); }\n',
      };
      final SukoonPrePublishReportV33 vagueReport =
          SukoonPrePublishCheckV33.checkFiles(
            vague,
            binaryPaths: project.iconPngs.keys,
          );
      final Set<String> ids = vagueReport.extraFindings
          .map((SukoonPublishFinding f) => f.id)
          .toSet();
      expect(ids, contains('domain-exact-v33'));
      // Screens still label the sample, so that check stays quiet.
      expect(ids, isNot(contains('sample-labelled-v33')));

      final Map<String, String> unlabelled = <String, String>{
        for (final MapEntry<String, String> e in project.textFiles.entries)
          e.key: e.value.replaceAll('تجريبية', 'حقيقية'),
      };
      final SukoonPrePublishReportV33 unlabelledReport =
          SukoonPrePublishCheckV33.checkFiles(
            unlabelled,
            binaryPaths: project.iconPngs.keys,
          );
      expect(
        unlabelledReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'sample-labelled-v33',
        ),
        isTrue,
      );
    });

    test('moving ref is caught', () {
      final SukoonTemplateProjectV33 project =
          SukoonTemplatesV33.generateRealEstate();
      final Map<String, String> unpinned = <String, String>{
        ...project.textFiles,
        'pubspec.yaml': project.textFiles['pubspec.yaml']!.replaceAll(
          'ref: v33.0.0',
          'ref: main',
        ),
      };
      final SukoonPrePublishReportV33 report =
          SukoonPrePublishCheckV33.checkFiles(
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
      final SukoonTemplateProjectV33 project =
          SukoonTemplatesV33.generateNews();
      final SukoonApkSmokePlanV33 plan = project.smokePlan;
      expect(plan.steps, hasLength(6));
      expect(
        plan.steps.map((SukoonApkSmokeStepV33 s) => s.stage).toList(),
        SukoonApkSmokeStageV33.values,
      );
      expect(plan.steps.last.command, 'flutter build apk --debug');
      expect(plan.steps[1].command, contains('--project-name sukoon_news'));
      expect(plan.summaryAr, contains('مش إثبات'));
    });

    test('not-run and blocked results never claim a built APK', () {
      final SukoonApkSmokePlanV33 plan =
          SukoonTemplatesV33.generateSports().smokePlan;
      final SukoonApkSmokeResultV33 notRun = SukoonApkSmokeResultV33.notRun(
        plan,
      );
      expect(notRun.apkBuilt, isFalse);
      expect(notRun.summaryAr, contains('مفيش APK مبني'));

      final List<SukoonApkSmokeStepV33> steps = <SukoonApkSmokeStepV33>[
        for (final SukoonApkSmokeStepV33 s in plan.steps)
          switch (s.stage) {
            SukoonApkSmokeStageV33.buildApk => s.copyWith(
              status: SukoonApkSmokeStatusV33.blocked,
              exitCode: 1,
              detailAr: 'Gradle: Connection refused (sandbox)',
            ),
            SukoonApkSmokeStageV33.analyze || SukoonApkSmokeStageV33.test =>
              s.copyWith(status: SukoonApkSmokeStatusV33.passed, exitCode: 0),
            _ => s.copyWith(status: SukoonApkSmokeStatusV33.passed),
          },
      ];
      final SukoonApkSmokeResultV33 blocked = SukoonApkSmokeResultV33(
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
      final SukoonApkSmokePlanV33 plan =
          SukoonTemplatesV33.generateRealEstate().smokePlan;
      final SukoonApkSmokeResultV33 done = SukoonApkSmokeResultV33(
        templateId: plan.templateId,
        steps: <SukoonApkSmokeStepV33>[
          for (final SukoonApkSmokeStepV33 s in plan.steps)
            s.copyWith(status: SukoonApkSmokeStatusV33.passed, exitCode: 0),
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
      final List<SukoonTemplateProjectV33> projects =
          SukoonTemplatesV33.generateAll();
      SukoonAppTemplateV33? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SukoonTemplatesCardV33(
            projects: projects,
            onTemplateTap: (SukoonAppTemplateV33 t) => tapped = t,
          ),
        ),
      );
      expect(find.textContaining('تطبيق أخبار'), findsOneWidget);
      expect(find.textContaining('تطبيق رياضة'), findsOneWidget);
      expect(find.textContaining('تطبيق عقارات'), findsOneWidget);
      expect(find.textContaining('/100'), findsNWidgets(3));
      await tester.tap(find.textContaining('تطبيق رياضة'));
      expect(tapped, SukoonAppTemplateV33.sports);
      expect(tester.takeException(), isNull);
    });
  });
}
