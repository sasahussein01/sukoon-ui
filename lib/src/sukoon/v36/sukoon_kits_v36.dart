// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v36 — mental health / habits / journal kits as
/// working ledgers: the sixteenth, seventeenth and eighteenth
/// kits.
///
/// v30–v35 built fifteen kits and their templates. v36 adds
/// the three daily-life domains a calm app is opened for every
/// morning, at the same depth: a pure-Dart immutable state
/// class with JSON, a [ChangeNotifier] controller that owns
/// the mutations (refusals are named values, never silent
/// no-ops), and one ledger widget whose taps drive the
/// controller, light and dark.
///
///  * Mental health ([SukoonMentalHealthStateV36]): mood
///    check-ins scored ١–١٠ with exact permille averages,
///    band shares in largest-remainder basis points summing
///    to exactly 10000, check-in coverage and streak over a
///    declared window, and breathing sessions whose planned
///    and completed seconds are whole-cycle integer math.
///    The crisis card is honest: [sukoonCrisisDisclaimerArV36]
///    says plainly this is not medical care, not a diagnosis
///    and not a treatment, and support contacts are records
///    the host app supplies — the sample invents no hotline
///    number and claims no professional is watching.
///  * Habits ([SukoonHabitsStateV36]): each habit declares a
///    weekly target and a reminder minute of day; completion
///    is exact permille of completed days over the days the
///    target expects in the window, current and longest
///    streaks are counted from the recorded days, and the
///    next reminder is derived from a declared "now" minute
///    — scheduling the actual notification is the host's job.
///  * Journal ([SukoonJournalStateV36]): entries whose word
///    counts are derived from the body text itself (never
///    typed beside it), tag counts with basis-point shares
///    summing to exactly 10000, a writing streak from the
///    recorded days, and pinned entries counted separately.
///
/// Identity unchanged: calm solid surfaces; glass functional
/// only (the black island pill here; dock/sheets/media in the
/// full library); one sage accent with the gold seed as a
/// micro-accent shape; petal corner, Arabic editorial ledger;
/// no glow, blobs, gradient headlines, emoji icons, cards in
/// cards, or identical trios; Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, spacing on
/// the 4px grid. Each state exposes `auditInput` so
/// `SukoonSlopAudit.check` can re-verify the composition.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v35/sukoon_kits_v35.dart';

/// Version stamp for v36 kits.
const String sukoonKitsV36Version = '36.0.0';

/// Arabic-Indic digits (٠١٢٣) for any value's string form.
String sukoonArabicDigitsV36(Object input) => sukoonArabicDigitsV35(input);

/// Grouped integer with Arabic thousands separator: «١٬٢٣٤٬٥٦٧».
String sukoonFormatIntArV36(int value) => sukoonFormatIntArV35(value);

/// Basis points as a percentage: 1400 → «١٤٪», 6250 → «٦٢٫٥٪».
String sukoonFormatBasisPointsArV36(int basisPoints) =>
    sukoonFormatBasisPointsArV35(basisPoints);

/// Permille as a percentage: 666 → «٦٦٫٦٪», 600 → «٦٠٪».
String sukoonFormatPermilleArV36(int permille) =>
    sukoonFormatPermilleArV35(permille);

/// Exact permille of [part] over [whole]: floor, 0 when [whole]
/// is not positive. 2 of 3 is 666‰, never a flattering 667.
int sukoonPermilleV36(int part, int whole) => sukoonPermilleV35(part, whole);

/// Largest-remainder basis-point shares summing to exactly
/// 10000 whenever the total weight is positive.
List<int> sukoonBasisPointSharesV36(List<int> weights) =>
    sukoonBasisPointSharesV35(weights);

/// Minutes as «١ س ٢٥ د»; whole hours stay whole («٢ س»).
String sukoonFormatMinutesArV36(int minutes) =>
    sukoonFormatMinutesArV35(minutes);

/// Ceiling division for non-negative [a] and positive [b].
int sukoonCeilDivV36(int a, int b) => sukoonCeilDivV35(a, b);

/// Whole seconds as «٦ د ٣٨ ث»; whole minutes stay whole.
String sukoonFormatSecondsArV36(int seconds) {
  final int s = math.max(0, seconds);
  final int m = s ~/ 60;
  final int r = s % 60;
  if (m == 0) return '${sukoonFormatIntArV36(r)} ث';
  if (r == 0) return '${sukoonFormatIntArV36(m)} د';
  return '${sukoonFormatIntArV36(m)} د ${sukoonFormatIntArV36(r)} ث';
}

/// A minute of day as «٠٧:٣٠» in Arabic-Indic digits.
String sukoonFormatMinuteOfDayArV36(int minuteOfDay) {
  final int m = minuteOfDay.clamp(0, 1439);
  String two(int v) => sukoonArabicDigitsV36(v.toString().padLeft(2, '0'));
  return '${two(m ~/ 60)}:${two(m % 60)}';
}

/// Tenths as one exact decimal: 72 → «٧٫٢», 80 → «٨٫٠».
String sukoonFormatTenthsArV36(int tenths) =>
    '${sukoonFormatIntArV36(tenths ~/ 10)}٫'
    '${sukoonArabicDigitsV36(tenths % 10)}';

/// Current streak from a set of `daysAgo` values: consecutive
/// days ending today (0) or, if today is not recorded yet,
/// ending yesterday (1). A gap stops the count — streaks are
/// counted, never rounded up.
int sukoonCurrentStreakV36(Set<int> daysAgo) {
  int start = daysAgo.contains(0) ? 0 : 1;
  if (!daysAgo.contains(start)) return 0;
  int streak = 0;
  while (daysAgo.contains(start)) {
    streak++;
    start++;
  }
  return streak;
}

/// Longest run of consecutive days in a set of `daysAgo`.
int sukoonLongestStreakV36(Set<int> daysAgo) {
  int best = 0;
  for (final int d in daysAgo) {
    if (daysAgo.contains(d - 1)) continue;
    int run = 0;
    int cur = d;
    while (daysAgo.contains(cur)) {
      run++;
      cur++;
    }
    if (run > best) best = run;
  }
  return best;
}

/// The three v36 kits — kits sixteen to eighteen.
enum SukoonKitKindV36 { mentalHealth, habits, journal }

extension SukoonKitKindV36X on SukoonKitKindV36 {
  String get labelAr => switch (this) {
    SukoonKitKindV36.mentalHealth => 'الصحة النفسية',
    SukoonKitKindV36.habits => 'العادات',
    SukoonKitKindV36.journal => 'اليوميات',
  };

  String get noteAr => switch (this) {
    SukoonKitKindV36.mentalHealth =>
      'تسجيلات مزاج بالألف المضبوط وجلسات تنفس وبطاقة دعم صريحة',
    SukoonKitKindV36.habits =>
      'أهداف أسبوعية وسلاسل أيام وإتمام بالألف وتذكيرات محسوبة',
    SukoonKitKindV36.journal =>
      'مدخلات بعدّ كلمات مشتق ووسوم بحصص مضبوطة وسلسلة كتابة',
  };

  /// Stable kit id used by the v36 kit map registry.
  String get kitId => switch (this) {
    SukoonKitKindV36.mentalHealth => 'mental-health',
    SukoonKitKindV36.habits => 'habits',
    SukoonKitKindV36.journal => 'journal',
  };
}

/// Shared audit description for the three kit ledgers, same
/// geometry as v28–v35: varied 4px-grid spacing, one hero tile
/// (no equal siblings), two radii, the full type scale, nothing
/// centred, zero decorative glass — the island pill is the one
/// functional-glass surface — one accent, flat nesting, body
/// line-height 1.8, tap targets ≥ 48.
SukoonSlopAuditInput sukoonKitAuditInputV36(List<String> copyLines) =>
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

bool _listEq<T>(List<T> a, List<T> b) =>
    a.length == b.length &&
    <bool>[for (int i = 0; i < a.length; i++) a[i] == b[i]]
        .every((bool e) => e);

List<Object?> _jsonList<T>(List<T> items, Map<String, Object?> Function(T) f) =>
    <Object?>[for (final T i in items) f(i)];

List<T> _fromJsonList<T>(Object? raw, T Function(Map<String, Object?>) f) =>
    <T>[
      for (final Object? e in (raw as List<Object?>?) ?? const <Object?>[])
        f((e! as Map<Object?, Object?>).cast<String, Object?>()),
    ];

List<int> _intList(Object? raw) => <int>[
  for (final Object? e in (raw as List<Object?>?) ?? const <Object?>[])
    (e! as num).toInt(),
];

List<String> _stringList(Object? raw) => <String>[
  for (final Object? e in (raw as List<Object?>?) ?? const <Object?>[])
    e! as String,
];

// ---------------------------------------------------------------------------
// Mental health — mood check-ins, breathing sessions, honest crisis card
// ---------------------------------------------------------------------------

/// The crisis disclaimer, written once and shown wherever the
/// support card appears. It is deliberately plain: this kit
/// records how a person says they feel; it does not diagnose,
/// treat, or watch over anyone, and no professional is
/// notified by anything in this file.
const String sukoonCrisisDisclaimerArV36 =
    'تنبيه صريح: الكيت دي دفتر تسجيل شخصي، مش رعاية طبية '
    'ومش تشخيص ومش علاج، ومفيش متخصص بيراقب اللي بتسجله '
    'ولا بيوصله تنبيه. لو حاسس إنك في خطر على نفسك أو '
    'مش قادر تكمل اليوم، كلّم الطوارئ المحلية أو شخص تثق '
    'فيه أو متخصص صحة نفسية فورًا — ما تستناش التطبيق.';

/// Where a mood score sits: low (١–٣), mid (٤–٦), good (٧–٨),
/// high (٩–١٠). Bands describe the recorded number only; they
/// are not a clinical judgement and are never labelled as one.
enum SukoonMoodBandV36 { low, mid, good, high }

extension SukoonMoodBandV36X on SukoonMoodBandV36 {
  String get labelAr => switch (this) {
    SukoonMoodBandV36.low => 'منخفض (١–٣)',
    SukoonMoodBandV36.mid => 'متوسط (٤–٦)',
    SukoonMoodBandV36.good => 'كويس (٧–٨)',
    SukoonMoodBandV36.high => 'عالي (٩–١٠)',
  };

  static SukoonMoodBandV36 ofScore(int moodScore) {
    if (moodScore <= 3) return SukoonMoodBandV36.low;
    if (moodScore <= 6) return SukoonMoodBandV36.mid;
    if (moodScore <= 8) return SukoonMoodBandV36.good;
    return SukoonMoodBandV36.high;
  }
}

/// One mood check-in as the person recorded it. [moodScore]
/// and [energyScore] are whole numbers ١–١٠; [sleepTenths] is
/// last night's sleep in exact tenths of an hour (75 = ٧٫٥
/// ساعة) so no float ever describes a night.
@immutable
class SukoonMoodCheckInV36 {
  const SukoonMoodCheckInV36({
    required this.id,
    required this.daysAgo,
    required this.moodScore,
    required this.energyScore,
    required this.sleepTenths,
    required this.noteAr,
  });

  final String id;

  /// Whole days before today; ٠ is today.
  final int daysAgo;
  final int moodScore;
  final int energyScore;

  /// Sleep in tenths of an hour: 75 → ٧٫٥ ساعة.
  final int sleepTenths;
  final String noteAr;

  SukoonMoodBandV36 get band => SukoonMoodBandV36X.ofScore(moodScore);

  String get dayLabelAr => switch (daysAgo) {
    0 => 'النهارده',
    1 => 'امبارح',
    _ => 'من ${sukoonFormatIntArV36(daysAgo)} أيام',
  };

  String get sleepLabelAr => 'نوم ${sukoonFormatTenthsArV36(sleepTenths)} ساعة';

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'daysAgo': daysAgo,
    'moodScore': moodScore,
    'energyScore': energyScore,
    'sleepTenths': sleepTenths,
    'noteAr': noteAr,
  };

  factory SukoonMoodCheckInV36.fromJson(Map<String, Object?> json) =>
      SukoonMoodCheckInV36(
        id: json['id']! as String,
        daysAgo: (json['daysAgo']! as num).toInt(),
        moodScore: (json['moodScore']! as num).toInt(),
        energyScore: (json['energyScore']! as num).toInt(),
        sleepTenths: (json['sleepTenths']! as num).toInt(),
        noteAr: json['noteAr']! as String,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonMoodCheckInV36 &&
      other.id == id &&
      other.daysAgo == daysAgo &&
      other.moodScore == moodScore &&
      other.energyScore == energyScore &&
      other.sleepTenths == sleepTenths &&
      other.noteAr == noteAr;

  @override
  int get hashCode =>
      Object.hash(id, daysAgo, moodScore, energyScore, sleepTenths, noteAr);
}

