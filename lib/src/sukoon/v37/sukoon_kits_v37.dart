// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v37 — social travel / language learning /
/// kitchen kits as working ledgers: the nineteenth,
/// twentieth and twenty-first kits.
///
/// v30–v36 built eighteen kits and their templates. v37 adds
/// three shared-life domains at the same depth: a pure-Dart
/// immutable state class with JSON, a [ChangeNotifier]
/// controller that owns the mutations (refusals are named
/// values, never silent no-ops), and one ledger widget whose
/// taps drive the controller, light and dark.
///
///  * Social travel ([SukoonSocialTravelStateV37]): a group
///    trip whose money is integer piastres end to end. Each
///    expense is split equally among its participants with
///    the remainder piastres handed out deterministically in
///    member order, so paid − owed balances sum to exactly
///    zero and the greedy settlement transfers settle every
///    balance to the piastre. Category shares are
///    largest-remainder basis points summing to exactly
///    10000, budget use is exact permille, and the itinerary
///    counts done minutes over planned minutes. The privacy
///    note is plain: the ledger computes balances, it moves
///    no money and shares nobody's location.
///  * Language learning ([SukoonLanguageLearningStateV37]):
///    Leitner cards in boxes ١–٥ with declared due days,
///    retention as exact permille of recorded correct
///    reviews over recorded reviews, box shares in basis
///    points summing to exactly 10000, weighted mastery from
///    the box numbers themselves, and study sessions whose
///    accuracy, minutes and streak are counted from the
///    record. The honesty note says these figures describe
///    recorded answers, not a certified language level.
///  * Kitchen ([SukoonKitchenStateV37]): recipes whose
///    ingredient grams scale to any serving count with exact
///    ceiling division, a pantry in whole grams with declared
///    expiry days, missing grams derived per recipe and for
///    the whole shopping list, expiry bands in basis points
///    summing to exactly 10000, and cooking that deducts the
///    scaled grams or refuses by name when stock is short.
///    The expiry note says the kit never judges food safety.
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
import '../v36/sukoon_kits_v36.dart';

/// Version stamp for v37 kits.
const String sukoonKitsV37Version = '37.0.0';

/// Arabic-Indic digits (٠١٢٣) for any value's string form.
String sukoonArabicDigitsV37(Object input) => sukoonArabicDigitsV36(input);

/// Grouped integer with Arabic thousands separator: «١٬٢٣٤٬٥٦٧».
String sukoonFormatIntArV37(int value) => sukoonFormatIntArV36(value);

/// Basis points as a percentage: 1400 → «١٤٪», 6250 → «٦٢٫٥٪».
String sukoonFormatBasisPointsArV37(int basisPoints) =>
    sukoonFormatBasisPointsArV36(basisPoints);

/// Permille as a percentage: 666 → «٦٦٫٦٪», 600 → «٦٠٪».
String sukoonFormatPermilleArV37(int permille) =>
    sukoonFormatPermilleArV36(permille);

/// Exact permille of [part] over [whole]: floor, 0 when [whole]
/// is not positive. 2 of 3 is 666‰, never a flattering 667.
int sukoonPermilleV37(int part, int whole) => sukoonPermilleV36(part, whole);

/// Largest-remainder basis-point shares summing to exactly
/// 10000 whenever the total weight is positive.
List<int> sukoonBasisPointSharesV37(List<int> weights) =>
    sukoonBasisPointSharesV36(weights);

/// Minutes as «١ س ٢٥ د»; whole hours stay whole («٢ س»).
String sukoonFormatMinutesArV37(int minutes) =>
    sukoonFormatMinutesArV36(minutes);

/// Ceiling division for non-negative [a] and positive [b].
int sukoonCeilDivV37(int a, int b) => sukoonCeilDivV36(a, b);

/// Whole seconds as «٦ د ٣٨ ث»; whole minutes stay whole.
String sukoonFormatSecondsArV37(int seconds) =>
    sukoonFormatSecondsArV36(seconds);

/// A minute of day as «٠٧:٣٠» in Arabic-Indic digits.
String sukoonFormatMinuteOfDayArV37(int minuteOfDay) =>
    sukoonFormatMinuteOfDayArV36(minuteOfDay);

/// Current streak from a set of `daysAgo` values (see v36).
int sukoonCurrentStreakV37(Set<int> daysAgo) => sukoonCurrentStreakV36(daysAgo);

/// Longest run of consecutive days in a set of `daysAgo`.
int sukoonLongestStreakV37(Set<int> daysAgo) => sukoonLongestStreakV36(daysAgo);

/// Integer piastres as exact pounds: 874775 → «٨٬٧٤٧٫٧٥ ج.م»,
/// -36217 → «-٣٦٢٫١٧ ج.م», 480000 → «٤٬٨٠٠ ج.م». No float
/// ever touches the money; the sign leads the whole figure.
String sukoonFormatPiastresArV37(int piastres) {
  final int abs = piastres.abs();
  final String sign = piastres < 0 ? '-' : '';
  final int pounds = abs ~/ 100;
  final int rest = abs % 100;
  if (rest == 0) return '$sign${sukoonFormatIntArV37(pounds)} ج.م';
  final String restAr = sukoonArabicDigitsV37(rest.toString().padLeft(2, '0'));
  return '$sign${sukoonFormatIntArV37(pounds)}٫$restAr ج.م';
}

/// Whole grams as exact kilograms from ١٠٠٠ جم up:
/// 650 → «٦٥٠ جم», 1800 → «١٫٨ كجم», 1250 → «١٫٢٥ كجم»,
/// 1001 → «١٫٠٠١ كجم». Thousandths are stated, never rounded.
String sukoonFormatGramsArV37(int grams) {
  final int g = math.max(0, grams);
  if (g < 1000) return '${sukoonFormatIntArV37(g)} جم';
  final int kg = g ~/ 1000;
  final int rest = g % 1000;
  if (rest == 0) return '${sukoonFormatIntArV37(kg)} كجم';
  String frac = rest.toString().padLeft(3, '0');
  while (frac.endsWith('0')) {
    frac = frac.substring(0, frac.length - 1);
  }
  return '${sukoonFormatIntArV37(kg)}٫${sukoonArabicDigitsV37(frac)} كجم';
}

/// The three v37 kits — kits nineteen to twenty-one.
enum SukoonKitKindV37 { socialTravel, languageLearning, kitchen }

extension SukoonKitKindV37X on SukoonKitKindV37 {
  String get labelAr => switch (this) {
    SukoonKitKindV37.socialTravel => 'السفر الجماعي',
    SukoonKitKindV37.languageLearning => 'تعلم لغة',
    SukoonKitKindV37.kitchen => 'المطبخ',
  };

  String get noteAr => switch (this) {
    SukoonKitKindV37.socialTravel =>
      'مصاريف جماعية بالقرش وأرصدة مجموعها صفر وتسوية محسوبة',
    SukoonKitKindV37.languageLearning =>
      'بطاقات لايتنر واحتفاظ بالألف وحصص صناديق مجموعها مية في المية',
    SukoonKitKindV37.kitchen =>
      'وصفات بجرامات مضبوطة ومخزون وناقص تسوق محسوب بالجرام',
  };

  /// Stable kit id used by the v37 kit map registry.
  String get kitId => switch (this) {
    SukoonKitKindV37.socialTravel => 'social-travel',
    SukoonKitKindV37.languageLearning => 'language-learning',
    SukoonKitKindV37.kitchen => 'kitchen',
  };
}

/// Shared audit description for the three kit ledgers, same
/// geometry as v28–v36: varied 4px-grid spacing, one hero tile
/// (no equal siblings), two radii, the full type scale, nothing
/// centred, zero decorative glass — the island pill is the one
/// functional-glass surface — one accent, flat nesting, body
/// line-height 1.8, tap targets ≥ 48.
SukoonSlopAuditInput sukoonKitAuditInputV37(List<String> copyLines) =>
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

List<String> _stringList(Object? raw) => <String>[
  for (final Object? e in (raw as List<Object?>?) ?? const <Object?>[])
    e! as String,
];

// ---------------------------------------------------------------------------
// Social travel — group expenses in piastres, zero-sum balances, settlement
// ---------------------------------------------------------------------------

/// The privacy note, written once and shown wherever the
/// settlement appears: this ledger computes who owes whom; it
/// moves no money, holds no card, and shares no location.
const String sukoonSocialTravelPrivacyArV37 =
    'تنبيه صريح: الدفتر ده بيحسب الأرصدة والتسوية بس، '
    'مش بينقل فلوس ومش بيشارك موقع أي حد من المجموعة. '
    'التحويل الفعلي اتفاق بينكم بره التطبيق، وأسماء '
    'الأعضاء ومصاريفهم بيانات خاصة بالمجموعة — المضيف '
    'مسؤول عن حفظها ومسحها بطلب أصحابها.';

/// Where a trip expense went. Categories describe the record;
/// shares are computed from the piastres, never typed beside.
enum SukoonTripExpenseCategoryV37 { stay, food, transport, activities, other }

extension SukoonTripExpenseCategoryV37X on SukoonTripExpenseCategoryV37 {
  String get labelAr => switch (this) {
    SukoonTripExpenseCategoryV37.stay => 'إقامة',
    SukoonTripExpenseCategoryV37.food => 'أكل',
    SukoonTripExpenseCategoryV37.transport => 'مواصلات',
    SukoonTripExpenseCategoryV37.activities => 'أنشطة',
    SukoonTripExpenseCategoryV37.other => 'أخرى',
  };
}

/// One traveller in the group. Identity is the host's record;
/// the kit invents no accounts and no contact details.
@immutable
class SukoonTripMemberV37 {
  const SukoonTripMemberV37({required this.id, required this.nameAr});

  final String id;
  final String nameAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'nameAr': nameAr,
  };

  factory SukoonTripMemberV37.fromJson(Map<String, Object?> json) =>
      SukoonTripMemberV37(
        id: json['id']! as String,
        nameAr: json['nameAr']! as String,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonTripMemberV37 && other.id == id && other.nameAr == nameAr;

  @override
  int get hashCode => Object.hash(id, nameAr);
}

/// One shared expense: who paid, how many whole piastres, and
/// who shares it. The split is derived by the state — equal
/// shares with remainder piastres to the first participants
/// in member order — never stored beside the amount.
@immutable
class SukoonTripExpenseV37 {
  SukoonTripExpenseV37({
    required this.id,
    required this.labelAr,
    required this.payerId,
    required this.amountPiastres,
    required List<String> participantIds,
    required this.category,
    required this.daysAgo,
  }) : participantIds = List<String>.unmodifiable(participantIds);

  final String id;
  final String labelAr;
  final String payerId;

  /// Whole piastres; 100 piastres are one pound.
  final int amountPiastres;
  final List<String> participantIds;
  final SukoonTripExpenseCategoryV37 category;

  /// Whole days before today; ٠ is today.
  final int daysAgo;

