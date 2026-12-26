// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v39 (legacy part) — the signature home, dark,
/// recomposed as a solid editorial ledger, dark first.
///
/// Why this screen, measured not guessed. In the history ledger
/// (`tool/slop_history.json`, latest recorded run v38, 312 files)
/// this is the worst legacy home still standing:
///
///   46.125  99-signature-home-dark.png   (this file)
///   46.040  39-midnight.png
///   45.822  101-signature-wallet.png
///
/// (34-lockscreen.png at 55.776 is worse still, but it was
/// already recomposed as shot 297 in v36 without the same-name
/// replacement; that debt is not this file's to hide.)
///
/// Severity is `slop_report.severity` (higher = worse; ship gate
/// ≤ 5), measured identically on v33, v34, v35, v37 and v38
/// because the file never changed. Its four findings: 5
/// saturated hue buckets, mean saturation 0.48 on dark, gradient
/// variance 1.00 (242 coarse colours), and 24% saturated pixels
/// — a glow field, not a calm dark surface. The screenshot shows
/// why: a saturated teal wallet card with gold hairline glow,
/// two equal day cards and a weekly card in the same outline,
/// a gold-to-teal gradient slider, a star-field backdrop, and a
/// four-tab dock with a raised centre button. The content under
/// the glow is small and specific, and it all survives: «مساء
/// الهدوء، أهلًا سارة», a ٤٨٬٢٥٠ ج.م balance up ١٢٪ this month,
/// حوّل / اشحن, the agent's mail summary (٣ رسائل مهمة، اجتماع
/// بعد ساعة), the travel seed at ٧٢٪, the weekly seed growth,
/// and الرئيسية / المحفظة / الوكيل / الإعدادات.
///
/// The recomposition keeps that content and removes the field:
///
///  * Solid matte dark ground, one sage accent, the gold seed
///    as a micro-mark only, the black island pill carrying the
///    live fact (time · notifications · destination), hairlines
///    instead of the equal card stack, no gradient, no blobs,
///    no glow, no star field, no dock, no emoji icons.
///  * One hero number: the balance itself, ٤٨٬٢٥٠ ج.م, with the
///    month's growth derived from exact piasters (gain over
///    month-start), not a painted percentage. حوّل / اشحن are
///    written chips naming their amount; recording the intent
///    is this ledger's job, moving money is the host's callback
///    — the balance on screen never pretends to have moved.
///  * «يومك في سكون» as ledger rows with counts: the agent's
///    summary, the meeting, the travel seed as saved/target/
///    remaining in exact piasters (١٨٬٠٠٠ من ٢٥٬٠٠٠ = ٧٢٪ بالظبط).
///  * The weekly seed is a working slider over seven declared
///    day values, not a gradient ribbon: drag or tap picks a
///    day, and the day's value and its change since Saturday
///    are written beside it.
///  * The four dock destinations are written rows/chips; the
///    chosen one is recorded and reported to the host, which
///    owns navigation. Nothing here navigates by itself.
///
/// Honesty: every figure on the sample screen is declared
/// sample data — the owner name, the clock, the balance, the
/// mail count, the seven day values. Nothing here reads a
/// clock, a mailbox or a bank; the host passes real values in.
/// The projection is corrected by measurement, not repeated
/// from hope: v38 projected 0.8–1.8 for the sunset ledger and
/// the recorded v38 run measured 2.519 (the other solid-ledger
/// recompositions measure 2.490–2.527), so 1.8–3.0 is the
/// honest band for this one, and re-rendering under the same
/// basename `99-signature-home-dark.png` is what replaces the
/// score. Adding a new screenshot while keeping the old glow
/// field would leave 46.125 in every mean (the v36 lesson).
///
/// State/controller/widget follow the v36–v38 pattern: an
/// immutable [SukoonLegacySignatureStateV39] with JSON, a
/// [SukoonLegacySignatureControllerV39] whose refusals are
/// named values, and [SukoonLegacySignatureHomeDarkV39] whose
/// taps drive the controller. `auditInput` re-verifies the
/// chrome through `SukoonSlopAudit.check`.
library;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';

/// Version stamp for the v39 legacy recomposition.
const String sukoonLegacyV39Version = '39.0.0';

/// Solid identity colours. Sage is the one accent; gold is the
/// seed micro-mark and never carries text or a competing fill.
/// There is deliberately no teal field, gradient stop or blur
/// token here — that absence is the fix.
abstract final class SukoonLegacyV39Colors {
  /// Calm solid page ground (light).
  static const Color background = Color(0xFFF3EFE3);

  /// Calm solid page ground (dark) — matte, not a glow field.
  static const Color backgroundDark = Color(0xFF0E1712);

  /// The one sage accent (light ground).
  static const Color sage = Color(0xFF33513D);

  /// Sage lifted to a tint so accent text clears 4.5:1 on dark.
  static const Color sageOnDark = Color(0xFF9DB8A4);

  /// Gold seed. Shape only, ≤ 8px, never text.
  static const Color goldSeed = Color(0xFFC9A86A);

  /// The black island ground (functional glass surface).
  static const Color island = Color(0xFF050807);
}

/// The measured legacy facts this recomposition answers to.
/// Constants are ledger values (v38 run); the projection is a
/// range with its reasoning in the library doc, never recorded
/// as a measurement.
abstract final class SukoonLegacySignatureSlopV39 {
  /// The screenshot basename this recomposition replaces.
  /// Same basename on re-render — that is what moves the mean.
  static const String legacyFile = '99-signature-home-dark.png';

  /// Measured severity of [legacyFile] on v33–v38
  /// (byte-identical file, four findings, higher = worse).
  static const double legacySeverity = 46.125;

  /// Findings behind [legacySeverity]: 5 hue buckets, mean
  /// saturation 0.48, gradient variance 1.00 (242 coarse
  /// colours), 24% saturated pixels on dark.
  static const int legacyFindings = 4;

  /// Saturated hue buckets on the legacy render.
  static const int legacyHueBuckets = 5;

  /// Coarse colours on the legacy render (gradient variance).
  static const int legacyCoarseColors = 242;

  /// Saturated-pixel share of the legacy render, percent.
  static const int legacySaturatedPercent = 24;

  /// Equal outlined cards on the legacy screen (wallet hero
  /// plus the day/weekly stack), now one hero + ledger rows.
  static const int legacyCards = 4;

  /// Dock tabs on the legacy screen, now written destinations.
  static const int legacyDockTabs = 4;

  /// Days the weekly seed slider spans (السبت → الجمعة).
  static const int weekDays = 7;

  /// Projected severity range after recomposition. A range
  /// because only the next recorded measurement is the judge;
  /// measured solid-ledger recompositions land at 2.490–2.527,
  /// and v38's 0.8–1.8 projection undershot its own 2.519 —
  /// this band is centred where the measurements actually are.
  static const double projectedLow = 1.8;
  static const double projectedHigh = 3.0;

