// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v35 — per-kit slop scores: where is the slop living?
///
/// The v34 history ledger judges degradation per screenshot file.
/// This model aggregates the same ledger per kit, mirroring
/// `tool/slop_kit_scores.py` exactly (same mapping, same rules,
/// same JSON shape, same Arabic summary lines) so a host app, a
/// design dashboard, or another agent reaches the same verdict
/// as CI:
///
///  * Every screenshot filename maps to exactly one bucket by the
///    ordered keyword table on [SukoonSlopKitV35] (first match
///    wins): the three new v35 kits (local-ai / privacy /
///    offline), the hubs and smart buckets, then the twelve
///    interactive kits shipped across v30–v33 (health/travel/
///    food, education/finance/productivity, social/commerce/
///    media, news/sports/real-estate). A file matching nothing
///    lands in `unmapped`, counted and listed with the same
///    statistics — never silently dropped.
///  * Per kit, for the latest measured run: file count, mean and
///    max severity score, worst file, ship-gate breaches, and
///    the trend vs the previous measured run (improved / stable /
///    degraded / insufficient). Score is the report severity
///    from the history ledger; higher is worse.
///  * Degradation alert when a kit's mean jumps by >= the
///    declared mean threshold (default 2 — a kit mean moving 2
///    points is a real shift, where the per-file threshold is
///    5), or when any file crosses the ship gate (default 5 —
///    the audit gate is <= 5/30, and on the committed v33/v34
///    ledgers severity <= 5 separates passed, max 3.268, from
///    failed, min > 10, exactly). "Crosses" means at/under the
///    gate in the previous measured run and over it now, or
///    newly measured already over it (`gate_breach_new`). A file
///    already over the gate and staying over is a listed breach,
///    not a new alert.
///  * Baseline-estimate points (`score_kind` other than
///    `measured`) are excluded from every mean/max/trend and
///    counted per kit so the exclusion is visible. A kit with no
///    measured files in the latest or the previous run reports
///    `insufficient` — never a fake clean bill.
///
/// Mapping is by whole filename token or hyphenated phrase, never
/// raw substring (`18-paywall.png` is not finance, `21-smarthome`
/// is not smart). Precedence is deliberate: v35 kits, then hubs
/// (`233-smart-hub.png` is a hub), then smart
/// (`184-smart-learning.png` is a smart feature, not education),
/// then the twelve kits in release order. Ambiguous families are
/// declared on the enum: sleep -> health, maps -> travel, recipe
/// -> food, wallet/banking/bank/pay/transactions/budget/earn ->
/// finance, calendar -> productivity, chat/duet -> social,
/// shop/store/checkout -> commerce, music/podcast/radio/
/// audiobook/lyrics/karaoke -> media, seat -> sports. Numeric
/// ranges are intentionally not used: release blocks mix kits,
/// smart screens, templates and hubs, so a range would
/// misclassify what the keywords get right.
///
/// Pure local logic: no I/O, no clock, no network. The host feeds
/// runs in (or decodes `tool/slop_history.json` via
/// [SukoonSlopKitScoresV35.fromHistoryJson]) and renders;
/// [SukoonSlopKitScoresV35.demo] is a declared sample, labelled
/// as sample in its verdicts, never a measurement.
library;

import 'package:flutter/material.dart';

/// Version stamp for v35 per-kit slop artifacts.
const String sukoonSlopV35Version = '35.0.0';

/// JSON schema tag shared with `tool/slop_kit_scores.py`.
const String sukoonSlopKitScoresSchemaV35 = 'sukoon-slop-kit-scores/1';

// Palette (file-local, mirrors the anti-slop tokens) --------------------------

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

TextStyle _body(double size, FontWeight w, Color c) => TextStyle(
  fontFamilyFallback: _fontFallback,
  fontSize: size,
  fontWeight: w,
  color: c,
  height: 1.8,
);

String _arabicDigits(int v) {
  final String sign = v < 0 ? '−' : '';
  return '$sign${v.abs().toString().split('').map((String d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join()}';
}

/// One-decimal Arabic number: 2.5 → «٢٫٥», 3.0 → «٣».
/// Mirrors `arabic_decimal` in the Python tool.
String _arabicDecimal(double v) {
  final String fixed = v.toStringAsFixed(1);
  final List<String> parts = fixed.split('.');
  final int whole = int.parse(parts[0]);
  if (parts[1] == '0') return _arabicDigits(whole);
  return '${_arabicDigits(whole)}٫${_arabicDigits(int.parse(parts[1]))}';
}

String _signedArabicDecimal(double v) =>
    '${v > 0 ? '+' : ''}${_arabicDecimal(v)}';

double _round3(double v) => (v * 1000).round() / 1000;

// Version labels (mirrors tool/slop_history.py version_key) ------------------

final RegExp _versionRe = RegExp(
  r'^v?(\d+)(?:\.(\d+))?(?:\.(\d+))?(-baseline)?$',
  caseSensitive: false,
);

