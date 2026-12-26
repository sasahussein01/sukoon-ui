// Sukoon UI v30 template tests: complete deterministic file
// sets for store / education / agent, exact integer math in the
// generated domain code strings, deflate ZIP round-trip with CRC
// verification, pre-publish v30 catching planted secrets /
// unpinned refs / slop hints, and the APK smoke model never
// claiming a built APK it did not build.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  group('template catalogue', () {
    test('store + education + agent, pinned v30 ref', () {
      expect(SukoonAppTemplateV30.values, hasLength(3));
      expect(SukoonAppTemplateV30.byId('store'), SukoonAppTemplateV30.store);
      expect(
        SukoonAppTemplateV30.byId('education'),
        SukoonAppTemplateV30.education,
      );
      expect(SukoonAppTemplateV30.byId('agent'), SukoonAppTemplateV30.agent);
      expect(SukoonAppTemplateV30.byId('nope'), isNull);
      expect(sukoonTemplatesV30GitRef, 'v30.0.0');
      expect(sukoonTemplatesV30Version, '30.0.0');
    });
  });

  group('generated file sets', () {
    for (final SukoonAppTemplateV30 template in SukoonAppTemplateV30.values) {
      test('${template.id}: complete runnable project, ~20 files', () {
        final SukoonTemplateProjectV30 project = SukoonTemplatesV30.generate(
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
        // Pubspec pinned to the exact v30 ref, no stale refs.
        final String pubspec = project.textFiles['pubspec.yaml']!;
        expect(pubspec, contains('ref: v30.0.0'));
        expect(pubspec, isNot(contains('v26.0.0')));
        expect(pubspec, isNot(contains('v29.0.0')));
        expect(pubspec, contains('name: ${project.spec.dartPackageName}'));
        // Arabic README: permissions, privacy, smoke honesty.
        final String readme = project.textFiles['README.md']!;
        expect(readme, contains('الأذونات وليه'));
        expect(readme, contains('سياسة الخصوصية'));
        expect(readme, contains('v30.0.0'));
        expect(readme, contains('flutter build apk --debug'));
        // Template metadata agrees with the pin.
        final Map<String, Object?> meta = jsonDecode(
          project.textFiles['sukoon/template.json']!,
        ) as Map<String, Object?>;
        expect(meta['template'], template.id);
        expect(meta['sukoonGitRef'], 'v30.0.0');
        expect(meta['domainFile'], template.domainFile);
      });

      test('${template.id}: generated code uses real Sukoon APIs', () {
        final SukoonTemplateProjectV30 project = SukoonTemplatesV30.generate(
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
        final SukoonTemplateProjectV30 a = SukoonTemplatesV30.generate(
          template,
        );
        final SukoonTemplateProjectV30 b = SukoonTemplatesV30.generate(
          template,
        );
        expect(a.textFiles, b.textFiles);
        expect(a.zipBytes, b.zipBytes);
        expect(a.zipFileName, endsWith('-sukoon-v30.zip'));
      });

      test('${template.id}: ZIP round-trips with CRC verification', () {
        final SukoonTemplateProjectV30 project = SukoonTemplatesV30.generate(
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
        // A flipped payload byte must fail CRC, not read silently.
        final Uint8List broken = Uint8List.fromList(project.zipBytes);
        broken[broken.length ~/ 2] ^= 0xFF;
        expect(SukoonDeflateZipReader.verify(broken).ok, isFalse);
      });
    }
  });

  group('exact math in generated domain code', () {
    test('store: integer piasters, exact totals in code + test', () {
      final SukoonTemplateProjectV30 project =
          SukoonTemplatesV30.generateStore();
      final String domain = project.textFiles['lib/domain/store_domain.dart']!;
      expect(domain, contains('pricePiasters: 24500'));
      expect(domain, contains('pricePiasters: 12950'));
      expect(domain, contains('discountThresholdPiasters = 50000'));
      expect(domain, contains('freeShippingThresholdPiasters = 100000'));
      expect(domain, contains('vatPercent = 14'));
      expect(domain, contains('(piasters * percent + 50) ~/ 100'));
      expect(domain, isNot(contains('double ')));
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      // 2×24500 + 12950 = 61950; −6195; +6000 ship; +7806 VAT.
      expect(domainTest, contains('expect(t.subtotalPiasters, 61950);'));
      expect(domainTest, contains('expect(t.discountPiasters, 6195);'));
      expect(domainTest, contains('expect(t.vatPiasters, 7806);'));
      expect(domainTest, contains('expect(t.totalPiasters, 69561);'));
      expect(domainTest, contains("'695.61 ج.م'"));
      expect(domainTest, contains('expect(big.totalPiasters, 123120);'));
    });

    test('education: integer permille progress in code + test', () {
      final SukoonTemplateProjectV30 project =
          SukoonTemplatesV30.generateEducation();
      final String domain =
          project.textFiles['lib/domain/education_domain.dart']!;
      expect(domain, contains('completedLessons * 1000 ~/ totalLessons'));
      expect(domain, contains('totalLessons: 24, completedLessons: 9'));
      expect(domain, contains('totalLessons: 30, completedLessons: 12'));
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      // 39/72 = 541 permille; remaining 33 lessons, 540 minutes.
      expect(
        domainTest,
        contains('expect(EducationProgress.totalLessons(courses), 72);'),
      );
      expect(domainTest, contains('overallPermille(courses), 541'));
      expect(domainTest, contains('remainingLessons(courses), 33'));
      expect(domainTest, contains('remainingMinutes(courses), 540'));
    });

    test('agent: tool ledger + composer math, key from env only', () {
      final SukoonTemplateProjectV30 project =
          SukoonTemplatesV30.generateAgent();
      final String domain = project.textFiles['lib/domain/agent_domain.dart']!;
      expect(domain, contains('durationMs: 420'));
      expect(domain, contains('static const int maxChars = 2000;'));
      expect(domain, contains('(charCount + 3) ~/ 4'));
      final String session =
          project.textFiles['lib/screens/session_screen.dart']!;
      expect(session, contains("String.fromEnvironment('AGENT_API_KEY')"));
      final String thread =
          project.textFiles['lib/screens/thread_screen.dart']!;
      expect(thread, contains('TextField('));
      expect(thread, contains('composer.canSend'));
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domainTest, contains('totalDurationMs(tools), 695'));
      expect(domainTest, contains('countOf(tools, ToolStatus.done), 2'));
    });
  });

  group('pre-publish check v30', () {
    test('clean templates pass with a high score', () {
      for (final SukoonTemplateProjectV30 project
          in SukoonTemplatesV30.generateAll()) {
        final SukoonPrePublishReportV30 report = project.prePublish();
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
        final Map<String, Object?> json = report.toJson();
        expect(json['checkVersion'], '30.0.0');
        expect(json['score'], report.score);
      }
    });

    test('planted secrets are caught (v26/v29/v30 shapes)', () {
      final SukoonTemplateProjectV30 project =
          SukoonTemplatesV30.generateAgent();
      final Map<String, String> dirty = <String, String>{
        ...project.textFiles,
        'lib/config.dart':
            "const String k = 'ghp_0123456789abcdefghij0123456789';\n"
            "const String apiKey = 'abcd1234efgh5678';\n",
        '.env': 'API_TOKEN=0123456789abcdef\n',
      };
      final SukoonPrePublishReportV30 report =
          SukoonPrePublishCheckV30.checkFiles(
            dirty,
            binaryPaths: project.iconPngs.keys,
          );
      expect(report.readyToPublish, isFalse);
      expect(report.errors, greaterThanOrEqualTo(3));
      expect(
        report.findings.any(
          (SukoonPublishFinding f) => f.id == 'secret-scan-v30',
        ),
        isTrue,
      );
      expect(report.score, lessThan(70));
    });

    test('unpinned / moving ref is caught', () {
      final SukoonTemplateProjectV30 project =
          SukoonTemplatesV30.generateStore();
      final Map<String, String> unpinned = <String, String>{
        ...project.textFiles,
        'pubspec.yaml': project.textFiles['pubspec.yaml']!.replaceAll(
          'ref: v30.0.0',
          'ref: main',
        ),
      };
      final SukoonPrePublishReportV30 report =
          SukoonPrePublishCheckV30.checkFiles(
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
      expect(
        report.findings.any((SukoonPublishFinding f) => f.id == 'ref-pinned'),
        isTrue,
      );
    });

    test('slop hints + float money + incompleteness are caught', () {
      final SukoonTemplateProjectV30 project =
          SukoonTemplatesV30.generateEducation();
      final Map<String, String> sloppy = <String, String>{
        ...project.textFiles,
        'lib/screens/courses_screen.dart':
            "import 'package:sukoon_ui/sukoon_ui.dart';\n"
            'const TextStyle s = TextStyle(letterSpacing: 2);\n'
            "const String title = 'عنوان عربي';\n"
            'Widget w() => ShaderMask(child: Text(title));\n'
            'double totalPrice = 9.99;\n',
      }..remove('test/domain_test.dart');
      final SukoonPrePublishReportV30 report =
          SukoonPrePublishCheckV30.checkFiles(
            sloppy,
            binaryPaths: project.iconPngs.keys,
          );
      final Set<String> ids = report.findings
          .map((SukoonPublishFinding f) => f.id)
          .toSet();
      expect(ids, contains('anti-slop-letter-spacing'));
      expect(ids, contains('anti-slop-gradient-text'));
      expect(ids, contains('money-float-v30'));
      expect(ids, contains('template-complete-v30'));
      expect(report.warnings, greaterThanOrEqualTo(4));
    });
  });

  group('APK smoke plan / result model', () {
    test('plan has the six stages with exact commands', () {
      final SukoonTemplateProjectV30 project =
          SukoonTemplatesV30.generateStore();
      final SukoonApkSmokePlanV30 plan = project.smokePlan;
      expect(plan.steps, hasLength(6));
      expect(
        plan.steps.map((SukoonApkSmokeStepV30 s) => s.stage).toList(),
        SukoonApkSmokeStageV30.values,
      );
      expect(plan.steps.last.command, 'flutter build apk --debug');
      expect(plan.steps[1].command, contains('--project-name sukoon_store'));
      expect(plan.summaryAr, contains('مش إثبات'));
    });

    test('not-run and blocked results never claim a built APK', () {
      final SukoonApkSmokePlanV30 plan =
          SukoonTemplatesV30.generateAgent().smokePlan;
      final SukoonApkSmokeResultV30 notRun = SukoonApkSmokeResultV30.notRun(
        plan,
      );
      expect(notRun.apkBuilt, isFalse);
      expect(notRun.summaryAr, contains('مفيش APK مبني'));

      final List<SukoonApkSmokeStepV30> steps = <SukoonApkSmokeStepV30>[
        for (final SukoonApkSmokeStepV30 s in plan.steps)
          switch (s.stage) {
            SukoonApkSmokeStageV30.buildApk => s.copyWith(
              status: SukoonApkSmokeStatusV30.blocked,
              exitCode: 1,
              detailAr: 'Gradle: Connection refused (sandbox)',
            ),
            SukoonApkSmokeStageV30.analyze || SukoonApkSmokeStageV30.test =>
              s.copyWith(status: SukoonApkSmokeStatusV30.passed, exitCode: 0),
            _ => s.copyWith(status: SukoonApkSmokeStatusV30.passed),
          },
      ];
      final SukoonApkSmokeResultV30 blocked = SukoonApkSmokeResultV30(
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
      final SukoonApkSmokePlanV30 plan =
          SukoonTemplatesV30.generateEducation().smokePlan;
      final SukoonApkSmokeResultV30 done = SukoonApkSmokeResultV30(
        templateId: plan.templateId,
        steps: <SukoonApkSmokeStepV30>[
          for (final SukoonApkSmokeStepV30 s in plan.steps)
            s.copyWith(status: SukoonApkSmokeStatusV30.passed, exitCode: 0),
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
      final List<SukoonTemplateProjectV30> projects =
          SukoonTemplatesV30.generateAll();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SukoonTemplatesCardV30(projects: projects)),
        ),
      );
      expect(find.textContaining('تطبيق متجر'), findsOneWidget);
      expect(find.textContaining('تطبيق تعليم'), findsOneWidget);
      expect(find.textContaining('تطبيق وكيل ذكاء'), findsOneWidget);
      expect(find.textContaining('/100'), findsNWidgets(3));
    });
  });
}
