import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_project_gen_v26.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_project_deflate_v28.dart';
import 'package:sukoon_ui/src/sukoon/v32/sukoon_templates_v32.dart';

// Sukoon UI v32 template tests: complete deterministic file
// sets for social / commerce / media, exact integer math in the
// generated domain code strings, deflate ZIP round-trip with CRC
// verification, pre-publish v32 (layered on v31) catching planted
// secrets / stale refs / unlabelled samples, and the APK smoke
// model never claiming a built APK it did not build.

void main() {
  group('template catalogue', () {
    test('social + commerce + media, pinned v32 ref, real kits', () {
      expect(SukoonAppTemplateV32.values, hasLength(3));
      expect(SukoonAppTemplateV32.byId('social'), SukoonAppTemplateV32.social);
      expect(
        SukoonAppTemplateV32.byId('commerce'),
        SukoonAppTemplateV32.commerce,
      );
      expect(SukoonAppTemplateV32.byId('media'), SukoonAppTemplateV32.media);
      expect(SukoonAppTemplateV32.byId('health'), isNull);
      expect(sukoonTemplatesV32GitRef, 'v32.0.0');
      expect(sukoonTemplatesV32Version, '32.0.0');
      expect(SukoonAppTemplateV32.social.kit, SukoonProjectKit.social);
      expect(SukoonAppTemplateV32.commerce.kit, isNull);
      expect(SukoonAppTemplateV32.media.kit, SukoonProjectKit.music);
      expect(SukoonAppTemplateV32.media.mediaSession, isTrue);
      expect(SukoonAppTemplateV32.social.mediaSession, isFalse);
    });
  });

  group('generated file sets', () {
    for (final SukoonAppTemplateV32 template in SukoonAppTemplateV32.values) {
      test('${template.id}: complete runnable project, 22 files', () {
        final SukoonTemplateProjectV32 project = SukoonTemplatesV32.generate(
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
        // Pubspec pinned to the exact v32 ref, no stale refs.
        final String pubspec = project.textFiles['pubspec.yaml']!;
        expect(pubspec, contains('ref: v32.0.0'));
        expect(pubspec, isNot(contains('v26.0.0')));
        expect(pubspec, isNot(contains('v31.0.0')));
        expect(pubspec, contains('name: ${project.spec.dartPackageName}'));
        // Arabic README: permissions, privacy, smoke honesty.
        final String readme = project.textFiles['README.md']!;
        expect(readme, contains('الأذونات وليه'));
        expect(readme, contains('سياسة الخصوصية'));
        expect(readme, contains('v32.0.0'));
        expect(readme, contains('flutter build apk --debug'));
        // Template metadata agrees with the pin.
        final Map<String, Object?> meta = jsonDecode(
          project.textFiles['sukoon/template.json']!,
        ) as Map<String, Object?>;
        expect(meta['template'], template.id);
        expect(meta['sukoonVersion'], '32.0.0');
        expect(meta['sukoonGitRef'], 'v32.0.0');
        expect(meta['domainFile'], template.domainFile);
        expect(project.summaryAr, contains('22 ملف'));
      });

      test('${template.id}: generated code uses real Sukoon APIs', () {
        final SukoonTemplateProjectV32 project = SukoonTemplatesV32.generate(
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
        expect(allText, isNot(contains('v31.0.0')));
      });

      test('${template.id}: deterministic files and ZIP bytes', () {
        final SukoonTemplateProjectV32 a = SukoonTemplatesV32.generate(
          template,
        );
        final SukoonTemplateProjectV32 b = SukoonTemplatesV32.generate(
          template,
        );
        expect(a.textFiles, b.textFiles);
        expect(a.zipBytes, b.zipBytes);
        expect(a.zipFileName, endsWith('-sukoon-v32.zip'));
      });

      test('${template.id}: ZIP round-trips with CRC verification', () {
        final SukoonTemplateProjectV32 project = SukoonTemplatesV32.generate(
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
      final SukoonTemplateProjectV32 project =
          SukoonTemplatesV32.generateCommerce(
            spec: const SukoonProjectRecipeSpec(
              appNameAr: 'متجر البيت',
              appNameEn: 'Home Store',
              packageId: 'com.example.store',
              kits: <SukoonProjectKit>[],
            ),
          );
      expect(project.textFiles['lib/main.dart'], contains('متجر البيت'));
      expect(project.zipFileName, contains('home_store'));
      expect(project.fileCount, 22);
    });
  });

  group('exact math in generated domain code', () {
    test('social: derived counts, composer refusal, permille', () {
      final SukoonTemplateProjectV32 project =
          SukoonTemplatesV32.generateSocial();
      final String domain = project.textFiles['lib/domain/social_domain.dart']!;
      expect(domain, contains('part * 1000 ~/ whole'));
      expect(domain, contains('baseFollowers: 1240'));
      expect(domain, contains('maxPostLength = 280'));
      expect(domain, isNot(contains('double ')));
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(
        domainTest,
        contains('expect(SocialMath.followersOf(people[0]), 1241);'),
      );
      expect(domainTest, contains('expect(SocialMath.likesOf(feed[1]), 88);'));
      expect(
        domainTest,
        contains('expect(SocialMath.savedPermille(feed), 333);'),
      );
      expect(
        domainTest,
        contains(
          'expect(SocialMath.remainingChars(SocialSample.draftAr), 227);',
        ),
      );
    });

    test('commerce: piasters, coupon cap, shipping, VAT, stock', () {
      final SukoonTemplateProjectV32 project =
          SukoonTemplatesV32.generateCommerce();
      final String domain =
          project.textFiles['lib/domain/commerce_domain.dart']!;
      expect(domain, contains('pricePiasters: 14500'));
      expect(domain, contains('freeShippingThresholdPiasters = 50000'));
      expect(domain, contains('vatPercent = 14'));
      expect(domain, contains('(piasters * percent + 50) ~/ 100'));
      expect(domain, isNot(contains('double ')));
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      // 2×14500 + 21000 = 50000; coupon −5000; shipping 4500;
      // VAT 6300; total 55800 — exact to the piastre.
      expect(domainTest, contains('expect(t.subtotalPiasters, 50000);'));
      expect(domainTest, contains('expect(t.discountPiasters, 5000);'));
      expect(domainTest, contains('expect(t.shippingPiasters, 4500);'));
      expect(domainTest, contains('expect(t.taxPiasters, 6300);'));
      expect(domainTest, contains('expect(t.totalPiasters, 55800);'));
      expect(domainTest, contains("'558.00 ج.م'"));
      expect(domainTest, contains('المنتج خلص من المخزون'));
    });

    test('media: permille progress, durations, download bytes', () {
      final SukoonTemplateProjectV32 project =
          SukoonTemplatesV32.generateMedia();
      final String domain = project.textFiles['lib/domain/media_domain.dart']!;
      expect(domain, contains('part * 1000 ~/ whole'));
      expect(domain, contains('durationSeconds: 176'));
      expect(domain, contains('sizeBytes: 5242880'));
      expect(domain, isNot(contains('double ')));
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(
        domainTest,
        contains('expect(MediaMath.progressPermille(75, current), 426);'),
      );
      expect(
        domainTest,
        contains(
          'expect(MediaMath.totalDurationSeconds(MediaSample.queue), 820);',
        ),
      );
      expect(
        domainTest,
        contains('expect(downloads[2].bytesOnDevice, 3355443);'),
      );
      expect(
        domainTest,
        contains('expect(MediaMath.downloadedBytes(downloads), 17773363);'),
      );
    });
  });

  group('pre-publish check v32', () {
    test('clean templates pass with a high score', () {
      for (final SukoonTemplateProjectV32 project
          in SukoonTemplatesV32.generateAll()) {
        final SukoonPrePublishReportV32 report = project.prePublish();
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
        expect(json['checkVersion'], '32.0.0');
        expect(json['score'], report.score);
      }
    });

    test('planted secrets are caught through the inherited layers', () {
      final SukoonTemplateProjectV32 project =
          SukoonTemplatesV32.generateSocial();
      final Map<String, String> dirty = <String, String>{
        ...project.textFiles,
        'lib/config.dart': "const String apiKey = 'abcd1234efgh5678';\n",
      };
      final SukoonPrePublishReportV32 report =
          SukoonPrePublishCheckV32.checkFiles(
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

    test('v32 layer: stale v31 ref, vague domain, unlabelled sample', () {
      final SukoonTemplateProjectV32 project =
          SukoonTemplatesV32.generateCommerce();
      final Map<String, String> stale = <String, String>{
        ...project.textFiles,
        'README.md': '${project.textFiles['README.md']}\nمثبتة على v31.0.0\n',
      };
      final SukoonPrePublishReportV32 staleReport =
          SukoonPrePublishCheckV32.checkFiles(
            stale,
            binaryPaths: project.iconPngs.keys,
          );
      expect(
        staleReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'stale-ref-v32',
        ),
        isTrue,
      );

      final Map<String, String> vague = <String, String>{
        ...project.textFiles,
        'lib/domain/commerce_domain.dart':
            '// دومين من غير حسابات دقيقة\nclass Shop { const Shop(); }\n',
      };
      final SukoonPrePublishReportV32 vagueReport =
          SukoonPrePublishCheckV32.checkFiles(
            vague,
            binaryPaths: project.iconPngs.keys,
          );
      final Set<String> ids = vagueReport.extraFindings
          .map((SukoonPublishFinding f) => f.id)
          .toSet();
      expect(ids, contains('domain-exact-v32'));
      // Screens still label the sample, so that check stays quiet.
      expect(ids, isNot(contains('sample-labelled-v32')));

      final Map<String, String> unlabelled = <String, String>{
        for (final MapEntry<String, String> e in project.textFiles.entries)
          e.key: e.value.replaceAll('تجريبية', 'حقيقية'),
      };
      final SukoonPrePublishReportV32 unlabelledReport =
          SukoonPrePublishCheckV32.checkFiles(
            unlabelled,
            binaryPaths: project.iconPngs.keys,
          );
      expect(
        unlabelledReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'sample-labelled-v32',
        ),
        isTrue,
      );
    });

    test('moving ref is caught', () {
      final SukoonTemplateProjectV32 project =
          SukoonTemplatesV32.generateMedia();
      final Map<String, String> unpinned = <String, String>{
        ...project.textFiles,
        'pubspec.yaml': project.textFiles['pubspec.yaml']!.replaceAll(
          'ref: v32.0.0',
          'ref: main',
        ),
      };
      final SukoonPrePublishReportV32 report =
          SukoonPrePublishCheckV32.checkFiles(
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
      final SukoonTemplateProjectV32 project =
          SukoonTemplatesV32.generateSocial();
      final SukoonApkSmokePlanV32 plan = project.smokePlan;
      expect(plan.steps, hasLength(6));
      expect(
        plan.steps.map((SukoonApkSmokeStepV32 s) => s.stage).toList(),
        SukoonApkSmokeStageV32.values,
      );
      expect(plan.steps.last.command, 'flutter build apk --debug');
      expect(plan.steps[1].command, contains('--project-name sukoon_social'));
      expect(plan.summaryAr, contains('مش إثبات'));
    });

    test('not-run and blocked results never claim a built APK', () {
      final SukoonApkSmokePlanV32 plan =
          SukoonTemplatesV32.generateCommerce().smokePlan;
      final SukoonApkSmokeResultV32 notRun = SukoonApkSmokeResultV32.notRun(
        plan,
      );
      expect(notRun.apkBuilt, isFalse);
      expect(notRun.summaryAr, contains('مفيش APK مبني'));

      final List<SukoonApkSmokeStepV32> steps = <SukoonApkSmokeStepV32>[
        for (final SukoonApkSmokeStepV32 s in plan.steps)
          switch (s.stage) {
            SukoonApkSmokeStageV32.buildApk => s.copyWith(
              status: SukoonApkSmokeStatusV32.blocked,
              exitCode: 1,
              detailAr: 'Gradle: Connection refused (sandbox)',
            ),
            SukoonApkSmokeStageV32.analyze || SukoonApkSmokeStageV32.test =>
              s.copyWith(status: SukoonApkSmokeStatusV32.passed, exitCode: 0),
            _ => s.copyWith(status: SukoonApkSmokeStatusV32.passed),
          },
      ];
      final SukoonApkSmokeResultV32 blocked = SukoonApkSmokeResultV32(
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
      final SukoonApkSmokePlanV32 plan =
          SukoonTemplatesV32.generateMedia().smokePlan;
      final SukoonApkSmokeResultV32 done = SukoonApkSmokeResultV32(
        templateId: plan.templateId,
        steps: <SukoonApkSmokeStepV32>[
          for (final SukoonApkSmokeStepV32 s in plan.steps)
            s.copyWith(status: SukoonApkSmokeStatusV32.passed, exitCode: 0),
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
      final List<SukoonTemplateProjectV32> projects =
          SukoonTemplatesV32.generateAll();
      SukoonAppTemplateV32? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SukoonTemplatesCardV32(
            projects: projects,
            onTemplateTap: (SukoonAppTemplateV32 t) => tapped = t,
          ),
        ),
      );
      expect(find.textContaining('تطبيق تواصل'), findsOneWidget);
      expect(find.textContaining('تطبيق تجارة'), findsOneWidget);
      expect(find.textContaining('تطبيق ميديا'), findsOneWidget);
      expect(find.textContaining('/100'), findsNWidgets(3));
      await tester.tap(find.textContaining('تطبيق تجارة'));
      expect(tapped, SukoonAppTemplateV32.commerce);
      expect(tester.takeException(), isNull);
    });
  });
}
