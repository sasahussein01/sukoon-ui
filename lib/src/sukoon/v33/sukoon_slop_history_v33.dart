// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v33 — slop score history: the ledger behind the gate.
///
/// The anti-slop checker judges one screenshot, the gate judges a
/// release, the diff judges a PR. None of them remembers. This is
/// the memory, mirroring `tool/slop_history.py` exactly (same
/// score, same rules, same JSON shape as `tool/slop_history.json`)
/// so a host app, a design dashboard, or another agent can read
/// the committed ledger and reach the same verdict as CI:
///
///  * [SukoonSlopHistoryLedgerV33] — per-version, per-screen
///    scores. Score = the report's severity (findings ×10 +
///    loudness terms); higher is worse, 0-ish is calm.
///  * [SukoonSlopHistoryAnalyzerV33] — degradation detection: a
///    screen alerts when its score worsened by >= threshold
///    (default 5) across the last [window] versions (default 3),
///    or when the least-squares slope over that window is
///    positive across >= 3 measured points — slow creep counts.
///  * Baseline-seeded points are estimates (findings ×10, no
///    metrics) and are shown but never feed the Δ/slope maths:
///    comparing an estimate against a measured score would
///    fabricate degradation. A screen with < 2 measured points
///    reports `insufficient`, never a fake clean bill.
///  * [SukoonSlopHistoryLedgerCardV33] — the ledger as calm
///    ledger rows (docs/ANTI_SLOP.md): solid surface, one sage
///    accent, gold only as the seed micro-mark, Arabic verdicts.
///
/// Pure local logic: no I/O, no clock, no network. The host feeds
/// scores in (or decodes the Python tool's JSON) and renders.
library;

import 'dart:convert';

import 'package:flutter/material.dart';

/// Version stamp for v33 slop-history artifacts.
const String sukoonSlopHistoryV33Version = '33.0.0';

// Palette (file-local, mirrors v27–v32 anti-slop tokens) ---------------------

const Color _ink = Color(0xFF15231A);
const Color _sage = Color(0xFF3E5C48);
const Color _muted = Color(0xFF5A6A5C);
const Color _gold = Color(0xFFC9A86A);
const Color _hairline = Color(0xFFD8D2BE);
const Color _surface = Color(0xFFFBF8EE);
const Color _alert = Color(0xFF9C4A2F);

const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

/// Arabic body: line-height 1.8, no letter-spacing, ever.
TextStyle _body(double size, FontWeight w, Color c) => TextStyle(
  fontFamilyFallback: _fontFallback,
  fontSize: size,
  fontWeight: w,
  color: c,
  height: 1.8,
);

TextStyle _title(double size, Color c) => TextStyle(
  fontFamilyFallback: _fontFallback,
  fontSize: size,
  fontWeight: FontWeight.w800,
  color: c,
  height: 1.35,
);