List<int> _versionKey(String version) {
  final RegExpMatch? m = _versionRe.firstMatch(version.trim());
  if (m == null) {
    throw ArgumentError.value(
      version,
      'version',
      'expected v35, 35.0.0, v6.1 or v28-baseline',
    );
  }
  return <int>[
    int.parse(m.group(1)!),
    int.parse(m.group(2) ?? '0'),
    int.parse(m.group(3) ?? '0'),
    m.group(4) == null ? 1 : 0,
  ];
}

int _versionCompare(String a, String b) {
  final List<int> ka = _versionKey(a);
  final List<int> kb = _versionKey(b);
  for (int i = 0; i < ka.length; i++) {
    if (ka[i] != kb[i]) return ka[i].compareTo(kb[i]);
  }
  return 0;
}

// Kit table ------------------------------------------------------------------

/// The seventeen buckets plus `unmapped`, in mapping precedence
/// order (first match wins). See the library doc for the rules.
enum SukoonSlopKitV35 {
  localAi(
    id: 'local-ai',
    labelAr: 'ذكاء محلي',
    phrases: <String>['local-ai', 'on-device'],
    tokens: <String>['llm', 'ondevice'],
  ),
  privacy(
    id: 'privacy',
    labelAr: 'خصوصية',
    phrases: <String>[],
    tokens: <String>['privacy', 'consent', 'permissions'],
  ),
  offline(
    id: 'offline',
    labelAr: 'بدون نت',
    phrases: <String>[],
    tokens: <String>['offline', 'download', 'downloads'],
  ),
  hubs(
    id: 'hubs',
    labelAr: 'مراكز',
    phrases: <String>[],
    tokens: <String>['hub'],
  ),
  smart(
    id: 'smart',
    labelAr: 'ذكي',
    phrases: <String>[],
    tokens: <String>['smart'],
  ),
  health(
    id: 'health',
    labelAr: 'صحة',
    phrases: <String>[],
    tokens: <String>['health', 'sleep'],
  ),
  travel(
    id: 'travel',
    labelAr: 'سفر',
    phrases: <String>[],
    tokens: <String>['travel', 'maps'],
  ),
  food(
    id: 'food',
    labelAr: 'أكل',
    phrases: <String>[],
    tokens: <String>['food', 'recipe'],
  ),
  education(
    id: 'education',
    labelAr: 'تعليم',
    phrases: <String>[],
    tokens: <String>['education', 'learning'],
  ),
  finance(
    id: 'finance',
    labelAr: 'مالية',
    phrases: <String>[],
    tokens: <String>[
      'finance',
      'wallet',
      'banking',
      'bank',
      'pay',
      'transactions',
      'budget',
      'earn',
    ],
  ),
  productivity(
    id: 'productivity',
    labelAr: 'إنتاجية',
    phrases: <String>[],
    tokens: <String>['productivity', 'tasks', 'focus', 'calendar'],
  ),
  social(
    id: 'social',
    labelAr: 'اجتماعي',
    phrases: <String>[],
    tokens: <String>['social', 'chat', 'duet'],
  ),
  commerce(
    id: 'commerce',
    labelAr: 'تجارة',
    phrases: <String>[],
    tokens: <String>['commerce', 'shop', 'store', 'checkout'],
  ),
  media(
    id: 'media',
    labelAr: 'ميديا',
    phrases: <String>[],
    tokens: <String>[
      'media',
      'music',
      'podcast',
      'radio',
      'audiobook',
      'lyrics',
      'karaoke',
    ],
  ),
  news(
    id: 'news',
    labelAr: 'أخبار',
    phrases: <String>[],
    tokens: <String>['news'],
  ),
  sports(
    id: 'sports',
    labelAr: 'رياضة',
    phrases: <String>[],
    tokens: <String>['sports', 'seat'],
  ),
  realEstate(
    id: 'real-estate',
    labelAr: 'عقارات',
    phrases: <String>['real-estate'],
    tokens: <String>['estate'],
  ),
  unmapped(
    id: 'unmapped',
    labelAr: 'غير مصنّف',
    phrases: <String>[],
    tokens: <String>[],
  );

  const SukoonSlopKitV35({
    required this.id,
    required this.labelAr,
    required this.phrases,
    required this.tokens,
  });

  final String id;
  final String labelAr;
  final List<String> phrases;
  final List<String> tokens;

  static SukoonSlopKitV35 byId(String id) => values.firstWhere(
    (SukoonSlopKitV35 k) => k.id == id,
    orElse: () => throw ArgumentError.value(id, 'id', 'unknown kit'),
  );

  /// Map a screenshot filename to its kit. Whole-token /
  /// hyphenated-phrase matching on the lowercased stem; the
  /// numeric prefix matches nothing. Mirrors `kit_for_file`.
  static SukoonSlopKitV35 forFile(String name) {
    String stem = name.split('/').last.toLowerCase();
    if (stem.endsWith('.png')) stem = stem.substring(0, stem.length - 4);
    final Set<String> tokens = stem
        .split(RegExp(r'[^a-z0-9]+'))
        .where((String t) => t.isNotEmpty)
        .toSet();
    for (final SukoonSlopKitV35 kit in values) {
      if (kit == SukoonSlopKitV35.unmapped) continue;
      if (kit.phrases.any(stem.contains)) return kit;
      if (kit.tokens.any(tokens.contains)) return kit;
    }
    return SukoonSlopKitV35.unmapped;
  }
}