  /// Severity this replacement removes from its bucket sum at
  /// the projection midpoint.
  static double get projectedSumDropMid =>
      legacySeverity - (projectedLow + projectedHigh) / 2;
}

/// Arabic-Indic digits (٠١٢٣) for any value's string form.
String sukoonLegacyArabicDigitsV39(Object input) {
  const List<String> digits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  return input.toString().split('').map((String c) {
    final int? n = int.tryParse(c);
    return n == null ? c : digits[n];
  }).join();
}

/// Grouped integer with Arabic thousands separator: «٤٨٬٢٥٠».
String sukoonLegacyFormatIntArV39(int value) {
  final bool negative = value < 0;
  final String raw = value.abs().toString();
  final StringBuffer out = StringBuffer();
  for (int i = 0; i < raw.length; i++) {
    if (i > 0 && (raw.length - i) % 3 == 0) out.write('٬');
    out.write(raw[i]);
  }
  return sukoonLegacyArabicDigitsV39('${negative ? '−' : ''}$out');
}

/// Tenths as one exact decimal: 461 → «٤٦٫١», 25 → «٢٫٥».
String sukoonLegacyFormatTenthsArV39(int tenths) {
  final bool negative = tenths < 0;
  final int abs = tenths.abs();
  return '${negative ? '−' : ''}'
      '${sukoonLegacyFormatIntArV39(abs ~/ 10)}٫'
      '${sukoonLegacyArabicDigitsV39(abs % 10)}';
}

/// Piasters as written money: 4825000 → «٤٨٬٢٥٠ ج.م»,
/// 12345 → «١٢٣٫٤٥ ج.م». Exact — money is never a double here.
String sukoonLegacyMoneyArV39(int piasters) {
  final bool negative = piasters < 0;
  final int abs = piasters.abs();
  final String pounds = sukoonLegacyFormatIntArV39(abs ~/ 100);
  final int rest = abs % 100;
  final String fraction = rest == 0
      ? ''
      : '٫${sukoonLegacyArabicDigitsV39(rest.toString().padLeft(2, '0'))}';
  return '${negative ? '−' : ''}$pounds$fraction ج.م';
}

/// A 24h clock reading as 12h Arabic: (19, 5) → «٧:٠٥ مساءً»,
/// (0, 5) → «١٢:٠٥ ليلًا», (12, 0) → «١٢:٠٠ ظهرًا».
String sukoonLegacyClockArV39(int hour, int minute) {
  final int h12 = hour % 12 == 0 ? 12 : hour % 12;
  final String period = switch (hour) {
    >= 5 && < 12 => 'صباحًا',
    >= 12 && < 17 => 'ظهرًا',
    >= 17 && < 23 => 'مساءً',
    _ => 'ليلًا',
  };
  final String mm = minute.toString().padLeft(2, '0');
  return '${sukoonLegacyArabicDigitsV39(h12)}:'
      '${sukoonLegacyArabicDigitsV39(mm)} $period';
}

bool _listEq<T>(List<T> a, List<T> b) =>
    a.length == b.length &&
    <bool>[for (int i = 0; i < a.length; i++) a[i] == b[i]]
        .every((bool e) => e);

