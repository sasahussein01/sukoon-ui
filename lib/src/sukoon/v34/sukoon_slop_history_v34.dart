// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v34 — slop score history: the ledger behind the gate.
///
/// The anti-slop checker judges one screenshot, the gate judges a
/// release, the diff judges a PR. None of them remembers. This is
/// the memory, mirroring `tool/slop_history.py` exactly (same
/// score, same rules, same JSON shape as `tool/slop_history.json`)
/// so a host app, a design dashboard, or another agent can read
/// the committed ledger and reach the same verdict as CI:
///
///  * [SukoonSlopHistoryLedgerV34] — per-version, per-screen
///    scores. Score = the report's severity (findings ×10 +
///    loudness terms); higher is worse, 0-ish is calm.
///  * [SukoonSlopHistoryAnalyzerV34] — degradation detection: a
///    screen alerts when its score worsened by >= threshold
///    (default 5) across the last [window] versions (default 3),
///    or when the least-squares slope over that window is
///    positive across >= 3 measured points — slow creep counts.
///  * Baseline-seeded points are estimates (findings ×10, no
///    metrics) and are shown but never feed the Δ/slope maths:
///    comparing an estimate against a measured score would
///    fabricate degradation. A screen with < 2 measured points
///    reports `insufficient`, never a fake clean bill. Any
///    decoded `score_kind` other than `measured` is an estimate.
///  * Measurement runs (v34): [SukoonSlopHistoryLedgerV34]
///    `.appendMeasurementRun` appends one measured point per
///    screenshot file for a new release (append-only; `replace`
///    may only re-record the latest run) and returns a
///    [SukoonSlopMeasurementRunV34] judging that run against
///    prior *measured* points only — Δ vs the previous measured
///    point, window Δ/slope alerts, new screens (no prior
///    measured point; a prior estimate does not make a screen
///    continuing) and previously measured screens missing from
///    the run (listed, never alerted on stale points). This
///    mirrors `--record-run` / `--analyze-run` in the Python
///    tool, which scans the real screenshots dir; here the host
///    feeds the measured scores in.
///  * [SukoonSlopHistoryLedgerCardV34] — the ledger as calm
///    ledger rows (docs/ANTI_SLOP.md): solid surface, one sage
///    accent, gold only as the seed micro-mark, Arabic verdicts.
///
/// Pure local logic: no I/O, no clock, no network. The host feeds
/// scores in (or decodes the Python tool's JSON) and renders.
library;

import 'dart:convert';

import 'package:flutter/material.dart';

/// Version stamp for v34 slop-history artifacts.
const String sukoonSlopHistoryV34Version = '34.0.0';