/// One breathing session: a declared pattern in whole seconds
/// per phase and whole cycles planned vs completed. Durations
/// are derived — cycles × phase seconds — never typed beside
/// the counts they came from. A partial session stays partial.
@immutable
class SukoonBreathingSessionV36 {
  const SukoonBreathingSessionV36({
    required this.id,
    required this.labelAr,
    required this.inhaleSeconds,
    required this.holdSeconds,
    required this.exhaleSeconds,
    required this.holdAfterSeconds,
    required this.plannedCycles,
    required this.completedCycles,
    required this.daysAgo,
  });

  final String id;
  final String labelAr;
  final int inhaleSeconds;
  final int holdSeconds;
  final int exhaleSeconds;
  final int holdAfterSeconds;
  final int plannedCycles;
  final int completedCycles;
  final int daysAgo;

  int get cycleSeconds =>
      inhaleSeconds + holdSeconds + exhaleSeconds + holdAfterSeconds;

  int get plannedSeconds => plannedCycles * cycleSeconds;
  int get completedSeconds => completedCycles * cycleSeconds;

  /// Completion in exact permille of planned cycles.
  int get completionPermille =>
      sukoonPermilleV36(completedCycles, plannedCycles);

  bool get isComplete => completedCycles >= plannedCycles;

  String get patternLabelAr =>
      'شهيق ${sukoonFormatIntArV36(inhaleSeconds)} · '
      'حبس ${sukoonFormatIntArV36(holdSeconds)} · '
      'زفير ${sukoonFormatIntArV36(exhaleSeconds)} · '
      'حبس ${sukoonFormatIntArV36(holdAfterSeconds)} ثانية';

  SukoonBreathingSessionV36 copyWith({int? completedCycles}) =>
      SukoonBreathingSessionV36(
        id: id,
        labelAr: labelAr,
        inhaleSeconds: inhaleSeconds,
        holdSeconds: holdSeconds,
        exhaleSeconds: exhaleSeconds,
        holdAfterSeconds: holdAfterSeconds,
        plannedCycles: plannedCycles,
        completedCycles: completedCycles ?? this.completedCycles,
        daysAgo: daysAgo,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'inhaleSeconds': inhaleSeconds,
    'holdSeconds': holdSeconds,
    'exhaleSeconds': exhaleSeconds,
    'holdAfterSeconds': holdAfterSeconds,
    'plannedCycles': plannedCycles,
    'completedCycles': completedCycles,
    'daysAgo': daysAgo,
  };