/// Per-kit trend vs the previous measured run.
enum SukoonSlopKitTrendV35 {
  improved('improved', 'بيتحسّن'),
  stable('stable', 'ثابت'),
  degraded('degraded', 'بيتدهور'),
  insufficient('insufficient', 'لسه مفيش قياس سابق كفاية للحكم');

  const SukoonSlopKitTrendV35(this.id, this.labelAr);

  final String id;
  final String labelAr;

  static SukoonSlopKitTrendV35 byId(String id) => values.firstWhere(
    (SukoonSlopKitTrendV35 t) => t.id == id,
    orElse: () => throw ArgumentError.value(id, 'id', 'unknown trend'),
  );
}

/// Why a kit alerted.
enum SukoonSlopKitAlertReasonV35 {
  meanJump('mean_jump'),
  gateCrossing('gate_crossing'),
  gateBreachNew('gate_breach_new');

  const SukoonSlopKitAlertReasonV35(this.id);

  final String id;

  static SukoonSlopKitAlertReasonV35 byId(String id) => values.firstWhere(
    (SukoonSlopKitAlertReasonV35 r) => r.id == id,
    orElse: () => throw ArgumentError.value(id, 'id', 'unknown reason'),
  );
}

/// Declared thresholds; defaults mirror the Python CLI defaults.
class SukoonSlopKitConfigV35 {
  const SukoonSlopKitConfigV35({
    this.meanThreshold = 2,
    this.stableEpsilon = 0.5,
    this.shipGate = 5,
  });

  /// Alert when a kit mean jumps by >= this vs the previous run.
  final double meanThreshold;

  /// |Δmean| <= this is `stable`; beyond it, improved/degraded.
  final double stableEpsilon;

  /// A file over this severity has crossed the ship gate.
  final double shipGate;

  void validate() {
    for (final (String name, double value) in <(String, double)>[
      ('meanThreshold', meanThreshold),
      ('stableEpsilon', stableEpsilon),
      ('shipGate', shipGate),
    ]) {
      if (value.isNaN || value.isInfinite || value < 0) {
        throw ArgumentError.value(value, name, 'must be finite and >= 0');
      }
    }
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'mean_threshold': meanThreshold,
    'stable_epsilon': stableEpsilon,
    'ship_gate': shipGate,
  };

  factory SukoonSlopKitConfigV35.fromJson(Map<String, Object?> json) {
    final SukoonSlopKitConfigV35 config = SukoonSlopKitConfigV35(
      meanThreshold: (json['mean_threshold']! as num).toDouble(),
      stableEpsilon: (json['stable_epsilon']! as num).toDouble(),
      shipGate: (json['ship_gate']! as num).toDouble(),
    );
    config.validate();
    return config;
  }
}

// Input model ----------------------------------------------------------------

/// One screenshot's score in one run. Estimates never feed the
/// maths and are only counted.
class SukoonSlopKitPointV35 {
  SukoonSlopKitPointV35({required this.score, this.estimate = false}) {
    if (score.isNaN || score.isInfinite || score < 0) {
      throw ArgumentError.value(score, 'score', 'must be finite and >= 0');
    }
  }

  final double score;
  final bool estimate;

  /// Decode the Python ledger point shape. Any `score_kind`
  /// other than `measured` (or a missing legacy kind) is an
  /// estimate, mirroring the Python tool.
  factory SukoonSlopKitPointV35.fromJson(Map<String, Object?> json) =>
      SukoonSlopKitPointV35(
        score: (json['score']! as num).toDouble(),
        estimate:
            json['score_kind'] != null && json['score_kind'] != 'measured',
      );
}

/// One version's per-file scores (a history entry).
class SukoonSlopKitRunV35 {
  SukoonSlopKitRunV35({
    required this.version,
    required Map<String, SukoonSlopKitPointV35> files,
  }) : files = Map<String, SukoonSlopKitPointV35>.unmodifiable(files) {
    _versionKey(version); // validates the label
  }

  final String version;
  final Map<String, SukoonSlopKitPointV35> files;

  factory SukoonSlopKitRunV35.fromJson(Map<String, Object?> json) =>
      SukoonSlopKitRunV35(
        version: json['version']! as String,
        files: <String, SukoonSlopKitPointV35>{
          for (final MapEntry<String, Object?> e
              in (json['files']! as Map<String, Object?>).entries)
            e.key: SukoonSlopKitPointV35.fromJson(
              e.value! as Map<String, Object?>,
            ),
        },
      );
}

// Report model ---------------------------------------------------------------

/// A file over the ship gate in the latest run.
class SukoonSlopGateBreachV35 {
  const SukoonSlopGateBreachV35({required this.file, required this.score});

