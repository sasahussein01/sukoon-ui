// Sukoon UI v35 (per-kit slop scores) tests: kit mapping
// precedence, per-kit mean/max/trend, degradation alerts (mean
// jump, ship-gate crossing, new-file gate breach), estimate
// exclusion, insufficient kits, unmapped counting, Arabic lines,
// JSON round-trip, the declared demo sample, and the ledger
// card. The shared fixture mirrors tool/test_slop_kit_scores.py
// so both sides prove the same verdicts.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v35/sukoon_slop_v35.dart';

SukoonSlopKitPointV35 p(double score, {bool estimate = false}) =>
    SukoonSlopKitPointV35(score: score, estimate: estimate);

/// Same fixture as tool/test_slop_kit_scores.py shared_runs().
List<SukoonSlopKitRunV35> sharedRuns() => <SukoonSlopKitRunV35>[
  SukoonSlopKitRunV35(
    version: 'v34',
    files: <String, SukoonSlopKitPointV35>{
      '243-health-kit.png': p(2),
      '135-sleep-kit.png': p(4),
      '252-finance-kit.png': p(1),
      '275-v34-hub.png': p(2),
      '999-mystery.png': p(3),
      '267-news-kit.png': p(40, estimate: true),
    },
  ),
  SukoonSlopKitRunV35(
    version: 'v35',
    files: <String, SukoonSlopKitPointV35>{
      '243-health-kit.png': p(8),
      '135-sleep-kit.png': p(6),
      '252-finance-kit.png': p(1.5),
      '282-v35-hub.png': p(1),
      '999-mystery.png': p(3.2),
      '267-news-kit.png': p(3),
      '283-local-ai.png': p(7),
      '284-privacy.png': p(2),
    },
  ),
];