// Palette (file-local, mirrors v27–v33 anti-slop tokens) ---------------------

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
/// `v28` < `34.0.0`. Throws [ArgumentError] on anything else, so
/// a typo'd label fails loudly instead of sorting somewhere odd.
/// Mirrors `version_key` in tool/slop_history.py.
List<int> sukoonSlopVersionKeyV34(String version) {
  final RegExpMatch? m = _versionRe.firstMatch(version.trim());
  if (m == null) {
    throw ArgumentError.value(
      version,
      'version',
      'expected v34, 34.0.0, v6.1 or v28-baseline',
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
int sukoonSlopVersionCompareV34(String a, String b) {
  final List<int> ka = sukoonSlopVersionKeyV34(a);
  final List<int> kb = sukoonSlopVersionKeyV34(b);
  for (int i = 0; i < ka.length; i++) {
    if (ka[i] != kb[i]) return ka[i].compareTo(kb[i]);
  }
  return 0;
}

/// Least-squares slope (score per version step) of a series.
/// Fewer than 2 points slope 0. Mirrors `trend_slope` in Python.
double sukoonSlopTrendSlopeV34(List<double> scores) {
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
enum SukoonSlopScoreKindV34 { measured, baselineEstimate }

/// One screen's score in one version.
class SukoonSlopScorePointV34 {
  SukoonSlopScorePointV34({
    required this.version,
    required this.score,
    required this.passed,
    this.kind = SukoonSlopScoreKindV34.measured,
    this.findingsCount = 0,
    List<String> findings = const <String>[],
  }) : findings = List<String>.unmodifiable(findings) {
    sukoonSlopVersionKeyV34(version); // validates the label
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
  final SukoonSlopScoreKindV34 kind;
  final int findingsCount;
  final List<String> findings;

  bool get isEstimate => kind == SukoonSlopScoreKindV34.baselineEstimate;

  Map<String, Object?> toJson() => <String, Object?>{
    'score': score,
    'passed': passed,
    'score_kind': isEstimate ? 'baseline-estimate' : 'measured',
    'findings_count': findingsCount,
    'findings': findings,
  };

  /// Decode one point from the Python ledger shape; [version]
  /// comes from the entry that holds the point.
  factory SukoonSlopScorePointV34.fromJson(
    String version,
    Map<String, Object?> json,
  ) => SukoonSlopScorePointV34(
    version: version,
    score: (json['score']! as num).toDouble(),
    passed: json['passed']! as bool,
    // Any kind other than 'measured' is an estimate and never
    // feeds the maths (mirrors the Python tool); a missing kind
    // is a legacy measured point.
    kind: json['score_kind'] == null || json['score_kind'] == 'measured'
        ? SukoonSlopScoreKindV34.measured
        : SukoonSlopScoreKindV34.baselineEstimate,
    findingsCount: (json['findings_count'] as num?)?.toInt() ?? 0,
    findings: <String>[
      for (final Object? f in (json['findings'] as List<Object?>?) ?? const [])
        f! as String,
    ],
  );
}

/// One screen's whole series, points in version order. Two
/// points for the same version throw [ArgumentError]: silently
/// keeping both would double-count that release in the trend.
class SukoonSlopScreenHistoryV34 {
  SukoonSlopScreenHistoryV34({
    required this.screen,
    required List<SukoonSlopScorePointV34> points,
  }) : points = List<SukoonSlopScorePointV34>.unmodifiable(
         <SukoonSlopScorePointV34>[...points]..sort(
           (SukoonSlopScorePointV34 a, SukoonSlopScorePointV34 b) =>
               sukoonSlopVersionCompareV34(a.version, b.version),
         ),
       ) {
    for (int i = 1; i < this.points.length; i++) {
      if (this.points[i].version == this.points[i - 1].version) {
        throw ArgumentError.value(
          this.points[i].version,
          'points',
          'duplicate version for screen $screen',
        );
      }
    }
  }

  /// Screenshot filename (the identity, as in the Python tools).
  final String screen;
  final List<SukoonSlopScorePointV34> points;

  List<SukoonSlopScorePointV34> get measuredPoints => <SukoonSlopScorePointV34>[
    for (final SukoonSlopScorePointV34 p in points)
      if (!p.isEstimate) p,
  ];

  SukoonSlopScorePointV34? get latest => points.isEmpty ? null : points.last;
}

/// Degradation rules; defaults mirror the Python CLI defaults.
/// No asserts: [validate] is the single check, called by every
/// analyzer/run entry point, in debug and release alike.
class SukoonSlopHistoryConfigV34 {
  const SukoonSlopHistoryConfigV34({
    this.threshold = 5,
    this.window = 3,
    this.slopeThreshold = 0,
  });

  /// Alert when Δ over the window >= this.
  final double threshold;

  /// Versions looked back per screen (present points only).
  final int window;

  /// Alert when trend slope/version > this (>= 3 points).
  final double slopeThreshold;

  /// Runtime check: mirrors the Python tool raising on
  /// invalid parameters.
  void validate() {
    if (window < 2) {
      throw ArgumentError.value(window, 'window', 'must be at least 2');
    }
    if (threshold.isNaN || threshold.isInfinite || threshold < 0) {
      throw ArgumentError.value(
        threshold,
        'threshold',
        'must be finite and >= 0',
      );
    }
    if (slopeThreshold.isNaN || slopeThreshold.isInfinite) {
      throw ArgumentError.value(
        slopeThreshold,
        'slopeThreshold',
        'must be finite',
      );
    }
  }
}

enum SukoonSlopTrendStatusV34 { alert, improving, stable, insufficient }

/// Why a screen alerted: `threshold` and/or `trend`.
enum SukoonSlopAlertReasonV34 { threshold, trend }

/// One screen's degradation verdict.
class SukoonSlopTrendV34 {
  const SukoonSlopTrendV34({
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
  final SukoonSlopTrendStatusV34 status;
  final String? latestVersion;
  final double? latestScore;
  final int measuredPoints;

  /// Latest minus earliest score inside the window; null when
  /// there are not enough measured points to judge.
  final double? deltaWindow;
  final double? slopePerVersion;
  final List<String> windowVersions;
  final List<SukoonSlopAlertReasonV34> reasons;
  final String verdictAr;
  final String verdictEn;

  bool get isAlert => status == SukoonSlopTrendStatusV34.alert;
}

/// The degradation detector. Same maths as `analyze_file` /
/// `analyze_history` in tool/slop_history.py.
class SukoonSlopHistoryAnalyzerV34 {
  const SukoonSlopHistoryAnalyzerV34([
    this.config = const SukoonSlopHistoryConfigV34(),
  ]);

  final SukoonSlopHistoryConfigV34 config;

  SukoonSlopTrendV34 analyzeScreen(SukoonSlopScreenHistoryV34 history) {
    config.validate();
    final List<SukoonSlopScorePointV34> measured = history.measuredPoints;
    final SukoonSlopScorePointV34? latest = history.latest;
    if (measured.length < 2) {
      return SukoonSlopTrendV34(
        screen: history.screen,
        status: SukoonSlopTrendStatusV34.insufficient,
        latestVersion: latest?.version,
        latestScore: latest?.score,
        measuredPoints: measured.length,
        deltaWindow: null,
        slopePerVersion: null,
        windowVersions: const <String>[],
        reasons: const <SukoonSlopAlertReasonV34>[],
        verdictAr: 'لسه مفيش نسخ مقاسة كفاية للحكم على الاتجاه.',
        verdictEn: 'Not enough measured versions yet to judge a trend.',
      );
    }
    final List<SukoonSlopScorePointV34> recent =
        measured.length <= config.window
        ? measured
        : measured.sublist(measured.length - config.window);
    final List<double> scores = <double>[
      for (final SukoonSlopScorePointV34 p in recent) p.score,
    ];
    final double delta = _round(scores.last - scores.first, 3);
    final double slope = _round(sukoonSlopTrendSlopeV34(scores), 4);
    final List<SukoonSlopAlertReasonV34> reasons = <SukoonSlopAlertReasonV34>[];
    if (delta >= config.threshold) {
      reasons.add(SukoonSlopAlertReasonV34.threshold);
    }
    // Trend needs >= 3 points: with 2, slope is just Δ restated.
    if (scores.length >= 3 && slope > config.slopeThreshold && delta > 0) {
      reasons.add(SukoonSlopAlertReasonV34.trend);
    }
    final SukoonSlopTrendStatusV34 status = reasons.isNotEmpty
        ? SukoonSlopTrendStatusV34.alert
        : (delta < 0 || slope < 0)
        ? SukoonSlopTrendStatusV34.improving
        : SukoonSlopTrendStatusV34.stable;
    final String deltaAr = '${delta > 0 ? '+' : ''}${_arabicDecimal(delta)}';
    final (String verdictAr, String verdictEn) = switch (status) {
      SukoonSlopTrendStatusV34.alert => (
        'بيتدهور: الدرجة بتسوء (التغيّر $deltaAr، '
            'والميل ${_arabicDecimal(slope)} لكل نسخة).',
        'Degrading (Δ ${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)}, '
            'slope ${slope >= 0 ? '+' : ''}${slope.toStringAsFixed(2)}/version).',
      ),
      SukoonSlopTrendStatusV34.improving => (
        'بيتحسّن (التغيّر $deltaAr في آخر نسخ).',
        'Improving (Δ ${delta.toStringAsFixed(1)} over the window).',
      ),
      SukoonSlopTrendStatusV34.stable => (
        'ثابت — مفيش تغيّر يذكر.',
        'Stable — no meaningful change.',
      ),
      SukoonSlopTrendStatusV34.insufficient => ('', ''),
    };
    return SukoonSlopTrendV34(
      screen: history.screen,
      status: status,
      latestVersion: latest?.version,
      latestScore: latest?.score,
      measuredPoints: measured.length,
      deltaWindow: delta,
      slopePerVersion: slope,
      windowVersions: <String>[
        for (final SukoonSlopScorePointV34 p in recent) p.version,
      ],
      reasons: List<SukoonSlopAlertReasonV34>.unmodifiable(reasons),
      verdictAr: verdictAr,
      verdictEn: verdictEn,
    );
  }

  /// Verdicts for every screen, sorted by screen name.
  List<SukoonSlopTrendV34> analyzeAll(
    Iterable<SukoonSlopScreenHistoryV34> histories,
  ) {
    final List<SukoonSlopTrendV34> out =
        <SukoonSlopTrendV34>[
          for (final SukoonSlopScreenHistoryV34 h in histories)
            analyzeScreen(h),
        ]..sort(
          (SukoonSlopTrendV34 a, SukoonSlopTrendV34 b) =>
              a.screen.compareTo(b.screen),
        );
    return out;
  }

  /// Only the degrading screens, worst Δ first (CI gate view).
  List<SukoonSlopTrendV34> alerts(
    Iterable<SukoonSlopScreenHistoryV34> histories,
  ) {
    final List<SukoonSlopTrendV34> out =
        <SukoonSlopTrendV34>[
          for (final SukoonSlopTrendV34 t in analyzeAll(histories))
            if (t.isAlert) t,
        ]..sort((SukoonSlopTrendV34 a, SukoonSlopTrendV34 b) {
          final int byDelta = (b.deltaWindow ?? 0).compareTo(
            a.deltaWindow ?? 0,
          );
          return byDelta != 0 ? byDelta : a.screen.compareTo(b.screen);
        });
    return out;
  }
}

/// One screen's verdict inside a measurement run: the window
/// trend plus its Δ vs the previous *measured* point. Mirrors
/// one file row of `analyze_measurement_run` in Python.
class SukoonSlopRunTrendV34 {
  const SukoonSlopRunTrendV34({
    required this.trend,
    required this.score,
    required this.passed,
    required this.isEstimate,
    required this.priorMeasuredVersion,
    required this.priorMeasuredScore,
    required this.deltaVsPrior,
    required this.isNewMeasured,
    required this.priorEstimateOnly,
  });

  /// Window Δ/slope verdict (series truncated at the run).
  final SukoonSlopTrendV34 trend;

  /// This run's score for the screen; higher is worse.
  final double score;
  final bool passed;
  final bool isEstimate;

  /// Previous measured point, or null when this run is the
  /// screen's first measurement.
  final String? priorMeasuredVersion;
  final double? priorMeasuredScore;

  /// Score minus [priorMeasuredScore]; null for a new screen.
  final double? deltaVsPrior;

  /// First measured point for this screen in this run.
  final bool isNewMeasured;

  /// The screen existed before only as an estimate, which never
  /// feeds the maths — it still counts as new.
  final bool priorEstimateOnly;

  String get screen => trend.screen;
  SukoonSlopTrendStatusV34 get status => trend.status;
  bool get isAlert => trend.isAlert;
  List<SukoonSlopAlertReasonV34> get reasons => trend.reasons;
}

/// A whole measurement run judged against prior measured points:
/// the v34 release gate. Mirrors the `analyze_measurement_run`
/// report in `tool/slop_history.py`.
class SukoonSlopMeasurementRunV34 {
  SukoonSlopMeasurementRunV34({
    required this.version,
    required this.source,
    required List<SukoonSlopRunTrendV34> files,
    required List<String> missingMeasured,
    required List<String> missingEstimateOnly,
  }) : files = List<SukoonSlopRunTrendV34>.unmodifiable(files),
       missingMeasured = List<String>.unmodifiable(missingMeasured),
       missingEstimateOnly = List<String>.unmodifiable(missingEstimateOnly);

  final String version;
  final String? source;

  /// One row per screenshot file in the run, sorted by screen.
  final List<SukoonSlopRunTrendV34> files;

  /// Previously measured screens absent from this run: listed,
  /// never alerted on stale points, never failing the gate.
  final List<String> missingMeasured;

  /// Screens known before only as estimates and absent here.
  final List<String> missingEstimateOnly;

  int get filesRecorded => files.length;
  int get continuing =>
      files.where((SukoonSlopRunTrendV34 f) => f.deltaVsPrior != null).length;
  int get newMeasured =>
      files.where((SukoonSlopRunTrendV34 f) => f.isNewMeasured).length;
  int get priorEstimateOnlyCount =>
      files.where((SukoonSlopRunTrendV34 f) => f.priorEstimateOnly).length;
  int _count(SukoonSlopTrendStatusV34 s) =>
      files.where((SukoonSlopRunTrendV34 f) => f.status == s).length;
  int get improving => _count(SukoonSlopTrendStatusV34.improving);
  int get stable => _count(SukoonSlopTrendStatusV34.stable);
  int get insufficient => _count(SukoonSlopTrendStatusV34.insufficient);

  /// Degrading screens, worst window Δ first.
  List<SukoonSlopRunTrendV34> get alerts =>
      <SukoonSlopRunTrendV34>[
        for (final SukoonSlopRunTrendV34 f in files)
          if (f.isAlert) f,
      ]..sort((SukoonSlopRunTrendV34 a, SukoonSlopRunTrendV34 b) {
        final int byDelta = (b.trend.deltaWindow ?? 0).compareTo(
          a.trend.deltaWindow ?? 0,
        );
        return byDelta != 0 ? byDelta : a.screen.compareTo(b.screen);
      });

  bool get gatePassed => alerts.isEmpty;

  double? get meanScore {
    final List<double> scores = <double>[
      for (final SukoonSlopRunTrendV34 f in files)
        if (!f.isEstimate) f.score,
    ];
    if (scores.isEmpty) return null;
    return _round(
      scores.reduce((double a, double b) => a + b) / scores.length,
      3,
    );
  }

  /// Mean Δ vs prior measured point, continuing screens only.
  double? get meanDeltaVsPrior {
    final List<double> deltas = <double>[
      for (final SukoonSlopRunTrendV34 f in files)
        if (f.deltaVsPrior != null) f.deltaVsPrior!,
    ];
    if (deltas.isEmpty) return null;
    return _round(
      deltas.reduce((double a, double b) => a + b) / deltas.length,
      3,
    );
  }

  SukoonSlopRunTrendV34? get worstRegression {
    SukoonSlopRunTrendV34? worst;
    for (final SukoonSlopRunTrendV34 f in files) {
      if (f.deltaVsPrior != null &&
          (worst == null || f.deltaVsPrior! > worst.deltaVsPrior!)) {
        worst = f;
      }
    }
    return worst;
  }

  SukoonSlopRunTrendV34? get bestImprovement {
    SukoonSlopRunTrendV34? best;
    for (final SukoonSlopRunTrendV34 f in files) {
      if (f.deltaVsPrior != null &&
          (best == null || f.deltaVsPrior! < best.deltaVsPrior!)) {
        best = f;
      }
    }
    return best;
  }

  String get verdictEn => gatePassed
      ? 'Measurement run $version: no degradation vs prior '
            'measured points ($continuing continuing, '
            '$newMeasured new, ${missingMeasured.length} missing).'
      : 'Measurement run $version: ${alerts.length} screen(s) '
            'degrading vs prior measured points.';

  String get verdictAr => gatePassed
      ? 'قياس $version: مفيش تدهور عن آخر قياس '
            '(مستمرة ${_arabicDigits(continuing)}، جديدة '
            '${_arabicDigits(newMeasured)}، غايبة '
            '${_arabicDigits(missingMeasured.length)}).'
      : 'قياس $version: ${_arabicDigits(alerts.length)} شاشة '
            'بتتدهور عن آخر قياس.';
}

/// The ledger: version entries of per-screen scores, in the exact
/// JSON shape `tool/slop_history.py` writes, so the committed
/// `tool/slop_history.json` decodes here unchanged.
class SukoonSlopHistoryLedgerV34 {
  SukoonSlopHistoryLedgerV34();

  /// version -> screen -> point
  final Map<String, Map<String, SukoonSlopScorePointV34>> _entries =
      <String, Map<String, SukoonSlopScorePointV34>>{};
  final Map<String, String?> _sources = <String, String?>{};

  List<String> get versions =>
      _entries.keys.toList()..sort(sukoonSlopVersionCompareV34);

  String? get latestVersion => versions.isEmpty ? null : versions.last;

  String? sourceOf(String version) => _sources[version];

  /// Record one version's scores. A duplicate version throws
  /// [StateError] unless [replace] — silently re-recording a
  /// release would rewrite the trend being gated on. Empty
  /// recordings and points whose own version disagrees with
  /// [version] throw [ArgumentError], before anything mutates.
  void record(
    String version,
    Map<String, SukoonSlopScorePointV34> scores, {
    String? source,
    bool replace = false,
  }) {
    sukoonSlopVersionKeyV34(version);
    if (scores.isEmpty) {
      throw ArgumentError.value(
        scores,
        'scores',
        'no screenshot scores to record',
      );
    }
    for (final MapEntry<String, SukoonSlopScorePointV34> e in scores.entries) {
      if (e.key.isEmpty) {
        throw ArgumentError.value(e.key, 'scores', 'empty screen name');
      }
      if (e.value.version != version) {
        throw ArgumentError.value(
          e.value.version,
          'scores',
          'point for ${e.key} belongs to ${e.value.version}, '
              'not $version',
        );
      }
    }
    if (_entries.containsKey(version) && !replace) {
      throw StateError(
        'version $version already recorded (pass replace: true)',
      );
    }
    _entries[version] = Map<String, SukoonSlopScorePointV34>.of(scores);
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
    <String, SukoonSlopScorePointV34>{
      for (final MapEntry<String, double> e in scores.entries)
        e.key: SukoonSlopScorePointV34(
          version: version,
          score: e.value,
          passed: e.value < 10,
        ),
    },
    source: source,
    replace: replace,
  );

  /// Judge one recorded [version] as a measurement run against
  /// prior *measured* points only. Later versions never
  /// contaminate the verdict. Throws [ArgumentError] when
  /// [version] was never recorded. Mirrors
  /// `analyze_measurement_run` in the Python tool.
  SukoonSlopMeasurementRunV34 analyzeRun(
    String version, {
    SukoonSlopHistoryConfigV34 config = const SukoonSlopHistoryConfigV34(),
  }) {
    config.validate();
    final Map<String, SukoonSlopScorePointV34>? runEntry = _entries[version];
    if (runEntry == null) {
      throw ArgumentError.value(
        version,
        'version',
        'not recorded (recorded: ${versions.join(', ')})',
      );
    }
    final SukoonSlopHistoryAnalyzerV34 analyzer = SukoonSlopHistoryAnalyzerV34(
      config,
    );
    // Series truncated at the run, per screen.
    final Map<String, List<SukoonSlopScorePointV34>> byScreen =
        <String, List<SukoonSlopScorePointV34>>{};
    final Set<String> priorMeasuredNames = <String>{};
    final Set<String> priorAnyNames = <String>{};
    for (final String v in versions) {
      final int cmp = sukoonSlopVersionCompareV34(v, version);
      if (cmp > 0) continue;
      _entries[v]!.forEach((String screen, SukoonSlopScorePointV34 p) {
        byScreen.putIfAbsent(screen, () => <SukoonSlopScorePointV34>[]).add(p);
        if (cmp < 0) {
          priorAnyNames.add(screen);
          if (!p.isEstimate) priorMeasuredNames.add(screen);
        }
      });
    }
    final List<String> names = runEntry.keys.toList()..sort();
    final List<SukoonSlopRunTrendV34> files = <SukoonSlopRunTrendV34>[];
    for (final String name in names) {
      final SukoonSlopScorePointV34 point = runEntry[name]!;
      final SukoonSlopScreenHistoryV34 history = SukoonSlopScreenHistoryV34(
        screen: name,
        points: byScreen[name]!,
      );
      final List<SukoonSlopScorePointV34> prior = <SukoonSlopScorePointV34>[
        for (final SukoonSlopScorePointV34 p in history.points)
          if (sukoonSlopVersionCompareV34(p.version, version) < 0) p,
      ];
      final List<SukoonSlopScorePointV34> priorMeasured =
          <SukoonSlopScorePointV34>[
            for (final SukoonSlopScorePointV34 p in prior)
              if (!p.isEstimate) p,
          ];
      final SukoonSlopScorePointV34? previous = priorMeasured.isEmpty
          ? null
          : priorMeasured.last;
      files.add(
        SukoonSlopRunTrendV34(
          trend: analyzer.analyzeScreen(history),
          score: point.score,
          passed: point.passed,
          isEstimate: point.isEstimate,
          priorMeasuredVersion: previous?.version,
          priorMeasuredScore: previous?.score,
          deltaVsPrior: previous == null || point.isEstimate
              ? null
              : _round(point.score - previous.score, 3),
          isNewMeasured: !point.isEstimate && previous == null,
          priorEstimateOnly: prior.isNotEmpty && previous == null,
        ),
      );
    }
    final Set<String> inRun = runEntry.keys.toSet();
    return SukoonSlopMeasurementRunV34(
      version: version,
      source: _sources[version],
      files: files,
      missingMeasured: priorMeasuredNames.difference(inRun).toList()..sort(),
      missingEstimateOnly:
          priorAnyNames
              .difference(priorMeasuredNames)
              .difference(inRun)
              .toList()
            ..sort(),
    );
  }

  /// Append a measurement run: one measured point per screenshot
  /// file for a new release, judged against prior measured
  /// points. Append-only — [version] must sort after every
  /// recorded version, except that [replace] may re-record the
  /// latest run; a mid-ledger rewrite would silently change
  /// every later trend (use [record] for a deliberate backfill).
  /// Estimate points are refused: a run is measured by
  /// definition. Mirrors `--record-run` in the Python tool,
  /// which scans the screenshots dir and feeds scores like these.
  SukoonSlopMeasurementRunV34 appendMeasurementRun(
    String version,
    Map<String, SukoonSlopScorePointV34> scores, {
    String? source,
    bool replace = false,
    SukoonSlopHistoryConfigV34 config = const SukoonSlopHistoryConfigV34(),
  }) {
    config.validate();
    sukoonSlopVersionKeyV34(version);
    for (final MapEntry<String, SukoonSlopScorePointV34> e in scores.entries) {
      if (e.value.isEstimate) {
        throw ArgumentError.value(
          e.key,
          'scores',
          'measurement run points must be measured, not estimates',
        );
      }
    }
    final String? latest = latestVersion;
    if (_entries.containsKey(version) && !replace) {
      throw StateError(
        'version $version already recorded (pass replace: true)',
      );
    }
    if (latest != null &&
        sukoonSlopVersionCompareV34(version, latest) <= 0 &&
        !(replace && version == latest)) {
      throw StateError(
        'measurement run $version does not append after the '
        'latest recorded version $latest (use record() for a '
        'backfill, or replace: true to re-record the latest run)',
      );
    }
    record(version, scores, source: source, replace: replace);
    return analyzeRun(version, config: config);
  }

  /// Convenience: append plain measured scores (passed when the
  /// score carries no finding: score < 10).
  SukoonSlopMeasurementRunV34 appendMeasurementScores(
    String version,
    Map<String, double> scores, {
    String? source,
    bool replace = false,
    SukoonSlopHistoryConfigV34 config = const SukoonSlopHistoryConfigV34(),
  }) => appendMeasurementRun(
    version,
    <String, SukoonSlopScorePointV34>{
      for (final MapEntry<String, double> e in scores.entries)
        e.key: SukoonSlopScorePointV34(
          version: version,
          score: e.value,
          passed: e.value < 10,
        ),
    },
    source: source,
    replace: replace,
    config: config,
  );

  /// Every screen's series across all recorded versions.
  List<SukoonSlopScreenHistoryV34> get screens {
    final Map<String, List<SukoonSlopScorePointV34>> byScreen =
        <String, List<SukoonSlopScorePointV34>>{};
    for (final String version in versions) {
      _entries[version]!.forEach((
        String screen,
        SukoonSlopScorePointV34 point,
      ) {
        byScreen
            .putIfAbsent(screen, () => <SukoonSlopScorePointV34>[])
            .add(point);
      });
    }
    final List<String> names = byScreen.keys.toList()..sort();
    return <SukoonSlopScreenHistoryV34>[
      for (final String name in names)
        SukoonSlopScreenHistoryV34(screen: name, points: byScreen[name]!),
    ];
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 1,
    'score_definition':
        'slop_report.severity: findings*10 + mean_saturation*4 + '
        'gradient_score*3 + saturated_share*5 + 5 if equal-card-stack '
        'flagged; higher is worse. Baseline-seeded points are '
        'findings*10 only (score_kind=baseline-estimate) and are '
        'excluded from degradation maths.',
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

  factory SukoonSlopHistoryLedgerV34.fromJson(Map<String, Object?> json) {
    final Object? rawEntries = json['entries'];
    if (rawEntries is! List<Object?>) {
      throw const FormatException(
        "slop history: expected an object with an 'entries' list",
      );
    }
    final SukoonSlopHistoryLedgerV34 ledger = SukoonSlopHistoryLedgerV34();
    for (final Object? raw in rawEntries) {
      final Map<String, Object?> entry = raw! as Map<String, Object?>;
      final String version = entry['version']! as String;
      final Map<String, Object?> files =
          entry['files']! as Map<String, Object?>;
      ledger.record(version, <String, SukoonSlopScorePointV34>{
        for (final MapEntry<String, Object?> e in files.entries)
          e.key: SukoonSlopScorePointV34.fromJson(
            version,
            e.value! as Map<String, Object?>,
          ),
      }, source: entry['source'] as String?);
    }
    return ledger;
  }

  static SukoonSlopHistoryLedgerV34 decode(String encoded) =>
      SukoonSlopHistoryLedgerV34.fromJson(
        jsonDecode(encoded) as Map<String, Object?>,
      );

  /// Sample ledger through the real record + measurement-run
  /// paths (labelled sample data in the demo): one screen
  /// creeping up into the v34 run, one recovering, one stable,
  /// one new in v34, one missing from the v34 run.
  factory SukoonSlopHistoryLedgerV34.demo() {
    final SukoonSlopHistoryLedgerV34 ledger = SukoonSlopHistoryLedgerV34();
    ledger.record('v28-baseline', <String, SukoonSlopScorePointV34>{
      '01-home.png': SukoonSlopScorePointV34(
        version: 'v28-baseline',
        score: 10,
        passed: false,
        kind: SukoonSlopScoreKindV34.baselineEstimate,
        findingsCount: 1,
      ),
    }, source: 'slop_baseline.json');
    ledger.recordScores('v32', <String, double>{
      '01-home.png': 12.3,
      '226-v28-hub.png': 1.2,
      '300-checkout.png': 14.0,
      '310-legacy.png': 2.0,
    }, source: 'sukoon-ui-v32-screenshots');
    ledger.recordScores('v33', <String, double>{
      '01-home.png': 13.1,
      '226-v28-hub.png': 1.2,
      '300-checkout.png': 8.0,
      '310-legacy.png': 2.0,
    }, source: 'sukoon-ui-v33-screenshots');
    ledger.appendMeasurementScores('v34', <String, double>{
      '01-home.png': 15.4,
      '226-v28-hub.png': 1.2,
      '300-checkout.png': 3.0,
      '340-v34-hub.png': 1.0,
    }, source: 'sukoon-ui-v34-screenshots');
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
class SukoonSlopHistoryLedgerCardV34 extends StatelessWidget {
  const SukoonSlopHistoryLedgerCardV34({
    super.key,
    required this.ledger,
    this.config = const SukoonSlopHistoryConfigV34(),
    this.maxRows = 6,
  });

  final SukoonSlopHistoryLedgerV34 ledger;
  final SukoonSlopHistoryConfigV34 config;
  final int maxRows;

  @override
  Widget build(BuildContext context) {
    final SukoonSlopHistoryAnalyzerV34 analyzer = SukoonSlopHistoryAnalyzerV34(
      config,
    );
    final List<SukoonSlopTrendV34> trends = analyzer.analyzeAll(ledger.screens);
    final List<SukoonSlopTrendV34> alerts = <SukoonSlopTrendV34>[
      for (final SukoonSlopTrendV34 t in trends)
        if (t.isAlert) t,
    ];
    final int improving = trends
        .where(
          (SukoonSlopTrendV34 t) =>
              t.status == SukoonSlopTrendStatusV34.improving,
        )
        .length;
    final List<SukoonSlopTrendV34> shown = <SukoonSlopTrendV34>[
      ...alerts,
      for (final SukoonSlopTrendV34 t in trends)
        if (!t.isAlert) t,
    ].take(maxRows).toList();
    final String? latest = ledger.latestVersion;
    final SukoonSlopMeasurementRunV34? run = latest == null
        ? null
        : ledger.analyzeRun(latest, config: config);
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
          if (run != null)
            Text(
              'آخر قياس ${run.version}: مستمرة '
              '${_arabicDigits(run.continuing)} — جديدة '
              '${_arabicDigits(run.newMeasured)} — غايبة '
              '${_arabicDigits(run.missingMeasured.length)}.',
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
