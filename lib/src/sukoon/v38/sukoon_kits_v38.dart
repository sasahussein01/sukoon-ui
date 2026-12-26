// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v38 — games / podcast / social maps kits as
/// working ledgers: the twenty-second, twenty-third and
/// twenty-fourth kits.
///
/// v30–v37 built twenty-one kits and their templates. v38
/// adds three play-and-place domains at the same depth: a
/// pure-Dart immutable state class with JSON, a
/// [ChangeNotifier] controller that owns the mutations
/// (refusals are named values, never silent no-ops), and one
/// ledger widget whose taps drive the controller, light and
/// dark.
///
///  * Games ([SukoonGamesStateV38]): recorded sessions whose
///    scores are whole points against a declared maximum per
///    session, so score permille, win permille and category
///    score shares (largest-remainder basis points summing
///    to exactly 10000) are derived, never typed beside the
///    record. Streaks count consecutive recorded days,
///    achievements unlock exactly when recorded progress
///    reaches the declared target, and the level is whole
///    ٢٥٠٠-point bands of the recorded total. The honesty
///    note says these figures describe recorded sessions,
///    not a certified rank or anyone else's leaderboard.
///  * Podcast ([SukoonPodcastStateV38]): episodes in whole
///    seconds with a recorded position, downloads in whole
///    bytes against a declared storage budget (basis points
///    of the budget, exact), a play queue whose remaining
///    seconds are re-timed at the declared speed permille
///    with ceiling division, and finished episodes counted
///    from position reaching duration. The honesty note is
///    plain: this ledger records positions and downloads;
///    streaming, downloading and playback belong to the
///    host app's audio adapter, not to this kit.
///  * Social maps ([SukoonSocialMapsStateV38]): saved
///    places and check-ins with NO precise coordinates
///    stored anywhere — a place is a name and an approximate
///    area, sharing is off by default, and any shared
///    check-in is blurred to a declared approximate radius
///    of at least ١٠٠ metres. Category shares are
///    largest-remainder basis points summing to exactly
///    10000, and while sharing is off the effectively-shared
///    count is exactly zero whatever visibility was intended.
///
/// Identity unchanged: calm solid surfaces; glass functional
/// only (the black island pill here; dock/sheets/media in
/// the full library); one sage accent with the gold seed as
/// a micro-accent shape; petal corner, Arabic editorial
/// ledger; no glow, blobs, gradient headlines, emoji icons,
/// cards in cards, or identical trios; Arabic RTL first,
/// body line-height 1.8, no letter-spacing on Arabic,
/// spacing on the 4px grid. Each state exposes `auditInput`
/// so `SukoonSlopAudit.check` can re-verify the composition.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v37/sukoon_kits_v37.dart';

/// Version stamp for v38 kits.
const String sukoonKitsV38Version = '38.0.0';

/// Arabic-Indic digits (٠١٢٣) for any value's string form.
String sukoonArabicDigitsV38(Object input) => sukoonArabicDigitsV37(input);

/// Grouped integer with Arabic thousands separator: «١٬٢٣٤٬٥٦٧».
String sukoonFormatIntArV38(int value) => sukoonFormatIntArV37(value);

/// Basis points as a percentage: 4396 → «٤٣٫٩٪».
String sukoonFormatBasisPointsArV38(int basisPoints) =>
    sukoonFormatBasisPointsArV37(basisPoints);

/// Permille as a percentage: 830 → «٨٣٪», 638 → «٦٣٫٨٪».
String sukoonFormatPermilleArV38(int permille) =>
    sukoonFormatPermilleArV37(permille);

/// Exact permille of [part] over [whole]: floor, 0 when
/// [whole] is not positive. 2 of 3 is 666‰, never 667.
int sukoonPermilleV38(int part, int whole) => sukoonPermilleV37(part, whole);

/// Largest-remainder basis-point shares summing to exactly
/// 10000 whenever the total weight is positive.
List<int> sukoonBasisPointSharesV38(List<int> weights) =>
    sukoonBasisPointSharesV37(weights);

/// Minutes as «٢ س ٥١ د»; whole hours stay whole («٢ س»).
String sukoonFormatMinutesArV38(int minutes) =>
    sukoonFormatMinutesArV37(minutes);

/// Ceiling division for non-negative [a] and positive [b].
int sukoonCeilDivV38(int a, int b) => sukoonCeilDivV37(a, b);

/// Whole seconds as «٥١ د ٤٠ ث»; whole minutes stay whole.
String sukoonFormatSecondsArV38(int seconds) =>
    sukoonFormatSecondsArV37(seconds);

/// Current streak from a set of `daysAgo` values (see v37).
int sukoonCurrentStreakV38(Set<int> daysAgo) => sukoonCurrentStreakV37(daysAgo);

/// Longest run of consecutive days in a set of `daysAgo`.
int sukoonLongestStreakV38(Set<int> daysAgo) => sukoonLongestStreakV37(daysAgo);

String _exactScaledAr(int value, int scale) {
  final int whole = value ~/ scale;
  final int rest = value % scale;
  if (rest == 0) return sukoonFormatIntArV38(whole);
  final int digits = scale.toString().length - 1;
  String frac = rest.toString().padLeft(digits, '0');
  while (frac.endsWith('0')) {
    frac = frac.substring(0, frac.length - 1);
  }
  return '${sukoonFormatIntArV38(whole)}٫${sukoonArabicDigitsV38(frac)}';
}

/// Whole bytes as exact decimal units: 219840000 →
/// «٢١٩٫٨٤ ميجابايت», 500000000 → «٥٠٠ ميجابايت»,
/// 1500 → «١٫٥ كيلوبايت», 42 → «٤٢ بايت». Thousandths are
/// stated, never rounded; negative input clamps to zero.
String sukoonFormatBytesArV38(int bytes) {
  final int b = math.max(0, bytes);
  if (b < 1000) return '${sukoonFormatIntArV38(b)} بايت';
  if (b < 1000000) return '${_exactScaledAr(b, 1000)} كيلوبايت';
  if (b < 1000000000) return '${_exactScaledAr(b, 1000000)} ميجابايت';
  return '${_exactScaledAr(b, 1000000000)} جيجابايت';
}

/// Playback speed permille as a multiplier: 1000 → «١×»,
/// 1500 → «١٫٥×», 1250 → «١٫٢٥×», 500 → «٠٫٥×».
String sukoonFormatSpeedArV38(int speedPermille) =>
    '${_exactScaledAr(math.max(0, speedPermille), 1000)}×';

/// Approximate radius: 500 → «٥٠٠ متر», 1500 → «١٫٥ كم».
String sukoonFormatRadiusArV38(int radiusMeters) {
  final int m = math.max(0, radiusMeters);
  if (m < 1000) return '${sukoonFormatIntArV38(m)} متر';
  return '${_exactScaledAr(m, 1000)} كم';
}

/// The three v38 kits — kits twenty-two to twenty-four.
enum SukoonKitKindV38 { games, podcast, socialMaps }

extension SukoonKitKindV38X on SukoonKitKindV38 {
  String get labelAr => switch (this) {
    SukoonKitKindV38.games => 'الألعاب',
    SukoonKitKindV38.podcast => 'البودكاست',
    SukoonKitKindV38.socialMaps => 'خرائط اجتماعية',
  };

  String get noteAr => switch (this) {
    SukoonKitKindV38.games =>
      'جلسات مسجلة ونقاط بالألف وسلاسل أيام وإنجازات بأهداف معلنة',
    SukoonKitKindV38.podcast =>
      'حلقات بالثانية وتنزيلات بالبايت وطابور تشغيل بسرعة معلنة',
    SukoonKitKindV38.socialMaps =>
      'أماكن محفوظة وتسجيلات حضور تقريبية والمشاركة مقفولة افتراضيًا',
  };

  /// Stable kit id used by the v38 kit map registry.
  String get kitId => switch (this) {
    SukoonKitKindV38.games => 'games',
    SukoonKitKindV38.podcast => 'podcast',
    SukoonKitKindV38.socialMaps => 'social-maps',
  };
}

/// Shared audit description for the three kit ledgers, same
/// geometry as v28–v37: varied 4px-grid spacing, one hero
/// tile (no equal siblings), two radii, the full type scale,
/// nothing centred, zero decorative glass — the island pill
/// is the one functional-glass surface — one accent, flat
/// nesting, body line-height 1.8, tap targets ≥ 48.
SukoonSlopAuditInput sukoonKitAuditInputV38(List<String> copyLines) =>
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
// Games — recorded sessions, score permille, streaks, achievements
// ---------------------------------------------------------------------------

/// The honesty note, shown wherever scores or levels appear:
/// these are counts of recorded sessions on this device, not
/// a certified rank, a fair-play verdict, or a leaderboard.
const String sukoonGamesHonestyArV38 =
    'تنبيه صريح: النقاط والمستوى والسلاسل دي محسوبة من '
    'جلساتك المسجلة في الدفتر ده بس، مش تصنيف معتمد ومش '
    'لوحة صدارة ومش حكم على لعب عادل. أي مقارنة مع لاعبين '
    'تانيين محتاجة خدمة المضيف وقواعدها المعلنة.';

/// Points per level band: level ١ is ٠–٢٤٩٩ recorded
/// points, level ٢ starts at exactly ٢٥٠٠, and so on.
const int sukoonGamesPointsPerLevelV38 = 2500;

/// What kind of game a session was. Categories describe the
/// record; shares are computed from the points, never typed.
enum SukoonGameCategoryV38 { puzzle, strategy, arcade, words, other }

extension SukoonGameCategoryV38X on SukoonGameCategoryV38 {
  String get labelAr => switch (this) {
    SukoonGameCategoryV38.puzzle => 'ألغاز',
    SukoonGameCategoryV38.strategy => 'استراتيجية',
    SukoonGameCategoryV38.arcade => 'أركيد',
    SukoonGameCategoryV38.words => 'كلمات',
    SukoonGameCategoryV38.other => 'أخرى',
  };
}

/// One recorded play session: whole points scored against
/// the game's declared maximum, whole minutes, and whether
/// it was won. Permille is derived by the state.
@immutable
class SukoonGameSessionV38 {
  const SukoonGameSessionV38({
    required this.id,
    required this.labelAr,
    required this.category,
    required this.score,
    required this.maxScore,
    required this.minutes,
    required this.daysAgo,
    required this.won,
  });

  final String id;
  final String labelAr;
  final SukoonGameCategoryV38 category;

  /// Whole points; ٠ ≤ score ≤ maxScore, enforced by state.
  final int score;
  final int maxScore;
  final int minutes;

  /// Whole days before today; ٠ is today.
  final int daysAgo;
  final bool won;

  int get scorePermille => sukoonPermilleV38(score, maxScore);
  String get scoreLabelAr =>
      '${sukoonFormatIntArV38(score)} من ${sukoonFormatIntArV38(maxScore)} '
      '(${sukoonFormatPermilleArV38(scorePermille)})';
  String get dayLabelAr => switch (daysAgo) {
    0 => 'النهارده',
    1 => 'امبارح',
    _ => 'من ${sukoonFormatIntArV38(daysAgo)} أيام',
  };

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'category': category.name,
    'score': score,
    'maxScore': maxScore,
    'minutes': minutes,
    'daysAgo': daysAgo,
    'won': won,
  };

  factory SukoonGameSessionV38.fromJson(Map<String, Object?> json) =>
      SukoonGameSessionV38(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        category: SukoonGameCategoryV38.values.byName(
          json['category']! as String,
        ),
        score: (json['score']! as num).toInt(),
        maxScore: (json['maxScore']! as num).toInt(),
        minutes: (json['minutes']! as num).toInt(),
        daysAgo: (json['daysAgo']! as num).toInt(),
        won: json['won'] == true,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonGameSessionV38 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.category == category &&
      other.score == score &&
      other.maxScore == maxScore &&
      other.minutes == minutes &&
      other.daysAgo == daysAgo &&
      other.won == won;

  @override
  int get hashCode => Object.hash(
    id,
    labelAr,
    category,
    score,
    maxScore,
    minutes,
    daysAgo,
    won,
  );
}

/// One achievement: a declared target and recorded progress.
/// Unlocked exactly when progress reaches the target; extra
/// progress past the target is kept in the record but never
/// counted twice in the progress permille.
@immutable
class SukoonAchievementV38 {
  const SukoonAchievementV38({
    required this.id,
    required this.labelAr,
    required this.target,
    required this.progress,
  });

  final String id;
  final String labelAr;
  final int target;
  final int progress;

  bool get unlocked => progress >= target;
  int get countedProgress => math.min(progress, target);
  int get remaining => math.max(0, target - progress);
  int get progressPermille => sukoonPermilleV38(countedProgress, target);

  SukoonAchievementV38 copyWith({int? progress}) => SukoonAchievementV38(
    id: id,
    labelAr: labelAr,
    target: target,
    progress: progress ?? this.progress,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'target': target,
    'progress': progress,
  };