BorderRadiusDirectional _petalV39(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

/// Outcome of one signature-home mutation. Refusals are named
/// values, never silent no-ops (the v36 controller discipline).
enum SukoonLegacySignatureResultV39 {
  entrySelected,
  destinationChanged,
  walletActionRecorded,
  daySelected,
  notificationsCleared,
  refusedUnknownEntry,
  refusedDayOutOfRange,
  refusedAmountNotPositive,
  refusedAmountOverBalance,
  refusedNoNotifications,
}

extension SukoonLegacySignatureResultV39X on SukoonLegacySignatureResultV39 {
  String get labelAr => switch (this) {
    SukoonLegacySignatureResultV39.entrySelected => 'اتختار بند من سجل اليوم',
    SukoonLegacySignatureResultV39.destinationChanged =>
      'اتسجّلت الوجهة المختارة، والتنقّل عند المضيف',
    SukoonLegacySignatureResultV39.walletActionRecorded =>
      'اتسجّلت نية حركة المحفظة، والتنفيذ عند المضيف',
    SukoonLegacySignatureResultV39.daySelected => 'اتختار يوم من أسبوع البذرة',
    SukoonLegacySignatureResultV39.notificationsCleared =>
      'اتعلّمت الإشعارات كمقروءة وبقى العدد صفر',
    SukoonLegacySignatureResultV39.refusedUnknownEntry =>
      'مرفوض: البند ده مش في سجل اليوم',
    SukoonLegacySignatureResultV39.refusedDayOutOfRange =>
      'مرفوض: اليوم ده بره أيام الأسبوع السبعة',
    SukoonLegacySignatureResultV39.refusedAmountNotPositive =>
      'مرفوض: مبلغ الحركة لازم يكون أكبر من صفر',
    SukoonLegacySignatureResultV39.refusedAmountOverBalance =>
      'مرفوض: مبلغ التحويل أكبر من رصيد المحفظة',
    SukoonLegacySignatureResultV39.refusedNoNotifications =>
      'مرفوض: مفيش إشعارات غير مقروءة أصلًا',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// The four legacy dock destinations, as written choices.
/// Recording one is this ledger's job; navigating is the host's.
enum SukoonSignatureDestinationV39 { home, wallet, agent, settings }

extension SukoonSignatureDestinationV39X on SukoonSignatureDestinationV39 {
  String get labelAr => switch (this) {
    SukoonSignatureDestinationV39.home => 'الرئيسية',
    SukoonSignatureDestinationV39.wallet => 'المحفظة',
    SukoonSignatureDestinationV39.agent => 'الوكيل',
    SukoonSignatureDestinationV39.settings => 'الإعدادات',
  };
}

/// The two legacy wallet pills, as named intents with amounts.
enum SukoonSignatureWalletActionV39 { transfer, topUp }

extension SukoonSignatureWalletActionV39X on SukoonSignatureWalletActionV39 {
  String get labelAr => switch (this) {
    SukoonSignatureWalletActionV39.transfer => 'حوّل',
    SukoonSignatureWalletActionV39.topUp => 'اشحن',
  };
}

/// What one day-ledger row is. The legacy day cards survive as
/// kinds of row, not as equal outlined cards.
enum SukoonSignatureEntryKindV39 { agent, meeting, goal }

extension SukoonSignatureEntryKindV39X on SukoonSignatureEntryKindV39 {
  String get labelAr => switch (this) {
    SukoonSignatureEntryKindV39.agent => 'الوكيل',
    SukoonSignatureEntryKindV39.meeting => 'اجتماع',
    SukoonSignatureEntryKindV39.goal => 'بذرة هدف',
  };
}

/// One day-ledger row: a fact, its value, and the specific note
/// that makes it true for this screen. Values are written text
/// (already formatted by whoever owns the fact), so the row
/// never invents a number of its own. The travel-goal row's
/// value is the one exception the state derives itself, from
/// exact piasters, so the ٧٢٪ can never drift from the money.
@immutable
class SukoonSignatureEntryV39 {
  const SukoonSignatureEntryV39({
    required this.id,
    required this.kind,
    required this.label,
    required this.value,
    required this.note,
  });

  final String id;
  final SukoonSignatureEntryKindV39 kind;
  final String label;
  final String value;
  final String note;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'kind': kind.name,
    'label': label,
    'value': value,
    'note': note,
  };

  factory SukoonSignatureEntryV39.fromJson(Map<String, Object?> json) {
    SukoonSignatureEntryKindV39 kind = SukoonSignatureEntryKindV39.agent;
    for (final SukoonSignatureEntryKindV39 k
        in SukoonSignatureEntryKindV39.values) {
      if (k.name == json['kind']) kind = k;
    }
    return SukoonSignatureEntryV39(
      id: (json['id'] as String?) ?? '',
      kind: kind,
      label: (json['label'] as String?) ?? '',
      value: (json['value'] as String?) ?? '',
      note: (json['note'] as String?) ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonSignatureEntryV39 &&
      other.id == id &&
      other.kind == kind &&
      other.label == label &&
      other.value == value &&
      other.note == note;

  @override
  int get hashCode => Object.hash(id, kind, label, value, note);
}

/// Weekday names for the seed slider, Saturday first — the
/// order the legacy «هذا الأسبوع» ribbon implied, now written.
const List<String> sukoonSignatureWeekDaysArV39 = <String>[
  'السبت',
  'الأحد',
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
];

/// The signature-home ledger state: a declared owner and clock,
/// the wallet in exact piasters with the month's gain, the
/// travel seed as saved/target piasters, seven declared weekly
/// seed values with the picked day, the day rows, and the
/// chosen destination. Nothing here reads a real clock, mailbox
/// or bank — the host passes facts in, and the sample
/// ([sukoonLegacySignatureSampleV39]) is labelled sample on
/// screen. Percentages are derived from the piasters, never
/// stored beside them where they could disagree.
@immutable
class SukoonLegacySignatureStateV39 {
  SukoonLegacySignatureStateV39({
    required this.ownerName,
    required this.hour,
    required this.minute,
    this.notificationCount = 0,
    required this.balancePiasters,
    required this.monthGainPiasters,
    required this.travelSavedPiasters,
    required this.travelTargetPiasters,
    required List<int> weeklySeedPoints,
    this.selectedDayIndex = 6,
    required List<SukoonSignatureEntryV39> entries,
    this.selectedEntryId,
    this.destination = SukoonSignatureDestinationV39.home,
    this.walletActionAmountPiasters = 50000,
    this.lastWalletAction,
  }) : weeklySeedPoints = List<int>.unmodifiable(weeklySeedPoints),
       entries = List<SukoonSignatureEntryV39>.unmodifiable(entries) {
    if (ownerName.isEmpty) {
      throw ArgumentError('ownerName must not be empty');
    }
    if (hour < 0 || hour > 23) {
      throw ArgumentError.value(hour, 'hour', '0..23');
    }
    if (minute < 0 || minute > 59) {
      throw ArgumentError.value(minute, 'minute', '0..59');
    }
    if (notificationCount < 0) {
      throw ArgumentError.value(notificationCount, 'notificationCount', '≥ 0');
    }
    if (balancePiasters < 0) {
      throw ArgumentError.value(balancePiasters, 'balancePiasters', '≥ 0');
    }
    if (balancePiasters - monthGainPiasters <= 0) {
      throw ArgumentError(
        'monthGainPiasters must leave a positive month-start balance',
      );
    }
    if (travelSavedPiasters < 0) {
      throw ArgumentError.value(
        travelSavedPiasters,
        'travelSavedPiasters',
        '≥ 0',
      );
    }
    if (travelTargetPiasters <= 0) {
      throw ArgumentError.value(
        travelTargetPiasters,
        'travelTargetPiasters',
        '> 0',
      );
    }
    if (weeklySeedPoints.length != SukoonLegacySignatureSlopV39.weekDays) {
      throw ArgumentError(
        'weeklySeedPoints needs exactly '
        '${SukoonLegacySignatureSlopV39.weekDays} day values',
      );
    }
    for (final int p in weeklySeedPoints) {
      if (p < 0 || p > 100) {
        throw ArgumentError.value(p, 'weeklySeedPoints', '0..100 points');
      }
    }
    if (selectedDayIndex < 0 ||
        selectedDayIndex >= SukoonLegacySignatureSlopV39.weekDays) {
      throw ArgumentError.value(selectedDayIndex, 'selectedDayIndex', '0..6');
    }
    if (walletActionAmountPiasters <= 0) {
      throw ArgumentError.value(
        walletActionAmountPiasters,
        'walletActionAmountPiasters',
        '> 0',
      );
    }
    if (entries.isEmpty) {
      throw ArgumentError('entries must not be empty');
    }
    final Set<String> seen = <String>{};
    for (final SukoonSignatureEntryV39 e in entries) {
      if (e.id.isEmpty || e.label.isEmpty || e.value.isEmpty) {
        throw ArgumentError('entry ${e.id} needs id, label and value');
      }
      if (!seen.add(e.id)) {
        throw ArgumentError('duplicate entry ${e.id}');
      }
    }
    if (selectedEntryId != null && !seen.contains(selectedEntryId)) {
      throw ArgumentError('unknown selected entry $selectedEntryId');
    }
  }

  /// Declared sample data (see [sukoonLegacySignatureSampleV39]).
  factory SukoonLegacySignatureStateV39.demo() =>
      sukoonLegacySignatureSampleV39();

  /// Who the home greets. Sample «سارة» in the demo — the
  /// legacy screen's own name, kept as declared sample.
  final String ownerName;

  /// Declared clock reading, 24h. The host passes the real one.
  final int hour;
  final int minute;

  /// Unread notifications behind the legacy bell.
  final int notificationCount;

  /// Wallet balance, exact piasters. The one hero number.
  final int balancePiasters;

  /// This month's gain, exact piasters (may be negative).
  /// Month-start and the growth percent derive from it.
  final int monthGainPiasters;

  /// Travel seed: saved and target, exact piasters.
  final int travelSavedPiasters;
  final int travelTargetPiasters;

  /// Seven declared seed values, Saturday → Friday, 0..100
  /// points. The slider picks among them; it paints no ribbon.
  final List<int> weeklySeedPoints;

  /// Picked day, 0 (السبت) .. 6 (الجمعة).
  final int selectedDayIndex;

  /// Day rows, in ledger order. Never empty.
  final List<SukoonSignatureEntryV39> entries;

  /// Id of the selected row, or null before any pick.
  final String? selectedEntryId;

  /// Chosen destination — the legacy dock's selected tab,
  /// recorded here and navigated by the host.
  final SukoonSignatureDestinationV39 destination;

  /// Amount the حوّل / اشحن chips name, exact piasters.
  final int walletActionAmountPiasters;

  /// Last recorded wallet intent, or null before any tap.
  /// Recording never moves [balancePiasters] — the host does.
  final SukoonSignatureWalletActionV39? lastWalletAction;

  String get timeAr => sukoonLegacyClockArV39(hour, minute);

  /// Greeting from the declared hour: the legacy «مساء الهدوء»
  /// in the evening, and honest other hours instead of a
  /// frozen one.
  String get greetingAr => switch (hour) {
    >= 5 && < 12 => 'صباح الهدوء',
    >= 12 && < 17 => 'نهار الهدوء',
    >= 17 && < 23 => 'مساء الهدوء',
    _ => 'ليل الهدوء',
  };

  /// Balance at month start, exact piasters.
  int get monthStartPiasters => balancePiasters - monthGainPiasters;

  /// Month growth in tenths of a percent, derived from the
  /// piasters: the sample's ٥٬١٧٠ gain on a ٤٣٬٠٨٠ start is
  /// ١٢٫٠٪ — the legacy «نمت بذرتك ١٢٪», now checkable.
  int get monthGrowthTenthsPercent =>
      (monthGainPiasters * 1000 / monthStartPiasters).round();

  String get balanceAr => sukoonLegacyMoneyArV39(balancePiasters);
  String get monthGainAr => sukoonLegacyMoneyArV39(monthGainPiasters);

  /// Travel seed completion, whole percent from piasters:
  /// ١٨٬٠٠٠ من ٢٥٬٠٠٠ is exactly ٧٢, the legacy figure.
  int get travelPercent =>
      (travelSavedPiasters * 100 / travelTargetPiasters).round();

  /// What the travel seed still needs; zero once it is full,
  /// never a negative debt invented by subtraction.
  int get travelRemainingPiasters => travelTargetPiasters > travelSavedPiasters
      ? travelTargetPiasters - travelSavedPiasters
      : 0;

  bool get travelComplete => travelSavedPiasters >= travelTargetPiasters;

  String get selectedDayAr => sukoonSignatureWeekDaysArV39[selectedDayIndex];
  int get selectedDayPoints => weeklySeedPoints[selectedDayIndex];

  /// Picked day's change since Saturday, in points (signed).
  int get selectedDayDeltaPoints => selectedDayPoints - weeklySeedPoints.first;

  int get weekStartPoints => weeklySeedPoints.first;
  int get weekEndPoints => weeklySeedPoints.last;
  int get weekDeltaPoints => weekEndPoints - weekStartPoints;

  /// Best day of the week, first one wins ties — stated so a
  /// flat week names السبت, not a pretend peak.
  int get bestDayIndex {
    int best = 0;
    for (int i = 1; i < weeklySeedPoints.length; i++) {
      if (weeklySeedPoints[i] > weeklySeedPoints[best]) best = i;
    }
    return best;
  }

  SukoonSignatureEntryV39? get selectedEntry {
    for (final SukoonSignatureEntryV39 e in entries) {
      if (e.id == selectedEntryId) return e;
    }
    return null;
  }

  SukoonLegacySignatureStateV39 copyWith({
    String? ownerName,
    int? hour,
    int? minute,
    int? notificationCount,
    int? balancePiasters,
    int? monthGainPiasters,
    int? travelSavedPiasters,
    int? travelTargetPiasters,
    List<int>? weeklySeedPoints,
    int? selectedDayIndex,
    List<SukoonSignatureEntryV39>? entries,
    String? selectedEntryId,
    bool clearSelection = false,
    SukoonSignatureDestinationV39? destination,
    int? walletActionAmountPiasters,
    SukoonSignatureWalletActionV39? lastWalletAction,
  }) => SukoonLegacySignatureStateV39(
    ownerName: ownerName ?? this.ownerName,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    notificationCount: notificationCount ?? this.notificationCount,
    balancePiasters: balancePiasters ?? this.balancePiasters,
    monthGainPiasters: monthGainPiasters ?? this.monthGainPiasters,
    travelSavedPiasters: travelSavedPiasters ?? this.travelSavedPiasters,
    travelTargetPiasters: travelTargetPiasters ?? this.travelTargetPiasters,
    weeklySeedPoints: weeklySeedPoints ?? this.weeklySeedPoints,
    selectedDayIndex: selectedDayIndex ?? this.selectedDayIndex,
    entries: entries ?? this.entries,
    selectedEntryId: clearSelection
        ? null
        : (selectedEntryId ?? this.selectedEntryId),
    destination: destination ?? this.destination,
    walletActionAmountPiasters:
        walletActionAmountPiasters ?? this.walletActionAmountPiasters,
    lastWalletAction: lastWalletAction ?? this.lastWalletAction,
  );

  /// Every written chrome line, for copy audits. Sample figures
  /// are in here because they are written on screen; their
  /// sample status is written beside them, in the same lines.
  List<String> get copyLines {
    final SukoonSignatureEntryV39? sel = selectedEntry;
    final SukoonSignatureWalletActionV39? act = lastWalletAction;
    return <String>[
      'الرئيسية المميزة الداكنة · إعادة تكوين '
          '${SukoonLegacySignatureSlopV39.legacyFile}',
      '$greetingAr، أهلًا $ownerName',
      'الوقت $timeAr — وقت عيّنة معلن، المضيف يمرر الحقيقي',
      'رصيد المحفظة $balanceAr، رقم عيّنة معلن',
      'نمت بذرتك ${sukoonLegacyFormatTenthsArV39(monthGrowthTenthsPercent)}٪ '
          'هذا الشهر: كسب $monthGainAr على بداية '
          '${sukoonLegacyMoneyArV39(monthStartPiasters)}',
      'حوّل ${sukoonLegacyMoneyArV39(walletActionAmountPiasters)}',
      'اشحن ${sukoonLegacyMoneyArV39(walletActionAmountPiasters)}',
      act == null
          ? 'مفيش حركة محفظة متسجّلة لسه — اختر حوّل أو اشحن'
          : 'آخر نية متسجّلة: ${act.labelAr} '
                '${sukoonLegacyMoneyArV39(walletActionAmountPiasters)}، '
                'والتنفيذ عند المضيف',
      'إشعارات غير مقروءة: '
          '${sukoonLegacyFormatIntArV39(notificationCount)}',
      'يومك في سكون: ${sukoonLegacyFormatIntArV39(entries.length)} بنود',
      for (final SukoonSignatureEntryV39 e in entries)
        '${e.kind.labelAr} · ${e.label} · ${e.value} · ${e.note}',
      'بذرة الرحلة: ${sukoonLegacyMoneyArV39(travelSavedPiasters)} من '
          '${sukoonLegacyMoneyArV39(travelTargetPiasters)} = '
          '${sukoonLegacyFormatIntArV39(travelPercent)}٪، والباقي '
          '${sukoonLegacyMoneyArV39(travelRemainingPiasters)}',
      sel == null
          ? 'مفيش بند مختار لسه — اختر واحد من سجل اليوم'
          : 'المختار: ${sel.label} (${sel.value})',
      'نموّ بذرة هذا الأسبوع: من '
          '${sukoonLegacyFormatIntArV39(weekStartPoints)} نقطة السبت إلى '
          '${sukoonLegacyFormatIntArV39(weekEndPoints)} الجمعة، '
          'فرق ${sukoonLegacyFormatIntArV39(weekDeltaPoints)} نقطة — '
          'قيم عيّنة معلنة',
      'اليوم المختار: $selectedDayAr، '
          '${sukoonLegacyFormatIntArV39(selectedDayPoints)} نقطة، '
          'فرقه عن السبت '
          '${sukoonLegacyFormatIntArV39(selectedDayDeltaPoints)} نقطة',
      'أفضل يوم: ${sukoonSignatureWeekDaysArV39[bestDayIndex]}، '
          '${sukoonLegacyFormatIntArV39(weeklySeedPoints[bestDayIndex])} نقطة',
      'الوجهات: ${SukoonSignatureDestinationV39.values.map((SukoonSignatureDestinationV39 d) => d.labelAr).join('، ')}',
      'الوجهة المختارة: ${destination.labelAr}، والتنقّل عند المضيف',
      'درجة السلوب المقاسة قبل / المتوقعة بعد: '
          '${sukoonLegacyFormatTenthsArV39(461)} ← '
          '${sukoonLegacyFormatTenthsArV39(18)}–'
          '${sukoonLegacyFormatTenthsArV39(30)}، لأن حقل توهج '
          'و${sukoonLegacyFormatIntArV39(SukoonLegacySignatureSlopV39.legacyCards)} '
          'بطاقات متساوية بقوا سجلًا صلبًا واحدًا',
    ];
  }

  /// This screen as layout numbers + chrome copy for
  /// `SukoonSlopAudit.check`: solid ground (zero gradients,
  /// zero shadows, zero decorative glass — the island pill is
  /// the one functional-glass surface), one accent (sage; the
  /// gold seed is the exempt micro-accent), varied 4px-grid
  /// spacing, one hero tile with no equal card siblings (rows
  /// are a ledger, not a card stack), two radii, full type
  /// scale, nothing centred, flat nesting, line-height 1.8,
  /// tap targets ≥ 48, no Arabic letter-spacing.
  SukoonSlopAuditInput get auditInput => SukoonSlopAuditInput(
    copyLines: copyLines,
    spacings: const <double>[20, 24, 12, 28, 8, 20],
    cardHeights: const <double>[96],
    radii: const <double>[30, 20],
    typeSizes: SukoonTypeScaleV26.sizes,
    centeredBlocks: 0,
    totalBlocks: 7,
    gradientCount: 0,
    shadowCount: 0,
    purpleGradientCount: 0,
    gradientTextCount: 0,
    decorativeGlassCount: 0,
    functionalGlassCount: 1,
    accentCount: 1,
    nestedCardDepth: 1,
    hasTypePairing: true,
    missingStatesCount: 0,
    decorativeImageCount: 0,
    contrastFailures: 0,
    minTapTarget: 48,
    hasHorizontalOverflow: false,
    arabicLetterSpaced: false,
    bodyLineHeight: 1.8,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'ownerName': ownerName,
    'hour': hour,
    'minute': minute,
    'notificationCount': notificationCount,
    'balancePiasters': balancePiasters,
    'monthGainPiasters': monthGainPiasters,
    'travelSavedPiasters': travelSavedPiasters,
    'travelTargetPiasters': travelTargetPiasters,
    'weeklySeedPoints': weeklySeedPoints,
    'selectedDayIndex': selectedDayIndex,
    'entries': <Map<String, Object?>>[
      for (final SukoonSignatureEntryV39 e in entries) e.toJson(),
    ],
    'selectedEntryId': selectedEntryId,
    'destination': destination.name,
    'walletActionAmountPiasters': walletActionAmountPiasters,
    'lastWalletAction': lastWalletAction?.name,
  };

  factory SukoonLegacySignatureStateV39.fromJson(Map<String, Object?> json) {
    SukoonSignatureDestinationV39 destination =
        SukoonSignatureDestinationV39.home;
    for (final SukoonSignatureDestinationV39 d
        in SukoonSignatureDestinationV39.values) {
      if (d.name == json['destination']) destination = d;
    }
    SukoonSignatureWalletActionV39? lastWalletAction;
    for (final SukoonSignatureWalletActionV39 a
        in SukoonSignatureWalletActionV39.values) {
      if (a.name == json['lastWalletAction']) lastWalletAction = a;
    }
    return SukoonLegacySignatureStateV39(
      ownerName: (json['ownerName'] as String?) ?? 'سارة',
      hour: (json['hour'] as num?)?.toInt() ?? 19,
      minute: (json['minute'] as num?)?.toInt() ?? 5,
      notificationCount: (json['notificationCount'] as num?)?.toInt() ?? 0,
      balancePiasters: (json['balancePiasters'] as num?)?.toInt() ?? 4825000,
      monthGainPiasters: (json['monthGainPiasters'] as num?)?.toInt() ?? 517000,
      travelSavedPiasters:
          (json['travelSavedPiasters'] as num?)?.toInt() ?? 1800000,
      travelTargetPiasters:
          (json['travelTargetPiasters'] as num?)?.toInt() ?? 2500000,
      weeklySeedPoints: <int>[
        for (final Object? p
            in (json['weeklySeedPoints'] as List<Object?>?) ??
                const <Object?>[])
          (p! as num).toInt(),
      ],
      selectedDayIndex: (json['selectedDayIndex'] as num?)?.toInt() ?? 6,
      entries: <SukoonSignatureEntryV39>[
        for (final Object? e
            in (json['entries'] as List<Object?>?) ?? const <Object?>[])
          SukoonSignatureEntryV39.fromJson(e! as Map<String, Object?>),
      ],
      selectedEntryId: json['selectedEntryId'] as String?,
      destination: destination,
      walletActionAmountPiasters:
          (json['walletActionAmountPiasters'] as num?)?.toInt() ?? 50000,
      lastWalletAction: lastWalletAction,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonLegacySignatureStateV39 &&
      other.ownerName == ownerName &&
      other.hour == hour &&
      other.minute == minute &&
      other.notificationCount == notificationCount &&
      other.balancePiasters == balancePiasters &&
      other.monthGainPiasters == monthGainPiasters &&
      other.travelSavedPiasters == travelSavedPiasters &&
      other.travelTargetPiasters == travelTargetPiasters &&
      _listEq(other.weeklySeedPoints, weeklySeedPoints) &&
      other.selectedDayIndex == selectedDayIndex &&
      _listEq(other.entries, entries) &&
      other.selectedEntryId == selectedEntryId &&
      other.destination == destination &&
      other.walletActionAmountPiasters == walletActionAmountPiasters &&
      other.lastWalletAction == lastWalletAction;

  @override
  int get hashCode => Object.hash(
    ownerName,
    hour,
    minute,
    notificationCount,
    balancePiasters,
    monthGainPiasters,
    travelSavedPiasters,
    travelTargetPiasters,
    Object.hashAll(weeklySeedPoints),
    selectedDayIndex,
    Object.hashAll(entries),
    selectedEntryId,
    destination,
    walletActionAmountPiasters,
    lastWalletAction,
  );
}

/// Deterministic sample: «مساء الهدوء، أهلًا سارة» at a declared
/// ٧:٠٥ مساءً, the legacy ٤٨٬٢٥٠ ج.م balance with a ٥٬١٧٠ gain
/// deriving its ١٢٫٠٪, ٣ unread notifications behind the bell,
/// the agent's mail summary and the meeting as day rows, the
/// travel seed at exactly ١٨٬٠٠٠/٢٥٬٠٠٠ = ٧٢٪, seven declared
/// weekly seed values ending on الجمعة, and الرئيسية chosen.
/// Sample data, labelled as such on screen; the arithmetic
/// between the figures is real.
SukoonLegacySignatureStateV39 sukoonLegacySignatureSampleV39() =>
    SukoonLegacySignatureStateV39(
      ownerName: 'سارة',
      hour: 19,
      minute: 5,
      notificationCount: 3,
      balancePiasters: 4825000,
      monthGainPiasters: 517000,
      travelSavedPiasters: 1800000,
      travelTargetPiasters: 2500000,
      weeklySeedPoints: const <int>[42, 48, 45, 57, 63, 71, 78],
      selectedDayIndex: 6,
      selectedEntryId: 'agent-mail',
      entries: const <SukoonSignatureEntryV39>[
        SukoonSignatureEntryV39(
          id: 'agent-mail',
          kind: SukoonSignatureEntryKindV39.agent,
          label: 'الوكيل لخّص بريدك',
          value: '٣ مهمة',
          note:
              '٣ رسائل مهمة من أصل بريد اليوم، والملخص جاهز '
              'عند الوكيل — عدد عيّنة معلن',
        ),
        SukoonSignatureEntryV39(
          id: 'meeting-hour',
          kind: SukoonSignatureEntryKindV39.meeting,
          label: 'اجتماعك بعد ساعة',
          value: '٨:٠٥ مساءً',
          note:
              'اجتماع ٤٥ دقيقة، جدول أعماله بندين: المحفظة '
              'وبذرة الرحلة',
        ),
        SukoonSignatureEntryV39(
          id: 'travel-seed',
          kind: SukoonSignatureEntryKindV39.goal,
          label: 'هدف السفر يقترب',
          value: '٧٢٪',
          note:
              'من بذرة الرحلة نمت: ١٨٬٠٠٠ من ٢٥٬٠٠٠ ج.م، '
              'والباقي ٧٬٠٠٠ ج.م',
        ),
      ],
    );

/// Owns the signature-home mutations. Refusals are named
/// [SukoonLegacySignatureResultV39] values, never silent
/// no-ops. Recording a wallet intent or a destination never
/// moves money or navigates — those are the host's callbacks.
class SukoonLegacySignatureControllerV39 extends ChangeNotifier {
  SukoonLegacySignatureControllerV39([SukoonLegacySignatureStateV39? initial])
    : _state = initial ?? sukoonLegacySignatureSampleV39();

  SukoonLegacySignatureStateV39 _state;
  SukoonLegacySignatureStateV39 get state => _state;

  void _replace(SukoonLegacySignatureStateV39 next) {
    _state = next;
    notifyListeners();
  }

  /// Selects the day row [id]. Unknown ids refuse — the ledger
  /// is the catalogue of rows this screen can show.
  SukoonLegacySignatureResultV39 selectEntry(String id) {
    final bool known = _state.entries.any(
      (SukoonSignatureEntryV39 e) => e.id == id,
    );
    if (!known) return SukoonLegacySignatureResultV39.refusedUnknownEntry;
    _replace(_state.copyWith(selectedEntryId: id));
    return SukoonLegacySignatureResultV39.entrySelected;
  }

  /// Records [destination] as the chosen tab. This screen does
  /// not navigate — the widget reports the choice through
  /// `onDestinationChanged` and the host owns the route.
  SukoonLegacySignatureResultV39 selectDestination(
    SukoonSignatureDestinationV39 destination,
  ) {
    _replace(_state.copyWith(destination: destination));
    return SukoonLegacySignatureResultV39.destinationChanged;
  }

  /// Records a حوّل / اشحن intent of [amountPiasters] (the
  /// chips' declared amount by default). A non-positive amount
  /// refuses, and a transfer over the balance refuses — the
  /// ledger will not record an intent the wallet cannot cover.
  /// The balance itself is untouched: executing is the host's.
  SukoonLegacySignatureResultV39 recordWalletAction(
    SukoonSignatureWalletActionV39 action, {
    int? amountPiasters,
  }) {
    final int amount = amountPiasters ?? _state.walletActionAmountPiasters;
    if (amount <= 0) {
      return SukoonLegacySignatureResultV39.refusedAmountNotPositive;
    }
    if (action == SukoonSignatureWalletActionV39.transfer &&
        amount > _state.balancePiasters) {
      return SukoonLegacySignatureResultV39.refusedAmountOverBalance;
    }
    _replace(
      _state.copyWith(
        walletActionAmountPiasters: amount,
        lastWalletAction: action,
      ),
    );
    return SukoonLegacySignatureResultV39.walletActionRecorded;
  }

  /// Picks weekly-seed day [index] (0 السبت .. 6 الجمعة).
  /// Out-of-range days refuse instead of clamping silently;
  /// clamping is only the slider gesture's own arithmetic.
  SukoonLegacySignatureResultV39 selectDay(int index) {
    if (index < 0 || index >= SukoonLegacySignatureSlopV39.weekDays) {
      return SukoonLegacySignatureResultV39.refusedDayOutOfRange;
    }
    _replace(_state.copyWith(selectedDayIndex: index));
    return SukoonLegacySignatureResultV39.daySelected;
  }

  /// Marks every notification read. At zero it refuses, so a
  /// second tap says so instead of pretending to clear again.
  SukoonLegacySignatureResultV39 markNotificationsRead() {
    if (_state.notificationCount == 0) {
      return SukoonLegacySignatureResultV39.refusedNoNotifications;
    }
    _replace(_state.copyWith(notificationCount: 0));
    return SukoonLegacySignatureResultV39.notificationsCleared;
  }

  void reset(SukoonLegacySignatureStateV39 next) => _replace(next);
}

/// A 48px tap chip with a written label. Text, not an icon —
/// the legacy pills and dock are words now.
class _TextChipV39 extends StatelessWidget {
  const _TextChipV39({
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
      selected: filled,
      label: labelAr,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: filled ? palette.buttonBackground : palette.surface,
            borderRadius: _petalV39(20),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.title(
                    filled
                        ? palette.buttonForeground
                        : (onTap == null ? palette.muted : palette.ink),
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

class _SectionRuleV39 extends StatelessWidget {
  const _SectionRuleV39({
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
        Flexible(
          flex: 2,
          child: Text(titleAr, style: SukoonTypeScaleV26.title(palette.ink)),
        ),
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

/// One tappable ledger row: folio index, kind eyebrow, label,
/// note, value at the far edge, seed mark when selected.
/// Rows replace the legacy equal day cards.
class _LedgerTapRowV39 extends StatelessWidget {
  const _LedgerTapRowV39({
    super.key,
    required this.index,
    required this.eyebrowAr,
    required this.labelAr,
    required this.noteAr,
    required this.valueAr,
    required this.selected,
    required this.palette,
    required this.onTap,
    this.showHairline = true,
  });

  final String index;
  final String eyebrowAr;
  final String labelAr;
  final String noteAr;
  final String valueAr;
  final bool selected;
  final SukoonV28Palette palette;
  final VoidCallback onTap;
  final bool showHairline;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$labelAr $valueAr',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: selected ? palette.surface : palette.background,
            border: BorderDirectional(
              bottom: showHairline
                  ? BorderSide(color: palette.hairline)
                  : BorderSide.none,
              start: BorderSide(
                color: selected ? palette.accent : palette.background,
                width: 2,
              ),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: 32,
                child: Text(
                  index,
                  style: SukoonTypeScaleV26.caption(palette.accent)
                      .copyWith(height: 1.8, fontWeight: FontWeight.w800),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        if (selected) ...<Widget>[
                          SukoonSeedMarkV26(size: 6, color: palette.seed),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            eyebrowAr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SukoonTypeScaleV26.eyebrow(palette.accent),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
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
                  style: SukoonTypeScaleV26.ledgerValue(palette.ink)
                      .copyWith(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The weekly seed slider: a solid sage fill on a hairline
/// track with the gold seed as the thumb — no gradient ribbon.
/// Tap or drag picks the nearest of the seven declared days;
/// Saturday sits at the reading start (right in RTL).
class _WeekSeedSliderV39 extends StatelessWidget {
  const _WeekSeedSliderV39({
    super.key,
    required this.state,
    required this.palette,
    required this.onDay,
  });

  final SukoonLegacySignatureStateV39 state;
  final SukoonV28Palette palette;
  final ValueChanged<int> onDay;

  void _pick(Offset local, double width, bool rtl) {
    if (width <= 0) return;
    final double fraction = (rtl ? 1 - local.dx / width : local.dx / width)
        .clamp(0.0, 1.0);
    final int day = (fraction * (SukoonLegacySignatureSlopV39.weekDays - 1))
        .round();
    onDay(day);
  }

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double fraction =
        state.selectedDayIndex / (SukoonLegacySignatureSlopV39.weekDays - 1);
    return Semantics(
      slider: true,
      label:
          'نموّ بذرة هذا الأسبوع، اليوم المختار ${state.selectedDayAr}، '
          '${sukoonLegacyFormatIntArV39(state.selectedDayPoints)} نقطة',
      value: state.selectedDayAr,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails d) => _pick(d.localPosition, width, rtl),
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                _pick(d.localPosition, width, rtl),
            child: SizedBox(
              height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Container(height: 2, color: palette.hairline),
                  PositionedDirectional(
                    start: 0,
                    child: Container(
                      height: 2,
                      width: width * fraction,
                      color: palette.accent,
                    ),
                  ),
                  for (
                    int i = 0;
                    i < SukoonLegacySignatureSlopV39.weekDays;
                    i++
                  )
                    PositionedDirectional(
                      start:
                          (width - 4) *
                          i /
                          (SukoonLegacySignatureSlopV39.weekDays - 1),
                      child: Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: i <= state.selectedDayIndex
                              ? palette.accent
                              : palette.hairline,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  PositionedDirectional(
                    start: (width - 16) * fraction,
                    child: SukoonSeedMarkV26(size: 16, color: palette.seed),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The recomposed legacy signature home, dark: black island
/// with the live fact, editorial header, one hero number (the
/// balance in exact piasters), حوّل / اشحن chips naming their
/// amount, «يومك في سكون» as tappable ledger rows, the weekly
/// seed as a working seven-day slider, the four dock
/// destinations as written chips, one primary action naming
/// the chosen destination, and the measured before → projected
/// audit line. Dark by default (the legacy screen was dark;
/// re-render `99-signature-home-dark.png` from the dark
/// variant), light with [dark] false. Pass [controller] to own
/// the state; [onWalletAction] receives the recorded intent
/// and its amount, [onDestinationChanged] the chosen
/// destination — executing and navigating are the host's jobs.
class SukoonLegacySignatureHomeDarkV39 extends StatefulWidget {
  const SukoonLegacySignatureHomeDarkV39({
    super.key,
    this.controller,
    this.dark = true,
    this.onWalletAction,
    this.onDestinationChanged,
    this.onEventAr,
  });

  final SukoonLegacySignatureControllerV39? controller;
  final bool dark;
  final void Function(
    SukoonSignatureWalletActionV39 action,
    int amountPiasters,
  )?
  onWalletAction;
  final ValueChanged<SukoonSignatureDestinationV39>? onDestinationChanged;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonLegacySignatureHomeDarkV39> createState() =>
      _SukoonLegacySignatureHomeDarkV39State();
}

class _SukoonLegacySignatureHomeDarkV39State
    extends State<SukoonLegacySignatureHomeDarkV39> {
  late final SukoonLegacySignatureControllerV39 _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SukoonLegacySignatureControllerV39();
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

  void _event(SukoonLegacySignatureResultV39 result) =>
      widget.onEventAr?.call(result.labelAr);

  void _wallet(SukoonSignatureWalletActionV39 action) {
    final SukoonLegacySignatureResultV39 result = _controller
        .recordWalletAction(action);
    _event(result);
    if (!result.isRefusal) {
      widget.onWalletAction?.call(
        action,
        _controller.state.walletActionAmountPiasters,
      );
    }
  }

  void _destination(SukoonSignatureDestinationV39 destination) {
    _event(_controller.selectDestination(destination));
    widget.onDestinationChanged?.call(destination);
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonLegacySignatureStateV39 s = _controller.state;
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            SukoonIslandPillV28(
              textAr:
                  '${s.timeAr} · '
                  '${sukoonLegacyFormatIntArV39(s.notificationCount)} '
                  'إشعارات · ${s.destination.labelAr}',
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonEditorialHeaderV28(
              eyebrow:
                  'الرئيسية المميزة الداكنة · إعادة تكوين '
                  '${SukoonLegacySignatureSlopV39.legacyFile}',
              title: '${s.greetingAr}، أهلًا ${s.ownerName}',
              lede:
                  'القديمة كانت حقل توهج أخضر مزرق وبطاقات '
                  'متساوية وشريطًا متدرجًا ورصيفًا بأربعة '
                  'تبويبات. هنا الرصيد رقم واحد في دفتر صلب، '
                  'واليوم سطور مكتوبة بأعدادها، والبذرة منزلق '
                  'يشتغل فعلًا. بيانات عيّنة معلنة، والأزرار '
                  'بتغيّر السجل فعلًا.',
              numeral: '39',
              palette: palette,
            ),
            const SizedBox(height: 24),
            // The one hero number: the balance, exact piasters.
            SukoonHeroTileV28(
              label:
                  'رصيد المحفظة · نمت بذرتك '
                  '${sukoonLegacyFormatTenthsArV39(s.monthGrowthTenthsPercent)}٪ '
                  'هذا الشهر',
              value: s.balanceAr,
              caption:
                  'كسب ${s.monthGainAr} على بداية شهر '
                  '${sukoonLegacyMoneyArV39(s.monthStartPiasters)} — '
                  'أرقام عيّنة معلنة، المضيف يمرر الحقيقي',
              palette: palette,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                for (final SukoonSignatureWalletActionV39 a
                    in SukoonSignatureWalletActionV39.values)
                  _TextChipV39(
                    key: ValueKey<String>('v39-signature-wallet-${a.name}'),
                    labelAr:
                        '${a.labelAr} '
                        '${sukoonLegacyMoneyArV39(s.walletActionAmountPiasters)}',
                    palette: palette,
                    filled: s.lastWalletAction == a,
                    onTap: () => _wallet(a),
                  ),
                _TextChipV39(
                  key: const ValueKey<String>('v39-signature-notifications'),
                  labelAr: s.notificationCount == 0
                      ? 'مفيش إشعارات غير مقروءة'
                      : 'علّم الإشعارات كمقروءة '
                            '(${sukoonLegacyFormatIntArV39(s.notificationCount)})',
                  palette: palette,
                  onTap: () => _event(_controller.markNotificationsRead()),
                ),
              ],
            ),
            const SizedBox(height: 28),
            _SectionRuleV39(
              titleAr: 'يومك في سكون',
              trailingAr:
                  '${sukoonLegacyFormatIntArV39(s.entries.length)} بنود · '
                  'الكل في السجل',
              palette: palette,
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < s.entries.length; i++)
              _LedgerTapRowV39(
                key: ValueKey<String>('v39-signature-entry-${s.entries[i].id}'),
                index: sukoonLegacyArabicDigitsV39(
                  (i + 1).toString().padLeft(2, '0'),
                ),
                eyebrowAr: s.entries[i].kind.labelAr,
                labelAr: s.entries[i].label,
                noteAr: s.entries[i].note,
                valueAr: s.entries[i].id == 'travel-seed'
                    ? '${sukoonLegacyFormatIntArV39(s.travelPercent)}٪'
                    : s.entries[i].value,
                selected: s.entries[i].id == s.selectedEntryId,
                palette: palette,
                showHairline: i < s.entries.length - 1,
                onTap: () => _event(_controller.selectEntry(s.entries[i].id)),
              ),
            const SizedBox(height: 28),
            _SectionRuleV39(
              titleAr: 'نموّ بذرة هذا الأسبوع',
              trailingAr:
                  '${s.selectedDayAr} · '
                  '${sukoonLegacyFormatIntArV39(s.selectedDayPoints)} نقطة',
              palette: palette,
            ),
            const SizedBox(height: 8),
            _WeekSeedSliderV39(
              key: const ValueKey<String>('v39-signature-week-slider'),
              state: s,
              palette: palette,
              onDay: (int day) => _event(_controller.selectDay(day)),
            ),
            Row(
              children: <Widget>[
                Text(
                  'السبت ${sukoonLegacyFormatIntArV39(s.weekStartPoints)}',
                  style: SukoonTypeScaleV26.caption(palette.muted)
                      .copyWith(height: 1.8),
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    'فرق ${s.selectedDayAr} عن السبت '
                    '${sukoonLegacyFormatIntArV39(s.selectedDayDeltaPoints)} '
                    'نقطة',
                    textAlign: TextAlign.end,
                    style: SukoonTypeScaleV26.caption(palette.muted)
                        .copyWith(height: 1.8),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'الجمعة ${sukoonLegacyFormatIntArV39(s.weekEndPoints)}',
                  style: SukoonTypeScaleV26.caption(palette.muted)
                      .copyWith(height: 1.8),
                ),
              ],
            ),
            const SizedBox(height: 28),
            _SectionRuleV39(
              titleAr: 'الوجهات',
              trailingAr:
                  '${sukoonLegacyFormatIntArV39(SukoonSignatureDestinationV39.values.length)} '
                  'وجهات · المختارة ${s.destination.labelAr}',
              palette: palette,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                for (final SukoonSignatureDestinationV39 d
                    in SukoonSignatureDestinationV39.values)
                  _TextChipV39(
                    key: ValueKey<String>(
                      'v39-signature-destination-${d.name}',
                    ),
                    labelAr: d.labelAr,
                    palette: palette,
                    filled: s.destination == d,
                    onTap: () => _destination(d),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            SukoonPrimaryActionV28(
              key: const ValueKey<String>('v39-signature-open-destination'),
              labelAr: 'افتح ${s.destination.labelAr} عند المضيف',
              palette: palette,
              onTap: () => widget.onDestinationChanged?.call(s.destination),
            ),
            const SizedBox(height: 28),
            SukoonLedgerRowV28(
              index: '٠٠',
              label: 'درجة السلوب المقاسة قبل / المتوقعة بعد',
              value:
                  '${sukoonLegacyFormatTenthsArV39(461)} ← '
                  '${sukoonLegacyFormatTenthsArV39(18)}–'
                  '${sukoonLegacyFormatTenthsArV39(30)}',
              note:
                  'حقل توهج و'
                  '${sukoonLegacyFormatIntArV39(SukoonLegacySignatureSlopV39.legacyHueBuckets)} '
                  'درجات لون مشبعة و'
                  '${sukoonLegacyFormatIntArV39(SukoonLegacySignatureSlopV39.legacySaturatedPercent)}٪ '
                  'بكسلات مشبعة بقوا أرضًا صلبة وسجلًا واحدًا',
              palette: palette,
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