  final String file;
  final double score;

  Map<String, Object?> toJson() => <String, Object?>{
    'file': file,
    'score': score,
  };

  factory SukoonSlopGateBreachV35.fromJson(Map<String, Object?> json) =>
      SukoonSlopGateBreachV35(
        file: json['file']! as String,
        score: (json['score']! as num).toDouble(),
      );
}

/// A file that crossed the ship gate this run (or arrived over
/// it, when [previousScore] is null).
class SukoonSlopGateCrossingV35 {
  const SukoonSlopGateCrossingV35({
    required this.file,
    required this.previousScore,
    required this.score,
    required this.isNew,
  });

  final String file;
  final double? previousScore;
  final double score;

  /// True for `gate_breach_new`, false for `gate_crossing`.
  final bool isNew;

  Map<String, Object?> toJson() => <String, Object?>{
    'file': file,
    'previous_score': previousScore,
    'score': score,
    'kind': isNew ? 'gate_breach_new' : 'gate_crossing',
  };

  factory SukoonSlopGateCrossingV35.fromJson(Map<String, Object?> json) =>
      SukoonSlopGateCrossingV35(
        file: json['file']! as String,
        previousScore: (json['previous_score'] as num?)?.toDouble(),
        score: (json['score']! as num).toDouble(),
        isNew: json['kind'] == 'gate_breach_new',
      );
}

/// One kit's aggregate verdict for the latest measured run.
class SukoonSlopKitScoreV35 {
  SukoonSlopKitScoreV35({
    required this.kit,
    required Map<String, double> fileScores,
    required this.mean,
    required this.max,
    required this.worstFile,
    required this.previousFiles,
    required this.previousMean,
    required this.deltaMean,
    required this.trend,
    required List<SukoonSlopKitAlertReasonV35> reasons,
    required List<SukoonSlopGateBreachV35> gateBreaches,
    required List<SukoonSlopGateCrossingV35> gateCrossings,
    required this.estimateFiles,
    required this.previousEstimateFiles,
  }) : fileScores = Map<String, double>.unmodifiable(fileScores),
       reasons = List<SukoonSlopKitAlertReasonV35>.unmodifiable(reasons),
       gateBreaches = List<SukoonSlopGateBreachV35>.unmodifiable(gateBreaches),
       gateCrossings = List<SukoonSlopGateCrossingV35>.unmodifiable(
         gateCrossings,
       );

  final SukoonSlopKitV35 kit;

  /// Measured latest-run scores by filename, sorted by name.
  final Map<String, double> fileScores;
  final double? mean;
  final double? max;
  final String? worstFile;
  final int previousFiles;
  final double? previousMean;
  final double? deltaMean;
  final SukoonSlopKitTrendV35 trend;
  final List<SukoonSlopKitAlertReasonV35> reasons;
  final List<SukoonSlopGateBreachV35> gateBreaches;
  final List<SukoonSlopGateCrossingV35> gateCrossings;

  /// Estimate points excluded from the latest / previous run.
  final int estimateFiles;
  final int previousEstimateFiles;

  int get files => fileScores.length;
  bool get alert => reasons.isNotEmpty;

  /// Arabic one-liner with exact numbers; byte-identical to the
  /// Python tool's `summary_line_ar` for the same fixture.
  String get summaryLineAr {
    if (files == 0) {
      return '${kit.labelAr}: مفيش ملفات مقاسة في آخر قياس — '
          '${SukoonSlopKitTrendV35.insufficient.labelAr}.';
    }
    final StringBuffer line = StringBuffer(
      '${kit.labelAr}: متوسط ${_arabicDecimal(mean!)} '
      '(أعلى ${_arabicDecimal(max!)}، ${_arabicDigits(files)} ملفات) — '
      '${trend.labelAr}',
    );
    if (deltaMean != null) {
      line.write('، التغيّر ${_signedArabicDecimal(deltaMean!)}');
    }
    line.write('.');
    if (alert) line.write(' تنبيه تدهور.');
    return line.toString();
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'kit': kit.id,
    'label_ar': kit.labelAr,
    'files': files,
    'file_scores': fileScores,
    'mean': mean,
    'max': max,
    'worst_file': worstFile,
    'previous_files': previousFiles,
    'previous_mean': previousMean,
    'delta_mean': deltaMean,
    'trend': trend.id,
    'alert': alert,
    'reasons': <String>[
      for (final SukoonSlopKitAlertReasonV35 r in reasons) r.id,
    ],
    'gate_breaches': <Map<String, Object?>>[
      for (final SukoonSlopGateBreachV35 b in gateBreaches) b.toJson(),
    ],
    'gate_crossings': <Map<String, Object?>>[
      for (final SukoonSlopGateCrossingV35 c in gateCrossings) c.toJson(),
    ],
    'estimate_files': estimateFiles,
    'previous_estimate_files': previousEstimateFiles,
    'summary_line_ar': summaryLineAr,
  };

