// Sukoon UI v33 (slop history) tests: version ordering, slope
// maths, threshold + trend degradation alerts mirroring
// tool/slop_history.py (same fixtures, same verdicts), estimate
// exclusion, ledger record/duplicate rules, Python-shape JSON
// round-trip, Arabic verdicts, and the ledger widget.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v33/sukoon_slop_history_v33.dart';

SukoonSlopScreenHistoryV33 screenOf(
  String name,
  List<(String, double)> points, {
  Set<String> estimates = const <String>{},
}) => SukoonSlopScreenHistoryV33(
  screen: name,
  points: <SukoonSlopScorePointV33>[
    for (final (String version, double score) in points)
      SukoonSlopScorePointV33(
        version: version,
        score: score,
        passed: score < 10,
        kind: estimates.contains(version)
            ? SukoonSlopScoreKindV33.baselineEstimate
            : SukoonSlopScoreKindV33.measured,
      ),
  ],
);

SukoonSlopTrendV33 trendOf(
  List<(String, double)> points, {
  SukoonSlopHistoryConfigV33 config = const SukoonSlopHistoryConfigV33(),
  Set<String> estimates = const <String>{},
}) =>
    SukoonSlopHistoryAnalyzerV33(config)
        .analyzeScreen(screenOf('a.png', points, estimates: estimates));