void main() {
  group('kit mapping', () {
    test('twelve kits plus v35 kits, hubs, smart', () {
      const Map<String, SukoonSlopKitV35> cases = <String, SukoonSlopKitV35>{
        '243-health-kit.png': SukoonSlopKitV35.health,
        '244-travel-kit.png': SukoonSlopKitV35.travel,
        '245-food-kit.png': SukoonSlopKitV35.food,
        '251-education-kit.png': SukoonSlopKitV35.education,
        '252-finance-kit.png': SukoonSlopKitV35.finance,
        '253-productivity-dark.png': SukoonSlopKitV35.productivity,
        '259-social-kit.png': SukoonSlopKitV35.social,
        '260-commerce-kit.png': SukoonSlopKitV35.commerce,
        '261-media-dark.png': SukoonSlopKitV35.media,
        '267-news-kit.png': SukoonSlopKitV35.news,
        '268-sports-kit.png': SukoonSlopKitV35.sports,
        '269-real-estate-dark.png': SukoonSlopKitV35.realEstate,
        '283-local-ai.png': SukoonSlopKitV35.localAi,
        '284-privacy.png': SukoonSlopKitV35.privacy,
        '285-offline.png': SukoonSlopKitV35.offline,
        '275-v34-hub.png': SukoonSlopKitV35.hubs,
        '180-smart-center.png': SukoonSlopKitV35.smart,
      };
      cases.forEach((String name, SukoonSlopKitV35 kit) {
        expect(SukoonSlopKitV35.forFile(name), kit, reason: name);
      });
      expect(SukoonSlopKitV35.values.length, 18);
    });

    test('precedence and whole tokens, never substring', () {
      expect(
        SukoonSlopKitV35.forFile('233-smart-hub.png'),
        SukoonSlopKitV35.hubs,
      );
      expect(
        SukoonSlopKitV35.forFile('184-smart-learning.png'),
        SukoonSlopKitV35.smart,
      );
      expect(
        SukoonSlopKitV35.forFile('18-paywall.png'),
        SukoonSlopKitV35.unmapped,
      );
      expect(
        SukoonSlopKitV35.forFile('21-smarthome.png'),
        SukoonSlopKitV35.unmapped,
      );
      expect(SukoonSlopKitV35.forFile('35-pay.png'), SukoonSlopKitV35.finance);
      expect(
        SukoonSlopKitV35.forFile('135-sleep-kit.png'),
        SukoonSlopKitV35.health,
      );
      expect(
        SukoonSlopKitV35.forFile('01-home.png'),
        SukoonSlopKitV35.unmapped,
      );
    });
  });

  group('shared fixture (mirrors Python)', () {
    final SukoonSlopKitScoresV35 report = SukoonSlopKitScoresV35.analyze(
      sharedRuns(),
    );

    test('health degrades and alerts both ways', () {
      final SukoonSlopKitScoreV35 health = report.kit(SukoonSlopKitV35.health);
      expect(health.files, 2);
      expect(health.mean, 7);
      expect(health.max, 8);
      expect(health.worstFile, '243-health-kit.png');
      expect(health.previousMean, 3);
      expect(health.deltaMean, 4);
      expect(health.trend, SukoonSlopKitTrendV35.degraded);
      expect(health.alert, isTrue);
      expect(health.reasons, <SukoonSlopKitAlertReasonV35>[
        SukoonSlopKitAlertReasonV35.meanJump,
        SukoonSlopKitAlertReasonV35.gateCrossing,
      ]);
      expect(health.gateBreaches.length, 2);
      expect(
        health.gateCrossings
            .map(
              (SukoonSlopGateCrossingV35 c) =>
                  (c.file, c.previousScore, c.score),
            )
            .toList(),
        <(String, double?, double)>[
          ('135-sleep-kit.png', 4, 6),
          ('243-health-kit.png', 2, 8),
        ],
      );
    });

    test('trend boundaries and insufficient kits', () {
      final SukoonSlopKitScoreV35 finance = report.kit(
        SukoonSlopKitV35.finance,
      );
      expect(finance.deltaMean, 0.5); // exactly epsilon: stable
      expect(finance.trend, SukoonSlopKitTrendV35.stable);
      expect(finance.alert, isFalse);
      final SukoonSlopKitScoreV35 hubs = report.kit(SukoonSlopKitV35.hubs);
      expect(hubs.deltaMean, -1);
      expect(hubs.trend, SukoonSlopKitTrendV35.improved);
      final SukoonSlopKitScoreV35 localAi = report.kit(
        SukoonSlopKitV35.localAi,
      );
      expect(localAi.trend, SukoonSlopKitTrendV35.insufficient);
      expect(localAi.reasons, <SukoonSlopKitAlertReasonV35>[
        SukoonSlopKitAlertReasonV35.gateBreachNew,
      ]);
      expect(localAi.alert, isTrue);
      final SukoonSlopKitScoreV35 privacy = report.kit(
        SukoonSlopKitV35.privacy,
      );
      expect(privacy.trend, SukoonSlopKitTrendV35.insufficient);
      expect(privacy.alert, isFalse);
      final SukoonSlopKitScoreV35 travel = report.kit(SukoonSlopKitV35.travel);
      expect(travel.files, 0);
      expect(travel.mean, isNull);
      expect(travel.trend, SukoonSlopKitTrendV35.insufficient);
    });

    test('estimates excluded and counted', () {
      final SukoonSlopKitScoreV35 news = report.kit(SukoonSlopKitV35.news);
      expect(news.previousMean, isNull); // estimate 40 never counts
      expect(news.previousEstimateFiles, 1);
      expect(news.trend, SukoonSlopKitTrendV35.insufficient);
      expect(report.estimatesExcludedPrevious, 1);
      expect(report.estimatesExcludedLatest, 0);
    });

    test('unmapped counted, never dropped', () {
      final SukoonSlopKitScoreV35 unmapped = report.kit(
        SukoonSlopKitV35.unmapped,
      );
      expect(unmapped.files, 1);
      expect(unmapped.mean, 3.2);
      expect(unmapped.trend, SukoonSlopKitTrendV35.stable);
      expect(report.filesLatest, 8);
      expect(report.mappedFiles + report.unmappedFiles, 8);
      expect(
        report.alerts.map((SukoonSlopKitScoreV35 k) => k.kit.id).toList(),
        <String>['local-ai', 'health'],
      );
      expect(report.gatePassed, isFalse);
    });

    test('Arabic lines exact (same strings as Python)', () {
      expect(
        report.kit(SukoonSlopKitV35.health).summaryLineAr,
        'صحة: متوسط ٧ (أعلى ٨، ٢ ملفات) — بيتدهور، التغيّر +٤. '
        'تنبيه تدهور.',
      );
      expect(
        report.kit(SukoonSlopKitV35.finance).summaryLineAr,
        'مالية: متوسط ١٫٥ (أعلى ١٫٥، ١ ملفات) — ثابت، التغيّر +٠٫٥.',
      );
      expect(
        report.verdictAr,
        'درجات السلوب لكل مجموعة: آخر قياس v35 مقابل v34 — '
        'تنبيهات تدهور: ٢ (ذكاء محلي، صحة)، ملفات غير مصنّفة: ١ من ٨.',
      );
      expect(report.summaryLinesAr.first, report.verdictAr);
      // Verdict + 7 kits with files (incl. unmapped).
      expect(report.summaryLinesAr.length, 8);
    });

    test('JSON round-trip is stable and Python-shaped', () {
      final String blob = jsonEncode(report.toJson());
      final SukoonSlopKitScoresV35 again = SukoonSlopKitScoresV35.fromJson(
        jsonDecode(blob) as Map<String, Object?>,
      );
      expect(jsonEncode(again.toJson()), blob);
      final Map<String, Object?> json = report.toJson();
      expect(json['schema'], 'sukoon-slop-kit-scores/1');
      expect(json['config'], <String, Object?>{
        'mean_threshold': 2.0,
        'stable_epsilon': 0.5,
        'ship_gate': 5.0,
      });
      expect(
        (json['kits']! as List<Object?>)
            .map((Object? k) => (k! as Map<String, Object?>)['kit'])
            .toList(),
        SukoonSlopKitV35.values.map((SukoonSlopKitV35 k) => k.id).toList(),
      );
    });
  });

  group('alert rules and honesty', () {
    test('mean jump exactly at threshold alerts', () {
      final SukoonSlopKitScoresV35 report = SukoonSlopKitScoresV35.analyze(
        <SukoonSlopKitRunV35>[
          SukoonSlopKitRunV35(
            version: 'v34',
            files: <String, SukoonSlopKitPointV35>{'267-news-kit.png': p(1)},
          ),
          SukoonSlopKitRunV35(
            version: 'v35',
            files: <String, SukoonSlopKitPointV35>{'267-news-kit.png': p(3)},
          ),
        ],
      );
      final SukoonSlopKitScoreV35 news = report.kit(SukoonSlopKitV35.news);
      expect(news.deltaMean, 2);
      expect(news.reasons, <SukoonSlopKitAlertReasonV35>[
        SukoonSlopKitAlertReasonV35.meanJump,
      ]);
    });

    test('already over gate is a breach, not a new alert', () {
      final SukoonSlopKitScoresV35 report = SukoonSlopKitScoresV35.analyze(
        <SukoonSlopKitRunV35>[
          SukoonSlopKitRunV35(
            version: 'v34',
            files: <String, SukoonSlopKitPointV35>{'267-news-kit.png': p(20)},
          ),
          SukoonSlopKitRunV35(
            version: 'v35',
            files: <String, SukoonSlopKitPointV35>{'267-news-kit.png': p(21)},
          ),
        ],
      );
      final SukoonSlopKitScoreV35 news = report.kit(SukoonSlopKitV35.news);
      expect(news.gateBreaches.length, 1);
      expect(news.gateCrossings, isEmpty);
      expect(news.trend, SukoonSlopKitTrendV35.degraded);
      expect(news.alert, isFalse);
      expect(report.gatePassed, isTrue);
    });

    test('single run: insufficient, never a clean bill', () {
      final SukoonSlopKitScoresV35 report = SukoonSlopKitScoresV35.analyze(
        <SukoonSlopKitRunV35>[
          SukoonSlopKitRunV35(
            version: 'v35',
            files: <String, SukoonSlopKitPointV35>{'267-news-kit.png': p(1)},
          ),
        ],
      );
      expect(report.previousVersion, isNull);
      expect(
        report.kit(SukoonSlopKitV35.news).trend,
        SukoonSlopKitTrendV35.insufficient,
      );
      expect(report.verdictEn, contains('insufficient'));
    });

    test('estimate-only history: no measured runs, not clean', () {
      final SukoonSlopKitScoresV35 report = SukoonSlopKitScoresV35.analyze(
        <SukoonSlopKitRunV35>[
          SukoonSlopKitRunV35(
            version: 'v28-baseline',
            files: <String, SukoonSlopKitPointV35>{
              '267-news-kit.png': p(40, estimate: true),
            },
          ),
        ],
      );
      expect(report.latestVersion, isNull);
      expect(report.filesLatest, 0);
      expect(report.verdictEn, contains('not clean'));
    });

    test('bad config, duplicate version, bad score rejected', () {
      expect(
        () => SukoonSlopKitScoresV35.analyze(
          sharedRuns(),
          config: const SukoonSlopKitConfigV35(meanThreshold: -1),
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonSlopKitScoresV35.analyze(<SukoonSlopKitRunV35>[
          sharedRuns().first,
          sharedRuns().first,
        ]),
        throwsArgumentError,
      );
      expect(() => p(-1), throwsArgumentError);
      expect(() => p(double.nan), throwsArgumentError);
    });

    test('history JSON shape decodes (score_kind rules)', () {
      final SukoonSlopKitScoresV35 report =
          SukoonSlopKitScoresV35.fromHistoryJson(<String, Object?>{
            'version': 1,
            'entries': <Object?>[
              <String, Object?>{
                'version': 'v28-baseline',
                'source': 'slop_baseline.json',
                'files': <String, Object?>{
                  '267-news-kit.png': <String, Object?>{
                    'score': 40.0,
                    'passed': false,
                    'score_kind': 'baseline-estimate',
                  },
                },
              },
              <String, Object?>{
                'version': 'v35',
                'source': 'test',
                'files': <String, Object?>{
                  '267-news-kit.png': <String, Object?>{
                    'score': 1.0,
                    'passed': true,
                    'score_kind': 'measured',
                  },
                  '268-sports-kit.png': <String, Object?>{
                    'score': 2.0,
                    'passed': true,
                    // Missing kind: legacy measured point.
                  },
                },
              },
            ],
          });
      expect(report.latestVersion, 'v35');
      expect(report.previousVersion, isNull); // baseline has no measured
      expect(report.kit(SukoonSlopKitV35.news).mean, 1);
      expect(report.kit(SukoonSlopKitV35.sports).mean, 2);
    });
  });

  group('demo and card', () {
    test('demo is a declared sample with the fixture verdicts', () {
      final SukoonSlopKitScoresV35 demo = SukoonSlopKitScoresV35.demo();
      expect(demo.sample, isTrue);
      expect(demo.verdictAr, startsWith('عينة معلنة للعرض — '));
      expect(demo.verdictEn, startsWith('Declared sample — '));
      expect(
        demo.alerts.map((SukoonSlopKitScoreV35 k) => k.kit.id).toList(),
        <String>['local-ai', 'health'],
      );
      expect(demo.toJson()['sample'], isTrue);
    });

    testWidgets('card renders verdict, kit rows, empty-kit footer', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SukoonSlopKitScoresCardV35(
                report: SukoonSlopKitScoresV35.demo(),
              ),
            ),
          ),
        ),
      );
      expect(find.text('درجات السلوب لكل مجموعة'), findsOneWidget);
      expect(find.textContaining('صحة: متوسط ٧'), findsOneWidget);
      expect(find.textContaining('غير كافٍ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