  factory SukoonSlopKitScoreV35.fromJson(Map<String, Object?> json) =>
      SukoonSlopKitScoreV35(
        kit: SukoonSlopKitV35.byId(json['kit']! as String),
        fileScores: <String, double>{
          for (final MapEntry<String, Object?> e
              in (json['file_scores']! as Map<String, Object?>).entries)
            e.key: (e.value! as num).toDouble(),
        },
        mean: (json['mean'] as num?)?.toDouble(),
        max: (json['max'] as num?)?.toDouble(),
        worstFile: json['worst_file'] as String?,
        previousFiles: (json['previous_files']! as num).toInt(),
        previousMean: (json['previous_mean'] as num?)?.toDouble(),
        deltaMean: (json['delta_mean'] as num?)?.toDouble(),
        trend: SukoonSlopKitTrendV35.byId(json['trend']! as String),
        reasons: <SukoonSlopKitAlertReasonV35>[
          for (final Object? r in json['reasons']! as List<Object?>)
            SukoonSlopKitAlertReasonV35.byId(r! as String),
        ],
        gateBreaches: <SukoonSlopGateBreachV35>[
          for (final Object? b in json['gate_breaches']! as List<Object?>)
            SukoonSlopGateBreachV35.fromJson(b! as Map<String, Object?>),
        ],
        gateCrossings: <SukoonSlopGateCrossingV35>[
          for (final Object? c in json['gate_crossings']! as List<Object?>)
            SukoonSlopGateCrossingV35.fromJson(c! as Map<String, Object?>),
        ],
        estimateFiles: (json['estimate_files']! as num).toInt(),
        previousEstimateFiles: (json['previous_estimate_files']! as num)
            .toInt(),
      );
}

/// The whole per-kit report: latest measured run vs the previous
/// one. Same JSON shape as `tool/slop_kit_scores.py --json`
/// (minus the CLI-only `errors` / `ignored_non_png` fields).
class SukoonSlopKitScoresV35 {
  SukoonSlopKitScoresV35({
    required this.latestVersion,
    required this.previousVersion,
    required this.config,
    required List<SukoonSlopKitScoreV35> kits,
    required this.filesLatest,
    required this.filesPrevious,
    required this.estimatesExcludedLatest,
    required this.estimatesExcludedPrevious,
    this.sample = false,
  }) : kits = List<SukoonSlopKitScoreV35>.unmodifiable(kits);

  final String? latestVersion;
  final String? previousVersion;
  final SukoonSlopKitConfigV35 config;

  /// All eighteen buckets in precedence order, `unmapped` last.
  final List<SukoonSlopKitScoreV35> kits;
  final int filesLatest;
  final int filesPrevious;
  final int estimatesExcludedLatest;
  final int estimatesExcludedPrevious;

  /// True only for [demo]: declared sample data, not a measurement.
  final bool sample;

  SukoonSlopKitScoreV35 kit(SukoonSlopKitV35 kit) =>
      kits.firstWhere((SukoonSlopKitScoreV35 k) => k.kit == kit);

  List<SukoonSlopKitScoreV35> get alerts => <SukoonSlopKitScoreV35>[
    for (final SukoonSlopKitScoreV35 k in kits)
      if (k.alert) k,
  ];

  bool get gatePassed => alerts.isEmpty;
  int get unmappedFiles => kit(SukoonSlopKitV35.unmapped).files;
  int get mappedFiles => filesLatest - unmappedFiles;

  List<SukoonSlopKitV35> _byTrend(SukoonSlopKitTrendV35 trend) =>
      <SukoonSlopKitV35>[
        for (final SukoonSlopKitScoreV35 k in kits)
          if (k.trend == trend) k.kit,
      ];

  String get verdictEn {
    final StringBuffer out = StringBuffer(sample ? 'Declared sample — ' : '');
    if (latestVersion == null) {
      out.write(
        'No measured runs yet: per-kit slop scores are '
        'insufficient, not clean.',
      );
    } else if (alerts.isNotEmpty) {
      out.write(
        'Per-kit slop $latestVersion vs '
        '${previousVersion ?? 'no previous run'}: degradation '
        'alert in ${alerts.length} kit(s): '
        '${alerts.map((SukoonSlopKitScoreV35 k) => k.kit.id).join(', ')}.',
      );
    } else {
      out.write(
        'Per-kit slop $latestVersion vs '
        '${previousVersion ?? 'no previous run'}: no kit '
        'degradation alerts'
        '${previousVersion == null ? ' (trends insufficient: fewer than two measured runs).' : '.'}',
      );
    }
    return out.toString();
  }

