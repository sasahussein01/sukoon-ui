// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v30 (phase 16, part A) — deeper health / travel / food
/// kits as interactive ledgers.
///
/// Earlier kits (v5–v20) and the v28 recomposition showed these three
/// domains as *screens*: a hero figure and ledger rows describing a
/// day, a trip, a meal. v30 makes them *working kits*: each domain
/// has a pure-Dart state class with JSON ([SukoonHealthStateV30],
/// [SukoonTravelStateV30], [SukoonFoodStateV30]), a
/// [ChangeNotifier] controller that owns the mutations
/// ([SukoonHealthControllerV30] and friends), and one ledger widget
/// ([SukoonHealthKitV30], [SukoonTravelKitV30], [SukoonFoodKitV30])
/// whose taps drive the controller — add water, log a dose, tick the
/// packing list, step a cart quantity — and every figure on screen
/// is recomputed from the state, never typed twice.
///
/// Money is exact: [SukoonMoneyV30] is integer minor units
/// (piastres), tax is integer basis-point math with half-up
/// rounding, budget shares are largest-remainder basis points that
/// sum to exactly 10000, and per-traveller splits distribute the
/// leftover piastres one by one so the parts sum to the whole.
///
/// Identity, unchanged: calm solid surfaces; glass is functional
/// only (the black island pill — dock/sheets/media belong to the
/// host); one sage accent with the gold seed as a micro-accent
/// shape, never a competing colour; no glow, no blobs, no gradient
/// headlines, no emoji as icons, no cards in cards, no identical
/// trios; Arabic RTL first, body line-height 1.8, no letter-spacing
/// on Arabic, spacing on the 4px grid. The petal corner + seed +
/// editorial ledger is what makes this Sukoon and not a phone-OS
/// clone. Each kit exposes an `auditInput` so
/// `SukoonSlopAudit.check` can re-verify the composition in code.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';

/// Version stamp for v30 kits.
const String sukoonKitsV30Version = '30.0.0';

// ---------------------------------------------------------------------------
// Arabic numerals + exact money (minor units only — no doubles near money)
// ---------------------------------------------------------------------------

const String _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

/// Converts ASCII digits in [input] to Arabic-Indic digits (٠١٢٣).
/// Non-digit characters pass through untouched.
String sukoonArabicDigitsV30(Object input) =>
    input.toString().split('').map((String c) {
      final int code = c.codeUnitAt(0);
      return (code >= 0x30 && code <= 0x39) ? _arabicDigits[code - 0x30] : c;
    }).join();

/// Groups an integer with the Arabic thousands separator (٬) and
/// Arabic-Indic digits: `1234567` → «١٬٢٣٤٬٥٦٧».
String sukoonFormatIntArV30(int value) {
  final bool negative = value < 0;
  final String digits = value.abs().toString();
  final StringBuffer out = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('٬');
    out.write(digits[i]);
  }
  return sukoonArabicDigitsV30('${negative ? '−' : ''}$out');
}

/// A percentage from basis points (10000 = ١٠٠٪), one decimal kept
/// only when it is non-zero: `6250` → «٦٢٫٥٪», `6000` → «٦٠٪».
String sukoonFormatBasisPointsArV30(int basisPoints) {
  final int whole = basisPoints ~/ 100;
  final int tenth = (basisPoints % 100) ~/ 10;
  if (tenth == 0) return '${sukoonFormatIntArV30(whole)}٪';
  return '${sukoonFormatIntArV30(whole)}٫${sukoonArabicDigitsV30(tenth)}٪';
}

/// Exact money in integer minor units (piastres for EGP).
///
/// All arithmetic is integer arithmetic. Percentages go through
/// [percentBasisPoints] (half-up), splits through [splitExact]
/// (largest remainder), so a cart total, a tax line, or a budget
/// share is reproducible to the piastre and the parts always sum
/// to the whole.
@immutable
class SukoonMoneyV30 implements Comparable<SukoonMoneyV30> {
  const SukoonMoneyV30(this.minorUnits, {this.currencyCode = 'EGP'});

  /// Whole pounds → money: `SukoonMoneyV30.egp(285)` is ٢٨٥ ج.م.
  const SukoonMoneyV30.egp(int pounds, [int piastres = 0])
    : minorUnits = pounds * 100 + piastres,
      currencyCode = 'EGP';

  static const SukoonMoneyV30 zero = SukoonMoneyV30(0);

  /// Minor units (piastres). May be negative for a balance/discount.
  final int minorUnits;
  final String currencyCode;

  bool get isZero => minorUnits == 0;
  bool get isNegative => minorUnits < 0;

  SukoonMoneyV30 operator +(SukoonMoneyV30 other) {
    _checkCurrency(other);
    return SukoonMoneyV30(
      minorUnits + other.minorUnits,
      currencyCode: currencyCode,
    );
  }

  SukoonMoneyV30 operator -(SukoonMoneyV30 other) {
    _checkCurrency(other);
    return SukoonMoneyV30(
      minorUnits - other.minorUnits,
      currencyCode: currencyCode,
    );
  }

  SukoonMoneyV30 operator *(int factor) =>
      SukoonMoneyV30(minorUnits * factor, currencyCode: currencyCode);

  SukoonMoneyV30 operator -() =>
      SukoonMoneyV30(-minorUnits, currencyCode: currencyCode);

  bool operator <(SukoonMoneyV30 other) => minorUnits < other.minorUnits;
  bool operator >(SukoonMoneyV30 other) => minorUnits > other.minorUnits;
  bool operator <=(SukoonMoneyV30 other) => minorUnits <= other.minorUnits;
  bool operator >=(SukoonMoneyV30 other) => minorUnits >= other.minorUnits;

  void _checkCurrency(SukoonMoneyV30 other) {
    if (other.currencyCode != currencyCode) {
      throw ArgumentError(
        'currency mismatch: $currencyCode vs ${other.currencyCode}',
      );
    }
  }

  /// `basisPoints` of this amount (1400 = 14% VAT), rounded
  /// half-up (away from zero) in pure integer math:
  /// `(minor * bp + 5000) ~/ 10000` for positive amounts.
  SukoonMoneyV30 percentBasisPoints(int basisPoints) {
    if (basisPoints < 0) {
      throw ArgumentError.value(basisPoints, 'basisPoints', 'must be ≥ 0');
    }
    final int sign = minorUnits < 0 ? -1 : 1;
    final int scaled = minorUnits.abs() * basisPoints;
    final int rounded = (scaled + 5000) ~/ 10000;
    return SukoonMoneyV30(sign * rounded, currencyCode: currencyCode);
  }

  /// Splits this amount into [parts] shares that sum back to
  /// exactly this amount: the leftover minor units go one each to
  /// the first shares. `١٠٠ ج.م` over 3 → ٣٣٫٣٤ + ٣٣٫٣٣ + ٣٣٫٣٣.
  List<SukoonMoneyV30> splitExact(int parts) {
    if (parts <= 0) {
      throw ArgumentError.value(parts, 'parts', 'must be ≥ 1');
    }
    final int sign = minorUnits < 0 ? -1 : 1;
    final int total = minorUnits.abs();
    final int base = total ~/ parts;
    final int leftover = total % parts;
    return <SukoonMoneyV30>[
      for (int i = 0; i < parts; i++)
        SukoonMoneyV30(
          sign * (base + (i < leftover ? 1 : 0)),
          currencyCode: currencyCode,
        ),
    ];
  }

  /// Arabic label: whole pounds stay whole («٢٨٥ ج.م»), piastres
  /// show two decimals («٢٨٥٫٥٠ ج.م»). [withCurrency] false drops
  /// the «ج.م» suffix for ledger columns that carry it once.
  String formatAr({bool withCurrency = true}) {
    final bool negative = minorUnits < 0;
    final int abs = minorUnits.abs();
    final int pounds = abs ~/ 100;
    final int piastres = abs % 100;
    final String number = piastres == 0
        ? sukoonFormatIntArV30(pounds)
        : '${sukoonFormatIntArV30(pounds)}٫'
              '${sukoonArabicDigitsV30(piastres.toString().padLeft(2, '0'))}';
    final String signed = negative ? '−$number' : number;
    return withCurrency ? '$signed ج.م' : signed;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'minorUnits': minorUnits,
    'currencyCode': currencyCode,
  };

  factory SukoonMoneyV30.fromJson(Map<String, Object?> json) => SukoonMoneyV30(
    (json['minorUnits']! as num).toInt(),
    currencyCode: (json['currencyCode'] as String?) ?? 'EGP',
  );

  @override
  int compareTo(SukoonMoneyV30 other) => minorUnits.compareTo(other.minorUnits);

  @override
  bool operator ==(Object other) =>
      other is SukoonMoneyV30 &&
      other.minorUnits == minorUnits &&
      other.currencyCode == currencyCode;

  @override
  int get hashCode => Object.hash(minorUnits, currencyCode);

  @override
  String toString() => 'SukoonMoneyV30($minorUnits $currencyCode)';
}

/// Largest-remainder basis-point shares for [weights]: the shares
/// sum to exactly 10000 whenever the total weight is positive, and
/// are all zero when it is not. This is what makes a budget split
/// add up to ١٠٠٪ instead of ٩٩٫٩٪.
List<int> sukoonBasisPointSharesV30(List<int> weights) {
  final int total = weights.fold<int>(0, (int a, int b) => a + b);
  if (total <= 0) return List<int>.filled(weights.length, 0);
  final List<int> shares = <int>[
    for (final int w in weights) (w * 10000) ~/ total,
  ];
  int leftover = 10000 - shares.fold<int>(0, (int a, int b) => a + b);
  // Hand the leftover points to the largest fractional remainders.
  final List<int> order = List<int>.generate(weights.length, (int i) => i)
    ..sort((int a, int b) {
      final int ra = (weights[a] * 10000) % total;
      final int rb = (weights[b] * 10000) % total;
      return rb.compareTo(ra);
    });
  for (final int i in order) {
    if (leftover <= 0) break;
    shares[i] += 1;
    leftover -= 1;
  }
  return shares;
}

/// The three v30 kits.
enum SukoonKitKindV30 { health, travel, food }

extension SukoonKitKindV30X on SukoonKitKindV30 {
  String get labelAr => switch (this) {
    SukoonKitKindV30.health => 'الصحة',
    SukoonKitKindV30.travel => 'السفر',
    SukoonKitKindV30.food => 'الطعام',
  };

  String get noteAr => switch (this) {
    SukoonKitKindV30.health => 'خطوات ونوم وماء وجرعات، بسجل يومي',
    SukoonKitKindV30.travel => 'خط سير وميزانية وقائمة تجهيز وعدّ تنازلي',
    SukoonKitKindV30.food => 'قائمة وسلة وحساب دقيق وتتبع طلب',
  };
}

/// Shared audit description for the three kit ledgers, in the same
/// geometry as v28/v29 (the composition is theirs): varied 4px-grid
/// spacing, one hero tile (no equal siblings), two radii, the full
/// type scale, nothing centred, zero decorative glass — the island
/// pill is the one functional-glass surface — one accent, flat
/// nesting, body line-height 1.8, tap targets ≥ 48.
SukoonSlopAuditInput sukoonKitAuditInputV30(List<String> copyLines) =>
    SukoonSlopAuditInput(
      copyLines: copyLines,
      spacings: const <double>[20, 24, 12, 28, 8, 20],
      cardHeights: const <double>[152],
      radii: const <double>[30, 20],
      typeSizes: SukoonTypeScaleV26.sizes,
      centeredBlocks: 0,
      totalBlocks: 6,
      functionalGlassCount: 1,
      minTapTarget: 48,
    );

// ---------------------------------------------------------------------------
// Health — day ledger, weekly bars from data, water + dose interactions
// ---------------------------------------------------------------------------

/// One day of health data. [weekdayAr] is the ledger label («السبت»);
/// [dateIso] keeps the record honest and sortable.
@immutable
class SukoonHealthDayV30 {
  const SukoonHealthDayV30({
    required this.dateIso,
    required this.weekdayAr,
    required this.steps,
    required this.sleepMinutes,
    required this.waterMl,
  });

  final String dateIso;
  final String weekdayAr;
  final int steps;
  final int sleepMinutes;
  final int waterMl;

  /// «٧ س ٢٠ د» from minutes; whole hours stay whole («٨ س»).
  String get sleepLabelAr {
    final int h = sleepMinutes ~/ 60;
    final int m = sleepMinutes % 60;
    if (m == 0) return '${sukoonFormatIntArV30(h)} س';
    return '${sukoonFormatIntArV30(h)} س ${sukoonFormatIntArV30(m)} د';
  }

  SukoonHealthDayV30 copyWith({int? steps, int? sleepMinutes, int? waterMl}) =>
      SukoonHealthDayV30(
        dateIso: dateIso,
        weekdayAr: weekdayAr,
        steps: steps ?? this.steps,
        sleepMinutes: sleepMinutes ?? this.sleepMinutes,
        waterMl: waterMl ?? this.waterMl,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'dateIso': dateIso,
    'weekdayAr': weekdayAr,
    'steps': steps,
    'sleepMinutes': sleepMinutes,
    'waterMl': waterMl,
  };