BorderRadiusDirectional _petal(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

String _arabicDigits(int v) {
  final String sign = v < 0 ? '−' : '';
  return '$sign${v.abs().toString().split('').map((String d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join()}';
}

/// One-decimal Arabic number: 2.5 → «٢٫٥», 3.0 → «٣».
String _arabicDecimal(double v) {
  final String fixed = v.toStringAsFixed(1);
  final List<String> parts = fixed.split('.');
  final int whole = int.parse(parts[0]);
  if (parts[1] == '0') return _arabicDigits(whole);
  return '${_arabicDigits(whole)}٫${_arabicDigits(int.parse(parts[1]))}';
}

double _round(double v, int places) {
  final double f = places == 3 ? 1000 : 10000;
  return (v * f).round() / f;
}

// Version labels --------------------------------------------------------------

final RegExp _versionRe = RegExp(
  r'^v?(\d+)(?:\.(\d+))?(?:\.(\d+))?(-baseline)?$',
  caseSensitive: false,
);

/// Sort key parts for a version label: `v6.1` < `v28-baseline` <
/// `v28` < `33.0.0`. Throws [ArgumentError] on anything else, so
/// a typo'd label fails loudly instead of sorting somewhere odd.
/// Mirrors `version_key` in tool/slop_history.py.
List<int> sukoonSlopVersionKeyV33(String version) {
  final RegExpMatch? m = _versionRe.firstMatch(version.trim());
  if (m == null) {
    throw ArgumentError.value(
      version,
      'version',
      'expected v33, 33.0.0, v6.1 or v28-baseline',
    );
  }
  return <int>[
    int.parse(m.group(1)!),
    int.parse(m.group(2) ?? '0'),
    int.parse(m.group(3) ?? '0'),
    m.group(4) == null ? 1 : 0,
  ];
}

/// Comparator for version labels, for [List.sort].
int sukoonSlopVersionCompareV33(String a, String b) {
  final List<int> ka = sukoonSlopVersionKeyV33(a);
  final List<int> kb = sukoonSlopVersionKeyV33(b);
  for (int i = 0; i < ka.length; i++) {
    if (ka[i] != kb[i]) return ka[i].compareTo(kb[i]);
  }
  return 0;
}

/// Least-squares slope (score per version step) of a series.
/// Fewer than 2 points slope 0. Mirrors `trend_slope` in Python.
double sukoonSlopTrendSlopeV33(List<double> scores) {
  final int n = scores.length;
  if (n < 2) return 0;
  final double meanX = (n - 1) / 2;
  final double meanY = scores.reduce((double a, double b) => a + b) / n;
  double denom = 0;
  double numer = 0;
  for (int x = 0; x < n; x++) {
    denom += (x - meanX) * (x - meanX);
    numer += (x - meanX) * (scores[x] - meanY);
  }
  return denom == 0 ? 0 : numer / denom;
}

// Model -----------------------------------------------------------------------

/// How a score was obtained. Estimates come from seeding the
/// legacy baseline (findings ×10, no metrics) and never feed the
/// degradation maths.
enum SukoonSlopScoreKindV33 { measured, baselineEstimate }

/// One screen's score in one version.
class SukoonSlopScorePointV33 {
  SukoonSlopScorePointV33({
    required this.version,
    required this.score,
    required this.passed,
    this.kind = SukoonSlopScoreKindV33.measured,
    this.findingsCount = 0,
    List<String> findings = const <String>[],
  }) : findings = List<String>.unmodifiable(findings) {
    sukoonSlopVersionKeyV33(version); // validates the label
    if (score.isNaN || score.isInfinite || score < 0) {
      throw ArgumentError.value(score, 'score', 'must be finite and >= 0');
    }
    if (findingsCount < 0) {
      throw ArgumentError.value(findingsCount, 'findingsCount');
    }
  }

  final String version;

  /// Severity score; higher is worse.
  final double score;
  final bool passed;
  final SukoonSlopScoreKindV33 kind;
  final int findingsCount;
  final List<String> findings;

  bool get isEstimate => kind == SukoonSlopScoreKindV33.baselineEstimate;

  Map<String, Object?> toJson() => <String, Object?>{
    'score': score,
    'passed': passed,
    'score_kind': isEstimate ? 'baseline-estimate' : 'measured',
    'findings_count': findingsCount,
    'findings': findings,
  };

  /// Decode one point from the Python ledger shape; [version]
  /// comes from the entry that holds the point.
  factory SukoonSlopScorePointV33.fromJson(
    String version,
    Map<String, Object?> json,
  ) => SukoonSlopScorePointV33(
    version: version,
    score: (json['score']! as num).toDouble(),
    passed: json['passed']! as bool,
    kind: json['score_kind'] == 'baseline-estimate'
        ? SukoonSlopScoreKindV33.baselineEstimate
        : SukoonSlopScoreKindV33.measured,
    findingsCount: (json['findings_count'] as num?)?.toInt() ?? 0,
    findings: <String>[
      for (final Object? f in (json['findings'] as List<Object?>?) ?? const [])
        f! as String,
    ],
  );
}

/// One screen's whole series, points in version order.
class SukoonSlopScreenHistoryV33 {
  SukoonSlopScreenHistoryV33({
    required this.screen,
    required List<SukoonSlopScorePointV33> points,
  }) : points = List<SukoonSlopScorePointV33>.unmodifiable(
         <SukoonSlopScorePointV33>[...points]..sort(
           (SukoonSlopScorePointV33 a, SukoonSlopScorePointV33 b) =>
               sukoonSlopVersionCompareV33(a.version, b.version),
         ),
       );

  /// Screenshot filename (the identity, as in the Python tools).
  final String screen;
  final List<SukoonSlopScorePointV33> points;

  List<SukoonSlopScorePointV33> get measuredPoints => <SukoonSlopScorePointV33>[
    for (final SukoonSlopScorePointV33 p in points)
      if (!p.isEstimate) p,
  ];

  SukoonSlopScorePointV33? get latest => points.isEmpty ? null : points.last;
}

/// Degradation rules; defaults mirror the Python CLI defaults.
class SukoonSlopHistoryConfigV33 {
  const SukoonSlopHistoryConfigV33({
    this.threshold = 5,
    this.window = 3,
    this.slopeThreshold = 0,
  }) : assert(threshold >= 0),
       assert(window >= 2);

  /// Alert when Δ over the window >= this.
  final double threshold;

  /// Versions looked back per screen (present points only).
  final int window;

  /// Alert when trend slope/version > this (>= 3 points).
  final double slopeThreshold;
}

enum SukoonSlopTrendStatusV33 { alert, improving, stable, insufficient }

/// Why a screen alerted: `threshold` and/or `trend`.
enum SukoonSlopAlertReasonV33 { threshold, trend }

/// One screen's degradation verdict.
class SukoonSlopTrendV33 {
  const SukoonSlopTrendV33({
    required this.screen,
    required this.status,
    required this.latestVersion,
    required this.latestScore,
    required this.measuredPoints,
    required this.deltaWindow,
    required this.slopePerVersion,
    required this.windowVersions,
    required this.reasons,
    required this.verdictAr,
    required this.verdictEn,
  });

  final String screen;
  final SukoonSlopTrendStatusV33 status;
  final String? latestVersion;
  final double? latestScore;
  final int measuredPoints;

  /// Latest minus earliest score inside the window; null when
  /// there are not enough measured points to judge.
  final double? deltaWindow;
  final double? slopePerVersion;
  final List<String> windowVersions;
  final List<SukoonSlopAlertReasonV33> reasons;
  final String verdictAr;
  final String verdictEn;

  bool get isAlert => status == SukoonSlopTrendStatusV33.alert;
}

/// The degradation detector. Same maths as `analyze_file` /
/// `analyze_history` in tool/slop_history.py.
class SukoonSlopHistoryAnalyzerV33 {
  const SukoonSlopHistoryAnalyzerV33([
    this.config = const SukoonSlopHistoryConfigV33(),
  ]);

  final SukoonSlopHistoryConfigV33 config;

  SukoonSlopTrendV33 analyzeScreen(SukoonSlopScreenHistoryV33 history) {
    final List<SukoonSlopScorePointV33> measured = history.measuredPoints;
    final SukoonSlopScorePointV33? latest = history.latest;
    if (measured.length < 2) {
      return SukoonSlopTrendV33(
        screen: history.screen,
        status: SukoonSlopTrendStatusV33.insufficient,
        latestVersion: latest?.version,
        latestScore: latest?.score,
        measuredPoints: measured.length,
        deltaWindow: null,
        slopePerVersion: null,
        windowVersions: const <String>[],
        reasons: const <SukoonSlopAlertReasonV33>[],
        verdictAr: 'لسه مفيش نسخ مقاسة كفاية للحكم على الاتجاه.',
        verdictEn: 'Not enough measured versions yet to judge a trend.',
      );
    }
    final List<SukoonSlopScorePointV33> recent =
        measured.length <= config.window
        ? measured
        : measured.sublist(measured.length - config.window);
    final List<double> scores = <double>[
      for (final SukoonSlopScorePointV33 p in recent) p.score,
    ];
    final double delta = _round(scores.last - scores.first, 3);
    final double slope = _round(sukoonSlopTrendSlopeV33(scores), 4);
    final List<SukoonSlopAlertReasonV33> reasons = <SukoonSlopAlertReasonV33>[];
    if (delta >= config.threshold) {
      reasons.add(SukoonSlopAlertReasonV33.threshold);
    }
    // Trend needs >= 3 points: with 2, slope is just Δ restated.
    if (scores.length >= 3 && slope > config.slopeThreshold && delta > 0) {
      reasons.add(SukoonSlopAlertReasonV33.trend);
    }
    final SukoonSlopTrendStatusV33 status = reasons.isNotEmpty
        ? SukoonSlopTrendStatusV33.alert
        : (delta < 0 || slope < 0)
        ? SukoonSlopTrendStatusV33.improving
        : SukoonSlopTrendStatusV33.stable;
    final String deltaAr = '${delta > 0 ? '+' : ''}${_arabicDecimal(delta)}';
    final (String verdictAr, String verdictEn) = switch (status) {
      SukoonSlopTrendStatusV33.alert => (
        'بيتدهور: الدرجة بتسوء (التغيّر $deltaAr، '
            'والميل ${_arabicDecimal(slope)} لكل نسخة).',
        'Degrading (Δ ${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)}, '
            'slope ${slope >= 0 ? '+' : ''}${slope.toStringAsFixed(2)}/version).',
      ),
      SukoonSlopTrendStatusV33.improving => (
        'بيتحسّن (التغيّر $deltaAr في آخر نسخ).',
        'Improving (Δ ${delta.toStringAsFixed(1)} over the window).',
      ),
      SukoonSlopTrendStatusV33.stable => (
        'ثابت — مفيش تغيّر يذكر.',
        'Stable — no meaningful change.',
      ),
      SukoonSlopTrendStatusV33.insufficient => ('', ''),
    };
    return SukoonSlopTrendV33(
      screen: history.screen,
      status: status,
      latestVersion: latest?.version,
      latestScore: latest?.score,
      measuredPoints: measured.length,
      deltaWindow: delta,
      slopePerVersion: slope,
      windowVersions: <String>[
        for (final SukoonSlopScorePointV33 p in recent) p.version,
      ],
      reasons: List<SukoonSlopAlertReasonV33>.unmodifiable(reasons),
      verdictAr: verdictAr,
      verdictEn: verdictEn,
    );
  }

  /// Verdicts for every screen, sorted by screen name.
  List<SukoonSlopTrendV33> analyzeAll(
    Iterable<SukoonSlopScreenHistoryV33> histories,
  ) {
    final List<SukoonSlopTrendV33> out =
        <SukoonSlopTrendV33>[
          for (final SukoonSlopScreenHistoryV33 h in histories)
            analyzeScreen(h),
        ]..sort(
          (SukoonSlopTrendV33 a, SukoonSlopTrendV33 b) =>
              a.screen.compareTo(b.screen),
        );
    return out;
  }

  /// Only the degrading screens, worst Δ first (CI gate view).
  List<SukoonSlopTrendV33> alerts(
    Iterable<SukoonSlopScreenHistoryV33> histories,
  ) {
    final List<SukoonSlopTrendV33> out =
        <SukoonSlopTrendV33>[
          for (final SukoonSlopTrendV33 t in analyzeAll(histories))
            if (t.isAlert) t,
        ]..sort((SukoonSlopTrendV33 a, SukoonSlopTrendV33 b) {
          final int byDelta = (b.deltaWindow ?? 0).compareTo(
            a.deltaWindow ?? 0,
          );
          return byDelta != 0 ? byDelta : a.screen.compareTo(b.screen);
        });
    return out;
  }
}

/// The ledger: version entries of per-screen scores, in the exact
/// JSON shape `tool/slop_history.py` writes, so the committed
/// `tool/slop_history.json` decodes here unchanged.
class SukoonSlopHistoryLedgerV33 {
  SukoonSlopHistoryLedgerV33();

  /// version -> screen -> point
  final Map<String, Map<String, SukoonSlopScorePointV33>> _entries =
      <String, Map<String, SukoonSlopScorePointV33>>{};
  final Map<String, String?> _sources = <String, String?>{};

  List<String> get versions =>
      _entries.keys.toList()..sort(sukoonSlopVersionCompareV33);

  String? get latestVersion => versions.isEmpty ? null : versions.last;

  /// Record one version's scores. A duplicate version throws
  /// [StateError] unless [replace] — silently re-recording a
  /// release would rewrite the trend being gated on.
  void record(
    String version,
    Map<String, SukoonSlopScorePointV33> scores, {
    String? source,
    bool replace = false,
  }) {
    sukoonSlopVersionKeyV33(version);
    if (_entries.containsKey(version) && !replace) {
      throw StateError(
        'version $version already recorded (pass replace: true)',
      );
    }
    _entries[version] = Map<String, SukoonSlopScorePointV33>.of(scores);
    _sources[version] = source;
  }

  /// Convenience: record plain scores (all measured, passed when
  /// the score carries no finding: score < 10).
  void recordScores(
    String version,
    Map<String, double> scores, {
    String? source,
    bool replace = false,
  }) => record(
    version,
    <String, SukoonSlopScorePointV33>{
      for (final MapEntry<String, double> e in scores.entries)
        e.key: SukoonSlopScorePointV33(
          version: version,
          score: e.value,
          passed: e.value < 10,
        ),
    },
    source: source,
    replace: replace,
  );

  /// Every screen's series across all recorded versions.
  List<SukoonSlopScreenHistoryV33> get screens {
    final Map<String, List<SukoonSlopScorePointV33>> byScreen =
        <String, List<SukoonSlopScorePointV33>>{};
    for (final String version in versions) {
      _entries[version]!.forEach((
        String screen,
        SukoonSlopScorePointV33 point,
      ) {
        byScreen
            .putIfAbsent(screen, () => <SukoonSlopScorePointV33>[])
            .add(point);
      });
    }
    final List<String> names = byScreen.keys.toList()..sort();
    return <SukoonSlopScreenHistoryV33>[
      for (final String name in names)
        SukoonSlopScreenHistoryV33(screen: name, points: byScreen[name]!),
    ];
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 1,
    'entries': <Object?>[
      for (final String version in versions)
        <String, Object?>{
          'version': version,
          'source': _sources[version],
          'files': <String, Object?>{
            for (final String screen
                in (_entries[version]!.keys.toList()..sort()))
              screen: _entries[version]![screen]!.toJson(),
          },
        },
    ],
  };

  String exportJson() => jsonEncode(toJson());

  factory SukoonSlopHistoryLedgerV33.fromJson(Map<String, Object?> json) {
    final Object? rawEntries = json['entries'];
    if (rawEntries is! List<Object?>) {
      throw const FormatException(
        "slop history: expected an object with an 'entries' list",
      );
    }
    final SukoonSlopHistoryLedgerV33 ledger = SukoonSlopHistoryLedgerV33();
    for (final Object? raw in rawEntries) {
      final Map<String, Object?> entry = raw! as Map<String, Object?>;
      final String version = entry['version']! as String;
      final Map<String, Object?> files =
          entry['files']! as Map<String, Object?>;
      ledger.record(version, <String, SukoonSlopScorePointV33>{
        for (final MapEntry<String, Object?> e in files.entries)
          e.key: SukoonSlopScorePointV33.fromJson(
            version,
            e.value! as Map<String, Object?>,
          ),
      }, source: entry['source'] as String?);
    }
    return ledger;
  }

  static SukoonSlopHistoryLedgerV33 decode(String encoded) =>
      SukoonSlopHistoryLedgerV33.fromJson(
        jsonDecode(encoded) as Map<String, Object?>,
      );

  /// Sample ledger through the real record path (labelled sample
  /// data in the demo): one screen creeping up, one recovering,
  /// one only baseline-seeded so far.
  factory SukoonSlopHistoryLedgerV33.demo() {
    final SukoonSlopHistoryLedgerV33 ledger = SukoonSlopHistoryLedgerV33();
    ledger.record('v28-baseline', <String, SukoonSlopScorePointV33>{
      '01-home.png': SukoonSlopScorePointV33(
        version: 'v28-baseline',
        score: 10,
        passed: false,
        kind: SukoonSlopScoreKindV33.baselineEstimate,
        findingsCount: 1,
      ),
    }, source: 'slop_baseline.json');
    ledger.recordScores('v31', <String, double>{
      '01-home.png': 12.3,
      '226-v28-hub.png': 1.2,
      '300-checkout.png': 14.0,
    });
    ledger.recordScores('v32', <String, double>{
      '01-home.png': 13.1,
      '226-v28-hub.png': 1.2,
      '300-checkout.png': 8.0,
    });
    ledger.recordScores('v33', <String, double>{
      '01-home.png': 15.4,
      '226-v28-hub.png': 1.2,
      '300-checkout.png': 3.0,
    });
    return ledger;
  }
}

// Widget ----------------------------------------------------------------------

class _Seed extends StatelessWidget {
  const _Seed();
  @override
  Widget build(BuildContext context) => Container(
    width: 7,
    height: 7,
    decoration: const BoxDecoration(color: _gold, shape: BoxShape.circle),
  );
}

/// The ledger as a calm panel: summary first, then one ledger row
/// per screen (alerts first) with its latest score, window Δ and
/// Arabic verdict. Solid surface, hairlines, no cards-in-cards.
class SukoonSlopHistoryLedgerCardV33 extends StatelessWidget {
  const SukoonSlopHistoryLedgerCardV33({
    super.key,
    required this.ledger,
    this.config = const SukoonSlopHistoryConfigV33(),
    this.maxRows = 6,
  });

  final SukoonSlopHistoryLedgerV33 ledger;
  final SukoonSlopHistoryConfigV33 config;
  final int maxRows;

  @override
  Widget build(BuildContext context) {
    final SukoonSlopHistoryAnalyzerV33 analyzer = SukoonSlopHistoryAnalyzerV33(
      config,
    );
    final List<SukoonSlopTrendV33> trends = analyzer.analyzeAll(ledger.screens);
    final List<SukoonSlopTrendV33> alerts = <SukoonSlopTrendV33>[
      for (final SukoonSlopTrendV33 t in trends)
        if (t.isAlert) t,
    ];
    final int improving = trends
        .where(
          (SukoonSlopTrendV33 t) =>
              t.status == SukoonSlopTrendStatusV33.improving,
        )
        .length;
    final List<SukoonSlopTrendV33> shown = <SukoonSlopTrendV33>[
      ...alerts,
      for (final SukoonSlopTrendV33 t in trends)
        if (!t.isAlert) t,
    ].take(maxRows).toList();
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: _petal(28),
        border: Border.all(color: _hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const _Seed(),
              const SizedBox(width: 8),
              Text(
                'سجل درجات السلوب — ${ledger.latestVersion ?? '—'}',
                style: _body(12.5, FontWeight.w800, _sage),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            alerts.isEmpty
                ? 'مفيش شاشة بتتدهور'
                : '${_arabicDigits(alerts.length)} شاشة بتتدهور',
            style: _title(22, _ink),
          ),
          Text(
            'بيتحسّن: ${_arabicDigits(improving)} — الدرجة الأعلى أسوأ، '
            'والتنبيه عند تدهور ${_arabicDecimal(config.threshold)} '
            'أو ميل موجب عبر آخر ${_arabicDigits(config.window)} نسخ.',
            style: _body(13, FontWeight.w500, _muted),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < shown.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: i == shown.length - 1
                    ? null
                    : const Border(bottom: BorderSide(color: _hairline)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 36,
                    child: Text(
                      _arabicDigits(i + 1).padLeft(2, '٠'),
                      style: _body(12.5, FontWeight.w800, _gold),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          shown[i].screen,
                          style: _body(15, FontWeight.w700, _ink),
                        ),
                        Text(
                          shown[i].verdictAr,
                          style: _body(
                            13,
                            FontWeight.w500,
                            shown[i].isAlert ? _alert : _muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    shown[i].latestScore == null
                        ? '—'
                        : _arabicDecimal(shown[i].latestScore!),
                    style: _body(
                      15,
                      FontWeight.w800,
                      shown[i].isAlert ? _alert : _ink,
                    ),
                  ),
                ],
              ),
            ),
          if (trends.length > shown.length)
            Text(
              'و${_arabicDigits(trends.length - shown.length)} شاشة كمان '
              'في السجل الكامل.',
              style: _body(13, FontWeight.w500, _muted),
            ),
        ],
      ),
    );
  }
}