  String get amountLabelAr => sukoonFormatPiastresArV37(amountPiastres);

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'payerId': payerId,
    'amountPiastres': amountPiastres,
    'participantIds': participantIds,
    'category': category.name,
    'daysAgo': daysAgo,
  };

  factory SukoonTripExpenseV37.fromJson(Map<String, Object?> json) =>
      SukoonTripExpenseV37(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        payerId: json['payerId']! as String,
        amountPiastres: (json['amountPiastres']! as num).toInt(),
        participantIds: _stringList(json['participantIds']),
        category: SukoonTripExpenseCategoryV37.values.byName(
          json['category']! as String,
        ),
        daysAgo: (json['daysAgo']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonTripExpenseV37 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.payerId == payerId &&
      other.amountPiastres == amountPiastres &&
      _listEq(other.participantIds, participantIds) &&
      other.category == category &&
      other.daysAgo == daysAgo;

  @override
  int get hashCode => Object.hash(
    id,
    labelAr,
    payerId,
    amountPiastres,
    Object.hashAll(participantIds),
    category,
    daysAgo,
  );
}

/// One itinerary stop: which trip day, how many planned
/// minutes, and whether it happened. Completion is counted
/// in minutes, so a long stop weighs more than a short one.
@immutable
class SukoonTripStopV37 {
  const SukoonTripStopV37({
    required this.id,
    required this.labelAr,
    required this.dayOffset,
    required this.plannedMinutes,
    required this.done,
  });

  final String id;
  final String labelAr;

  /// Trip day, ٠-based: ٠ is the first day.
  final int dayOffset;
  final int plannedMinutes;
  final bool done;

  String get dayLabelAr => 'اليوم ${sukoonFormatIntArV37(dayOffset + 1)}';

  SukoonTripStopV37 copyWith({bool? done}) => SukoonTripStopV37(
    id: id,
    labelAr: labelAr,
    dayOffset: dayOffset,
    plannedMinutes: plannedMinutes,
    done: done ?? this.done,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'dayOffset': dayOffset,
    'plannedMinutes': plannedMinutes,
    'done': done,
  };

  factory SukoonTripStopV37.fromJson(Map<String, Object?> json) =>
      SukoonTripStopV37(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        dayOffset: (json['dayOffset']! as num).toInt(),
        plannedMinutes: (json['plannedMinutes']! as num).toInt(),
        done: json['done'] == true,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonTripStopV37 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.dayOffset == dayOffset &&
      other.plannedMinutes == plannedMinutes &&
      other.done == done;

  @override
  int get hashCode => Object.hash(id, labelAr, dayOffset, plannedMinutes, done);
}

/// One settlement transfer derived from the balances: [fromId]
/// owes [toId] exactly [amountPiastres]. Applying every
/// transfer zeroes every balance; the kit records the plan,
/// the group moves the money itself.
@immutable
class SukoonSettlementTransferV37 {
  const SukoonSettlementTransferV37({
    required this.fromId,
    required this.toId,
    required this.amountPiastres,
  });

  final String fromId;
  final String toId;
  final int amountPiastres;

  String get amountLabelAr => sukoonFormatPiastresArV37(amountPiastres);

  Map<String, Object?> toJson() => <String, Object?>{
    'fromId': fromId,
    'toId': toId,
    'amountPiastres': amountPiastres,
  };

  @override
  bool operator ==(Object other) =>
      other is SukoonSettlementTransferV37 &&
      other.fromId == fromId &&
      other.toId == toId &&
      other.amountPiastres == amountPiastres;

  @override
  int get hashCode => Object.hash(fromId, toId, amountPiastres);
}

/// Named outcomes of social-travel mutations.
enum SukoonSocialTravelResultV37 {
  expenseAdded,
  expenseRemoved,
  stopToggled,
  memberAdded,
  refusedDuplicateId,
  refusedUnknownMember,
  refusedUnknownExpense,
  refusedUnknownStop,
  refusedInvalidAmount,
  refusedNoParticipants,
}

extension SukoonSocialTravelResultV37X on SukoonSocialTravelResultV37 {
  String get labelAr => switch (this) {
    SukoonSocialTravelResultV37.expenseAdded =>
      'اتسجل المصروف واتقسم على المشاركين',
    SukoonSocialTravelResultV37.expenseRemoved =>
      'اتشال المصروف واتعدلت الأرصدة',
    SukoonSocialTravelResultV37.stopToggled => 'اتعدلت حالة المحطة في الخطة',
    SukoonSocialTravelResultV37.memberAdded =>
      'انضم عضو جديد للمجموعة برصيد صفر',
    SukoonSocialTravelResultV37.refusedDuplicateId =>
      'مرفوض: فيه سجل بنفس المعرف أصلًا',
    SukoonSocialTravelResultV37.refusedUnknownMember =>
      'مرفوض: الدافع أو مشارك مش من أعضاء المجموعة',
    SukoonSocialTravelResultV37.refusedUnknownExpense =>
      'مرفوض: المصروف ده مش في الدفتر',
    SukoonSocialTravelResultV37.refusedUnknownStop =>
      'مرفوض: المحطة دي مش في الخطة',
    SukoonSocialTravelResultV37.refusedInvalidAmount =>
      'مرفوض: المبلغ لازم قروش كاملة موجبة',
    SukoonSocialTravelResultV37.refusedNoParticipants =>
      'مرفوض: مصروف جماعي من غير مشاركين ما يتقسمش',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// The social-travel ledger: members, shared expenses in
/// piastres, itinerary stops, and a declared budget. Balances
/// are paid − owed and sum to exactly zero by construction;
/// the settlement is the greedy debtor→creditor plan that
/// zeroes them all.
@immutable
class SukoonSocialTravelStateV37 {
  SukoonSocialTravelStateV37({
    required this.destinationAr,
    required List<SukoonTripMemberV37> members,
    List<SukoonTripExpenseV37> expenses = const <SukoonTripExpenseV37>[],
    List<SukoonTripStopV37> stops = const <SukoonTripStopV37>[],
    this.budgetPiastres = 0,
    this.tripDays = 1,
  }) : members = List<SukoonTripMemberV37>.unmodifiable(members),
       expenses = List<SukoonTripExpenseV37>.unmodifiable(expenses),
       stops = List<SukoonTripStopV37>.unmodifiable(stops) {
    if (members.isEmpty) throw ArgumentError('a trip needs a member');
    if (budgetPiastres < 0) {
      throw ArgumentError.value(budgetPiastres, 'budgetPiastres', '≥ 0');
    }
    if (tripDays <= 0) throw ArgumentError.value(tripDays, 'tripDays', '≥ 1');
    final Set<String> memberIds = <String>{};
    for (final SukoonTripMemberV37 m in members) {
      if (!memberIds.add(m.id)) throw ArgumentError('duplicate member ${m.id}');
    }
    final Set<String> expenseIds = <String>{};
    for (final SukoonTripExpenseV37 e in expenses) {
      if (!expenseIds.add(e.id)) {
        throw ArgumentError('duplicate expense ${e.id}');
      }
      if (e.amountPiastres <= 0) {
        throw ArgumentError('expense ${e.id}: amount must be positive');
      }
      if (!memberIds.contains(e.payerId)) {
        throw ArgumentError('expense ${e.id}: unknown payer ${e.payerId}');
      }
      if (e.participantIds.isEmpty) {
        throw ArgumentError('expense ${e.id}: no participants');
      }
      final Set<String> seen = <String>{};
      for (final String p in e.participantIds) {
        if (!memberIds.contains(p)) {
          throw ArgumentError('expense ${e.id}: unknown participant $p');
        }
        if (!seen.add(p)) {
          throw ArgumentError('expense ${e.id}: participant $p twice');
        }
      }
      if (e.daysAgo < 0) throw ArgumentError('expense ${e.id}: negative day');
    }
    final Set<String> stopIds = <String>{};
    for (final SukoonTripStopV37 s in stops) {
      if (!stopIds.add(s.id)) throw ArgumentError('duplicate stop ${s.id}');
      if (s.dayOffset < 0 || s.dayOffset >= tripDays) {
        throw ArgumentError('stop ${s.id}: day outside the trip');
      }
      if (s.plannedMinutes <= 0) {
        throw ArgumentError('stop ${s.id}: minutes must be positive');
      }
    }
  }

  /// Declared sample data (see [sukoonSocialTravelSampleV37]).
  factory SukoonSocialTravelStateV37.demo() => sukoonSocialTravelSampleV37();

  final String destinationAr;
  final List<SukoonTripMemberV37> members;
  final List<SukoonTripExpenseV37> expenses;
  final List<SukoonTripStopV37> stops;

  /// Declared group budget in piastres; ٠ means none declared.
  final int budgetPiastres;
  final int tripDays;

  String get privacyNoteAr => sukoonSocialTravelPrivacyArV37;
  int get memberCount => members.length;
  int get expenseCount => expenses.length;

  SukoonTripMemberV37? memberById(String id) {
    for (final SukoonTripMemberV37 m in members) {
      if (m.id == id) return m;
    }
    return null;
  }

  SukoonTripExpenseV37? expenseById(String id) {
    for (final SukoonTripExpenseV37 e in expenses) {
      if (e.id == id) return e;
    }
    return null;
  }

  SukoonTripStopV37? stopById(String id) {
    for (final SukoonTripStopV37 s in stops) {
      if (s.id == id) return s;
    }
    return null;
  }

  int get totalSpentPiastres => expenses.fold<int>(
    0,
    (int s, SukoonTripExpenseV37 e) => s + e.amountPiastres,
  );

  /// Budget left; negative when the group overspent, stated
  /// as the exact excess rather than clamped to zero.
  int get remainingBudgetPiastres => budgetPiastres - totalSpentPiastres;

  int get overBudgetPiastres =>
      remainingBudgetPiastres < 0 ? -remainingBudgetPiastres : 0;

  /// Spent over declared budget, exact permille (can pass
  /// 1000 when overspent; the label keeps the honest figure).
  int get budgetPermille =>
      sukoonPermilleV37(totalSpentPiastres, budgetPiastres);

  int get averageSpentPerMemberPiastres =>
      memberCount == 0 ? 0 : totalSpentPiastres ~/ memberCount;

  int paidByPiastres(String memberId) => expenses
      .where((SukoonTripExpenseV37 e) => e.payerId == memberId)
      .fold<int>(0, (int s, SukoonTripExpenseV37 e) => s + e.amountPiastres);

  /// One member's exact share of one expense: equal split,
  /// remainder piastres to the first participants in member
  /// order, so the shares always sum to the amount.
  int shareOfPiastres(SukoonTripExpenseV37 expense, String memberId) {
    if (!expense.participantIds.contains(memberId)) return 0;
    final int n = expense.participantIds.length;
    final int base = expense.amountPiastres ~/ n;
    final int remainder = expense.amountPiastres - base * n;
    final List<String> ordered = <String>[
      for (final SukoonTripMemberV37 m in members)
        if (expense.participantIds.contains(m.id)) m.id,
    ];
    return base + (ordered.indexOf(memberId) < remainder ? 1 : 0);
  }

  int owedByPiastres(String memberId) => expenses.fold<int>(
    0,
    (int s, SukoonTripExpenseV37 e) => s + shareOfPiastres(e, memberId),
  );

  /// Paid − owed: positive means the group owes this member.
  int balanceOfPiastres(String memberId) =>
      paidByPiastres(memberId) - owedByPiastres(memberId);

  Map<String, int> get balancesPiastres => <String, int>{
    for (final SukoonTripMemberV37 m in members) m.id: balanceOfPiastres(m.id),
  };

  /// Always exactly zero: every piastre paid is a piastre owed.
  int get balanceSumPiastres =>
      balancesPiastres.values.fold<int>(0, (int s, int v) => s + v);

  int get creditorCount =>
      balancesPiastres.values.where((int v) => v > 0).length;
  int get debtorCount => balancesPiastres.values.where((int v) => v < 0).length;
  int get settledMemberCount =>
      balancesPiastres.values.where((int v) => v == 0).length;

  /// Greedy settlement: largest debtor pays largest creditor,
  /// ties broken by member order. Deterministic, and applying
  /// every transfer zeroes every balance to the piastre.
  List<SukoonSettlementTransferV37> get settlementTransfers {
    final Map<String, int> bal = balancesPiastres;
    int order(String id) =>
        members.indexWhere((SukoonTripMemberV37 m) => m.id == id);
    final List<String> debtors =
        <String>[
          for (final SukoonTripMemberV37 m in members)
            if (bal[m.id]! < 0) m.id,
        ]..sort((String a, String b) {
          final int c = bal[a]!.compareTo(bal[b]!);
          return c != 0 ? c : order(a).compareTo(order(b));
        });
    final List<String> creditors =
        <String>[
          for (final SukoonTripMemberV37 m in members)
            if (bal[m.id]! > 0) m.id,
        ]..sort((String a, String b) {
          final int c = bal[b]!.compareTo(bal[a]!);
          return c != 0 ? c : order(a).compareTo(order(b));
        });
    final Map<String, int> work = Map<String, int>.of(bal);
    final List<SukoonSettlementTransferV37> out =
        <SukoonSettlementTransferV37>[];
    int di = 0;
    int ci = 0;
    while (di < debtors.length && ci < creditors.length) {
      final String d = debtors[di];
      final String c = creditors[ci];
      final int amount = math.min(-work[d]!, work[c]!);
      out.add(
        SukoonSettlementTransferV37(fromId: d, toId: c, amountPiastres: amount),
      );
      work[d] = work[d]! + amount;
      work[c] = work[c]! - amount;
      if (work[d] == 0) di++;
      if (work[c] == 0) ci++;
    }
    return List<SukoonSettlementTransferV37>.unmodifiable(out);
  }

  int get settlementTotalPiastres => settlementTransfers.fold<int>(
    0,
    (int s, SukoonSettlementTransferV37 t) => s + t.amountPiastres,
  );

  int categoryTotalPiastres(SukoonTripExpenseCategoryV37 category) => expenses
      .where((SukoonTripExpenseV37 e) => e.category == category)
      .fold<int>(0, (int s, SukoonTripExpenseV37 e) => s + e.amountPiastres);

  /// Category shares in basis points, largest-remainder,
  /// summing to exactly 10000 whenever anything was spent.
  /// Order is [SukoonTripExpenseCategoryV37.values] order.
  List<int> get categoryShareBasisPoints => sukoonBasisPointSharesV37(<int>[
    for (final SukoonTripExpenseCategoryV37 c
        in SukoonTripExpenseCategoryV37.values)
      categoryTotalPiastres(c),
  ]);

  int get stopCount => stops.length;
  int get doneStopCount => stops.where((SukoonTripStopV37 s) => s.done).length;

  int get plannedStopMinutes =>
      stops.fold<int>(0, (int s, SukoonTripStopV37 t) => s + t.plannedMinutes);

  int get doneStopMinutes => stops
      .where((SukoonTripStopV37 s) => s.done)
      .fold<int>(0, (int s, SukoonTripStopV37 t) => s + t.plannedMinutes);

  int get itineraryPermille =>
      sukoonPermilleV37(doneStopMinutes, plannedStopMinutes);

  SukoonSocialTravelStateV37 copyWith({
    List<SukoonTripMemberV37>? members,
    List<SukoonTripExpenseV37>? expenses,
    List<SukoonTripStopV37>? stops,
  }) => SukoonSocialTravelStateV37(
    destinationAr: destinationAr,
    members: members ?? this.members,
    expenses: expenses ?? this.expenses,
    stops: stops ?? this.stops,
    budgetPiastres: budgetPiastres,
    tripDays: tripDays,
  );

  List<String> get copyLines => <String>[
    'سفر جماعي إلى $destinationAr: ${sukoonFormatIntArV37(memberCount)} أعضاء '
        'و${sukoonFormatIntArV37(expenseCount)} مصاريف مجموعها '
        '${sukoonFormatPiastresArV37(totalSpentPiastres)} من ميزانية '
        '${sukoonFormatPiastresArV37(budgetPiastres)} '
        '(${sukoonFormatPermilleArV37(budgetPermille)})',
    'الباقي من الميزانية ${sukoonFormatPiastresArV37(remainingBudgetPiastres)}، '
        'ومتوسط المصروف على العضو '
        '${sukoonFormatPiastresArV37(averageSpentPerMemberPiastres)}',
    'الأرصدة مجموعها ${sukoonFormatPiastresArV37(balanceSumPiastres)} بالضبط: '
        '${sukoonFormatIntArV37(creditorCount)} ليهم فلوس و'
        '${sukoonFormatIntArV37(debtorCount)} عليهم، والتسوية '
        '${sukoonFormatIntArV37(settlementTransfers.length)} تحويلات '
        'بمجموع ${sukoonFormatPiastresArV37(settlementTotalPiastres)}',
    'توزيع المصاريف: إقامة '
        '${sukoonFormatBasisPointsArV37(categoryShareBasisPoints[0])}، أكل '
        '${sukoonFormatBasisPointsArV37(categoryShareBasisPoints[1])}، مواصلات '
        '${sukoonFormatBasisPointsArV37(categoryShareBasisPoints[2])}، أنشطة '
        '${sukoonFormatBasisPointsArV37(categoryShareBasisPoints[3])}، أخرى '
        '${sukoonFormatBasisPointsArV37(categoryShareBasisPoints[4])}',
    'الخطة: ${sukoonFormatIntArV37(doneStopCount)} محطات خلصت من '
        '${sukoonFormatIntArV37(stopCount)}، ودقائق معمولة '
        '${sukoonFormatMinutesArV37(doneStopMinutes)} من '
        '${sukoonFormatMinutesArV37(plannedStopMinutes)} '
        '(${sukoonFormatPermilleArV37(itineraryPermille)})',
    sukoonSocialTravelPrivacyArV37,
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV37(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'destinationAr': destinationAr,
    'members': _jsonList(members, (SukoonTripMemberV37 m) => m.toJson()),
    'expenses': _jsonList(expenses, (SukoonTripExpenseV37 e) => e.toJson()),
    'stops': _jsonList(stops, (SukoonTripStopV37 s) => s.toJson()),
    'budgetPiastres': budgetPiastres,
    'tripDays': tripDays,
  };

  factory SukoonSocialTravelStateV37.fromJson(Map<String, Object?> json) =>
      SukoonSocialTravelStateV37(
        destinationAr: json['destinationAr']! as String,
        members: _fromJsonList(json['members'], SukoonTripMemberV37.fromJson),
        expenses: _fromJsonList(
          json['expenses'],
          SukoonTripExpenseV37.fromJson,
        ),
        stops: _fromJsonList(json['stops'], SukoonTripStopV37.fromJson),
        budgetPiastres: (json['budgetPiastres'] as num?)?.toInt() ?? 0,
        tripDays: (json['tripDays'] as num?)?.toInt() ?? 1,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonSocialTravelStateV37 &&
      other.destinationAr == destinationAr &&
      _listEq(other.members, members) &&
      _listEq(other.expenses, expenses) &&
      _listEq(other.stops, stops) &&
      other.budgetPiastres == budgetPiastres &&
      other.tripDays == tripDays;

  @override
  int get hashCode => Object.hash(
    destinationAr,
    Object.hashAll(members),
    Object.hashAll(expenses),
    Object.hashAll(stops),
    budgetPiastres,
    tripDays,
  );
}

/// Deterministic sample: أربعة أعضاء وستة مصاريف مجموعها
/// ٨٧٤٬٧٧٥ قرش من ميزانية ٢٬٠٠٠٬٠٠٠ (٤٣٧ بالألف)، أرصدة
/// مجموعها صفر، وتسوية ثلاث تحويلات لأحمد. Sample data,
/// labelled as such wherever it is shown.
SukoonSocialTravelStateV37 sukoonSocialTravelSampleV37() =>
    SukoonSocialTravelStateV37(
      destinationAr: 'الأقصر',
      members: const <SukoonTripMemberV37>[
        SukoonTripMemberV37(id: 'ahmed', nameAr: 'أحمد'),
        SukoonTripMemberV37(id: 'sara', nameAr: 'سارة'),
        SukoonTripMemberV37(id: 'mona', nameAr: 'منى'),
        SukoonTripMemberV37(id: 'karim', nameAr: 'كريم'),
      ],
      expenses: <SukoonTripExpenseV37>[
        SukoonTripExpenseV37(
          id: 'e1',
          labelAr: 'فندق ليلتين على النيل',
          payerId: 'ahmed',
          amountPiastres: 480000,
          participantIds: const <String>['ahmed', 'sara', 'mona', 'karim'],
          category: SukoonTripExpenseCategoryV37.stay,
          daysAgo: 2,
        ),
        SukoonTripExpenseV37(
          id: 'e2',
          labelAr: 'عشا جماعي أول ليلة',
          payerId: 'sara',
          amountPiastres: 126050,
          participantIds: const <String>['ahmed', 'sara', 'mona'],
          category: SukoonTripExpenseCategoryV37.food,
          daysAgo: 2,
        ),
        SukoonTripExpenseV37(
          id: 'e3',
          labelAr: 'عربية أجرة للمعابد',
          payerId: 'mona',
          amountPiastres: 90000,
          participantIds: const <String>['ahmed', 'sara', 'mona', 'karim'],
          category: SukoonTripExpenseCategoryV37.transport,
          daysAgo: 1,
        ),
        SukoonTripExpenseV37(
          id: 'e4',
          labelAr: 'تذاكر منطاد لاتنين',
          payerId: 'karim',
          amountPiastres: 45500,
          participantIds: const <String>['sara', 'karim'],
          category: SukoonTripExpenseCategoryV37.activities,
          daysAgo: 1,
        ),
        SukoonTripExpenseV37(
          id: 'e5',
          labelAr: 'غدا على المركب',
          payerId: 'ahmed',
          amountPiastres: 73225,
          participantIds: const <String>['ahmed', 'mona', 'karim'],
          category: SukoonTripExpenseCategoryV37.food,
          daysAgo: 0,
        ),
        SukoonTripExpenseV37(
          id: 'e6',
          labelAr: 'دخول المتحف للأربعة',
          payerId: 'sara',
          amountPiastres: 60000,
          participantIds: const <String>['ahmed', 'sara', 'mona', 'karim'],
          category: SukoonTripExpenseCategoryV37.activities,
          daysAgo: 0,
        ),
      ],
      stops: const <SukoonTripStopV37>[
        SukoonTripStopV37(
          id: 's1',
          labelAr: 'الوصول وتسليم الفندق',
          dayOffset: 0,
          plannedMinutes: 60,
          done: true,
        ),
        SukoonTripStopV37(
          id: 's2',
          labelAr: 'المدينة القديمة والسوق',
          dayOffset: 0,
          plannedMinutes: 180,
          done: true,
        ),
        SukoonTripStopV37(
          id: 's3',
          labelAr: 'معبد الكرنك',
          dayOffset: 1,
          plannedMinutes: 150,
          done: true,
        ),
        SukoonTripStopV37(
          id: 's4',
          labelAr: 'سوق الهدايا',
          dayOffset: 1,
          plannedMinutes: 120,
          done: false,
        ),
        SukoonTripStopV37(
          id: 's5',
          labelAr: 'رحلة نهرية وقت الغروب',
          dayOffset: 2,
          plannedMinutes: 240,
          done: false,
        ),
        SukoonTripStopV37(
          id: 's6',
          labelAr: 'المغادرة للمحطة',
          dayOffset: 3,
          plannedMinutes: 90,
          done: false,
        ),
      ],
      budgetPiastres: 2000000,
      tripDays: 4,
    );

/// Owns the social-travel mutations. Refusals are named
/// [SukoonSocialTravelResultV37] values, never silent no-ops,
/// and nothing here moves money or shares a location.
class SukoonSocialTravelControllerV37 extends ChangeNotifier {
  SukoonSocialTravelControllerV37([SukoonSocialTravelStateV37? initial])
    : _state = initial ?? sukoonSocialTravelSampleV37();

  SukoonSocialTravelStateV37 _state;
  SukoonSocialTravelStateV37 get state => _state;

  void _replace(SukoonSocialTravelStateV37 next) {
    _state = next;
    notifyListeners();
  }

  SukoonSocialTravelResultV37 addExpense(SukoonTripExpenseV37 expense) {
    if (_state.expenseById(expense.id) != null) {
      return SukoonSocialTravelResultV37.refusedDuplicateId;
    }
    if (expense.amountPiastres <= 0 || expense.daysAgo < 0) {
      return SukoonSocialTravelResultV37.refusedInvalidAmount;
    }
    if (expense.participantIds.isEmpty) {
      return SukoonSocialTravelResultV37.refusedNoParticipants;
    }
    final Set<String> seen = <String>{};
    if (_state.memberById(expense.payerId) == null ||
        expense.participantIds.any(
          (String p) => _state.memberById(p) == null || !seen.add(p),
        )) {
      return SukoonSocialTravelResultV37.refusedUnknownMember;
    }
    _replace(
      _state.copyWith(
        expenses: <SukoonTripExpenseV37>[..._state.expenses, expense],
      ),
    );
    return SukoonSocialTravelResultV37.expenseAdded;
  }

  SukoonSocialTravelResultV37 removeExpense(String expenseId) {
    if (_state.expenseById(expenseId) == null) {
      return SukoonSocialTravelResultV37.refusedUnknownExpense;
    }
    _replace(
      _state.copyWith(
        expenses: <SukoonTripExpenseV37>[
          for (final SukoonTripExpenseV37 e in _state.expenses)
            if (e.id != expenseId) e,
        ],
      ),
    );
    return SukoonSocialTravelResultV37.expenseRemoved;
  }

  SukoonSocialTravelResultV37 toggleStop(String stopId) {
    final SukoonTripStopV37? stop = _state.stopById(stopId);
    if (stop == null) return SukoonSocialTravelResultV37.refusedUnknownStop;
    _replace(
      _state.copyWith(
        stops: <SukoonTripStopV37>[
          for (final SukoonTripStopV37 s in _state.stops)
            if (s.id == stopId) s.copyWith(done: !s.done) else s,
        ],
      ),
    );
    return SukoonSocialTravelResultV37.stopToggled;
  }

  SukoonSocialTravelResultV37 addMember(SukoonTripMemberV37 member) {
    if (_state.memberById(member.id) != null) {
      return SukoonSocialTravelResultV37.refusedDuplicateId;
    }
    _replace(
      _state.copyWith(
        members: <SukoonTripMemberV37>[..._state.members, member],
      ),
    );
    return SukoonSocialTravelResultV37.memberAdded;
  }

  void reset(SukoonSocialTravelStateV37 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Language learning — Leitner boxes, retention permille, study sessions
// ---------------------------------------------------------------------------

/// The honesty note, shown wherever retention or mastery
/// appears: these are counts of recorded answers, not a
/// certified level, a placement test, or a promise of fluency.
const String sukoonLanguageHonestyArV37 =
    'تنبيه صريح: أرقام الاحتفاظ والإتقان دي محسوبة من '
    'إجاباتك المسجلة في البطاقات والجلسات بس، مش مستوى '
    'لغة معتمد ومش اختبار تحديد مستوى ومش وعد بطلاقة. '
    'المستوى الحقيقي بيبان في كلام وقراءة وكتابة بره الدفتر.';

/// Days until the next review for boxes ١–٥ after a correct
/// answer lands the card in that box: ١، ٢، ٤، ٧، ١٥.
const List<int> sukoonLeitnerIntervalDaysV37 = <int>[1, 2, 4, 7, 15];

/// Interval for a box number ١–٥ (clamped into range).
int sukoonNextIntervalDaysV37(int box) =>
    sukoonLeitnerIntervalDaysV37[box.clamp(1, 5) - 1];

/// One vocabulary card in a Leitner box. [dueInDays] is whole
/// days from today: ٠ due today, negative overdue. Reviews
/// and correct reviews are the recorded history retention is
/// derived from — never a typed percentage beside them.
@immutable
class SukoonLanguageCardV37 {
  const SukoonLanguageCardV37({
    required this.id,
    required this.word,
    required this.meaningAr,
    required this.box,
    required this.dueInDays,
    required this.reviews,
    required this.correctReviews,
  });

  final String id;

  /// The word in the language being learned, as declared.
  final String word;
  final String meaningAr;

  /// Leitner box, ١ (new) to ٥ (mastered by the record).
  final int box;
  final int dueInDays;
  final int reviews;
  final int correctReviews;

  bool get isDue => dueInDays <= 0;
  bool get isOverdue => dueInDays < 0;
  bool get isMastered => box >= 5;

  int get retentionPermille => sukoonPermilleV37(correctReviews, reviews);

  String get dueLabelAr => switch (dueInDays) {
    0 => 'مستحقة النهارده',
    < 0 => 'متأخرة ${sukoonFormatIntArV37(-dueInDays)} أيام',
    _ => 'بعد ${sukoonFormatIntArV37(dueInDays)} أيام',
  };

  SukoonLanguageCardV37 copyWith({
    int? box,
    int? dueInDays,
    int? reviews,
    int? correctReviews,
  }) => SukoonLanguageCardV37(
    id: id,
    word: word,
    meaningAr: meaningAr,
    box: box ?? this.box,
    dueInDays: dueInDays ?? this.dueInDays,
    reviews: reviews ?? this.reviews,
    correctReviews: correctReviews ?? this.correctReviews,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'word': word,
    'meaningAr': meaningAr,
    'box': box,
    'dueInDays': dueInDays,
    'reviews': reviews,
    'correctReviews': correctReviews,
  };

  factory SukoonLanguageCardV37.fromJson(Map<String, Object?> json) =>
      SukoonLanguageCardV37(
        id: json['id']! as String,
        word: json['word']! as String,
        meaningAr: json['meaningAr']! as String,
        box: (json['box']! as num).toInt(),
        dueInDays: (json['dueInDays']! as num).toInt(),
        reviews: (json['reviews']! as num).toInt(),
        correctReviews: (json['correctReviews']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonLanguageCardV37 &&
      other.id == id &&
      other.word == word &&
      other.meaningAr == meaningAr &&
      other.box == box &&
      other.dueInDays == dueInDays &&
      other.reviews == reviews &&
      other.correctReviews == correctReviews;

  @override
  int get hashCode =>
      Object.hash(id, word, meaningAr, box, dueInDays, reviews, correctReviews);
}

/// One study session: minutes studied and answers recorded.
/// Accuracy is derived from the two counts, never typed.
@immutable
class SukoonStudySessionV37 {
  const SukoonStudySessionV37({
    required this.id,
    required this.labelAr,
    required this.daysAgo,
    required this.minutes,
    required this.correctAnswers,
    required this.totalAnswers,
  });

  final String id;
  final String labelAr;
  final int daysAgo;
  final int minutes;
  final int correctAnswers;
  final int totalAnswers;

  int get accuracyPermille => sukoonPermilleV37(correctAnswers, totalAnswers);

  String get dayLabelAr => switch (daysAgo) {
    0 => 'النهارده',
    1 => 'امبارح',
    _ => 'من ${sukoonFormatIntArV37(daysAgo)} أيام',
  };

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'daysAgo': daysAgo,
    'minutes': minutes,
    'correctAnswers': correctAnswers,
    'totalAnswers': totalAnswers,
  };

  factory SukoonStudySessionV37.fromJson(Map<String, Object?> json) =>
      SukoonStudySessionV37(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        daysAgo: (json['daysAgo']! as num).toInt(),
        minutes: (json['minutes']! as num).toInt(),
        correctAnswers: (json['correctAnswers']! as num).toInt(),
        totalAnswers: (json['totalAnswers']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonStudySessionV37 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.daysAgo == daysAgo &&
      other.minutes == minutes &&
      other.correctAnswers == correctAnswers &&
      other.totalAnswers == totalAnswers;

  @override
  int get hashCode =>
      Object.hash(id, labelAr, daysAgo, minutes, correctAnswers, totalAnswers);
}

/// Named outcomes of language-learning mutations.
enum SukoonLanguageResultV37 {
  reviewedCorrect,
  reviewedWrong,
  cardAdded,
  sessionRecorded,
  refusedUnknownCard,
  refusedCardNotDue,
  refusedDuplicateId,
  refusedInvalidCard,
  refusedInvalidSession,
}

extension SukoonLanguageResultV37X on SukoonLanguageResultV37 {
  String get labelAr => switch (this) {
    SukoonLanguageResultV37.reviewedCorrect =>
      'إجابة صح: البطاقة طلعت صندوق واتأجلت لمعادها الجاي',
    SukoonLanguageResultV37.reviewedWrong =>
      'إجابة غلط: البطاقة رجعت الصندوق الأول بصراحة',
    SukoonLanguageResultV37.cardAdded => 'اتضافت بطاقة جديدة في الصندوق الأول',
    SukoonLanguageResultV37.sessionRecorded => 'اتسجلت جلسة المذاكرة في الدفتر',
    SukoonLanguageResultV37.refusedUnknownCard =>
      'مرفوض: البطاقة دي مش في المجموعة',
    SukoonLanguageResultV37.refusedCardNotDue =>
      'مرفوض: البطاقة لسه مش مستحقة، مراجعتها بدري بتزوّق الاحتفاظ',
    SukoonLanguageResultV37.refusedDuplicateId =>
      'مرفوض: فيه سجل بنفس المعرف أصلًا',
    SukoonLanguageResultV37.refusedInvalidCard =>
      'مرفوض: الصندوق من ١ لـ٥ والصح ما يزيدش عن المراجعات',
    SukoonLanguageResultV37.refusedInvalidSession =>
      'مرفوض: الدقائق موجبة والصح بين صفر ومجموع الإجابات',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// The language-learning ledger: Leitner cards, study
/// sessions, and a declared daily minute goal. Retention,
/// mastery, box shares and accuracy are exact integer
/// derivations of the recorded counts.
@immutable
class SukoonLanguageLearningStateV37 {
  SukoonLanguageLearningStateV37({
    required this.languageLabelAr,
    required List<SukoonLanguageCardV37> cards,
    List<SukoonStudySessionV37> sessions = const <SukoonStudySessionV37>[],
    this.dailyGoalMinutes = 30,
  }) : cards = List<SukoonLanguageCardV37>.unmodifiable(cards),
       sessions = List<SukoonStudySessionV37>.unmodifiable(sessions) {
    if (dailyGoalMinutes <= 0) {
      throw ArgumentError.value(dailyGoalMinutes, 'dailyGoalMinutes', '≥ 1');
    }
    final Set<String> cardIds = <String>{};
    for (final SukoonLanguageCardV37 c in cards) {
      if (!cardIds.add(c.id)) throw ArgumentError('duplicate card ${c.id}');
      if (c.box < 1 || c.box > 5) {
        throw ArgumentError('card ${c.id}: box outside 1..5');
      }
      if (c.reviews < 0 ||
          c.correctReviews < 0 ||
          c.correctReviews > c.reviews) {
        throw ArgumentError('card ${c.id}: correct outside 0..reviews');
      }
      if (c.dueInDays < -365 || c.dueInDays > 365) {
        throw ArgumentError('card ${c.id}: due day outside a year');
      }
    }
    final Set<String> sessionIds = <String>{};
    for (final SukoonStudySessionV37 s in sessions) {
      if (!sessionIds.add(s.id)) {
        throw ArgumentError('duplicate session ${s.id}');
      }
      if (s.daysAgo < 0 || s.minutes <= 0) {
        throw ArgumentError('session ${s.id}: day/minutes invalid');
      }
      if (s.totalAnswers <= 0 ||
          s.correctAnswers < 0 ||
          s.correctAnswers > s.totalAnswers) {
        throw ArgumentError('session ${s.id}: answers invalid');
      }
    }
  }

  /// Declared sample data (see [sukoonLanguageLearningSampleV37]).
  factory SukoonLanguageLearningStateV37.demo() =>
      sukoonLanguageLearningSampleV37();

  final String languageLabelAr;
  final List<SukoonLanguageCardV37> cards;
  final List<SukoonStudySessionV37> sessions;
  final int dailyGoalMinutes;

  String get honestyNoteAr => sukoonLanguageHonestyArV37;
  int get cardCount => cards.length;
  int get sessionCount => sessions.length;

  SukoonLanguageCardV37? cardById(String id) {
    for (final SukoonLanguageCardV37 c in cards) {
      if (c.id == id) return c;
    }
    return null;
  }

  int get dueCount => cards.where((SukoonLanguageCardV37 c) => c.isDue).length;
  int get overdueCount =>
      cards.where((SukoonLanguageCardV37 c) => c.isOverdue).length;
  int get masteredCount =>
      cards.where((SukoonLanguageCardV37 c) => c.isMastered).length;

  int get masteredPermille => sukoonPermilleV37(masteredCount, cardCount);

  /// Due cards, most overdue first, ties by id — the review
  /// queue in the order it should be worked.
  List<SukoonLanguageCardV37> get dueCards {
    final List<SukoonLanguageCardV37> due =
        <SukoonLanguageCardV37>[
          for (final SukoonLanguageCardV37 c in cards)
            if (c.isDue) c,
        ]..sort((SukoonLanguageCardV37 a, SukoonLanguageCardV37 b) {
          final int c = a.dueInDays.compareTo(b.dueInDays);
          return c != 0 ? c : a.id.compareTo(b.id);
        });
    return List<SukoonLanguageCardV37>.unmodifiable(due);
  }

  /// Days until the next card comes due; ٠ while any card is
  /// due, null when the deck is empty.
  int? get nextDueInDays {
    if (cards.isEmpty) return null;
    if (dueCount > 0) return 0;
    return cards.map((SukoonLanguageCardV37 c) => c.dueInDays).reduce(math.min);
  }

  int countInBox(int box) =>
      cards.where((SukoonLanguageCardV37 c) => c.box == box).length;

  List<int> get boxCounts => <int>[for (int b = 1; b <= 5; b++) countInBox(b)];

  /// Box shares in basis points, largest-remainder, summing
  /// to exactly 10000 whenever the deck is non-empty.
  List<int> get boxShareBasisPoints => sukoonBasisPointSharesV37(boxCounts);

  int get boxTotal =>
      cards.fold<int>(0, (int s, SukoonLanguageCardV37 c) => s + c.box);

  /// Weighted mastery: sum of box numbers over the ٥-per-card
  /// ceiling, exact permille. A deck of new cards is 200‰,
  /// not a flattering zero and not a rounded compliment.
  int get weightedMasteryPermille => sukoonPermilleV37(boxTotal, cardCount * 5);

  int get totalReviews =>
      cards.fold<int>(0, (int s, SukoonLanguageCardV37 c) => s + c.reviews);

  int get totalCorrectReviews => cards.fold<int>(
    0,
    (int s, SukoonLanguageCardV37 c) => s + c.correctReviews,
  );

  /// Recorded correct reviews over recorded reviews, permille.
  int get retentionPermille =>
      sukoonPermilleV37(totalCorrectReviews, totalReviews);

  int get studyMinutesTotal =>
      sessions.fold<int>(0, (int s, SukoonStudySessionV37 t) => s + t.minutes);

  int get todayMinutes => sessions
      .where((SukoonStudySessionV37 s) => s.daysAgo == 0)
      .fold<int>(0, (int s, SukoonStudySessionV37 t) => s + t.minutes);

  int get dailyGoalPermille =>
      sukoonPermilleV37(todayMinutes, dailyGoalMinutes);

  int get totalAnswers => sessions.fold<int>(
    0,
    (int s, SukoonStudySessionV37 t) => s + t.totalAnswers,
  );

  int get totalCorrectAnswers => sessions.fold<int>(
    0,
    (int s, SukoonStudySessionV37 t) => s + t.correctAnswers,
  );

  int get sessionAccuracyPermille =>
      sukoonPermilleV37(totalCorrectAnswers, totalAnswers);

  Set<int> get _studyDays => <int>{
    for (final SukoonStudySessionV37 s in sessions) s.daysAgo,
  };

  int get currentStreak => sukoonCurrentStreakV37(_studyDays);
  int get longestStreak => sukoonLongestStreakV37(_studyDays);

  SukoonLanguageLearningStateV37 copyWith({
    List<SukoonLanguageCardV37>? cards,
    List<SukoonStudySessionV37>? sessions,
  }) => SukoonLanguageLearningStateV37(
    languageLabelAr: languageLabelAr,
    cards: cards ?? this.cards,
    sessions: sessions ?? this.sessions,
    dailyGoalMinutes: dailyGoalMinutes,
  );

  List<String> get copyLines => <String>[
    'تعلم $languageLabelAr: ${sukoonFormatIntArV37(cardCount)} بطاقات، '
        'منها ${sukoonFormatIntArV37(dueCount)} مستحقة النهارده و'
        '${sukoonFormatIntArV37(overdueCount)} متأخرة، و'
        '${sukoonFormatIntArV37(masteredCount)} في الصندوق الخامس '
        '(${sukoonFormatPermilleArV37(masteredPermille)})',
    'الاحتفاظ ${sukoonFormatPermilleArV37(retentionPermille)} من '
        '${sukoonFormatIntArV37(totalCorrectReviews)} إجابة صح في '
        '${sukoonFormatIntArV37(totalReviews)} مراجعة مسجلة، '
        'والإتقان المرجح ${sukoonFormatPermilleArV37(weightedMasteryPermille)}',
    'توزيع الصناديق: الأول '
        '${sukoonFormatBasisPointsArV37(boxShareBasisPoints[0])}، الثاني '
        '${sukoonFormatBasisPointsArV37(boxShareBasisPoints[1])}، الثالث '
        '${sukoonFormatBasisPointsArV37(boxShareBasisPoints[2])}، الرابع '
        '${sukoonFormatBasisPointsArV37(boxShareBasisPoints[3])}، الخامس '
        '${sukoonFormatBasisPointsArV37(boxShareBasisPoints[4])}',
    'مذاكرة النهارده ${sukoonFormatMinutesArV37(todayMinutes)} من هدف '
        '${sukoonFormatMinutesArV37(dailyGoalMinutes)} '
        '(${sukoonFormatPermilleArV37(dailyGoalPermille)})، وسلسلة '
        '${sukoonFormatIntArV37(currentStreak)} أيام، ومجموع '
        '${sukoonFormatMinutesArV37(studyMinutesTotal)} في '
        '${sukoonFormatIntArV37(sessionCount)} جلسات',
    'دقة الجلسات ${sukoonFormatPermilleArV37(sessionAccuracyPermille)} من '
        '${sukoonFormatIntArV37(totalCorrectAnswers)} إجابة صح في '
        '${sukoonFormatIntArV37(totalAnswers)} سؤال',
    sukoonLanguageHonestyArV37,
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV37(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'languageLabelAr': languageLabelAr,
    'cards': _jsonList(cards, (SukoonLanguageCardV37 c) => c.toJson()),
    'sessions': _jsonList(sessions, (SukoonStudySessionV37 s) => s.toJson()),
    'dailyGoalMinutes': dailyGoalMinutes,
  };

  factory SukoonLanguageLearningStateV37.fromJson(Map<String, Object?> json) =>
      SukoonLanguageLearningStateV37(
        languageLabelAr: json['languageLabelAr']! as String,
        cards: _fromJsonList(json['cards'], SukoonLanguageCardV37.fromJson),
        sessions: _fromJsonList(
          json['sessions'],
          SukoonStudySessionV37.fromJson,
        ),
        dailyGoalMinutes: (json['dailyGoalMinutes'] as num?)?.toInt() ?? 30,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonLanguageLearningStateV37 &&
      other.languageLabelAr == languageLabelAr &&
      _listEq(other.cards, cards) &&
      _listEq(other.sessions, sessions) &&
      other.dailyGoalMinutes == dailyGoalMinutes;

  @override
  int get hashCode => Object.hash(
    languageLabelAr,
    Object.hashAll(cards),
    Object.hashAll(sessions),
    dailyGoalMinutes,
  );
}

/// Deterministic sample: ١٢ بطاقة، ٨ مستحقة و٥ متأخرة،
/// احتفاظ ٧٧٥ بالألف من ٦٩ صح في ٨٩ مراجعة، وإتقان مرجح
/// ٦١٦ بالألف، وسلسلة مذاكرة ٤ أيام. Sample data, labelled.
SukoonLanguageLearningStateV37 sukoonLanguageLearningSampleV37() =>
    SukoonLanguageLearningStateV37(
      languageLabelAr: 'الإنجليزية',
      cards: const <SukoonLanguageCardV37>[
        SukoonLanguageCardV37(
          id: 'c1',
          word: 'journey',
          meaningAr: 'رحلة',
          box: 5,
          dueInDays: -2,
          reviews: 14,
          correctReviews: 13,
        ),
        SukoonLanguageCardV37(
          id: 'c2',
          word: 'harbor',
          meaningAr: 'ميناء',
          box: 5,
          dueInDays: 3,
          reviews: 12,
          correctReviews: 11,
        ),
        SukoonLanguageCardV37(
          id: 'c3',
          word: 'gentle',
          meaningAr: 'لطيف',
          box: 4,
          dueInDays: 0,
          reviews: 10,
          correctReviews: 8,
        ),
        SukoonLanguageCardV37(
          id: 'c4',
          word: 'borrow',
          meaningAr: 'يستعير',
          box: 4,
          dueInDays: -1,
          reviews: 9,
          correctReviews: 7,
        ),
        SukoonLanguageCardV37(
          id: 'c5',
          word: 'schedule',
          meaningAr: 'جدول مواعيد',
          box: 3,
          dueInDays: 0,
          reviews: 7,
          correctReviews: 5,
        ),
        SukoonLanguageCardV37(
          id: 'c6',
          word: 'weather',
          meaningAr: 'طقس',
          box: 3,
          dueInDays: 2,
          reviews: 6,
          correctReviews: 4,
        ),
        SukoonLanguageCardV37(
          id: 'c7',
          word: 'ticket',
          meaningAr: 'تذكرة',
          box: 2,
          dueInDays: -3,
          reviews: 5,
          correctReviews: 3,
        ),
        SukoonLanguageCardV37(
          id: 'c8',
          word: 'market',
          meaningAr: 'سوق',
          box: 2,
          dueInDays: 1,
          reviews: 4,
          correctReviews: 2,
        ),
        SukoonLanguageCardV37(
          id: 'c9',
          word: 'window',
          meaningAr: 'نافذة',
          box: 1,
          dueInDays: 0,
          reviews: 2,
          correctReviews: 1,
        ),
        SukoonLanguageCardV37(
          id: 'c10',
          word: 'bridge',
          meaningAr: 'كوبري',
          box: 1,
          dueInDays: -1,
          reviews: 1,
          correctReviews: 0,
        ),
        SukoonLanguageCardV37(
          id: 'c11',
          word: 'kitchen',
          meaningAr: 'مطبخ',
          box: 4,
          dueInDays: 5,
          reviews: 11,
          correctReviews: 9,
        ),
        SukoonLanguageCardV37(
          id: 'c12',
          word: 'morning',
          meaningAr: 'صباح',
          box: 3,
          dueInDays: -2,
          reviews: 8,
          correctReviews: 6,
        ),
      ],
      sessions: const <SukoonStudySessionV37>[
        SukoonStudySessionV37(
          id: 'st0',
          labelAr: 'مراجعة كلمات السفر',
          daysAgo: 0,
          minutes: 25,
          correctAnswers: 18,
          totalAnswers: 20,
        ),
        SukoonStudySessionV37(
          id: 'st1',
          labelAr: 'استماع قصير وكلماته',
          daysAgo: 1,
          minutes: 20,
          correctAnswers: 15,
          totalAnswers: 18,
        ),
        SukoonStudySessionV37(
          id: 'st2',
          labelAr: 'بطاقات السوق والمواصلات',
          daysAgo: 2,
          minutes: 30,
          correctAnswers: 24,
          totalAnswers: 25,
        ),
        SukoonStudySessionV37(
          id: 'st3',
          labelAr: 'مراجعة سريعة قبل النوم',
          daysAgo: 3,
          minutes: 15,
          correctAnswers: 10,
          totalAnswers: 12,
        ),
        SukoonStudySessionV37(
          id: 'st5',
          labelAr: 'كلمات البيت والمطبخ',
          daysAgo: 5,
          minutes: 20,
          correctAnswers: 14,
          totalAnswers: 16,
        ),
        SukoonStudySessionV37(
          id: 'st6',
          labelAr: 'مراجعة أسبوعية خفيفة',
          daysAgo: 6,
          minutes: 10,
          correctAnswers: 7,
          totalAnswers: 10,
        ),
      ],
      dailyGoalMinutes: 30,
    );

/// Owns the language-learning mutations. A correct review
/// promotes the card one box (capped at ٥) and schedules it
/// by that box's interval; a wrong answer returns it to box
/// ١ due tomorrow. Reviewing early is refused by name.
class SukoonLanguageLearningControllerV37 extends ChangeNotifier {
  SukoonLanguageLearningControllerV37([SukoonLanguageLearningStateV37? initial])
    : _state = initial ?? sukoonLanguageLearningSampleV37();

  SukoonLanguageLearningStateV37 _state;
  SukoonLanguageLearningStateV37 get state => _state;

  void _replace(SukoonLanguageLearningStateV37 next) {
    _state = next;
    notifyListeners();
  }

  SukoonLanguageResultV37 reviewCard(String cardId, {required bool correct}) {
    final SukoonLanguageCardV37? card = _state.cardById(cardId);
    if (card == null) return SukoonLanguageResultV37.refusedUnknownCard;
    if (!card.isDue) return SukoonLanguageResultV37.refusedCardNotDue;
    final int nextBox = correct ? math.min(5, card.box + 1) : 1;
    final SukoonLanguageCardV37 next = card.copyWith(
      box: nextBox,
      dueInDays: sukoonNextIntervalDaysV37(nextBox),
      reviews: card.reviews + 1,
      correctReviews: card.correctReviews + (correct ? 1 : 0),
    );
    _replace(
      _state.copyWith(
        cards: <SukoonLanguageCardV37>[
          for (final SukoonLanguageCardV37 c in _state.cards)
            if (c.id == cardId) next else c,
        ],
      ),
    );
    return correct
        ? SukoonLanguageResultV37.reviewedCorrect
        : SukoonLanguageResultV37.reviewedWrong;
  }

  SukoonLanguageResultV37 addCard(SukoonLanguageCardV37 card) {
    if (_state.cardById(card.id) != null) {
      return SukoonLanguageResultV37.refusedDuplicateId;
    }
    if (card.box < 1 ||
        card.box > 5 ||
        card.reviews < 0 ||
        card.correctReviews < 0 ||
        card.correctReviews > card.reviews ||
        card.dueInDays < -365 ||
        card.dueInDays > 365) {
      return SukoonLanguageResultV37.refusedInvalidCard;
    }
    _replace(
      _state.copyWith(cards: <SukoonLanguageCardV37>[..._state.cards, card]),
    );
    return SukoonLanguageResultV37.cardAdded;
  }

  SukoonLanguageResultV37 recordSession(SukoonStudySessionV37 session) {
    if (_state.sessions.any((SukoonStudySessionV37 s) => s.id == session.id)) {
      return SukoonLanguageResultV37.refusedDuplicateId;
    }
    if (session.daysAgo < 0 ||
        session.minutes <= 0 ||
        session.totalAnswers <= 0 ||
        session.correctAnswers < 0 ||
        session.correctAnswers > session.totalAnswers) {
      return SukoonLanguageResultV37.refusedInvalidSession;
    }
    _replace(
      _state.copyWith(
        sessions: <SukoonStudySessionV37>[..._state.sessions, session],
      ),
    );
    return SukoonLanguageResultV37.sessionRecorded;
  }

  void reset(SukoonLanguageLearningStateV37 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Kitchen — recipes in grams, pantry stock, expiry bands, shopping need
// ---------------------------------------------------------------------------

/// The expiry honesty note, shown wherever pantry dates
/// appear: dates are what the host entered, and the kit
/// never judges whether food is safe to eat.
const String sukoonKitchenExpiryHonestyArV37 =
    'تنبيه صريح: تواريخ الانتهاء اللي في الدفتر هي اللي '
    'انت مدخلها، والكيت مش بيحكم على سلامة الأكل ومش '
    'بديل عن بصّك وشمّك وتعليمات المنتج. لو شاكك في '
    'صنف، ما تاكلهوش واسأل مختص. والجرامات دي مقادير '
    'طبخ، مش نصيحة تغذية ولا حساب سعرات معتمد.';

/// How a pantry item sits against its declared expiry day:
/// expired (before today), soon (٠–٣ days), this week
/// (٤–٧), later (٨+). Bands describe the entered date only.
enum SukoonExpiryBandV37 { expired, soon, week, later }

extension SukoonExpiryBandV37X on SukoonExpiryBandV37 {
  String get labelAr => switch (this) {
    SukoonExpiryBandV37.expired => 'عدّى تاريخه المسجل',
    SukoonExpiryBandV37.soon => 'ينتهي خلال ٣ أيام',
    SukoonExpiryBandV37.week => 'ينتهي خلال أسبوع',
    SukoonExpiryBandV37.later => 'لسه بدري عليه',
  };

  static SukoonExpiryBandV37 ofDays(int expiresInDays) {
    if (expiresInDays < 0) return SukoonExpiryBandV37.expired;
    if (expiresInDays <= 3) return SukoonExpiryBandV37.soon;
    if (expiresInDays <= 7) return SukoonExpiryBandV37.week;
    return SukoonExpiryBandV37.later;
  }
}

/// One ingredient line: a pantry item and the whole grams the
/// recipe needs at its base serving count.
@immutable
class SukoonRecipeIngredientV37 {
  const SukoonRecipeIngredientV37({
    required this.pantryItemId,
    required this.grams,
  });

  final String pantryItemId;

  /// Grams at the recipe's base servings.
  final int grams;

  Map<String, Object?> toJson() => <String, Object?>{
    'pantryItemId': pantryItemId,
    'grams': grams,
  };

  factory SukoonRecipeIngredientV37.fromJson(Map<String, Object?> json) =>
      SukoonRecipeIngredientV37(
        pantryItemId: json['pantryItemId']! as String,
        grams: (json['grams']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonRecipeIngredientV37 &&
      other.pantryItemId == pantryItemId &&
      other.grams == grams;

  @override
  int get hashCode => Object.hash(pantryItemId, grams);
}

/// One recipe: base servings, whole prep/cook minutes, and
/// ingredient grams at base servings. Scaling is exact
/// ceiling division, so a scaled line never under-measures.
@immutable
class SukoonRecipeV37 {
  SukoonRecipeV37({
    required this.id,
    required this.labelAr,
    required this.noteAr,
    required this.baseServings,
    required this.prepMinutes,
    required this.cookMinutes,
    required List<SukoonRecipeIngredientV37> ingredients,
    required this.cookedCount,
    required this.favorite,
  }) : ingredients = List<SukoonRecipeIngredientV37>.unmodifiable(ingredients);

  final String id;
  final String labelAr;
  final String noteAr;
  final int baseServings;
  final int prepMinutes;
  final int cookMinutes;
  final List<SukoonRecipeIngredientV37> ingredients;

  /// Times cooked, as recorded; cooking increments it.
  final int cookedCount;
  final bool favorite;

  int get totalMinutes => prepMinutes + cookMinutes;

  int get baseGrams => ingredients.fold<int>(
    0,
    (int s, SukoonRecipeIngredientV37 i) => s + i.grams,
  );

  /// Exact scaled grams of one ingredient for [servings]:
  /// ceil(grams × servings ÷ baseServings), whole grams.
  int scaledGrams(SukoonRecipeIngredientV37 ingredient, int servings) =>
      sukoonCeilDivV37(ingredient.grams * servings, baseServings);

  int scaledTotalGrams(int servings) => ingredients.fold<int>(
    0,
    (int s, SukoonRecipeIngredientV37 i) => s + scaledGrams(i, servings),
  );

  SukoonRecipeV37 copyWith({int? cookedCount, bool? favorite}) =>
      SukoonRecipeV37(
        id: id,
        labelAr: labelAr,
        noteAr: noteAr,
        baseServings: baseServings,
        prepMinutes: prepMinutes,
        cookMinutes: cookMinutes,
        ingredients: ingredients,
        cookedCount: cookedCount ?? this.cookedCount,
        favorite: favorite ?? this.favorite,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'noteAr': noteAr,
    'baseServings': baseServings,
    'prepMinutes': prepMinutes,
    'cookMinutes': cookMinutes,
    'ingredients': _jsonList(
      ingredients,
      (SukoonRecipeIngredientV37 i) => i.toJson(),
    ),
    'cookedCount': cookedCount,
    'favorite': favorite,
  };

  factory SukoonRecipeV37.fromJson(Map<String, Object?> json) =>
      SukoonRecipeV37(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        noteAr: json['noteAr']! as String,
        baseServings: (json['baseServings']! as num).toInt(),
        prepMinutes: (json['prepMinutes']! as num).toInt(),
        cookMinutes: (json['cookMinutes']! as num).toInt(),
        ingredients: _fromJsonList(
          json['ingredients'],
          SukoonRecipeIngredientV37.fromJson,
        ),
        cookedCount: (json['cookedCount']! as num).toInt(),
        favorite: json['favorite'] == true,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonRecipeV37 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.noteAr == noteAr &&
      other.baseServings == baseServings &&
      other.prepMinutes == prepMinutes &&
      other.cookMinutes == cookMinutes &&
      _listEq(other.ingredients, ingredients) &&
      other.cookedCount == cookedCount &&
      other.favorite == favorite;

  @override
  int get hashCode => Object.hash(
    id,
    labelAr,
    noteAr,
    baseServings,
    prepMinutes,
    cookMinutes,
    Object.hashAll(ingredients),
    cookedCount,
    favorite,
  );
}

/// One pantry item: whole grams on hand, the declared expiry
/// day (negative means the entered date has passed), and the
/// low-stock threshold in grams.
@immutable
class SukoonPantryItemV37 {
  const SukoonPantryItemV37({
    required this.id,
    required this.labelAr,
    required this.gramsOnHand,
    required this.expiresInDays,
    required this.minGrams,
  });

  final String id;
  final String labelAr;
  final int gramsOnHand;

  /// Whole days until the entered expiry date; ٠ is today.
  final int expiresInDays;

  /// At or below this, the item counts as low stock.
  final int minGrams;

  SukoonExpiryBandV37 get expiryBand =>
      SukoonExpiryBandV37X.ofDays(expiresInDays);

  bool get isLow => gramsOnHand <= minGrams;
  bool get isExpired => expiresInDays < 0;

  String get expiryLabelAr => switch (expiresInDays) {
    0 => 'تاريخه المسجل النهارده',
    < 0 => 'عدّى تاريخه من ${sukoonFormatIntArV37(-expiresInDays)} أيام',
    _ => 'ينتهي بعد ${sukoonFormatIntArV37(expiresInDays)} أيام',
  };

  SukoonPantryItemV37 copyWith({int? gramsOnHand, int? expiresInDays}) =>
      SukoonPantryItemV37(
        id: id,
        labelAr: labelAr,
        gramsOnHand: gramsOnHand ?? this.gramsOnHand,
        expiresInDays: expiresInDays ?? this.expiresInDays,
        minGrams: minGrams,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'gramsOnHand': gramsOnHand,
    'expiresInDays': expiresInDays,
    'minGrams': minGrams,
  };

  factory SukoonPantryItemV37.fromJson(Map<String, Object?> json) =>
      SukoonPantryItemV37(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        gramsOnHand: (json['gramsOnHand']! as num).toInt(),
        expiresInDays: (json['expiresInDays']! as num).toInt(),
        minGrams: (json['minGrams']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonPantryItemV37 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.gramsOnHand == gramsOnHand &&
      other.expiresInDays == expiresInDays &&
      other.minGrams == minGrams;

  @override
  int get hashCode =>
      Object.hash(id, labelAr, gramsOnHand, expiresInDays, minGrams);
}

/// One shopping-list line: what all recipes at base servings
/// need of an item, what is on hand, and the exact missing
/// grams. Only lines with missing grams are listed.
@immutable
class SukoonShoppingNeedV37 {
  const SukoonShoppingNeedV37({
    required this.itemId,
    required this.labelAr,
    required this.neededGrams,
    required this.onHandGrams,
    required this.missingGrams,
  });

  final String itemId;
  final String labelAr;
  final int neededGrams;
  final int onHandGrams;
  final int missingGrams;

  Map<String, Object?> toJson() => <String, Object?>{
    'itemId': itemId,
    'labelAr': labelAr,
    'neededGrams': neededGrams,
    'onHandGrams': onHandGrams,
    'missingGrams': missingGrams,
  };

  @override
  bool operator ==(Object other) =>
      other is SukoonShoppingNeedV37 &&
      other.itemId == itemId &&
      other.labelAr == labelAr &&
      other.neededGrams == neededGrams &&
      other.onHandGrams == onHandGrams &&
      other.missingGrams == missingGrams;

  @override
  int get hashCode =>
      Object.hash(itemId, labelAr, neededGrams, onHandGrams, missingGrams);
}

/// Named outcomes of kitchen mutations.
enum SukoonKitchenResultV37 {
  cooked,
  restocked,
  favoriteToggled,
  itemAdded,
  refusedUnknownRecipe,
  refusedUnknownItem,
  refusedInsufficientStock,
  refusedInvalidServings,
  refusedInvalidGrams,
  refusedDuplicateId,
}

extension SukoonKitchenResultV37X on SukoonKitchenResultV37 {
  String get labelAr => switch (this) {
    SukoonKitchenResultV37.cooked =>
      'اتطبخت الوصفة واتخصمت جراماتها من المخزون',
    SukoonKitchenResultV37.restocked => 'اتزود الصنف في المخزون بالجرام',
    SukoonKitchenResultV37.favoriteToggled => 'اتعدلت علامة المفضلة على الوصفة',
    SukoonKitchenResultV37.itemAdded => 'اتضاف صنف جديد للمخزون',
    SukoonKitchenResultV37.refusedUnknownRecipe =>
      'مرفوض: الوصفة دي مش في الدفتر',
    SukoonKitchenResultV37.refusedUnknownItem =>
      'مرفوض: الصنف ده مش في المخزون',
    SukoonKitchenResultV37.refusedInsufficientStock =>
      'مرفوض: المخزون مش مكفي جرامات الوصفة، شوف الناقص الأول',
    SukoonKitchenResultV37.refusedInvalidServings =>
      'مرفوض: عدد الحصص لازم رقم كامل موجب',
    SukoonKitchenResultV37.refusedInvalidGrams =>
      'مرفوض: الجرامات لازم أرقام كاملة موجبة',
    SukoonKitchenResultV37.refusedDuplicateId =>
      'مرفوض: فيه صنف بنفس المعرف أصلًا',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// The kitchen ledger: recipes and pantry in whole grams.
/// Missing grams, can-cook permille, expiry shares and the
/// shopping list are derived from the two records; cooking
/// deducts the scaled grams or refuses by name.
@immutable
class SukoonKitchenStateV37 {
  SukoonKitchenStateV37({
    required List<SukoonRecipeV37> recipes,
    required List<SukoonPantryItemV37> pantry,
  }) : recipes = List<SukoonRecipeV37>.unmodifiable(recipes),
       pantry = List<SukoonPantryItemV37>.unmodifiable(pantry) {
    final Set<String> itemIds = <String>{};
    for (final SukoonPantryItemV37 p in pantry) {
      if (!itemIds.add(p.id)) throw ArgumentError('duplicate pantry ${p.id}');
      if (p.gramsOnHand < 0 || p.minGrams < 0) {
        throw ArgumentError('pantry ${p.id}: grams cannot be negative');
      }
    }
    final Set<String> recipeIds = <String>{};
    for (final SukoonRecipeV37 r in recipes) {
      if (!recipeIds.add(r.id)) throw ArgumentError('duplicate recipe ${r.id}');
      if (r.baseServings <= 0) {
        throw ArgumentError('recipe ${r.id}: base servings must be positive');
      }
      if (r.prepMinutes < 0 || r.cookMinutes < 0 || r.totalMinutes <= 0) {
        throw ArgumentError('recipe ${r.id}: minutes invalid');
      }
      if (r.ingredients.isEmpty) {
        throw ArgumentError('recipe ${r.id}: no ingredients');
      }
      if (r.cookedCount < 0) {
        throw ArgumentError('recipe ${r.id}: cooked count negative');
      }
      final Set<String> seen = <String>{};
      for (final SukoonRecipeIngredientV37 i in r.ingredients) {
        if (!itemIds.contains(i.pantryItemId)) {
          throw ArgumentError('recipe ${r.id}: unknown item ${i.pantryItemId}');
        }
        if (!seen.add(i.pantryItemId)) {
          throw ArgumentError('recipe ${r.id}: item ${i.pantryItemId} twice');
        }
        if (i.grams <= 0) {
          throw ArgumentError('recipe ${r.id}: ingredient grams positive');
        }
      }
    }
  }

  /// Declared sample data (see [sukoonKitchenSampleV37]).
  factory SukoonKitchenStateV37.demo() => sukoonKitchenSampleV37();

  final List<SukoonRecipeV37> recipes;
  final List<SukoonPantryItemV37> pantry;

  String get expiryHonestyAr => sukoonKitchenExpiryHonestyArV37;
  int get recipeCount => recipes.length;
  int get pantryCount => pantry.length;

  SukoonRecipeV37? recipeById(String id) {
    for (final SukoonRecipeV37 r in recipes) {
      if (r.id == id) return r;
    }
    return null;
  }

  SukoonPantryItemV37? pantryById(String id) {
    for (final SukoonPantryItemV37 p in pantry) {
      if (p.id == id) return p;
    }
    return null;
  }

  int get pantryGramsTotal =>
      pantry.fold<int>(0, (int s, SukoonPantryItemV37 p) => s + p.gramsOnHand);

  List<SukoonPantryItemV37> get lowStockItems => <SukoonPantryItemV37>[
    for (final SukoonPantryItemV37 p in pantry)
      if (p.isLow) p,
  ];

  int get lowStockCount => lowStockItems.length;

  List<SukoonPantryItemV37> get expiredItems => <SukoonPantryItemV37>[
    for (final SukoonPantryItemV37 p in pantry)
      if (p.isExpired) p,
  ];

  int get expiredCount => expiredItems.length;

  int get expiringSoonCount => pantry
      .where(
        (SukoonPantryItemV37 p) => p.expiryBand == SukoonExpiryBandV37.soon,
      )
      .length;

  int countInBand(SukoonExpiryBandV37 band) =>
      pantry.where((SukoonPantryItemV37 p) => p.expiryBand == band).length;

  List<int> get expiryBandCounts => <int>[
    for (final SukoonExpiryBandV37 b in SukoonExpiryBandV37.values)
      countInBand(b),
  ];

  /// Expiry-band shares in basis points, largest-remainder,
  /// summing to exactly 10000 whenever the pantry is stocked.
  List<int> get expiryShareBasisPoints =>
      sukoonBasisPointSharesV37(expiryBandCounts);

  /// Needed grams per pantry item for one recipe at
  /// [servings] (defaults to its base servings).
  Map<String, int> neededGramsFor(SukoonRecipeV37 recipe, {int? servings}) {
    final int target = servings ?? recipe.baseServings;
    return <String, int>{
      for (final SukoonRecipeIngredientV37 i in recipe.ingredients)
        i.pantryItemId: recipe.scaledGrams(i, target),
    };
  }

  /// Missing grams per item for one recipe; zero when stocked.
  Map<String, int> missingGramsByItem(
    SukoonRecipeV37 recipe, {
    int? servings,
  }) => <String, int>{
    for (final MapEntry<String, int> e in neededGramsFor(
      recipe,
      servings: servings,
    ).entries)
      e.key: math.max(0, e.value - (pantryById(e.key)?.gramsOnHand ?? 0)),
  };

  int missingGramsFor(SukoonRecipeV37 recipe, {int? servings}) =>
      missingGramsByItem(
        recipe,
        servings: servings,
      ).values.fold<int>(0, (int s, int v) => s + v);

  int availableIngredientCount(SukoonRecipeV37 recipe, {int? servings}) =>
      missingGramsByItem(
        recipe,
        servings: servings,
      ).values.where((int v) => v == 0).length;

  /// Stocked ingredients over all ingredients, exact permille.
  int canCookPermille(SukoonRecipeV37 recipe, {int? servings}) =>
      sukoonPermilleV37(
        availableIngredientCount(recipe, servings: servings),
        recipe.ingredients.length,
      );

  bool canCook(SukoonRecipeV37 recipe, {int? servings}) =>
      missingGramsFor(recipe, servings: servings) == 0;

  int get cookableRecipeCount =>
      recipes.where((SukoonRecipeV37 r) => canCook(r)).length;

  int get cookablePermille =>
      sukoonPermilleV37(cookableRecipeCount, recipeCount);

  /// Aggregate need across every recipe at base servings,
  /// minus what is on hand: the shopping list, largest
  /// missing grams first, ties by item id.
  List<SukoonShoppingNeedV37> get shoppingList {
    final Map<String, int> need = <String, int>{};
    for (final SukoonRecipeV37 r in recipes) {
      for (final MapEntry<String, int> e in neededGramsFor(r).entries) {
        need[e.key] = (need[e.key] ?? 0) + e.value;
      }
    }
    final List<SukoonShoppingNeedV37> out =
        <SukoonShoppingNeedV37>[
          for (final MapEntry<String, int> e in need.entries)
            if (e.value > (pantryById(e.key)?.gramsOnHand ?? 0))
              SukoonShoppingNeedV37(
                itemId: e.key,
                labelAr: pantryById(e.key)?.labelAr ?? e.key,
                neededGrams: e.value,
                onHandGrams: pantryById(e.key)?.gramsOnHand ?? 0,
                missingGrams: e.value - (pantryById(e.key)?.gramsOnHand ?? 0),
              ),
        ]..sort((SukoonShoppingNeedV37 a, SukoonShoppingNeedV37 b) {
          final int c = b.missingGrams.compareTo(a.missingGrams);
          return c != 0 ? c : a.itemId.compareTo(b.itemId);
        });
    return List<SukoonShoppingNeedV37>.unmodifiable(out);
  }

  int get shoppingItemCount => shoppingList.length;

  int get shoppingMissingGrams => shoppingList.fold<int>(
    0,
    (int s, SukoonShoppingNeedV37 n) => s + n.missingGrams,
  );

  int get cookedTotal =>
      recipes.fold<int>(0, (int s, SukoonRecipeV37 r) => s + r.cookedCount);

  int get favoriteCount =>
      recipes.where((SukoonRecipeV37 r) => r.favorite).length;

  int get averageRecipeMinutes => recipeCount == 0
      ? 0
      : recipes.fold<int>(
              0,
              (int s, SukoonRecipeV37 r) => s + r.totalMinutes,
            ) ~/
            recipeCount;

  SukoonKitchenStateV37 copyWith({
    List<SukoonRecipeV37>? recipes,
    List<SukoonPantryItemV37>? pantry,
  }) => SukoonKitchenStateV37(
    recipes: recipes ?? this.recipes,
    pantry: pantry ?? this.pantry,
  );

  List<String> get copyLines => <String>[
    'المطبخ: ${sukoonFormatIntArV37(recipeCount)} وصفات و'
        '${sukoonFormatIntArV37(pantryCount)} أصناف مخزون مجموعها '
        '${sukoonFormatGramsArV37(pantryGramsTotal)}، و'
        '${sukoonFormatIntArV37(cookableRecipeCount)} وصفات تتطبخ دلوقتي '
        '(${sukoonFormatPermilleArV37(cookablePermille)})',
    'قائمة التسوق: ${sukoonFormatIntArV37(shoppingItemCount)} أصناف ناقصة '
        'بمجموع ${sukoonFormatGramsArV37(shoppingMissingGrams)} عشان '
        'الوصفات كلها تتعمل مرة واحدة بحصصها الأساسية',
    'أصناف قليلة: ${sukoonFormatIntArV37(lowStockCount)}، وعدّى تاريخها '
        'المسجل: ${sukoonFormatIntArV37(expiredCount)}، وتنتهي خلال '
        '٣ أيام: ${sukoonFormatIntArV37(expiringSoonCount)}',
    'توزيع الانتهاء: عدّى '
        '${sukoonFormatBasisPointsArV37(expiryShareBasisPoints[0])}، قريب '
        '${sukoonFormatBasisPointsArV37(expiryShareBasisPoints[1])}، أسبوع '
        '${sukoonFormatBasisPointsArV37(expiryShareBasisPoints[2])}، لسه بدري '
        '${sukoonFormatBasisPointsArV37(expiryShareBasisPoints[3])}',
    'اتطبخ من الدفتر ${sukoonFormatIntArV37(cookedTotal)} مرة، والمفضلة '
        '${sukoonFormatIntArV37(favoriteCount)} وصفات، ومتوسط وقت الوصفة '
        '${sukoonFormatMinutesArV37(averageRecipeMinutes)}',
    sukoonKitchenExpiryHonestyArV37,
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV37(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'recipes': _jsonList(recipes, (SukoonRecipeV37 r) => r.toJson()),
    'pantry': _jsonList(pantry, (SukoonPantryItemV37 p) => p.toJson()),
  };

  factory SukoonKitchenStateV37.fromJson(Map<String, Object?> json) =>
      SukoonKitchenStateV37(
        recipes: _fromJsonList(json['recipes'], SukoonRecipeV37.fromJson),
        pantry: _fromJsonList(json['pantry'], SukoonPantryItemV37.fromJson),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonKitchenStateV37 &&
      _listEq(other.recipes, recipes) &&
      _listEq(other.pantry, pantry);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(recipes), Object.hashAll(pantry));
}

/// Deterministic sample: أربع وصفات وعشرة أصناف مجموعها
/// ٧٬٣٩٠ جم، ثلاث وصفات تتطبخ دلوقتي (٧٥٠ بالألف)،
/// والأومليت ناقصه ٨٠ جم، وقائمة التسوق ثلاثة أصناف بـ١١٠ جم.
/// Sample data, labelled as such wherever it is shown.
SukoonKitchenStateV37 sukoonKitchenSampleV37() => SukoonKitchenStateV37(
  recipes: <SukoonRecipeV37>[
    SukoonRecipeV37(
      id: 'koshari',
      labelAr: 'كشري بيتي',
      noteAr: 'أرز وعدس وبصل محمر وصلصة طماطم',
      baseServings: 4,
      prepMinutes: 20,
      cookMinutes: 45,
      ingredients: const <SukoonRecipeIngredientV37>[
        SukoonRecipeIngredientV37(pantryItemId: 'rice', grams: 400),
        SukoonRecipeIngredientV37(pantryItemId: 'lentils', grams: 300),
        SukoonRecipeIngredientV37(pantryItemId: 'onion', grams: 200),
        SukoonRecipeIngredientV37(pantryItemId: 'tomato', grams: 300),
        SukoonRecipeIngredientV37(pantryItemId: 'oil', grams: 60),
      ],
      cookedCount: 6,
      favorite: true,
    ),
    SukoonRecipeV37(
      id: 'chicken-rice',
      labelAr: 'فراخ وأرز',
      noteAr: 'فراخ متبلة على أرز ببصل',
      baseServings: 4,
      prepMinutes: 15,
      cookMinutes: 40,
      ingredients: const <SukoonRecipeIngredientV37>[
        SukoonRecipeIngredientV37(pantryItemId: 'chicken', grams: 800),
        SukoonRecipeIngredientV37(pantryItemId: 'rice', grams: 400),
        SukoonRecipeIngredientV37(pantryItemId: 'onion', grams: 150),
        SukoonRecipeIngredientV37(pantryItemId: 'oil', grams: 40),
      ],
      cookedCount: 4,
      favorite: false,
    ),
    SukoonRecipeV37(
      id: 'omelette',
      labelAr: 'أومليت بالجبنة',
      noteAr: 'بيض وجبنة وطماطم للفطار',
      baseServings: 2,
      prepMinutes: 5,
      cookMinutes: 10,
      ingredients: const <SukoonRecipeIngredientV37>[
        SukoonRecipeIngredientV37(pantryItemId: 'eggs', grams: 240),
        SukoonRecipeIngredientV37(pantryItemId: 'cheese', grams: 80),
        SukoonRecipeIngredientV37(pantryItemId: 'milk', grams: 100),
        SukoonRecipeIngredientV37(pantryItemId: 'tomato', grams: 150),
      ],
      cookedCount: 9,
      favorite: true,
    ),
    SukoonRecipeV37(
      id: 'flatbread',
      labelAr: 'عيش بلدي',
      noteAr: 'دقيق وزيت وعجن وخبز على الطاسة',
      baseServings: 6,
      prepMinutes: 30,
      cookMinutes: 20,
      ingredients: const <SukoonRecipeIngredientV37>[
        SukoonRecipeIngredientV37(pantryItemId: 'flour', grams: 600),
        SukoonRecipeIngredientV37(pantryItemId: 'oil', grams: 30),
      ],
      cookedCount: 2,
      favorite: false,
    ),
  ],
  pantry: const <SukoonPantryItemV37>[
    SukoonPantryItemV37(
      id: 'rice',
      labelAr: 'أرز',
      gramsOnHand: 1800,
      expiresInDays: 60,
      minGrams: 500,
    ),
    SukoonPantryItemV37(
      id: 'lentils',
      labelAr: 'عدس',
      gramsOnHand: 700,
      expiresInDays: 45,
      minGrams: 300,
    ),
    SukoonPantryItemV37(
      id: 'tomato',
      labelAr: 'طماطم',
      gramsOnHand: 900,
      expiresInDays: 2,
      minGrams: 400,
    ),
    SukoonPantryItemV37(
      id: 'onion',
      labelAr: 'بصل',
      gramsOnHand: 650,
      expiresInDays: 9,
      minGrams: 300,
    ),
    SukoonPantryItemV37(
      id: 'chicken',
      labelAr: 'فراخ',
      gramsOnHand: 1200,
      expiresInDays: 1,
      minGrams: 500,
    ),
    SukoonPantryItemV37(
      id: 'oil',
      labelAr: 'زيت',
      gramsOnHand: 100,
      expiresInDays: 90,
      minGrams: 200,
    ),
    SukoonPantryItemV37(
      id: 'flour',
      labelAr: 'دقيق',
      gramsOnHand: 1500,
      expiresInDays: 30,
      minGrams: 500,
    ),
    SukoonPantryItemV37(
      id: 'milk',
      labelAr: 'لبن',
      gramsOnHand: 300,
      expiresInDays: -1,
      minGrams: 300,
    ),
    SukoonPantryItemV37(
      id: 'eggs',
      labelAr: 'بيض',
      gramsOnHand: 180,
      expiresInDays: 5,
      minGrams: 240,
    ),
    SukoonPantryItemV37(
      id: 'cheese',
      labelAr: 'جبنة',
      gramsOnHand: 60,
      expiresInDays: 4,
      minGrams: 200,
    ),
  ],
);

/// Owns the kitchen mutations. Cooking deducts the exact
/// scaled grams and increments the cooked count, or refuses
/// by name when any ingredient is short — stock never goes
/// negative to make a recipe look cookable.
class SukoonKitchenControllerV37 extends ChangeNotifier {
  SukoonKitchenControllerV37([SukoonKitchenStateV37? initial])
    : _state = initial ?? sukoonKitchenSampleV37();

  SukoonKitchenStateV37 _state;
  SukoonKitchenStateV37 get state => _state;

  void _replace(SukoonKitchenStateV37 next) {
    _state = next;
    notifyListeners();
  }

  SukoonKitchenResultV37 cookRecipe(String recipeId, {int? servings}) {
    final SukoonRecipeV37? recipe = _state.recipeById(recipeId);
    if (recipe == null) return SukoonKitchenResultV37.refusedUnknownRecipe;
    final int target = servings ?? recipe.baseServings;
    if (target <= 0) return SukoonKitchenResultV37.refusedInvalidServings;
    if (!_state.canCook(recipe, servings: target)) {
      return SukoonKitchenResultV37.refusedInsufficientStock;
    }
    final Map<String, int> need = _state.neededGramsFor(
      recipe,
      servings: target,
    );
    _replace(
      _state.copyWith(
        recipes: <SukoonRecipeV37>[
          for (final SukoonRecipeV37 r in _state.recipes)
            if (r.id == recipeId)
              r.copyWith(cookedCount: r.cookedCount + 1)
            else
              r,
        ],
        pantry: <SukoonPantryItemV37>[
          for (final SukoonPantryItemV37 p in _state.pantry)
            if (need.containsKey(p.id))
              p.copyWith(gramsOnHand: p.gramsOnHand - need[p.id]!)
            else
              p,
        ],
      ),
    );
    return SukoonKitchenResultV37.cooked;
  }

  SukoonKitchenResultV37 restock(String itemId, int grams) {
    final SukoonPantryItemV37? item = _state.pantryById(itemId);
    if (item == null) return SukoonKitchenResultV37.refusedUnknownItem;
    if (grams <= 0) return SukoonKitchenResultV37.refusedInvalidGrams;
    _replace(
      _state.copyWith(
        pantry: <SukoonPantryItemV37>[
          for (final SukoonPantryItemV37 p in _state.pantry)
            if (p.id == itemId)
              p.copyWith(gramsOnHand: p.gramsOnHand + grams)
            else
              p,
        ],
      ),
    );
    return SukoonKitchenResultV37.restocked;
  }

  SukoonKitchenResultV37 toggleFavorite(String recipeId) {
    final SukoonRecipeV37? recipe = _state.recipeById(recipeId);
    if (recipe == null) return SukoonKitchenResultV37.refusedUnknownRecipe;
    _replace(
      _state.copyWith(
        recipes: <SukoonRecipeV37>[
          for (final SukoonRecipeV37 r in _state.recipes)
            if (r.id == recipeId) r.copyWith(favorite: !r.favorite) else r,
        ],
      ),
    );
    return SukoonKitchenResultV37.favoriteToggled;
  }

  SukoonKitchenResultV37 addPantryItem(SukoonPantryItemV37 item) {
    if (_state.pantryById(item.id) != null) {
      return SukoonKitchenResultV37.refusedDuplicateId;
    }
    if (item.gramsOnHand < 0 || item.minGrams < 0) {
      return SukoonKitchenResultV37.refusedInvalidGrams;
    }
    _replace(
      _state.copyWith(pantry: <SukoonPantryItemV37>[..._state.pantry, item]),
    );
    return SukoonKitchenResultV37.itemAdded;
  }

  void reset(SukoonKitchenStateV37 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Ledger widgets — calm solid surfaces; island pill is the functional glass
// ---------------------------------------------------------------------------

/// Petal corner (v26/v28 mark): three generous corners, one
/// tight bottom-end corner trailing the reading direction.
BorderRadiusDirectional _petalV37(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

class _SectionRuleV37 extends StatelessWidget {
  const _SectionRuleV37({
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
class _ProgressBarV37 extends StatelessWidget {
  const _ProgressBarV37({required this.fraction, required this.palette});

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
          borderRadius: _petalV37(8),
          border: Border.all(color: palette.hairline),
        ),
        child: FractionallySizedBox(
          widthFactor: fraction.clamp(0.0, 1.0),
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: _petalV37(8),
            ),
          ),
        ),
      ),
    );
  }
}

/// A 48px tap chip with a written label. Text, not icons.
class _TapChipV37 extends StatelessWidget {
  const _TapChipV37({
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
            borderRadius: _petalV37(20),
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
class _LedgerRowV37 extends StatelessWidget {
  const _LedgerRowV37({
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
class _KitScaffoldV37 extends StatelessWidget {
  const _KitScaffoldV37({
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
abstract class _KitStateV37<W extends StatefulWidget, C extends ChangeNotifier>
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

/// The social-travel kit as an interactive ledger: budget hero
/// in exact permille, member balances that sum to zero,
/// expenses whose chips remove them, itinerary stops that
/// toggle, and the settlement plan with the privacy note in
/// full. Pass [controller] to own the state.
class SukoonSocialTravelKitV37 extends StatefulWidget {
  const SukoonSocialTravelKitV37({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonSocialTravelControllerV37? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonSocialTravelKitV37> createState() =>
      _SukoonSocialTravelKitV37State();
}

class _SukoonSocialTravelKitV37State
    extends
        _KitStateV37<
          SukoonSocialTravelKitV37,
          SukoonSocialTravelControllerV37
        > {
  @override
  SukoonSocialTravelControllerV37 createController() =>
      SukoonSocialTravelControllerV37();

  @override
  SukoonSocialTravelControllerV37? get providedController => widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  String _name(String id) => controller.state.memberById(id)?.nameAr ?? id;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonSocialTravelStateV37 s = controller.state;
    return _KitScaffoldV37(
      palette: palette,
      islandAr:
          'اتصرف ${sukoonFormatPermilleArV37(s.budgetPermille)} من الميزانية · '
          'تسوية ${sukoonFormatIntArV37(s.settlementTransfers.length)} تحويلات',
      eyebrowAr: 'سكون · الإصدار ٣٧ · السفر الجماعي',
      titleAr:
          'رحلة ${s.destinationAr}: ${sukoonFormatPiastresArV37(s.totalSpentPiastres)}',
      ledeAr:
          '${sukoonFormatIntArV37(s.memberCount)} أعضاء و'
          '${sukoonFormatIntArV37(s.expenseCount)} مصاريف بالقرش، والأرصدة '
          'مجموعها صفر بالضبط. بيانات تجريبية، والأزرار بتغيّر السجل فعلًا.',
      numeral: '37',
      children: <Widget>[
        SukoonHeroTileV28(
          label:
              'الميزانية ${sukoonFormatPiastresArV37(s.budgetPiastres)} '
              'لـ${sukoonFormatIntArV37(s.tripDays)} أيام',
          value:
              'باقي ${sukoonFormatPiastresArV37(s.remainingBudgetPiastres)} '
              '(${sukoonFormatPermilleArV37(s.budgetPermille)} اتصرف)',
          caption:
              'متوسط المصروف على العضو '
              '${sukoonFormatPiastresArV37(s.averageSpentPerMemberPiastres)} · '
              'الخطة ${sukoonFormatPermilleArV37(s.itineraryPermille)} بالدقائق',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV37(fraction: s.budgetPermille / 1000, palette: palette),
        const SizedBox(height: 28),
        _SectionRuleV37(
          titleAr: 'أرصدة الأعضاء',
          trailingAr: 'المجموع صفر بالقرش',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.members.length; i++)
          _LedgerRowV37(
            key: ValueKey<String>('v37-trip-member-${s.members[i].id}'),
            labelAr: s.members[i].nameAr,
            noteAr:
                'دفع ${sukoonFormatPiastresArV37(s.paidByPiastres(s.members[i].id))} · '
                'نصيبه ${sukoonFormatPiastresArV37(s.owedByPiastres(s.members[i].id))}',
            valueAr: s.balanceOfPiastres(s.members[i].id) >= 0
                ? 'ليه ${sukoonFormatPiastresArV37(s.balanceOfPiastres(s.members[i].id))}'
                : 'عليه ${sukoonFormatPiastresArV37(-s.balanceOfPiastres(s.members[i].id))}',
            palette: palette,
            valueAccent: s.balanceOfPiastres(s.members[i].id) > 0,
            showHairline: i < s.members.length - 1,
          ),
        const SizedBox(height: 28),
        _SectionRuleV37(
          titleAr: 'المصاريف المشتركة',
          trailingAr:
              'إقامة ${sukoonFormatBasisPointsArV37(s.categoryShareBasisPoints[0])} · '
              'أكل ${sukoonFormatBasisPointsArV37(s.categoryShareBasisPoints[1])}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.expenses.length; i++)
          _LedgerRowV37(
            key: ValueKey<String>('v37-trip-expense-${s.expenses[i].id}'),
            labelAr: s.expenses[i].labelAr,
            noteAr:
                '${s.expenses[i].category.labelAr} · دفع ${_name(s.expenses[i].payerId)} · '
                'على ${sukoonFormatIntArV37(s.expenses[i].participantIds.length)} أعضاء',
            valueAr: s.expenses[i].amountLabelAr,
            palette: palette,
            showHairline: i < s.expenses.length - 1,
            chips: <Widget>[
              _TapChipV37(
                key: ValueKey<String>(
                  'v37-trip-expense-remove-${s.expenses[i].id}',
                ),
                labelAr: 'امسح المصروف ده',
                palette: palette,
                onTap: () =>
                    _event(controller.removeExpense(s.expenses[i].id).labelAr),
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV37(
          titleAr: 'خطة الرحلة',
          trailingAr:
              '${sukoonFormatIntArV37(s.doneStopCount)} من '
              '${sukoonFormatIntArV37(s.stopCount)} محطات خلصت',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.stops.length; i++)
          _LedgerRowV37(
            key: ValueKey<String>('v37-trip-stop-${s.stops[i].id}'),
            labelAr: s.stops[i].labelAr,
            noteAr:
                '${s.stops[i].dayLabelAr} · '
                '${sukoonFormatMinutesArV37(s.stops[i].plannedMinutes)} مخططة',
            valueAr: s.stops[i].done ? 'خلصت' : 'لسه',
            palette: palette,
            valueAccent: s.stops[i].done,
            showHairline: i < s.stops.length - 1,
            chips: <Widget>[
              _TapChipV37(
                key: ValueKey<String>('v37-trip-stop-toggle-${s.stops[i].id}'),
                labelAr: s.stops[i].done ? 'رجعها لسه' : 'علّمها خلصت',
                palette: palette,
                filled: s.stops[i].done,
                onTap: () =>
                    _event(controller.toggleStop(s.stops[i].id).labelAr),
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV37(
          titleAr: 'التسوية',
          trailingAr:
              'مجموعها ${sukoonFormatPiastresArV37(s.settlementTotalPiastres)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.settlementTransfers.isEmpty)
          Text(
            'مفيش تحويلات: كل الأرصدة صفر أصلًا.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.settlementTransfers.length; i++)
          _LedgerRowV37(
            key: ValueKey<String>(
              'v37-trip-transfer-${s.settlementTransfers[i].fromId}-'
              '${s.settlementTransfers[i].toId}',
            ),
            labelAr:
                '${_name(s.settlementTransfers[i].fromId)} يدفع '
                '${_name(s.settlementTransfers[i].toId)}',
            noteAr: 'تحويل تسوية محسوب من الأرصدة، التنفيذ بره التطبيق',
            valueAr: s.settlementTransfers[i].amountLabelAr,
            palette: palette,
            showHairline: i < s.settlementTransfers.length - 1,
          ),
        const SizedBox(height: 20),
        Text(
          sukoonSocialTravelPrivacyArV37,
          style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
        ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: 'ضيف مصروف تجريبي ١٠٠ ج.م على الكل',
          palette: palette,
          onTap: () {
            int n = s.expenseCount + 1;
            while (s.expenseById('extra-$n') != null) {
              n++;
            }
            _event(
              controller
                  .addExpense(
                    SukoonTripExpenseV37(
                      id: 'extra-$n',
                      labelAr: 'مصروف تجريبي من الشاشة',
                      payerId: s.members.first.id,
                      amountPiastres: 10000,
                      participantIds: <String>[
                        for (final SukoonTripMemberV37 m in s.members) m.id,
                      ],
                      category: SukoonTripExpenseCategoryV37.food,
                      daysAgo: 0,
                    ),
                  )
                  .labelAr,
            );
          },
        ),
      ],
    );
  }
}

/// The language-learning kit as an interactive ledger: due
/// hero, review queue whose chips answer correct or wrong,
/// box distribution in basis points, study sessions, and the
/// honesty note in full. Pass [controller] to own the state.
class SukoonLanguageLearningKitV37 extends StatefulWidget {
  const SukoonLanguageLearningKitV37({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonLanguageLearningControllerV37? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonLanguageLearningKitV37> createState() =>
      _SukoonLanguageLearningKitV37State();
}

class _SukoonLanguageLearningKitV37State
    extends
        _KitStateV37<
          SukoonLanguageLearningKitV37,
          SukoonLanguageLearningControllerV37
        > {
  @override
  SukoonLanguageLearningControllerV37 createController() =>
      SukoonLanguageLearningControllerV37();

  @override
  SukoonLanguageLearningControllerV37? get providedController =>
      widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonLanguageLearningStateV37 s = controller.state;
    return _KitScaffoldV37(
      palette: palette,
      islandAr:
          'مستحق ${sukoonFormatIntArV37(s.dueCount)} بطاقات · احتفاظ '
          '${sukoonFormatPermilleArV37(s.retentionPermille)}',
      eyebrowAr: 'سكون · الإصدار ٣٧ · تعلم لغة',
      titleAr:
          '${s.languageLabelAr}: ${sukoonFormatIntArV37(s.dueCount)} بطاقات مستحقة',
      ledeAr:
          'احتفاظ ${sukoonFormatPermilleArV37(s.retentionPermille)} من '
          '${sukoonFormatIntArV37(s.totalReviews)} مراجعة مسجلة، وسلسلة '
          'مذاكرة ${sukoonFormatIntArV37(s.currentStreak)} أيام. '
          'بيانات تجريبية، والأزرار بتغيّر السجل فعلًا.',
      numeral: '37',
      children: <Widget>[
        SukoonHeroTileV28(
          label: 'هدف النهارده ${sukoonFormatMinutesArV37(s.dailyGoalMinutes)}',
          value:
              'ذاكرت ${sukoonFormatMinutesArV37(s.todayMinutes)} '
              '(${sukoonFormatPermilleArV37(s.dailyGoalPermille)})',
          caption:
              'إتقان مرجح ${sukoonFormatPermilleArV37(s.weightedMasteryPermille)} · '
              'في الصندوق الخامس ${sukoonFormatIntArV37(s.masteredCount)} من '
              '${sukoonFormatIntArV37(s.cardCount)} بطاقة',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV37(fraction: s.dailyGoalPermille / 1000, palette: palette),
        const SizedBox(height: 28),
        _SectionRuleV37(
          titleAr: 'طابور المراجعة',
          trailingAr: 'متأخرة ${sukoonFormatIntArV37(s.overdueCount)} بطاقات',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.dueCards.isEmpty)
          Text(
            'مفيش بطاقات مستحقة دلوقتي؛ الجاية بعد '
            '${sukoonFormatIntArV37(s.nextDueInDays ?? 0)} أيام.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.dueCards.length; i++)
          _LedgerRowV37(
            key: ValueKey<String>('v37-lang-card-${s.dueCards[i].id}'),
            labelAr: '${s.dueCards[i].word} — ${s.dueCards[i].meaningAr}',
            noteAr:
                'صندوق ${sukoonFormatIntArV37(s.dueCards[i].box)} · '
                '${s.dueCards[i].dueLabelAr} · احتفاظها '
                '${sukoonFormatPermilleArV37(s.dueCards[i].retentionPermille)}',
            valueAr:
                '${sukoonFormatIntArV37(s.dueCards[i].correctReviews)} من '
                '${sukoonFormatIntArV37(s.dueCards[i].reviews)} صح',
            palette: palette,
            valueAccent: s.dueCards[i].isOverdue,
            showHairline: i < s.dueCards.length - 1,
            chips: <Widget>[
              _TapChipV37(
                key: ValueKey<String>('v37-lang-correct-${s.dueCards[i].id}'),
                labelAr: 'جاوبت صح',
                palette: palette,
                filled: true,
                onTap: () => _event(
                  controller
                      .reviewCard(s.dueCards[i].id, correct: true)
                      .labelAr,
                ),
              ),
              _TapChipV37(
                key: ValueKey<String>('v37-lang-wrong-${s.dueCards[i].id}'),
                labelAr: 'جاوبت غلط',
                palette: palette,
                onTap: () => _event(
                  controller
                      .reviewCard(s.dueCards[i].id, correct: false)
                      .labelAr,
                ),
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV37(
          titleAr: 'توزيع الصناديق',
          trailingAr: 'حصص مجموعها مية في المية',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int b = 1; b <= 5; b++)
          _LedgerRowV37(
            key: ValueKey<String>('v37-lang-box-$b'),
            labelAr: 'الصندوق ${sukoonFormatIntArV37(b)}',
            noteAr:
                'المراجعة الجاية بعد '
                '${sukoonFormatIntArV37(sukoonNextIntervalDaysV37(b))} أيام '
                'من إجابة صح',
            valueAr:
                '${sukoonFormatIntArV37(s.countInBox(b))} بطاقات '
                '(${sukoonFormatBasisPointsArV37(s.boxShareBasisPoints[b - 1])})',
            palette: palette,
            valueAccent: b == 5,
            showHairline: b < 5,
          ),
        const SizedBox(height: 28),
        _SectionRuleV37(
          titleAr: 'جلسات المذاكرة',
          trailingAr:
              'دقة ${sukoonFormatPermilleArV37(s.sessionAccuracyPermille)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.sessions.length; i++)
          _LedgerRowV37(
            key: ValueKey<String>('v37-lang-session-${s.sessions[i].id}'),
            labelAr: s.sessions[i].labelAr,
            noteAr:
                '${s.sessions[i].dayLabelAr} · '
                '${sukoonFormatIntArV37(s.sessions[i].correctAnswers)} من '
                '${sukoonFormatIntArV37(s.sessions[i].totalAnswers)} إجابة صح',
            valueAr: sukoonFormatMinutesArV37(s.sessions[i].minutes),
            palette: palette,
            showHairline: i < s.sessions.length - 1,
          ),
        const SizedBox(height: 20),
        Text(
          sukoonLanguageHonestyArV37,
          style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
        ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: 'سجّل جلسة مذاكرة تجريبية ١٠ دقائق',
          palette: palette,
          onTap: () {
            int n = s.sessionCount + 1;
            while (s.sessions.any(
              (SukoonStudySessionV37 t) => t.id == 'extra-$n',
            )) {
              n++;
            }
            _event(
              controller
                  .recordSession(
                    SukoonStudySessionV37(
                      id: 'extra-$n',
                      labelAr: 'جلسة تجريبية من الشاشة',
                      daysAgo: 0,
                      minutes: 10,
                      correctAnswers: 8,
                      totalAnswers: 10,
                    ),
                  )
                  .labelAr,
            );
          },
        ),
      ],
    );
  }
}

/// The kitchen kit as an interactive ledger: cookable hero,
/// recipe rows whose chips cook (deducting grams) or mark a
/// favorite, pantry rows with expiry bands and restock chips,
/// the shopping list, and the expiry honesty note in full.
/// Pass [controller] to own the state.
class SukoonKitchenKitV37 extends StatefulWidget {
  const SukoonKitchenKitV37({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonKitchenControllerV37? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonKitchenKitV37> createState() => _SukoonKitchenKitV37State();
}

class _SukoonKitchenKitV37State
    extends _KitStateV37<SukoonKitchenKitV37, SukoonKitchenControllerV37> {
  @override
  SukoonKitchenControllerV37 createController() => SukoonKitchenControllerV37();

  @override
  SukoonKitchenControllerV37? get providedController => widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonKitchenStateV37 s = controller.state;
    return _KitScaffoldV37(
      palette: palette,
      islandAr:
          'يتطبخ دلوقتي ${sukoonFormatIntArV37(s.cookableRecipeCount)} من '
          '${sukoonFormatIntArV37(s.recipeCount)} وصفات · ناقص تسوق '
          '${sukoonFormatGramsArV37(s.shoppingMissingGrams)}',
      eyebrowAr: 'سكون · الإصدار ٣٧ · المطبخ',
      titleAr:
          'مخزون ${sukoonFormatGramsArV37(s.pantryGramsTotal)} في '
          '${sukoonFormatIntArV37(s.pantryCount)} أصناف',
      ledeAr:
          '${sukoonFormatIntArV37(s.cookableRecipeCount)} وصفات تتطبخ '
          'بالجرامات الموجودة، و${sukoonFormatIntArV37(s.lowStockCount)} '
          'أصناف قليلة. بيانات تجريبية، والأزرار بتغيّر السجل فعلًا.',
      numeral: '37',
      children: <Widget>[
        SukoonHeroTileV28(
          label: 'وصفات جاهزة للطبخ بحصصها الأساسية',
          value:
              '${sukoonFormatIntArV37(s.cookableRecipeCount)} من '
              '${sukoonFormatIntArV37(s.recipeCount)} '
              '(${sukoonFormatPermilleArV37(s.cookablePermille)})',
          caption:
              'قائمة التسوق ${sukoonFormatIntArV37(s.shoppingItemCount)} أصناف '
              'بـ${sukoonFormatGramsArV37(s.shoppingMissingGrams)} ناقصة · '
              'اتطبخ ${sukoonFormatIntArV37(s.cookedTotal)} مرة من الدفتر',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV37(fraction: s.cookablePermille / 1000, palette: palette),
        const SizedBox(height: 28),
        _SectionRuleV37(
          titleAr: 'الوصفات',
          trailingAr: 'المفضلة ${sukoonFormatIntArV37(s.favoriteCount)} وصفات',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.recipes.length; i++)
          _LedgerRowV37(
            key: ValueKey<String>('v37-kitchen-recipe-${s.recipes[i].id}'),
            labelAr:
                '${s.recipes[i].labelAr}${s.recipes[i].favorite ? ' · مفضلة' : ''}',
            noteAr:
                '${s.recipes[i].noteAr} · '
                '${sukoonFormatIntArV37(s.recipes[i].baseServings)} حصص · '
                '${sukoonFormatMinutesArV37(s.recipes[i].totalMinutes)} · '
                'اتطبخت ${sukoonFormatIntArV37(s.recipes[i].cookedCount)} مرة',
            valueAr: s.canCook(s.recipes[i])
                ? 'جاهزة (${sukoonFormatPermilleArV37(s.canCookPermille(s.recipes[i]))})'
                : 'ناقص ${sukoonFormatGramsArV37(s.missingGramsFor(s.recipes[i]))}',
            palette: palette,
            valueAccent: s.canCook(s.recipes[i]),
            showHairline: i < s.recipes.length - 1,
            chips: <Widget>[
              _TapChipV37(
                key: ValueKey<String>('v37-kitchen-cook-${s.recipes[i].id}'),
                labelAr: 'اطبخها بحصصها الأساسية',
                palette: palette,
                filled: s.canCook(s.recipes[i]),
                onTap: () =>
                    _event(controller.cookRecipe(s.recipes[i].id).labelAr),
              ),
              _TapChipV37(
                key: ValueKey<String>(
                  'v37-kitchen-favorite-${s.recipes[i].id}',
                ),
                labelAr: s.recipes[i].favorite
                    ? 'شيل من المفضلة'
                    : 'حط في المفضلة',
                palette: palette,
                onTap: () =>
                    _event(controller.toggleFavorite(s.recipes[i].id).labelAr),
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV37(
          titleAr: 'المخزون',
          trailingAr:
              'عدّى تاريخه ${sukoonFormatIntArV37(s.expiredCount)} · '
              'ينتهي قريب ${sukoonFormatIntArV37(s.expiringSoonCount)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.pantry.length; i++)
          _LedgerRowV37(
            key: ValueKey<String>('v37-kitchen-pantry-${s.pantry[i].id}'),
            labelAr: s.pantry[i].labelAr,
            noteAr:
                '${s.pantry[i].expiryLabelAr} · حد القلة '
                '${sukoonFormatGramsArV37(s.pantry[i].minGrams)}'
                '${s.pantry[i].isLow ? ' · قليل دلوقتي' : ''}',
            valueAr: sukoonFormatGramsArV37(s.pantry[i].gramsOnHand),
            palette: palette,
            valueAccent: s.pantry[i].isLow,
            showHairline: i < s.pantry.length - 1,
            chips: <Widget>[
              _TapChipV37(
                key: ValueKey<String>('v37-kitchen-restock-${s.pantry[i].id}'),
                labelAr: 'زوّد ٥٠٠ جم',
                palette: palette,
                onTap: () =>
                    _event(controller.restock(s.pantry[i].id, 500).labelAr),
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV37(
          titleAr: 'قائمة التسوق',
          trailingAr: 'للوصفات كلها مرة واحدة',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.shoppingList.isEmpty)
          Text(
            'مفيش ناقص: المخزون مكفي الوصفات كلها بحصصها الأساسية.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.shoppingList.length; i++)
          _LedgerRowV37(
            key: ValueKey<String>(
              'v37-kitchen-shopping-${s.shoppingList[i].itemId}',
            ),
            labelAr: s.shoppingList[i].labelAr,
            noteAr:
                'محتاج ${sukoonFormatGramsArV37(s.shoppingList[i].neededGrams)} · '
                'موجود ${sukoonFormatGramsArV37(s.shoppingList[i].onHandGrams)}',
            valueAr:
                'ناقص ${sukoonFormatGramsArV37(s.shoppingList[i].missingGrams)}',
            palette: palette,
            showHairline: i < s.shoppingList.length - 1,
          ),
        const SizedBox(height: 20),
        Text(
          sukoonKitchenExpiryHonestyArV37,
          style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
        ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: s.lowStockItems.isEmpty
              ? 'المخزون فوق حد القلة كله'
              : 'زوّد أول صنف قليل (${s.lowStockItems.first.labelAr}) ٥٠٠ جم',
          palette: palette,
          onTap: () {
            if (s.lowStockItems.isEmpty) {
              _event('مفيش أصناف قليلة تتزود دلوقتي');
              return;
            }
            _event(controller.restock(s.lowStockItems.first.id, 500).labelAr);
          },
        ),
      ],
    );
  }
}
