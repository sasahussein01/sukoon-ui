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
import 'package:sukoon_ui/src/sukoon/v35/sukoon_templates_v35.dart';

// Sukoon UI v35 template tests: complete deterministic file
// sets for local AI / privacy / offline, exact integer math
// in the generated domain code strings (speed basis honesty,
// basis-point shares summing to 10000, a request state
// machine, a whole-second backoff schedule), deflate ZIP
// round-trip with CRC verification, the fifteen-kit map
// registry cross-checked against the real v30–v35 template
// catalogues (15/15, previous 12/12 stated), pre-publish v35
// (layered on v34) catching planted secrets / stale refs /
// vague domains, and the APK smoke model never claiming a
// built APK it did not build.

void main() {
  group('template catalogue', () {
    test('local-ai + privacy + offline, pinned v35 ref, honest kits', () {
      expect(SukoonAppTemplateV35.values, hasLength(3));
      expect(
        SukoonAppTemplateV35.byId('local-ai'),
        SukoonAppTemplateV35.localAi,
      );
      expect(
        SukoonAppTemplateV35.byId('privacy'),
        SukoonAppTemplateV35.privacy,
      );
      expect(
        SukoonAppTemplateV35.byId('offline'),
        SukoonAppTemplateV35.offline,
      );
      expect(SukoonAppTemplateV35.byId('finance'), isNull);
      expect(sukoonTemplatesV35GitRef, 'v35.0.0');
      expect(sukoonTemplatesV35Version, '35.0.0');
      // No v26 glass kit honestly matches these domains.
      for (final SukoonAppTemplateV35 t in SukoonAppTemplateV35.values) {
        expect(t.kit, isNull, reason: t.id);
        expect(t.kitId, t.id, reason: t.id);
        expect(t.mediaSession, isFalse, reason: t.id);
        expect(t.screenFiles, hasLength(3), reason: t.id);
        expect(t.screenClasses, hasLength(3), reason: t.id);
        expect(t.recipe.kits, isEmpty, reason: t.id);
      }
      expect(SukoonAppTemplateV35.localAi.appNameAr, 'سكون ذكاء محلي');
      expect(SukoonAppTemplateV35.privacy.appNameAr, 'سكون خصوصية');
      expect(SukoonAppTemplateV35.offline.appNameAr, 'سكون دون اتصال');
    });
  });

  group('fifteen-kit map registry', () {
    test('15 kits, 15 templates, coverage stated exactly', () {
      expect(SukoonKitMapV35.entries, hasLength(15));
      expect(SukoonKitMapV35.totalKits, 15);
      expect(SukoonKitMapV35.templatedKits, 15);
      expect(SukoonKitMapV35.missingTemplates, isEmpty);
      expect(SukoonKitMapV35.isComplete, isTrue);
      expect(SukoonKitMapV35.coveragePermille, 1000);
      expect(SukoonKitMapV35.coverageLabel, '15/15');
      expect(SukoonKitMapV35.previousCoverageLabel, '12/12');
      expect(SukoonKitMapV35.summaryAr, contains('15/15'));
      expect(SukoonKitMapV35.summaryAr, contains('12/12'));
      final Set<String> kitIds = SukoonKitMapV35.entries
          .map((SukoonKitMapEntryV35 e) => e.kitId)
          .toSet();
      expect(kitIds, hasLength(15));
      final Map<String, Object?> json = SukoonKitMapV35.toJson();
      expect(json['coverage'], '15/15');
      expect(json['previousCoverage'], '12/12');
      expect(json['isComplete'], isTrue);
      expect(json['entries'], hasLength(15));
    });

    test('first twelve rows reuse the v34 registry exactly', () {
      for (int i = 0; i < SukoonKitMapV34.entries.length; i++) {
        final SukoonKitMapEntryV34 old = SukoonKitMapV34.entries[i];
        final SukoonKitMapEntryV35 row = SukoonKitMapV35.entries[i];
        expect(row.kitId, old.kitId, reason: old.kitId);
        expect(row.labelAr, old.labelAr, reason: old.kitId);
        expect(row.kitVersion, old.kitVersion, reason: old.kitId);
        expect(row.templateId, old.templateId, reason: old.kitId);
        expect(row.templateVersion, old.templateVersion, reason: old.kitId);
        expect(row.addedInV35, isFalse, reason: old.kitId);
      }
    });

    test('the three v35 kits arrive with their templates', () {
      for (final String kitId in <String>['local-ai', 'privacy', 'offline']) {
        final SukoonKitMapEntryV35 entry = SukoonKitMapV35.byKitId(kitId)!;
        expect(entry.kitVersion, '35.0.0', reason: kitId);
        expect(entry.templateId, kitId, reason: kitId);
        expect(entry.templateVersion, '35.0.0', reason: kitId);
        expect(entry.addedInV35, isTrue, reason: kitId);
        expect(entry.hasTemplate, isTrue, reason: kitId);
      }
      expect(SukoonKitMapV35.byKitId('wallet'), isNull);
      expect(
        SukoonKitMapV35.entries
            .where((SukoonKitMapEntryV35 e) => e.addedInV35)
            .length,
        3,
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
        for (final SukoonAppTemplateV35 t in SukoonAppTemplateV35.values) t.id,
      };
      for (final SukoonKitMapEntryV35 e in SukoonKitMapV35.entries) {
        expect(
          shippedTemplateIds,
          contains(e.templateId),
          reason: '${e.kitId} -> ${e.templateId}',
        );
      }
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
          'finance',
          'productivity',
          'local-ai',
          'privacy',
          'offline',
        ]),
      );
    });
  });

  group('generated file sets', () {
    for (final SukoonAppTemplateV35 template in SukoonAppTemplateV35.values) {
      test('${template.id}: complete runnable project, 22 files', () {
        final SukoonTemplateProjectV35 project = SukoonTemplatesV35.generate(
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
        // Pubspec pinned to the exact v35 ref, no stale refs.
        final String pubspec = project.textFiles['pubspec.yaml']!;
        expect(pubspec, contains('ref: v35.0.0'));
        expect(pubspec, isNot(contains('v26.0.0')));
        expect(pubspec, isNot(contains('v34.0.0')));
        expect(pubspec, contains('name: ${project.spec.dartPackageName}'));
        // Arabic README: permissions, privacy, smoke honesty.
        final String readme = project.textFiles['README.md']!;
        expect(readme, contains('الأذونات وليه'));
        expect(readme, contains('سياسة الخصوصية'));
        expect(readme, contains('v35.0.0'));
        expect(readme, contains('15/15'));
        expect(readme, contains('12/12'));
        expect(readme, contains('flutter build apk --debug'));
        // Template metadata agrees with the pin and the map.
        final Map<String, Object?> meta = jsonDecode(
          project.textFiles['sukoon/template.json']!,
        ) as Map<String, Object?>;
        expect(meta['template'], template.id);
        expect(meta['kitId'], template.kitId);
        expect(meta['sukoonVersion'], '35.0.0');
        expect(meta['sukoonGitRef'], 'v35.0.0');
        expect(meta['domainFile'], template.domainFile);
        expect(meta['kitMapCoverage'], '15/15');
        expect(meta['previousKitMapCoverage'], '12/12');
        expect(project.summaryAr, contains('22 ملف'));
        expect(project.summaryAr, contains('15/15'));
      });

      test('${template.id}: generated code uses real Sukoon APIs', () {
        final SukoonTemplateProjectV35 project = SukoonTemplatesV35.generate(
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
        expect(allText, isNot(contains('v34.0.0')));
        expect(allText, isNot(contains('v33.0.0')));
        expect(allText, isNot(contains('v26.0.0')));
      });

      test('${template.id}: deterministic files and ZIP bytes', () {
        final SukoonTemplateProjectV35 a = SukoonTemplatesV35.generate(
          template,
        );
        final SukoonTemplateProjectV35 b = SukoonTemplatesV35.generate(
          template,
        );
        expect(a.textFiles, b.textFiles);
        expect(a.zipBytes, b.zipBytes);
        expect(a.zipFileName, endsWith('-sukoon-v35.zip'));
      });

      test('${template.id}: ZIP round-trips with CRC verification', () {
        final SukoonTemplateProjectV35 project = SukoonTemplatesV35.generate(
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
      final SukoonTemplateProjectV35 project =
          SukoonTemplatesV35.generatePrivacy(
            spec: const SukoonProjectRecipeSpec(
              appNameAr: 'خصوصية الحي',
              appNameEn: 'Home Privacy',
              packageId: 'com.example.privacy',
              kits: <SukoonProjectKit>[],
            ),
          );
      expect(project.textFiles['lib/main.dart'], contains('خصوصية الحي'));
      expect(project.zipFileName, contains('home_privacy'));
      expect(project.fileCount, 22);
    });
  });

  group('exact math in generated domain code', () {
    test('local AI: whole megabytes, speed basis, measured history', () {
      final SukoonTemplateProjectV35 project =
          SukoonTemplatesV35.generateLocalAi();
      final String domain =
          project.textFiles['lib/domain/local_ai_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('speedBasis'));
      expect(domain, contains('measuredTokensPerSecond'));
      expect(domain, contains('permille'));
      expect(domain, contains('تجريبية'));
      // The generated tests pin the exact arithmetic.
      expect(domainTest, contains('10604'));
      expect(domainTest, contains('5782'));
      expect(domainTest, contains('3798'));
      expect(domainTest, contains('705'));
      expect(domainTest, contains('مش معروفة'));
    });

    test('privacy: basis points sum 10000, request state machine', () {
      final SukoonTemplateProjectV35 project =
          SukoonTemplatesV35.generatePrivacy();
      final String domain =
          project.textFiles['lib/domain/privacy_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('basisPointShares'));
      expect(domain, contains('10000'));
      expect(domain, contains('canTransition'));
      expect(domain, contains('تجريبية'));
      expect(domainTest, contains('[1, 118, 6581, 2, 6, 3290, 2]'));
      expect(domainTest, contains('407910144'));
      expect(domainTest, contains('canTransition'));
    });

    test('offline: exact queue bytes, budget 10000, backoff schedule', () {
      final SukoonTemplateProjectV35 project =
          SukoonTemplatesV35.generateOffline();
      final String domain =
          project.textFiles['lib/domain/offline_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('backoffScheduleSeconds'));
      expect(domain, contains('10000'));
      expect(domain, contains('pendingBytes'));
      expect(domain, contains('تجريبية'));
      expect(domainTest, contains('5264896'));
      expect(domainTest, contains('[2593, 5555, 1111, 741]'));
      expect(domainTest, contains('[30, 60, 120, 240, 480]'));
      expect(domainTest, contains('14680064'));
    });
  });

  group('pre-publish check v35', () {
    test('clean templates pass with a high score', () {
      for (final SukoonTemplateProjectV35 project
          in SukoonTemplatesV35.generateAll()) {
        final SukoonPrePublishReportV35 report = project.prePublish();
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
        expect(json['checkVersion'], '35.0.0');
        expect(json['kitMapCoverage'], '15/15');
        expect(json['previousKitMapCoverage'], '12/12');
        expect(json['score'], report.score);
      }
    });

    test('planted secrets are caught through the inherited layers', () {
      final SukoonTemplateProjectV35 project =
          SukoonTemplatesV35.generateLocalAi();
      final Map<String, String> dirty = <String, String>{
        ...project.textFiles,
        'lib/config.dart': "const String apiKey = 'abcd1234efgh5678';\n",
      };
      final SukoonPrePublishReportV35 report =
          SukoonPrePublishCheckV35.checkFiles(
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

    test('v35 layer: stale v34 ref, vague domains, undeclared map', () {
      final SukoonTemplateProjectV35 localAi =
          SukoonTemplatesV35.generateLocalAi();
      final Map<String, String> stale = <String, String>{
        ...localAi.textFiles,
        'README.md': '${localAi.textFiles['README.md']}\nمثبتة على v34.0.0\n',
      };
      final SukoonPrePublishReportV35 staleReport =
          SukoonPrePublishCheckV35.checkFiles(
            stale,
            binaryPaths: localAi.iconPngs.keys,
          );
      expect(
        staleReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'stale-ref-v35',
        ),
        isTrue,
      );

      final Map<String, String> vagueLocalAi = <String, String>{
        ...localAi.textFiles,
        'lib/domain/local_ai_domain.dart':
            '// دومين نماذج بسرعة من غير مصدر\n'
            'class Model { const Model(); }\n',
      };
      final SukoonPrePublishReportV35 vagueLocalAiReport =
          SukoonPrePublishCheckV35.checkFiles(
            vagueLocalAi,
            binaryPaths: localAi.iconPngs.keys,
          );
      expect(
        vagueLocalAiReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'local-ai-speed-basis-v35',
        ),
        isTrue,
      );

      final SukoonTemplateProjectV35 privacy =
          SukoonTemplatesV35.generatePrivacy();
      final Map<String, String> vaguePrivacy = <String, String>{
        ...privacy.textFiles,
        'lib/domain/privacy_domain.dart':
            '// دومين خصوصية من غير حصص ولا حالات\n'
            'class Vault { const Vault(); }\n',
      };
      final SukoonPrePublishReportV35 vaguePrivacyReport =
          SukoonPrePublishCheckV35.checkFiles(
            vaguePrivacy,
            binaryPaths: privacy.iconPngs.keys,
          );
      expect(
        vaguePrivacyReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'privacy-exact-v35',
        ),
        isTrue,
      );

      final SukoonTemplateProjectV35 offline =
          SukoonTemplatesV35.generateOffline();
      final Map<String, String> vagueOffline = <String, String>{
        ...offline.textFiles,
        'lib/domain/offline_domain.dart':
            '// دومين طابور من غير انتظار معلن\n'
            'class Queue { const Queue(); }\n',
      };
      final SukoonPrePublishReportV35 vagueOfflineReport =
          SukoonPrePublishCheckV35.checkFiles(
            vagueOffline,
            binaryPaths: offline.iconPngs.keys,
          );
      expect(
        vagueOfflineReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'offline-backoff-v35',
        ),
        isTrue,
      );

      final Map<String, String> undeclared = <String, String>{
        ...localAi.textFiles,
        'sukoon/template.json': localAi.textFiles['sukoon/template.json']!
            .replaceAll('15/15', '12/15'),
      };
      final SukoonPrePublishReportV35 undeclaredReport =
          SukoonPrePublishCheckV35.checkFiles(
            undeclared,
            binaryPaths: localAi.iconPngs.keys,
          );
      expect(
        undeclaredReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'kit-map-v35',
        ),
        isTrue,
      );
    });

    test('moving ref is caught', () {
      final SukoonTemplateProjectV35 project =
          SukoonTemplatesV35.generateOffline();
      final Map<String, String> unpinned = <String, String>{
        ...project.textFiles,
        'pubspec.yaml': project.textFiles['pubspec.yaml']!.replaceAll(
          'ref: v35.0.0',
          'ref: main',
        ),
      };
      final SukoonPrePublishReportV35 report =
          SukoonPrePublishCheckV35.checkFiles(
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
      final SukoonTemplateProjectV35 project =
          SukoonTemplatesV35.generateLocalAi();
      final SukoonApkSmokePlanV35 plan = project.smokePlan;
      expect(plan.steps, hasLength(6));
      expect(
        plan.steps.map((SukoonApkSmokeStepV35 s) => s.stage).toList(),
        SukoonApkSmokeStageV35.values,
      );
      expect(plan.steps.last.command, 'flutter build apk --debug');
      expect(plan.steps[1].command, contains('--project-name sukoon_local_ai'));
      expect(plan.summaryAr, contains('مش إثبات'));
    });

    test('not-run and blocked results never claim a built APK', () {
      final SukoonApkSmokePlanV35 plan =
          SukoonTemplatesV35.generatePrivacy().smokePlan;
      final SukoonApkSmokeResultV35 notRun = SukoonApkSmokeResultV35.notRun(
        plan,
      );
      expect(notRun.apkBuilt, isFalse);
      expect(notRun.summaryAr, contains('مفيش APK مبني'));

      final List<SukoonApkSmokeStepV35> steps = <SukoonApkSmokeStepV35>[
        for (final SukoonApkSmokeStepV35 s in plan.steps)
          switch (s.stage) {
            SukoonApkSmokeStageV35.buildApk => s.copyWith(
              status: SukoonApkSmokeStatusV35.blocked,
              exitCode: 1,
              detailAr: 'Gradle: Connection refused (sandbox)',
            ),
            SukoonApkSmokeStageV35.analyze || SukoonApkSmokeStageV35.test =>
              s.copyWith(status: SukoonApkSmokeStatusV35.passed, exitCode: 0),
            _ => s.copyWith(status: SukoonApkSmokeStatusV35.passed),
          },
      ];
      final SukoonApkSmokeResultV35 blocked = SukoonApkSmokeResultV35(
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
      final SukoonApkSmokePlanV35 plan =
          SukoonTemplatesV35.generateOffline().smokePlan;
      final SukoonApkSmokeResultV35 done = SukoonApkSmokeResultV35(
        templateId: plan.templateId,
        steps: <SukoonApkSmokeStepV35>[
          for (final SukoonApkSmokeStepV35 s in plan.steps)
            s.copyWith(status: SukoonApkSmokeStatusV35.passed, exitCode: 0),
        ],
      );
      expect(done.apkBuilt, isTrue);
      expect(done.summaryAr, contains('اتبنى فعلًا'));
    });
  });

  group('ledger cards', () {
    testWidgets('templates card lists three templates with scores', (
      WidgetTester tester,
    ) async {
      final List<SukoonTemplateProjectV35> projects =
          SukoonTemplatesV35.generateAll();
      SukoonAppTemplateV35? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SukoonTemplatesCardV35(
            projects: projects,
            onTemplateTap: (SukoonAppTemplateV35 t) => tapped = t,
          ),
        ),
      );
      expect(find.textContaining('تطبيق ذكاء محلي'), findsOneWidget);
      expect(find.textContaining('تطبيق خصوصية'), findsOneWidget);
      expect(find.textContaining('تطبيق دون اتصال'), findsOneWidget);
      expect(find.textContaining('15/15'), findsWidgets);
      expect(find.textContaining('/100'), findsNWidgets(3));
      await tester.tap(find.textContaining('تطبيق خصوصية'));
      expect(tapped, SukoonAppTemplateV35.privacy);
      expect(tester.takeException(), isNull);
    });

    testWidgets('kit map card lists all fifteen kits as templated', (
      WidgetTester tester,
    ) async {
      SukoonKitMapEntryV35? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            child: SukoonKitMapCardV35(
              dark: true,
              onEntryTap: (SukoonKitMapEntryV35 e) => tapped = e,
            ),
          ),
        ),
      );
      expect(find.textContaining('خريطة الكيتس 15/15'), findsOneWidget);
      expect(find.text('قالب كامل'), findsNWidgets(15));
      expect(find.text('ناقص'), findsNothing);
      expect(find.textContaining('جديد في v35'), findsNWidgets(3));
      await tester.ensureVisible(find.text('الخصوصية'));
      await tester.tap(find.text('الخصوصية'));
      expect(tapped?.kitId, 'privacy');
      expect(tester.takeException(), isNull);
    });
  });
}
