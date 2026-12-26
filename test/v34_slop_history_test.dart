// Sukoon UI v34 (slop history measurement runs) tests: the v33
// trend maths carried forward, plus appending a measurement run
// judged against prior *measured* points only (same fixtures as
// tool/test_slop_history_v34.py), estimate exclusion, new/missing
// screens, append-only ordering, Python-shape JSON round-trip,
// Arabic verdicts, and the ledger widget.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v34/sukoon_slop_history_v34.dart';

SukoonSlopScreenHistoryV34 screenOf(
  String name,
  List<(String, double)> points, {
  Set<String> estimates = const <String>{},
}) => SukoonSlopScreenHistoryV34(
  screen: name,
  points: <SukoonSlopScorePointV34>[
    for (final (String version, double score) in points)
      SukoonSlopScorePointV34(
        version: version,
        score: score,
        passed: score < 10,
        kind: estimates.contains(version)
            ? SukoonSlopScoreKindV34.baselineEstimate
            : SukoonSlopScoreKindV34.measured,
      ),
  ],
);

SukoonSlopRunTrendV34 runFile(SukoonSlopMeasurementRunV34 run, String name) =>
    run.files.firstWhere((SukoonSlopRunTrendV34 f) => f.screen == name);

/// v28 estimate + v33 measured, like the committed ledger, ready
/// for a v34 measurement run.
SukoonSlopHistoryLedgerV34 seededLedger() {
  final SukoonSlopHistoryLedgerV34 ledger = SukoonSlopHistoryLedgerV34();
  ledger.record('v28-baseline', <String, SukoonSlopScorePointV34>{
    'bad.png': SukoonSlopScorePointV34(
      version: 'v28-baseline',
      score: 0,
      passed: false,
      kind: SukoonSlopScoreKindV34.baselineEstimate,
    ),
    'new.png': SukoonSlopScorePointV34(
      version: 'v28-baseline',
      score: 0,
      passed: false,
      kind: SukoonSlopScoreKindV34.baselineEstimate,
    ),
    'legacy.png': SukoonSlopScorePointV34(
      version: 'v28-baseline',
      score: 40,
      passed: false,
      kind: SukoonSlopScoreKindV34.baselineEstimate,
    ),
  }, source: 'slop_baseline.json');
  ledger.recordScores('v33', <String, double>{
    'bad.png': 2,
    'good.png': 9,
    'gone.png': 30,
  }, source: 'sukoon-ui-v33-screenshots');
  return ledger;
}