  String get verdictAr {
    final StringBuffer out = StringBuffer(sample ? 'عينة معلنة للعرض — ' : '');
    if (latestVersion == null) {
      out.write(
        'لسه مفيش قياسات حقيقية — درجات المجموعات غير كافية '
        'للحكم، مش نضيفة.',
      );
    } else if (alerts.isNotEmpty) {
      out.write(
        'درجات السلوب لكل مجموعة: آخر قياس $latestVersion مقابل '
        '${previousVersion ?? 'مفيش قياس سابق'} — تنبيهات تدهور: '
        '${_arabicDigits(alerts.length)} '
        '(${alerts.map((SukoonSlopKitScoreV35 k) => k.kit.labelAr).join('، ')})، '
        'ملفات غير مصنّفة: ${_arabicDigits(unmappedFiles)} من '
        '${_arabicDigits(filesLatest)}.',
      );
    } else {
      out.write(
        'درجات السلوب لكل مجموعة: آخر قياس $latestVersion مقابل '
        '${previousVersion ?? 'مفيش قياس سابق'} — مفيش تنبيهات '
        'تدهور، ملفات غير مصنّفة: ${_arabicDigits(unmappedFiles)} '
        'من ${_arabicDigits(filesLatest)}.',
      );
    }
    return out.toString();
  }

  /// Verdict first, then one exact-numbers line per kit that has
  /// measured files in the latest run (unmapped included).
  List<String> get summaryLinesAr => <String>[
    verdictAr,
    for (final SukoonSlopKitScoreV35 k in kits)
      if (k.files > 0) k.summaryLineAr,
  ];