  factory SukoonAchievementV38.fromJson(Map<String, Object?> json) =>
      SukoonAchievementV38(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        target: (json['target']! as num).toInt(),
        progress: (json['progress']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonAchievementV38 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.target == target &&
      other.progress == progress;

  @override
  int get hashCode => Object.hash(id, labelAr, target, progress);
}

/// Named outcomes of games mutations.
enum SukoonGamesResultV38 {
  sessionRecorded,
  sessionRemoved,
  achievementAdvanced,
  achievementAdded,
  refusedDuplicateId,
  refusedUnknownSession,
  refusedUnknownAchievement,
  refusedInvalidScore,
  refusedInvalidAmount,
  refusedAlreadyUnlocked,
}

extension SukoonGamesResultV38X on SukoonGamesResultV38 {
  String get labelAr => switch (this) {
    SukoonGamesResultV38.sessionRecorded =>
      'اتسجلت الجلسة واتعدلت النقاط والسلاسل',
    SukoonGamesResultV38.sessionRemoved =>
      'اتشالت الجلسة واتعدلت النقاط والسلاسل',
    SukoonGamesResultV38.achievementAdvanced =>
      'اتقدم الإنجاز بالعدد المسجل بالضبط',
    SukoonGamesResultV38.achievementAdded => 'انضاف إنجاز جديد بهدف معلن',
    SukoonGamesResultV38.refusedDuplicateId =>
      'مرفوض: فيه سجل بنفس المعرف أصلًا',
    SukoonGamesResultV38.refusedUnknownSession =>
      'مرفوض: الجلسة دي مش في الدفتر',
    SukoonGamesResultV38.refusedUnknownAchievement =>
      'مرفوض: الإنجاز ده مش في الدفتر',
    SukoonGamesResultV38.refusedInvalidScore =>
      'مرفوض: النقاط لازم بين صفر والحد الأقصى المعلن',
    SukoonGamesResultV38.refusedInvalidAmount =>
      'مرفوض: التقدم لازم عدد صحيح موجب',
    SukoonGamesResultV38.refusedAlreadyUnlocked =>
      'مرفوض: الإنجاز ده مفتوح أصلًا وتقدمه كامل',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// The games ledger: recorded sessions and achievements.
/// Every figure — score permille, win permille, category
/// shares in basis points summing to exactly 10000, streaks,
/// level bands — is derived from the record.
@immutable
class SukoonGamesStateV38 {
  SukoonGamesStateV38({
    List<SukoonGameSessionV38> sessions = const <SukoonGameSessionV38>[],
    List<SukoonAchievementV38> achievements = const <SukoonAchievementV38>[],
  }) : sessions = List<SukoonGameSessionV38>.unmodifiable(sessions),
       achievements = List<SukoonAchievementV38>.unmodifiable(achievements) {
    final Set<String> sessionIds = <String>{};
    for (final SukoonGameSessionV38 s in sessions) {
      if (!sessionIds.add(s.id)) {
        throw ArgumentError('duplicate session ${s.id}');
      }
      if (s.maxScore <= 0 || s.score < 0 || s.score > s.maxScore) {
        throw ArgumentError('session ${s.id}: score outside 0..maxScore');
      }
      if (s.minutes <= 0) {
        throw ArgumentError('session ${s.id}: minutes must be positive');
      }
      if (s.daysAgo < 0) throw ArgumentError('session ${s.id}: negative day');
    }
    final Set<String> achievementIds = <String>{};
    for (final SukoonAchievementV38 a in achievements) {
      if (!achievementIds.add(a.id)) {
        throw ArgumentError('duplicate achievement ${a.id}');
      }
      if (a.target <= 0) {
        throw ArgumentError('achievement ${a.id}: target must be positive');
      }
      if (a.progress < 0) {
        throw ArgumentError('achievement ${a.id}: negative progress');
      }
    }
  }

  /// Declared sample data (see [sukoonGamesSampleV38]).
  factory SukoonGamesStateV38.sample() => sukoonGamesSampleV38();

  /// Alias matching the v37 `demo()` naming.
  factory SukoonGamesStateV38.demo() => sukoonGamesSampleV38();

  final List<SukoonGameSessionV38> sessions;
  final List<SukoonAchievementV38> achievements;

  String get honestyNoteAr => sukoonGamesHonestyArV38;
  int get sessionCount => sessions.length;
  int get achievementCount => achievements.length;

  SukoonGameSessionV38? sessionById(String id) {
    for (final SukoonGameSessionV38 s in sessions) {
      if (s.id == id) return s;
    }
    return null;
  }

  SukoonAchievementV38? achievementById(String id) {
    for (final SukoonAchievementV38 a in achievements) {
      if (a.id == id) return a;
    }
    return null;
  }

  int get totalScore =>
      sessions.fold<int>(0, (int s, SukoonGameSessionV38 e) => s + e.score);
  int get totalMaxScore =>
      sessions.fold<int>(0, (int s, SukoonGameSessionV38 e) => s + e.maxScore);

  /// Recorded points over declared maxima, exact permille.
  int get scorePermille => sukoonPermilleV38(totalScore, totalMaxScore);

  int get winCount => sessions.where((SukoonGameSessionV38 s) => s.won).length;
  int get winPermille => sukoonPermilleV38(winCount, sessionCount);

  int get totalMinutes =>
      sessions.fold<int>(0, (int s, SukoonGameSessionV38 e) => s + e.minutes);
  int get averageScore => sessionCount == 0 ? 0 : totalScore ~/ sessionCount;
  int get bestScore => sessions.fold<int>(
    0,
    (int s, SukoonGameSessionV38 e) => math.max(s, e.score),
  );

  /// Level from whole ٢٥٠٠-point bands of the recorded
  /// total; level ١ before the first band completes.
  int get level => totalScore ~/ sukoonGamesPointsPerLevelV38 + 1;
  int get pointsIntoLevel => totalScore % sukoonGamesPointsPerLevelV38;
  int get pointsToNextLevel => sukoonGamesPointsPerLevelV38 - pointsIntoLevel;
  int get levelPermille =>
      sukoonPermilleV38(pointsIntoLevel, sukoonGamesPointsPerLevelV38);

  Set<int> get playedDaysAgo => <int>{
    for (final SukoonGameSessionV38 s in sessions) s.daysAgo,
  };
  int get currentStreak => sukoonCurrentStreakV38(playedDaysAgo);
  int get longestStreak => sukoonLongestStreakV38(playedDaysAgo);
  int get playedDayCount => playedDaysAgo.length;

  int categoryScore(SukoonGameCategoryV38 category) => sessions
      .where((SukoonGameSessionV38 s) => s.category == category)
      .fold<int>(0, (int s, SukoonGameSessionV38 e) => s + e.score);

  int categorySessionCount(SukoonGameCategoryV38 category) =>
      sessions.where((SukoonGameSessionV38 s) => s.category == category).length;

  /// Category score shares in basis points, largest
  /// remainder, summing to exactly 10000 whenever any point
  /// was scored. Order is [SukoonGameCategoryV38.values].
  List<int> get categoryShareBasisPoints => sukoonBasisPointSharesV38(<int>[
    for (final SukoonGameCategoryV38 c in SukoonGameCategoryV38.values)
      categoryScore(c),
  ]);

  int get unlockedCount =>
      achievements.where((SukoonAchievementV38 a) => a.unlocked).length;
  int get achievementPermille =>
      sukoonPermilleV38(unlockedCount, achievementCount);
  int get countedAchievementProgress => achievements.fold<int>(
    0,
    (int s, SukoonAchievementV38 a) => s + a.countedProgress,
  );
  int get achievementTargetTotal => achievements.fold<int>(
    0,
    (int s, SukoonAchievementV38 a) => s + a.target,
  );
  int get achievementProgressPermille =>
      sukoonPermilleV38(countedAchievementProgress, achievementTargetTotal);

  SukoonGamesStateV38 copyWith({
    List<SukoonGameSessionV38>? sessions,
    List<SukoonAchievementV38>? achievements,
  }) => SukoonGamesStateV38(
    sessions: sessions ?? this.sessions,
    achievements: achievements ?? this.achievements,
  );

  List<String> get copyLines => <String>[
    'ألعاب: ${sukoonFormatIntArV38(sessionCount)} جلسات مسجلة '
        'بمجموع ${sukoonFormatIntArV38(totalScore)} نقطة من '
        '${sukoonFormatIntArV38(totalMaxScore)} '
        '(${sukoonFormatPermilleArV38(scorePermille)})، '
        'والمستوى ${sukoonFormatIntArV38(level)}',
    'الفوز ${sukoonFormatIntArV38(winCount)} من '
        '${sukoonFormatIntArV38(sessionCount)} جلسات '
        '(${sukoonFormatPermilleArV38(winPermille)})، ووقت اللعب '
        '${sukoonFormatMinutesArV38(totalMinutes)}، وأحسن جلسة '
        '${sukoonFormatIntArV38(bestScore)} نقطة',
    'سلسلة اللعب الحالية ${sukoonFormatIntArV38(currentStreak)} أيام '
        'وأطول سلسلة ${sukoonFormatIntArV38(longestStreak)} أيام من '
        '${sukoonFormatIntArV38(playedDayCount)} أيام لعب مسجلة',
    'توزيع النقاط: ألغاز '
        '${sukoonFormatBasisPointsArV38(categoryShareBasisPoints[0])}، '
        'استراتيجية '
        '${sukoonFormatBasisPointsArV38(categoryShareBasisPoints[1])}، '
        'أركيد '
        '${sukoonFormatBasisPointsArV38(categoryShareBasisPoints[2])}، '
        'كلمات '
        '${sukoonFormatBasisPointsArV38(categoryShareBasisPoints[3])}، '
        'أخرى '
        '${sukoonFormatBasisPointsArV38(categoryShareBasisPoints[4])}',
    'الإنجازات المفتوحة ${sukoonFormatIntArV38(unlockedCount)} من '
        '${sukoonFormatIntArV38(achievementCount)} '
        '(${sukoonFormatPermilleArV38(achievementPermille)})، '
        'وتقدمها الكلي '
        '${sukoonFormatPermilleArV38(achievementProgressPermille)}، '
        'وفاضل للمستوى الجاي '
        '${sukoonFormatIntArV38(pointsToNextLevel)} نقطة',
    sukoonGamesHonestyArV38,
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV38(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'sessions': _jsonList(sessions, (SukoonGameSessionV38 s) => s.toJson()),
    'achievements': _jsonList(
      achievements,
      (SukoonAchievementV38 a) => a.toJson(),
    ),
  };

  factory SukoonGamesStateV38.fromJson(Map<String, Object?> json) =>
      SukoonGamesStateV38(
        sessions: _fromJsonList(
          json['sessions'],
          SukoonGameSessionV38.fromJson,
        ),
        achievements: _fromJsonList(
          json['achievements'],
          SukoonAchievementV38.fromJson,
        ),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonGamesStateV38 &&
      _listEq(other.sessions, sessions) &&
      _listEq(other.achievements, achievements);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(sessions), Object.hashAll(achievements));
}

/// Deterministic sample: ٨ جلسات بمجموع ٩٬٦٣٠ نقطة من
/// ١١٬٦٠٠ (٨٣٠ بالألف)، ٦ فوز، سلسلة ٦ أيام، مستوى ٤،
/// و٣ إنجازات مفتوحة من ٦. Sample data, labelled as such
/// wherever it is shown.
SukoonGamesStateV38 sukoonGamesSampleV38() => SukoonGamesStateV38(
  sessions: const <SukoonGameSessionV38>[
    SukoonGameSessionV38(
      id: 'g1',
      labelAr: 'ألغاز الصبح: شبكة النيل',
      category: SukoonGameCategoryV38.puzzle,
      score: 1840,
      maxScore: 2000,
      minutes: 24,
      daysAgo: 0,
      won: true,
    ),
    SukoonGameSessionV38(
      id: 'g2',
      labelAr: 'استراتيجية: ميناء هادئ',
      category: SukoonGameCategoryV38.strategy,
      score: 920,
      maxScore: 1200,
      minutes: 38,
      daysAgo: 0,
      won: true,
    ),
    SukoonGameSessionV38(
      id: 'g3',
      labelAr: 'أركيد: سباق الحارة',
      category: SukoonGameCategoryV38.arcade,
      score: 1450,
      maxScore: 1800,
      minutes: 16,
      daysAgo: 1,
      won: false,
    ),
    SukoonGameSessionV38(
      id: 'g4',
      labelAr: 'كلمات: حرف اليوم',
      category: SukoonGameCategoryV38.words,
      score: 760,
      maxScore: 800,
      minutes: 12,
      daysAgo: 1,
      won: true,
    ),
    SukoonGameSessionV38(
      id: 'g5',
      labelAr: 'ألغاز: برج الحروف',
      category: SukoonGameCategoryV38.puzzle,
      score: 1710,
      maxScore: 2000,
      minutes: 22,
      daysAgo: 2,
      won: true,
    ),
    SukoonGameSessionV38(
      id: 'g6',
      labelAr: 'استراتيجية: حصار السوق',
      category: SukoonGameCategoryV38.strategy,
      score: 640,
      maxScore: 1200,
      minutes: 30,
      daysAgo: 3,
      won: false,
    ),
    SukoonGameSessionV38(
      id: 'g7',
      labelAr: 'أركيد: قفزة السطح',
      category: SukoonGameCategoryV38.arcade,
      score: 1620,
      maxScore: 1800,
      minutes: 18,
      daysAgo: 4,
      won: true,
    ),
    SukoonGameSessionV38(
      id: 'g8',
      labelAr: 'كلمات: سلسلة المعاني',
      category: SukoonGameCategoryV38.words,
      score: 690,
      maxScore: 800,
      minutes: 11,
      daysAgo: 5,
      won: true,
    ),
  ],
  achievements: const <SukoonAchievementV38>[
    SukoonAchievementV38(
      id: 'a1',
      labelAr: 'أول عشر جلسات',
      target: 10,
      progress: 10,
    ),
    SukoonAchievementV38(
      id: 'a2',
      labelAr: 'خمسين فوز',
      target: 50,
      progress: 37,
    ),
    SukoonAchievementV38(
      id: 'a3',
      labelAr: 'مية لغز محلول',
      target: 100,
      progress: 100,
    ),
    SukoonAchievementV38(
      id: 'a4',
      labelAr: 'خمسة وعشرين يوم لعب',
      target: 25,
      progress: 18,
    ),
    SukoonAchievementV38(
      id: 'a5',
      labelAr: 'خمس جلسات كلمات',
      target: 5,
      progress: 5,
    ),
    SukoonAchievementV38(
      id: 'a6',
      labelAr: 'ميتين جلسة مسجلة',
      target: 200,
      progress: 143,
    ),
  ],
);

/// Owns the games mutations. Refusals are named
/// [SukoonGamesResultV38] values, never silent no-ops.
class SukoonGamesControllerV38 extends ChangeNotifier {
  SukoonGamesControllerV38([SukoonGamesStateV38? initial])
    : _state = initial ?? sukoonGamesSampleV38();

  SukoonGamesStateV38 _state;
  SukoonGamesStateV38 get state => _state;

  void _replace(SukoonGamesStateV38 next) {
    _state = next;
    notifyListeners();
  }

  SukoonGamesResultV38 recordSession(SukoonGameSessionV38 session) {
    if (_state.sessionById(session.id) != null) {
      return SukoonGamesResultV38.refusedDuplicateId;
    }
    if (session.maxScore <= 0 ||
        session.score < 0 ||
        session.score > session.maxScore ||
        session.minutes <= 0 ||
        session.daysAgo < 0) {
      return SukoonGamesResultV38.refusedInvalidScore;
    }
    _replace(
      _state.copyWith(
        sessions: <SukoonGameSessionV38>[..._state.sessions, session],
      ),
    );
    return SukoonGamesResultV38.sessionRecorded;
  }

  SukoonGamesResultV38 removeSession(String sessionId) {
    if (_state.sessionById(sessionId) == null) {
      return SukoonGamesResultV38.refusedUnknownSession;
    }
    _replace(
      _state.copyWith(
        sessions: <SukoonGameSessionV38>[
          for (final SukoonGameSessionV38 s in _state.sessions)
            if (s.id != sessionId) s,
        ],
      ),
    );
    return SukoonGamesResultV38.sessionRemoved;
  }

  SukoonGamesResultV38 advanceAchievement(String achievementId, int amount) {
    final SukoonAchievementV38? achievement = _state.achievementById(
      achievementId,
    );
    if (achievement == null) {
      return SukoonGamesResultV38.refusedUnknownAchievement;
    }
    if (amount <= 0) return SukoonGamesResultV38.refusedInvalidAmount;
    if (achievement.unlocked) {
      return SukoonGamesResultV38.refusedAlreadyUnlocked;
    }
    _replace(
      _state.copyWith(
        achievements: <SukoonAchievementV38>[
          for (final SukoonAchievementV38 a in _state.achievements)
            if (a.id == achievementId)
              a.copyWith(progress: a.progress + amount)
            else
              a,
        ],
      ),
    );
    return SukoonGamesResultV38.achievementAdvanced;
  }

  SukoonGamesResultV38 addAchievement(SukoonAchievementV38 achievement) {
    if (_state.achievementById(achievement.id) != null) {
      return SukoonGamesResultV38.refusedDuplicateId;
    }
    if (achievement.target <= 0 || achievement.progress < 0) {
      return SukoonGamesResultV38.refusedInvalidAmount;
    }
    _replace(
      _state.copyWith(
        achievements: <SukoonAchievementV38>[
          ..._state.achievements,
          achievement,
        ],
      ),
    );
    return SukoonGamesResultV38.achievementAdded;
  }

  void reset(SukoonGamesStateV38 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Podcast — episodes in seconds, downloads in bytes, queue at a speed
// ---------------------------------------------------------------------------

/// The honesty note, shown wherever positions or downloads
/// appear: this ledger records where you stopped and what
/// the host says it downloaded; it does not stream, download
/// or play audio itself.
const String sukoonPodcastHonestyArV38 =
    'تنبيه صريح: الدفتر ده بيسجل مواضع الاستماع وأحجام '
    'التنزيلات وطابور التشغيل بس، مش بيشغّل صوت ومش '
    'بينزّل حلقات ومش بيبث حاجة. التشغيل والتنزيل والبث '
    'مسؤولية محول الصوت في تطبيق المضيف، والأحجام '
    'المسجلة هي اللي المضيف أعلنها.';

/// Slowest and fastest declared playback speeds, permille:
/// ٥٠٠ is half speed, ٣٠٠٠ is triple speed.
const int sukoonPodcastMinSpeedPermilleV38 = 500;
const int sukoonPodcastMaxSpeedPermilleV38 = 3000;

/// One episode: whole-second duration, recorded position,
/// and downloaded bytes as declared by the host adapter
/// (٠ means not downloaded). Progress is derived.
@immutable
class SukoonPodcastEpisodeV38 {
  const SukoonPodcastEpisodeV38({
    required this.id,
    required this.showAr,
    required this.titleAr,
    required this.durationSeconds,
    this.positionSeconds = 0,
    this.downloadedBytes = 0,
  });

  final String id;
  final String showAr;
  final String titleAr;
  final int durationSeconds;

  /// Recorded stop point, ٠..durationSeconds.
  final int positionSeconds;

  /// Whole bytes on device; ٠ means not downloaded.
  final int downloadedBytes;

  bool get downloaded => downloadedBytes > 0;
  bool get finished =>
      durationSeconds > 0 && positionSeconds >= durationSeconds;
  bool get started => positionSeconds > 0;
  int get remainingSeconds => math.max(0, durationSeconds - positionSeconds);
  int get progressPermille =>
      sukoonPermilleV38(positionSeconds, durationSeconds);
  String get durationLabelAr => sukoonFormatSecondsArV38(durationSeconds);
  String get positionLabelAr => sukoonFormatSecondsArV38(positionSeconds);
  String get remainingLabelAr => sukoonFormatSecondsArV38(remainingSeconds);
  String get downloadLabelAr =>
      downloaded ? sukoonFormatBytesArV38(downloadedBytes) : 'مش متنزلة';

  SukoonPodcastEpisodeV38 copyWith({
    int? positionSeconds,
    int? downloadedBytes,
  }) => SukoonPodcastEpisodeV38(
    id: id,
    showAr: showAr,
    titleAr: titleAr,
    durationSeconds: durationSeconds,
    positionSeconds: positionSeconds ?? this.positionSeconds,
    downloadedBytes: downloadedBytes ?? this.downloadedBytes,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'showAr': showAr,
    'titleAr': titleAr,
    'durationSeconds': durationSeconds,
    'positionSeconds': positionSeconds,
    'downloadedBytes': downloadedBytes,
  };

  factory SukoonPodcastEpisodeV38.fromJson(Map<String, Object?> json) =>
      SukoonPodcastEpisodeV38(
        id: json['id']! as String,
        showAr: json['showAr']! as String,
        titleAr: json['titleAr']! as String,
        durationSeconds: (json['durationSeconds']! as num).toInt(),
        positionSeconds: (json['positionSeconds'] as num?)?.toInt() ?? 0,
        downloadedBytes: (json['downloadedBytes'] as num?)?.toInt() ?? 0,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonPodcastEpisodeV38 &&
      other.id == id &&
      other.showAr == showAr &&
      other.titleAr == titleAr &&
      other.durationSeconds == durationSeconds &&
      other.positionSeconds == positionSeconds &&
      other.downloadedBytes == downloadedBytes;

  @override
  int get hashCode => Object.hash(
    id,
    showAr,
    titleAr,
    durationSeconds,
    positionSeconds,
    downloadedBytes,
  );
}

/// Named outcomes of podcast mutations.
enum SukoonPodcastResultV38 {
  positionSaved,
  episodeFinished,
  progressReset,
  downloadRecorded,
  downloadRemoved,
  queued,
  dequeued,
  speedChanged,
  episodeAdded,
  refusedDuplicateId,
  refusedUnknownEpisode,
  refusedInvalidPosition,
  refusedInvalidBytes,
  refusedOverBudget,
  refusedAlreadyDownloaded,
  refusedNotDownloaded,
  refusedAlreadyQueued,
  refusedNotQueued,
  refusedFinishedEpisode,
  refusedInvalidSpeed,
}

extension SukoonPodcastResultV38X on SukoonPodcastResultV38 {
  String get labelAr => switch (this) {
    SukoonPodcastResultV38.positionSaved =>
      'اتسجل موضع الاستماع بالثانية بالضبط',
    SukoonPodcastResultV38.episodeFinished => 'اتعلمت الحلقة مخلصة',
    SukoonPodcastResultV38.progressReset => 'اتصفر موضع الحلقة من الأول',
    SukoonPodcastResultV38.downloadRecorded =>
      'اتسجل تنزيل الحلقة بحجمه المعلن',
    SukoonPodcastResultV38.downloadRemoved =>
      'اتشال تنزيل الحلقة واتحررت مساحته',
    SukoonPodcastResultV38.queued => 'انضافت الحلقة لطابور التشغيل',
    SukoonPodcastResultV38.dequeued => 'اتشالت الحلقة من طابور التشغيل',
    SukoonPodcastResultV38.speedChanged => 'اتغيرت سرعة التشغيل المعلنة',
    SukoonPodcastResultV38.episodeAdded => 'انضافت حلقة جديدة للدفتر',
    SukoonPodcastResultV38.refusedDuplicateId =>
      'مرفوض: فيه حلقة بنفس المعرف أصلًا',
    SukoonPodcastResultV38.refusedUnknownEpisode =>
      'مرفوض: الحلقة دي مش في الدفتر',
    SukoonPodcastResultV38.refusedInvalidPosition =>
      'مرفوض: الموضع لازم بين صفر ومدة الحلقة بالثانية',
    SukoonPodcastResultV38.refusedInvalidBytes =>
      'مرفوض: حجم التنزيل لازم بايتات كاملة موجبة',
    SukoonPodcastResultV38.refusedOverBudget =>
      'مرفوض: التنزيل ده هيعدي ميزانية التخزين المعلنة',
    SukoonPodcastResultV38.refusedAlreadyDownloaded =>
      'مرفوض: الحلقة دي متنزلة أصلًا',
    SukoonPodcastResultV38.refusedNotDownloaded =>
      'مرفوض: الحلقة دي مش متنزلة أصلًا',
    SukoonPodcastResultV38.refusedAlreadyQueued =>
      'مرفوض: الحلقة دي في الطابور أصلًا',
    SukoonPodcastResultV38.refusedNotQueued => 'مرفوض: الحلقة دي مش في الطابور',
    SukoonPodcastResultV38.refusedFinishedEpisode =>
      'مرفوض: حلقة مخلصة ما تدخلش طابور التشغيل',
    SukoonPodcastResultV38.refusedInvalidSpeed =>
      'مرفوض: السرعة لازم بين نص وتلات أضعاف',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// The podcast ledger: episodes, a play queue (episode ids
/// in order), a declared speed permille, and a declared
/// storage budget in whole bytes. Remaining queue time at
/// speed uses ceiling division, so it never understates.
@immutable
class SukoonPodcastStateV38 {
  SukoonPodcastStateV38({
    List<SukoonPodcastEpisodeV38> episodes = const <SukoonPodcastEpisodeV38>[],
    List<String> queueIds = const <String>[],
    this.speedPermille = 1000,
    this.storageBudgetBytes = 0,
  }) : episodes = List<SukoonPodcastEpisodeV38>.unmodifiable(episodes),
       queueIds = List<String>.unmodifiable(queueIds) {
    if (speedPermille < sukoonPodcastMinSpeedPermilleV38 ||
        speedPermille > sukoonPodcastMaxSpeedPermilleV38) {
      throw ArgumentError.value(speedPermille, 'speedPermille', '500..3000');
    }
    if (storageBudgetBytes < 0) {
      throw ArgumentError.value(
        storageBudgetBytes,
        'storageBudgetBytes',
        '≥ 0',
      );
    }
    final Set<String> ids = <String>{};
    for (final SukoonPodcastEpisodeV38 e in episodes) {
      if (!ids.add(e.id)) throw ArgumentError('duplicate episode ${e.id}');
      if (e.durationSeconds <= 0) {
        throw ArgumentError('episode ${e.id}: duration must be positive');
      }
      if (e.positionSeconds < 0 || e.positionSeconds > e.durationSeconds) {
        throw ArgumentError('episode ${e.id}: position outside duration');
      }
      if (e.downloadedBytes < 0) {
        throw ArgumentError('episode ${e.id}: negative bytes');
      }
    }
    final Set<String> queued = <String>{};
    for (final String id in queueIds) {
      if (!ids.contains(id)) throw ArgumentError('queue: unknown episode $id');
      if (!queued.add(id)) throw ArgumentError('queue: episode $id twice');
    }
    if (storageBudgetBytes > 0 && downloadedBytesTotal > storageBudgetBytes) {
      throw ArgumentError('downloads exceed the declared storage budget');
    }
  }

  /// Declared sample data (see [sukoonPodcastSampleV38]).
  factory SukoonPodcastStateV38.sample() => sukoonPodcastSampleV38();

  /// Alias matching the v37 `demo()` naming.
  factory SukoonPodcastStateV38.demo() => sukoonPodcastSampleV38();

  final List<SukoonPodcastEpisodeV38> episodes;

  /// Play queue: episode ids in play order.
  final List<String> queueIds;

  /// Declared playback speed permille; ١٠٠٠ is normal speed.
  final int speedPermille;

  /// Declared download storage budget in bytes; ٠ = none.
  final int storageBudgetBytes;

  String get honestyNoteAr => sukoonPodcastHonestyArV38;
  int get episodeCount => episodes.length;
  int get showCount =>
      episodes.map((SukoonPodcastEpisodeV38 e) => e.showAr).toSet().length;
  String get speedLabelAr => sukoonFormatSpeedArV38(speedPermille);

  SukoonPodcastEpisodeV38? episodeById(String id) {
    for (final SukoonPodcastEpisodeV38 e in episodes) {
      if (e.id == id) return e;
    }
    return null;
  }

  bool isQueued(String episodeId) => queueIds.contains(episodeId);
  int get queueCount => queueIds.length;
  List<SukoonPodcastEpisodeV38> get queueEpisodes => <SukoonPodcastEpisodeV38>[
    for (final String id in queueIds) episodeById(id)!,
  ];

  int get totalDurationSeconds => episodes.fold<int>(
    0,
    (int s, SukoonPodcastEpisodeV38 e) => s + e.durationSeconds,
  );
  int get listenedSeconds => episodes.fold<int>(
    0,
    (int s, SukoonPodcastEpisodeV38 e) => s + e.positionSeconds,
  );
  int get remainingSeconds => totalDurationSeconds - listenedSeconds;
  int get listenedPermille =>
      sukoonPermilleV38(listenedSeconds, totalDurationSeconds);

  int get finishedCount =>
      episodes.where((SukoonPodcastEpisodeV38 e) => e.finished).length;
  int get inProgressCount => episodes
      .where((SukoonPodcastEpisodeV38 e) => e.started && !e.finished)
      .length;
  int get unstartedCount =>
      episodes.where((SukoonPodcastEpisodeV38 e) => !e.started).length;

  int get downloadedCount =>
      episodes.where((SukoonPodcastEpisodeV38 e) => e.downloaded).length;
  int get downloadedBytesTotal => episodes.fold<int>(
    0,
    (int s, SukoonPodcastEpisodeV38 e) => s + e.downloadedBytes,
  );

  /// Downloaded bytes over the declared budget, exact basis
  /// points (floor); ٠ when no budget is declared.
  int get storageBudgetBasisPoints => storageBudgetBytes <= 0
      ? 0
      : downloadedBytesTotal * 10000 ~/ storageBudgetBytes;
  int get storageBudgetPermille =>
      sukoonPermilleV38(downloadedBytesTotal, storageBudgetBytes);
  int get remainingBudgetBytes => storageBudgetBytes - downloadedBytesTotal;

  int get queueDurationSeconds => queueEpisodes.fold<int>(
    0,
    (int s, SukoonPodcastEpisodeV38 e) => s + e.durationSeconds,
  );
  int get queueRemainingSeconds => queueEpisodes.fold<int>(
    0,
    (int s, SukoonPodcastEpisodeV38 e) => s + e.remainingSeconds,
  );

  /// Queue remaining time re-timed at the declared speed:
  /// ceil(remaining × 1000 / speedPermille), whole seconds,
  /// never understated by rounding down.
  int get queueRemainingAtSpeedSeconds =>
      sukoonCeilDivV38(queueRemainingSeconds * 1000, speedPermille);

  /// One episode's remaining time at the declared speed.
  int remainingAtSpeedSeconds(SukoonPodcastEpisodeV38 episode) =>
      sukoonCeilDivV38(episode.remainingSeconds * 1000, speedPermille);

  SukoonPodcastStateV38 copyWith({
    List<SukoonPodcastEpisodeV38>? episodes,
    List<String>? queueIds,
    int? speedPermille,
  }) => SukoonPodcastStateV38(
    episodes: episodes ?? this.episodes,
    queueIds: queueIds ?? this.queueIds,
    speedPermille: speedPermille ?? this.speedPermille,
    storageBudgetBytes: storageBudgetBytes,
  );

  List<String> get copyLines => <String>[
    'بودكاست: ${sukoonFormatIntArV38(episodeCount)} حلقات من '
        '${sukoonFormatIntArV38(showCount)} برامج، سمعت '
        '${sukoonFormatSecondsArV38(listenedSeconds)} من '
        '${sukoonFormatSecondsArV38(totalDurationSeconds)} '
        '(${sukoonFormatPermilleArV38(listenedPermille)})',
    'المخلص ${sukoonFormatIntArV38(finishedCount)} حلقات، '
        'واللي شغال ${sukoonFormatIntArV38(inProgressCount)}، '
        'واللي لسه ما بدأش ${sukoonFormatIntArV38(unstartedCount)}، '
        'وفاضل ${sukoonFormatSecondsArV38(remainingSeconds)}',
    'التنزيلات ${sukoonFormatIntArV38(downloadedCount)} حلقات '
        'بـ${sukoonFormatBytesArV38(downloadedBytesTotal)} من ميزانية '
        '${sukoonFormatBytesArV38(storageBudgetBytes)} '
        '(${sukoonFormatBasisPointsArV38(storageBudgetBasisPoints)})، '
        'وفاضل ${sukoonFormatBytesArV38(remainingBudgetBytes)}',
    'طابور التشغيل ${sukoonFormatIntArV38(queueCount)} حلقات، '
        'فاضل منه ${sukoonFormatSecondsArV38(queueRemainingSeconds)} '
        'بسرعة عادية و'
        '${sukoonFormatSecondsArV38(queueRemainingAtSpeedSeconds)} '
        'بسرعة $speedLabelAr المعلنة',
    'سرعة التشغيل المعلنة $speedLabelAr، ووقت الطابور '
        'الكلي ${sukoonFormatSecondsArV38(queueDurationSeconds)} '
        'قبل خصم اللي اتسمع منه',
    sukoonPodcastHonestyArV38,
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV38(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'episodes': _jsonList(episodes, (SukoonPodcastEpisodeV38 e) => e.toJson()),
    'queueIds': queueIds,
    'speedPermille': speedPermille,
    'storageBudgetBytes': storageBudgetBytes,
  };

  factory SukoonPodcastStateV38.fromJson(Map<String, Object?> json) =>
      SukoonPodcastStateV38(
        episodes: _fromJsonList(
          json['episodes'],
          SukoonPodcastEpisodeV38.fromJson,
        ),
        queueIds: _stringList(json['queueIds']),
        speedPermille: (json['speedPermille'] as num?)?.toInt() ?? 1000,
        storageBudgetBytes: (json['storageBudgetBytes'] as num?)?.toInt() ?? 0,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonPodcastStateV38 &&
      _listEq(other.episodes, episodes) &&
      _listEq(other.queueIds, queueIds) &&
      other.speedPermille == speedPermille &&
      other.storageBudgetBytes == storageBudgetBytes;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(episodes),
    Object.hashAll(queueIds),
    speedPermille,
    storageBudgetBytes,
  );
}

/// Deterministic sample: ٦ حلقات مجموعها ١٨٬٣٦٠ ثانية،
/// اتسمع ١١٬٧٣٠ (٦٣٨ بالألف)، تنزيلات ٢١٩٬٨٤٠٬٠٠٠ بايت
/// من ميزانية ٥٠٠٬٠٠٠٬٠٠٠ (٤٣٩٦ نقطة أساس)، وطابور
/// ٣ حلقات فاضل منه ٤٬٦٥٠ ثانية (٣٬١٠٠ بسرعة ١٫٥×).
/// Sample data, labelled as such wherever it is shown.
SukoonPodcastStateV38 sukoonPodcastSampleV38() => SukoonPodcastStateV38(
  episodes: const <SukoonPodcastEpisodeV38>[
    SukoonPodcastEpisodeV38(
      id: 'p1',
      showAr: 'حكايات النيل',
      titleAr: 'المركب اللي ما وصلتش',
      durationSeconds: 2820,
      positionSeconds: 2820,
      downloadedBytes: 45120000,
    ),
    SukoonPodcastEpisodeV38(
      id: 'p2',
      showAr: 'حكايات النيل',
      titleAr: 'سوق الجمعة القديم',
      durationSeconds: 3540,
      positionSeconds: 1230,
      downloadedBytes: 56640000,
    ),
    SukoonPodcastEpisodeV38(
      id: 'p3',
      showAr: 'علم على الهادي',
      titleAr: 'ليه القمر بيبان أكبر؟',
      durationSeconds: 1980,
    ),
    SukoonPodcastEpisodeV38(
      id: 'p4',
      showAr: 'علم على الهادي',
      titleAr: 'خرائط النجوم عند القدماء',
      durationSeconds: 4260,
      positionSeconds: 3900,
      downloadedBytes: 68160000,
    ),
    SukoonPodcastEpisodeV38(
      id: 'p5',
      showAr: 'مطبخ الحكاية',
      titleAr: 'الخبز البلدي من الأول',
      durationSeconds: 2640,
      positionSeconds: 660,
    ),
    SukoonPodcastEpisodeV38(
      id: 'p6',
      showAr: 'مطبخ الحكاية',
      titleAr: 'قهوة على الرمل',
      durationSeconds: 3120,
      positionSeconds: 3120,
      downloadedBytes: 49920000,
    ),
  ],
  queueIds: const <String>['p2', 'p4', 'p5'],
  speedPermille: 1500,
  storageBudgetBytes: 500000000,
);

/// Owns the podcast mutations. Refusals are named
/// [SukoonPodcastResultV38] values; nothing here streams,
/// downloads or plays audio — the host adapter does that
/// and reports positions and byte counts back to the ledger.
class SukoonPodcastControllerV38 extends ChangeNotifier {
  SukoonPodcastControllerV38([SukoonPodcastStateV38? initial])
    : _state = initial ?? sukoonPodcastSampleV38();

  SukoonPodcastStateV38 _state;
  SukoonPodcastStateV38 get state => _state;

  void _replace(SukoonPodcastStateV38 next) {
    _state = next;
    notifyListeners();
  }

  SukoonPodcastStateV38 _withEpisode(SukoonPodcastEpisodeV38 updated) =>
      _state.copyWith(
        episodes: <SukoonPodcastEpisodeV38>[
          for (final SukoonPodcastEpisodeV38 e in _state.episodes)
            if (e.id == updated.id) updated else e,
        ],
      );

  SukoonPodcastResultV38 setPosition(String episodeId, int positionSeconds) {
    final SukoonPodcastEpisodeV38? episode = _state.episodeById(episodeId);
    if (episode == null) return SukoonPodcastResultV38.refusedUnknownEpisode;
    if (positionSeconds < 0 || positionSeconds > episode.durationSeconds) {
      return SukoonPodcastResultV38.refusedInvalidPosition;
    }
    _replace(_withEpisode(episode.copyWith(positionSeconds: positionSeconds)));
    return SukoonPodcastResultV38.positionSaved;
  }

  SukoonPodcastResultV38 markFinished(String episodeId) {
    final SukoonPodcastEpisodeV38? episode = _state.episodeById(episodeId);
    if (episode == null) return SukoonPodcastResultV38.refusedUnknownEpisode;
    _replace(
      _withEpisode(episode.copyWith(positionSeconds: episode.durationSeconds)),
    );
    return SukoonPodcastResultV38.episodeFinished;
  }

  SukoonPodcastResultV38 resetProgress(String episodeId) {
    final SukoonPodcastEpisodeV38? episode = _state.episodeById(episodeId);
    if (episode == null) return SukoonPodcastResultV38.refusedUnknownEpisode;
    _replace(_withEpisode(episode.copyWith(positionSeconds: 0)));
    return SukoonPodcastResultV38.progressReset;
  }

  /// Records a download the host adapter completed, in the
  /// exact byte count it declared. Refuses by name when the
  /// declared storage budget would be exceeded.
  SukoonPodcastResultV38 recordDownload(String episodeId, int bytes) {
    final SukoonPodcastEpisodeV38? episode = _state.episodeById(episodeId);
    if (episode == null) return SukoonPodcastResultV38.refusedUnknownEpisode;
    if (bytes <= 0) return SukoonPodcastResultV38.refusedInvalidBytes;
    if (episode.downloaded) {
      return SukoonPodcastResultV38.refusedAlreadyDownloaded;
    }
    if (_state.storageBudgetBytes > 0 &&
        _state.downloadedBytesTotal + bytes > _state.storageBudgetBytes) {
      return SukoonPodcastResultV38.refusedOverBudget;
    }
    _replace(_withEpisode(episode.copyWith(downloadedBytes: bytes)));
    return SukoonPodcastResultV38.downloadRecorded;
  }

  SukoonPodcastResultV38 removeDownload(String episodeId) {
    final SukoonPodcastEpisodeV38? episode = _state.episodeById(episodeId);
    if (episode == null) return SukoonPodcastResultV38.refusedUnknownEpisode;
    if (!episode.downloaded) {
      return SukoonPodcastResultV38.refusedNotDownloaded;
    }
    _replace(_withEpisode(episode.copyWith(downloadedBytes: 0)));
    return SukoonPodcastResultV38.downloadRemoved;
  }

  SukoonPodcastResultV38 enqueue(String episodeId) {
    final SukoonPodcastEpisodeV38? episode = _state.episodeById(episodeId);
    if (episode == null) return SukoonPodcastResultV38.refusedUnknownEpisode;
    if (_state.isQueued(episodeId)) {
      return SukoonPodcastResultV38.refusedAlreadyQueued;
    }
    if (episode.finished) {
      return SukoonPodcastResultV38.refusedFinishedEpisode;
    }
    _replace(
      _state.copyWith(queueIds: <String>[..._state.queueIds, episodeId]),
    );
    return SukoonPodcastResultV38.queued;
  }

  SukoonPodcastResultV38 dequeue(String episodeId) {
    if (_state.episodeById(episodeId) == null) {
      return SukoonPodcastResultV38.refusedUnknownEpisode;
    }
    if (!_state.isQueued(episodeId)) {
      return SukoonPodcastResultV38.refusedNotQueued;
    }
    _replace(
      _state.copyWith(
        queueIds: <String>[
          for (final String id in _state.queueIds)
            if (id != episodeId) id,
        ],
      ),
    );
    return SukoonPodcastResultV38.dequeued;
  }

  SukoonPodcastResultV38 setSpeedPermille(int speedPermille) {
    if (speedPermille < sukoonPodcastMinSpeedPermilleV38 ||
        speedPermille > sukoonPodcastMaxSpeedPermilleV38) {
      return SukoonPodcastResultV38.refusedInvalidSpeed;
    }
    _replace(_state.copyWith(speedPermille: speedPermille));
    return SukoonPodcastResultV38.speedChanged;
  }

  SukoonPodcastResultV38 addEpisode(SukoonPodcastEpisodeV38 episode) {
    if (_state.episodeById(episode.id) != null) {
      return SukoonPodcastResultV38.refusedDuplicateId;
    }
    if (episode.durationSeconds <= 0 ||
        episode.positionSeconds < 0 ||
        episode.positionSeconds > episode.durationSeconds) {
      return SukoonPodcastResultV38.refusedInvalidPosition;
    }
    if (episode.downloadedBytes < 0) {
      return SukoonPodcastResultV38.refusedInvalidBytes;
    }
    if (_state.storageBudgetBytes > 0 &&
        _state.downloadedBytesTotal + episode.downloadedBytes >
            _state.storageBudgetBytes) {
      return SukoonPodcastResultV38.refusedOverBudget;
    }
    _replace(
      _state.copyWith(
        episodes: <SukoonPodcastEpisodeV38>[..._state.episodes, episode],
      ),
    );
    return SukoonPodcastResultV38.episodeAdded;
  }

  void reset(SukoonPodcastStateV38 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Social maps — saved places, approximate check-ins, sharing off by default
// ---------------------------------------------------------------------------

/// The privacy note, shown wherever check-ins appear: no
/// precise coordinates are stored, sharing is off until the
/// user turns it on, and shared check-ins are blurred to
/// the declared approximate radius — never a precise pin.
const String sukoonSocialMapsPrivacyArV38 =
    'تنبيه خصوصية صريح: الدفتر ده مش بيخزن إحداثيات دقيقة '
    'أصلًا، والمكان اسم ومنطقة تقريبية بس. المشاركة مقفولة '
    'افتراضيًا، ولو فعّلتها بنفسك فتسجيل الحضور بيظهر '
    'تقريبي في نطاق معلن مش نقطة مضبوطة، ومفيش تتبع مباشر '
    'ولا ادعاء موقع دقيق في أي شاشة.';

/// Smallest and largest declared approximate radii, metres.
/// Below ١٠٠ metres an "approximate" area starts to read as
/// a precise location, so the ledger refuses it by name.
const int sukoonSocialMapsMinRadiusMetersV38 = 100;
const int sukoonSocialMapsMaxRadiusMetersV38 = 5000;

/// What kind of place it is. Categories describe the
/// record; shares are computed from counts, never typed.
enum SukoonPlaceCategoryV38 { cafe, park, market, culture, other }

extension SukoonPlaceCategoryV38X on SukoonPlaceCategoryV38 {
  String get labelAr => switch (this) {
    SukoonPlaceCategoryV38.cafe => 'قهوة',
    SukoonPlaceCategoryV38.park => 'حديقة',
    SukoonPlaceCategoryV38.market => 'سوق',
    SukoonPlaceCategoryV38.culture => 'ثقافة',
    SukoonPlaceCategoryV38.other => 'أخرى',
  };
}

/// Who a check-in is intended for. Intent is not effect:
/// while sharing is off, nothing is effectively shared.
enum SukoonCheckInVisibilityV38 { private, friends, public }

extension SukoonCheckInVisibilityV38X on SukoonCheckInVisibilityV38 {
  String get labelAr => switch (this) {
    SukoonCheckInVisibilityV38.private => 'خاص',
    SukoonCheckInVisibilityV38.friends => 'للأصدقاء',
    SukoonCheckInVisibilityV38.public => 'عام',
  };
}

/// One saved place: a name, an approximate area label, a
/// category, whether it is saved, and a recorded visit
/// count. There are deliberately no coordinate fields.
@immutable
class SukoonMapPlaceV38 {
  const SukoonMapPlaceV38({
    required this.id,
    required this.nameAr,
    required this.areaAr,
    required this.category,
    this.saved = false,
    this.visits = 0,
  });

  final String id;
  final String nameAr;

  /// Approximate area only («وسط البلد»), never an address
  /// pin or coordinates.
  final String areaAr;
  final SukoonPlaceCategoryV38 category;
  final bool saved;

  /// Recorded visits, whole count.
  final int visits;

  SukoonMapPlaceV38 copyWith({bool? saved, int? visits}) => SukoonMapPlaceV38(
    id: id,
    nameAr: nameAr,
    areaAr: areaAr,
    category: category,
    saved: saved ?? this.saved,
    visits: visits ?? this.visits,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'nameAr': nameAr,
    'areaAr': areaAr,
    'category': category.name,
    'saved': saved,
    'visits': visits,
  };

  factory SukoonMapPlaceV38.fromJson(Map<String, Object?> json) =>
      SukoonMapPlaceV38(
        id: json['id']! as String,
        nameAr: json['nameAr']! as String,
        areaAr: json['areaAr']! as String,
        category: SukoonPlaceCategoryV38.values.byName(
          json['category']! as String,
        ),
        saved: json['saved'] == true,
        visits: (json['visits'] as num?)?.toInt() ?? 0,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonMapPlaceV38 &&
      other.id == id &&
      other.nameAr == nameAr &&
      other.areaAr == areaAr &&
      other.category == category &&
      other.saved == saved &&
      other.visits == visits;

  @override
  int get hashCode => Object.hash(id, nameAr, areaAr, category, saved, visits);
}

/// One check-in at a place, with intended visibility. The
/// state decides what is effectively shared; the record
/// itself carries no coordinates and no precise time.
@immutable
class SukoonCheckInV38 {
  const SukoonCheckInV38({
    required this.id,
    required this.placeId,
    required this.daysAgo,
    this.visibility = SukoonCheckInVisibilityV38.private,
  });

  final String id;
  final String placeId;

  /// Whole days before today; ٠ is today.
  final int daysAgo;
  final SukoonCheckInVisibilityV38 visibility;

  bool get intendedShared => visibility != SukoonCheckInVisibilityV38.private;
  String get dayLabelAr => switch (daysAgo) {
    0 => 'النهارده',
    1 => 'امبارح',
    _ => 'من ${sukoonFormatIntArV38(daysAgo)} أيام',
  };

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'placeId': placeId,
    'daysAgo': daysAgo,
    'visibility': visibility.name,
  };

  factory SukoonCheckInV38.fromJson(Map<String, Object?> json) =>
      SukoonCheckInV38(
        id: json['id']! as String,
        placeId: json['placeId']! as String,
        daysAgo: (json['daysAgo']! as num).toInt(),
        visibility: SukoonCheckInVisibilityV38.values.byName(
          (json['visibility'] as String?) ?? 'private',
        ),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonCheckInV38 &&
      other.id == id &&
      other.placeId == placeId &&
      other.daysAgo == daysAgo &&
      other.visibility == visibility;

  @override
  int get hashCode => Object.hash(id, placeId, daysAgo, visibility);
}

/// Named outcomes of social-maps mutations.
enum SukoonSocialMapsResultV38 {
  placeAdded,
  placeRemoved,
  savedToggled,
  checkedIn,
  checkInRemoved,
  sharingChanged,
  radiusChanged,
  refusedDuplicateId,
  refusedUnknownPlace,
  refusedUnknownCheckIn,
  refusedInvalidVisits,
  refusedPlaceHasCheckIns,
  refusedSharingOff,
  refusedRadiusTooPrecise,
  refusedRadiusTooWide,
}

extension SukoonSocialMapsResultV38X on SukoonSocialMapsResultV38 {
  String get labelAr => switch (this) {
    SukoonSocialMapsResultV38.placeAdded => 'انضاف المكان بمنطقته التقريبية',
    SukoonSocialMapsResultV38.placeRemoved => 'اتشال المكان من الدفتر',
    SukoonSocialMapsResultV38.savedToggled => 'اتعدلت حالة حفظ المكان',
    SukoonSocialMapsResultV38.checkedIn =>
      'اتسجل الحضور تقريبيًا من غير موقع دقيق',
    SukoonSocialMapsResultV38.checkInRemoved => 'اتشال تسجيل الحضور',
    SukoonSocialMapsResultV38.sharingChanged => 'اتعدلت حالة المشاركة',
    SukoonSocialMapsResultV38.radiusChanged => 'اتعدل نطاق التقريب المعلن',
    SukoonSocialMapsResultV38.refusedDuplicateId =>
      'مرفوض: فيه سجل بنفس المعرف أصلًا',
    SukoonSocialMapsResultV38.refusedUnknownPlace =>
      'مرفوض: المكان ده مش في الدفتر',
    SukoonSocialMapsResultV38.refusedUnknownCheckIn =>
      'مرفوض: تسجيل الحضور ده مش في الدفتر',
    SukoonSocialMapsResultV38.refusedInvalidVisits =>
      'مرفوض: الزيارات والأيام لازم أعداد كاملة غير سالبة',
    SukoonSocialMapsResultV38.refusedPlaceHasCheckIns =>
      'مرفوض: المكان عليه تسجيلات حضور، امسحها الأول',
    SukoonSocialMapsResultV38.refusedSharingOff =>
      'مرفوض: المشاركة مقفولة، فعّلها بنفسك الأول',
    SukoonSocialMapsResultV38.refusedRadiusTooPrecise =>
      'مرفوض: النطاق أضيق من مية متر وده يقرب من موقع دقيق',
    SukoonSocialMapsResultV38.refusedRadiusTooWide =>
      'مرفوض: النطاق أوسع من خمسة كيلومتر وملوش معنى',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// The social-maps ledger: places and check-ins, sharing
/// OFF by default, and a declared approximate radius.
/// Category shares are largest-remainder basis points
/// summing to exactly 10000; effectively-shared check-ins
/// are exactly zero while sharing is off.
@immutable
class SukoonSocialMapsStateV38 {
  SukoonSocialMapsStateV38({
    List<SukoonMapPlaceV38> places = const <SukoonMapPlaceV38>[],
    List<SukoonCheckInV38> checkIns = const <SukoonCheckInV38>[],
    this.sharingEnabled = false,
    this.approximateRadiusMeters = 500,
  }) : places = List<SukoonMapPlaceV38>.unmodifiable(places),
       checkIns = List<SukoonCheckInV38>.unmodifiable(checkIns) {
    if (approximateRadiusMeters < sukoonSocialMapsMinRadiusMetersV38 ||
        approximateRadiusMeters > sukoonSocialMapsMaxRadiusMetersV38) {
      throw ArgumentError.value(
        approximateRadiusMeters,
        'approximateRadiusMeters',
        '100..5000',
      );
    }
    final Set<String> placeIds = <String>{};
    for (final SukoonMapPlaceV38 p in places) {
      if (!placeIds.add(p.id)) throw ArgumentError('duplicate place ${p.id}');
      if (p.visits < 0) throw ArgumentError('place ${p.id}: negative visits');
    }
    final Set<String> checkInIds = <String>{};
    for (final SukoonCheckInV38 c in checkIns) {
      if (!checkInIds.add(c.id)) {
        throw ArgumentError('duplicate check-in ${c.id}');
      }
      if (!placeIds.contains(c.placeId)) {
        throw ArgumentError('check-in ${c.id}: unknown place ${c.placeId}');
      }
      if (c.daysAgo < 0) {
        throw ArgumentError('check-in ${c.id}: negative day');
      }
    }
  }

  /// Declared sample data (see [sukoonSocialMapsSampleV38]).
  factory SukoonSocialMapsStateV38.sample() => sukoonSocialMapsSampleV38();

  /// Alias matching the v37 `demo()` naming.
  factory SukoonSocialMapsStateV38.demo() => sukoonSocialMapsSampleV38();

  final List<SukoonMapPlaceV38> places;
  final List<SukoonCheckInV38> checkIns;

  /// Sharing is OFF unless the user explicitly enables it.
  final bool sharingEnabled;

  /// Declared blur radius for shared check-ins, metres.
  final int approximateRadiusMeters;

  String get privacyNoteAr => sukoonSocialMapsPrivacyArV38;
  String get radiusLabelAr => sukoonFormatRadiusArV38(approximateRadiusMeters);
  int get placeCount => places.length;
  int get checkInCount => checkIns.length;
  int get savedCount => places.where((SukoonMapPlaceV38 p) => p.saved).length;
  int get totalVisits =>
      places.fold<int>(0, (int s, SukoonMapPlaceV38 p) => s + p.visits);

  SukoonMapPlaceV38? placeById(String id) {
    for (final SukoonMapPlaceV38 p in places) {
      if (p.id == id) return p;
    }
    return null;
  }

  SukoonCheckInV38? checkInById(String id) {
    for (final SukoonCheckInV38 c in checkIns) {
      if (c.id == id) return c;
    }
    return null;
  }

  int checkInsAtPlace(String placeId) =>
      checkIns.where((SukoonCheckInV38 c) => c.placeId == placeId).length;

  int get privateCount => checkIns
      .where(
        (SukoonCheckInV38 c) =>
            c.visibility == SukoonCheckInVisibilityV38.private,
      )
      .length;
  int get friendsCount => checkIns
      .where(
        (SukoonCheckInV38 c) =>
            c.visibility == SukoonCheckInVisibilityV38.friends,
      )
      .length;
  int get publicCount => checkIns
      .where(
        (SukoonCheckInV38 c) =>
            c.visibility == SukoonCheckInVisibilityV38.public,
      )
      .length;

  /// Check-ins whose recorded visibility intends sharing.
  int get intendedSharedCount =>
      checkIns.where((SukoonCheckInV38 c) => c.intendedShared).length;

  /// Check-ins actually shared: exactly zero while sharing
  /// is off, whatever visibility was intended.
  int get effectivelySharedCount => sharingEnabled ? intendedSharedCount : 0;

  /// Private share of check-ins in exact permille, counting
  /// effectively-private (intended-private plus everything
  /// held back while sharing is off).
  int get effectivelyPrivatePermille =>
      sukoonPermilleV38(checkInCount - effectivelySharedCount, checkInCount);

  /// Check-ins in the last seven days (today .. ٦ days ago).
  int get recentCheckInCount =>
      checkIns.where((SukoonCheckInV38 c) => c.daysAgo <= 6).length;

  Set<int> get checkInDaysAgo => <int>{
    for (final SukoonCheckInV38 c in checkIns) c.daysAgo,
  };
  int get currentStreak => sukoonCurrentStreakV38(checkInDaysAgo);
  int get longestStreak => sukoonLongestStreakV38(checkInDaysAgo);

  /// Most-visited place; ties keep list order. Null when
  /// there are no places at all.
  SukoonMapPlaceV38? get mostVisitedPlace {
    SukoonMapPlaceV38? best;
    for (final SukoonMapPlaceV38 p in places) {
      if (best == null || p.visits > best.visits) best = p;
    }
    return best;
  }

  int categoryPlaceCount(SukoonPlaceCategoryV38 category) =>
      places.where((SukoonMapPlaceV38 p) => p.category == category).length;

  int categoryVisits(SukoonPlaceCategoryV38 category) => places
      .where((SukoonMapPlaceV38 p) => p.category == category)
      .fold<int>(0, (int s, SukoonMapPlaceV38 p) => s + p.visits);

  int categoryCheckInCount(SukoonPlaceCategoryV38 category) => checkIns
      .where((SukoonCheckInV38 c) => placeById(c.placeId)?.category == category)
      .length;

  /// Category shares by check-ins, largest-remainder basis
  /// points summing to exactly 10000 whenever any check-in
  /// exists. Order is [SukoonPlaceCategoryV38.values].
  List<int> get categoryShareBasisPoints => sukoonBasisPointSharesV38(<int>[
    for (final SukoonPlaceCategoryV38 c in SukoonPlaceCategoryV38.values)
      categoryCheckInCount(c),
  ]);

  /// Category shares by recorded visits, same exact rule.
  List<int> get categoryVisitShareBasisPoints =>
      sukoonBasisPointSharesV38(<int>[
        for (final SukoonPlaceCategoryV38 c in SukoonPlaceCategoryV38.values)
          categoryVisits(c),
      ]);

  SukoonSocialMapsStateV38 copyWith({
    List<SukoonMapPlaceV38>? places,
    List<SukoonCheckInV38>? checkIns,
    bool? sharingEnabled,
    int? approximateRadiusMeters,
  }) => SukoonSocialMapsStateV38(
    places: places ?? this.places,
    checkIns: checkIns ?? this.checkIns,
    sharingEnabled: sharingEnabled ?? this.sharingEnabled,
    approximateRadiusMeters:
        approximateRadiusMeters ?? this.approximateRadiusMeters,
  );

  List<String> get copyLines => <String>[
    'خرائط اجتماعية: ${sukoonFormatIntArV38(placeCount)} أماكن '
        'منها ${sukoonFormatIntArV38(savedCount)} محفوظة، '
        'و${sukoonFormatIntArV38(totalVisits)} زيارات مسجلة، '
        'والمشاركة ${sharingEnabled ? 'مفعلة بنطاق $radiusLabelAr' : 'مقفولة'}',
    'تسجيلات الحضور ${sukoonFormatIntArV38(checkInCount)}: '
        'خاصة ${sukoonFormatIntArV38(privateCount)}، '
        'للأصدقاء ${sukoonFormatIntArV38(friendsCount)}، '
        'عامة ${sukoonFormatIntArV38(publicCount)}، '
        'والمشترك فعليًا ${sukoonFormatIntArV38(effectivelySharedCount)}',
    'الخصوصية الفعلية '
        '${sukoonFormatPermilleArV38(effectivelyPrivatePermille)} '
        'من التسجيلات، وآخر سبع أيام '
        '${sukoonFormatIntArV38(recentCheckInCount)} تسجيلات، '
        'وسلسلة الحضور ${sukoonFormatIntArV38(currentStreak)} أيام',
    'توزيع التسجيلات: قهوة '
        '${sukoonFormatBasisPointsArV38(categoryShareBasisPoints[0])}، '
        'حديقة '
        '${sukoonFormatBasisPointsArV38(categoryShareBasisPoints[1])}، '
        'سوق '
        '${sukoonFormatBasisPointsArV38(categoryShareBasisPoints[2])}، '
        'ثقافة '
        '${sukoonFormatBasisPointsArV38(categoryShareBasisPoints[3])}، '
        'أخرى '
        '${sukoonFormatBasisPointsArV38(categoryShareBasisPoints[4])}',
    'أكتر مكان اتزار ${mostVisitedPlace?.nameAr ?? 'لسه مفيش'} '
        'بـ${sukoonFormatIntArV38(mostVisitedPlace?.visits ?? 0)} زيارات، '
        'ونطاق التقريب المعلن $radiusLabelAr من غير أي إحداثيات دقيقة',
    sukoonSocialMapsPrivacyArV38,
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV38(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'places': _jsonList(places, (SukoonMapPlaceV38 p) => p.toJson()),
    'checkIns': _jsonList(checkIns, (SukoonCheckInV38 c) => c.toJson()),
    'sharingEnabled': sharingEnabled,
    'approximateRadiusMeters': approximateRadiusMeters,
  };

  factory SukoonSocialMapsStateV38.fromJson(Map<String, Object?> json) =>
      SukoonSocialMapsStateV38(
        places: _fromJsonList(json['places'], SukoonMapPlaceV38.fromJson),
        checkIns: _fromJsonList(json['checkIns'], SukoonCheckInV38.fromJson),
        sharingEnabled: json['sharingEnabled'] == true,
        approximateRadiusMeters:
            (json['approximateRadiusMeters'] as num?)?.toInt() ?? 500,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonSocialMapsStateV38 &&
      _listEq(other.places, places) &&
      _listEq(other.checkIns, checkIns) &&
      other.sharingEnabled == sharingEnabled &&
      other.approximateRadiusMeters == approximateRadiusMeters;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(places),
    Object.hashAll(checkIns),
    sharingEnabled,
    approximateRadiusMeters,
  );
}

/// Deterministic sample: ٦ أماكن (٤ محفوظة) و٢١ زيارة،
/// ٨ تسجيلات حضور (٦ خاصة و٢ نية مشاركة للأصدقاء) لكن
/// المشاركة مقفولة فالمشترك فعليًا صفر، ونطاق تقريب
/// ٥٠٠ متر. Sample data, labelled as such wherever shown.
SukoonSocialMapsStateV38 sukoonSocialMapsSampleV38() =>
    SukoonSocialMapsStateV38(
      places: const <SukoonMapPlaceV38>[
        SukoonMapPlaceV38(
          id: 'm1',
          nameAr: 'قهوة الحارة القديمة',
          areaAr: 'وسط البلد',
          category: SukoonPlaceCategoryV38.cafe,
          saved: true,
          visits: 6,
        ),
        SukoonMapPlaceV38(
          id: 'm2',
          nameAr: 'حديقة النيل الهادية',
          areaAr: 'الكورنيش',
          category: SukoonPlaceCategoryV38.park,
          saved: true,
          visits: 4,
        ),
        SukoonMapPlaceV38(
          id: 'm3',
          nameAr: 'سوق الحرفيين',
          areaAr: 'الحي القديم',
          category: SukoonPlaceCategoryV38.market,
          saved: false,
          visits: 3,
        ),
        SukoonMapPlaceV38(
          id: 'm4',
          nameAr: 'مكتبة الحي العامة',
          areaAr: 'شارع الجامعة',
          category: SukoonPlaceCategoryV38.culture,
          saved: true,
          visits: 2,
        ),
        SukoonMapPlaceV38(
          id: 'm5',
          nameAr: 'قهوة السطح',
          areaAr: 'حي الجامعة',
          category: SukoonPlaceCategoryV38.cafe,
          saved: true,
          visits: 5,
        ),
        SukoonMapPlaceV38(
          id: 'm6',
          nameAr: 'ورشة الخزف',
          areaAr: 'منطقة الحرف',
          category: SukoonPlaceCategoryV38.other,
          saved: false,
          visits: 1,
        ),
      ],
      checkIns: const <SukoonCheckInV38>[
        SukoonCheckInV38(id: 'c1', placeId: 'm1', daysAgo: 0),
        SukoonCheckInV38(id: 'c2', placeId: 'm5', daysAgo: 0),
        SukoonCheckInV38(
          id: 'c3',
          placeId: 'm2',
          daysAgo: 1,
          visibility: SukoonCheckInVisibilityV38.friends,
        ),
        SukoonCheckInV38(id: 'c4', placeId: 'm1', daysAgo: 2),
        SukoonCheckInV38(id: 'c5', placeId: 'm3', daysAgo: 3),
        SukoonCheckInV38(
          id: 'c6',
          placeId: 'm4',
          daysAgo: 6,
          visibility: SukoonCheckInVisibilityV38.friends,
        ),
        SukoonCheckInV38(id: 'c7', placeId: 'm5', daysAgo: 8),
        SukoonCheckInV38(id: 'c8', placeId: 'm6', daysAgo: 12),
      ],
      // sharingEnabled stays false: the default. The two
      // friends-intended check-ins share nothing until the
      // user explicitly enables sharing.
      approximateRadiusMeters: 500,
    );

/// Owns the social-maps mutations. Refusals are named
/// [SukoonSocialMapsResultV38] values; a non-private
/// check-in while sharing is off is refused by name, and a
/// radius under ١٠٠ metres is refused as too precise.
class SukoonSocialMapsControllerV38 extends ChangeNotifier {
  SukoonSocialMapsControllerV38([SukoonSocialMapsStateV38? initial])
    : _state = initial ?? sukoonSocialMapsSampleV38();

  SukoonSocialMapsStateV38 _state;
  SukoonSocialMapsStateV38 get state => _state;

  void _replace(SukoonSocialMapsStateV38 next) {
    _state = next;
    notifyListeners();
  }

  SukoonSocialMapsResultV38 addPlace(SukoonMapPlaceV38 place) {
    if (_state.placeById(place.id) != null) {
      return SukoonSocialMapsResultV38.refusedDuplicateId;
    }
    if (place.visits < 0) {
      return SukoonSocialMapsResultV38.refusedInvalidVisits;
    }
    _replace(
      _state.copyWith(places: <SukoonMapPlaceV38>[..._state.places, place]),
    );
    return SukoonSocialMapsResultV38.placeAdded;
  }

  SukoonSocialMapsResultV38 removePlace(String placeId) {
    if (_state.placeById(placeId) == null) {
      return SukoonSocialMapsResultV38.refusedUnknownPlace;
    }
    if (_state.checkInsAtPlace(placeId) > 0) {
      return SukoonSocialMapsResultV38.refusedPlaceHasCheckIns;
    }
    _replace(
      _state.copyWith(
        places: <SukoonMapPlaceV38>[
          for (final SukoonMapPlaceV38 p in _state.places)
            if (p.id != placeId) p,
        ],
      ),
    );
    return SukoonSocialMapsResultV38.placeRemoved;
  }

  SukoonSocialMapsResultV38 toggleSaved(String placeId) {
    final SukoonMapPlaceV38? place = _state.placeById(placeId);
    if (place == null) return SukoonSocialMapsResultV38.refusedUnknownPlace;
    _replace(
      _state.copyWith(
        places: <SukoonMapPlaceV38>[
          for (final SukoonMapPlaceV38 p in _state.places)
            if (p.id == placeId) p.copyWith(saved: !p.saved) else p,
        ],
      ),
    );
    return SukoonSocialMapsResultV38.savedToggled;
  }

  /// Records a check-in and bumps the place's visit count
  /// by exactly one. A non-private visibility while sharing
  /// is off is refused — enabling sharing is the user's
  /// explicit step, never a side effect of checking in.
  SukoonSocialMapsResultV38 checkIn(SukoonCheckInV38 checkIn) {
    if (_state.checkInById(checkIn.id) != null) {
      return SukoonSocialMapsResultV38.refusedDuplicateId;
    }
    final SukoonMapPlaceV38? place = _state.placeById(checkIn.placeId);
    if (place == null) return SukoonSocialMapsResultV38.refusedUnknownPlace;
    if (checkIn.daysAgo < 0) {
      return SukoonSocialMapsResultV38.refusedInvalidVisits;
    }
    if (checkIn.intendedShared && !_state.sharingEnabled) {
      return SukoonSocialMapsResultV38.refusedSharingOff;
    }
    _replace(
      _state.copyWith(
        places: <SukoonMapPlaceV38>[
          for (final SukoonMapPlaceV38 p in _state.places)
            if (p.id == place.id) p.copyWith(visits: p.visits + 1) else p,
        ],
        checkIns: <SukoonCheckInV38>[..._state.checkIns, checkIn],
      ),
    );
    return SukoonSocialMapsResultV38.checkedIn;
  }

  SukoonSocialMapsResultV38 removeCheckIn(String checkInId) {
    if (_state.checkInById(checkInId) == null) {
      return SukoonSocialMapsResultV38.refusedUnknownCheckIn;
    }
    _replace(
      _state.copyWith(
        checkIns: <SukoonCheckInV38>[
          for (final SukoonCheckInV38 c in _state.checkIns)
            if (c.id != checkInId) c,
        ],
      ),
    );
    return SukoonSocialMapsResultV38.checkInRemoved;
  }

  SukoonSocialMapsResultV38 setSharingEnabled(bool enabled) {
    _replace(_state.copyWith(sharingEnabled: enabled));
    return SukoonSocialMapsResultV38.sharingChanged;
  }

  SukoonSocialMapsResultV38 setApproximateRadiusMeters(int radiusMeters) {
    if (radiusMeters < sukoonSocialMapsMinRadiusMetersV38) {
      return SukoonSocialMapsResultV38.refusedRadiusTooPrecise;
    }
    if (radiusMeters > sukoonSocialMapsMaxRadiusMetersV38) {
      return SukoonSocialMapsResultV38.refusedRadiusTooWide;
    }
    _replace(_state.copyWith(approximateRadiusMeters: radiusMeters));
    return SukoonSocialMapsResultV38.radiusChanged;
  }

  void reset(SukoonSocialMapsStateV38 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Ledger widgets — calm solid surfaces; island pill is the functional glass
// ---------------------------------------------------------------------------

/// Petal corner (v26/v28 mark): three generous corners, one
/// tight bottom-end corner trailing the reading direction.
BorderRadiusDirectional _petalV38(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

class _SectionRuleV38 extends StatelessWidget {
  const _SectionRuleV38({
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

/// Computed progress bar: solid track, sage fill, petal
/// corner, 86% measure for the ledger asymmetry. [fraction]
/// is capped for drawing only; labels keep the honest figure.
class _ProgressBarV38 extends StatelessWidget {
  const _ProgressBarV38({required this.fraction, required this.palette});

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
          borderRadius: _petalV38(8),
          border: Border.all(color: palette.hairline),
        ),
        child: FractionallySizedBox(
          widthFactor: fraction.clamp(0.0, 1.0),
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: _petalV38(8),
            ),
          ),
        ),
      ),
    );
  }
}

/// A 48px tap chip with a written label. Text, not icons.
class _TapChipV38 extends StatelessWidget {
  const _TapChipV38({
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
            borderRadius: _petalV38(20),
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
class _LedgerRowV38 extends StatelessWidget {
  const _LedgerRowV38({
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

/// Shared kit scaffold: solid ground, island pill with the
/// one live fact, editorial header, then the kit's ledger.
class _KitScaffoldV38 extends StatelessWidget {
  const _KitScaffoldV38({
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

/// Base state plumbing shared by the three kits: own or
/// borrow the controller, rebuild on notify, dispose only
/// if owned.
abstract class _KitStateV38<W extends StatefulWidget, C extends ChangeNotifier>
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

/// The games kit as an interactive ledger: level hero in
/// exact permille, sessions whose chips remove them,
/// category shares summing to 10000, achievements whose
/// chips advance progress, and the honesty note in full.
/// Pass [controller] to own the state.
class SukoonGamesKitV38 extends StatefulWidget {
  const SukoonGamesKitV38({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonGamesControllerV38? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonGamesKitV38> createState() => _SukoonGamesKitV38State();
}

class _SukoonGamesKitV38State
    extends _KitStateV38<SukoonGamesKitV38, SukoonGamesControllerV38> {
  @override
  SukoonGamesControllerV38 createController() => SukoonGamesControllerV38();

  @override
  SukoonGamesControllerV38? get providedController => widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonGamesStateV38 s = controller.state;
    return _KitScaffoldV38(
      palette: palette,
      islandAr:
          'المستوى ${sukoonFormatIntArV38(s.level)} · سلسلة '
          '${sukoonFormatIntArV38(s.currentStreak)} أيام · نقاط '
          '${sukoonFormatPermilleArV38(s.scorePermille)}',
      eyebrowAr: 'سكون · الإصدار ٣٨ · الألعاب',
      titleAr:
          '${sukoonFormatIntArV38(s.totalScore)} نقطة في '
          '${sukoonFormatIntArV38(s.sessionCount)} جلسات',
      ledeAr:
          'فوز ${sukoonFormatPermilleArV38(s.winPermille)} ووقت لعب '
          '${sukoonFormatMinutesArV38(s.totalMinutes)}، وفاضل '
          '${sukoonFormatIntArV38(s.pointsToNextLevel)} نقطة للمستوى '
          'الجاي. بيانات تجريبية، والأزرار بتغيّر السجل فعلًا.',
      numeral: '38',
      children: <Widget>[
        SukoonHeroTileV28(
          label: 'المستوى ${sukoonFormatIntArV38(s.level)} من نقاط مسجلة',
          value:
              '${sukoonFormatIntArV38(s.pointsIntoLevel)} من '
              '${sukoonFormatIntArV38(sukoonGamesPointsPerLevelV38)} '
              '(${sukoonFormatPermilleArV38(s.levelPermille)})',
          caption:
              'أحسن جلسة ${sukoonFormatIntArV38(s.bestScore)} نقطة · '
              'متوسط الجلسة ${sukoonFormatIntArV38(s.averageScore)} · '
              'أطول سلسلة ${sukoonFormatIntArV38(s.longestStreak)} أيام',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV38(fraction: s.levelPermille / 1000, palette: palette),
        const SizedBox(height: 28),
        _SectionRuleV38(
          titleAr: 'الجلسات المسجلة',
          trailingAr:
              'ألغاز ${sukoonFormatBasisPointsArV38(s.categoryShareBasisPoints[0])} · '
              'أركيد ${sukoonFormatBasisPointsArV38(s.categoryShareBasisPoints[2])}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.sessions.isEmpty)
          Text(
            'مفيش جلسات مسجلة لسه؛ سجّل أول جلسة وهتتحسب هنا.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.sessions.length; i++)
          _LedgerRowV38(
            key: ValueKey<String>('v38-games-session-${s.sessions[i].id}'),
            labelAr: s.sessions[i].labelAr,
            noteAr:
                '${s.sessions[i].category.labelAr} · '
                '${s.sessions[i].dayLabelAr} · '
                '${sukoonFormatMinutesArV38(s.sessions[i].minutes)} · '
                '${s.sessions[i].won ? 'فوز' : 'خسارة'}',
            valueAr: s.sessions[i].scoreLabelAr,
            palette: palette,
            valueAccent: s.sessions[i].won,
            showHairline: i < s.sessions.length - 1,
            chips: <Widget>[
              _TapChipV38(
                key: ValueKey<String>(
                  'v38-games-session-remove-${s.sessions[i].id}',
                ),
                labelAr: 'امسح الجلسة دي',
                palette: palette,
                onTap: () =>
                    _event(controller.removeSession(s.sessions[i].id).labelAr),
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV38(
          titleAr: 'توزيع النقاط',
          trailingAr: 'حصص مجموعها مية في المية',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < SukoonGameCategoryV38.values.length; i++)
          _LedgerRowV38(
            key: ValueKey<String>(
              'v38-games-category-${SukoonGameCategoryV38.values[i].name}',
            ),
            labelAr: SukoonGameCategoryV38.values[i].labelAr,
            noteAr:
                '${sukoonFormatIntArV38(s.categorySessionCount(SukoonGameCategoryV38.values[i]))} جلسات مسجلة',
            valueAr:
                '${sukoonFormatIntArV38(s.categoryScore(SukoonGameCategoryV38.values[i]))} نقطة '
                '(${sukoonFormatBasisPointsArV38(s.categoryShareBasisPoints[i])})',
            palette: palette,
            showHairline: i < SukoonGameCategoryV38.values.length - 1,
          ),
        const SizedBox(height: 28),
        _SectionRuleV38(
          titleAr: 'الإنجازات',
          trailingAr:
              'مفتوح ${sukoonFormatIntArV38(s.unlockedCount)} من '
              '${sukoonFormatIntArV38(s.achievementCount)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.achievements.length; i++)
          _LedgerRowV38(
            key: ValueKey<String>(
              'v38-games-achievement-${s.achievements[i].id}',
            ),
            labelAr: s.achievements[i].labelAr,
            noteAr: s.achievements[i].unlocked
                ? 'مفتوح: التقدم وصل الهدف المعلن'
                : 'فاضل ${sukoonFormatIntArV38(s.achievements[i].remaining)} '
                      'على الهدف المعلن',
            valueAr:
                '${sukoonFormatIntArV38(s.achievements[i].countedProgress)} من '
                '${sukoonFormatIntArV38(s.achievements[i].target)} '
                '(${sukoonFormatPermilleArV38(s.achievements[i].progressPermille)})',
            palette: palette,
            valueAccent: s.achievements[i].unlocked,
            showHairline: i < s.achievements.length - 1,
            chips: <Widget>[
              _TapChipV38(
                key: ValueKey<String>(
                  'v38-games-achievement-advance-${s.achievements[i].id}',
                ),
                labelAr: 'قدّم واحد',
                palette: palette,
                filled: !s.achievements[i].unlocked,
                onTap: () => _event(
                  controller
                      .advanceAchievement(s.achievements[i].id, 1)
                      .labelAr,
                ),
              ),
            ],
          ),
        const SizedBox(height: 20),
        Text(
          sukoonGamesHonestyArV38,
          style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
        ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: 'سجّل جلسة ألغاز تجريبية ٥٠٠ نقطة',
          palette: palette,
          onTap: () {
            int n = s.sessionCount + 1;
            while (s.sessionById('extra-$n') != null) {
              n++;
            }
            _event(
              controller
                  .recordSession(
                    SukoonGameSessionV38(
                      id: 'extra-$n',
                      labelAr: 'جلسة تجريبية من الشاشة',
                      category: SukoonGameCategoryV38.puzzle,
                      score: 500,
                      maxScore: 1000,
                      minutes: 10,
                      daysAgo: 0,
                      won: true,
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

/// The podcast kit as an interactive ledger: listened hero
/// in exact permille, episodes whose chips queue, finish or
/// record a download, the queue re-timed at the declared
/// speed, storage budget in basis points, and the host
/// adapter honesty note in full. Pass [controller] to own
/// the state.
class SukoonPodcastKitV38 extends StatefulWidget {
  const SukoonPodcastKitV38({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonPodcastControllerV38? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonPodcastKitV38> createState() => _SukoonPodcastKitV38State();
}

class _SukoonPodcastKitV38State
    extends _KitStateV38<SukoonPodcastKitV38, SukoonPodcastControllerV38> {
  @override
  SukoonPodcastControllerV38 createController() => SukoonPodcastControllerV38();

  @override
  SukoonPodcastControllerV38? get providedController => widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonPodcastStateV38 s = controller.state;
    return _KitScaffoldV38(
      palette: palette,
      islandAr:
          'سمعت ${sukoonFormatPermilleArV38(s.listenedPermille)} · طابور '
          '${sukoonFormatIntArV38(s.queueCount)} حلقات بسرعة '
          '${s.speedLabelAr}',
      eyebrowAr: 'سكون · الإصدار ٣٨ · البودكاست',
      titleAr:
          '${sukoonFormatIntArV38(s.episodeCount)} حلقات من '
          '${sukoonFormatIntArV38(s.showCount)} برامج',
      ledeAr:
          'فاضل ${sukoonFormatSecondsArV38(s.remainingSeconds)} سماع، '
          'وتنزيلات ${sukoonFormatBytesArV38(s.downloadedBytesTotal)} من '
          'ميزانية ${sukoonFormatBytesArV38(s.storageBudgetBytes)}. '
          'بيانات تجريبية، والأزرار بتغيّر السجل فعلًا.',
      numeral: '38',
      children: <Widget>[
        SukoonHeroTileV28(
          label: 'طابور التشغيل بسرعة ${s.speedLabelAr} المعلنة',
          value:
              'فاضل ${sukoonFormatSecondsArV38(s.queueRemainingAtSpeedSeconds)} '
              'من ${sukoonFormatSecondsArV38(s.queueRemainingSeconds)} عادية',
          caption:
              'مخلص ${sukoonFormatIntArV38(s.finishedCount)} · شغال '
              '${sukoonFormatIntArV38(s.inProgressCount)} · لسه '
              '${sukoonFormatIntArV38(s.unstartedCount)} حلقات',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV38(fraction: s.listenedPermille / 1000, palette: palette),
        const SizedBox(height: 28),
        _SectionRuleV38(
          titleAr: 'الحلقات',
          trailingAr:
              'تنزيلات ${sukoonFormatBasisPointsArV38(s.storageBudgetBasisPoints)} '
              'من الميزانية',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.episodes.isEmpty)
          Text(
            'مفيش حلقات في الدفتر لسه؛ ضيف أول حلقة وهتتحسب هنا.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.episodes.length; i++)
          _LedgerRowV38(
            key: ValueKey<String>('v38-podcast-episode-${s.episodes[i].id}'),
            labelAr: s.episodes[i].titleAr,
            noteAr:
                '${s.episodes[i].showAr} · وقفت عند '
                '${s.episodes[i].positionLabelAr} من '
                '${s.episodes[i].durationLabelAr} · '
                '${s.episodes[i].downloadLabelAr}'
                '${s.isQueued(s.episodes[i].id) ? ' · في الطابور' : ''}',
            valueAr: s.episodes[i].finished
                ? 'مخلصة'
                : 'فاضل ${s.episodes[i].remainingLabelAr} '
                      '(${sukoonFormatPermilleArV38(s.episodes[i].progressPermille)})',
            palette: palette,
            valueAccent: s.episodes[i].finished,
            showHairline: i < s.episodes.length - 1,
            chips: <Widget>[
              _TapChipV38(
                key: ValueKey<String>('v38-podcast-queue-${s.episodes[i].id}'),
                labelAr: s.isQueued(s.episodes[i].id)
                    ? 'شيل من الطابور'
                    : 'حط في الطابور',
                palette: palette,
                filled: s.isQueued(s.episodes[i].id),
                onTap: () => _event(
                  (s.isQueued(s.episodes[i].id)
                          ? controller.dequeue(s.episodes[i].id)
                          : controller.enqueue(s.episodes[i].id))
                      .labelAr,
                ),
              ),
              _TapChipV38(
                key: ValueKey<String>('v38-podcast-finish-${s.episodes[i].id}'),
                labelAr: s.episodes[i].finished
                    ? 'ابدأ من الأول'
                    : 'علّمها مخلصة',
                palette: palette,
                onTap: () => _event(
                  (s.episodes[i].finished
                          ? controller.resetProgress(s.episodes[i].id)
                          : controller.markFinished(s.episodes[i].id))
                      .labelAr,
                ),
              ),
              _TapChipV38(
                key: ValueKey<String>(
                  'v38-podcast-download-${s.episodes[i].id}',
                ),
                labelAr: s.episodes[i].downloaded
                    ? 'امسح التنزيل'
                    : 'سجّل تنزيل ٤٠ ميجابايت',
                palette: palette,
                onTap: () => _event(
                  (s.episodes[i].downloaded
                          ? controller.removeDownload(s.episodes[i].id)
                          : controller.recordDownload(
                              s.episodes[i].id,
                              40000000,
                            ))
                      .labelAr,
                ),
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV38(
          titleAr: 'طابور التشغيل',
          trailingAr: 'بالترتيب المسجل',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.queueEpisodes.isEmpty)
          Text(
            'الطابور فاضي دلوقتي؛ حط حلقة وهتظهر هنا بترتيبها.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.queueEpisodes.length; i++)
          _LedgerRowV38(
            key: ValueKey<String>(
              'v38-podcast-queued-${s.queueEpisodes[i].id}',
            ),
            labelAr: s.queueEpisodes[i].titleAr,
            noteAr:
                '${s.queueEpisodes[i].showAr} · فاضل '
                '${s.queueEpisodes[i].remainingLabelAr} بسرعة عادية',
            valueAr:
                '${sukoonFormatSecondsArV38(s.remainingAtSpeedSeconds(s.queueEpisodes[i]))} '
                'بسرعة ${s.speedLabelAr}',
            palette: palette,
            showHairline: i < s.queueEpisodes.length - 1,
          ),
        const SizedBox(height: 28),
        _SectionRuleV38(
          titleAr: 'سرعة التشغيل',
          trailingAr: 'المعلنة ${s.speedLabelAr}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final int speed in <int>[1000, 1250, 1500, 2000])
              _TapChipV38(
                key: ValueKey<String>('v38-podcast-speed-$speed'),
                labelAr: sukoonFormatSpeedArV38(speed),
                palette: palette,
                filled: s.speedPermille == speed,
                onTap: () => _event(controller.setSpeedPermille(speed).labelAr),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          sukoonPodcastHonestyArV38,
          style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
        ),
      ],
    );
  }
}

/// The social-maps kit as an interactive ledger: sharing
/// state hero (off by default, effectively-shared exactly
/// zero), places whose chips save or check in privately,
/// check-ins with intended versus effective visibility,
/// category shares summing to 10000, and the privacy note
/// in full. Pass [controller] to own the state.
class SukoonSocialMapsKitV38 extends StatefulWidget {
  const SukoonSocialMapsKitV38({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonSocialMapsControllerV38? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonSocialMapsKitV38> createState() => _SukoonSocialMapsKitV38State();
}

class _SukoonSocialMapsKitV38State
    extends
        _KitStateV38<SukoonSocialMapsKitV38, SukoonSocialMapsControllerV38> {
  @override
  SukoonSocialMapsControllerV38 createController() =>
      SukoonSocialMapsControllerV38();

  @override
  SukoonSocialMapsControllerV38? get providedController => widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  String _placeName(String id) => controller.state.placeById(id)?.nameAr ?? id;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonSocialMapsStateV38 s = controller.state;
    return _KitScaffoldV38(
      palette: palette,
      islandAr: s.sharingEnabled
          ? 'المشاركة مفعلة تقريبيًا في نطاق ${s.radiusLabelAr} · '
                'مشترك فعليًا ${sukoonFormatIntArV38(s.effectivelySharedCount)}'
          : 'المشاركة مقفولة · مشترك فعليًا '
                '${sukoonFormatIntArV38(s.effectivelySharedCount)} · '
                'من غير موقع دقيق',
      eyebrowAr: 'سكون · الإصدار ٣٨ · خرائط اجتماعية',
      titleAr:
          '${sukoonFormatIntArV38(s.placeCount)} أماكن و'
          '${sukoonFormatIntArV38(s.checkInCount)} تسجيلات حضور',
      ledeAr:
          'المحفوظ ${sukoonFormatIntArV38(s.savedCount)} أماكن، '
          'والخصوصية الفعلية '
          '${sukoonFormatPermilleArV38(s.effectivelyPrivatePermille)}، '
          'ونطاق التقريب ${s.radiusLabelAr}. بيانات تجريبية، '
          'والأزرار بتغيّر السجل فعلًا.',
      numeral: '38',
      children: <Widget>[
        SukoonHeroTileV28(
          label: s.sharingEnabled
              ? 'المشاركة مفعلة باختيارك، تقريبية بس'
              : 'المشاركة مقفولة افتراضيًا',
          value:
              'مشترك فعليًا ${sukoonFormatIntArV38(s.effectivelySharedCount)} '
              'من ${sukoonFormatIntArV38(s.checkInCount)} تسجيلات',
          caption:
              'نية مشاركة ${sukoonFormatIntArV38(s.intendedSharedCount)} · '
              'خاصة ${sukoonFormatIntArV38(s.privateCount)} · '
              'نطاق تقريب ${s.radiusLabelAr} · مفيش إحداثيات دقيقة',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV38(
          fraction: s.effectivelyPrivatePermille / 1000,
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV38(
          titleAr: 'الأماكن',
          trailingAr:
              'قهوة ${sukoonFormatBasisPointsArV38(s.categoryShareBasisPoints[0])} '
              'من التسجيلات',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.places.isEmpty)
          Text(
            'مفيش أماكن في الدفتر لسه؛ ضيف أول مكان بمنطقته التقريبية.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.places.length; i++)
          _LedgerRowV38(
            key: ValueKey<String>('v38-maps-place-${s.places[i].id}'),
            labelAr:
                '${s.places[i].nameAr}${s.places[i].saved ? ' · محفوظ' : ''}',
            noteAr:
                '${s.places[i].category.labelAr} · ${s.places[i].areaAr} '
                '(منطقة تقريبية) · تسجيلات '
                '${sukoonFormatIntArV38(s.checkInsAtPlace(s.places[i].id))}',
            valueAr: '${sukoonFormatIntArV38(s.places[i].visits)} زيارات',
            palette: palette,
            valueAccent: s.places[i].saved,
            showHairline: i < s.places.length - 1,
            chips: <Widget>[
              _TapChipV38(
                key: ValueKey<String>('v38-maps-save-${s.places[i].id}'),
                labelAr: s.places[i].saved ? 'شيل من المحفوظة' : 'احفظ المكان',
                palette: palette,
                filled: s.places[i].saved,
                onTap: () =>
                    _event(controller.toggleSaved(s.places[i].id).labelAr),
              ),
              _TapChipV38(
                key: ValueKey<String>('v38-maps-checkin-${s.places[i].id}'),
                labelAr: 'سجّل حضور خاص',
                palette: palette,
                onTap: () {
                  int n = s.checkInCount + 1;
                  while (s.checkInById('extra-$n') != null) {
                    n++;
                  }
                  _event(
                    controller
                        .checkIn(
                          SukoonCheckInV38(
                            id: 'extra-$n',
                            placeId: s.places[i].id,
                            daysAgo: 0,
                          ),
                        )
                        .labelAr,
                  );
                },
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV38(
          titleAr: 'تسجيلات الحضور',
          trailingAr:
              'آخر سبع أيام ${sukoonFormatIntArV38(s.recentCheckInCount)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.checkIns.isEmpty)
          Text(
            'مفيش تسجيلات حضور لسه؛ سجّل حضور خاص وهيظهر هنا.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.checkIns.length; i++)
          _LedgerRowV38(
            key: ValueKey<String>('v38-maps-checkin-row-${s.checkIns[i].id}'),
            labelAr: _placeName(s.checkIns[i].placeId),
            noteAr:
                '${s.checkIns[i].dayLabelAr} · النية '
                '${s.checkIns[i].visibility.labelAr} · تقريبي في نطاق '
                '${s.radiusLabelAr}',
            valueAr: !s.checkIns[i].intendedShared
                ? 'خاص'
                : s.sharingEnabled
                ? 'مشترك تقريبيًا'
                : 'محجوب: المشاركة مقفولة',
            palette: palette,
            valueAccent: s.checkIns[i].intendedShared && s.sharingEnabled,
            showHairline: i < s.checkIns.length - 1,
            chips: <Widget>[
              _TapChipV38(
                key: ValueKey<String>(
                  'v38-maps-checkin-remove-${s.checkIns[i].id}',
                ),
                labelAr: 'امسح التسجيل ده',
                palette: palette,
                onTap: () =>
                    _event(controller.removeCheckIn(s.checkIns[i].id).labelAr),
              ),
            ],
          ),
        const SizedBox(height: 20),
        Text(
          sukoonSocialMapsPrivacyArV38,
          style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
        ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: s.sharingEnabled
              ? 'اقفل المشاركة وارجع للخاص كله'
              : 'فعّل المشاركة التقريبية بنطاق ${s.radiusLabelAr}',
          palette: palette,
          onTap: () =>
              _event(controller.setSharingEnabled(!s.sharingEnabled).labelAr),
        ),
      ],
    );
  }
}