void main() {
  group('version ordering (mirrors Python version_key)', () {
    test('v6 < v6.1 < v9.1 < v28-baseline < v28 < 32.0.0 < v33', () {
      final List<String> labels = <String>[
        'v33',
        'v28',
        'v28-baseline',
        'v6.1',
        '32.0.0',
        'v6',
        'v9.1',
      ]..sort(sukoonSlopVersionCompareV33);
      expect(labels, <String>[
        'v6',
        'v6.1',
        'v9.1',
        'v28-baseline',
        'v28',
        '32.0.0',
        'v33',
      ]);
    });

    test('bad labels throw', () {
      for (final String bad in <String>['latest', 'v', '33-rc1', '']) {
        expect(() => sukoonSlopVersionKeyV33(bad), throwsArgumentError);
      }
    });
  });

  group('slope maths', () {
    test('least squares', () {
      expect(sukoonSlopTrendSlopeV33(<double>[0, 1, 2, 3]), 1);
      expect(sukoonSlopTrendSlopeV33(<double>[3, 2, 1]), -1);
      expect(sukoonSlopTrendSlopeV33(<double>[5, 5, 5]), 0);
      expect(sukoonSlopTrendSlopeV33(<double>[0, 2, 1]), 0.5);
      expect(sukoonSlopTrendSlopeV33(const <double>[]), 0);
      expect(sukoonSlopTrendSlopeV33(<double>[7]), 0);
    });
  });

  group('degradation detection', () {
    test('threshold alert with two points, no trend reason', () {
      final SukoonSlopTrendV33 t = trendOf(<(String, double)>[
        ('v31', 2),
        ('v32', 9),
      ]);
      expect(t.status, SukoonSlopTrendStatusV33.alert);
      expect(t.reasons, <SukoonSlopAlertReasonV33>[
        SukoonSlopAlertReasonV33.threshold,
      ]);
      expect(t.deltaWindow, 7);
      expect(t.verdictAr, contains('بيتدهور'));
      expect(t.verdictEn, contains('Degrading'));
    });

    test('exact threshold alerts, just under does not', () {
      expect(
        trendOf(<(String, double)>[('v31', 0), ('v32', 5)]).status,
        SukoonSlopTrendStatusV33.alert,
      );
      expect(
        trendOf(<(String, double)>[('v31', 0), ('v32', 4.9)]).status,
        SukoonSlopTrendStatusV33.stable,
      );
    });

    test('slow creep alerts on trend alone', () {
      final SukoonSlopTrendV33 t = trendOf(<(String, double)>[
        ('v30', 1),
        ('v31', 3),
        ('v32', 5),
        ('v33', 7),
      ]);
      expect(t.status, SukoonSlopTrendStatusV33.alert);
      expect(t.reasons, <SukoonSlopAlertReasonV33>[
        SukoonSlopAlertReasonV33.trend,
      ]);
      expect(t.windowVersions, <String>['v31', 'v32', 'v33']);
      expect(t.slopePerVersion, 2);
    });

    test('both reasons together', () {
      final SukoonSlopTrendV33 t = trendOf(<(String, double)>[
        ('v31', 0),
        ('v32', 4),
        ('v33', 9),
      ]);
      expect(t.reasons, <SukoonSlopAlertReasonV33>[
        SukoonSlopAlertReasonV33.threshold,
        SukoonSlopAlertReasonV33.trend,
      ]);
    });

    test('slope threshold can tolerate a creep', () {
      final SukoonSlopTrendV33 t = trendOf(<(String, double)>[
        ('v31', 1),
        ('v32', 2),
        ('v33', 3),
      ], config: const SukoonSlopHistoryConfigV33(slopeThreshold: 1.5));
      expect(t.status, SukoonSlopTrendStatusV33.stable);
    });

    test('improving, stable, and spike-then-recovery', () {
      expect(
        trendOf(<(String, double)>[('v31', 20), ('v32', 12), ('v33', 3)])
            .status,
        SukoonSlopTrendStatusV33.improving,
      );
      expect(
        trendOf(<(String, double)>[('v31', 3), ('v32', 3), ('v33', 3)]).status,
        SukoonSlopTrendStatusV33.stable,
      );
      expect(
        trendOf(<(String, double)>[('v31', 3), ('v32', 30), ('v33', 3)]).status,
        SukoonSlopTrendStatusV33.stable,
      );
    });

    test('window limits lookback', () {
      const List<(String, double)> points = <(String, double)>[
        ('v29', 0),
        ('v30', 20),
        ('v31', 20),
        ('v32', 20),
      ];
      expect(
        trendOf(
          points,
          config: const SukoonSlopHistoryConfigV33(window: 4),
        ).status,
        SukoonSlopTrendStatusV33.alert,
      );
      expect(trendOf(points).status, isNot(SukoonSlopTrendStatusV33.alert));
    });

    test('insufficient: one point, and estimates never feed maths', () {
      expect(
        trendOf(<(String, double)>[('v33', 50)]).status,
        SukoonSlopTrendStatusV33.insufficient,
      );
      final SukoonSlopTrendV33 seeded = trendOf(
        <(String, double)>[('v28-baseline', 0), ('v33', 50)],
        estimates: <String>{'v28-baseline'},
      );
      expect(seeded.status, SukoonSlopTrendStatusV33.insufficient);
      expect(seeded.measuredPoints, 1);
      expect(seeded.deltaWindow, isNull);
      expect(seeded.verdictAr, contains('لسه مفيش'));
    });

    test('points sort by version regardless of input order', () {
      final SukoonSlopScreenHistoryV33 h = screenOf('a.png', <(String, double)>[
        ('v33', 9),
        ('v31', 1),
        ('v32', 5),
      ]);
      expect(h.points.map((SukoonSlopScorePointV33 p) => p.version), <String>[
        'v31',
        'v32',
        'v33',
      ]);
      expect(h.latest!.score, 9);
    });

    test('invalid scores throw', () {
      expect(
        () => SukoonSlopScorePointV33(version: 'v33', score: -1, passed: true),
        throwsArgumentError,
      );
      expect(
        () => SukoonSlopScorePointV33(
          version: 'v33',
          score: double.nan,
          passed: true,
        ),
        throwsArgumentError,
      );
    });
  });

  group('ledger', () {
    test('record, duplicate guard, replace', () {
      final SukoonSlopHistoryLedgerV33 ledger = SukoonSlopHistoryLedgerV33();
      ledger.recordScores('v32', <String, double>{'a.png': 1});
      expect(
        () => ledger.recordScores('v32', <String, double>{'a.png': 2}),
        throwsStateError,
      );
      ledger.recordScores('v32', <String, double>{'a.png': 2}, replace: true);
      ledger.recordScores('v33', <String, double>{'a.png': 9});
      expect(ledger.versions, <String>['v32', 'v33']);
      expect(ledger.latestVersion, 'v33');
      expect(ledger.screens.single.points.length, 2);
    });

    test('alerts sorted worst first', () {
      final SukoonSlopHistoryLedgerV33 ledger = SukoonSlopHistoryLedgerV33()
        ..recordScores('v32', <String, double>{'small.png': 0, 'big.png': 0})
        ..recordScores('v33', <String, double>{'small.png': 6, 'big.png': 25});
      final List<SukoonSlopTrendV33> alerts =
          const SukoonSlopHistoryAnalyzerV33().alerts(ledger.screens);
      expect(alerts.map((SukoonSlopTrendV33 t) => t.screen), <String>[
        'big.png',
        'small.png',
      ]);
    });

    test('Python-shape JSON round-trip', () {
      // Exactly the shape tool/slop_history.py writes, estimate
      // and metrics included (metrics are ignored on decode).
      const String encoded = '''
{"version": 1, "score_definition": "...", "entries": [
  {"version": "v28-baseline", "source": "slop_baseline.json",
   "files": {"01-home.png": {"score": 10.0, "passed": false,
     "score_kind": "baseline-estimate", "findings_count": 1,
     "findings": ["gradient-ish variance"], "metrics": null}}},
  {"version": "v33", "source": "sukoon-ui-v33-screenshots",
   "files": {"01-home.png": {"score": 12.3, "passed": false,
     "score_kind": "measured", "findings_count": 1,
     "findings": ["gradient-ish variance"],
     "metrics": {"mode": "light", "gradient_score": 0.705}}}}
]}''';
      final SukoonSlopHistoryLedgerV33 ledger =
          SukoonSlopHistoryLedgerV33.decode(encoded);
      expect(ledger.versions, <String>['v28-baseline', 'v33']);
      final SukoonSlopScreenHistoryV33 home = ledger.screens.single;
      expect(home.points.first.isEstimate, isTrue);
      expect(home.latest!.score, 12.3);
      // One measured point only: insufficient, not a fake alert.
      expect(
        const SukoonSlopHistoryAnalyzerV33().analyzeScreen(home).status,
        SukoonSlopTrendStatusV33.insufficient,
      );
      final Map<String, Object?> again =
          jsonDecode(ledger.exportJson()) as Map<String, Object?>;
      final List<Object?> entries = again['entries']! as List<Object?>;
      expect(entries.length, 2);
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
        () => SukoonSlopHistoryLedgerV33.decode('{"nope": true}'),
        throwsFormatException,
      );
    });

    test('demo ledger: one creep, one recovery, one stable', () {
      final SukoonSlopHistoryLedgerV33 demo = SukoonSlopHistoryLedgerV33.demo();
      final List<SukoonSlopTrendV33> trends =
          const SukoonSlopHistoryAnalyzerV33().analyzeAll(demo.screens);
      final Map<String, SukoonSlopTrendStatusV33> byScreen =
          <String, SukoonSlopTrendStatusV33>{
            for (final SukoonSlopTrendV33 t in trends) t.screen: t.status,
          };
      expect(byScreen['01-home.png'], SukoonSlopTrendStatusV33.alert);
      expect(byScreen['300-checkout.png'], SukoonSlopTrendStatusV33.improving);
      expect(byScreen['226-v28-hub.png'], SukoonSlopTrendStatusV33.stable);
    });
  });

  group('widget', () {
    testWidgets('ledger card shows alert, verdicts, Arabic digits', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SukoonSlopHistoryLedgerCardV33(
              ledger: SukoonSlopHistoryLedgerV33.demo(),
            ),
          ),
        ),
      );
      expect(find.textContaining('سجل درجات السلوب'), findsOneWidget);
      expect(find.textContaining('شاشة بتتدهور'), findsOneWidget);
      expect(find.text('01-home.png'), findsOneWidget);
      expect(find.textContaining('بيتدهور'), findsOneWidget);
      expect(find.textContaining('بيتحسّن (التغيّر'), findsOneWidget);
      expect(find.textContaining('١٥٫٤'), findsOneWidget);
    });

    testWidgets('empty ledger renders honestly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SukoonSlopHistoryLedgerCardV33(
              ledger: SukoonSlopHistoryLedgerV33(),
            ),
          ),
        ),
      );
      expect(find.textContaining('مفيش شاشة بتتدهور'), findsOneWidget);
    });
  });
}