  /// Aggregate [runs] per kit. Only runs holding at least one
  /// measured point take part: the last is the latest run, the
  /// one before it the previous run. Duplicate version labels
  /// throw [ArgumentError], mirroring the Python ledger loader.
  factory SukoonSlopKitScoresV35.analyze(
    List<SukoonSlopKitRunV35> runs, {
    SukoonSlopKitConfigV35 config = const SukoonSlopKitConfigV35(),
    bool sample = false,
  }) {
    config.validate();
    final List<SukoonSlopKitRunV35> sorted = <SukoonSlopKitRunV35>[...runs]
      ..sort(
        (SukoonSlopKitRunV35 a, SukoonSlopKitRunV35 b) =>
            _versionCompare(a.version, b.version),
      );
    for (int i = 1; i < sorted.length; i++) {
      if (sorted[i].version == sorted[i - 1].version) {
        throw ArgumentError.value(
          sorted[i].version,
          'runs',
          'duplicate version',
        );
      }
    }
    final List<SukoonSlopKitRunV35> measuredRuns = <SukoonSlopKitRunV35>[
      for (final SukoonSlopKitRunV35 run in sorted)
        if (run.files.values.any((SukoonSlopKitPointV35 p) => !p.estimate)) run,
    ];
    final SukoonSlopKitRunV35? latest = measuredRuns.isEmpty
        ? null
        : measuredRuns.last;
    final SukoonSlopKitRunV35? previous = measuredRuns.length >= 2
        ? measuredRuns[measuredRuns.length - 2]
        : null;

    Map<SukoonSlopKitV35, Map<String, double>> bucket(
      SukoonSlopKitRunV35? run,
    ) {
      final Map<SukoonSlopKitV35, Map<String, double>> grouped =
          <SukoonSlopKitV35, Map<String, double>>{
            for (final SukoonSlopKitV35 k in SukoonSlopKitV35.values)
              k: <String, double>{},
          };
      if (run != null) {
        for (final MapEntry<String, SukoonSlopKitPointV35> e
            in run.files.entries) {
          if (!e.value.estimate) {
            grouped[SukoonSlopKitV35.forFile(e.key)]![e.key] = e.value.score;
          }
        }
      }
      return grouped;
    }

    Map<SukoonSlopKitV35, int> estimateCounts(SukoonSlopKitRunV35? run) {
      final Map<SukoonSlopKitV35, int> counts = <SukoonSlopKitV35, int>{
        for (final SukoonSlopKitV35 k in SukoonSlopKitV35.values) k: 0,
      };
      if (run != null) {
        for (final MapEntry<String, SukoonSlopKitPointV35> e
            in run.files.entries) {
          if (e.value.estimate) {
            final SukoonSlopKitV35 kit = SukoonSlopKitV35.forFile(e.key);
            counts[kit] = counts[kit]! + 1;
          }
        }
      }
      return counts;
    }

    final Map<SukoonSlopKitV35, Map<String, double>> latestByKit = bucket(
      latest,
    );
    final Map<SukoonSlopKitV35, Map<String, double>> prevByKit = bucket(
      previous,
    );
    final Map<SukoonSlopKitV35, int> latestEstimates = estimateCounts(latest);
    final Map<SukoonSlopKitV35, int> prevEstimates = estimateCounts(previous);
    final Map<String, double> previousScores = <String, double>{
      if (previous != null)
        for (final MapEntry<String, SukoonSlopKitPointV35> e
            in previous.files.entries)
          if (!e.value.estimate) e.key: e.value.score,
    };

    double? meanOf(Map<String, double> scores) => scores.isEmpty
        ? null
        : scores.values.reduce((double a, double b) => a + b) / scores.length;

    final List<SukoonSlopKitScoreV35> kits = <SukoonSlopKitScoreV35>[];
    for (final SukoonSlopKitV35 kit in SukoonSlopKitV35.values) {
      final Map<String, double> scores = latestByKit[kit]!;
      final Map<String, double> prevScores = prevByKit[kit]!;
      final double? mean = meanOf(scores);
      final double? prevMean = meanOf(prevScores);
      final double? delta = (mean != null && prevMean != null)
          ? mean - prevMean
          : null;
      final SukoonSlopKitTrendV35 trend = delta == null
          ? SukoonSlopKitTrendV35.insufficient
          : delta > config.stableEpsilon
          ? SukoonSlopKitTrendV35.degraded
          : delta < -config.stableEpsilon
          ? SukoonSlopKitTrendV35.improved
          : SukoonSlopKitTrendV35.stable;
      String? worst;
      for (final String name in scores.keys) {
        if (worst == null ||
            scores[name]! > scores[worst]! ||
            (scores[name] == scores[worst] && name.compareTo(worst) > 0)) {
          worst = name;
        }
      }
      final List<String> names = scores.keys.toList()..sort();
      final List<SukoonSlopGateBreachV35> breaches = <SukoonSlopGateBreachV35>[
        for (final String name in names)
          if (scores[name]! > config.shipGate)
            SukoonSlopGateBreachV35(file: name, score: _round3(scores[name]!)),
      ];
      final List<SukoonSlopGateCrossingV35> crossings =
          <SukoonSlopGateCrossingV35>[];
      for (final String name in names) {
        if (scores[name]! <= config.shipGate) continue;
        final double? prev = previousScores[name];
        if (prev == null) {
          crossings.add(
            SukoonSlopGateCrossingV35(
              file: name,
              previousScore: null,
              score: _round3(scores[name]!),
              isNew: true,
            ),
          );
        } else if (prev <= config.shipGate) {
          crossings.add(
            SukoonSlopGateCrossingV35(
              file: name,
              previousScore: _round3(prev),
              score: _round3(scores[name]!),
              isNew: false,
            ),
          );
        }
      }
      final List<SukoonSlopKitAlertReasonV35> reasons =
          <SukoonSlopKitAlertReasonV35>[
            if (delta != null && delta >= config.meanThreshold)
              SukoonSlopKitAlertReasonV35.meanJump,
            if (crossings.any((SukoonSlopGateCrossingV35 c) => !c.isNew))
              SukoonSlopKitAlertReasonV35.gateCrossing,
            if (crossings.any((SukoonSlopGateCrossingV35 c) => c.isNew))
              SukoonSlopKitAlertReasonV35.gateBreachNew,
          ];
      kits.add(
        SukoonSlopKitScoreV35(
          kit: kit,
          fileScores: <String, double>{
            for (final String name in names) name: _round3(scores[name]!),
          },
          mean: mean == null ? null : _round3(mean),
          max: worst == null ? null : _round3(scores[worst]!),
          worstFile: worst,
          previousFiles: prevScores.length,
          previousMean: prevMean == null ? null : _round3(prevMean),
          deltaMean: delta == null ? null : _round3(delta),
          trend: trend,
          reasons: reasons,
          gateBreaches: breaches,
          gateCrossings: crossings,
          estimateFiles: latestEstimates[kit]!,
          previousEstimateFiles: prevEstimates[kit]!,
        ),
      );
    }

    int measuredCount(SukoonSlopKitRunV35? run) => run == null
        ? 0
        : run.files.values
              .where((SukoonSlopKitPointV35 p) => !p.estimate)
              .length;
    int estimateTotal(Map<SukoonSlopKitV35, int> counts) =>
        counts.values.reduce((int a, int b) => a + b);

    return SukoonSlopKitScoresV35(
      latestVersion: latest?.version,
      previousVersion: previous?.version,
      config: config,
      kits: kits,
      filesLatest: measuredCount(latest),
      filesPrevious: measuredCount(previous),
      estimatesExcludedLatest: estimateTotal(latestEstimates),
      estimatesExcludedPrevious: estimateTotal(prevEstimates),
      sample: sample,
    );
  }

  /// Decode `tool/slop_history.json` and aggregate it.
  factory SukoonSlopKitScoresV35.fromHistoryJson(
    Map<String, Object?> json, {
    SukoonSlopKitConfigV35 config = const SukoonSlopKitConfigV35(),
  }) => SukoonSlopKitScoresV35.analyze(<SukoonSlopKitRunV35>[
    for (final Object? e in json['entries']! as List<Object?>)
      SukoonSlopKitRunV35.fromJson(e! as Map<String, Object?>),
  ], config: config);