void main() {
  group('version ordering and slope (mirrors Python)', () {
    test('v6 < v6.1 < v28-baseline < v28 < v33 < v34', () {
      final List<String> labels = <String>[
        'v34',
        'v28',
        'v28-baseline',
        'v33',
        'v6.1',
        'v6',
      ]..sort(sukoonSlopVersionCompareV34);
      expect(labels, <String>[
        'v6',
        'v6.1',
        'v28-baseline',
        'v28',
        'v33',
        'v34',
      ]);
      expect(sukoonSlopHistoryV34Version, '34.0.0');
    });

    test('bad labels and invalid config throw', () {
      for (final String bad in <String>['latest', 'v', '34-rc1', '']) {
        expect(() => sukoonSlopVersionKeyV34(bad), throwsArgumentError);
      }
      // Runtime validation, not just asserts.
      expect(
        () => const SukoonSlopHistoryAnalyzerV34(
          SukoonSlopHistoryConfigV34(window: 1),
        ).analyzeScreen(screenOf('a.png', <(String, double)>[('v34', 1)])),
        throwsArgumentError,
      );
      expect(
        () => const SukoonSlopHistoryConfigV34(threshold: -1).validate(),
        throwsArgumentError,
      );
    });

    test('least-squares slope', () {
      expect(sukoonSlopTrendSlopeV34(<double>[0, 1, 2, 3]), 1);
      expect(sukoonSlopTrendSlopeV34(<double>[0, 2, 1]), 0.5);
      expect(sukoonSlopTrendSlopeV34(const <double>[]), 0);
    });

    test('duplicate version in one screen throws', () {
      expect(
        () => screenOf('a.png', <(String, double)>[('v34', 1), ('v34', 2)]),
        throwsArgumentError,
      );
    });
  });

  group('measurement run vs prior measured points', () {
    test('v34 run: alert, improving, new, missing, estimates out', () {
      final SukoonSlopHistoryLedgerV34 ledger = seededLedger();
      final SukoonSlopMeasurementRunV34 run = ledger.appendMeasurementScores(
        'v34',
        <String, double>{
          'bad.png': 12,
          'good.png': 2,
          'new.png': 50,
          'brand-new.png': 1,
        },
        source: 'sukoon-ui-v34-screenshots',
      );
      expect(ledger.versions, <String>['v28-baseline', 'v33', 'v34']);
      expect(ledger.sourceOf('v34'), 'sukoon-ui-v34-screenshots');
      expect(run.filesRecorded, 4);
      expect(run.continuing, 2);
      expect(run.newMeasured, 2);
      expect(run.priorEstimateOnlyCount, 1);
      expect(run.missingMeasured, <String>['gone.png']);
      expect(run.missingEstimateOnly, <String>['legacy.png']);
      expect(run.alerts.map((SukoonSlopRunTrendV34 f) => f.screen), <String>[
        'bad.png',
      ]);
      expect(run.gatePassed, isFalse);
      expect(run.meanDeltaVsPrior, 1.5);
      expect(run.worstRegression!.screen, 'bad.png');
      expect(run.worstRegression!.deltaVsPrior, 10);
      expect(run.bestImprovement!.screen, 'good.png');
      expect(run.bestImprovement!.deltaVsPrior, -7);
      expect(run.verdictAr, contains('بتتدهور'));
      expect(run.verdictEn, contains('degrading'));

      final SukoonSlopRunTrendV34 bad = runFile(run, 'bad.png');
      expect(bad.status, SukoonSlopTrendStatusV34.alert);
      expect(bad.reasons, <SukoonSlopAlertReasonV34>[
        SukoonSlopAlertReasonV34.threshold,
      ]);
      // Δ is vs the v33 measured point (2), never the v28
      // estimate (0): 12 - 2 = 10, not 12.
      expect(bad.priorMeasuredVersion, 'v33');
      expect(bad.deltaVsPrior, 10);
      expect(bad.trend.windowVersions, <String>['v33', 'v34']);
      expect(bad.trend.verdictAr, contains('بيتدهور'));

      // First measured point, estimate before it: new and
      // insufficient however loud, no fabricated Δ.
      final SukoonSlopRunTrendV34 fresh = runFile(run, 'new.png');
      expect(fresh.status, SukoonSlopTrendStatusV34.insufficient);
      expect(fresh.isNewMeasured, isTrue);
      expect(fresh.priorEstimateOnly, isTrue);
      expect(fresh.deltaVsPrior, isNull);
      expect(
        runFile(run, 'good.png').status,
        SukoonSlopTrendStatusV34.improving,
      );
    });

    test('slow creep alerts on trend across three measured runs', () {
      final SukoonSlopHistoryLedgerV34 ledger = SukoonSlopHistoryLedgerV34()
        ..recordScores('v32', <String, double>{'creep.png': 1})
        ..recordScores('v33', <String, double>{'creep.png': 3});
      final SukoonSlopMeasurementRunV34 run = ledger.appendMeasurementScores(
        'v34',
        <String, double>{'creep.png': 5},
      );
      final SukoonSlopRunTrendV34 creep = runFile(run, 'creep.png');
      expect(creep.status, SukoonSlopTrendStatusV34.alert);
      expect(creep.reasons, <SukoonSlopAlertReasonV34>[
        SukoonSlopAlertReasonV34.trend,
      ]);
      expect(creep.trend.slopePerVersion, 2);
      expect(creep.deltaVsPrior, 2);
    });

    test('calm run passes despite a missing screen', () {
      final SukoonSlopHistoryLedgerV34 ledger = seededLedger();
      final SukoonSlopMeasurementRunV34 run = ledger.appendMeasurementScores(
        'v34',
        <String, double>{'bad.png': 1, 'good.png': 2},
      );
      expect(run.gatePassed, isTrue);
      expect(run.missingMeasured, <String>['gone.png']);
      expect(run.verdictAr, contains('مفيش تدهور'));
    });

    test('analyzeRun re-judges without later-version contamination', () {
      final SukoonSlopHistoryLedgerV34 ledger = seededLedger();
      ledger.appendMeasurementScores('v34', <String, double>{
        'bad.png': 3,
        'good.png': 9,
        'gone.png': 30,
      });
      ledger.appendMeasurementScores('v35', <String, double>{
        'bad.png': 40,
        'good.png': 9,
        'gone.png': 30,
      });
      final SukoonSlopMeasurementRunV34 run34 = ledger.analyzeRun('v34');
      expect(run34.gatePassed, isTrue);
      expect(runFile(run34, 'bad.png').deltaVsPrior, 1);
      expect(ledger.analyzeRun('v35').gatePassed, isFalse);
      expect(() => ledger.analyzeRun('v99'), throwsArgumentError);
    });

    test('append-only ordering, replace latest, estimate refusal', () {
      final SukoonSlopHistoryLedgerV34 ledger = seededLedger();
      // Backfill and duplicate without replace refuse.
      expect(
        () => ledger.appendMeasurementScores('v32', <String, double>{
          'bad.png': 1,
        }),
        throwsStateError,
      );
      expect(
        () => ledger.appendMeasurementScores('v33', <String, double>{
          'bad.png': 1,
        }),
        throwsStateError,
      );
      ledger.appendMeasurementScores('v34', <String, double>{'bad.png': 1});
      // v33 is now mid-ledger: replacing it would rewrite the
      // trend v34 was judged against.
      expect(
        () => ledger.appendMeasurementScores('v33', <String, double>{
          'bad.png': 1,
        }, replace: true),
        throwsStateError,
      );
      // Re-recording the latest run with replace is allowed.
      final SukoonSlopMeasurementRunV34 rerun = ledger.appendMeasurementScores(
        'v34',
        <String, double>{'bad.png': 20},
        replace: true,
      );
      expect(ledger.versions, <String>['v28-baseline', 'v33', 'v34']);
      expect(rerun.alerts.length, 1);
      // A run point may not be an estimate; empty runs refuse;
      // neither mutates the ledger.
      expect(
        () => ledger.appendMeasurementRun(
          'v35',
          <String, SukoonSlopScorePointV34>{
            'bad.png': SukoonSlopScorePointV34(
              version: 'v35',
              score: 0,
              passed: false,
              kind: SukoonSlopScoreKindV34.baselineEstimate,
            ),
          },
        ),
        throwsArgumentError,
      );
      expect(
        () => ledger.appendMeasurementScores('v35', <String, double>{}),
        throwsArgumentError,
      );
      expect(ledger.latestVersion, 'v34');
    });

    test('record refuses mismatched point versions', () {
      final SukoonSlopHistoryLedgerV34 ledger = SukoonSlopHistoryLedgerV34();
      expect(
        () => ledger.record('v34', <String, SukoonSlopScorePointV34>{
          'a.png': SukoonSlopScorePointV34(
            version: 'v33',
            score: 1,
            passed: true,
          ),
        }),
        throwsArgumentError,
      );
      expect(ledger.versions, isEmpty);
    });
  });

  group('ledger JSON (Python shape)', () {
    test('round-trip with estimate, unknown kind, metrics ignored', () {
      const String encoded = '''
{"version": 1, "score_definition": "...", "entries": [
  {"version": "v28-baseline", "source": "slop_baseline.json",
   "files": {"01-home.png": {"score": 10.0, "passed": false,
     "score_kind": "baseline-estimate", "findings_count": 1,
     "findings": ["gradient-ish variance"], "metrics": null},
     "02-odd.png": {"score": 0.0, "passed": false,
     "score_kind": "estimated", "findings_count": 0,
     "findings": [], "metrics": null}}},
  {"version": "v33", "source": "sukoon-ui-v33-screenshots",
   "files": {"01-home.png": {"score": 12.3, "passed": false,
     "score_kind": "measured", "findings_count": 1,
     "findings": ["gradient-ish variance"],
     "metrics": {"mode": "light", "gradient_score": 0.705}},
     "02-odd.png": {"score": 50.0, "passed": false,
     "score_kind": "measured", "findings_count": 5,
     "findings": [], "metrics": {"mode": "dark"}}}}
]}''';
      final SukoonSlopHistoryLedgerV34 ledger =
          SukoonSlopHistoryLedgerV34.decode(encoded);
      expect(ledger.versions, <String>['v28-baseline', 'v33']);
      // Unknown estimate kinds decode as estimates and never
      // feed the maths: both screens have one measured point.
      final SukoonSlopMeasurementRunV34 run = ledger.analyzeRun('v33');
      expect(run.continuing, 0);
      expect(run.newMeasured, 2);
      expect(run.insufficient, 2);
      expect(run.gatePassed, isTrue);
      // Appending the real v34 run on the decoded ledger works.
      final SukoonSlopMeasurementRunV34 run34 = ledger.appendMeasurementScores(
        'v34',
        <String, double>{'01-home.png': 20, '02-odd.png': 51},
      );
      expect(runFile(run34, '01-home.png').deltaVsPrior, 7.7);
      expect(run34.alerts.length, 1);
      final Map<String, Object?> again =
          jsonDecode(ledger.exportJson()) as Map<String, Object?>;
      expect(again['score_definition'], contains('severity'));
      final List<Object?> entries = again['entries']! as List<Object?>;
      expect(entries.length, 3);
      final Map<String, Object?> first = entries.first! as Map<String, Object?>;
      final Map<String, Object?> files =
          first['files']! as Map<String, Object?>;
      final Map<String, Object?> point =
          files['01-home.png']! as Map<String, Object?>;
      expect(point['score_kind'], 'baseline-estimate');
      expect(point['score'], 10.0);
    });

    test('malformed JSON throws', () {
      expect(
        () => SukoonSlopHistoryLedgerV34.decode('{"nope": true}'),
        throwsFormatException,
      );
    });

    test('demo ledger: creep alert, recovery, new, missing', () {
      final SukoonSlopHistoryLedgerV34 demo = SukoonSlopHistoryLedgerV34.demo();
      expect(demo.versions, <String>['v28-baseline', 'v32', 'v33', 'v34']);
      final SukoonSlopMeasurementRunV34 run = demo.analyzeRun('v34');
      expect(run.continuing, 3);
      expect(run.newMeasured, 1);
      expect(run.missingMeasured, <String>['310-legacy.png']);
      expect(run.alerts.single.screen, '01-home.png');
      expect(run.alerts.single.reasons, <SukoonSlopAlertReasonV34>[
        SukoonSlopAlertReasonV34.trend,
      ]);
      expect(
        runFile(run, '300-checkout.png').status,
        SukoonSlopTrendStatusV34.improving,
      );
      expect(
        runFile(run, '340-v34-hub.png').status,
        SukoonSlopTrendStatusV34.insufficient,
      );
    });
  });

  group('widget', () {
    testWidgets('ledger card shows run counts, alert, Arabic digits', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SukoonSlopHistoryLedgerCardV34(
              ledger: SukoonSlopHistoryLedgerV34.demo(),
            ),
          ),
        ),
      );
      expect(find.textContaining('سجل درجات السلوب — v34'), findsOneWidget);
      expect(find.textContaining('شاشة بتتدهور'), findsOneWidget);
      expect(find.textContaining('آخر قياس v34'), findsOneWidget);
      expect(find.textContaining('مستمرة ٣'), findsOneWidget);
      expect(find.textContaining('جديدة ١'), findsOneWidget);
      expect(find.textContaining('غايبة ١'), findsOneWidget);
      expect(find.text('01-home.png'), findsOneWidget);
      expect(find.textContaining('بيتدهور'), findsOneWidget);
      expect(find.textContaining('١٥٫٤'), findsOneWidget);
    });

    testWidgets('empty ledger renders honestly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SukoonSlopHistoryLedgerCardV34(
              ledger: SukoonSlopHistoryLedgerV34(),
            ),
          ),
        ),
      );
      expect(find.textContaining('مفيش شاشة بتتدهور'), findsOneWidget);
      expect(find.textContaining('آخر قياس'), findsNothing);
    });
  });
}