  factory SukoonHealthDayV30.fromJson(Map<String, Object?> json) =>
      SukoonHealthDayV30(
        dateIso: json['dateIso']! as String,
        weekdayAr: json['weekdayAr']! as String,
        steps: (json['steps']! as num).toInt(),
        sleepMinutes: (json['sleepMinutes']! as num).toInt(),
        waterMl: (json['waterMl']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonHealthDayV30 &&
      other.dateIso == dateIso &&
      other.weekdayAr == weekdayAr &&
      other.steps == steps &&
      other.sleepMinutes == sleepMinutes &&
      other.waterMl == waterMl;

  @override
  int get hashCode =>
      Object.hash(dateIso, weekdayAr, steps, sleepMinutes, waterMl);
}

/// One scheduled dose in today's ledger. [takenAtLabelAr] is set
/// when the dose is logged («اتاخدت ٨:٠٥ صباحًا») and cleared on undo.
@immutable
class SukoonMedDoseV30 {
  const SukoonMedDoseV30({
    required this.id,
    required this.nameAr,
    required this.doseAr,
    required this.timeLabelAr,
    this.taken = false,
    this.takenAtLabelAr,
  });

  final String id;
  final String nameAr;

  /// e.g. «قرص واحد ٥ مجم، بعد الفطار».
  final String doseAr;

  /// Scheduled time label, e.g. «٨ صباحًا».
  final String timeLabelAr;
  final bool taken;
  final String? takenAtLabelAr;

  SukoonMedDoseV30 copyWith({
    bool? taken,
    String? takenAtLabelAr,
    bool clearTakenAt = false,
  }) => SukoonMedDoseV30(
    id: id,
    nameAr: nameAr,
    doseAr: doseAr,
    timeLabelAr: timeLabelAr,
    taken: taken ?? this.taken,
    takenAtLabelAr: clearTakenAt
        ? null
        : (takenAtLabelAr ?? this.takenAtLabelAr),
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'nameAr': nameAr,
    'doseAr': doseAr,
    'timeLabelAr': timeLabelAr,
    'taken': taken,
    'takenAtLabelAr': takenAtLabelAr,
  };

  factory SukoonMedDoseV30.fromJson(Map<String, Object?> json) =>
      SukoonMedDoseV30(
        id: json['id']! as String,
        nameAr: json['nameAr']! as String,
        doseAr: json['doseAr']! as String,
        timeLabelAr: json['timeLabelAr']! as String,
        taken: (json['taken'] as bool?) ?? false,
        takenAtLabelAr: json['takenAtLabelAr'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonMedDoseV30 &&
      other.id == id &&
      other.nameAr == nameAr &&
      other.doseAr == doseAr &&
      other.timeLabelAr == timeLabelAr &&
      other.taken == taken &&
      other.takenAtLabelAr == takenAtLabelAr;

  @override
  int get hashCode =>
      Object.hash(id, nameAr, doseAr, timeLabelAr, taken, takenAtLabelAr);
}

/// Which weekly metric the bars draw.
enum SukoonHealthMetricV30 { steps, sleep, water }

extension SukoonHealthMetricV30X on SukoonHealthMetricV30 {
  String get labelAr => switch (this) {
    SukoonHealthMetricV30.steps => 'الخطوات',
    SukoonHealthMetricV30.sleep => 'النوم',
    SukoonHealthMetricV30.water => 'الماء',
  };

  int valueOf(SukoonHealthDayV30 day) => switch (this) {
    SukoonHealthMetricV30.steps => day.steps,
    SukoonHealthMetricV30.sleep => day.sleepMinutes,
    SukoonHealthMetricV30.water => day.waterMl,
  };
}

/// Immutable health state: today's goals, the last seven days
/// (today last), and today's doses. Every figure the kit shows —
/// progress, remaining water, weekly bars, averages, streak — is
/// computed here from the data, so the widget never invents a number.
@immutable
class SukoonHealthStateV30 {
  SukoonHealthStateV30({
    required List<SukoonHealthDayV30> week,
    required List<SukoonMedDoseV30> doses,
    this.stepsGoal = 10000,
    this.sleepGoalMinutes = 480,
    this.waterGoalMl = 2500,
  }) : week = List<SukoonHealthDayV30>.unmodifiable(week),
       doses = List<SukoonMedDoseV30>.unmodifiable(doses) {
    if (week.isEmpty) {
      throw ArgumentError.value(week, 'week', 'needs at least today');
    }
    if (stepsGoal <= 0 || sleepGoalMinutes <= 0 || waterGoalMl <= 0) {
      throw ArgumentError('goals must be positive');
    }
  }

  /// Last days, oldest first, today last. Seven in the sample.
  final List<SukoonHealthDayV30> week;
  final List<SukoonMedDoseV30> doses;
  final int stepsGoal;
  final int sleepGoalMinutes;
  final int waterGoalMl;

  SukoonHealthDayV30 get today => week.last;

  double get stepsProgress => (today.steps / stepsGoal).clamp(0.0, 1.0);
  double get sleepProgress =>
      (today.sleepMinutes / sleepGoalMinutes).clamp(0.0, 1.0);
  double get waterProgress => (today.waterMl / waterGoalMl).clamp(0.0, 1.0);

  int get stepsRemaining => math.max(0, stepsGoal - today.steps);
  int get waterRemainingMl => math.max(0, waterGoalMl - today.waterMl);

  int get dosesTaken => doses.where((SukoonMedDoseV30 d) => d.taken).length;
  double get dosesProgress => doses.isEmpty ? 1.0 : dosesTaken / doses.length;

  /// First untaken dose in ledger order, or null when all are logged.
  SukoonMedDoseV30? get nextDose {
    for (final SukoonMedDoseV30 d in doses) {
      if (!d.taken) return d;
    }
    return null;
  }

  /// Mean of steps / sleep / water across [week], from the data.
  int get weeklyAverageSteps =>
      week.fold<int>(0, (int a, SukoonHealthDayV30 d) => a + d.steps) ~/
      week.length;
  int get weeklyAverageSleepMinutes =>
      week.fold<int>(0, (int a, SukoonHealthDayV30 d) => a + d.sleepMinutes) ~/
      week.length;
  int get weeklyTotalWaterMl =>
      week.fold<int>(0, (int a, SukoonHealthDayV30 d) => a + d.waterMl);

  /// Consecutive most-recent days (today backwards) that met the
  /// steps goal. Today counts only once it has actually met it.
  int get stepsGoalStreak {
    int streak = 0;
    for (int i = week.length - 1; i >= 0; i--) {
      if (week[i].steps >= stepsGoal) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  /// Bar heights for [metric], 0.0–1.0, normalised to the larger of
  /// the week's best day and the goal — so a bar at full height
  /// means "goal met or best day", and heights are comparable.
  List<double> weeklyBarFractions(SukoonHealthMetricV30 metric) {
    final int goal = switch (metric) {
      SukoonHealthMetricV30.steps => stepsGoal,
      SukoonHealthMetricV30.sleep => sleepGoalMinutes,
      SukoonHealthMetricV30.water => waterGoalMl,
    };
    int peak = goal;
    for (final SukoonHealthDayV30 d in week) {
      peak = math.max(peak, metric.valueOf(d));
    }
    return <double>[
      for (final SukoonHealthDayV30 d in week)
        peak == 0 ? 0.0 : (metric.valueOf(d) / peak).clamp(0.0, 1.0),
    ];
  }

  /// Weighted day score 0.0–1.0: steps 40%, water 30%, sleep 30%.
  /// Doses are reported separately — a missed dose is not averaged
  /// away into a pleasant number.
  double get dayProgress =>
      stepsProgress * 0.4 + waterProgress * 0.3 + sleepProgress * 0.3;

  SukoonHealthStateV30 copyWith({
    List<SukoonHealthDayV30>? week,
    List<SukoonMedDoseV30>? doses,
    int? stepsGoal,
    int? sleepGoalMinutes,
    int? waterGoalMl,
  }) => SukoonHealthStateV30(
    week: week ?? this.week,
    doses: doses ?? this.doses,
    stepsGoal: stepsGoal ?? this.stepsGoal,
    sleepGoalMinutes: sleepGoalMinutes ?? this.sleepGoalMinutes,
    waterGoalMl: waterGoalMl ?? this.waterGoalMl,
  );

  /// Every visible string the kit derives from this state, for the
  /// slop audit's copy checks.
  List<String> get copyLines => <String>[
    'الصحة · ${today.weekdayAr}',
    'خطوات النهارده ${sukoonFormatIntArV30(today.steps)} '
        'من ${sukoonFormatIntArV30(stepsGoal)}',
    'باقي ${sukoonFormatIntArV30(stepsRemaining)} خطوة على الهدف',
    'النوم ${today.sleepLabelAr} من هدف '
        '${sukoonFormatIntArV30(sleepGoalMinutes ~/ 60)} س',
    'الماء ${sukoonFormatIntArV30(today.waterMl)} مل '
        'من ${sukoonFormatIntArV30(waterGoalMl)} مل',
    'باقي ${sukoonFormatIntArV30(waterRemainingMl)} مل ماء النهارده',
    'جرعات اتاخدت ${sukoonFormatIntArV30(dosesTaken)} '
        'من ${sukoonFormatIntArV30(doses.length)}',
    for (final SukoonMedDoseV30 d in doses)
      '${d.nameAr} ${d.doseAr} ${d.timeLabelAr}',
    'متوسط خطوات الأسبوع ${sukoonFormatIntArV30(weeklyAverageSteps)}',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV30(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'week': <Map<String, Object?>>[
      for (final SukoonHealthDayV30 d in week) d.toJson(),
    ],
    'doses': <Map<String, Object?>>[
      for (final SukoonMedDoseV30 d in doses) d.toJson(),
    ],
    'stepsGoal': stepsGoal,
    'sleepGoalMinutes': sleepGoalMinutes,
    'waterGoalMl': waterGoalMl,
  };

  factory SukoonHealthStateV30.fromJson(Map<String, Object?> json) =>
      SukoonHealthStateV30(
        week: <SukoonHealthDayV30>[
          for (final Object? d in json['week']! as List<Object?>)
            SukoonHealthDayV30.fromJson(
              (d! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
        ],
        doses: <SukoonMedDoseV30>[
          for (final Object? d in json['doses']! as List<Object?>)
            SukoonMedDoseV30.fromJson(
              (d! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
        ],
        stepsGoal: (json['stepsGoal'] as num?)?.toInt() ?? 10000,
        sleepGoalMinutes: (json['sleepGoalMinutes'] as num?)?.toInt() ?? 480,
        waterGoalMl: (json['waterGoalMl'] as num?)?.toInt() ?? 2500,
      );
}

/// Deterministic sample week for the demo and screenshots: seven
/// specific days, today (السبت) mid-progress, three doses with the
/// morning one already logged. Sample data, labelled as such in
/// the demo — a host replaces it with its own records.
SukoonHealthStateV30 sukoonHealthSampleV30() => SukoonHealthStateV30(
  week: const <SukoonHealthDayV30>[
    SukoonHealthDayV30(
      dateIso: '2026-12-20',
      weekdayAr: 'الأحد',
      steps: 8420,
      sleepMinutes: 425,
      waterMl: 2100,
    ),
    SukoonHealthDayV30(
      dateIso: '2026-12-21',
      weekdayAr: 'الاثنين',
      steps: 10240,
      sleepMinutes: 462,
      waterMl: 2500,
    ),
    SukoonHealthDayV30(
      dateIso: '2026-12-22',
      weekdayAr: 'الثلاثاء',
      steps: 6910,
      sleepMinutes: 398,
      waterMl: 1750,
    ),
    SukoonHealthDayV30(
      dateIso: '2026-12-23',
      weekdayAr: 'الأربعاء',
      steps: 11830,
      sleepMinutes: 495,
      waterMl: 2750,
    ),
    SukoonHealthDayV30(
      dateIso: '2026-12-24',
      weekdayAr: 'الخميس',
      steps: 10480,
      sleepMinutes: 470,
      waterMl: 2400,
    ),
    SukoonHealthDayV30(
      dateIso: '2026-12-25',
      weekdayAr: 'الجمعة',
      steps: 11260,
      sleepMinutes: 512,
      waterMl: 2600,
    ),
    SukoonHealthDayV30(
      dateIso: '2026-12-26',
      weekdayAr: 'السبت',
      steps: 7340,
      sleepMinutes: 440,
      waterMl: 1500,
    ),
  ],
  doses: const <SukoonMedDoseV30>[
    SukoonMedDoseV30(
      id: 'dose-morning',
      nameAr: 'دواء الضغط',
      doseAr: 'قرص واحد ٥ مجم، بعد الفطار',
      timeLabelAr: '٨ صباحًا',
      taken: true,
      takenAtLabelAr: 'اتاخدت ٨:٠٥ صباحًا',
    ),
    SukoonMedDoseV30(
      id: 'dose-noon',
      nameAr: 'فيتامين د',
      doseAr: 'كبسولة واحدة ١٠٠٠ وحدة، مع الغدا',
      timeLabelAr: '٢ ظهرًا',
    ),
    SukoonMedDoseV30(
      id: 'dose-night',
      nameAr: 'دواء الضغط',
      doseAr: 'قرص واحد ٥ مجم، قبل النوم بساعة',
      timeLabelAr: '١٠ مساءً',
    ),
  ],
);

/// Owns the health mutations. The widget listens; a host can also
/// drive it from a notification action or a wearable sync and the
/// ledger follows.
class SukoonHealthControllerV30 extends ChangeNotifier {
  SukoonHealthControllerV30([SukoonHealthStateV30? initial])
    : _state = initial ?? sukoonHealthSampleV30();

  SukoonHealthStateV30 _state;
  SukoonHealthStateV30 get state => _state;

  void _replace(SukoonHealthStateV30 next) {
    _state = next;
    notifyListeners();
  }

  void _updateToday(SukoonHealthDayV30 Function(SukoonHealthDayV30) update) {
    final List<SukoonHealthDayV30> week = <SukoonHealthDayV30>[..._state.week];
    week[week.length - 1] = update(week.last);
    _replace(_state.copyWith(week: week));
  }

  /// Adds [ml] of water to today (a glass is ٢٥٠ مل in the kit).
  void addWater(int ml) {
    if (ml <= 0) throw ArgumentError.value(ml, 'ml', 'must be positive');
    _updateToday((SukoonHealthDayV30 d) => d.copyWith(waterMl: d.waterMl + ml));
  }

  /// Removes water again (a mis-tap), never below zero.
  void removeWater(int ml) {
    if (ml <= 0) throw ArgumentError.value(ml, 'ml', 'must be positive');
    _updateToday(
      (SukoonHealthDayV30 d) =>
          d.copyWith(waterMl: math.max(0, d.waterMl - ml)),
    );
  }

  void addSteps(int steps) {
    if (steps <= 0) {
      throw ArgumentError.value(steps, 'steps', 'must be positive');
    }
    _updateToday((SukoonHealthDayV30 d) => d.copyWith(steps: d.steps + steps));
  }

  void setSleepMinutes(int minutes) {
    if (minutes < 0 || minutes > 24 * 60) {
      throw ArgumentError.value(minutes, 'minutes', 'must be 0–1440');
    }
    _updateToday((SukoonHealthDayV30 d) => d.copyWith(sleepMinutes: minutes));
  }

  /// Logs dose [id] as taken. [takenAtLabelAr] is the host's clock
  /// label; the kit passes «اتسجلت دلوقتي» when it has no clock.
  /// Logging an already-taken dose is a no-op, not a double dose.
  void logDose(String id, {String takenAtLabelAr = 'اتسجلت دلوقتي'}) {
    bool changed = false;
    final List<SukoonMedDoseV30> doses = <SukoonMedDoseV30>[
      for (final SukoonMedDoseV30 d in _state.doses)
        if (d.id == id && !d.taken)
          () {
            changed = true;
            return d.copyWith(taken: true, takenAtLabelAr: takenAtLabelAr);
          }()
        else
          d,
    ];
    if (changed) _replace(_state.copyWith(doses: doses));
  }

  /// Undoes a logged dose (mis-tap), clearing its taken-at label.
  void undoDose(String id) {
    bool changed = false;
    final List<SukoonMedDoseV30> doses = <SukoonMedDoseV30>[
      for (final SukoonMedDoseV30 d in _state.doses)
        if (d.id == id && d.taken)
          () {
            changed = true;
            return d.copyWith(taken: false, clearTakenAt: true);
          }()
        else
          d,
    ];
    if (changed) _replace(_state.copyWith(doses: doses));
  }

  /// Taps in the kit toggle: log if pending, undo if taken.
  void toggleDose(String id, {String takenAtLabelAr = 'اتسجلت دلوقتي'}) {
    final SukoonMedDoseV30? dose = _state.doses
        .where((SukoonMedDoseV30 d) => d.id == id)
        .firstOrNull;
    if (dose == null) return;
    if (dose.taken) {
      undoDose(id);
    } else {
      logDose(id, takenAtLabelAr: takenAtLabelAr);
    }
  }

  void reset(SukoonHealthStateV30 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Travel — itinerary ledger, exact budget split, checklist, countdown
// ---------------------------------------------------------------------------

/// What a leg of the trip is. The label is the ledger word; there
/// are no plane/bed icons — typography carries it.
enum SukoonTripLegKindV30 { flight, hotel, transfer, activity }

extension SukoonTripLegKindV30X on SukoonTripLegKindV30 {
  String get labelAr => switch (this) {
    SukoonTripLegKindV30.flight => 'طيران',
    SukoonTripLegKindV30.hotel => 'إقامة',
    SukoonTripLegKindV30.transfer => 'انتقال',
    SukoonTripLegKindV30.activity => 'نشاط',
  };
}

/// One booked leg: a flight, a hotel, a transfer, an activity.
/// [reference] is the booking code the traveller actually needs at
/// the desk; [done] flips when the leg is behind them.
@immutable
class SukoonTripLegV30 {
  const SukoonTripLegV30({
    required this.id,
    required this.kind,
    required this.titleAr,
    required this.detailAr,
    required this.whenLabelAr,
    required this.cost,
    this.reference,
    this.done = false,
  });

  final String id;
  final SukoonTripLegKindV30 kind;
  final String titleAr;

  /// e.g. «القاهرة ← الغردقة، مقعد ١٤أ، شنطة ٢٣ كجم».
  final String detailAr;

  /// e.g. «الخميس ٩:٤٠ صباحًا».
  final String whenLabelAr;
  final SukoonMoneyV30 cost;
  final String? reference;
  final bool done;

  SukoonTripLegV30 copyWith({bool? done}) => SukoonTripLegV30(
    id: id,
    kind: kind,
    titleAr: titleAr,
    detailAr: detailAr,
    whenLabelAr: whenLabelAr,
    cost: cost,
    reference: reference,
    done: done ?? this.done,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'kind': kind.name,
    'titleAr': titleAr,
    'detailAr': detailAr,
    'whenLabelAr': whenLabelAr,
    'cost': cost.toJson(),
    'reference': reference,
    'done': done,
  };

  factory SukoonTripLegV30.fromJson(Map<String, Object?> json) =>
      SukoonTripLegV30(
        id: json['id']! as String,
        kind: SukoonTripLegKindV30.values.byName(json['kind']! as String),
        titleAr: json['titleAr']! as String,
        detailAr: json['detailAr']! as String,
        whenLabelAr: json['whenLabelAr']! as String,
        cost: SukoonMoneyV30.fromJson(
          (json['cost']! as Map<Object?, Object?>).cast<String, Object?>(),
        ),
        reference: json['reference'] as String?,
        done: (json['done'] as bool?) ?? false,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonTripLegV30 &&
      other.id == id &&
      other.kind == kind &&
      other.titleAr == titleAr &&
      other.detailAr == detailAr &&
      other.whenLabelAr == whenLabelAr &&
      other.cost == cost &&
      other.reference == reference &&
      other.done == done;

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    titleAr,
    detailAr,
    whenLabelAr,
    cost,
    reference,
    done,
  );
}

/// One budget line: what was planned, what is spent so far.
@immutable
class SukoonBudgetLineV30 {
  const SukoonBudgetLineV30({
    required this.id,
    required this.labelAr,
    required this.planned,
    this.spent = SukoonMoneyV30.zero,
  });

  final String id;
  final String labelAr;
  final SukoonMoneyV30 planned;
  final SukoonMoneyV30 spent;

  SukoonMoneyV30 get remaining => planned - spent;
  bool get overBudget => spent > planned;
  double get spentFraction => planned.minorUnits <= 0
      ? (spent.minorUnits > 0 ? 1.0 : 0.0)
      : (spent.minorUnits / planned.minorUnits).clamp(0.0, 1.0);

  SukoonBudgetLineV30 copyWith({
    SukoonMoneyV30? planned,
    SukoonMoneyV30? spent,
  }) => SukoonBudgetLineV30(
    id: id,
    labelAr: labelAr,
    planned: planned ?? this.planned,
    spent: spent ?? this.spent,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'planned': planned.toJson(),
    'spent': spent.toJson(),
  };

  factory SukoonBudgetLineV30.fromJson(Map<String, Object?> json) =>
      SukoonBudgetLineV30(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        planned: SukoonMoneyV30.fromJson(
          (json['planned']! as Map<Object?, Object?>).cast<String, Object?>(),
        ),
        spent: SukoonMoneyV30.fromJson(
          (json['spent']! as Map<Object?, Object?>).cast<String, Object?>(),
        ),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonBudgetLineV30 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.planned == planned &&
      other.spent == spent;

  @override
  int get hashCode => Object.hash(id, labelAr, planned, spent);
}

/// One packing / paperwork checklist item.
@immutable
class SukoonChecklistItemV30 {
  const SukoonChecklistItemV30({
    required this.id,
    required this.labelAr,
    required this.noteAr,
    this.done = false,
  });

  final String id;
  final String labelAr;

  /// The specific note: «ينتهي ٢٠٢٧» beats «مهم».
  final String noteAr;
  final bool done;

  SukoonChecklistItemV30 copyWith({bool? done}) => SukoonChecklistItemV30(
    id: id,
    labelAr: labelAr,
    noteAr: noteAr,
    done: done ?? this.done,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'noteAr': noteAr,
    'done': done,
  };

  factory SukoonChecklistItemV30.fromJson(Map<String, Object?> json) =>
      SukoonChecklistItemV30(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        noteAr: json['noteAr']! as String,
        done: (json['done'] as bool?) ?? false,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonChecklistItemV30 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.noteAr == noteAr &&
      other.done == done;

  @override
  int get hashCode => Object.hash(id, labelAr, noteAr, done);
}

/// Time until departure, broken down for the hero figure.
@immutable
class SukoonCountdownV30 {
  const SukoonCountdownV30({
    required this.days,
    required this.hours,
    required this.minutes,
    required this.past,
  });

  final int days;
  final int hours;
  final int minutes;

  /// True once departure has passed; the figures then read as
  /// elapsed time and [labelAr] says so.
  final bool past;

  String get labelAr {
    final String core =
        '${sukoonFormatIntArV30(days)} يوم و'
        '${sukoonFormatIntArV30(hours)} س و'
        '${sukoonFormatIntArV30(minutes)} د';
    return past ? 'عدّى على الإقلاع $core' : 'باقي على الإقلاع $core';
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonCountdownV30 &&
      other.days == days &&
      other.hours == hours &&
      other.minutes == minutes &&
      other.past == past;

  @override
  int get hashCode => Object.hash(days, hours, minutes, past);
}

/// Immutable travel state. Budget shares, per-traveller splits,
/// checklist progress and the countdown are all computed here.
@immutable
class SukoonTravelStateV30 {
  SukoonTravelStateV30({
    required this.destinationAr,
    required this.departure,
    required List<SukoonTripLegV30> legs,
    required List<SukoonBudgetLineV30> budget,
    required List<SukoonChecklistItemV30> checklist,
    this.travellers = 1,
    this.returnLabelAr = '',
  }) : legs = List<SukoonTripLegV30>.unmodifiable(legs),
       budget = List<SukoonBudgetLineV30>.unmodifiable(budget),
       checklist = List<SukoonChecklistItemV30>.unmodifiable(checklist) {
    if (travellers <= 0) {
      throw ArgumentError.value(travellers, 'travellers', 'must be ≥ 1');
    }
  }

  final String destinationAr;
  final DateTime departure;

  /// e.g. «الرجوع الأحد ٦:١٥ مساءً» — empty hides the line.
  final String returnLabelAr;
  final List<SukoonTripLegV30> legs;
  final List<SukoonBudgetLineV30> budget;
  final List<SukoonChecklistItemV30> checklist;
  final int travellers;

  SukoonMoneyV30 get legsTotal => legs.fold<SukoonMoneyV30>(
    SukoonMoneyV30.zero,
    (SukoonMoneyV30 a, SukoonTripLegV30 l) => a + l.cost,
  );

  SukoonMoneyV30 get plannedTotal => budget.fold<SukoonMoneyV30>(
    SukoonMoneyV30.zero,
    (SukoonMoneyV30 a, SukoonBudgetLineV30 b) => a + b.planned,
  );

  SukoonMoneyV30 get spentTotal => budget.fold<SukoonMoneyV30>(
    SukoonMoneyV30.zero,
    (SukoonMoneyV30 a, SukoonBudgetLineV30 b) => a + b.spent,
  );

  SukoonMoneyV30 get remainingTotal => plannedTotal - spentTotal;

  /// Planned share of each budget line in basis points, largest
  /// remainder — sums to exactly 10000 (١٠٠٪) when anything is
  /// planned. Index-aligned with [budget].
  List<int> get budgetShareBasisPoints => sukoonBasisPointSharesV30(<int>[
    for (final SukoonBudgetLineV30 b in budget) b.planned.minorUnits,
  ]);

  List<SukoonBudgetLineV30> get overBudgetLines => <SukoonBudgetLineV30>[
    for (final SukoonBudgetLineV30 b in budget)
      if (b.overBudget) b,
  ];

  /// The planned total split per traveller, exact to the piastre:
  /// the shares sum back to [plannedTotal].
  List<SukoonMoneyV30> get perTravellerShares =>
      plannedTotal.splitExact(travellers);

  int get checklistDone =>
      checklist.where((SukoonChecklistItemV30 c) => c.done).length;
  double get checklistProgress =>
      checklist.isEmpty ? 1.0 : checklistDone / checklist.length;

  SukoonChecklistItemV30? get nextChecklistItem {
    for (final SukoonChecklistItemV30 c in checklist) {
      if (!c.done) return c;
    }
    return null;
  }

  int get legsDone => legs.where((SukoonTripLegV30 l) => l.done).length;

  /// Countdown from [now] (injectable for tests and screenshots).
  SukoonCountdownV30 countdown(DateTime now) {
    final Duration diff = departure.difference(now);
    final bool past = diff.isNegative;
    final Duration abs = diff.abs();
    return SukoonCountdownV30(
      days: abs.inDays,
      hours: abs.inHours % 24,
      minutes: abs.inMinutes % 60,
      past: past,
    );
  }

  SukoonTravelStateV30 copyWith({
    String? destinationAr,
    DateTime? departure,
    String? returnLabelAr,
    List<SukoonTripLegV30>? legs,
    List<SukoonBudgetLineV30>? budget,
    List<SukoonChecklistItemV30>? checklist,
    int? travellers,
  }) => SukoonTravelStateV30(
    destinationAr: destinationAr ?? this.destinationAr,
    departure: departure ?? this.departure,
    returnLabelAr: returnLabelAr ?? this.returnLabelAr,
    legs: legs ?? this.legs,
    budget: budget ?? this.budget,
    checklist: checklist ?? this.checklist,
    travellers: travellers ?? this.travellers,
  );

  List<String> get copyLines => <String>[
    'السفر · $destinationAr',
    'الميزانية المخططة ${plannedTotal.formatAr()} '
        'لـ${sukoonFormatIntArV30(travellers)} مسافرين',
    'اتصرف ${spentTotal.formatAr()} وباقي ${remainingTotal.formatAr()}',
    'قائمة التجهيز ${sukoonFormatIntArV30(checklistDone)} '
        'من ${sukoonFormatIntArV30(checklist.length)}',
    for (final SukoonTripLegV30 l in legs)
      '${l.kind.labelAr} ${l.titleAr} ${l.whenLabelAr} ${l.cost.formatAr()}',
    for (final SukoonBudgetLineV30 b in budget)
      '${b.labelAr} مخطط ${b.planned.formatAr()} '
          'اتصرف ${b.spent.formatAr()}',
    for (final SukoonChecklistItemV30 c in checklist)
      '${c.labelAr} ${c.noteAr}',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV30(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'destinationAr': destinationAr,
    'departureIso': departure.toIso8601String(),
    'returnLabelAr': returnLabelAr,
    'travellers': travellers,
    'legs': <Map<String, Object?>>[
      for (final SukoonTripLegV30 l in legs) l.toJson(),
    ],
    'budget': <Map<String, Object?>>[
      for (final SukoonBudgetLineV30 b in budget) b.toJson(),
    ],
    'checklist': <Map<String, Object?>>[
      for (final SukoonChecklistItemV30 c in checklist) c.toJson(),
    ],
  };

  factory SukoonTravelStateV30.fromJson(Map<String, Object?> json) =>
      SukoonTravelStateV30(
        destinationAr: json['destinationAr']! as String,
        departure: DateTime.parse(json['departureIso']! as String),
        returnLabelAr: (json['returnLabelAr'] as String?) ?? '',
        travellers: (json['travellers'] as num?)?.toInt() ?? 1,
        legs: <SukoonTripLegV30>[
          for (final Object? l in json['legs']! as List<Object?>)
            SukoonTripLegV30.fromJson(
              (l! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
        ],
        budget: <SukoonBudgetLineV30>[
          for (final Object? b in json['budget']! as List<Object?>)
            SukoonBudgetLineV30.fromJson(
              (b! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
        ],
        checklist: <SukoonChecklistItemV30>[
          for (final Object? c in json['checklist']! as List<Object?>)
            SukoonChecklistItemV30.fromJson(
              (c! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
        ],
      );
}

/// Sample trip for the demo: Cairo → Hurghada, departing six days
/// and four hours after [now] so the countdown is always live in
/// screenshots. Sample data; a host supplies its own bookings.
SukoonTravelStateV30 sukoonTravelSampleV30({DateTime? now}) {
  final DateTime base = now ?? DateTime.now();
  return SukoonTravelStateV30(
    destinationAr: 'الغردقة',
    departure: base.add(const Duration(days: 6, hours: 4, minutes: 25)),
    returnLabelAr: 'الرجوع الأحد ٦:١٥ مساءً، هبوط القاهرة ٧:٢٠',
    travellers: 3,
    legs: const <SukoonTripLegV30>[
      SukoonTripLegV30(
        id: 'leg-flight-out',
        kind: SukoonTripLegKindV30.flight,
        titleAr: 'القاهرة ← الغردقة',
        detailAr: 'مقعد ١٤أ، شنطة ٢٣ كجم، بوابة بتتحدد قبلها بساعتين',
        whenLabelAr: 'الخميس ٩:٤٠ صباحًا',
        cost: SukoonMoneyV30.egp(4850),
        reference: 'حجز MS-4821',
      ),
      SukoonTripLegV30(
        id: 'leg-hotel',
        kind: SukoonTripLegKindV30.hotel,
        titleAr: 'فندق الشاطئ — ٣ ليالٍ',
        detailAr: 'غرفة بحرية لثلاثة، فطار مشمول، دخول من ٢ ظهرًا',
        whenLabelAr: 'الخميس ٢ ظهرًا',
        cost: SukoonMoneyV30.egp(12600),
        reference: 'تأكيد HT-9034',
      ),
      SukoonTripLegV30(
        id: 'leg-transfer',
        kind: SukoonTripLegKindV30.transfer,
        titleAr: 'مطار الغردقة ← الفندق',
        detailAr: 'عربية لثلاثة وشنطتين، السواق بيتصل عند الهبوط',
        whenLabelAr: 'الخميس ١١:٣٠ صباحًا',
        cost: SukoonMoneyV30.egp(650),
      ),
      SukoonTripLegV30(
        id: 'leg-activity',
        kind: SukoonTripLegKindV30.activity,
        titleAr: 'رحلة بحرية لجزيرة الجفتون',
        detailAr: '٣ أفراد، غدا على المركب، رجوع قبل المغرب',
        whenLabelAr: 'الجمعة ٨ صباحًا',
        cost: SukoonMoneyV30.egp(2700),
        reference: 'حجز BT-117',
      ),
      SukoonTripLegV30(
        id: 'leg-flight-back',
        kind: SukoonTripLegKindV30.flight,
        titleAr: 'الغردقة ← القاهرة',
        detailAr: 'مقعد ٩ج، شنطة ٢٣ كجم، وصول ٧:٢٠ مساءً',
        whenLabelAr: 'الأحد ٦:١٥ مساءً',
        cost: SukoonMoneyV30.egp(4620),
        reference: 'حجز MS-4822',
      ),
    ],
    budget: const <SukoonBudgetLineV30>[
      SukoonBudgetLineV30(
        id: 'budget-stay',
        labelAr: 'الإقامة والطيران',
        planned: SukoonMoneyV30.egp(22000),
        spent: SukoonMoneyV30.egp(22070),
      ),
      SukoonBudgetLineV30(
        id: 'budget-food',
        labelAr: 'الأكل',
        planned: SukoonMoneyV30.egp(6000),
        spent: SukoonMoneyV30.egp(1450),
      ),
      SukoonBudgetLineV30(
        id: 'budget-activities',
        labelAr: 'الأنشطة',
        planned: SukoonMoneyV30.egp(4500),
        spent: SukoonMoneyV30.egp(2700),
      ),
      SukoonBudgetLineV30(
        id: 'budget-transport',
        labelAr: 'الانتقالات',
        planned: SukoonMoneyV30.egp(2000),
        spent: SukoonMoneyV30.egp(650),
      ),
      SukoonBudgetLineV30(
        id: 'budget-buffer',
        labelAr: 'احتياطي',
        planned: SukoonMoneyV30.egp(2500),
      ),
    ],
    checklist: const <SukoonChecklistItemV30>[
      SukoonChecklistItemV30(
        id: 'check-id',
        labelAr: 'البطاقة الشخصية',
        noteAr: 'سارية لحد ٢٠٢٨، في المحفظة',
        done: true,
      ),
      SukoonChecklistItemV30(
        id: 'check-boarding',
        labelAr: 'بطاقة الصعود',
        noteAr: 'تتفتح قبل الإقلاع بـ٢٤ ساعة',
      ),
      SukoonChecklistItemV30(
        id: 'check-charger',
        labelAr: 'شاحن وباور بانك',
        noteAr: 'الباور بانك ١٠٬٠٠٠ مللي أمبير، في شنطة اليد',
        done: true,
      ),
      SukoonChecklistItemV30(
        id: 'check-meds',
        labelAr: 'دواء الضغط',
        noteAr: '٦ أقراص تكفي ٣ أيام وزيادة يوم',
      ),
      SukoonChecklistItemV30(
        id: 'check-swim',
        labelAr: 'مايوه ومنشفة شاطئ',
        noteAr: 'المنشفة بتتأجر في الفندق بـ١٠٠ في اليوم',
      ),
      SukoonChecklistItemV30(
        id: 'check-cash',
        labelAr: 'كاش ٢٬٠٠٠ ج.م',
        noteAr: 'للبقشيش والتاكسي، الكارت للباقي',
      ),
    ],
  );
}

/// Owns the travel mutations: checklist ticks, leg completion,
/// spending against a budget line.
class SukoonTravelControllerV30 extends ChangeNotifier {
  SukoonTravelControllerV30([SukoonTravelStateV30? initial])
    : _state = initial ?? sukoonTravelSampleV30();

  SukoonTravelStateV30 _state;
  SukoonTravelStateV30 get state => _state;

  void _replace(SukoonTravelStateV30 next) {
    _state = next;
    notifyListeners();
  }

  void toggleChecklistItem(String id) {
    bool changed = false;
    final List<SukoonChecklistItemV30> checklist = <SukoonChecklistItemV30>[
      for (final SukoonChecklistItemV30 c in _state.checklist)
        if (c.id == id)
          () {
            changed = true;
            return c.copyWith(done: !c.done);
          }()
        else
          c,
    ];
    if (changed) _replace(_state.copyWith(checklist: checklist));
  }

  void setChecklistItem(String id, {required bool done}) {
    bool changed = false;
    final List<SukoonChecklistItemV30> checklist = <SukoonChecklistItemV30>[
      for (final SukoonChecklistItemV30 c in _state.checklist)
        if (c.id == id && c.done != done)
          () {
            changed = true;
            return c.copyWith(done: done);
          }()
        else
          c,
    ];
    if (changed) _replace(_state.copyWith(checklist: checklist));
  }

  void toggleLegDone(String id) {
    bool changed = false;
    final List<SukoonTripLegV30> legs = <SukoonTripLegV30>[
      for (final SukoonTripLegV30 l in _state.legs)
        if (l.id == id)
          () {
            changed = true;
            return l.copyWith(done: !l.done);
          }()
        else
          l,
    ];
    if (changed) _replace(_state.copyWith(legs: legs));
  }

  /// Records [amount] spent against budget line [id]. Spending may
  /// pass the plan — the line then reports [SukoonBudgetLineV30
  /// .overBudget] instead of silently clamping the truth.
  void addSpent(String id, SukoonMoneyV30 amount) {
    if (amount.isNegative) {
      throw ArgumentError.value(amount, 'amount', 'must not be negative');
    }
    bool changed = false;
    final List<SukoonBudgetLineV30> budget = <SukoonBudgetLineV30>[
      for (final SukoonBudgetLineV30 b in _state.budget)
        if (b.id == id)
          () {
            changed = true;
            return b.copyWith(spent: b.spent + amount);
          }()
        else
          b,
    ];
    if (changed) _replace(_state.copyWith(budget: budget));
  }

  void reset(SukoonTravelStateV30 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Food — menu ledger, cart with exact totals, order tracking, reorder
// ---------------------------------------------------------------------------

/// One menu item. [minutes] is prep time, [kcal] is stated because
/// the ledger states facts; [available] false keeps the row visible
/// with its reason instead of making it vanish.
@immutable
class SukoonMenuItemV30 {
  const SukoonMenuItemV30({
    required this.id,
    required this.nameAr,
    required this.noteAr,
    required this.categoryAr,
    required this.price,
    required this.minutes,
    required this.kcal,
    this.available = true,
    this.unavailableNoteAr,
  });

  final String id;
  final String nameAr;
  final String noteAr;
  final String categoryAr;
  final SukoonMoneyV30 price;
  final int minutes;
  final int kcal;
  final bool available;
  final String? unavailableNoteAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'nameAr': nameAr,
    'noteAr': noteAr,
    'categoryAr': categoryAr,
    'price': price.toJson(),
    'minutes': minutes,
    'kcal': kcal,
    'available': available,
    'unavailableNoteAr': unavailableNoteAr,
  };

  factory SukoonMenuItemV30.fromJson(Map<String, Object?> json) =>
      SukoonMenuItemV30(
        id: json['id']! as String,
        nameAr: json['nameAr']! as String,
        noteAr: json['noteAr']! as String,
        categoryAr: json['categoryAr']! as String,
        price: SukoonMoneyV30.fromJson(
          (json['price']! as Map<Object?, Object?>).cast<String, Object?>(),
        ),
        minutes: (json['minutes']! as num).toInt(),
        kcal: (json['kcal']! as num).toInt(),
        available: (json['available'] as bool?) ?? true,
        unavailableNoteAr: json['unavailableNoteAr'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonMenuItemV30 &&
      other.id == id &&
      other.nameAr == nameAr &&
      other.noteAr == noteAr &&
      other.categoryAr == categoryAr &&
      other.price == price &&
      other.minutes == minutes &&
      other.kcal == kcal &&
      other.available == available &&
      other.unavailableNoteAr == unavailableNoteAr;

  @override
  int get hashCode => Object.hash(
    id,
    nameAr,
    noteAr,
    categoryAr,
    price,
    minutes,
    kcal,
    available,
    unavailableNoteAr,
  );
}

/// One cart line: an item id and a quantity ≥ 1. Quantity zero is
/// represented by the line's absence, never by a zero row.
@immutable
class SukoonCartLineV30 {
  SukoonCartLineV30({required this.itemId, required this.quantity}) {
    if (quantity <= 0) {
      throw ArgumentError.value(quantity, 'quantity', 'must be ≥ 1');
    }
  }

  final String itemId;
  final int quantity;

  Map<String, Object?> toJson() => <String, Object?>{
    'itemId': itemId,
    'quantity': quantity,
  };

  factory SukoonCartLineV30.fromJson(Map<String, Object?> json) =>
      SukoonCartLineV30(
        itemId: json['itemId']! as String,
        quantity: (json['quantity']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonCartLineV30 &&
      other.itemId == itemId &&
      other.quantity == quantity;

  @override
  int get hashCode => Object.hash(itemId, quantity);
}

/// Order tracking steps, in order. The ETA shrinks as steps pass.
enum SukoonOrderStepV30 { placed, preparing, onWay, delivered }

extension SukoonOrderStepV30X on SukoonOrderStepV30 {
  String get labelAr => switch (this) {
    SukoonOrderStepV30.placed => 'الطلب اتأكد',
    SukoonOrderStepV30.preparing => 'بيتجهز في المطبخ',
    SukoonOrderStepV30.onWay => 'المندوب في الطريق',
    SukoonOrderStepV30.delivered => 'وصل واتسلّم',
  };

  /// Minutes still expected once this step is reached, for a
  /// typical order; the order's own prep time scales [preparing].
  int get baseEtaMinutes => switch (this) {
    SukoonOrderStepV30.placed => 45,
    SukoonOrderStepV30.preparing => 30,
    SukoonOrderStepV30.onWay => 12,
    SukoonOrderStepV30.delivered => 0,
  };
}

/// A placed order: a frozen snapshot of lines and money, so later
/// menu price changes never rewrite what was charged. [step]
/// advances through tracking; [reorder] in the controller rebuilds
/// a cart from [lines].
@immutable
class SukoonOrderV30 {
  SukoonOrderV30({
    required this.id,
    required List<SukoonCartLineV30> lines,
    required this.subtotal,
    required this.deliveryFee,
    required this.tax,
    required this.total,
    required this.placedAtLabelAr,
    this.step = SukoonOrderStepV30.placed,
    this.courierAr,
  }) : lines = List<SukoonCartLineV30>.unmodifiable(lines);

  final String id;
  final List<SukoonCartLineV30> lines;
  final SukoonMoneyV30 subtotal;
  final SukoonMoneyV30 deliveryFee;
  final SukoonMoneyV30 tax;
  final SukoonMoneyV30 total;
  final String placedAtLabelAr;
  final SukoonOrderStepV30 step;

  /// e.g. «أحمد — موتوسيكل أبيض، آخر الرقم ٤٢١».
  final String? courierAr;

  int get itemCount =>
      lines.fold<int>(0, (int a, SukoonCartLineV30 l) => a + l.quantity);

  double get trackingProgress =>
      step.index / (SukoonOrderStepV30.values.length - 1);

  int get etaMinutes => step.baseEtaMinutes;

  bool get isDelivered => step == SukoonOrderStepV30.delivered;

  SukoonOrderV30 copyWith({SukoonOrderStepV30? step, String? courierAr}) =>
      SukoonOrderV30(
        id: id,
        lines: lines,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        tax: tax,
        total: total,
        placedAtLabelAr: placedAtLabelAr,
        step: step ?? this.step,
        courierAr: courierAr ?? this.courierAr,
      );

  /// Next tracking step, or this order unchanged once delivered.
  SukoonOrderV30 advance() {
    if (isDelivered) return this;
    return copyWith(step: SukoonOrderStepV30.values[step.index + 1]);
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'lines': <Map<String, Object?>>[
      for (final SukoonCartLineV30 l in lines) l.toJson(),
    ],
    'subtotal': subtotal.toJson(),
    'deliveryFee': deliveryFee.toJson(),
    'tax': tax.toJson(),
    'total': total.toJson(),
    'placedAtLabelAr': placedAtLabelAr,
    'step': step.name,
    'courierAr': courierAr,
  };

  factory SukoonOrderV30.fromJson(Map<String, Object?> json) {
    SukoonMoneyV30 money(String key) => SukoonMoneyV30.fromJson(
      (json[key]! as Map<Object?, Object?>).cast<String, Object?>(),
    );
    return SukoonOrderV30(
      id: json['id']! as String,
      lines: <SukoonCartLineV30>[
        for (final Object? l in json['lines']! as List<Object?>)
          SukoonCartLineV30.fromJson(
            (l! as Map<Object?, Object?>).cast<String, Object?>(),
          ),
      ],
      subtotal: money('subtotal'),
      deliveryFee: money('deliveryFee'),
      tax: money('tax'),
      total: money('total'),
      placedAtLabelAr: json['placedAtLabelAr']! as String,
      step: SukoonOrderStepV30.values.byName(json['step']! as String),
      courierAr: json['courierAr'] as String?,
    );
  }
}

/// Immutable food state: menu, cart, pricing rules, last order.
///
/// Money rules, stated once and computed exactly:
/// subtotal = Σ price × quantity; delivery is [deliveryFee] unless
/// the cart is empty or the subtotal reaches
/// [freeDeliveryThreshold]; tax is [taxBasisPoints] of the
/// *subtotal only* (delivery is not taxed), half-up to the
/// piastre; total = subtotal + delivery + tax.
@immutable
class SukoonFoodStateV30 {
  SukoonFoodStateV30({
    required this.restaurantAr,
    required List<SukoonMenuItemV30> menu,
    List<SukoonCartLineV30> cart = const <SukoonCartLineV30>[],
    this.deliveryFee = const SukoonMoneyV30.egp(35),
    this.freeDeliveryThreshold = const SukoonMoneyV30.egp(400),
    this.taxBasisPoints = 1400,
    this.lastOrder,
  }) : menu = List<SukoonMenuItemV30>.unmodifiable(menu),
       cart = List<SukoonCartLineV30>.unmodifiable(cart) {
    if (taxBasisPoints < 0 || taxBasisPoints > 10000) {
      throw ArgumentError.value(
        taxBasisPoints,
        'taxBasisPoints',
        'must be 0–10000',
      );
    }
    final Set<String> ids = <String>{
      for (final SukoonMenuItemV30 m in menu) m.id,
    };
    for (final SukoonCartLineV30 line in cart) {
      if (!ids.contains(line.itemId)) {
        throw ArgumentError('cart line for unknown item ${line.itemId}');
      }
    }
  }

  final String restaurantAr;
  final List<SukoonMenuItemV30> menu;
  final List<SukoonCartLineV30> cart;
  final SukoonMoneyV30 deliveryFee;
  final SukoonMoneyV30 freeDeliveryThreshold;

  /// 1400 = 14% VAT, the Egyptian standard rate.
  final int taxBasisPoints;
  final SukoonOrderV30? lastOrder;

  SukoonMenuItemV30? itemById(String id) {
    for (final SukoonMenuItemV30 m in menu) {
      if (m.id == id) return m;
    }
    return null;
  }

  int quantityOf(String itemId) {
    for (final SukoonCartLineV30 l in cart) {
      if (l.itemId == itemId) return l.quantity;
    }
    return 0;
  }

  bool get cartIsEmpty => cart.isEmpty;
  int get itemCount =>
      cart.fold<int>(0, (int a, SukoonCartLineV30 l) => a + l.quantity);

  SukoonMoneyV30 lineTotal(SukoonCartLineV30 line) =>
      itemById(line.itemId)!.price * line.quantity;

  SukoonMoneyV30 get subtotal => cart.fold<SukoonMoneyV30>(
    SukoonMoneyV30.zero,
    (SukoonMoneyV30 a, SukoonCartLineV30 l) => a + lineTotal(l),
  );

  bool get deliveryIsFree => !cartIsEmpty && subtotal >= freeDeliveryThreshold;

  SukoonMoneyV30 get deliveryCharged =>
      (cartIsEmpty || deliveryIsFree) ? SukoonMoneyV30.zero : deliveryFee;

  /// How much more subtotal unlocks free delivery (zero when free
  /// or when the cart is empty — an empty cart is not "٣٥ away").
  SukoonMoneyV30 get amountToFreeDelivery {
    if (cartIsEmpty || deliveryIsFree) return SukoonMoneyV30.zero;
    return freeDeliveryThreshold - subtotal;
  }

  /// Tax on the subtotal only, half-up, exact minor units.
  SukoonMoneyV30 get tax => subtotal.percentBasisPoints(taxBasisPoints);

  SukoonMoneyV30 get total => subtotal + deliveryCharged + tax;

  /// Longest prep time in the cart — the kitchen's bottleneck.
  int get prepMinutes => cart.fold<int>(
    0,
    (int a, SukoonCartLineV30 l) => math.max(a, itemById(l.itemId)!.minutes),
  );

  int get cartKcal => cart.fold<int>(
    0,
    (int a, SukoonCartLineV30 l) => a + itemById(l.itemId)!.kcal * l.quantity,
  );

  SukoonFoodStateV30 copyWith({
    String? restaurantAr,
    List<SukoonMenuItemV30>? menu,
    List<SukoonCartLineV30>? cart,
    SukoonMoneyV30? deliveryFee,
    SukoonMoneyV30? freeDeliveryThreshold,
    int? taxBasisPoints,
    SukoonOrderV30? lastOrder,
    bool clearLastOrder = false,
  }) => SukoonFoodStateV30(
    restaurantAr: restaurantAr ?? this.restaurantAr,
    menu: menu ?? this.menu,
    cart: cart ?? this.cart,
    deliveryFee: deliveryFee ?? this.deliveryFee,
    freeDeliveryThreshold: freeDeliveryThreshold ?? this.freeDeliveryThreshold,
    taxBasisPoints: taxBasisPoints ?? this.taxBasisPoints,
    lastOrder: clearLastOrder ? null : (lastOrder ?? this.lastOrder),
  );

  List<String> get copyLines => <String>[
    'الطعام · $restaurantAr',
    'السلة ${sukoonFormatIntArV30(itemCount)} أصناف '
        'بـ${subtotal.formatAr()} قبل التوصيل والضريبة',
    'التوصيل ${deliveryCharged.formatAr()} '
        'ومجاني فوق ${freeDeliveryThreshold.formatAr()}',
    'ضريبة ${sukoonFormatBasisPointsArV30(taxBasisPoints)} '
        'على الأكل بس: ${tax.formatAr()}',
    'الإجمالي ${total.formatAr()}',
    for (final SukoonMenuItemV30 m in menu)
      '${m.nameAr} ${m.price.formatAr()} ${m.noteAr}',
    if (lastOrder != null)
      'آخر طلب ${lastOrder!.id} بـ${lastOrder!.total.formatAr()} '
          '${lastOrder!.step.labelAr}',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV30(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'restaurantAr': restaurantAr,
    'menu': <Map<String, Object?>>[
      for (final SukoonMenuItemV30 m in menu) m.toJson(),
    ],
    'cart': <Map<String, Object?>>[
      for (final SukoonCartLineV30 l in cart) l.toJson(),
    ],
    'deliveryFee': deliveryFee.toJson(),
    'freeDeliveryThreshold': freeDeliveryThreshold.toJson(),
    'taxBasisPoints': taxBasisPoints,
    'lastOrder': lastOrder?.toJson(),
  };

  factory SukoonFoodStateV30.fromJson(Map<String, Object?> json) {
    SukoonMoneyV30 money(String key) => SukoonMoneyV30.fromJson(
      (json[key]! as Map<Object?, Object?>).cast<String, Object?>(),
    );
    final Object? order = json['lastOrder'];
    return SukoonFoodStateV30(
      restaurantAr: json['restaurantAr']! as String,
      menu: <SukoonMenuItemV30>[
        for (final Object? m in json['menu']! as List<Object?>)
          SukoonMenuItemV30.fromJson(
            (m! as Map<Object?, Object?>).cast<String, Object?>(),
          ),
      ],
      cart: <SukoonCartLineV30>[
        for (final Object? l in json['cart']! as List<Object?>)
          SukoonCartLineV30.fromJson(
            (l! as Map<Object?, Object?>).cast<String, Object?>(),
          ),
      ],
      deliveryFee: money('deliveryFee'),
      freeDeliveryThreshold: money('freeDeliveryThreshold'),
      taxBasisPoints: (json['taxBasisPoints'] as num?)?.toInt() ?? 1400,
      lastOrder: order == null
          ? null
          : SukoonOrderV30.fromJson(
              (order as Map<Object?, Object?>).cast<String, Object?>(),
            ),
    );
  }
}

/// Sample menu for the demo: one Cairo kitchen, six specific items
/// (one sold out, with its reason), a cart already holding the
/// Thursday dinner, and a delivered last order to reorder from.
SukoonFoodStateV30 sukoonFoodSampleV30() => SukoonFoodStateV30(
  restaurantAr: 'مطبخ المعادي',
  menu: const <SukoonMenuItemV30>[
    SukoonMenuItemV30(
      id: 'item-bamia',
      nameAr: 'طاجن بامية باللحمة',
      noteAr: 'لحمة موزة، رز بالشعيرية، بيكفي اتنين',
      categoryAr: 'أطباق رئيسية',
      price: SukoonMoneyV30.egp(285),
      minutes: 35,
      kcal: 780,
    ),
    SukoonMenuItemV30(
      id: 'item-molokhia',
      nameAr: 'ملوخية بالأرانب',
      noteAr: 'طشة ثوم، رز أبيض، ربع أرنب',
      categoryAr: 'أطباق رئيسية',
      price: SukoonMoneyV30.egp(320),
      minutes: 40,
      kcal: 720,
    ),
    SukoonMenuItemV30(
      id: 'item-feteer',
      nameAr: 'فطير مشلتت بالسمن البلدي',
      noteAr: 'قطر ٣٠ سم، عسل أسود وجبنة قديمة',
      categoryAr: 'فطير',
      price: SukoonMoneyV30.egp(145, 50),
      minutes: 25,
      kcal: 940,
    ),
    SukoonMenuItemV30(
      id: 'item-salad',
      nameAr: 'سلطة بلدي',
      noteAr: 'طماطم وخيار وبصل، ليمون وكمون',
      categoryAr: 'جانبي',
      price: SukoonMoneyV30.egp(45),
      minutes: 10,
      kcal: 120,
    ),
    SukoonMenuItemV30(
      id: 'item-soup',
      nameAr: 'شوربة لسان عصفور',
      noteAr: 'مرقة فراخ بلدي، ليمون على جنب',
      categoryAr: 'جانبي',
      price: SukoonMoneyV30.egp(60),
      minutes: 15,
      kcal: 210,
    ),
    SukoonMenuItemV30(
      id: 'item-kunafa',
      nameAr: 'كنافة نابلسية',
      noteAr: 'خلصت النهارده ٦ مساءً، ترجع بكره ١٢ ظهرًا',
      categoryAr: 'حلو',
      price: SukoonMoneyV30.egp(95),
      minutes: 20,
      kcal: 460,
      available: false,
      unavailableNoteAr: 'خلصت النهارده',
    ),
  ],
  cart: <SukoonCartLineV30>[
    SukoonCartLineV30(itemId: 'item-bamia', quantity: 1),
    SukoonCartLineV30(itemId: 'item-salad', quantity: 2),
  ],
  lastOrder: SukoonOrderV30(
    id: 'طلب ١٢٤٧',
    lines: <SukoonCartLineV30>[
      SukoonCartLineV30(itemId: 'item-molokhia', quantity: 1),
      SukoonCartLineV30(itemId: 'item-soup', quantity: 2),
    ],
    subtotal: const SukoonMoneyV30.egp(440),
    deliveryFee: SukoonMoneyV30.zero,
    tax: const SukoonMoneyV30.egp(61, 60),
    total: const SukoonMoneyV30.egp(501, 60),
    placedAtLabelAr: 'الخميس اللي فات ٧:٢٥ مساءً',
    step: SukoonOrderStepV30.delivered,
    courierAr: 'أحمد — وصل ٧:٢٥ مساءً',
  ),
);

/// Owns the food mutations: cart quantities, placing an order
/// (freezes the money snapshot, clears the cart), advancing
/// tracking, and reordering the last order back into the cart.
class SukoonFoodControllerV30 extends ChangeNotifier {
  SukoonFoodControllerV30([SukoonFoodStateV30? initial])
    : _state = initial ?? sukoonFoodSampleV30();

  SukoonFoodStateV30 _state;
  SukoonFoodStateV30 get state => _state;

  void _replace(SukoonFoodStateV30 next) {
    _state = next;
    notifyListeners();
  }

  /// Sets the quantity of [itemId]; zero removes the line.
  /// Unavailable or unknown items are refused, not silently added.
  void setQuantity(String itemId, int quantity) {
    if (quantity < 0) {
      throw ArgumentError.value(quantity, 'quantity', 'must be ≥ 0');
    }
    final SukoonMenuItemV30? item = _state.itemById(itemId);
    if (item == null || !item.available) return;
    final List<SukoonCartLineV30> cart = <SukoonCartLineV30>[
      for (final SukoonCartLineV30 l in _state.cart)
        if (l.itemId != itemId) l,
      if (quantity > 0) SukoonCartLineV30(itemId: itemId, quantity: quantity),
    ];
    // Keep menu order in the cart ledger, whatever order taps came in.
    final Map<String, int> menuOrder = <String, int>{
      for (int i = 0; i < _state.menu.length; i++) _state.menu[i].id: i,
    };
    cart.sort(
      (SukoonCartLineV30 a, SukoonCartLineV30 b) =>
          menuOrder[a.itemId]!.compareTo(menuOrder[b.itemId]!),
    );
    _replace(_state.copyWith(cart: cart));
  }

  void addItem(String itemId) =>
      setQuantity(itemId, _state.quantityOf(itemId) + 1);

  void removeOne(String itemId) {
    final int q = _state.quantityOf(itemId);
    if (q > 0) setQuantity(itemId, q - 1);
  }

  void clearCart() {
    if (!_state.cartIsEmpty) {
      _replace(_state.copyWith(cart: const <SukoonCartLineV30>[]));
    }
  }

  /// Places the order: freezes subtotal/delivery/tax/total into a
  /// [SukoonOrderV30], clears the cart, returns the order. Null
  /// when the cart is empty — no zero-pound orders.
  SukoonOrderV30? placeOrder({
    required String id,
    String placedAtLabelAr = 'اتطلب دلوقتي',
    String? courierAr,
  }) {
    if (_state.cartIsEmpty) return null;
    final SukoonOrderV30 order = SukoonOrderV30(
      id: id,
      lines: _state.cart,
      subtotal: _state.subtotal,
      deliveryFee: _state.deliveryCharged,
      tax: _state.tax,
      total: _state.total,
      placedAtLabelAr: placedAtLabelAr,
      courierAr: courierAr,
    );
    _replace(
      _state.copyWith(cart: const <SukoonCartLineV30>[], lastOrder: order),
    );
    return order;
  }

  /// Advances the last order one tracking step. No-op once
  /// delivered or when there is no order.
  void advanceOrderStep() {
    final SukoonOrderV30? order = _state.lastOrder;
    if (order == null || order.isDelivered) return;
    _replace(_state.copyWith(lastOrder: order.advance()));
  }

  /// Rebuilds the cart from the last order's lines, skipping items
  /// that are no longer on the menu or sold out. Returns how many
  /// lines were restored.
  int reorder() {
    final SukoonOrderV30? order = _state.lastOrder;
    if (order == null) return 0;
    final List<SukoonCartLineV30> cart = <SukoonCartLineV30>[
      for (final SukoonCartLineV30 l in order.lines)
        if (_state.itemById(l.itemId)?.available ?? false) l,
    ];
    _replace(_state.copyWith(cart: cart));
    return cart.length;
  }

  void reset(SukoonFoodStateV30 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Widgets — three interactive ledgers on the v28 palette and parts.
// Solid surfaces; the island pill is the only functional-glass element.
// ---------------------------------------------------------------------------

/// Petal corner (v26/v28 mark): three generous corners, one tight
/// bottom-end corner trailing the reading direction.
BorderRadiusDirectional _petalV30(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

/// Section rule: title, hairline, one trailing fact. The v29 ledger
/// header, shared by the three kits.
class _SectionRuleV30 extends StatelessWidget {
  const _SectionRuleV30({
    required this.titleAr,
    required this.trailingAr,
    required this.palette,
  });

  final String titleAr;
  final String trailingAr;
  final SukoonV28Palette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(titleAr, style: SukoonTypeScaleV26.title(palette.ink)),
        const SizedBox(width: 12),
        Expanded(child: Container(height: 1, color: palette.hairline)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            trailingAr,
            textAlign: TextAlign.end,
            style: SukoonTypeScaleV26.caption(palette.muted)
                .copyWith(height: 1.8),
          ),
        ),
      ],
    );
  }
}

/// A computed progress bar: solid track, sage fill, petal corner.
/// Set at 86% measure so the row keeps the ledger asymmetry.
class _ProgressBarV30 extends StatelessWidget {
  const _ProgressBarV30({required this.fraction, required this.palette});

  final double fraction;
  final SukoonV28Palette palette;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: 0.86,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        height: 8,
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: _petalV30(8),
          border: Border.all(color: palette.hairline),
        ),
        child: FractionallySizedBox(
          widthFactor: fraction.clamp(0.0, 1.0),
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: _petalV30(8),
            ),
          ),
        ),
      ),
    );
  }
}

/// Label + value + computed bar, one ledger line of progress.
class _ProgressRowV30 extends StatelessWidget {
  const _ProgressRowV30({
    required this.labelAr,
    required this.valueAr,
    required this.noteAr,
    required this.fraction,
    required this.palette,
  });

  final String labelAr;
  final String valueAr;
  final String noteAr;
  final double fraction;
  final SukoonV28Palette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(2, 8, 2, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      labelAr,
                      style: SukoonTypeScaleV26.title(palette.ink)
                          .copyWith(fontSize: 16),
                    ),
                    Text(
                      noteAr,
                      style: SukoonTypeScaleV26.caption(palette.muted)
                          .copyWith(height: 1.8),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                valueAr,
                textAlign: TextAlign.end,
                style: SukoonTypeScaleV26.ledgerValue(palette.ink)
                    .copyWith(fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _ProgressBarV30(fraction: fraction, palette: palette),
        ],
      ),
    );
  }
}

/// A 48px tap chip with a written label — the kits' small actions
/// (add water, pick a metric, advance tracking). Text, not icons.
class _TapChipV30 extends StatelessWidget {
  const _TapChipV30({
    super.key,
    required this.labelAr,
    required this.palette,
    required this.onTap,
    this.filled = false,
  });

  final String labelAr;
  final SukoonV28Palette palette;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: labelAr,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: filled ? palette.buttonBackground : palette.surface,
            borderRadius: _petalV30(20),
            border: Border.all(
              color: filled ? palette.buttonBackground : palette.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SukoonSeedMarkV26(size: 7, color: palette.seed),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  labelAr,
                  style: SukoonTypeScaleV26.title(
                    filled ? palette.buttonForeground : palette.ink,
                  ).copyWith(fontSize: 15, height: 1.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tickable ledger row: seed mark inside a petal box when done,
/// empty box when not; label + specific note; value at the far
/// edge. Whole row is one ≥ 48px tap target.
class _TickRowV30 extends StatelessWidget {
  const _TickRowV30({
    super.key,
    required this.labelAr,
    required this.noteAr,
    required this.valueAr,
    required this.done,
    required this.palette,
    required this.onTap,
    this.showHairline = true,
  });

  final String labelAr;
  final String noteAr;
  final String valueAr;
  final bool done;
  final SukoonV28Palette palette;
  final VoidCallback? onTap;
  final bool showHairline;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: '$labelAr $valueAr ${done ? 'اتعملت' : 'لسه'}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.fromSTEB(2, 12, 2, 12),
          decoration: BoxDecoration(
            border: showHairline
                ? Border(bottom: BorderSide(color: palette.hairline))
                : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: done ? palette.accent : palette.surface,
                  borderRadius: _petalV30(10),
                  border: Border.all(
                    color: done ? palette.accent : palette.hairline,
                  ),
                ),
                child: done
                    ? Center(
                        child: SukoonSeedMarkV26(size: 9, color: palette.seed),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      labelAr,
                      style: SukoonTypeScaleV26.title(palette.ink)
                          .copyWith(fontSize: 16),
                    ),
                    Text(
                      noteAr,
                      style: SukoonTypeScaleV26.caption(palette.muted)
                          .copyWith(height: 1.8),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  valueAr,
                  textAlign: TextAlign.end,
                  style: SukoonTypeScaleV26.ledgerValue(
                    done ? palette.accent : palette.ink,
                  ).copyWith(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared kit scaffold: solid ground, island pill with the one live
/// fact, editorial header, then the kit's own ledger blocks.
class _KitScaffoldV30 extends StatelessWidget {
  const _KitScaffoldV30({
    required this.palette,
    required this.islandAr,
    required this.eyebrowAr,
    required this.titleAr,
    required this.ledeAr,
    required this.numeral,
    required this.children,
  });

  final SukoonV28Palette palette;
  final String islandAr;
  final String eyebrowAr;
  final String titleAr;
  final String ledeAr;
  final String numeral;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            SukoonIslandPillV28(textAr: islandAr, palette: palette),
            const SizedBox(height: 24),
            SukoonEditorialHeaderV28(
              eyebrow: eyebrowAr,
              title: titleAr,
              lede: ledeAr,
              numeral: numeral,
              palette: palette,
            ),
            const SizedBox(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// The health kit as an interactive ledger: today's steps as the
/// hero figure, sleep/water/dose progress computed from state,
/// weekly bars drawn from the seven days (metric switchable), water
/// add/remove chips, and dose rows that log/undo on tap.
///
/// Pass [controller] to own the state (persist it, sync it); omit
/// it and the kit runs on the sample week internally. [onEventAr]
/// receives one Arabic line per meaningful action, for a snackbar
/// or an island update in the host.
class SukoonHealthKitV30 extends StatefulWidget {
  const SukoonHealthKitV30({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonHealthControllerV30? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonHealthKitV30> createState() => _SukoonHealthKitV30State();
}

class _SukoonHealthKitV30State extends State<SukoonHealthKitV30> {
  late final SukoonHealthControllerV30 _controller;
  late final bool _ownsController;
  SukoonHealthMetricV30 _metric = SukoonHealthMetricV30.steps;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SukoonHealthControllerV30();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  String _barValueAr(SukoonHealthDayV30 day) => switch (_metric) {
    SukoonHealthMetricV30.steps =>
      '${sukoonFormatIntArV30(day.steps ~/ 1000)}٫'
          '${sukoonArabicDigitsV30((day.steps % 1000) ~/ 100)}أ',
    SukoonHealthMetricV30.sleep => day.sleepLabelAr,
    SukoonHealthMetricV30.water =>
      '${sukoonFormatIntArV30(day.waterMl ~/ 1000)}٫'
          '${sukoonArabicDigitsV30((day.waterMl % 1000) ~/ 100)}ل',
  };

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonHealthStateV30 s = _controller.state;
    final SukoonMedDoseV30? next = s.nextDose;
    final List<double> bars = s.weeklyBarFractions(_metric);
    return _KitScaffoldV30(
      palette: palette,
      islandAr: next == null
          ? 'جرعات النهارده كلها اتاخدت — باقي '
                '${sukoonFormatIntArV30(s.waterRemainingMl)} مل ماء'
          : 'الجرعة الجاية: ${next.nameAr} ${next.timeLabelAr}',
      eyebrowAr: 'سكون · الإصدار ٣٠ · الصحة',
      titleAr:
          '${sukoonFormatIntArV30(s.today.steps)} خطوة النهارده، '
          'وباقي ${sukoonFormatIntArV30(s.stepsRemaining)} على الهدف',
      ledeAr:
          'نوم ${s.today.sleepLabelAr} وماء '
          '${sukoonFormatIntArV30(s.today.waterMl)} مل وجرعات '
          '${sukoonFormatIntArV30(s.dosesTaken)} من '
          '${sukoonFormatIntArV30(s.doses.length)} — اضغط أي سطر '
          'تسجل، والأرقام بتتحسب من السجل.',
      numeral: '30',
      children: <Widget>[
        SukoonHeroTileV28(
          label:
              'خطوات ${s.today.weekdayAr} من هدف '
              '${sukoonFormatIntArV30(s.stepsGoal)}',
          value: sukoonFormatIntArV30(s.today.steps),
          caption:
              '${sukoonFormatBasisPointsArV30((s.stepsProgress * 10000).round())} '
              'من الهدف، ومتوسط الأسبوع '
              '${sukoonFormatIntArV30(s.weeklyAverageSteps)} خطوة',
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV30(
          titleAr: 'سجل النهارده',
          trailingAr:
              'اكتمال اليوم '
              '${sukoonFormatBasisPointsArV30((s.dayProgress * 10000).round())}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        _ProgressRowV30(
          labelAr: 'النوم',
          valueAr: s.today.sleepLabelAr,
          noteAr:
              'الهدف ${sukoonFormatIntArV30(s.sleepGoalMinutes ~/ 60)} س، '
              'ومتوسط الأسبوع '
              '${SukoonHealthDayV30(dateIso: '', weekdayAr: '', steps: 0, sleepMinutes: s.weeklyAverageSleepMinutes, waterMl: 0).sleepLabelAr}',
          fraction: s.sleepProgress,
          palette: palette,
        ),
        _ProgressRowV30(
          labelAr: 'الماء',
          valueAr:
              '${sukoonFormatIntArV30(s.today.waterMl)} / '
              '${sukoonFormatIntArV30(s.waterGoalMl)} مل',
          noteAr: s.waterRemainingMl == 0
              ? 'هدف الماء اكتمل النهارده'
              : 'باقي ${sukoonFormatIntArV30(s.waterRemainingMl)} مل، '
                    'يعني '
                    '${sukoonFormatIntArV30((s.waterRemainingMl / 250).ceil())} '
                    'كوبايات',
          fraction: s.waterProgress,
          palette: palette,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _TapChipV30(
              key: const ValueKey<String>('v30-health-add-water-250'),
              labelAr: 'زود كوباية ٢٥٠ مل',
              palette: palette,
              filled: true,
              onTap: () {
                _controller.addWater(250);
                widget.onEventAr?.call(
                  'اتزودت ٢٥٠ مل — بقى '
                  '${sukoonFormatIntArV30(_controller.state.today.waterMl)} مل',
                );
              },
            ),
            _TapChipV30(
              key: const ValueKey<String>('v30-health-add-water-500'),
              labelAr: 'زود ٥٠٠ مل',
              palette: palette,
              onTap: () {
                _controller.addWater(500);
                widget.onEventAr?.call(
                  'اتزودت ٥٠٠ مل — بقى '
                  '${sukoonFormatIntArV30(_controller.state.today.waterMl)} مل',
                );
              },
            ),
            _TapChipV30(
              key: const ValueKey<String>('v30-health-remove-water-250'),
              labelAr: 'نقص ٢٥٠ مل',
              palette: palette,
              onTap: s.today.waterMl == 0
                  ? null
                  : () => _controller.removeWater(250),
            ),
          ],
        ),
        const SizedBox(height: 28),
        _SectionRuleV30(
          titleAr: 'آخر ٧ أيام',
          trailingAr: switch (_metric) {
            SukoonHealthMetricV30.steps =>
              'سلسلة الهدف ${sukoonFormatIntArV30(s.stepsGoalStreak)} أيام',
            SukoonHealthMetricV30.sleep =>
              'المتوسط '
                  '${SukoonHealthDayV30(dateIso: '', weekdayAr: '', steps: 0, sleepMinutes: s.weeklyAverageSleepMinutes, waterMl: 0).sleepLabelAr}',
            SukoonHealthMetricV30.water =>
              'المجموع ${sukoonFormatIntArV30(s.weeklyTotalWaterMl)} مل',
          },
          palette: palette,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final SukoonHealthMetricV30 m in SukoonHealthMetricV30.values)
              _TapChipV30(
                key: ValueKey<String>('v30-health-metric-${m.name}'),
                labelAr: m.labelAr,
                palette: palette,
                filled: m == _metric,
                onTap: () => setState(() => _metric = m),
              ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 156,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (int i = 0; i < s.week.length; i++)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        _barValueAr(s.week[i]),
                        maxLines: 1,
                        style: SukoonTypeScaleV26.caption(
                          i == s.week.length - 1
                              ? palette.accent
                              : palette.muted,
                        ).copyWith(height: 1.8, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 20,
                        height: 8 + bars[i] * 84,
                        decoration: BoxDecoration(
                          color: i == s.week.length - 1
                              ? palette.accent
                              : palette.hairline,
                          borderRadius: _petalV30(10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.week[i].weekdayAr,
                        maxLines: 1,
                        style: SukoonTypeScaleV26.caption(palette.muted)
                            .copyWith(height: 1.8),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _SectionRuleV30(
          titleAr: 'جرعات النهارده',
          trailingAr:
              'اتاخدت ${sukoonFormatIntArV30(s.dosesTaken)} من '
              '${sukoonFormatIntArV30(s.doses.length)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.doses.length; i++)
          _TickRowV30(
            key: ValueKey<String>('v30-dose-${s.doses[i].id}'),
            labelAr: '${s.doses[i].nameAr} — ${s.doses[i].timeLabelAr}',
            noteAr: s.doses[i].taken
                ? '${s.doses[i].doseAr} · ${s.doses[i].takenAtLabelAr ?? 'اتاخدت'}'
                : s.doses[i].doseAr,
            valueAr: s.doses[i].taken ? 'اتاخدت' : 'لسه',
            done: s.doses[i].taken,
            palette: palette,
            showHairline: i < s.doses.length - 1,
            onTap: () {
              _controller.toggleDose(s.doses[i].id);
              widget.onEventAr?.call(
                _controller.state.doses[i].taken
                    ? 'اتسجلت جرعة ${s.doses[i].nameAr} ${s.doses[i].timeLabelAr}'
                    : 'اتلغى تسجيل جرعة ${s.doses[i].nameAr}',
              );
            },
          ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: next == null
              ? 'الجرعات خلصت — زود كوباية ماء ٢٥٠ مل'
              : 'تسجيل جرعة ${next.nameAr} ${next.timeLabelAr}',
          palette: palette,
          onTap: () {
            if (next == null) {
              _controller.addWater(250);
              widget.onEventAr?.call(
                'اتزودت ٢٥٠ مل — بقى '
                '${sukoonFormatIntArV30(_controller.state.today.waterMl)} مل',
              );
            } else {
              _controller.logDose(next.id);
              widget.onEventAr?.call(
                'اتسجلت جرعة ${next.nameAr} ${next.timeLabelAr}',
              );
            }
          },
        ),
      ],
    );
  }
}

/// The travel kit as an interactive ledger: countdown hero,
/// itinerary rows (flight/hotel/transfer/activity with booking
/// references, tap to mark done), budget lines with exact
/// basis-point shares and spent bars, per-traveller split, and a
/// packing checklist that ticks on tap.
///
/// [now] is injectable so screenshots and tests pin the countdown;
/// omit it and the kit reads the device clock once per build.
class SukoonTravelKitV30 extends StatefulWidget {
  const SukoonTravelKitV30({
    super.key,
    this.controller,
    this.dark = false,
    this.now,
    this.onEventAr,
  });

  final SukoonTravelControllerV30? controller;
  final bool dark;
  final DateTime? now;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonTravelKitV30> createState() => _SukoonTravelKitV30State();
}

class _SukoonTravelKitV30State extends State<SukoonTravelKitV30> {
  late final SukoonTravelControllerV30 _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SukoonTravelControllerV30();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonTravelStateV30 s = _controller.state;
    final SukoonCountdownV30 countdown = s.countdown(
      widget.now ?? DateTime.now(),
    );
    final List<int> shares = s.budgetShareBasisPoints;
    final SukoonChecklistItemV30? nextItem = s.nextChecklistItem;
    final List<SukoonMoneyV30> perTraveller = s.perTravellerShares;
    return _KitScaffoldV30(
      palette: palette,
      islandAr: countdown.past
          ? 'الرحلة بدأت — ${countdown.labelAr}'
          : '${countdown.labelAr} ل${s.destinationAr}',
      eyebrowAr: 'سكون · الإصدار ٣٠ · السفر',
      titleAr:
          '${s.destinationAr} بعد ${sukoonFormatIntArV30(countdown.days)} '
          'أيام، والميزانية ${s.plannedTotal.formatAr()}',
      ledeAr:
          'اتصرف ${s.spentTotal.formatAr()} وباقي '
          '${s.remainingTotal.formatAr()}، وقائمة التجهيز '
          '${sukoonFormatIntArV30(s.checklistDone)} من '
          '${sukoonFormatIntArV30(s.checklist.length)} — اضغط أي '
          'سطر تجهيز أو رحلة يتعلم عليه.',
      numeral: '30',
      children: <Widget>[
        SukoonHeroTileV28(
          label: countdown.past ? 'عدّى على الإقلاع' : 'باقي على الإقلاع',
          value:
              '${sukoonFormatIntArV30(countdown.days)} يوم '
              '${sukoonFormatIntArV30(countdown.hours)} س',
          caption:
              'و${sukoonFormatIntArV30(countdown.minutes)} دقيقة'
              '${s.returnLabelAr.isEmpty ? '' : ' · ${s.returnLabelAr}'}',
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV30(
          titleAr: 'خط السير',
          trailingAr:
              '${sukoonFormatIntArV30(s.legs.length)} محطات بـ'
              '${s.legsTotal.formatAr()}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.legs.length; i++)
          _TickRowV30(
            key: ValueKey<String>('v30-leg-${s.legs[i].id}'),
            labelAr: '${s.legs[i].kind.labelAr} · ${s.legs[i].titleAr}',
            noteAr:
                '${s.legs[i].whenLabelAr} — ${s.legs[i].detailAr}'
                '${s.legs[i].reference == null ? '' : ' · ${s.legs[i].reference}'}',
            valueAr: s.legs[i].cost.formatAr(),
            done: s.legs[i].done,
            palette: palette,
            showHairline: i < s.legs.length - 1,
            onTap: () {
              _controller.toggleLegDone(s.legs[i].id);
              widget.onEventAr?.call(
                _controller.state.legs[i].done
                    ? 'اتعلم على ${s.legs[i].titleAr} إنها خلصت'
                    : 'رجعت ${s.legs[i].titleAr} لسه جاية',
              );
            },
          ),
        const SizedBox(height: 28),
        _SectionRuleV30(
          titleAr: 'الميزانية',
          trailingAr:
              'اتصرف ${s.spentTotal.formatAr()} من '
              '${s.plannedTotal.formatAr()}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.budget.length; i++)
          _ProgressRowV30(
            labelAr:
                '${s.budget[i].labelAr} · '
                '${sukoonFormatBasisPointsArV30(shares[i])} من المخطط',
            valueAr: s.budget[i].planned.formatAr(),
            noteAr: s.budget[i].overBudget
                ? 'اتصرف ${s.budget[i].spent.formatAr()} — زيادة '
                      '${(s.budget[i].spent - s.budget[i].planned).formatAr()} '
                      'عن المخطط'
                : 'اتصرف ${s.budget[i].spent.formatAr()} وباقي '
                      '${s.budget[i].remaining.formatAr()}',
            fraction: s.budget[i].spentFraction,
            palette: palette,
          ),
        SukoonLedgerRowV28(
          index: '00',
          label: 'نصيب كل مسافر من ${sukoonFormatIntArV30(s.travellers)}',
          value: perTraveller.first.formatAr(),
          note:
              perTraveller.every((SukoonMoneyV30 m) => m == perTraveller.first)
              ? 'تقسيم متساوٍ، والمجموع ${s.plannedTotal.formatAr()} بالظبط'
              : 'الأول ${perTraveller.first.formatAr()} والباقي '
                    '${perTraveller.last.formatAr()} — الفرق قرش '
                    'واحد عشان المجموع يطلع ${s.plannedTotal.formatAr()}',
          palette: palette,
          showHairline: false,
        ),
        const SizedBox(height: 28),
        _SectionRuleV30(
          titleAr: 'قائمة التجهيز',
          trailingAr:
              'خلص ${sukoonFormatIntArV30(s.checklistDone)} من '
              '${sukoonFormatIntArV30(s.checklist.length)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        _ProgressBarV30(fraction: s.checklistProgress, palette: palette),
        const SizedBox(height: 8),
        for (int i = 0; i < s.checklist.length; i++)
          _TickRowV30(
            key: ValueKey<String>('v30-check-${s.checklist[i].id}'),
            labelAr: s.checklist[i].labelAr,
            noteAr: s.checklist[i].noteAr,
            valueAr: s.checklist[i].done ? 'جاهز' : 'لسه',
            done: s.checklist[i].done,
            palette: palette,
            showHairline: i < s.checklist.length - 1,
            onTap: () {
              _controller.toggleChecklistItem(s.checklist[i].id);
              widget.onEventAr?.call(
                _controller.state.checklist[i].done
                    ? '${s.checklist[i].labelAr} بقت جاهزة — '
                          '${sukoonFormatIntArV30(_controller.state.checklistDone)} '
                          'من ${sukoonFormatIntArV30(s.checklist.length)}'
                    : '${s.checklist[i].labelAr} رجعت لسه',
              );
            },
          ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: nextItem == null
              ? 'التجهيز خلص كله — الرحلة جاهزة'
              : 'تعليم على: ${nextItem.labelAr}',
          palette: palette,
          onTap: nextItem == null
              ? null
              : () {
                  _controller.setChecklistItem(nextItem.id, done: true);
                  widget.onEventAr?.call(
                    '${nextItem.labelAr} بقت جاهزة — '
                    '${sukoonFormatIntArV30(_controller.state.checklistDone)} '
                    'من ${sukoonFormatIntArV30(s.checklist.length)}',
                  );
                },
        ),
      ],
    );
  }
}

/// One menu row with a quantity stepper. The stepper buttons are
/// written «−» / «+» at 48px — no icon font, no emoji.
class _MenuRowV30 extends StatelessWidget {
  const _MenuRowV30({
    super.key,
    required this.item,
    required this.quantity,
    required this.palette,
    required this.onAdd,
    required this.onRemove,
    required this.showHairline,
  });

  final SukoonMenuItemV30 item;
  final int quantity;
  final SukoonV28Palette palette;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final bool showHairline;

  Widget _stepButton(
    String glyph,
    String labelAr,
    VoidCallback? onTap, {
    required Key buttonKey,
  }) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: labelAr,
      child: GestureDetector(
        key: buttonKey,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: _petalV30(16),
            border: Border.all(color: palette.hairline),
          ),
          child: Center(
            child: Text(
              glyph,
              style: SukoonTypeScaleV26.title(palette.ink)
                  .copyWith(fontSize: 20, height: 1),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(2, 12, 2, 12),
      decoration: BoxDecoration(
        border: showHairline
            ? Border(bottom: BorderSide(color: palette.hairline))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.nameAr,
                  style: SukoonTypeScaleV26.title(palette.ink)
                      .copyWith(fontSize: 16),
                ),
                Text(
                  item.available
                      ? '${item.noteAr} · '
                            '${sukoonFormatIntArV30(item.minutes)} دقيقة · '
                            '${sukoonFormatIntArV30(item.kcal)} سعرة'
                      : item.noteAr,
                  style: SukoonTypeScaleV26.caption(palette.muted)
                      .copyWith(height: 1.8),
                ),
                const SizedBox(height: 4),
                Text(
                  item.available
                      ? item.price.formatAr()
                      : '${item.price.formatAr()} · '
                            '${item.unavailableNoteAr ?? 'غير متاح'}',
                  style: SukoonTypeScaleV26.ledgerValue(
                    item.available ? palette.ink : palette.muted,
                  ).copyWith(fontSize: 16),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (item.available)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _stepButton(
                  '−',
                  'نقص ${item.nameAr}',
                  quantity == 0 ? null : onRemove,
                  buttonKey: ValueKey<String>('v30-food-remove-${item.id}'),
                ),
                SizedBox(
                  width: 36,
                  child: Text(
                    sukoonFormatIntArV30(quantity),
                    textAlign: TextAlign.center,
                    style: SukoonTypeScaleV26.ledgerValue(palette.ink)
                        .copyWith(fontSize: 18),
                  ),
                ),
                _stepButton(
                  '+',
                  'زود ${item.nameAr}',
                  onAdd,
                  buttonKey: ValueKey<String>('v30-food-add-${item.id}'),
                ),
              ],
            )
          else
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 12),
              child: SukoonSeedMarkV26(size: 9, color: palette.hairline),
            ),
        ],
      ),
    );
  }
}

/// The food kit as an interactive ledger: menu rows with quantity
/// steppers, the cart account (subtotal, delivery, tax, total —
/// all computed exactly in minor units), order tracking steps for
/// the last order, and reorder.
///
/// Placing an order freezes the money into a [SukoonOrderV30] and
/// clears the cart; the tracking section then advances step by
/// step, and «إعادة الطلب» rebuilds the cart from that order.
class SukoonFoodKitV30 extends StatefulWidget {
  const SukoonFoodKitV30({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonFoodControllerV30? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonFoodKitV30> createState() => _SukoonFoodKitV30State();
}

class _SukoonFoodKitV30State extends State<SukoonFoodKitV30> {
  late final SukoonFoodControllerV30 _controller;
  late final bool _ownsController;
  int _nextOrderNumber = 1248;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SukoonFoodControllerV30();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonFoodStateV30 s = _controller.state;
    final SukoonOrderV30? order = s.lastOrder;
    return _KitScaffoldV30(
      palette: palette,
      islandAr: s.cartIsEmpty
          ? order == null
                ? 'السلة فاضية — التوصيل مجاني فوق '
                      '${s.freeDeliveryThreshold.formatAr()}'
                : '${order.id}: ${order.step.labelAr}'
          : 'السلة ${s.total.formatAr()} شامل التوصيل والضريبة',
      eyebrowAr: 'سكون · الإصدار ٣٠ · الطعام',
      titleAr: s.cartIsEmpty
          ? '${s.restaurantAr} — اختار من القائمة تحت'
          : '${sukoonFormatIntArV30(s.itemCount)} أصناف بـ'
                '${s.total.formatAr()}، تجهيز '
                '${sukoonFormatIntArV30(s.prepMinutes)} دقيقة',
      ledeAr:
          'التوصيل ${s.deliveryFee.formatAr()} ومجاني فوق '
          '${s.freeDeliveryThreshold.formatAr()}، والضريبة '
          '${sukoonFormatBasisPointsArV30(s.taxBasisPoints)} على '
          'الأكل بس — كل قرش محسوب تحت.',
      numeral: '30',
      children: <Widget>[
        SukoonHeroTileV28(
          label: 'إجمالي السلة شامل التوصيل والضريبة',
          value: s.total.formatAr(),
          caption: s.cartIsEmpty
              ? 'لسه مفيش أصناف في السلة'
              : 'أكل ${s.subtotal.formatAr()} وتوصيل '
                    '${s.deliveryCharged.formatAr()} وضريبة '
                    '${s.tax.formatAr()} · '
                    '${sukoonFormatIntArV30(s.cartKcal)} سعرة',
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV30(
          titleAr: 'القائمة',
          trailingAr:
              '${sukoonFormatIntArV30(s.menu.length)} أصناف · '
              '${s.restaurantAr}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.menu.length; i++)
          _MenuRowV30(
            key: ValueKey<String>('v30-menu-${s.menu[i].id}'),
            item: s.menu[i],
            quantity: s.quantityOf(s.menu[i].id),
            palette: palette,
            showHairline: i < s.menu.length - 1,
            onAdd: () {
              _controller.addItem(s.menu[i].id);
              widget.onEventAr?.call(
                '${s.menu[i].nameAr} بقت '
                '${sukoonFormatIntArV30(_controller.state.quantityOf(s.menu[i].id))} '
                'في السلة — الإجمالي '
                '${_controller.state.total.formatAr()}',
              );
            },
            onRemove: () {
              _controller.removeOne(s.menu[i].id);
              widget.onEventAr?.call(
                '${s.menu[i].nameAr} بقت '
                '${sukoonFormatIntArV30(_controller.state.quantityOf(s.menu[i].id))} '
                'في السلة — الإجمالي '
                '${_controller.state.total.formatAr()}',
              );
            },
          ),
        const SizedBox(height: 28),
        _SectionRuleV30(
          titleAr: 'حساب السلة',
          trailingAr: s.deliveryIsFree
              ? 'التوصيل مجاني'
              : s.cartIsEmpty
              ? 'السلة فاضية'
              : 'باقي ${s.amountToFreeDelivery.formatAr()} '
                    'على التوصيل المجاني',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.cartIsEmpty)
          SukoonLedgerRowV28(
            index: '٠٠',
            label: 'مفيش أصناف لسه',
            value: SukoonMoneyV30.zero.formatAr(),
            note: 'زود من القائمة فوق والحساب هيظهر سطر سطر',
            palette: palette,
          )
        else
          for (int i = 0; i < s.cart.length; i++)
            SukoonLedgerRowV28(
              index: sukoonArabicDigitsV30('${i + 1}'.padLeft(2, '0')),
              label:
                  '${s.itemById(s.cart[i].itemId)!.nameAr} × '
                  '${sukoonFormatIntArV30(s.cart[i].quantity)}',
              value: s.lineTotal(s.cart[i]).formatAr(),
              note: 'الواحد ${s.itemById(s.cart[i].itemId)!.price.formatAr()}',
              palette: palette,
            ),
        SukoonLedgerRowV28(
          index: '—',
          label: 'المجموع قبل التوصيل والضريبة',
          value: s.subtotal.formatAr(),
          note: '${sukoonFormatIntArV30(s.itemCount)} أصناف',
          palette: palette,
        ),
        SukoonLedgerRowV28(
          index: '—',
          label: 'التوصيل',
          value: s.deliveryCharged.formatAr(),
          note: s.deliveryIsFree
              ? 'مجاني عشان عديت ${s.freeDeliveryThreshold.formatAr()}'
              : 'مجاني فوق ${s.freeDeliveryThreshold.formatAr()}',
          palette: palette,
        ),
        SukoonLedgerRowV28(
          index: '—',
          label:
              'ضريبة ${sukoonFormatBasisPointsArV30(s.taxBasisPoints)} '
              'على الأكل بس',
          value: s.tax.formatAr(),
          note: 'التوصيل مش داخل في الضريبة',
          palette: palette,
        ),
        SukoonLedgerRowV28(
          index: '—',
          label: 'الإجمالي المستحق',
          value: s.total.formatAr(),
          note: 'محسوب بالقرش، من غير تقريب مخفي',
          palette: palette,
          showHairline: false,
        ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: s.cartIsEmpty
              ? 'السلة فاضية — زود صنف الأول'
              : 'اطلب دلوقتي بـ${s.total.formatAr()}',
          palette: palette,
          onTap: s.cartIsEmpty
              ? null
              : () {
                  final SukoonOrderV30? placed = _controller.placeOrder(
                    id: 'طلب ${sukoonArabicDigitsV30(_nextOrderNumber)}',
                    courierAr: 'أحمد — موتوسيكل أبيض، آخر الرقم ٤٢١',
                  );
                  _nextOrderNumber += 1;
                  if (placed != null) {
                    widget.onEventAr?.call(
                      '${placed.id} اتأكد بـ${placed.total.formatAr()} — '
                      'الوصول المتوقع '
                      '${sukoonFormatIntArV30(placed.etaMinutes)} دقيقة',
                    );
                  }
                },
        ),
        if (order != null) ...<Widget>[
          const SizedBox(height: 28),
          _SectionRuleV30(
            titleAr: 'تتبع ${order.id}',
            trailingAr: order.isDelivered
                ? 'اتسلّم ${order.placedAtLabelAr}'
                : 'الوصول بعد ${sukoonFormatIntArV30(order.etaMinutes)} دقيقة',
            palette: palette,
          ),
          const SizedBox(height: 8),
          _ProgressBarV30(fraction: order.trackingProgress, palette: palette),
          const SizedBox(height: 8),
          for (int i = 0; i < SukoonOrderStepV30.values.length; i++)
            _TickRowV30(
              key: ValueKey<String>(
                'v30-order-step-${SukoonOrderStepV30.values[i].name}',
              ),
              labelAr: SukoonOrderStepV30.values[i].labelAr,
              noteAr: i == order.step.index
                  ? (order.courierAr ?? order.placedAtLabelAr)
                  : i < order.step.index
                  ? 'خلصت'
                  : 'لسه جاية',
              valueAr: i <= order.step.index ? 'تم' : '—',
              done: i <= order.step.index,
              palette: palette,
              showHairline: i < SukoonOrderStepV30.values.length - 1,
              onTap: null,
            ),
          SukoonLedgerRowV28(
            index: '00',
            label: '${order.id} — ${order.placedAtLabelAr}',
            value: order.total.formatAr(),
            note:
                '${sukoonFormatIntArV30(order.itemCount)} أصناف، أكل '
                '${order.subtotal.formatAr()} وتوصيل '
                '${order.deliveryFee.formatAr()} وضريبة '
                '${order.tax.formatAr()}',
            palette: palette,
            showHairline: false,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              if (!order.isDelivered)
                _TapChipV30(
                  key: const ValueKey<String>('v30-food-advance-order'),
                  labelAr:
                      'الخطوة الجاية: '
                      '${SukoonOrderStepV30.values[order.step.index + 1].labelAr}',
                  palette: palette,
                  filled: true,
                  onTap: () {
                    _controller.advanceOrderStep();
                    final SukoonOrderV30 next = _controller.state.lastOrder!;
                    widget.onEventAr?.call(
                      '${next.id}: ${next.step.labelAr}'
                      '${next.isDelivered ? '' : ' — الوصول بعد ${sukoonFormatIntArV30(next.etaMinutes)} دقيقة'}',
                    );
                  },
                ),
              _TapChipV30(
                key: const ValueKey<String>('v30-food-reorder'),
                labelAr: 'إعادة ${order.id} في السلة',
                palette: palette,
                onTap: () {
                  final int restored = _controller.reorder();
                  widget.onEventAr?.call(
                    'رجع ${sukoonFormatIntArV30(restored)} أصناف من '
                    '${order.id} للسلة — الإجمالي '
                    '${_controller.state.total.formatAr()}',
                  );
                },
              ),
            ],
          ),
        ],
      ],
    );
  }
}