  /// Declared sample (the shared Dart/Python test fixture):
  /// health degrades and crosses the gate, finance sits on the
  /// stable boundary, hubs improve, local-ai arrives over the
  /// gate, privacy arrives calm, news was estimate-only before.
  /// Labelled sample in every verdict — never a measurement.
  factory SukoonSlopKitScoresV35.demo() {
    SukoonSlopKitPointV35 p(double score, {bool estimate = false}) =>
        SukoonSlopKitPointV35(score: score, estimate: estimate);
    return SukoonSlopKitScoresV35.analyze(<SukoonSlopKitRunV35>[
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
    ], sample: true);
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'schema': sukoonSlopKitScoresSchemaV35,
    'version': sukoonSlopV35Version,
    'sample': sample,
    'latest_version': latestVersion,
    'previous_version': previousVersion,
    'config': config.toJson(),
    'kits': <Map<String, Object?>>[
      for (final SukoonSlopKitScoreV35 k in kits) k.toJson(),
    ],
    'summary': <String, Object?>{
      'files_latest': filesLatest,
      'files_previous': filesPrevious,
      'mapped': mappedFiles,
      'unmapped': unmappedFiles,
      'estimates_excluded_latest': estimatesExcludedLatest,
      'estimates_excluded_previous': estimatesExcludedPrevious,
      'alerts': <String>[
        for (final SukoonSlopKitScoreV35 k in alerts) k.kit.id,
      ],
      'degraded': <String>[
        for (final SukoonSlopKitV35 k in _byTrend(
          SukoonSlopKitTrendV35.degraded,
        ))
          k.id,
      ],
      'improved': <String>[
        for (final SukoonSlopKitV35 k in _byTrend(
          SukoonSlopKitTrendV35.improved,
        ))
          k.id,
      ],
      'stable': <String>[
        for (final SukoonSlopKitV35 k in _byTrend(SukoonSlopKitTrendV35.stable))
          k.id,
      ],
      'insufficient': <String>[
        for (final SukoonSlopKitV35 k in _byTrend(
          SukoonSlopKitTrendV35.insufficient,
        ))
          k.id,
      ],
      'gate_passed': gatePassed,
      'verdict_en': verdictEn,
      'verdict_ar': verdictAr,
    },
    'summary_lines_ar': summaryLinesAr,
  };

  factory SukoonSlopKitScoresV35.fromJson(Map<String, Object?> json) {
    if (json['schema'] != sukoonSlopKitScoresSchemaV35) {
      throw ArgumentError.value(json['schema'], 'schema', 'unknown schema');
    }
    final Map<String, Object?> summary =
        json['summary']! as Map<String, Object?>;
    return SukoonSlopKitScoresV35(
      latestVersion: json['latest_version'] as String?,
      previousVersion: json['previous_version'] as String?,
      config: SukoonSlopKitConfigV35.fromJson(
        json['config']! as Map<String, Object?>,
      ),
      kits: <SukoonSlopKitScoreV35>[
        for (final Object? k in json['kits']! as List<Object?>)
          SukoonSlopKitScoreV35.fromJson(k! as Map<String, Object?>),
      ],
      filesLatest: (summary['files_latest']! as num).toInt(),
      filesPrevious: (summary['files_previous']! as num).toInt(),
      estimatesExcludedLatest: (summary['estimates_excluded_latest']! as num)
          .toInt(),
      estimatesExcludedPrevious:
          (summary['estimates_excluded_previous']! as num).toInt(),
      sample: json['sample'] as bool? ?? false,
    );
  }
}

// Card -----------------------------------------------------------------------

/// The per-kit ledger as calm rows: solid surface, one sage
/// accent, gold only as the seed micro-mark, Arabic verdicts,
/// alert rows in clay. Renders kits with measured files; empty
/// kits are counted in the footer, not hidden.
class SukoonSlopKitScoresCardV35 extends StatelessWidget {
  const SukoonSlopKitScoresCardV35({super.key, required this.report});

  final SukoonSlopKitScoresV35 report;

  @override
  Widget build(BuildContext context) {
    final List<SukoonSlopKitScoreV35> shown = <SukoonSlopKitScoreV35>[
      for (final SukoonSlopKitScoreV35 k in report.kits)
        if (k.files > 0) k,
    ];
    final int empty = report.kits.length - shown.length;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _surface,
          border: Border.all(color: _hairline),
          borderRadius: const BorderRadiusDirectional.only(
            topStart: Radius.circular(24),
            topEnd: Radius.circular(24),
            bottomStart: Radius.circular(24),
            bottomEnd: Radius.circular(7),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: _gold,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'درجات السلوب لكل مجموعة',
                  style: _body(17, FontWeight.w800, _ink),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(report.verdictAr, style: _body(13, FontWeight.w400, _muted)),
            const SizedBox(height: 10),
            for (final SukoonSlopKitScoreV35 k in shown) ...<Widget>[
              const Divider(height: 1, color: _hairline),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        k.summaryLineAr,
                        style: _body(
                          13,
                          FontWeight.w400,
                          k.alert ? _alert : _ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      k.alert ? 'تنبيه' : k.trend.labelAr,
                      style: _body(
                        12,
                        FontWeight.w700,
                        k.alert ? _alert : _sage,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (empty > 0) ...<Widget>[
              const Divider(height: 1, color: _hairline),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'مجموعات من غير ملفات مقاسة في آخر قياس: '
                  '${_arabicDigits(empty)} — الحكم عليها غير كافٍ، '
                  'مش نضيفة.',
                  style: _body(12, FontWeight.w400, _muted),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