  factory SukoonBreathingSessionV36.fromJson(Map<String, Object?> json) =>
      SukoonBreathingSessionV36(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        inhaleSeconds: (json['inhaleSeconds']! as num).toInt(),
        holdSeconds: (json['holdSeconds']! as num).toInt(),
        exhaleSeconds: (json['exhaleSeconds']! as num).toInt(),
        holdAfterSeconds: (json['holdAfterSeconds']! as num).toInt(),
        plannedCycles: (json['plannedCycles']! as num).toInt(),
        completedCycles: (json['completedCycles']! as num).toInt(),
        daysAgo: (json['daysAgo']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonBreathingSessionV36 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.inhaleSeconds == inhaleSeconds &&
      other.holdSeconds == holdSeconds &&
      other.exhaleSeconds == exhaleSeconds &&
      other.holdAfterSeconds == holdAfterSeconds &&
      other.plannedCycles == plannedCycles &&
      other.completedCycles == completedCycles &&
      other.daysAgo == daysAgo;

  @override
  int get hashCode => Object.hash(
    id,
    labelAr,
    inhaleSeconds,
    holdSeconds,
    exhaleSeconds,
    holdAfterSeconds,
    plannedCycles,
    completedCycles,
    daysAgo,
  );
}

/// One support contact as the host app declares it. The kit
/// ships no numbers of its own: a real deployment fills these
/// from verified local resources, and the sample says so
/// instead of inventing a hotline.
@immutable
class SukoonSupportContactV36 {
  const SukoonSupportContactV36({
    required this.id,
    required this.labelAr,
    required this.contactAr,
    required this.noteAr,
  });

  final String id;
  final String labelAr;

  /// How to reach them, exactly as the host declared it.
  final String contactAr;
  final String noteAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'contactAr': contactAr,
    'noteAr': noteAr,
  };

  factory SukoonSupportContactV36.fromJson(Map<String, Object?> json) =>
      SukoonSupportContactV36(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        contactAr: json['contactAr']! as String,
        noteAr: json['noteAr']! as String,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonSupportContactV36 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.contactAr == contactAr &&
      other.noteAr == noteAr;

  @override
  int get hashCode => Object.hash(id, labelAr, contactAr, noteAr);
}

/// Named outcomes of mental-health mutations.
enum SukoonMentalHealthResultV36 {
  recorded,
  removed,
  cycleRecorded,
  sessionCompleted,
  refusedDuplicateId,
  refusedDuplicateDay,
  refusedInvalidScore,
  refusedUnknownSession,
  refusedSessionComplete,
  refusedUnknownCheckIn,
}

extension SukoonMentalHealthResultV36X on SukoonMentalHealthResultV36 {
  String get labelAr => switch (this) {
    SukoonMentalHealthResultV36.recorded => 'اتسجل التسجيل في الدفتر',
    SukoonMentalHealthResultV36.removed => 'اتشال التسجيل من الدفتر',
    SukoonMentalHealthResultV36.cycleRecorded => 'اتسجلت دورة تنفس كاملة',
    SukoonMentalHealthResultV36.sessionCompleted =>
      'الجلسة كملت دوراتها المخططة كلها',
    SukoonMentalHealthResultV36.refusedDuplicateId =>
      'مرفوض: فيه سجل بنفس المعرف أصلًا',
    SukoonMentalHealthResultV36.refusedDuplicateDay =>
      'مرفوض: اليوم ده متسجل أصلًا، عدّله بدل ما تكرره',
    SukoonMentalHealthResultV36.refusedInvalidScore =>
      'مرفوض: الدرجات من ١ لـ١٠ والنوم بأعشار ساعة موجبة',
    SukoonMentalHealthResultV36.refusedUnknownSession =>
      'مرفوض: جلسة التنفس دي مش في الدفتر',
    SukoonMentalHealthResultV36.refusedSessionComplete =>
      'مرفوض: الجلسة كاملة أصلًا، مفيش دورة زيادة تتسجل',
    SukoonMentalHealthResultV36.refusedUnknownCheckIn =>
      'مرفوض: التسجيل ده مش في الدفتر',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// The mental-health ledger: check-ins over a declared window,
/// breathing sessions, and host-declared support contacts.
/// Averages are exact permille of the ١٠-point scale, band
/// shares are basis points summing to exactly 10000, and the
/// disclaimer travels with the state so no screen can show
/// the support card without it.
@immutable
class SukoonMentalHealthStateV36 {
  SukoonMentalHealthStateV36({
    required List<SukoonMoodCheckInV36> checkIns,
    List<SukoonBreathingSessionV36> breathingSessions =
        const <SukoonBreathingSessionV36>[],
    List<SukoonSupportContactV36> supportContacts =
        const <SukoonSupportContactV36>[],
    this.windowDays = 14,
    this.disclaimerAcknowledged = false,
  }) : checkIns = List<SukoonMoodCheckInV36>.unmodifiable(checkIns),
       breathingSessions = List<SukoonBreathingSessionV36>.unmodifiable(
         breathingSessions,
       ),
       supportContacts = List<SukoonSupportContactV36>.unmodifiable(
         supportContacts,
       ) {
    if (windowDays <= 0) {
      throw ArgumentError.value(windowDays, 'windowDays', '≥ 1');
    }
    final Set<String> ids = <String>{};
    final Set<int> days = <int>{};
    for (final SukoonMoodCheckInV36 c in checkIns) {
      if (!ids.add(c.id)) throw ArgumentError('duplicate check-in ${c.id}');
      if (!days.add(c.daysAgo)) {
        throw ArgumentError('two check-ins for day ${c.daysAgo}');
      }
      if (c.daysAgo < 0 || c.daysAgo >= windowDays) {
        throw ArgumentError(
          'check-in ${c.id}: day ${c.daysAgo} outside 0..${windowDays - 1}',
        );
      }
      if (c.moodScore < 1 || c.moodScore > 10) {
        throw ArgumentError('check-in ${c.id}: mood outside 1..10');
      }
      if (c.energyScore < 1 || c.energyScore > 10) {
        throw ArgumentError('check-in ${c.id}: energy outside 1..10');
      }
      if (c.sleepTenths < 0 || c.sleepTenths > 240) {
        throw ArgumentError('check-in ${c.id}: sleep outside 0..240 tenths');
      }
    }
    final Set<String> sessionIds = <String>{};
    for (final SukoonBreathingSessionV36 s in breathingSessions) {
      if (!sessionIds.add(s.id)) {
        throw ArgumentError('duplicate breathing session ${s.id}');
      }
      if (s.inhaleSeconds <= 0 || s.exhaleSeconds <= 0) {
        throw ArgumentError('session ${s.id}: inhale/exhale must be positive');
      }
      if (s.holdSeconds < 0 || s.holdAfterSeconds < 0) {
        throw ArgumentError('session ${s.id}: holds cannot be negative');
      }
      if (s.plannedCycles <= 0) {
        throw ArgumentError('session ${s.id}: planned cycles must be positive');
      }
      if (s.completedCycles < 0 || s.completedCycles > s.plannedCycles) {
        throw ArgumentError(
          'session ${s.id}: completed ${s.completedCycles} '
          'outside 0..${s.plannedCycles}',
        );
      }
      if (s.daysAgo < 0) {
        throw ArgumentError('session ${s.id}: negative daysAgo');
      }
    }
    final Set<String> contactIds = <String>{};
    for (final SukoonSupportContactV36 c in supportContacts) {
      if (!contactIds.add(c.id)) {
        throw ArgumentError('duplicate support contact ${c.id}');
      }
    }
  }

  /// Declared sample data (see [sukoonMentalHealthSampleV36]).
  factory SukoonMentalHealthStateV36.demo() => sukoonMentalHealthSampleV36();

  final List<SukoonMoodCheckInV36> checkIns;
  final List<SukoonBreathingSessionV36> breathingSessions;

  /// Host-declared support contacts; empty means the host has
  /// not declared any, and the card must say exactly that.
  final List<SukoonSupportContactV36> supportContacts;

  /// The declared window the coverage figure is measured over.
  final int windowDays;

  /// Whether the person has read the crisis disclaimer in
  /// this ledger. Acknowledging it changes nothing medical;
  /// it only records that the text was shown and read.
  final bool disclaimerAcknowledged;

  String get crisisDisclaimerAr => sukoonCrisisDisclaimerArV36;

  int get checkInCount => checkIns.length;

  SukoonMoodCheckInV36? get todayCheckIn {
    for (final SukoonMoodCheckInV36 c in checkIns) {
      if (c.daysAgo == 0) return c;
    }
    return null;
  }

  bool get checkedInToday => todayCheckIn != null;

  Set<int> get _checkInDays => <int>{
    for (final SukoonMoodCheckInV36 c in checkIns) c.daysAgo,
  };

  /// Distinct checked days over the window, exact permille.
  int get coveragePermille =>
      sukoonPermilleV36(_checkInDays.length, windowDays);

  int get missingDays => windowDays - _checkInDays.length;

  int get currentStreak => sukoonCurrentStreakV36(_checkInDays);
  int get longestStreak => sukoonLongestStreakV36(_checkInDays);

  int get moodScoreTotal =>
      checkIns.fold<int>(0, (int s, SukoonMoodCheckInV36 c) => s + c.moodScore);

  /// Average mood as exact permille of the ١٠-point scale:
  /// a ٦٫٥ average is 650‰, floored, never rounded up.
  int get moodPermille =>
      checkInCount == 0 ? 0 : moodScoreTotal * 1000 ~/ (checkInCount * 10);

  int get energyScoreTotal => checkIns.fold<int>(
    0,
    (int s, SukoonMoodCheckInV36 c) => s + c.energyScore,
  );

  int get energyPermille =>
      checkInCount == 0 ? 0 : energyScoreTotal * 1000 ~/ (checkInCount * 10);

  int get sleepTenthsTotal => checkIns.fold<int>(
    0,
    (int s, SukoonMoodCheckInV36 c) => s + c.sleepTenths,
  );

  /// Average sleep in tenths of an hour, floored.
  int get averageSleepTenths =>
      checkInCount == 0 ? 0 : sleepTenthsTotal ~/ checkInCount;

  int countInBand(SukoonMoodBandV36 band) =>
      checkIns.where((SukoonMoodCheckInV36 c) => c.band == band).length;

  /// Band shares in basis points, largest-remainder, summing
  /// to exactly 10000 whenever there is a check-in. Order is
  /// [SukoonMoodBandV36.values] order: low, mid, good, high.
  List<int> get bandShareBasisPoints => sukoonBasisPointSharesV36(<int>[
    for (final SukoonMoodBandV36 b in SukoonMoodBandV36.values) countInBand(b),
  ]);

  /// Days recorded at mood ٤ or below. A count of recorded
  /// numbers, stated plainly — not a risk score.
  int get lowMoodDays =>
      checkIns.where((SukoonMoodCheckInV36 c) => c.moodScore <= 4).length;

  // Breathing --------------------------------------------------------------
  int get breathingSessionCount => breathingSessions.length;

  int get completedSessionCount => breathingSessions
      .where((SukoonBreathingSessionV36 s) => s.isComplete)
      .length;

  int get partialSessionCount => breathingSessionCount - completedSessionCount;

  int get plannedCyclesTotal => breathingSessions.fold<int>(
    0,
    (int s, SukoonBreathingSessionV36 b) => s + b.plannedCycles,
  );

  int get completedCyclesTotal => breathingSessions.fold<int>(
    0,
    (int s, SukoonBreathingSessionV36 b) => s + b.completedCycles,
  );

  int get breathingCyclePermille =>
      sukoonPermilleV36(completedCyclesTotal, plannedCyclesTotal);

  int get plannedBreathingSeconds => breathingSessions.fold<int>(
    0,
    (int s, SukoonBreathingSessionV36 b) => s + b.plannedSeconds,
  );

  int get completedBreathingSeconds => breathingSessions.fold<int>(
    0,
    (int s, SukoonBreathingSessionV36 b) => s + b.completedSeconds,
  );

  int get breathingSecondsPermille =>
      sukoonPermilleV36(completedBreathingSeconds, plannedBreathingSeconds);

  SukoonBreathingSessionV36? sessionById(String id) {
    for (final SukoonBreathingSessionV36 s in breathingSessions) {
      if (s.id == id) return s;
    }
    return null;
  }

  SukoonMentalHealthStateV36 copyWith({
    List<SukoonMoodCheckInV36>? checkIns,
    List<SukoonBreathingSessionV36>? breathingSessions,
    bool? disclaimerAcknowledged,
  }) => SukoonMentalHealthStateV36(
    checkIns: checkIns ?? this.checkIns,
    breathingSessions: breathingSessions ?? this.breathingSessions,
    supportContacts: supportContacts,
    windowDays: windowDays,
    disclaimerAcknowledged:
        disclaimerAcknowledged ?? this.disclaimerAcknowledged,
  );

  List<String> get copyLines => <String>[
    'الصحة النفسية · ${sukoonFormatIntArV36(checkInCount)} تسجيلات مزاج '
        'في ${sukoonFormatIntArV36(windowDays)} يوم '
        '(${sukoonFormatPermilleArV36(coveragePermille)} تغطية)، '
        'وسلسلة حالية ${sukoonFormatIntArV36(currentStreak)} أيام',
    'متوسط المزاج ${sukoonFormatPermilleArV36(moodPermille)} من عشرة '
        'ومتوسط الطاقة ${sukoonFormatPermilleArV36(energyPermille)}، '
        'ومتوسط النوم ${sukoonFormatTenthsArV36(averageSleepTenths)} ساعة',
    'توزيع المزاج: منخفض ${sukoonFormatBasisPointsArV36(bandShareBasisPoints[0])}، '
        'متوسط ${sukoonFormatBasisPointsArV36(bandShareBasisPoints[1])}، '
        'كويس ${sukoonFormatBasisPointsArV36(bandShareBasisPoints[2])}، '
        'عالي ${sukoonFormatBasisPointsArV36(bandShareBasisPoints[3])}',
    'أيام مزاجها ٤ أو أقل: ${sukoonFormatIntArV36(lowMoodDays)} — '
        'ده عدّ للي اتسجل، مش درجة خطورة ولا تشخيص',
    'جلسات التنفس ${sukoonFormatIntArV36(breathingSessionCount)}: '
        'كاملة ${sukoonFormatIntArV36(completedSessionCount)} وجزئية '
        '${sukoonFormatIntArV36(partialSessionCount)}، واتعمل '
        '${sukoonFormatSecondsArV36(completedBreathingSeconds)} من '
        '${sukoonFormatSecondsArV36(plannedBreathingSeconds)} مخططة '
        '(${sukoonFormatPermilleArV36(breathingSecondsPermille)})',
    supportContacts.isEmpty
        ? 'مفيش جهات دعم معلنة من التطبيق المضيف لسه'
        : 'جهات الدعم المعلنة من المضيف: '
              '${sukoonFormatIntArV36(supportContacts.length)}، '
              'وأرقامها من المضيف مش مخترعة هنا',
    sukoonCrisisDisclaimerArV36,
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV36(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'checkIns': _jsonList(checkIns, (SukoonMoodCheckInV36 c) => c.toJson()),
    'breathingSessions': _jsonList(
      breathingSessions,
      (SukoonBreathingSessionV36 s) => s.toJson(),
    ),
    'supportContacts': _jsonList(
      supportContacts,
      (SukoonSupportContactV36 c) => c.toJson(),
    ),
    'windowDays': windowDays,
    'disclaimerAcknowledged': disclaimerAcknowledged,
  };

  factory SukoonMentalHealthStateV36.fromJson(Map<String, Object?> json) =>
      SukoonMentalHealthStateV36(
        checkIns: _fromJsonList(
          json['checkIns'],
          SukoonMoodCheckInV36.fromJson,
        ),
        breathingSessions: _fromJsonList(
          json['breathingSessions'],
          SukoonBreathingSessionV36.fromJson,
        ),
        supportContacts: _fromJsonList(
          json['supportContacts'],
          SukoonSupportContactV36.fromJson,
        ),
        windowDays: (json['windowDays'] as num?)?.toInt() ?? 14,
        disclaimerAcknowledged: json['disclaimerAcknowledged'] == true,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonMentalHealthStateV36 &&
      _listEq(other.checkIns, checkIns) &&
      _listEq(other.breathingSessions, breathingSessions) &&
      _listEq(other.supportContacts, supportContacts) &&
      other.windowDays == windowDays &&
      other.disclaimerAcknowledged == disclaimerAcknowledged;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(checkIns),
    Object.hashAll(breathingSessions),
    Object.hashAll(supportContacts),
    windowDays,
    disclaimerAcknowledged,
  );
}

/// Deterministic sample: ١٠ تسجيلات في ١٤ يوم (تغطية ٧١٤
/// بالألف، سلسلة ٤)، متوسط مزاج ٦٥٠ بالألف، وأربع جلسات
/// تنفس اتعمل منها ٣٩٨ ثانية من ٤٥٨. Sample data, labelled
/// as such; support contacts are placeholders the host must
/// replace with verified local resources — no number here.
SukoonMentalHealthStateV36 sukoonMentalHealthSampleV36() =>
    SukoonMentalHealthStateV36(
      checkIns: const <SukoonMoodCheckInV36>[
        SukoonMoodCheckInV36(
          id: 'm0',
          daysAgo: 0,
          moodScore: 7,
          energyScore: 6,
          sleepTenths: 75,
          noteAr: 'يوم شغل تقيل بس خلص على خير',
        ),
        SukoonMoodCheckInV36(
          id: 'm1',
          daysAgo: 1,
          moodScore: 6,
          energyScore: 5,
          sleepTenths: 70,
          noteAr: 'مزاج متوسط وطاقة على القد',
        ),
        SukoonMoodCheckInV36(
          id: 'm2',
          daysAgo: 2,
          moodScore: 8,
          energyScore: 7,
          sleepTenths: 80,
          noteAr: 'نوم كويس ويوم خفيف',
        ),
        SukoonMoodCheckInV36(
          id: 'm3',
          daysAgo: 3,
          moodScore: 5,
          energyScore: 4,
          sleepTenths: 65,
          noteAr: 'صداع خفيف من أول اليوم',
        ),
        SukoonMoodCheckInV36(
          id: 'm5',
          daysAgo: 5,
          moodScore: 6,
          energyScore: 6,
          sleepTenths: 72,
          noteAr: 'مشي بعد العشا فرق شوية',
        ),
        SukoonMoodCheckInV36(
          id: 'm6',
          daysAgo: 6,
          moodScore: 7,
          energyScore: 7,
          sleepTenths: 78,
          noteAr: 'قعدة عيلة هادية',
        ),
        SukoonMoodCheckInV36(
          id: 'm8',
          daysAgo: 8,
          moodScore: 4,
          energyScore: 3,
          sleepTenths: 60,
          noteAr: 'نوم قليل ويوم مضغوط',
        ),
        SukoonMoodCheckInV36(
          id: 'm9',
          daysAgo: 9,
          moodScore: 6,
          energyScore: 5,
          sleepTenths: 70,
          noteAr: 'رجعت للروتين بالتدريج',
        ),
        SukoonMoodCheckInV36(
          id: 'm11',
          daysAgo: 11,
          moodScore: 7,
          energyScore: 6,
          sleepTenths: 74,
          noteAr: 'إنجاز صغير رفع المعنويات',
        ),
        SukoonMoodCheckInV36(
          id: 'm13',
          daysAgo: 13,
          moodScore: 9,
          energyScore: 7,
          sleepTenths: 82,
          noteAr: 'يوم إجازة كامل من غير خطط',
        ),
      ],
      breathingSessions: const <SukoonBreathingSessionV36>[
        SukoonBreathingSessionV36(
          id: 'b1',
          labelAr: 'تنفس الصندوق قبل النوم',
          inhaleSeconds: 4,
          holdSeconds: 4,
          exhaleSeconds: 4,
          holdAfterSeconds: 4,
          plannedCycles: 8,
          completedCycles: 8,
          daysAgo: 0,
        ),
        SukoonBreathingSessionV36(
          id: 'b2',
          labelAr: 'زفير أطول لتهدئة التوتر',
          inhaleSeconds: 4,
          holdSeconds: 2,
          exhaleSeconds: 6,
          holdAfterSeconds: 0,
          plannedCycles: 10,
          completedCycles: 7,
          daysAgo: 1,
        ),
        SukoonBreathingSessionV36(
          id: 'b3',
          labelAr: 'نمط ٤-٧-٨ المسائي',
          inhaleSeconds: 4,
          holdSeconds: 7,
          exhaleSeconds: 8,
          holdAfterSeconds: 0,
          plannedCycles: 6,
          completedCycles: 6,
          daysAgo: 3,
        ),
        SukoonBreathingSessionV36(
          id: 'b4',
          labelAr: 'تنفس قصير بين الاجتماعات',
          inhaleSeconds: 3,
          holdSeconds: 0,
          exhaleSeconds: 5,
          holdAfterSeconds: 0,
          plannedCycles: 12,
          completedCycles: 9,
          daysAgo: 6,
        ),
      ],
      supportContacts: const <SukoonSupportContactV36>[
        SukoonSupportContactV36(
          id: 'host-local',
          labelAr: 'جهة دعم محلية يضيفها التطبيق',
          contactAr: 'المضيف يضيف الرقم الموثق هنا — مفيش رقم مخترع',
          noteAr: 'بيانات تجريبية لحد ما المضيف يعلن جهة حقيقية',
        ),
        SukoonSupportContactV36(
          id: 'trusted-person',
          labelAr: 'شخص تثق فيه',
          contactAr: 'اختاره بنفسك وحط وسيلة الوصول له',
          noteAr: 'أقرب دعم غالبًا بيبدأ من شخص يعرفك',
        ),
      ],
      windowDays: 14,
    );

/// Owns the mental-health mutations. Refusals are named
/// [SukoonMentalHealthResultV36] values, never silent no-ops,
/// and nothing here notifies a professional or claims to.
class SukoonMentalHealthControllerV36 extends ChangeNotifier {
  SukoonMentalHealthControllerV36([SukoonMentalHealthStateV36? initial])
    : _state = initial ?? sukoonMentalHealthSampleV36();

  SukoonMentalHealthStateV36 _state;
  SukoonMentalHealthStateV36 get state => _state;

  void _replace(SukoonMentalHealthStateV36 next) {
    _state = next;
    notifyListeners();
  }

  SukoonMentalHealthResultV36 recordCheckIn(SukoonMoodCheckInV36 checkIn) {
    if (_state.checkIns.any((SukoonMoodCheckInV36 c) => c.id == checkIn.id)) {
      return SukoonMentalHealthResultV36.refusedDuplicateId;
    }
    if (_state.checkIns.any(
      (SukoonMoodCheckInV36 c) => c.daysAgo == checkIn.daysAgo,
    )) {
      return SukoonMentalHealthResultV36.refusedDuplicateDay;
    }
    if (checkIn.daysAgo < 0 ||
        checkIn.daysAgo >= _state.windowDays ||
        checkIn.moodScore < 1 ||
        checkIn.moodScore > 10 ||
        checkIn.energyScore < 1 ||
        checkIn.energyScore > 10 ||
        checkIn.sleepTenths < 0 ||
        checkIn.sleepTenths > 240) {
      return SukoonMentalHealthResultV36.refusedInvalidScore;
    }
    _replace(
      _state.copyWith(
        checkIns: <SukoonMoodCheckInV36>[..._state.checkIns, checkIn],
      ),
    );
    return SukoonMentalHealthResultV36.recorded;
  }

  SukoonMentalHealthResultV36 removeCheckIn(String checkInId) {
    if (!_state.checkIns.any((SukoonMoodCheckInV36 c) => c.id == checkInId)) {
      return SukoonMentalHealthResultV36.refusedUnknownCheckIn;
    }
    _replace(
      _state.copyWith(
        checkIns: <SukoonMoodCheckInV36>[
          for (final SukoonMoodCheckInV36 c in _state.checkIns)
            if (c.id != checkInId) c,
        ],
      ),
    );
    return SukoonMentalHealthResultV36.removed;
  }

  /// Records one more completed breathing cycle. A session
  /// that already reached its planned cycles refuses — extra
  /// cycles are a new session, not a rewritten plan.
  SukoonMentalHealthResultV36 recordBreathingCycle(String sessionId) {
    final SukoonBreathingSessionV36? s = _state.sessionById(sessionId);
    if (s == null) return SukoonMentalHealthResultV36.refusedUnknownSession;
    if (s.isComplete) {
      return SukoonMentalHealthResultV36.refusedSessionComplete;
    }
    final SukoonBreathingSessionV36 next = s.copyWith(
      completedCycles: s.completedCycles + 1,
    );
    _replace(
      _state.copyWith(
        breathingSessions: <SukoonBreathingSessionV36>[
          for (final SukoonBreathingSessionV36 b in _state.breathingSessions)
            if (b.id == sessionId) next else b,
        ],
      ),
    );
    return next.isComplete
        ? SukoonMentalHealthResultV36.sessionCompleted
        : SukoonMentalHealthResultV36.cycleRecorded;
  }

  /// Records that the disclaimer was read. Returns false when
  /// it was already acknowledged.
  bool acknowledgeDisclaimer() {
    if (_state.disclaimerAcknowledged) return false;
    _replace(_state.copyWith(disclaimerAcknowledged: true));
    return true;
  }

  void reset(SukoonMentalHealthStateV36 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Habits — weekly targets, streaks, completion permille, reminders
// ---------------------------------------------------------------------------

/// One habit: a declared weekly target, the days it was
/// actually done (`daysAgo`, ٠ = today), and a reminder
/// minute of day. Completion and streaks are derived from
/// the recorded days; the reminder is a declared minute —
/// scheduling the system notification is the host's job.
@immutable
class SukoonHabitV36 {
  const SukoonHabitV36({
    required this.id,
    required this.labelAr,
    required this.noteAr,
    required this.targetPerWeek,
    required this.completedDaysAgo,
    required this.reminderMinuteOfDay,
    required this.reminderEnabled,
  });

  final String id;
  final String labelAr;
  final String noteAr;

  /// Declared target: ١–٧ days per week.
  final int targetPerWeek;

  /// Days the habit was done, as whole days before today.
  final List<int> completedDaysAgo;

  /// Reminder time as a minute of day, ٠–١٤٣٩.
  final int reminderMinuteOfDay;
  final bool reminderEnabled;

  Set<int> get completedDaySet => completedDaysAgo.toSet();

  bool get doneToday => completedDaySet.contains(0);

  int get currentStreak => sukoonCurrentStreakV36(completedDaySet);
  int get longestStreak => sukoonLongestStreakV36(completedDaySet);

  /// Days done inside a window of [windowDays] (today back).
  int completionsInWindow(int windowDays) =>
      completedDaySet.where((int d) => d >= 0 && d < windowDays).length;

  /// Days the weekly target expects inside [windowDays]:
  /// target × whole weeks, exact when the window is whole
  /// weeks (the ledger window is ٢٨ يوم by default).
  int expectedInWindow(int windowDays) => targetPerWeek * windowDays ~/ 7;

  /// Completion in exact permille of the expected days. Can
  /// pass 1000 when a habit is done more than its target —
  /// stated, not capped away.
  int completionPermille(int windowDays) => sukoonPermilleV36(
    completionsInWindow(windowDays),
    expectedInWindow(windowDays),
  );

  String get reminderLabelAr => reminderEnabled
      ? 'تذكير ${sukoonFormatMinuteOfDayArV36(reminderMinuteOfDay)}'
      : 'التذكير مقفول (كان ${sukoonFormatMinuteOfDayArV36(reminderMinuteOfDay)})';

  SukoonHabitV36 copyWith({
    List<int>? completedDaysAgo,
    int? reminderMinuteOfDay,
    bool? reminderEnabled,
  }) => SukoonHabitV36(
    id: id,
    labelAr: labelAr,
    noteAr: noteAr,
    targetPerWeek: targetPerWeek,
    completedDaysAgo: completedDaysAgo ?? this.completedDaysAgo,
    reminderMinuteOfDay: reminderMinuteOfDay ?? this.reminderMinuteOfDay,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'noteAr': noteAr,
    'targetPerWeek': targetPerWeek,
    'completedDaysAgo': completedDaysAgo,
    'reminderMinuteOfDay': reminderMinuteOfDay,
    'reminderEnabled': reminderEnabled,
  };

  factory SukoonHabitV36.fromJson(Map<String, Object?> json) => SukoonHabitV36(
    id: json['id']! as String,
    labelAr: json['labelAr']! as String,
    noteAr: json['noteAr']! as String,
    targetPerWeek: (json['targetPerWeek']! as num).toInt(),
    completedDaysAgo: _intList(json['completedDaysAgo']),
    reminderMinuteOfDay: (json['reminderMinuteOfDay']! as num).toInt(),
    reminderEnabled: json['reminderEnabled'] == true,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonHabitV36 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.noteAr == noteAr &&
      other.targetPerWeek == targetPerWeek &&
      _listEq(other.completedDaysAgo, completedDaysAgo) &&
      other.reminderMinuteOfDay == reminderMinuteOfDay &&
      other.reminderEnabled == reminderEnabled;

  @override
  int get hashCode => Object.hash(
    id,
    labelAr,
    noteAr,
    targetPerWeek,
    Object.hashAll(completedDaysAgo),
    reminderMinuteOfDay,
    reminderEnabled,
  );
}

/// Named outcomes of habit mutations.
enum SukoonHabitResultV36 {
  markedDone,
  unmarked,
  reminderOn,
  reminderOff,
  reminderMoved,
  refusedUnknownHabit,
  refusedInvalidDay,
  refusedInvalidMinute,
  refusedAlreadyDone,
  refusedNotDone,
}

extension SukoonHabitResultV36X on SukoonHabitResultV36 {
  String get labelAr => switch (this) {
    SukoonHabitResultV36.markedDone => 'اتسجلت العادة معمولة في اليوم ده',
    SukoonHabitResultV36.unmarked => 'اتشال تسجيل اليوم ده',
    SukoonHabitResultV36.reminderOn => 'التذكير اتفتح على وقته المعلن',
    SukoonHabitResultV36.reminderOff => 'التذكير اتقفل ووقته لسه محفوظ',
    SukoonHabitResultV36.reminderMoved => 'وقت التذكير اتنقل للي اخترته',
    SukoonHabitResultV36.refusedUnknownHabit => 'مرفوض: العادة دي مش في الدفتر',
    SukoonHabitResultV36.refusedInvalidDay =>
      'مرفوض: اليوم بره نافذة الدفتر المعلنة',
    SukoonHabitResultV36.refusedInvalidMinute =>
      'مرفوض: دقيقة التذكير لازم تبقى من ٠ لـ١٤٣٩',
    SukoonHabitResultV36.refusedAlreadyDone =>
      'مرفوض: اليوم ده متسجل معمول أصلًا',
    SukoonHabitResultV36.refusedNotDone =>
      'مرفوض: اليوم ده مش متسجل أصلًا عشان يتشال',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// The habits ledger over a declared window (٢٨ يوم = four
/// whole weeks by default, so weekly targets divide exactly).
/// [nowMinuteOfDay] is declared by the host so the next
/// reminder is derived deterministically, never read from a
/// hidden clock inside the ledger.
@immutable
class SukoonHabitsStateV36 {
  SukoonHabitsStateV36({
    required List<SukoonHabitV36> habits,
    this.windowDays = 28,
    this.nowMinuteOfDay = 480,
  }) : habits = List<SukoonHabitV36>.unmodifiable(habits) {
    if (windowDays <= 0 || windowDays % 7 != 0) {
      throw ArgumentError.value(
        windowDays,
        'windowDays',
        'whole weeks so targets divide exactly',
      );
    }
    if (nowMinuteOfDay < 0 || nowMinuteOfDay > 1439) {
      throw ArgumentError.value(nowMinuteOfDay, 'nowMinuteOfDay', '0..1439');
    }
    final Set<String> ids = <String>{};
    for (final SukoonHabitV36 h in habits) {
      if (!ids.add(h.id)) throw ArgumentError('duplicate habit ${h.id}');
      if (h.targetPerWeek < 1 || h.targetPerWeek > 7) {
        throw ArgumentError('habit ${h.id}: target outside 1..7 per week');
      }
      if (h.reminderMinuteOfDay < 0 || h.reminderMinuteOfDay > 1439) {
        throw ArgumentError('habit ${h.id}: reminder minute outside 0..1439');
      }
      final Set<int> days = <int>{};
      for (final int d in h.completedDaysAgo) {
        if (!days.add(d)) {
          throw ArgumentError('habit ${h.id}: day $d recorded twice');
        }
        if (d < 0 || d >= windowDays) {
          throw ArgumentError(
            'habit ${h.id}: day $d outside 0..${windowDays - 1}',
          );
        }
      }
    }
  }

  /// Declared sample data (see [sukoonHabitsSampleV36]).
  factory SukoonHabitsStateV36.demo() => sukoonHabitsSampleV36();

  final List<SukoonHabitV36> habits;
  final int windowDays;

  /// "Now" as a minute of day, declared by the host.
  final int nowMinuteOfDay;

  int get habitCount => habits.length;

  SukoonHabitV36? habitById(String id) {
    for (final SukoonHabitV36 h in habits) {
      if (h.id == id) return h;
    }
    return null;
  }

  int get doneTodayCount =>
      habits.where((SukoonHabitV36 h) => h.doneToday).length;

  int get remainingTodayCount => habitCount - doneTodayCount;

  /// Today's completion in exact permille of all habits.
  int get todayPermille => sukoonPermilleV36(doneTodayCount, habitCount);

  int get totalCompletions => habits.fold<int>(
    0,
    (int s, SukoonHabitV36 h) => s + h.completionsInWindow(windowDays),
  );

  int get totalExpected => habits.fold<int>(
    0,
    (int s, SukoonHabitV36 h) => s + h.expectedInWindow(windowDays),
  );

  /// Whole-ledger completion: every completion over every
  /// expected day, exact permille, floored.
  int get overallCompletionPermille =>
      sukoonPermilleV36(totalCompletions, totalExpected);

  int get bestCurrentStreak => habits.fold<int>(
    0,
    (int s, SukoonHabitV36 h) => math.max(s, h.currentStreak),
  );

  SukoonHabitV36? get longestStreakHabit {
    SukoonHabitV36? best;
    for (final SukoonHabitV36 h in habits) {
      if (best == null || h.longestStreak > best.longestStreak) best = h;
    }
    return best;
  }

  int get remindersEnabledCount =>
      habits.where((SukoonHabitV36 h) => h.reminderEnabled).length;

  /// The next enabled reminder at or after [nowMinuteOfDay]
  /// today, or the earliest enabled one tomorrow when today's
  /// have all passed. Null when no reminder is enabled.
  SukoonHabitV36? get nextReminderHabit {
    SukoonHabitV36? today;
    SukoonHabitV36? tomorrow;
    for (final SukoonHabitV36 h in habits) {
      if (!h.reminderEnabled) continue;
      if (h.reminderMinuteOfDay >= nowMinuteOfDay) {
        if (today == null ||
            h.reminderMinuteOfDay < today.reminderMinuteOfDay) {
          today = h;
        }
      }
      if (tomorrow == null ||
          h.reminderMinuteOfDay < tomorrow.reminderMinuteOfDay) {
        tomorrow = h;
      }
    }
    return today ?? tomorrow;
  }

  /// Whole minutes until the next reminder, wrapping past
  /// midnight when it falls tomorrow. Null with no reminder.
  int? get minutesUntilNextReminder {
    final SukoonHabitV36? next = nextReminderHabit;
    if (next == null) return null;
    final int diff = next.reminderMinuteOfDay - nowMinuteOfDay;
    return diff >= 0 ? diff : diff + 1440;
  }

  bool get nextReminderIsTomorrow {
    final SukoonHabitV36? next = nextReminderHabit;
    return next != null && next.reminderMinuteOfDay < nowMinuteOfDay;
  }

  SukoonHabitsStateV36 copyWith({
    List<SukoonHabitV36>? habits,
    int? nowMinuteOfDay,
  }) => SukoonHabitsStateV36(
    habits: habits ?? this.habits,
    windowDays: windowDays,
    nowMinuteOfDay: nowMinuteOfDay ?? this.nowMinuteOfDay,
  );

  List<String> get copyLines => <String>[
    'العادات · ${sukoonFormatIntArV36(habitCount)} عادات في نافذة '
        '${sukoonFormatIntArV36(windowDays)} يوم، واتعمل النهارده '
        '${sukoonFormatIntArV36(doneTodayCount)} منها '
        '(${sukoonFormatPermilleArV36(todayPermille)})',
    'الإتمام الكلي ${sukoonFormatIntArV36(totalCompletions)} يوم معمول '
        'من ${sukoonFormatIntArV36(totalExpected)} يوم متوقع من الأهداف '
        'الأسبوعية (${sukoonFormatPermilleArV36(overallCompletionPermille)})',
    'أطول سلسلة حالية ${sukoonFormatIntArV36(bestCurrentStreak)} أيام، '
        'وأطول سلسلة مسجلة ${sukoonFormatIntArV36(longestStreakHabit?.longestStreak ?? 0)} '
        'أيام لعادة ${longestStreakHabit?.labelAr ?? '—'}',
    'التذكيرات المفتوحة ${sukoonFormatIntArV36(remindersEnabledCount)} من '
        '${sukoonFormatIntArV36(habitCount)}، والوقت المعلن دلوقتي '
        '${sukoonFormatMinuteOfDayArV36(nowMinuteOfDay)}',
    nextReminderHabit == null
        ? 'مفيش تذكير مفتوح، فمفيش تذكير جاي يتقال'
        : 'التذكير الجاي لعادة ${nextReminderHabit!.labelAr} الساعة '
              '${sukoonFormatMinuteOfDayArV36(nextReminderHabit!.reminderMinuteOfDay)}'
              '${nextReminderIsTomorrow ? ' بكره' : ' النهارده'}، بعد '
              '${sukoonFormatMinutesArV36(minutesUntilNextReminder ?? 0)}',
    'جدولة إشعار النظام شغل التطبيق المضيف؛ الدفتر بيحسب '
        'الوقت الجاي من الدقيقة المعلنة بس ومش بيدّعي إنه نبّه',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV36(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'habits': _jsonList(habits, (SukoonHabitV36 h) => h.toJson()),
    'windowDays': windowDays,
    'nowMinuteOfDay': nowMinuteOfDay,
  };

  factory SukoonHabitsStateV36.fromJson(Map<String, Object?> json) =>
      SukoonHabitsStateV36(
        habits: _fromJsonList(json['habits'], SukoonHabitV36.fromJson),
        windowDays: (json['windowDays'] as num?)?.toInt() ?? 28,
        nowMinuteOfDay: (json['nowMinuteOfDay'] as num?)?.toInt() ?? 480,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonHabitsStateV36 &&
      _listEq(other.habits, habits) &&
      other.windowDays == windowDays &&
      other.nowMinuteOfDay == nowMinuteOfDay;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(habits), windowDays, nowMinuteOfDay);
}

/// Deterministic sample: ٥ عادات في ٢٨ يوم، اتعمل النهارده
/// ٤ منها (٨٠٠ بالألف)، والإتمام الكلي ٧٦ من ١٠٤ (٧٣٠
/// بالألف)، والتذكير الجاي بعد ساعة من ٠٨:٠٠ المعلنة.
/// Sample data, labelled as such.
SukoonHabitsStateV36 sukoonHabitsSampleV36() => SukoonHabitsStateV36(
  habits: const <SukoonHabitV36>[
    SukoonHabitV36(
      id: 'reading',
      labelAr: 'قراءة قبل النوم',
      noteAr: 'عشر صفحات على الأقل من كتاب ورقي',
      targetPerWeek: 7,
      completedDaysAgo: <int>[
        0,
        1,
        2,
        3,
        4,
        5,
        6,
        8,
        9,
        10,
        12,
        13,
        14,
        15,
        17,
        18,
        19,
        20,
        22,
        23,
        24,
        25,
        27,
      ],
      reminderMinuteOfDay: 1260,
      reminderEnabled: true,
    ),
    SukoonHabitV36(
      id: 'walking',
      labelAr: 'مشي الصبح',
      noteAr: 'نص ساعة مشي قبل الشغل',
      targetPerWeek: 5,
      completedDaysAgo: <int>[
        0,
        1,
        3,
        4,
        6,
        8,
        10,
        11,
        13,
        15,
        17,
        18,
        20,
        22,
        24,
        25,
      ],
      reminderMinuteOfDay: 450,
      reminderEnabled: true,
    ),
    SukoonHabitV36(
      id: 'writing',
      labelAr: 'كتابة حرة',
      noteAr: 'صفحة واحدة من غير مراجعة',
      targetPerWeek: 3,
      completedDaysAgo: <int>[1, 4, 7, 10, 13, 16, 19, 22, 25],
      reminderMinuteOfDay: 1200,
      reminderEnabled: false,
    ),
    SukoonHabitV36(
      id: 'water',
      labelAr: 'شرب مية كفاية',
      noteAr: 'ازازة كاملة قبل الضهر',
      targetPerWeek: 7,
      completedDaysAgo: <int>[
        0,
        2,
        3,
        5,
        6,
        9,
        10,
        12,
        14,
        15,
        17,
        19,
        20,
        22,
        24,
        26,
      ],
      reminderMinuteOfDay: 540,
      reminderEnabled: true,
    ),
    SukoonHabitV36(
      id: 'exercise',
      labelAr: 'تمرين في البيت',
      noteAr: 'ربع ساعة مقاومة خفيفة',
      targetPerWeek: 4,
      completedDaysAgo: <int>[0, 2, 4, 7, 9, 11, 14, 16, 18, 21, 23, 25],
      reminderMinuteOfDay: 1110,
      reminderEnabled: true,
    ),
  ],
  windowDays: 28,
  nowMinuteOfDay: 480,
);

/// Owns the habit mutations. Refusals are named
/// [SukoonHabitResultV36] values, never silent no-ops.
class SukoonHabitsControllerV36 extends ChangeNotifier {
  SukoonHabitsControllerV36([SukoonHabitsStateV36? initial])
    : _state = initial ?? sukoonHabitsSampleV36();

  SukoonHabitsStateV36 _state;
  SukoonHabitsStateV36 get state => _state;

  void _replace(SukoonHabitsStateV36 next) {
    _state = next;
    notifyListeners();
  }

  SukoonHabitResultV36 _withHabit(
    String habitId,
    SukoonHabitV36 Function(SukoonHabitV36) change,
    SukoonHabitResultV36 done,
  ) {
    final SukoonHabitV36? h = _state.habitById(habitId);
    if (h == null) return SukoonHabitResultV36.refusedUnknownHabit;
    _replace(
      _state.copyWith(
        habits: <SukoonHabitV36>[
          for (final SukoonHabitV36 x in _state.habits)
            if (x.id == habitId) change(x) else x,
        ],
      ),
    );
    return done;
  }

  SukoonHabitResultV36 markDone(String habitId, {int daysAgo = 0}) {
    final SukoonHabitV36? h = _state.habitById(habitId);
    if (h == null) return SukoonHabitResultV36.refusedUnknownHabit;
    if (daysAgo < 0 || daysAgo >= _state.windowDays) {
      return SukoonHabitResultV36.refusedInvalidDay;
    }
    if (h.completedDaySet.contains(daysAgo)) {
      return SukoonHabitResultV36.refusedAlreadyDone;
    }
    return _withHabit(
      habitId,
      (SukoonHabitV36 x) => x.copyWith(
        completedDaysAgo: <int>[...x.completedDaysAgo, daysAgo]..sort(),
      ),
      SukoonHabitResultV36.markedDone,
    );
  }

  SukoonHabitResultV36 unmarkDone(String habitId, {int daysAgo = 0}) {
    final SukoonHabitV36? h = _state.habitById(habitId);
    if (h == null) return SukoonHabitResultV36.refusedUnknownHabit;
    if (daysAgo < 0 || daysAgo >= _state.windowDays) {
      return SukoonHabitResultV36.refusedInvalidDay;
    }
    if (!h.completedDaySet.contains(daysAgo)) {
      return SukoonHabitResultV36.refusedNotDone;
    }
    return _withHabit(
      habitId,
      (SukoonHabitV36 x) => x.copyWith(
        completedDaysAgo: <int>[
          for (final int d in x.completedDaysAgo)
            if (d != daysAgo) d,
        ],
      ),
      SukoonHabitResultV36.unmarked,
    );
  }

  /// Toggles today: done becomes unmarked and the reverse,
  /// each reported by its own named result.
  SukoonHabitResultV36 toggleToday(String habitId) {
    final SukoonHabitV36? h = _state.habitById(habitId);
    if (h == null) return SukoonHabitResultV36.refusedUnknownHabit;
    return h.doneToday ? unmarkDone(habitId) : markDone(habitId);
  }

  SukoonHabitResultV36 setReminderEnabled(String habitId, bool enabled) {
    final SukoonHabitV36? h = _state.habitById(habitId);
    if (h == null) return SukoonHabitResultV36.refusedUnknownHabit;
    return _withHabit(
      habitId,
      (SukoonHabitV36 x) => x.copyWith(reminderEnabled: enabled),
      enabled
          ? SukoonHabitResultV36.reminderOn
          : SukoonHabitResultV36.reminderOff,
    );
  }

  SukoonHabitResultV36 setReminderMinute(String habitId, int minuteOfDay) {
    if (_state.habitById(habitId) == null) {
      return SukoonHabitResultV36.refusedUnknownHabit;
    }
    if (minuteOfDay < 0 || minuteOfDay > 1439) {
      return SukoonHabitResultV36.refusedInvalidMinute;
    }
    return _withHabit(
      habitId,
      (SukoonHabitV36 x) => x.copyWith(reminderMinuteOfDay: minuteOfDay),
      SukoonHabitResultV36.reminderMoved,
    );
  }

  /// Advances the declared "now" minute (the host reads its
  /// own clock and declares the value here).
  bool setNowMinute(int minuteOfDay) {
    if (minuteOfDay < 0 || minuteOfDay > 1439) return false;
    if (minuteOfDay == _state.nowMinuteOfDay) return false;
    _replace(_state.copyWith(nowMinuteOfDay: minuteOfDay));
    return true;
  }

  void reset(SukoonHabitsStateV36 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Journal — entries, derived word counts, tags, writing streak
// ---------------------------------------------------------------------------

/// Words in a body of text: whitespace-separated tokens,
/// counted from the text itself. An empty body is ٠ كلمات,
/// stated plainly.
int sukoonWordCountV36(String bodyAr) {
  final String trimmed = bodyAr.trim();
  if (trimmed.isEmpty) return 0;
  return trimmed.split(RegExp(r'\s+')).length;
}

/// One journal entry. [wordCount] and [characterCount] are
/// derived from [bodyAr] every time they are read, so the
/// ledger can never disagree with the text it counts.
@immutable
class SukoonJournalEntryV36 {
  const SukoonJournalEntryV36({
    required this.id,
    required this.titleAr,
    required this.bodyAr,
    required this.daysAgo,
    required this.tagsAr,
    this.pinned = false,
  });

  final String id;
  final String titleAr;
  final String bodyAr;

  /// Whole days before today; ٠ is today.
  final int daysAgo;
  final List<String> tagsAr;
  final bool pinned;

  int get wordCount => sukoonWordCountV36(bodyAr);

  /// Characters as runes, so Arabic letters count once each.
  int get characterCount => bodyAr.runes.length;

  /// Estimated reading time in whole seconds at a declared
  /// ١٥٠ كلمة في الدقيقة, ceiling — an estimate, labelled so
  /// wherever it is shown.
  int get estimatedReadingSeconds => sukoonCeilDivV36(wordCount * 60, 150);

  String get dayLabelAr => switch (daysAgo) {
    0 => 'النهارده',
    1 => 'امبارح',
    _ => 'من ${sukoonFormatIntArV36(daysAgo)} أيام',
  };

  SukoonJournalEntryV36 copyWith({List<String>? tagsAr, bool? pinned}) =>
      SukoonJournalEntryV36(
        id: id,
        titleAr: titleAr,
        bodyAr: bodyAr,
        daysAgo: daysAgo,
        tagsAr: tagsAr ?? this.tagsAr,
        pinned: pinned ?? this.pinned,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'titleAr': titleAr,
    'bodyAr': bodyAr,
    'daysAgo': daysAgo,
    'tagsAr': tagsAr,
    'pinned': pinned,
  };

  factory SukoonJournalEntryV36.fromJson(Map<String, Object?> json) =>
      SukoonJournalEntryV36(
        id: json['id']! as String,
        titleAr: json['titleAr']! as String,
        bodyAr: json['bodyAr']! as String,
        daysAgo: (json['daysAgo']! as num).toInt(),
        tagsAr: _stringList(json['tagsAr']),
        pinned: json['pinned'] == true,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonJournalEntryV36 &&
      other.id == id &&
      other.titleAr == titleAr &&
      other.bodyAr == bodyAr &&
      other.daysAgo == daysAgo &&
      _listEq(other.tagsAr, tagsAr) &&
      other.pinned == pinned;

  @override
  int get hashCode =>
      Object.hash(id, titleAr, bodyAr, daysAgo, Object.hashAll(tagsAr), pinned);
}

/// Named outcomes of journal mutations.
enum SukoonJournalResultV36 {
  added,
  removed,
  pinned,
  unpinned,
  tagAdded,
  tagRemoved,
  refusedDuplicateId,
  refusedUnknownEntry,
  refusedEmptyEntry,
  refusedDuplicateTag,
  refusedUnknownTag,
}

extension SukoonJournalResultV36X on SukoonJournalResultV36 {
  String get labelAr => switch (this) {
    SukoonJournalResultV36.added => 'اتضافت المدخلة لليوميات',
    SukoonJournalResultV36.removed => 'اتشالت المدخلة من اليوميات',
    SukoonJournalResultV36.pinned => 'المدخلة اتثبتت فوق',
    SukoonJournalResultV36.unpinned => 'التثبيت اتشال من المدخلة',
    SukoonJournalResultV36.tagAdded => 'الوسم اتضاف للمدخلة',
    SukoonJournalResultV36.tagRemoved => 'الوسم اتشال من المدخلة',
    SukoonJournalResultV36.refusedDuplicateId =>
      'مرفوض: فيه مدخلة بنفس المعرف أصلًا',
    SukoonJournalResultV36.refusedUnknownEntry =>
      'مرفوض: المدخلة دي مش في اليوميات',
    SukoonJournalResultV36.refusedEmptyEntry =>
      'مرفوض: العنوان أو النص فاضي، مفيش مدخلة من غير كلام',
    SukoonJournalResultV36.refusedDuplicateTag =>
      'مرفوض: الوسم ده على المدخلة أصلًا',
    SukoonJournalResultV36.refusedUnknownTag =>
      'مرفوض: الوسم ده مش على المدخلة أصلًا',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// The journal ledger: entries, derived word totals, tag
/// shares in basis points summing to exactly 10000, and the
/// writing streak counted from recorded days.
@immutable
class SukoonJournalStateV36 {
  SukoonJournalStateV36({required List<SukoonJournalEntryV36> entries})
    : entries = List<SukoonJournalEntryV36>.unmodifiable(entries) {
    final Set<String> ids = <String>{};
    for (final SukoonJournalEntryV36 e in entries) {
      if (!ids.add(e.id)) throw ArgumentError('duplicate entry ${e.id}');
      if (e.daysAgo < 0) {
        throw ArgumentError('entry ${e.id}: negative daysAgo');
      }
      if (e.titleAr.trim().isEmpty || e.bodyAr.trim().isEmpty) {
        throw ArgumentError('entry ${e.id}: empty title or body');
      }
      final Set<String> tags = <String>{};
      for (final String t in e.tagsAr) {
        if (t.trim().isEmpty) {
          throw ArgumentError('entry ${e.id}: empty tag');
        }
        if (!tags.add(t)) {
          throw ArgumentError('entry ${e.id}: tag $t twice');
        }
      }
    }
  }

  /// Declared sample data (see [sukoonJournalSampleV36]).
  factory SukoonJournalStateV36.demo() => sukoonJournalSampleV36();

  final List<SukoonJournalEntryV36> entries;

  int get entryCount => entries.length;

  SukoonJournalEntryV36? entryById(String id) {
    for (final SukoonJournalEntryV36 e in entries) {
      if (e.id == id) return e;
    }
    return null;
  }

  int get totalWords =>
      entries.fold<int>(0, (int s, SukoonJournalEntryV36 e) => s + e.wordCount);

  /// Average words per entry, floored.
  int get averageWords => entryCount == 0 ? 0 : totalWords ~/ entryCount;

  int get totalCharacters => entries.fold<int>(
    0,
    (int s, SukoonJournalEntryV36 e) => s + e.characterCount,
  );

  int get totalEstimatedReadingSeconds => entries.fold<int>(
    0,
    (int s, SukoonJournalEntryV36 e) => s + e.estimatedReadingSeconds,
  );

  SukoonJournalEntryV36? get longestEntry {
    SukoonJournalEntryV36? best;
    for (final SukoonJournalEntryV36 e in entries) {
      if (best == null || e.wordCount > best.wordCount) best = e;
    }
    return best;
  }

  int get pinnedCount =>
      entries.where((SukoonJournalEntryV36 e) => e.pinned).length;

  /// Entries written in the last seven days (today back).
  int get entriesThisWeek =>
      entries.where((SukoonJournalEntryV36 e) => e.daysAgo < 7).length;

  int get wordsThisWeek => entries
      .where((SukoonJournalEntryV36 e) => e.daysAgo < 7)
      .fold<int>(0, (int s, SukoonJournalEntryV36 e) => s + e.wordCount);

  Set<int> get _writingDays => <int>{
    for (final SukoonJournalEntryV36 e in entries) e.daysAgo,
  };

  int get writingDayCount => _writingDays.length;
  int get currentStreak => sukoonCurrentStreakV36(_writingDays);
  int get longestStreak => sukoonLongestStreakV36(_writingDays);

  /// Tag occurrence counts in first-appearance order.
  Map<String, int> get tagCounts {
    final Map<String, int> counts = <String, int>{};
    for (final SukoonJournalEntryV36 e in entries) {
      for (final String t in e.tagsAr) {
        counts[t] = (counts[t] ?? 0) + 1;
      }
    }
    return Map<String, int>.unmodifiable(counts);
  }

  int get tagOccurrenceTotal =>
      tagCounts.values.fold<int>(0, (int s, int v) => s + v);

  int get distinctTagCount => tagCounts.length;

  /// Tag shares in basis points (same key order as
  /// [tagCounts]), largest-remainder, summing to exactly
  /// 10000 whenever any tag exists.
  Map<String, int> get tagShareBasisPoints {
    final Map<String, int> counts = tagCounts;
    final List<String> keys = counts.keys.toList(growable: false);
    final List<int> shares = sukoonBasisPointSharesV36(<int>[
      for (final String k in keys) counts[k]!,
    ]);
    return Map<String, int>.unmodifiable(<String, int>{
      for (int i = 0; i < keys.length; i++) keys[i]: shares[i],
    });
  }

  /// The most-used tag; ties go to the one that appeared
  /// first, deterministically.
  String? get topTag {
    String? best;
    int bestCount = 0;
    for (final MapEntry<String, int> e in tagCounts.entries) {
      if (e.value > bestCount) {
        best = e.key;
        bestCount = e.value;
      }
    }
    return best;
  }

  List<SukoonJournalEntryV36> entriesWithTag(String tag) =>
      <SukoonJournalEntryV36>[
        for (final SukoonJournalEntryV36 e in entries)
          if (e.tagsAr.contains(tag)) e,
      ];

  SukoonJournalStateV36 copyWith({List<SukoonJournalEntryV36>? entries}) =>
      SukoonJournalStateV36(entries: entries ?? this.entries);

  List<String> get copyLines => <String>[
    'اليوميات · ${sukoonFormatIntArV36(entryCount)} مدخلات في '
        '${sukoonFormatIntArV36(writingDayCount)} أيام كتابة، وسلسلة '
        'حالية ${sukoonFormatIntArV36(currentStreak)} أيام وأطولها '
        '${sukoonFormatIntArV36(longestStreak)}',
    'الكلمات كلها ${sukoonFormatIntArV36(totalWords)} كلمة محسوبة من '
        'النص نفسه، بمتوسط ${sukoonFormatIntArV36(averageWords)} كلمة '
        'للمدخلة، وأطول مدخلة ${sukoonFormatIntArV36(longestEntry?.wordCount ?? 0)} كلمة',
    'الأسبوع ده ${sukoonFormatIntArV36(entriesThisWeek)} مدخلات '
        'بـ${sukoonFormatIntArV36(wordsThisWeek)} كلمة، والمثبتة '
        '${sukoonFormatIntArV36(pinnedCount)}',
    'الوسوم ${sukoonFormatIntArV36(distinctTagCount)} وسمًا في '
        '${sukoonFormatIntArV36(tagOccurrenceTotal)} مواضع، وأكتر وسم '
        'بيتكرر هو ${topTag ?? '—'}',
    for (final MapEntry<String, int> e in tagShareBasisPoints.entries)
      'وسم ${e.key}: ${sukoonFormatIntArV36(tagCounts[e.key] ?? 0)} مدخلات '
          '(${sukoonFormatBasisPointsArV36(e.value)} من مواضع الوسوم)',
    'وقت القراءة التقديري للكل '
        '${sukoonFormatSecondsArV36(totalEstimatedReadingSeconds)} على '
        'أساس ١٥٠ كلمة في الدقيقة — تقدير معلن مش قياس',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV36(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'entries': _jsonList(entries, (SukoonJournalEntryV36 e) => e.toJson()),
  };

  factory SukoonJournalStateV36.fromJson(Map<String, Object?> json) =>
      SukoonJournalStateV36(
        entries: _fromJsonList(json['entries'], SukoonJournalEntryV36.fromJson),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonJournalStateV36 && _listEq(other.entries, entries);

  @override
  int get hashCode => Object.hashAll(entries);
}

/// Deterministic sample: ٨ مدخلات، ٨٨ كلمة محسوبة من النصوص،
/// سلسلة كتابة ٣ أيام، و٦ وسوم حصصها مجموعها ١٠٠٠٠ نقطة
/// أساس بالضبط. Sample data, labelled as such.
SukoonJournalStateV36 sukoonJournalSampleV36() => SukoonJournalStateV36(
  entries: const <SukoonJournalEntryV36>[
    SukoonJournalEntryV36(
      id: 'j1',
      titleAr: 'صباح هادي',
      bodyAr:
          'بدأت اليوم بتركيز واضح وكتبت أهم ثلاث مهام قبل ما أفتح أي إشعارات',
      daysAgo: 0,
      tagsAr: <String>['شغل', 'تركيز'],
      pinned: true,
    ),
    SukoonJournalEntryV36(
      id: 'j2',
      titleAr: 'عشا العيلة',
      bodyAr: 'قعدنا على العشا وحكينا عن خطط الأسبوع من غير استعجال',
      daysAgo: 1,
      tagsAr: <String>['عيلة'],
    ),
    SukoonJournalEntryV36(
      id: 'j3',
      titleAr: 'مراجعة التصميم',
      bodyAr: 'خلصت مراجعة التصميم وسجلت ملاحظات صغيرة هتفرق في النسخة الجاية من المشروع',
      daysAgo: 2,
      tagsAr: <String>['شغل', 'تعلم'],
      pinned: true,
    ),
    SukoonJournalEntryV36(
      id: 'j4',
      titleAr: 'مشي المغرب',
      bodyAr: 'مشيت نص ساعة بعد المغرب وحسيت إن دماغي هديت فعلا',
      daysAgo: 4,
      tagsAr: <String>['صحة'],
    ),
    SukoonJournalEntryV36(
      id: 'j5',
      titleAr: 'فصل عن الكتابة',
      bodyAr: 'قرأت فصل قصير عن عادات الكتابة ودوّنت فكرتين أجربهم بكره الصبح',
      daysAgo: 5,
      tagsAr: <String>['تعلم', 'قراءة'],
    ),
    SukoonJournalEntryV36(
      id: 'j6',
      titleAr: 'يوم بطيء',
      bodyAr: 'يوم بطيء ومريح قضيناه في البيت من غير خطط كبيرة',
      daysAgo: 7,
      tagsAr: <String>['عيلة', 'صحة'],
    ),
    SukoonJournalEntryV36(
      id: 'j7',
      titleAr: 'اجتماع طويل',
      bodyAr:
          'اجتماع طويل لكنه طلع بقرارات واضحة ومسؤوليات موزعة على الفريق كله',
      daysAgo: 9,
      tagsAr: <String>['شغل'],
    ),
    SukoonJournalEntryV36(
      id: 'j8',
      titleAr: 'كتاب قديم',
      bodyAr: 'رجعت لكتاب قديم ولقيت تعليقاتي على الهامش أجمل من النص نفسه',
      daysAgo: 12,
      tagsAr: <String>['قراءة'],
    ),
  ],
);

/// Owns the journal mutations. Refusals are named
/// [SukoonJournalResultV36] values, never silent no-ops.
class SukoonJournalControllerV36 extends ChangeNotifier {
  SukoonJournalControllerV36([SukoonJournalStateV36? initial])
    : _state = initial ?? sukoonJournalSampleV36();

  SukoonJournalStateV36 _state;
  SukoonJournalStateV36 get state => _state;

  void _replace(SukoonJournalStateV36 next) {
    _state = next;
    notifyListeners();
  }

  SukoonJournalResultV36 _withEntry(
    String entryId,
    SukoonJournalEntryV36 Function(SukoonJournalEntryV36) change,
    SukoonJournalResultV36 done,
  ) {
    if (_state.entryById(entryId) == null) {
      return SukoonJournalResultV36.refusedUnknownEntry;
    }
    _replace(
      _state.copyWith(
        entries: <SukoonJournalEntryV36>[
          for (final SukoonJournalEntryV36 e in _state.entries)
            if (e.id == entryId) change(e) else e,
        ],
      ),
    );
    return done;
  }

  SukoonJournalResultV36 addEntry(SukoonJournalEntryV36 entry) {
    if (_state.entryById(entry.id) != null) {
      return SukoonJournalResultV36.refusedDuplicateId;
    }
    if (entry.titleAr.trim().isEmpty ||
        entry.bodyAr.trim().isEmpty ||
        entry.daysAgo < 0) {
      return SukoonJournalResultV36.refusedEmptyEntry;
    }
    _replace(
      _state.copyWith(
        entries: <SukoonJournalEntryV36>[..._state.entries, entry],
      ),
    );
    return SukoonJournalResultV36.added;
  }

  SukoonJournalResultV36 removeEntry(String entryId) {
    if (_state.entryById(entryId) == null) {
      return SukoonJournalResultV36.refusedUnknownEntry;
    }
    _replace(
      _state.copyWith(
        entries: <SukoonJournalEntryV36>[
          for (final SukoonJournalEntryV36 e in _state.entries)
            if (e.id != entryId) e,
        ],
      ),
    );
    return SukoonJournalResultV36.removed;
  }

  SukoonJournalResultV36 setPinned(String entryId, bool pinned) => _withEntry(
    entryId,
    (SukoonJournalEntryV36 e) => e.copyWith(pinned: pinned),
    pinned ? SukoonJournalResultV36.pinned : SukoonJournalResultV36.unpinned,
  );

  SukoonJournalResultV36 addTag(String entryId, String tagAr) {
    final SukoonJournalEntryV36? e = _state.entryById(entryId);
    if (e == null) return SukoonJournalResultV36.refusedUnknownEntry;
    if (tagAr.trim().isEmpty) return SukoonJournalResultV36.refusedEmptyEntry;
    if (e.tagsAr.contains(tagAr)) {
      return SukoonJournalResultV36.refusedDuplicateTag;
    }
    return _withEntry(
      entryId,
      (SukoonJournalEntryV36 x) =>
          x.copyWith(tagsAr: <String>[...x.tagsAr, tagAr]),
      SukoonJournalResultV36.tagAdded,
    );
  }

  SukoonJournalResultV36 removeTag(String entryId, String tagAr) {
    final SukoonJournalEntryV36? e = _state.entryById(entryId);
    if (e == null) return SukoonJournalResultV36.refusedUnknownEntry;
    if (!e.tagsAr.contains(tagAr)) {
      return SukoonJournalResultV36.refusedUnknownTag;
    }
    return _withEntry(
      entryId,
      (SukoonJournalEntryV36 x) => x.copyWith(
        tagsAr: <String>[
          for (final String t in x.tagsAr)
            if (t != tagAr) t,
        ],
      ),
      SukoonJournalResultV36.tagRemoved,
    );
  }

  void reset(SukoonJournalStateV36 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Ledger widgets — calm solid surfaces; island pill is the functional glass
// ---------------------------------------------------------------------------

/// Petal corner (v26/v28 mark): three generous corners, one
/// tight bottom-end corner trailing the reading direction.
BorderRadiusDirectional _petalV36(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

class _SectionRuleV36 extends StatelessWidget {
  const _SectionRuleV36({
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

/// Computed progress bar: solid track, sage fill, petal corner,
/// 86% measure for the ledger asymmetry. [fraction] is capped
/// for drawing only; labels keep the honest figure.
class _ProgressBarV36 extends StatelessWidget {
  const _ProgressBarV36({required this.fraction, required this.palette});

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
          borderRadius: _petalV36(8),
          border: Border.all(color: palette.hairline),
        ),
        child: FractionallySizedBox(
          widthFactor: fraction.clamp(0.0, 1.0),
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: _petalV36(8),
            ),
          ),
        ),
      ),
    );
  }
}

/// A 48px tap chip with a written label. Text, not icons.
class _TapChipV36 extends StatelessWidget {
  const _TapChipV36({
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
            borderRadius: _petalV36(20),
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

/// A ledger row: title, note, trailing value, optional chips.
class _LedgerRowV36 extends StatelessWidget {
  const _LedgerRowV36({
    super.key,
    required this.labelAr,
    required this.noteAr,
    required this.valueAr,
    required this.palette,
    this.chips = const <Widget>[],
    this.showHairline = true,
    this.valueAccent = false,
  });

  final String labelAr;
  final String noteAr;
  final String valueAr;
  final SukoonV28Palette palette;
  final List<Widget> chips;
  final bool showHairline;
  final bool valueAccent;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsetsDirectional.fromSTEB(2, 12, 2, 12),
      decoration: BoxDecoration(
        border: showHairline
            ? Border(bottom: BorderSide(color: palette.hairline))
            : null,
      ),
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
                          .copyWith(fontSize: 16, height: 1.8),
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
                    valueAccent ? palette.accent : palette.ink,
                  ).copyWith(fontSize: 16, height: 1.8),
                ),
              ),
            ],
          ),
          if (chips.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: chips),
          ],
        ],
      ),
    );
  }
}

/// Shared kit scaffold: solid ground, island pill with the one
/// live fact, editorial header, then the kit's ledger blocks.
class _KitScaffoldV36 extends StatelessWidget {
  const _KitScaffoldV36({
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

/// Base state plumbing shared by the three kits: own or borrow
/// the controller, rebuild on notify, dispose only if owned.
abstract class _KitStateV36<W extends StatefulWidget, C extends ChangeNotifier>
    extends State<W> {
  late final C controller;
  late final bool _owns;

  C createController();
  C? get providedController;

  @override
  void initState() {
    super.initState();
    _owns = providedController == null;
    controller = providedController ?? createController();
    controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    controller.removeListener(_onChanged);
    if (_owns) controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }
}

/// The mental-health kit as an interactive ledger: mood hero
/// in exact permille, check-in rows, breathing sessions whose
/// chips record whole cycles, and the support card with the
/// crisis disclaimer in full — not medical care, said plainly
/// on the screen itself. Pass [controller] to own the state.
class SukoonMentalHealthKitV36 extends StatefulWidget {
  const SukoonMentalHealthKitV36({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonMentalHealthControllerV36? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonMentalHealthKitV36> createState() =>
      _SukoonMentalHealthKitV36State();
}

class _SukoonMentalHealthKitV36State
    extends
        _KitStateV36<
          SukoonMentalHealthKitV36,
          SukoonMentalHealthControllerV36
        > {
  @override
  SukoonMentalHealthControllerV36 createController() =>
      SukoonMentalHealthControllerV36();

  @override
  SukoonMentalHealthControllerV36? get providedController => widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonMentalHealthStateV36 s = controller.state;
    return _KitScaffoldV36(
      palette: palette,
      islandAr:
          'مزاج ${sukoonFormatPermilleArV36(s.moodPermille)} · سلسلة '
          '${sukoonFormatIntArV36(s.currentStreak)} أيام',
      eyebrowAr: 'سكون · الإصدار ٣٦ · الصحة النفسية',
      titleAr:
          'متوسط المزاج ${sukoonFormatPermilleArV36(s.moodPermille)} من عشرة',
      ledeAr:
          'تسجيلاتك زي ما كتبتها: ${sukoonFormatIntArV36(s.checkInCount)} '
          'تسجيلات في ${sukoonFormatIntArV36(s.windowDays)} يوم، ومتوسط '
          'النوم ${sukoonFormatTenthsArV36(s.averageSleepTenths)} ساعة. '
          'ده دفتر شخصي مش رعاية طبية. بيانات تجريبية، والأزرار '
          'بتغيّر السجل فعلًا.',
      numeral: '36',
      children: <Widget>[
        SukoonHeroTileV28(
          label: 'تغطية التسجيل في ${sukoonFormatIntArV36(s.windowDays)} يوم',
          value:
              '${sukoonFormatIntArV36(s.checkInCount)} من '
              '${sukoonFormatIntArV36(s.windowDays)} '
              '(${sukoonFormatPermilleArV36(s.coveragePermille)})',
          caption:
              'ناقص ${sukoonFormatIntArV36(s.missingDays)} أيام من غير '
              'تسجيل · أيام مزاجها ٤ أو أقل: '
              '${sukoonFormatIntArV36(s.lowMoodDays)}',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV36(fraction: s.coveragePermille / 1000, palette: palette),
        const SizedBox(height: 28),
        _SectionRuleV36(
          titleAr: 'تسجيلات المزاج',
          trailingAr:
              'متوسط الطاقة ${sukoonFormatPermilleArV36(s.energyPermille)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.checkIns.length; i++)
          _LedgerRowV36(
            key: ValueKey<String>('v36-mood-${s.checkIns[i].id}'),
            labelAr: '${s.checkIns[i].dayLabelAr} — ${s.checkIns[i].noteAr}',
            noteAr:
                '${s.checkIns[i].band.labelAr} · طاقة '
                '${sukoonFormatIntArV36(s.checkIns[i].energyScore)} من ١٠ · '
                '${s.checkIns[i].sleepLabelAr}',
            valueAr:
                'مزاج ${sukoonFormatIntArV36(s.checkIns[i].moodScore)} من ١٠',
            palette: palette,
            valueAccent: s.checkIns[i].daysAgo == 0,
            showHairline: i < s.checkIns.length - 1,
            chips: <Widget>[
              _TapChipV36(
                key: ValueKey<String>('v36-mood-remove-${s.checkIns[i].id}'),
                labelAr: 'امسح التسجيل ده',
                palette: palette,
                onTap: () =>
                    _event(controller.removeCheckIn(s.checkIns[i].id).labelAr),
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV36(
          titleAr: 'جلسات التنفس',
          trailingAr:
              'اتعمل ${sukoonFormatSecondsArV36(s.completedBreathingSeconds)} '
              'من ${sukoonFormatSecondsArV36(s.plannedBreathingSeconds)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.breathingSessions.length; i++)
          _LedgerRowV36(
            key: ValueKey<String>('v36-breath-${s.breathingSessions[i].id}'),
            labelAr: s.breathingSessions[i].labelAr,
            noteAr: s.breathingSessions[i].patternLabelAr,
            valueAr:
                '${sukoonFormatIntArV36(s.breathingSessions[i].completedCycles)} '
                'من ${sukoonFormatIntArV36(s.breathingSessions[i].plannedCycles)} '
                'دورات (${sukoonFormatPermilleArV36(s.breathingSessions[i].completionPermille)})',
            palette: palette,
            valueAccent: s.breathingSessions[i].isComplete,
            showHairline: i < s.breathingSessions.length - 1,
            chips: <Widget>[
              _TapChipV36(
                key: ValueKey<String>(
                  'v36-breath-cycle-${s.breathingSessions[i].id}',
                ),
                labelAr: s.breathingSessions[i].isComplete
                    ? 'الجلسة كاملة'
                    : 'سجّل دورة كاملة',
                palette: palette,
                filled: s.breathingSessions[i].isComplete,
                onTap: () => _event(
                  controller
                      .recordBreathingCycle(s.breathingSessions[i].id)
                      .labelAr,
                ),
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV36(
          titleAr: 'الدعم وقت الأزمة',
          trailingAr: s.disclaimerAcknowledged
              ? 'التنبيه اتقرأ واتسجل'
              : 'اقرأ التنبيه الأول',
          palette: palette,
        ),
        const SizedBox(height: 8),
        Text(
          sukoonCrisisDisclaimerArV36,
          style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
        ),
        const SizedBox(height: 12),
        if (s.supportContacts.isEmpty)
          Text(
            'مفيش جهات دعم معلنة من التطبيق المضيف لسه — '
            'الكيت مش هتخترع رقم من عندها.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.supportContacts.length; i++)
          _LedgerRowV36(
            key: ValueKey<String>('v36-support-${s.supportContacts[i].id}'),
            labelAr: s.supportContacts[i].labelAr,
            noteAr: s.supportContacts[i].noteAr,
            valueAr: s.supportContacts[i].contactAr,
            palette: palette,
            showHairline: i < s.supportContacts.length - 1,
          ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: s.disclaimerAcknowledged
              ? 'التنبيه مقروء — الدفتر مش بديل عن متخصص'
              : 'قرأت التنبيه وفهمت إن ده مش علاج',
          palette: palette,
          onTap: () {
            final bool ok = controller.acknowledgeDisclaimer();
            _event(ok ? 'اتسجل إن التنبيه اتقرأ' : 'التنبيه مقروء أصلًا ومسجل');
          },
        ),
      ],
    );
  }
}

/// The habits kit as an interactive ledger: today hero in
/// exact permille, habit rows with streaks and completion,
/// chips that mark today and flip reminders, and the next
/// reminder derived from the declared minute. Pass
/// [controller] to own the state.
class SukoonHabitsKitV36 extends StatefulWidget {
  const SukoonHabitsKitV36({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonHabitsControllerV36? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonHabitsKitV36> createState() => _SukoonHabitsKitV36State();
}

class _SukoonHabitsKitV36State
    extends _KitStateV36<SukoonHabitsKitV36, SukoonHabitsControllerV36> {
  @override
  SukoonHabitsControllerV36 createController() => SukoonHabitsControllerV36();

  @override
  SukoonHabitsControllerV36? get providedController => widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonHabitsStateV36 s = controller.state;
    return _KitScaffoldV36(
      palette: palette,
      islandAr:
          'النهارده ${sukoonFormatIntArV36(s.doneTodayCount)} من '
          '${sukoonFormatIntArV36(s.habitCount)} · '
          '${sukoonFormatPermilleArV36(s.todayPermille)}',
      eyebrowAr: 'سكون · الإصدار ٣٦ · العادات',
      titleAr:
          '${sukoonFormatIntArV36(s.doneTodayCount)} عادات اتعملت النهارده '
          'من ${sukoonFormatIntArV36(s.habitCount)}',
      ledeAr:
          'إتمام ${sukoonFormatIntArV36(s.windowDays)} يوم: '
          '${sukoonFormatIntArV36(s.totalCompletions)} من '
          '${sukoonFormatIntArV36(s.totalExpected)} يوم متوقع '
          '(${sukoonFormatPermilleArV36(s.overallCompletionPermille)}). '
          'بيانات تجريبية، والأزرار بتغيّر السجل فعلًا.',
      numeral: '36',
      children: <Widget>[
        SukoonHeroTileV28(
          label: 'إتمام النهارده',
          value:
              '${sukoonFormatIntArV36(s.doneTodayCount)} من '
              '${sukoonFormatIntArV36(s.habitCount)} '
              '(${sukoonFormatPermilleArV36(s.todayPermille)})',
          caption: s.nextReminderHabit == null
              ? 'مفيش تذكير مفتوح'
              : 'التذكير الجاي: ${s.nextReminderHabit!.labelAr} '
                    '${sukoonFormatMinuteOfDayArV36(s.nextReminderHabit!.reminderMinuteOfDay)}'
                    '${s.nextReminderIsTomorrow ? ' بكره' : ''}، بعد '
                    '${sukoonFormatMinutesArV36(s.minutesUntilNextReminder ?? 0)}',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV36(fraction: s.todayPermille / 1000, palette: palette),
        const SizedBox(height: 28),
        _SectionRuleV36(
          titleAr: 'العادات',
          trailingAr:
              'أطول سلسلة حالية ${sukoonFormatIntArV36(s.bestCurrentStreak)} أيام',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.habits.length; i++)
          _LedgerRowV36(
            key: ValueKey<String>('v36-habit-${s.habits[i].id}'),
            labelAr: s.habits[i].labelAr,
            noteAr:
                '${s.habits[i].noteAr} · هدف '
                '${sukoonFormatIntArV36(s.habits[i].targetPerWeek)} أيام '
                'في الأسبوع · ${s.habits[i].reminderLabelAr}',
            valueAr:
                'سلسلة ${sukoonFormatIntArV36(s.habits[i].currentStreak)} · '
                'إتمام ${sukoonFormatPermilleArV36(s.habits[i].completionPermille(s.windowDays))}',
            palette: palette,
            valueAccent: s.habits[i].doneToday,
            showHairline: i < s.habits.length - 1,
            chips: <Widget>[
              _TapChipV36(
                key: ValueKey<String>('v36-habit-toggle-${s.habits[i].id}'),
                labelAr: s.habits[i].doneToday
                    ? 'اتعملت النهارده — شيلها'
                    : 'علّمها اتعملت النهارده',
                palette: palette,
                filled: s.habits[i].doneToday,
                onTap: () =>
                    _event(controller.toggleToday(s.habits[i].id).labelAr),
              ),
              _TapChipV36(
                key: ValueKey<String>('v36-habit-reminder-${s.habits[i].id}'),
                labelAr: s.habits[i].reminderEnabled
                    ? 'اقفل التذكير'
                    : 'افتح التذكير',
                palette: palette,
                onTap: () => _event(
                  controller
                      .setReminderEnabled(
                        s.habits[i].id,
                        !s.habits[i].reminderEnabled,
                      )
                      .labelAr,
                ),
              ),
            ],
          ),
        const SizedBox(height: 20),
        Text(
          'جدولة إشعار النظام شغل التطبيق المضيف؛ الدفتر بيحسب '
          'التذكير الجاي من الدقيقة المعلنة '
          '(${sukoonFormatMinuteOfDayArV36(s.nowMinuteOfDay)}) ومش '
          'بيدّعي إنه نبّه حد.',
          style: SukoonTypeScaleV26.caption(palette.muted)
              .copyWith(height: 1.8),
        ),
      ],
    );
  }
}

/// The journal kit as an interactive ledger: word hero derived
/// from the texts, entry rows with word counts and tags, chips
/// that pin and unpin, and tag shares in exact basis points.
/// Pass [controller] to own the state.
class SukoonJournalKitV36 extends StatefulWidget {
  const SukoonJournalKitV36({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonJournalControllerV36? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonJournalKitV36> createState() => _SukoonJournalKitV36State();
}

class _SukoonJournalKitV36State
    extends _KitStateV36<SukoonJournalKitV36, SukoonJournalControllerV36> {
  @override
  SukoonJournalControllerV36 createController() => SukoonJournalControllerV36();

  @override
  SukoonJournalControllerV36? get providedController => widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonJournalStateV36 s = controller.state;
    return _KitScaffoldV36(
      palette: palette,
      islandAr:
          '${sukoonFormatIntArV36(s.totalWords)} كلمة · سلسلة '
          '${sukoonFormatIntArV36(s.currentStreak)} أيام',
      eyebrowAr: 'سكون · الإصدار ٣٦ · اليوميات',
      titleAr:
          '${sukoonFormatIntArV36(s.entryCount)} مدخلات و'
          '${sukoonFormatIntArV36(s.totalWords)} كلمة',
      ledeAr:
          'عدد الكلمات محسوب من النص نفسه، والأسبوع ده '
          '${sukoonFormatIntArV36(s.entriesThisWeek)} مدخلات. '
          'بيانات تجريبية، والأزرار بتغيّر السجل فعلًا.',
      numeral: '36',
      children: <Widget>[
        SukoonHeroTileV28(
          label: 'كلمات الأسبوع ده',
          value:
              '${sukoonFormatIntArV36(s.wordsThisWeek)} كلمة في '
              '${sukoonFormatIntArV36(s.entriesThisWeek)} مدخلات',
          caption:
              'متوسط المدخلة ${sukoonFormatIntArV36(s.averageWords)} كلمة · '
              'المثبتة ${sukoonFormatIntArV36(s.pinnedCount)} · أطول '
              'مدخلة ${sukoonFormatIntArV36(s.longestEntry?.wordCount ?? 0)} كلمة',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV36(
          fraction: s.totalWords == 0 ? 0 : s.wordsThisWeek / s.totalWords,
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV36(
          titleAr: 'المدخلات',
          trailingAr: 'أكتر وسم بيتكرر: ${s.topTag ?? '—'}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.entries.length; i++)
          _LedgerRowV36(
            key: ValueKey<String>('v36-journal-${s.entries[i].id}'),
            labelAr: '${s.entries[i].titleAr} — ${s.entries[i].dayLabelAr}',
            noteAr:
                '${s.entries[i].bodyAr} · وسوم: '
                '${s.entries[i].tagsAr.join('، ')}',
            valueAr:
                '${sukoonFormatIntArV36(s.entries[i].wordCount)} كلمة'
                '${s.entries[i].pinned ? ' · مثبتة' : ''}',
            palette: palette,
            valueAccent: s.entries[i].pinned,
            showHairline: i < s.entries.length - 1,
            chips: <Widget>[
              _TapChipV36(
                key: ValueKey<String>('v36-journal-pin-${s.entries[i].id}'),
                labelAr: s.entries[i].pinned ? 'شيل التثبيت' : 'ثبّتها فوق',
                palette: palette,
                filled: s.entries[i].pinned,
                onTap: () => _event(
                  controller
                      .setPinned(s.entries[i].id, !s.entries[i].pinned)
                      .labelAr,
                ),
              ),
              _TapChipV36(
                key: ValueKey<String>('v36-journal-remove-${s.entries[i].id}'),
                labelAr: 'امسح المدخلة',
                palette: palette,
                onTap: () =>
                    _event(controller.removeEntry(s.entries[i].id).labelAr),
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV36(
          titleAr: 'الوسوم',
          trailingAr:
              '${sukoonFormatIntArV36(s.tagOccurrenceTotal)} مواضع وسوم',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (final MapEntry<String, int> e in s.tagShareBasisPoints.entries)
          _LedgerRowV36(
            key: ValueKey<String>('v36-tag-${e.key}'),
            labelAr: e.key,
            noteAr:
                '${sukoonFormatIntArV36(s.tagCounts[e.key] ?? 0)} مدخلات '
                'شايلة الوسم ده',
            valueAr: sukoonFormatBasisPointsArV36(e.value),
            palette: palette,
          ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: 'اكتب مدخلة تجريبية لنهارده',
          palette: palette,
          onTap: () {
            int n = s.entryCount + 1;
            while (s.entryById('ui-$n') != null) {
              n++;
            }
            final SukoonJournalResultV36 r = controller.addEntry(
              SukoonJournalEntryV36(
                id: 'ui-$n',
                titleAr: 'مدخلة من الواجهة',
                bodyAr: 'سطر تجريبي مكتوب من زر الواجهة عشان يبان في الدفتر',
                daysAgo: 0,
                tagsAr: const <String>['تجريبي'],
              ),
            );
            _event('${r.labelAr} — نص تجريبي معلن');
          },
        ),
      ],
    );
  }
}
