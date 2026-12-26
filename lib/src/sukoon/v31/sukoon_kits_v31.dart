// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v31 — interactive education / finance / productivity
/// kits as working ledgers.
///
/// v30 made health / travel / food *working kits*: a pure-Dart state
/// class with JSON, a [ChangeNotifier] controller that owns the
/// mutations, and one ledger widget whose taps drive the controller.
/// v31 applies the same depth to the three remaining everyday
/// domains:
///
///  * Education ([SukoonEducationStateV31]): courses whose progress
///    is exact integer permille (completed×1000÷total, floor — never
///    a rounded-up compliment), a scored quiz (points earned over
///    points possible, also permille), a study streak counted from
///    the recorded week, and a spaced-review queue whose intervals
///    grow/shrink by integer ease math when graded.
///  * Finance ([SukoonFinanceStateV31]): budget categories planned
///    in integer piastres whose shares are largest-remainder basis
///    points summing to exactly 10000 (١٠٠٪), spending derived from
///    the transaction ledger (never typed twice), an overspent
///    category reported as overspent with the exact excess, and a
///    savings goal with exact remaining/months arithmetic.
///  * Productivity ([SukoonProductivityStateV31]): tasks with
///    priorities on a three-column board (move/advance), focus
///    sessions against a daily goal, and completion stats that are
///    exact permille both by count and by priority weight.
///
/// Money reuses the v30 exact type through [SukoonMoneyV31] (integer
/// minor units; no doubles near money). Identity unchanged: calm
/// solid surfaces; glass functional only (the black island pill);
/// one sage accent with the gold seed as a micro-accent shape; no
/// glow, blobs, gradient headlines, emoji icons, cards in cards, or
/// identical trios; Arabic RTL first, body line-height 1.8, no
/// letter-spacing on Arabic, spacing on the 4px grid. Each state
/// exposes `auditInput` so `SukoonSlopAudit.check` can re-verify
/// the composition in code.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v30/sukoon_kits_v30.dart';

/// Version stamp for v31 kits.
const String sukoonKitsV31Version = '31.0.0';

/// Exact money for v31: the v30 integer-minor-unit type, aliased so
/// v31 code reads in its own version. All arithmetic stays integer.
typedef SukoonMoneyV31 = SukoonMoneyV30;

/// Arabic-Indic digits (٠١٢٣) for any value's string form.
String sukoonArabicDigitsV31(Object input) => sukoonArabicDigitsV30(input);

/// Grouped integer with Arabic thousands separator: «١٬٢٣٤٬٥٦٧».
String sukoonFormatIntArV31(int value) => sukoonFormatIntArV30(value);

/// Basis points as a percentage: 6250 → «٦٢٫٥٪», 6000 → «٦٠٪».
String sukoonFormatBasisPointsArV31(int basisPoints) =>
    sukoonFormatBasisPointsArV30(basisPoints);

/// Permille as a percentage with one decimal kept only when
/// non-zero: 666 → «٦٦٫٦٪», 600 → «٦٠٪», 1146 → «١١٤٫٦٪» (an
/// overspent category is allowed to read over ١٠٠٪ — honest).
String sukoonFormatPermilleArV31(int permille) {
  final bool negative = permille < 0;
  final int abs = permille.abs();
  final int whole = abs ~/ 10;
  final int tenth = abs % 10;
  final String sign = negative ? '−' : '';
  if (tenth == 0) return '$sign${sukoonFormatIntArV31(whole)}٪';
  return '$sign${sukoonFormatIntArV31(whole)}٫'
      '${sukoonArabicDigitsV31(tenth)}٪';
}

/// Exact permille of [part] over [whole]: `part×1000÷whole`, floor
/// for positive values, 0 when [whole] is not positive. Floor, not
/// round: 2 of 3 lessons is 666‰, never a flattering 667.
int sukoonPermilleV31(int part, int whole) =>
    whole <= 0 ? 0 : (part * 1000) ~/ whole;

/// Largest-remainder basis-point shares summing to exactly 10000
/// whenever the total weight is positive (v30 implementation).
List<int> sukoonBasisPointSharesV31(List<int> weights) =>
    sukoonBasisPointSharesV30(weights);

/// Minutes as «١ س ٢٥ د»; whole hours stay whole («٢ س»), under an
/// hour stays minutes («٤٥ د»).
String sukoonFormatMinutesArV31(int minutes) {
  final int h = minutes ~/ 60;
  final int m = minutes % 60;
  if (h == 0) return '${sukoonFormatIntArV31(m)} د';
  if (m == 0) return '${sukoonFormatIntArV31(h)} س';
  return '${sukoonFormatIntArV31(h)} س ${sukoonFormatIntArV31(m)} د';
}

/// The three v31 kits.
enum SukoonKitKindV31 { education, finance, productivity }

extension SukoonKitKindV31X on SukoonKitKindV31 {
  String get labelAr => switch (this) {
    SukoonKitKindV31.education => 'التعليم',
    SukoonKitKindV31.finance => 'المالية',
    SukoonKitKindV31.productivity => 'الإنتاجية',
  };

  String get noteAr => switch (this) {
    SukoonKitKindV31.education => 'دروس واختبار وسلسلة مذاكرة ومراجعة مجدولة',
    SukoonKitKindV31.finance => 'ميزانية بالقرش ومعاملات وهدف ادخار',
    SukoonKitKindV31.productivity => 'مهام بأولويات وجلسات تركيز ولوحة متابعة',
  };
}

/// Shared audit description for the three kit ledgers, same
/// geometry as v28–v30: varied 4px-grid spacing, one hero tile (no
/// equal siblings), two radii, the full type scale, nothing
/// centred, zero decorative glass — the island pill is the one
/// functional-glass surface — one accent, flat nesting, body
/// line-height 1.8, tap targets ≥ 48.
SukoonSlopAuditInput sukoonKitAuditInputV31(List<String> copyLines) =>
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
// Education — courses in exact permille, scored quiz, streak, review queue
// ---------------------------------------------------------------------------

/// One lesson in a course ledger.
@immutable
class SukoonLessonV31 {
  const SukoonLessonV31({
    required this.id,
    required this.titleAr,
    required this.minutes,
    this.done = false,
  });

  final String id;
  final String titleAr;
  final int minutes;
  final bool done;

  SukoonLessonV31 copyWith({bool? done}) => SukoonLessonV31(
    id: id,
    titleAr: titleAr,
    minutes: minutes,
    done: done ?? this.done,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'titleAr': titleAr,
    'minutes': minutes,
    'done': done,
  };

  factory SukoonLessonV31.fromJson(Map<String, Object?> json) =>
      SukoonLessonV31(
        id: json['id']! as String,
        titleAr: json['titleAr']! as String,
        minutes: (json['minutes']! as num).toInt(),
        done: (json['done'] as bool?) ?? false,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonLessonV31 &&
      other.id == id &&
      other.titleAr == titleAr &&
      other.minutes == minutes &&
      other.done == done;

  @override
  int get hashCode => Object.hash(id, titleAr, minutes, done);
}

/// A course: its lessons, and progress computed from them in exact
/// permille. Nothing here is typed twice.
@immutable
class SukoonCourseV31 {
  SukoonCourseV31({
    required this.id,
    required this.titleAr,
    required List<SukoonLessonV31> lessons,
  }) : lessons = List<SukoonLessonV31>.unmodifiable(lessons);

  final String id;
  final String titleAr;
  final List<SukoonLessonV31> lessons;

  int get totalLessons => lessons.length;
  int get completedLessons =>
      lessons.where((SukoonLessonV31 l) => l.done).length;
  int get remainingLessons => totalLessons - completedLessons;

  /// Exact progress permille: completed×1000÷total (floor).
  int get progressPermille => sukoonPermilleV31(completedLessons, totalLessons);

  bool get finished => totalLessons > 0 && remainingLessons == 0;

  int get remainingMinutes => lessons
      .where((SukoonLessonV31 l) => !l.done)
      .fold<int>(0, (int a, SukoonLessonV31 l) => a + l.minutes);

  int get completedMinutes => lessons
      .where((SukoonLessonV31 l) => l.done)
      .fold<int>(0, (int a, SukoonLessonV31 l) => a + l.minutes);

  /// First unfinished lesson in ledger order, or null.
  SukoonLessonV31? get nextLesson {
    for (final SukoonLessonV31 l in lessons) {
      if (!l.done) return l;
    }
    return null;
  }

  SukoonCourseV31 copyWith({List<SukoonLessonV31>? lessons}) => SukoonCourseV31(
    id: id,
    titleAr: titleAr,
    lessons: lessons ?? this.lessons,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'titleAr': titleAr,
    'lessons': <Map<String, Object?>>[
      for (final SukoonLessonV31 l in lessons) l.toJson(),
    ],
  };

  factory SukoonCourseV31.fromJson(Map<String, Object?> json) =>
      SukoonCourseV31(
        id: json['id']! as String,
        titleAr: json['titleAr']! as String,
        lessons: <SukoonLessonV31>[
          for (final Object? l in json['lessons']! as List<Object?>)
            SukoonLessonV31.fromJson(
              (l! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
        ],
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonCourseV31 &&
      other.id == id &&
      other.titleAr == titleAr &&
      other.lessons.length == lessons.length &&
      <bool>[
        for (int i = 0; i < lessons.length; i++) other.lessons[i] == lessons[i],
      ].every((bool e) => e);

  @override
  int get hashCode => Object.hash(id, titleAr, Object.hashAll(lessons));
}

/// One quiz question. [points] weights the score; a ٣-point question
/// is worth exactly three ١-point ones, in permille.
@immutable
class SukoonQuizQuestionV31 {
  const SukoonQuizQuestionV31({
    required this.id,
    required this.promptAr,
    required this.choicesAr,
    required this.correctIndex,
    required this.explanationAr,
    this.points = 1,
  });

  final String id;
  final String promptAr;
  final List<String> choicesAr;
  final int correctIndex;

  /// Shown after answering — the ledger explains, not just marks.
  final String explanationAr;
  final int points;

  bool isCorrect(int choiceIndex) => choiceIndex == correctIndex;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'promptAr': promptAr,
    'choicesAr': choicesAr,
    'correctIndex': correctIndex,
    'explanationAr': explanationAr,
    'points': points,
  };

  factory SukoonQuizQuestionV31.fromJson(Map<String, Object?> json) =>
      SukoonQuizQuestionV31(
        id: json['id']! as String,
        promptAr: json['promptAr']! as String,
        choicesAr: <String>[
          for (final Object? c in json['choicesAr']! as List<Object?>)
            c! as String,
        ],
        correctIndex: (json['correctIndex']! as num).toInt(),
        explanationAr: json['explanationAr']! as String,
        points: (json['points'] as num?)?.toInt() ?? 1,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonQuizQuestionV31 &&
      other.id == id &&
      other.promptAr == promptAr &&
      other.correctIndex == correctIndex &&
      other.explanationAr == explanationAr &&
      other.points == points &&
      other.choicesAr.length == choicesAr.length &&
      <bool>[
        for (int i = 0; i < choicesAr.length; i++)
          other.choicesAr[i] == choicesAr[i],
      ].every((bool e) => e);

  @override
  int get hashCode => Object.hash(
    id,
    promptAr,
    correctIndex,
    explanationAr,
    points,
    Object.hashAll(choicesAr),
  );
}

/// One recorded study day, for the streak and the weekly bars.
@immutable
class SukoonStudyDayV31 {
  const SukoonStudyDayV31({
    required this.dateIso,
    required this.weekdayAr,
    required this.minutes,
  });

  final String dateIso;
  final String weekdayAr;
  final int minutes;

  SukoonStudyDayV31 copyWith({int? minutes}) => SukoonStudyDayV31(
    dateIso: dateIso,
    weekdayAr: weekdayAr,
    minutes: minutes ?? this.minutes,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'dateIso': dateIso,
    'weekdayAr': weekdayAr,
    'minutes': minutes,
  };

  factory SukoonStudyDayV31.fromJson(Map<String, Object?> json) =>
      SukoonStudyDayV31(
        dateIso: json['dateIso']! as String,
        weekdayAr: json['weekdayAr']! as String,
        minutes: (json['minutes']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonStudyDayV31 &&
      other.dateIso == dateIso &&
      other.weekdayAr == weekdayAr &&
      other.minutes == minutes;

  @override
  int get hashCode => Object.hash(dateIso, weekdayAr, minutes);
}

/// One spaced-review item. [dueInDays] ≤ 0 means due now (negative
/// is overdue by that many days). Grading moves it: recalled grows
/// [intervalDays] by the integer [easePermille] factor (2500‰ =
/// ×2.5, floored, at least +1 day); forgotten resets the interval
/// to ١ day and records a lapse. No float ever touches the schedule.
@immutable
class SukoonReviewItemV31 {
  const SukoonReviewItemV31({
    required this.id,
    required this.titleAr,
    required this.courseAr,
    this.dueInDays = 0,
    this.intervalDays = 1,
    this.easePermille = 2500,
    this.repetitions = 0,
    this.lapses = 0,
  });

  final String id;
  final String titleAr;
  final String courseAr;
  final int dueInDays;
  final int intervalDays;

  /// Ease factor ×1000 (2500 = 2.5). Floored at 1300 on lapses.
  final int easePermille;
  final int repetitions;
  final int lapses;

  bool get isDue => dueInDays <= 0;
  bool get isOverdue => dueInDays < 0;

  /// «مستحقة النهارده» / «متأخرة يومين» / «بعد ٥ أيام».
  String get dueLabelAr {
    if (dueInDays == 0) return 'مستحقة النهارده';
    if (dueInDays == -1) return 'متأخرة يوم';
    if (dueInDays == -2) return 'متأخرة يومين';
    if (dueInDays < 0) {
      return 'متأخرة ${sukoonFormatIntArV31(-dueInDays)} أيام';
    }
    if (dueInDays == 1) return 'بكره';
    if (dueInDays == 2) return 'بعد يومين';
    return 'بعد ${sukoonFormatIntArV31(dueInDays)} أيام';
  }

  /// The item after a recall grade. Interval: max(interval+1,
  /// interval×ease÷1000) — integer math, always grows by ≥ ١ day.
  SukoonReviewItemV31 gradedRecalled() {
    final int grown = (intervalDays * easePermille) ~/ 1000;
    final int nextInterval = math.max(intervalDays + 1, grown);
    return SukoonReviewItemV31(
      id: id,
      titleAr: titleAr,
      courseAr: courseAr,
      dueInDays: nextInterval,
      intervalDays: nextInterval,
      easePermille: easePermille,
      repetitions: repetitions + 1,
      lapses: lapses,
    );
  }

  /// The item after a forgotten grade: back tomorrow, ease cut by
  /// ٢٠٠‰ but never below ١٣٠٠‰, lapse recorded honestly.
  SukoonReviewItemV31 gradedForgotten() => SukoonReviewItemV31(
    id: id,
    titleAr: titleAr,
    courseAr: courseAr,
    dueInDays: 1,
    intervalDays: 1,
    easePermille: math.max(1300, easePermille - 200),
    repetitions: repetitions,
    lapses: lapses + 1,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'titleAr': titleAr,
    'courseAr': courseAr,
    'dueInDays': dueInDays,
    'intervalDays': intervalDays,
    'easePermille': easePermille,
    'repetitions': repetitions,
    'lapses': lapses,
  };

  factory SukoonReviewItemV31.fromJson(Map<String, Object?> json) =>
      SukoonReviewItemV31(
        id: json['id']! as String,
        titleAr: json['titleAr']! as String,
        courseAr: json['courseAr']! as String,
        dueInDays: (json['dueInDays'] as num?)?.toInt() ?? 0,
        intervalDays: (json['intervalDays'] as num?)?.toInt() ?? 1,
        easePermille: (json['easePermille'] as num?)?.toInt() ?? 2500,
        repetitions: (json['repetitions'] as num?)?.toInt() ?? 0,
        lapses: (json['lapses'] as num?)?.toInt() ?? 0,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonReviewItemV31 &&
      other.id == id &&
      other.titleAr == titleAr &&
      other.courseAr == courseAr &&
      other.dueInDays == dueInDays &&
      other.intervalDays == intervalDays &&
      other.easePermille == easePermille &&
      other.repetitions == repetitions &&
      other.lapses == lapses;

  @override
  int get hashCode => Object.hash(
    id,
    titleAr,
    courseAr,
    dueInDays,
    intervalDays,
    easePermille,
    repetitions,
    lapses,
  );
}

/// Immutable education state: courses, one quiz with its answers so
/// far, the recorded study week (today last), and the review queue.
/// Every figure the kit shows — permille progress, quiz score,
/// streak, due count — is computed here from the data.
@immutable
class SukoonEducationStateV31 {
  SukoonEducationStateV31({
    required List<SukoonCourseV31> courses,
    required List<SukoonQuizQuestionV31> quiz,
    Map<String, int> quizAnswers = const <String, int>{},
    required List<SukoonStudyDayV31> week,
    required List<SukoonReviewItemV31> reviewItems,
    this.dailyGoalMinutes = 45,
    this.quizTitleAr = 'اختبار قصير',
    this.passPermille = 700,
  }) : courses = List<SukoonCourseV31>.unmodifiable(courses),
       quiz = List<SukoonQuizQuestionV31>.unmodifiable(quiz),
       quizAnswers = Map<String, int>.unmodifiable(quizAnswers),
       week = List<SukoonStudyDayV31>.unmodifiable(week),
       reviewItems = List<SukoonReviewItemV31>.unmodifiable(reviewItems) {
    if (week.isEmpty) {
      throw ArgumentError.value(week, 'week', 'needs at least today');
    }
    if (dailyGoalMinutes <= 0) {
      throw ArgumentError.value(
        dailyGoalMinutes,
        'dailyGoalMinutes',
        'must be positive',
      );
    }
    for (final SukoonQuizQuestionV31 q in quiz) {
      if (q.correctIndex < 0 || q.correctIndex >= q.choicesAr.length) {
        throw ArgumentError('question ${q.id}: correctIndex out of range');
      }
      if (q.points <= 0) {
        throw ArgumentError('question ${q.id}: points must be positive');
      }
    }
  }

  final List<SukoonCourseV31> courses;
  final List<SukoonQuizQuestionV31> quiz;

  /// questionId → chosen choice index. Absent = not answered yet.
  final Map<String, int> quizAnswers;

  /// Recorded study days, oldest first, today last.
  final List<SukoonStudyDayV31> week;
  final List<SukoonReviewItemV31> reviewItems;
  final int dailyGoalMinutes;
  final String quizTitleAr;

  /// Quiz pass mark in permille (700 = ٧٠٪).
  final int passPermille;

  // Lessons ---------------------------------------------------------------
  int get totalLessons =>
      courses.fold<int>(0, (int a, SukoonCourseV31 c) => a + c.totalLessons);
  int get completedLessons => courses.fold<int>(
    0,
    (int a, SukoonCourseV31 c) => a + c.completedLessons,
  );
  int get remainingLessons => totalLessons - completedLessons;

  /// Overall progress, weighted by lessons (not a mean of course
  /// percentages): completed×1000÷total, exact permille.
  int get overallPermille => sukoonPermilleV31(completedLessons, totalLessons);

  int get remainingMinutes => courses.fold<int>(
    0,
    (int a, SukoonCourseV31 c) => a + c.remainingMinutes,
  );
  int get completedMinutes => courses.fold<int>(
    0,
    (int a, SukoonCourseV31 c) => a + c.completedMinutes,
  );

  /// First unfinished course in ledger order, or null.
  SukoonCourseV31? get nextCourse {
    for (final SukoonCourseV31 c in courses) {
      if (!c.finished && c.totalLessons > 0) return c;
    }
    return null;
  }

  SukoonCourseV31? courseById(String id) {
    for (final SukoonCourseV31 c in courses) {
      if (c.id == id) return c;
    }
    return null;
  }

  // Quiz ------------------------------------------------------------------
  int get quizTotalPoints =>
      quiz.fold<int>(0, (int a, SukoonQuizQuestionV31 q) => a + q.points);

  int get quizAnsweredCount => quiz
      .where((SukoonQuizQuestionV31 q) => quizAnswers.containsKey(q.id))
      .length;

  int get quizCorrectCount => quiz
      .where(
        (SukoonQuizQuestionV31 q) =>
            quizAnswers.containsKey(q.id) && q.isCorrect(quizAnswers[q.id]!),
      )
      .length;

  /// Points actually earned so far (unanswered earns nothing yet).
  int get quizEarnedPoints => quiz.fold<int>(
    0,
    (int a, SukoonQuizQuestionV31 q) =>
        a +
        (quizAnswers.containsKey(q.id) && q.isCorrect(quizAnswers[q.id]!)
            ? q.points
            : 0),
  );

  /// Score permille over the whole quiz: earned×1000÷total points.
  /// Mid-quiz this is the floor already banked, stated as such.
  int get quizScorePermille =>
      sukoonPermilleV31(quizEarnedPoints, quizTotalPoints);

  bool get quizFinished => quiz.isNotEmpty && quizAnsweredCount == quiz.length;
  bool get quizPassed => quizFinished && quizScorePermille >= passPermille;

  /// First unanswered question, or null when the quiz is done.
  SukoonQuizQuestionV31? get nextQuestion {
    for (final SukoonQuizQuestionV31 q in quiz) {
      if (!quizAnswers.containsKey(q.id)) return q;
    }
    return null;
  }

  /// Most recently answered question in quiz order (for feedback).
  SukoonQuizQuestionV31? get lastAnsweredQuestion {
    SukoonQuizQuestionV31? last;
    for (final SukoonQuizQuestionV31 q in quiz) {
      if (quizAnswers.containsKey(q.id)) last = q;
    }
    return last;
  }

  // Streak ----------------------------------------------------------------
  SukoonStudyDayV31 get today => week.last;
  bool get todayGoalMet => today.minutes >= dailyGoalMinutes;
  int get todayRemainingMinutes =>
      math.max(0, dailyGoalMinutes - today.minutes);

  /// Consecutive goal-met days ending today — or ending yesterday
  /// while today is still in progress, so an unfinished today does
  /// not erase the streak before the day is over. [todayGoalMet]
  /// says which case it is; the number never pretends today counts
  /// before it has.
  int get studyStreak {
    int i = week.length - 1;
    if (i >= 0 && week[i].minutes < dailyGoalMinutes) i -= 1;
    int streak = 0;
    for (; i >= 0; i--) {
      if (week[i].minutes >= dailyGoalMinutes) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  int get weeklyStudyMinutes =>
      week.fold<int>(0, (int a, SukoonStudyDayV31 d) => a + d.minutes);

  /// Bar heights 0.0–1.0 normalised to the larger of the week's
  /// best day and the daily goal.
  List<double> weeklyBarFractions() {
    int peak = dailyGoalMinutes;
    for (final SukoonStudyDayV31 d in week) {
      peak = math.max(peak, d.minutes);
    }
    return <double>[
      for (final SukoonStudyDayV31 d in week)
        peak == 0 ? 0.0 : (d.minutes / peak).clamp(0.0, 1.0),
    ];
  }

  // Review queue ----------------------------------------------------------
  /// Due items first (most overdue first, then most lapses), then
  /// upcoming by due day. The queue order is the work order.
  List<SukoonReviewItemV31> get reviewQueue {
    final List<SukoonReviewItemV31> sorted =
        <SukoonReviewItemV31>[...reviewItems]
          ..sort((SukoonReviewItemV31 a, SukoonReviewItemV31 b) {
            final int byDue = a.dueInDays.compareTo(b.dueInDays);
            if (byDue != 0) return byDue;
            return b.lapses.compareTo(a.lapses);
          });
    return List<SukoonReviewItemV31>.unmodifiable(sorted);
  }

  List<SukoonReviewItemV31> get dueReviewItems =>
      reviewQueue.where((SukoonReviewItemV31 r) => r.isDue).toList();

  int get reviewDueCount => dueReviewItems.length;
  int get reviewOverdueCount =>
      reviewItems.where((SukoonReviewItemV31 r) => r.isOverdue).length;

  SukoonEducationStateV31 copyWith({
    List<SukoonCourseV31>? courses,
    Map<String, int>? quizAnswers,
    List<SukoonStudyDayV31>? week,
    List<SukoonReviewItemV31>? reviewItems,
  }) => SukoonEducationStateV31(
    courses: courses ?? this.courses,
    quiz: quiz,
    quizAnswers: quizAnswers ?? this.quizAnswers,
    week: week ?? this.week,
    reviewItems: reviewItems ?? this.reviewItems,
    dailyGoalMinutes: dailyGoalMinutes,
    quizTitleAr: quizTitleAr,
    passPermille: passPermille,
  );

  List<String> get copyLines => <String>[
    'التعليم · ${today.weekdayAr}',
    'خلصت ${sukoonFormatIntArV31(completedLessons)} من '
        '${sukoonFormatIntArV31(totalLessons)} درسًا '
        '(${sukoonFormatPermilleArV31(overallPermille)})',
    'باقي ${sukoonFormatIntArV31(remainingLessons)} درسًا '
        'في ${sukoonFormatMinutesArV31(remainingMinutes)}',
    for (final SukoonCourseV31 c in courses)
      '${c.titleAr}: ${sukoonFormatIntArV31(c.completedLessons)} من '
          '${sukoonFormatIntArV31(c.totalLessons)} '
          '(${sukoonFormatPermilleArV31(c.progressPermille)})',
    '$quizTitleAr: أجبت ${sukoonFormatIntArV31(quizAnsweredCount)} من '
        '${sukoonFormatIntArV31(quiz.length)}، ونقاطك '
        '${sukoonFormatIntArV31(quizEarnedPoints)} من '
        '${sukoonFormatIntArV31(quizTotalPoints)}',
    'مذاكرة النهارده ${sukoonFormatMinutesArV31(today.minutes)} '
        'من هدف ${sukoonFormatMinutesArV31(dailyGoalMinutes)}',
    'سلسلة المذاكرة ${sukoonFormatIntArV31(studyStreak)} أيام',
    'مراجعة مستحقة: ${sukoonFormatIntArV31(reviewDueCount)} '
        'من ${sukoonFormatIntArV31(reviewItems.length)}',
    for (final SukoonReviewItemV31 r in dueReviewItems)
      '${r.titleAr} — ${r.dueLabelAr}',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV31(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'courses': <Map<String, Object?>>[
      for (final SukoonCourseV31 c in courses) c.toJson(),
    ],
    'quiz': <Map<String, Object?>>[
      for (final SukoonQuizQuestionV31 q in quiz) q.toJson(),
    ],
    'quizAnswers': quizAnswers,
    'week': <Map<String, Object?>>[
      for (final SukoonStudyDayV31 d in week) d.toJson(),
    ],
    'reviewItems': <Map<String, Object?>>[
      for (final SukoonReviewItemV31 r in reviewItems) r.toJson(),
    ],
    'dailyGoalMinutes': dailyGoalMinutes,
    'quizTitleAr': quizTitleAr,
    'passPermille': passPermille,
  };

  factory SukoonEducationStateV31.fromJson(Map<String, Object?> json) =>
      SukoonEducationStateV31(
        courses: <SukoonCourseV31>[
          for (final Object? c in json['courses']! as List<Object?>)
            SukoonCourseV31.fromJson(
              (c! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
        ],
        quiz: <SukoonQuizQuestionV31>[
          for (final Object? q in json['quiz']! as List<Object?>)
            SukoonQuizQuestionV31.fromJson(
              (q! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
        ],
        quizAnswers: <String, int>{
          for (final MapEntry<Object?, Object?> e
              in (json['quizAnswers']! as Map<Object?, Object?>).entries)
            e.key! as String: (e.value! as num).toInt(),
        },
        week: <SukoonStudyDayV31>[
          for (final Object? d in json['week']! as List<Object?>)
            SukoonStudyDayV31.fromJson(
              (d! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
        ],
        reviewItems: <SukoonReviewItemV31>[
          for (final Object? r in json['reviewItems']! as List<Object?>)
            SukoonReviewItemV31.fromJson(
              (r! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
        ],
        dailyGoalMinutes: (json['dailyGoalMinutes'] as num?)?.toInt() ?? 45,
        quizTitleAr: (json['quizTitleAr'] as String?) ?? 'اختبار قصير',
        passPermille: (json['passPermille'] as num?)?.toInt() ?? 700,
      );
}

/// Deterministic sample: ٩ من ١٥ درسًا (٦٠٠‰ بالضبط)، اختبار
/// ٤ أسئلة أُجيب سؤالان منهما، أسبوع مذاكرة هدفه ٤٥ دقيقة،
/// و٣ مراجعات مستحقة. Sample data, labelled as such in the demo.
SukoonEducationStateV31 sukoonEducationSampleV31() => SukoonEducationStateV31(
  courses: <SukoonCourseV31>[
    SukoonCourseV31(
      id: 'arabic',
      titleAr: 'العربية: النحو',
      lessons: const <SukoonLessonV31>[
        SukoonLessonV31(
          id: 'ar-1',
          titleAr: 'الجملة الاسمية',
          minutes: 18,
          done: true,
        ),
        SukoonLessonV31(
          id: 'ar-2',
          titleAr: 'كان وأخواتها',
          minutes: 20,
          done: true,
        ),
        SukoonLessonV31(
          id: 'ar-3',
          titleAr: 'إنّ وأخواتها',
          minutes: 16,
          done: true,
        ),
        SukoonLessonV31(id: 'ar-4', titleAr: 'الحال', minutes: 22, done: true),
        SukoonLessonV31(id: 'ar-5', titleAr: 'التمييز', minutes: 19),
        SukoonLessonV31(id: 'ar-6', titleAr: 'المفعول المطلق', minutes: 21),
      ],
    ),
    SukoonCourseV31(
      id: 'math',
      titleAr: 'أساسيات الجبر',
      lessons: const <SukoonLessonV31>[
        SukoonLessonV31(
          id: 'ma-1',
          titleAr: 'المعادلات الخطية',
          minutes: 22,
          done: true,
        ),
        SukoonLessonV31(
          id: 'ma-2',
          titleAr: 'المتباينات',
          minutes: 20,
          done: true,
        ),
        SukoonLessonV31(
          id: 'ma-3',
          titleAr: 'الدوال ورسومها',
          minutes: 24,
          done: true,
        ),
        SukoonLessonV31(
          id: 'ma-4',
          titleAr: 'المعادلات التربيعية',
          minutes: 24,
        ),
        SukoonLessonV31(id: 'ma-5', titleAr: 'أنظمة المعادلات', minutes: 26),
      ],
    ),
    SukoonCourseV31(
      id: 'history',
      titleAr: 'تاريخ مصر الحديث',
      lessons: const <SukoonLessonV31>[
        SukoonLessonV31(
          id: 'hi-1',
          titleAr: 'الحملة الفرنسية',
          minutes: 15,
          done: true,
        ),
        SukoonLessonV31(
          id: 'hi-2',
          titleAr: 'محمد علي وبناء الدولة',
          minutes: 17,
          done: true,
        ),
        SukoonLessonV31(id: 'hi-3', titleAr: 'ثورة ١٩١٩', minutes: 15),
        SukoonLessonV31(id: 'hi-4', titleAr: 'ثورة ١٩٥٢', minutes: 17),
      ],
    ),
  ],
  quizTitleAr: 'اختبار النحو القصير',
  quiz: const <SukoonQuizQuestionV31>[
    SukoonQuizQuestionV31(
      id: 'q1',
      promptAr: '«الجوُّ صافٍ» — ما إعراب «صافٍ»؟',
      choicesAr: <String>['مبتدأ', 'خبر مرفوع', 'حال منصوبة'],
      correctIndex: 1,
      explanationAr: '«الجو» مبتدأ و«صافٍ» خبره المرفوع.',
      points: 2,
    ),
    SukoonQuizQuestionV31(
      id: 'q2',
      promptAr: 'أي جملة فيها اسم «إنّ» منصوب؟',
      choicesAr: <String>[
        'إنّ العلمُ نافعٌ',
        'إنّ العلمَ نافعٌ',
        'إنّ في العلمِ نفعًا',
      ],
      correctIndex: 1,
      explanationAr: 'اسم «إنّ» منصوب دائمًا: العلمَ.',
      points: 3,
    ),
    SukoonQuizQuestionV31(
      id: 'q3',
      promptAr: '«جاء الطالبُ مسرعًا» — «مسرعًا» حال لأنها…',
      choicesAr: <String>[
        'وصفت هيئة الطالب وقت المجيء',
        'وقعت بعد فعل',
        'جاءت نكرة منصوبة فقط',
      ],
      correctIndex: 0,
      explanationAr: 'الحال وصف فضلة يبين هيئة صاحبه وقت الفعل.',
      points: 2,
    ),
    SukoonQuizQuestionV31(
      id: 'q4',
      promptAr: '«ازداد الطالبُ علمًا» — «علمًا» تمييز لأنه…',
      choicesAr: <String>[
        'أزال إبهام الازدياد',
        'دلّ على زمن الفعل',
        'جاء بعد اسم معرفة',
      ],
      correctIndex: 0,
      explanationAr: 'التمييز يزيل إبهام ما قبله: ازداد في ماذا؟ علمًا.',
      points: 3,
    ),
  ],
  // q1 answered correctly (٢ نقطة), q2 answered wrongly (٠).
  quizAnswers: const <String, int>{'q1': 1, 'q2': 0},
  week: const <SukoonStudyDayV31>[
    SukoonStudyDayV31(dateIso: '2026-12-20', weekdayAr: 'الأحد', minutes: 50),
    SukoonStudyDayV31(dateIso: '2026-12-21', weekdayAr: 'الاثنين', minutes: 30),
    SukoonStudyDayV31(
      dateIso: '2026-12-22',
      weekdayAr: 'الثلاثاء',
      minutes: 60,
    ),
    SukoonStudyDayV31(
      dateIso: '2026-12-23',
      weekdayAr: 'الأربعاء',
      minutes: 45,
    ),
    SukoonStudyDayV31(dateIso: '2026-12-24', weekdayAr: 'الخميس', minutes: 20),
    SukoonStudyDayV31(dateIso: '2026-12-25', weekdayAr: 'الجمعة', minutes: 55),
    SukoonStudyDayV31(dateIso: '2026-12-26', weekdayAr: 'السبت', minutes: 35),
  ],
  reviewItems: const <SukoonReviewItemV31>[
    SukoonReviewItemV31(
      id: 'rev-kan',
      titleAr: 'كان وأخواتها: رفع الاسم ونصب الخبر',
      courseAr: 'العربية: النحو',
      dueInDays: -1,
      intervalDays: 3,
      repetitions: 2,
      lapses: 1,
    ),
    SukoonReviewItemV31(
      id: 'rev-hal',
      titleAr: 'الحال وصاحبها',
      courseAr: 'العربية: النحو',
      dueInDays: 0,
      intervalDays: 6,
      repetitions: 3,
    ),
    SukoonReviewItemV31(
      id: 'rev-eq',
      titleAr: 'حل المعادلة الخطية بخطوتين',
      courseAr: 'أساسيات الجبر',
      dueInDays: 0,
      intervalDays: 2,
      easePermille: 2300,
      repetitions: 1,
      lapses: 2,
    ),
    SukoonReviewItemV31(
      id: 'rev-inna',
      titleAr: 'إنّ وأخواتها: نصب الاسم ورفع الخبر',
      courseAr: 'العربية: النحو',
      dueInDays: 2,
      intervalDays: 9,
      repetitions: 4,
    ),
    SukoonReviewItemV31(
      id: 'rev-1919',
      titleAr: 'أسباب ثورة ١٩١٩',
      courseAr: 'تاريخ مصر الحديث',
      dueInDays: 5,
      intervalDays: 12,
      repetitions: 5,
    ),
  ],
);

/// Owns the education mutations. The widget listens; a host can
/// also drive it from a reminder action and the ledger follows.
class SukoonEducationControllerV31 extends ChangeNotifier {
  SukoonEducationControllerV31([SukoonEducationStateV31? initial])
    : _state = initial ?? sukoonEducationSampleV31();

  SukoonEducationStateV31 _state;
  SukoonEducationStateV31 get state => _state;

  void _replace(SukoonEducationStateV31 next) {
    _state = next;
    notifyListeners();
  }

  /// Ticks/unticks one lesson. Unknown ids are a no-op.
  void toggleLesson(String courseId, String lessonId) {
    bool changed = false;
    final List<SukoonCourseV31> courses = <SukoonCourseV31>[
      for (final SukoonCourseV31 c in _state.courses)
        if (c.id == courseId)
          c.copyWith(
            lessons: <SukoonLessonV31>[
              for (final SukoonLessonV31 l in c.lessons)
                if (l.id == lessonId)
                  () {
                    changed = true;
                    return l.copyWith(done: !l.done);
                  }()
                else
                  l,
            ],
          )
        else
          c,
    ];
    if (changed) _replace(_state.copyWith(courses: courses));
  }

  /// Completes the next unfinished lesson of [courseId] (or of the
  /// first unfinished course). Returns its title, or null when
  /// everything is done.
  String? completeNextLesson([String? courseId]) {
    final SukoonCourseV31? course = courseId == null
        ? _state.nextCourse
        : _state.courseById(courseId);
    final SukoonLessonV31? lesson = course?.nextLesson;
    if (course == null || lesson == null) return null;
    toggleLesson(course.id, lesson.id);
    return lesson.titleAr;
  }

  /// Records a quiz answer. Answering twice is a no-op — the first
  /// answer is the scored one, stated in the kit copy.
  bool answerQuiz(String questionId, int choiceIndex) {
    SukoonQuizQuestionV31? question;
    for (final SukoonQuizQuestionV31 q in _state.quiz) {
      if (q.id == questionId) question = q;
    }
    if (question == null) return false;
    if (choiceIndex < 0 || choiceIndex >= question.choicesAr.length) {
      throw ArgumentError.value(choiceIndex, 'choiceIndex', 'out of range');
    }
    if (_state.quizAnswers.containsKey(questionId)) return false;
    _replace(
      _state.copyWith(
        quizAnswers: <String, int>{
          ..._state.quizAnswers,
          questionId: choiceIndex,
        },
      ),
    );
    return true;
  }

  void resetQuiz() {
    if (_state.quizAnswers.isEmpty) return;
    _replace(_state.copyWith(quizAnswers: const <String, int>{}));
  }

  /// Adds study minutes to today (a finished session, say).
  void logStudyMinutes(int minutes) {
    if (minutes <= 0) {
      throw ArgumentError.value(minutes, 'minutes', 'must be positive');
    }
    final List<SukoonStudyDayV31> week = <SukoonStudyDayV31>[..._state.week];
    week[week.length - 1] = week.last.copyWith(
      minutes: week.last.minutes + minutes,
    );
    _replace(_state.copyWith(week: week));
  }

  /// Grades one review item; the schedule math lives on the item.
  void gradeReview(String itemId, {required bool recalled}) {
    bool changed = false;
    final List<SukoonReviewItemV31> items = <SukoonReviewItemV31>[
      for (final SukoonReviewItemV31 r in _state.reviewItems)
        if (r.id == itemId)
          () {
            changed = true;
            return recalled ? r.gradedRecalled() : r.gradedForgotten();
          }()
        else
          r,
    ];
    if (changed) _replace(_state.copyWith(reviewItems: items));
  }

  void reset(SukoonEducationStateV31 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Finance — budget in exact piastres, transaction ledger, savings goal
// ---------------------------------------------------------------------------

/// Income or expense. Amounts are stored positive; the kind carries
/// the sign, so a ledger line never hides a minus in a number.
enum SukoonTransactionKindV31 { income, expense }

extension SukoonTransactionKindV31X on SukoonTransactionKindV31 {
  String get labelAr => switch (this) {
    SukoonTransactionKindV31.income => 'دخل',
    SukoonTransactionKindV31.expense => 'مصروف',
  };
}

/// One budget category with its planned amount. Spent is *derived*
/// from the transaction ledger by the state — see
/// [SukoonBudgetLineV31] — so the plan and the spending can never
/// disagree with the transactions.
@immutable
class SukoonBudgetCategoryV31 {
  const SukoonBudgetCategoryV31({
    required this.id,
    required this.labelAr,
    required this.planned,
  });

  final String id;
  final String labelAr;

  /// Planned for the month, integer piastres.
  final SukoonMoneyV31 planned;

  SukoonBudgetCategoryV31 copyWith({SukoonMoneyV31? planned}) =>
      SukoonBudgetCategoryV31(
        id: id,
        labelAr: labelAr,
        planned: planned ?? this.planned,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'planned': planned.toJson(),
  };

  factory SukoonBudgetCategoryV31.fromJson(Map<String, Object?> json) =>
      SukoonBudgetCategoryV31(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        planned: SukoonMoneyV31.fromJson(
          (json['planned']! as Map<Object?, Object?>).cast<String, Object?>(),
        ),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonBudgetCategoryV31 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.planned == planned;

  @override
  int get hashCode => Object.hash(id, labelAr, planned);
}

/// One ledger transaction. [categoryId] links an expense to its
/// budget category (null for income or uncategorised spending,
/// which the state reports separately rather than hiding).
@immutable
class SukoonTransactionV31 {
  const SukoonTransactionV31({
    required this.id,
    required this.labelAr,
    required this.kind,
    required this.amount,
    required this.dateLabelAr,
    this.categoryId,
  });

  final String id;
  final String labelAr;
  final SukoonTransactionKindV31 kind;

  /// Always positive; [kind] carries the sign.
  final SukoonMoneyV31 amount;
  final String dateLabelAr;
  final String? categoryId;

  SukoonMoneyV31 get signedAmount =>
      kind == SukoonTransactionKindV31.income ? amount : -amount;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'kind': kind.name,
    'amount': amount.toJson(),
    'dateLabelAr': dateLabelAr,
    'categoryId': categoryId,
  };

  factory SukoonTransactionV31.fromJson(Map<String, Object?> json) =>
      SukoonTransactionV31(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        kind: SukoonTransactionKindV31.values.byName(json['kind']! as String),
        amount: SukoonMoneyV31.fromJson(
          (json['amount']! as Map<Object?, Object?>).cast<String, Object?>(),
        ),
        dateLabelAr: json['dateLabelAr']! as String,
        categoryId: json['categoryId'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonTransactionV31 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.kind == kind &&
      other.amount == amount &&
      other.dateLabelAr == dateLabelAr &&
      other.categoryId == categoryId;

  @override
  int get hashCode =>
      Object.hash(id, labelAr, kind, amount, dateLabelAr, categoryId);
}

/// A computed budget line: category + spent (from transactions) +
/// its exact share of the plan. [spentPermille] may exceed 1000 —
/// that is the honest overspend signal, with [overspend] the exact
/// excess in piastres.
@immutable
class SukoonBudgetLineV31 {
  const SukoonBudgetLineV31({
    required this.category,
    required this.spent,
    required this.plannedShareBasisPoints,
    required this.spentShareBasisPoints,
  });

  final SukoonBudgetCategoryV31 category;
  final SukoonMoneyV31 spent;

  /// Share of total planned, largest-remainder basis points; the
  /// lines' shares sum to exactly 10000.
  final int plannedShareBasisPoints;

  /// Share of total spent, same exact method.
  final int spentShareBasisPoints;

  SukoonMoneyV31 get planned => category.planned;
  SukoonMoneyV31 get remaining => planned - spent;
  bool get isOverspent => spent > planned;
  SukoonMoneyV31 get overspend =>
      isOverspent ? spent - planned : SukoonMoneyV31.zero;

  /// Spent as permille of planned (floor); >1000 when overspent.
  int get spentPermille =>
      sukoonPermilleV31(spent.minorUnits, planned.minorUnits);

  /// Bar fraction capped at 1.0 for drawing; the label keeps the
  /// uncapped permille.
  double get spentFraction => planned.minorUnits <= 0
      ? (spent.minorUnits > 0 ? 1.0 : 0.0)
      : (spent.minorUnits / planned.minorUnits).clamp(0.0, 1.0);
}

/// A savings goal with exact remaining and months-to-goal math.
@immutable
class SukoonSavingsGoalV31 {
  const SukoonSavingsGoalV31({
    required this.labelAr,
    required this.target,
    required this.saved,
    required this.monthlyContribution,
  });

  final String labelAr;
  final SukoonMoneyV31 target;
  final SukoonMoneyV31 saved;
  final SukoonMoneyV31 monthlyContribution;

  int get progressPermille =>
      sukoonPermilleV31(saved.minorUnits, target.minorUnits);
  SukoonMoneyV31 get remaining =>
      saved >= target ? SukoonMoneyV31.zero : target - saved;
  bool get reached => target.minorUnits > 0 && saved >= target;

  /// Whole months of [monthlyContribution] still needed, ceiling
  /// in integer math; 0 when reached, null when no contribution is
  /// set (the goal then has no honest date).
  int? get monthsToGoal {
    if (reached) return 0;
    if (monthlyContribution.minorUnits <= 0) return null;
    final int rem = remaining.minorUnits;
    final int per = monthlyContribution.minorUnits;
    return (rem + per - 1) ~/ per;
  }

  SukoonSavingsGoalV31 copyWith({
    SukoonMoneyV31? saved,
    SukoonMoneyV31? monthlyContribution,
  }) => SukoonSavingsGoalV31(
    labelAr: labelAr,
    target: target,
    saved: saved ?? this.saved,
    monthlyContribution: monthlyContribution ?? this.monthlyContribution,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'labelAr': labelAr,
    'target': target.toJson(),
    'saved': saved.toJson(),
    'monthlyContribution': monthlyContribution.toJson(),
  };

  factory SukoonSavingsGoalV31.fromJson(Map<String, Object?> json) =>
      SukoonSavingsGoalV31(
        labelAr: json['labelAr']! as String,
        target: SukoonMoneyV31.fromJson(
          (json['target']! as Map<Object?, Object?>).cast<String, Object?>(),
        ),
        saved: SukoonMoneyV31.fromJson(
          (json['saved']! as Map<Object?, Object?>).cast<String, Object?>(),
        ),
        monthlyContribution: SukoonMoneyV31.fromJson(
          (json['monthlyContribution']! as Map<Object?, Object?>)
              .cast<String, Object?>(),
        ),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonSavingsGoalV31 &&
      other.labelAr == labelAr &&
      other.target == target &&
      other.saved == saved &&
      other.monthlyContribution == monthlyContribution;

  @override
  int get hashCode => Object.hash(labelAr, target, saved, monthlyContribution);
}

/// Immutable finance state for one month: categories with planned
/// amounts, the transaction ledger spending is derived from, and a
/// savings goal. Income is derived from income transactions too —
/// one ledger, every figure computed.
@immutable
class SukoonFinanceStateV31 {
  SukoonFinanceStateV31({
    required this.monthLabelAr,
    required List<SukoonBudgetCategoryV31> categories,
    required List<SukoonTransactionV31> transactions,
    required this.savingsGoal,
  }) : categories = List<SukoonBudgetCategoryV31>.unmodifiable(categories),
       transactions = List<SukoonTransactionV31>.unmodifiable(transactions) {
    final Set<String> ids = <String>{};
    for (final SukoonBudgetCategoryV31 c in categories) {
      if (!ids.add(c.id)) {
        throw ArgumentError('duplicate category id: ${c.id}');
      }
      if (c.planned.isNegative) {
        throw ArgumentError('category ${c.id}: planned must be ≥ 0');
      }
    }
    for (final SukoonTransactionV31 t in transactions) {
      if (t.amount.minorUnits <= 0) {
        throw ArgumentError('transaction ${t.id}: amount must be positive');
      }
    }
  }

  final String monthLabelAr;
  final List<SukoonBudgetCategoryV31> categories;

  /// Ledger order as recorded; the kit shows newest last-added
  /// first by reversing a copy, never by mutating this list.
  final List<SukoonTransactionV31> transactions;
  final SukoonSavingsGoalV31 savingsGoal;

  SukoonMoneyV31 get incomeTotal => transactions
      .where(
        (SukoonTransactionV31 t) => t.kind == SukoonTransactionKindV31.income,
      )
      .fold<SukoonMoneyV31>(
        SukoonMoneyV31.zero,
        (SukoonMoneyV31 a, SukoonTransactionV31 t) => a + t.amount,
      );

  SukoonMoneyV31 get expenseTotal => transactions
      .where(
        (SukoonTransactionV31 t) => t.kind == SukoonTransactionKindV31.expense,
      )
      .fold<SukoonMoneyV31>(
        SukoonMoneyV31.zero,
        (SukoonMoneyV31 a, SukoonTransactionV31 t) => a + t.amount,
      );

  /// Income − expenses, exact to the piastre; negative is reported
  /// negative.
  SukoonMoneyV31 get balance => incomeTotal - expenseTotal;

  SukoonMoneyV31 get plannedTotal => categories.fold<SukoonMoneyV31>(
    SukoonMoneyV31.zero,
    (SukoonMoneyV31 a, SukoonBudgetCategoryV31 c) => a + c.planned,
  );

  /// Income not assigned to any category plan. Negative means the
  /// plan itself exceeds income — said plainly, not clamped.
  SukoonMoneyV31 get unallocated => incomeTotal - plannedTotal;

  /// Spent in one category, summed from its expense transactions.
  SukoonMoneyV31 spentFor(String categoryId) => transactions
      .where(
        (SukoonTransactionV31 t) =>
            t.kind == SukoonTransactionKindV31.expense &&
            t.categoryId == categoryId,
      )
      .fold<SukoonMoneyV31>(
        SukoonMoneyV31.zero,
        (SukoonMoneyV31 a, SukoonTransactionV31 t) => a + t.amount,
      );

  /// Expenses with no (or an unknown) category — surfaced, never
  /// silently dropped from the totals.
  SukoonMoneyV31 get uncategorisedSpent {
    final Set<String> known = <String>{
      for (final SukoonBudgetCategoryV31 c in categories) c.id,
    };
    return transactions
        .where(
          (SukoonTransactionV31 t) =>
              t.kind == SukoonTransactionKindV31.expense &&
              (t.categoryId == null || !known.contains(t.categoryId)),
        )
        .fold<SukoonMoneyV31>(
          SukoonMoneyV31.zero,
          (SukoonMoneyV31 a, SukoonTransactionV31 t) => a + t.amount,
        );
  }

  /// Budget lines with exact shares. Planned shares sum to exactly
  /// 10000 basis points (١٠٠٪) whenever anything is planned.
  List<SukoonBudgetLineV31> get budgetLines {
    final List<SukoonMoneyV31> spent = <SukoonMoneyV31>[
      for (final SukoonBudgetCategoryV31 c in categories) spentFor(c.id),
    ];
    final List<int> plannedShares = sukoonBasisPointSharesV31(<int>[
      for (final SukoonBudgetCategoryV31 c in categories) c.planned.minorUnits,
    ]);
    final List<int> spentShares = sukoonBasisPointSharesV31(<int>[
      for (final SukoonMoneyV31 s in spent) s.minorUnits,
    ]);
    return <SukoonBudgetLineV31>[
      for (int i = 0; i < categories.length; i++)
        SukoonBudgetLineV31(
          category: categories[i],
          spent: spent[i],
          plannedShareBasisPoints: plannedShares[i],
          spentShareBasisPoints: spentShares[i],
        ),
    ];
  }

  List<SukoonBudgetLineV31> get overspentLines =>
      budgetLines.where((SukoonBudgetLineV31 l) => l.isOverspent).toList();

  SukoonMoneyV31 get totalOverspend => overspentLines.fold<SukoonMoneyV31>(
    SukoonMoneyV31.zero,
    (SukoonMoneyV31 a, SukoonBudgetLineV31 l) => a + l.overspend,
  );

  /// Savings rate: this month's goal contribution is not in the
  /// ledger, so the honest figure is balance kept over income.
  int get keptPermille =>
      sukoonPermilleV31(balance.minorUnits, incomeTotal.minorUnits);

  SukoonFinanceStateV31 copyWith({
    List<SukoonBudgetCategoryV31>? categories,
    List<SukoonTransactionV31>? transactions,
    SukoonSavingsGoalV31? savingsGoal,
  }) => SukoonFinanceStateV31(
    monthLabelAr: monthLabelAr,
    categories: categories ?? this.categories,
    transactions: transactions ?? this.transactions,
    savingsGoal: savingsGoal ?? this.savingsGoal,
  );

  List<String> get copyLines => <String>[
    'المالية · $monthLabelAr',
    'الدخل ${incomeTotal.formatAr()} والمصروف ${expenseTotal.formatAr()}',
    'المتبقي ${balance.formatAr()} '
        '(${sukoonFormatPermilleArV31(keptPermille)} من الدخل)',
    'المخطط ${plannedTotal.formatAr()} وغير الموزع '
        '${unallocated.formatAr()}',
    for (final SukoonBudgetLineV31 l in budgetLines)
      '${l.category.labelAr}: صرفت ${l.spent.formatAr()} من '
          '${l.planned.formatAr()} '
          '(${sukoonFormatPermilleArV31(l.spentPermille)})'
          '${l.isOverspent ? ' — زيادة ${l.overspend.formatAr()}' : ''}',
    if (uncategorisedSpent.minorUnits > 0)
      'مصروف من غير فئة ${uncategorisedSpent.formatAr()}',
    'هدف ${savingsGoal.labelAr}: ${savingsGoal.saved.formatAr()} من '
        '${savingsGoal.target.formatAr()} '
        '(${sukoonFormatPermilleArV31(savingsGoal.progressPermille)})',
    for (final SukoonTransactionV31 t in transactions)
      '${t.labelAr} ${t.signedAmount.formatAr()} ${t.dateLabelAr}',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV31(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'monthLabelAr': monthLabelAr,
    'categories': <Map<String, Object?>>[
      for (final SukoonBudgetCategoryV31 c in categories) c.toJson(),
    ],
    'transactions': <Map<String, Object?>>[
      for (final SukoonTransactionV31 t in transactions) t.toJson(),
    ],
    'savingsGoal': savingsGoal.toJson(),
  };

  factory SukoonFinanceStateV31.fromJson(Map<String, Object?> json) =>
      SukoonFinanceStateV31(
        monthLabelAr: json['monthLabelAr']! as String,
        categories: <SukoonBudgetCategoryV31>[
          for (final Object? c in json['categories']! as List<Object?>)
            SukoonBudgetCategoryV31.fromJson(
              (c! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
        ],
        transactions: <SukoonTransactionV31>[
          for (final Object? t in json['transactions']! as List<Object?>)
            SukoonTransactionV31.fromJson(
              (t! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
        ],
        savingsGoal: SukoonSavingsGoalV31.fromJson(
          (json['savingsGoal']! as Map<Object?, Object?>)
              .cast<String, Object?>(),
        ),
      );
}

/// Deterministic sample month: دخل ٣٢٬٠٠٠ ج.م، مخطط ٢٧٬٨٠٠،
/// مصروف ٢٣٬٠٨٧ بالضبط، فئة الترفيه زايدة ٢٢٠ ج.م عن مخططها
/// (مُعلنة كزيادة)، وهدف طوارئ عند ٦٠٨‰. Sample data.
SukoonFinanceStateV31 sukoonFinanceSampleV31() => SukoonFinanceStateV31(
  monthLabelAr: 'ديسمبر ٢٠٢٦',
  categories: const <SukoonBudgetCategoryV31>[
    SukoonBudgetCategoryV31(
      id: 'housing',
      labelAr: 'السكن',
      planned: SukoonMoneyV31.egp(9000),
    ),
    SukoonBudgetCategoryV31(
      id: 'food',
      labelAr: 'الأكل والبيت',
      planned: SukoonMoneyV31.egp(7000),
    ),
    SukoonBudgetCategoryV31(
      id: 'transport',
      labelAr: 'المواصلات',
      planned: SukoonMoneyV31.egp(2500),
    ),
    SukoonBudgetCategoryV31(
      id: 'bills',
      labelAr: 'الفواتير',
      planned: SukoonMoneyV31.egp(1800),
    ),
    SukoonBudgetCategoryV31(
      id: 'leisure',
      labelAr: 'الترفيه والكتب',
      planned: SukoonMoneyV31.egp(1500),
    ),
    SukoonBudgetCategoryV31(
      id: 'savings',
      labelAr: 'الادخار',
      planned: SukoonMoneyV31.egp(6000),
    ),
  ],
  transactions: const <SukoonTransactionV31>[
    SukoonTransactionV31(
      id: 'tx-salary',
      labelAr: 'راتب ديسمبر',
      kind: SukoonTransactionKindV31.income,
      amount: SukoonMoneyV31.egp(32000),
      dateLabelAr: '١ ديسمبر',
    ),
    SukoonTransactionV31(
      id: 'tx-rent',
      labelAr: 'إيجار الشقة',
      kind: SukoonTransactionKindV31.expense,
      amount: SukoonMoneyV31.egp(9000),
      dateLabelAr: '١ ديسمبر',
      categoryId: 'housing',
    ),
    SukoonTransactionV31(
      id: 'tx-savings',
      labelAr: 'تحويل لصندوق الطوارئ',
      kind: SukoonTransactionKindV31.expense,
      amount: SukoonMoneyV31.egp(6000),
      dateLabelAr: '٢ ديسمبر',
      categoryId: 'savings',
    ),
    SukoonTransactionV31(
      id: 'tx-groceries',
      labelAr: 'طلبات البيت الأسبوعية',
      kind: SukoonTransactionKindV31.expense,
      amount: SukoonMoneyV31.egp(2350, 50),
      dateLabelAr: '٥ ديسمبر',
      categoryId: 'food',
    ),
    SukoonTransactionV31(
      id: 'tx-market',
      labelAr: 'خضار ولحوم من السوق',
      kind: SukoonTransactionKindV31.expense,
      amount: SukoonMoneyV31.egp(1180, 25),
      dateLabelAr: '١٢ ديسمبر',
      categoryId: 'food',
    ),
    SukoonTransactionV31(
      id: 'tx-fuel',
      labelAr: 'بنزين العربية',
      kind: SukoonTransactionKindV31.expense,
      amount: SukoonMoneyV31.egp(640),
      dateLabelAr: '٨ ديسمبر',
      categoryId: 'transport',
    ),
    SukoonTransactionV31(
      id: 'tx-metro',
      labelAr: 'اشتراك مترو ومواصلات',
      kind: SukoonTransactionKindV31.expense,
      amount: SukoonMoneyV31.egp(420, 50),
      dateLabelAr: '٣ ديسمبر',
      categoryId: 'transport',
    ),
    SukoonTransactionV31(
      id: 'tx-electric',
      labelAr: 'فاتورة الكهرباء',
      kind: SukoonTransactionKindV31.expense,
      amount: SukoonMoneyV31.egp(1125, 75),
      dateLabelAr: '١٥ ديسمبر',
      categoryId: 'bills',
    ),
    SukoonTransactionV31(
      id: 'tx-internet',
      labelAr: 'الإنترنت المنزلي',
      kind: SukoonTransactionKindV31.expense,
      amount: SukoonMoneyV31.egp(650),
      dateLabelAr: '١٠ ديسمبر',
      categoryId: 'bills',
    ),
    SukoonTransactionV31(
      id: 'tx-cinema',
      labelAr: 'سينما مع العيلة',
      kind: SukoonTransactionKindV31.expense,
      amount: SukoonMoneyV31.egp(780),
      dateLabelAr: '١٩ ديسمبر',
      categoryId: 'leisure',
    ),
    SukoonTransactionV31(
      id: 'tx-books',
      labelAr: 'كتب من معرض الكتاب',
      kind: SukoonTransactionKindV31.expense,
      amount: SukoonMoneyV31.egp(940),
      dateLabelAr: '٢٢ ديسمبر',
      categoryId: 'leisure',
    ),
  ],
  savingsGoal: const SukoonSavingsGoalV31(
    labelAr: 'صندوق الطوارئ',
    target: SukoonMoneyV31.egp(90000),
    saved: SukoonMoneyV31.egp(54750),
    monthlyContribution: SukoonMoneyV31.egp(6000),
  ),
);

/// Owns the finance mutations: add/remove transactions (spending
/// follows automatically), re-plan a category, contribute to or
/// withdraw from the savings goal.
class SukoonFinanceControllerV31 extends ChangeNotifier {
  SukoonFinanceControllerV31([SukoonFinanceStateV31? initial])
    : _state = initial ?? sukoonFinanceSampleV31();

  SukoonFinanceStateV31 _state;
  SukoonFinanceStateV31 get state => _state;
  int _seq = 0;

  void _replace(SukoonFinanceStateV31 next) {
    _state = next;
    notifyListeners();
  }

  /// Appends a transaction and returns it (with its generated id
  /// when the caller did not supply one).
  SukoonTransactionV31 addTransaction({
    String? id,
    required String labelAr,
    required SukoonTransactionKindV31 kind,
    required SukoonMoneyV31 amount,
    String dateLabelAr = 'النهارده',
    String? categoryId,
  }) {
    if (amount.minorUnits <= 0) {
      throw ArgumentError.value(amount, 'amount', 'must be positive');
    }
    _seq += 1;
    final SukoonTransactionV31 tx = SukoonTransactionV31(
      id: id ?? 'tx-added-$_seq',
      labelAr: labelAr,
      kind: kind,
      amount: amount,
      dateLabelAr: dateLabelAr,
      categoryId: categoryId,
    );
    _replace(
      _state.copyWith(
        transactions: <SukoonTransactionV31>[..._state.transactions, tx],
      ),
    );
    return tx;
  }

  /// Removes a transaction (a mis-entry); totals recompute.
  bool removeTransaction(String id) {
    final List<SukoonTransactionV31> next = _state.transactions
        .where((SukoonTransactionV31 t) => t.id != id)
        .toList();
    if (next.length == _state.transactions.length) return false;
    _replace(_state.copyWith(transactions: next));
    return true;
  }

  void setPlanned(String categoryId, SukoonMoneyV31 planned) {
    if (planned.isNegative) {
      throw ArgumentError.value(planned, 'planned', 'must be ≥ 0');
    }
    bool changed = false;
    final List<SukoonBudgetCategoryV31> categories = <SukoonBudgetCategoryV31>[
      for (final SukoonBudgetCategoryV31 c in _state.categories)
        if (c.id == categoryId)
          () {
            changed = true;
            return c.copyWith(planned: planned);
          }()
        else
          c,
    ];
    if (changed) _replace(_state.copyWith(categories: categories));
  }

  /// Adds to the goal's saved amount. This is the goal ledger, not
  /// a second transaction — the monthly transfer already sits in
  /// the transaction ledger under its category.
  void contributeToGoal(SukoonMoneyV31 amount) {
    if (amount.minorUnits <= 0) {
      throw ArgumentError.value(amount, 'amount', 'must be positive');
    }
    _replace(
      _state.copyWith(
        savingsGoal: _state.savingsGoal.copyWith(
          saved: _state.savingsGoal.saved + amount,
        ),
      ),
    );
  }

  /// Withdraws from the goal, never below zero; returns what was
  /// actually taken.
  SukoonMoneyV31 withdrawFromGoal(SukoonMoneyV31 amount) {
    if (amount.minorUnits <= 0) {
      throw ArgumentError.value(amount, 'amount', 'must be positive');
    }
    final SukoonMoneyV31 saved = _state.savingsGoal.saved;
    final SukoonMoneyV31 taken = amount > saved ? saved : amount;
    if (taken.minorUnits == 0) return taken;
    _replace(
      _state.copyWith(
        savingsGoal: _state.savingsGoal.copyWith(saved: saved - taken),
      ),
    );
    return taken;
  }

  void reset(SukoonFinanceStateV31 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Productivity — prioritised tasks, kanban columns, focus sessions
// ---------------------------------------------------------------------------

/// Task priority. [weight] is the exact integer weight completion
/// stats use, so finishing the urgent task counts more than
/// finishing the low one — stated, not hidden.
enum SukoonTaskPriorityV31 {
  urgent('عاجلة', 4),
  high('عالية', 3),
  normal('عادية', 2),
  low('منخفضة', 1);

  const SukoonTaskPriorityV31(this.labelAr, this.weight);
  final String labelAr;
  final int weight;
}

/// Board column. Order is the flow: لسه → شغالة → خلصت.
enum SukoonTaskColumnV31 {
  todo('لسه'),
  doing('شغالة'),
  done('خلصت');

  const SukoonTaskColumnV31(this.labelAr);
  final String labelAr;

  /// Next column in the flow, or null when already done.
  SukoonTaskColumnV31? get next => switch (this) {
    SukoonTaskColumnV31.todo => SukoonTaskColumnV31.doing,
    SukoonTaskColumnV31.doing => SukoonTaskColumnV31.done,
    SukoonTaskColumnV31.done => null,
  };
}

/// One task on the board. [dueInDays] 0 = today, negative = overdue.
@immutable
class SukoonTaskV31 {
  const SukoonTaskV31({
    required this.id,
    required this.titleAr,
    required this.noteAr,
    this.priority = SukoonTaskPriorityV31.normal,
    this.column = SukoonTaskColumnV31.todo,
    this.estimateMinutes = 30,
    this.dueInDays = 0,
  });

  final String id;
  final String titleAr;
  final String noteAr;
  final SukoonTaskPriorityV31 priority;
  final SukoonTaskColumnV31 column;
  final int estimateMinutes;
  final int dueInDays;

  bool get isDone => column == SukoonTaskColumnV31.done;
  bool get isOverdue => !isDone && dueInDays < 0;

  String get dueLabelAr {
    if (isDone) return 'خلصت';
    if (dueInDays == 0) return 'النهارده';
    if (dueInDays == 1) return 'بكره';
    if (dueInDays == -1) return 'متأخرة يوم';
    if (dueInDays < 0) {
      return 'متأخرة ${sukoonFormatIntArV31(-dueInDays)} أيام';
    }
    return 'بعد ${sukoonFormatIntArV31(dueInDays)} أيام';
  }

  SukoonTaskV31 copyWith({
    SukoonTaskPriorityV31? priority,
    SukoonTaskColumnV31? column,
  }) => SukoonTaskV31(
    id: id,
    titleAr: titleAr,
    noteAr: noteAr,
    priority: priority ?? this.priority,
    column: column ?? this.column,
    estimateMinutes: estimateMinutes,
    dueInDays: dueInDays,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'titleAr': titleAr,
    'noteAr': noteAr,
    'priority': priority.name,
    'column': column.name,
    'estimateMinutes': estimateMinutes,
    'dueInDays': dueInDays,
  };

  factory SukoonTaskV31.fromJson(Map<String, Object?> json) => SukoonTaskV31(
    id: json['id']! as String,
    titleAr: json['titleAr']! as String,
    noteAr: json['noteAr']! as String,
    priority: SukoonTaskPriorityV31.values.byName(
      (json['priority'] as String?) ?? 'normal',
    ),
    column: SukoonTaskColumnV31.values.byName(
      (json['column'] as String?) ?? 'todo',
    ),
    estimateMinutes: (json['estimateMinutes'] as num?)?.toInt() ?? 30,
    dueInDays: (json['dueInDays'] as num?)?.toInt() ?? 0,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonTaskV31 &&
      other.id == id &&
      other.titleAr == titleAr &&
      other.noteAr == noteAr &&
      other.priority == priority &&
      other.column == column &&
      other.estimateMinutes == estimateMinutes &&
      other.dueInDays == dueInDays;

  @override
  int get hashCode => Object.hash(
    id,
    titleAr,
    noteAr,
    priority,
    column,
    estimateMinutes,
    dueInDays,
  );
}

/// One focus session: planned minutes, minutes actually logged,
/// and whether it was completed. Logged minutes are what count
/// toward the day; a planned-but-unlogged session adds nothing.
@immutable
class SukoonFocusSessionV31 {
  const SukoonFocusSessionV31({
    required this.id,
    required this.labelAr,
    required this.plannedMinutes,
    this.loggedMinutes = 0,
    this.completed = false,
  });

  final String id;
  final String labelAr;
  final int plannedMinutes;
  final int loggedMinutes;
  final bool completed;

  int get remainingMinutes => math.max(0, plannedMinutes - loggedMinutes);

  SukoonFocusSessionV31 copyWith({int? loggedMinutes, bool? completed}) =>
      SukoonFocusSessionV31(
        id: id,
        labelAr: labelAr,
        plannedMinutes: plannedMinutes,
        loggedMinutes: loggedMinutes ?? this.loggedMinutes,
        completed: completed ?? this.completed,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'plannedMinutes': plannedMinutes,
    'loggedMinutes': loggedMinutes,
    'completed': completed,
  };

  factory SukoonFocusSessionV31.fromJson(Map<String, Object?> json) =>
      SukoonFocusSessionV31(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        plannedMinutes: (json['plannedMinutes']! as num).toInt(),
        loggedMinutes: (json['loggedMinutes'] as num?)?.toInt() ?? 0,
        completed: (json['completed'] as bool?) ?? false,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonFocusSessionV31 &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.plannedMinutes == plannedMinutes &&
      other.loggedMinutes == loggedMinutes &&
      other.completed == completed;

  @override
  int get hashCode =>
      Object.hash(id, labelAr, plannedMinutes, loggedMinutes, completed);
}

/// Immutable productivity state: the task board, today's focus
/// sessions and goal. Completion is exact permille two ways — by
/// task count and by priority weight — and both are shown, because
/// they answer different questions.
@immutable
class SukoonProductivityStateV31 {
  SukoonProductivityStateV31({
    required List<SukoonTaskV31> tasks,
    required List<SukoonFocusSessionV31> focusSessions,
    this.focusGoalMinutes = 150,
    this.dayLabelAr = 'النهارده',
  }) : tasks = List<SukoonTaskV31>.unmodifiable(tasks),
       focusSessions = List<SukoonFocusSessionV31>.unmodifiable(focusSessions) {
    if (focusGoalMinutes <= 0) {
      throw ArgumentError.value(
        focusGoalMinutes,
        'focusGoalMinutes',
        'must be positive',
      );
    }
    final Set<String> ids = <String>{};
    for (final SukoonTaskV31 t in tasks) {
      if (!ids.add(t.id)) throw ArgumentError('duplicate task id: ${t.id}');
    }
  }

  final List<SukoonTaskV31> tasks;
  final List<SukoonFocusSessionV31> focusSessions;
  final int focusGoalMinutes;
  final String dayLabelAr;

  /// Tasks in one column, board order: priority weight descending,
  /// then earliest due, then ledger order.
  List<SukoonTaskV31> tasksIn(SukoonTaskColumnV31 column) {
    final List<(int, SukoonTaskV31)> indexed =
        <(int, SukoonTaskV31)>[
          for (int i = 0; i < tasks.length; i++)
            if (tasks[i].column == column) (i, tasks[i]),
        ]..sort(((int, SukoonTaskV31) a, (int, SukoonTaskV31) b) {
          final int byWeight = b.$2.priority.weight.compareTo(
            a.$2.priority.weight,
          );
          if (byWeight != 0) return byWeight;
          final int byDue = a.$2.dueInDays.compareTo(b.$2.dueInDays);
          if (byDue != 0) return byDue;
          return a.$1.compareTo(b.$1);
        });
    return <SukoonTaskV31>[for (final (int, SukoonTaskV31) e in indexed) e.$2];
  }

  int countIn(SukoonTaskColumnV31 column) =>
      tasks.where((SukoonTaskV31 t) => t.column == column).length;

  int get totalTasks => tasks.length;
  int get doneTasks => countIn(SukoonTaskColumnV31.done);
  int get openTasks => totalTasks - doneTasks;
  int get overdueTasks => tasks.where((SukoonTaskV31 t) => t.isOverdue).length;

  /// Completion by count: done×1000÷total, exact permille.
  int get completionPermille => sukoonPermilleV31(doneTasks, totalTasks);

  int get totalWeight =>
      tasks.fold<int>(0, (int a, SukoonTaskV31 t) => a + t.priority.weight);
  int get doneWeight => tasks
      .where((SukoonTaskV31 t) => t.isDone)
      .fold<int>(0, (int a, SukoonTaskV31 t) => a + t.priority.weight);

  /// Completion by priority weight: done weight×1000÷total weight.
  int get weightedCompletionPermille =>
      sukoonPermilleV31(doneWeight, totalWeight);

  /// Estimated minutes still open (todo + doing).
  int get openEstimateMinutes => tasks
      .where((SukoonTaskV31 t) => !t.isDone)
      .fold<int>(0, (int a, SukoonTaskV31 t) => a + t.estimateMinutes);

  /// The next task to touch: highest priority open task, earliest
  /// due first; doing before todo at equal priority/due.
  SukoonTaskV31? get nextTask {
    final List<SukoonTaskV31> open = <SukoonTaskV31>[
      ...tasksIn(SukoonTaskColumnV31.doing),
      ...tasksIn(SukoonTaskColumnV31.todo),
    ];
    if (open.isEmpty) return null;
    open.sort((SukoonTaskV31 a, SukoonTaskV31 b) {
      final int byWeight = b.priority.weight.compareTo(a.priority.weight);
      if (byWeight != 0) return byWeight;
      final int byDue = a.dueInDays.compareTo(b.dueInDays);
      if (byDue != 0) return byDue;
      return a.column.index.compareTo(b.column.index);
    });
    return open.first;
  }

  SukoonTaskV31? taskById(String id) {
    for (final SukoonTaskV31 t in tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  // Focus -----------------------------------------------------------------
  int get focusLoggedMinutes => focusSessions.fold<int>(
    0,
    (int a, SukoonFocusSessionV31 s) => a + s.loggedMinutes,
  );
  int get focusPlannedMinutes => focusSessions.fold<int>(
    0,
    (int a, SukoonFocusSessionV31 s) => a + s.plannedMinutes,
  );
  int get completedSessions =>
      focusSessions.where((SukoonFocusSessionV31 s) => s.completed).length;
  int get focusPermille =>
      sukoonPermilleV31(focusLoggedMinutes, focusGoalMinutes);
  int get focusRemainingMinutes =>
      math.max(0, focusGoalMinutes - focusLoggedMinutes);

  /// First uncompleted session, or null.
  SukoonFocusSessionV31? get nextSession {
    for (final SukoonFocusSessionV31 s in focusSessions) {
      if (!s.completed) return s;
    }
    return null;
  }

  SukoonProductivityStateV31 copyWith({
    List<SukoonTaskV31>? tasks,
    List<SukoonFocusSessionV31>? focusSessions,
  }) => SukoonProductivityStateV31(
    tasks: tasks ?? this.tasks,
    focusSessions: focusSessions ?? this.focusSessions,
    focusGoalMinutes: focusGoalMinutes,
    dayLabelAr: dayLabelAr,
  );

  List<String> get copyLines => <String>[
    'الإنتاجية · $dayLabelAr',
    'خلصت ${sukoonFormatIntArV31(doneTasks)} من '
        '${sukoonFormatIntArV31(totalTasks)} مهام '
        '(${sukoonFormatPermilleArV31(completionPermille)})',
    'بالأولوية: ${sukoonFormatPermilleArV31(weightedCompletionPermille)} '
        '(${sukoonFormatIntArV31(doneWeight)} من '
        '${sukoonFormatIntArV31(totalWeight)} نقطة)',
    'لسه ${sukoonFormatIntArV31(countIn(SukoonTaskColumnV31.todo))}، '
        'شغالة ${sukoonFormatIntArV31(countIn(SukoonTaskColumnV31.doing))}، '
        'متأخرة ${sukoonFormatIntArV31(overdueTasks)}',
    'المتبقي تقديريًا ${sukoonFormatMinutesArV31(openEstimateMinutes)}',
    'تركيز ${sukoonFormatMinutesArV31(focusLoggedMinutes)} من هدف '
        '${sukoonFormatMinutesArV31(focusGoalMinutes)} '
        '(${sukoonFormatPermilleArV31(focusPermille)})',
    for (final SukoonTaskV31 t in tasks)
      '${t.titleAr} — ${t.priority.labelAr} · ${t.column.labelAr} · '
          '${t.dueLabelAr}',
    for (final SukoonFocusSessionV31 s in focusSessions)
      '${s.labelAr}: ${sukoonFormatMinutesArV31(s.loggedMinutes)} من '
          '${sukoonFormatMinutesArV31(s.plannedMinutes)}',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV31(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'tasks': <Map<String, Object?>>[
      for (final SukoonTaskV31 t in tasks) t.toJson(),
    ],
    'focusSessions': <Map<String, Object?>>[
      for (final SukoonFocusSessionV31 s in focusSessions) s.toJson(),
    ],
    'focusGoalMinutes': focusGoalMinutes,
    'dayLabelAr': dayLabelAr,
  };

  factory SukoonProductivityStateV31.fromJson(Map<String, Object?> json) =>
      SukoonProductivityStateV31(
        tasks: <SukoonTaskV31>[
          for (final Object? t in json['tasks']! as List<Object?>)
            SukoonTaskV31.fromJson(
              (t! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
        ],
        focusSessions: <SukoonFocusSessionV31>[
          for (final Object? s in json['focusSessions']! as List<Object?>)
            SukoonFocusSessionV31.fromJson(
              (s! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
        ],
        focusGoalMinutes: (json['focusGoalMinutes'] as num?)?.toInt() ?? 150,
        dayLabelAr: (json['dayLabelAr'] as String?) ?? 'النهارده',
      );
}

/// Deterministic sample board: ٨ مهام خلصت ٣ (٣٧٥‰ بالعدد،
/// ٣٣٣‰ بوزن الأولوية)، مهمة متأخرة، وتركيز ٩٥ من ١٥٠ دقيقة
/// (٦٣٣‰). Sample data, labelled as such in the demo.
SukoonProductivityStateV31 sukoonProductivitySampleV31() =>
    SukoonProductivityStateV31(
      dayLabelAr: 'السبت ٢٦ ديسمبر',
      tasks: const <SukoonTaskV31>[
        SukoonTaskV31(
          id: 'task-review',
          titleAr: 'مراجعة عرض العميل',
          noteAr: 'النسخة الأخيرة قبل اجتماع بكره',
          priority: SukoonTaskPriorityV31.urgent,
          estimateMinutes: 45,
          dueInDays: 0,
        ),
        SukoonTaskV31(
          id: 'task-invoice',
          titleAr: 'إصدار فاتورة ديسمبر',
          noteAr: 'بالبنود المتفق عليها في العقد',
          priority: SukoonTaskPriorityV31.high,
          estimateMinutes: 30,
          dueInDays: 1,
        ),
        SukoonTaskV31(
          id: 'task-files',
          titleAr: 'ترتيب ملفات المشروع',
          noteAr: 'أرشفة النسخ القديمة من مجلد التسليم',
          priority: SukoonTaskPriorityV31.normal,
          estimateMinutes: 20,
          dueInDays: 3,
        ),
        SukoonTaskV31(
          id: 'task-report',
          titleAr: 'تقرير الأسبوع للفريق',
          noteAr: 'أرقام المبيعات وملاحظات العملاء',
          priority: SukoonTaskPriorityV31.high,
          column: SukoonTaskColumnV31.doing,
          estimateMinutes: 60,
          dueInDays: 0,
        ),
        SukoonTaskV31(
          id: 'task-reply',
          titleAr: 'الرد على بريد المورّد',
          noteAr: 'تأكيد موعد التسليم وسعر الشحن',
          priority: SukoonTaskPriorityV31.normal,
          column: SukoonTaskColumnV31.doing,
          estimateMinutes: 25,
          dueInDays: -1,
        ),
        SukoonTaskV31(
          id: 'task-backup',
          titleAr: 'نسخة احتياطية لقاعدة البيانات',
          noteAr: 'اتعملت واتحقق من استعادتها',
          priority: SukoonTaskPriorityV31.urgent,
          column: SukoonTaskColumnV31.done,
          estimateMinutes: 15,
          dueInDays: 0,
        ),
        SukoonTaskV31(
          id: 'task-meeting',
          titleAr: 'اجتماع متابعة الصباح',
          noteAr: 'نقاطه مكتوبة في دفتر الفريق',
          priority: SukoonTaskPriorityV31.normal,
          column: SukoonTaskColumnV31.done,
          estimateMinutes: 30,
          dueInDays: 0,
        ),
        SukoonTaskV31(
          id: 'task-desk',
          titleAr: 'تنظيف المكتب والأدراج',
          noteAr: 'ربع ساعة آخر اليوم',
          priority: SukoonTaskPriorityV31.low,
          column: SukoonTaskColumnV31.done,
          estimateMinutes: 15,
          dueInDays: 0,
        ),
      ],
      focusSessions: const <SukoonFocusSessionV31>[
        SukoonFocusSessionV31(
          id: 'focus-morning',
          labelAr: 'تركيز الصباح: التقرير',
          plannedMinutes: 50,
          loggedMinutes: 50,
          completed: true,
        ),
        SukoonFocusSessionV31(
          id: 'focus-midday',
          labelAr: 'تركيز الظهر: مراجعة العرض',
          plannedMinutes: 45,
          loggedMinutes: 45,
          completed: true,
        ),
        SukoonFocusSessionV31(
          id: 'focus-evening',
          labelAr: 'تركيز المساء: الفاتورة',
          plannedMinutes: 25,
        ),
      ],
    );

/// Owns the productivity mutations: move/advance tasks on the
/// board, reprioritise, add tasks, log focus minutes.
class SukoonProductivityControllerV31 extends ChangeNotifier {
  SukoonProductivityControllerV31([SukoonProductivityStateV31? initial])
    : _state = initial ?? sukoonProductivitySampleV31();

  SukoonProductivityStateV31 _state;
  SukoonProductivityStateV31 get state => _state;
  int _seq = 0;

  void _replace(SukoonProductivityStateV31 next) {
    _state = next;
    notifyListeners();
  }

  void _updateTask(String id, SukoonTaskV31 Function(SukoonTaskV31) update) {
    bool changed = false;
    final List<SukoonTaskV31> tasks = <SukoonTaskV31>[
      for (final SukoonTaskV31 t in _state.tasks)
        if (t.id == id)
          () {
            changed = true;
            return update(t);
          }()
        else
          t,
    ];
    if (changed) _replace(_state.copyWith(tasks: tasks));
  }

  /// Moves a task to [column] (kanban drag, or a menu choice).
  void moveTask(String id, SukoonTaskColumnV31 column) =>
      _updateTask(id, (SukoonTaskV31 t) => t.copyWith(column: column));

  /// Advances one step: لسه → شغالة → خلصت. Done stays done.
  /// Returns the new column, or null for an unknown id.
  SukoonTaskColumnV31? advanceTask(String id) {
    final SukoonTaskV31? task = _state.taskById(id);
    if (task == null) return null;
    final SukoonTaskColumnV31? next = task.column.next;
    if (next == null) return task.column;
    moveTask(id, next);
    return next;
  }

  /// Toggles done ↔ todo (the tick-row tap).
  void toggleDone(String id) {
    final SukoonTaskV31? task = _state.taskById(id);
    if (task == null) return;
    moveTask(
      id,
      task.isDone ? SukoonTaskColumnV31.todo : SukoonTaskColumnV31.done,
    );
  }

  void setPriority(String id, SukoonTaskPriorityV31 priority) =>
      _updateTask(id, (SukoonTaskV31 t) => t.copyWith(priority: priority));

  SukoonTaskV31 addTask({
    String? id,
    required String titleAr,
    String noteAr = '',
    SukoonTaskPriorityV31 priority = SukoonTaskPriorityV31.normal,
    int estimateMinutes = 30,
    int dueInDays = 0,
  }) {
    _seq += 1;
    final SukoonTaskV31 task = SukoonTaskV31(
      id: id ?? 'task-added-$_seq',
      titleAr: titleAr,
      noteAr: noteAr,
      priority: priority,
      estimateMinutes: estimateMinutes,
      dueInDays: dueInDays,
    );
    _replace(_state.copyWith(tasks: <SukoonTaskV31>[..._state.tasks, task]));
    return task;
  }

  /// Logs [minutes] into the next uncompleted session, completing
  /// it when its plan is reached; overflow starts a fresh ad-hoc
  /// session so no logged minute is ever dropped. Returns the
  /// session that received the minutes.
  SukoonFocusSessionV31 logFocusMinutes(int minutes) {
    if (minutes <= 0) {
      throw ArgumentError.value(minutes, 'minutes', 'must be positive');
    }
    final SukoonFocusSessionV31? next = _state.nextSession;
    if (next == null) {
      _seq += 1;
      final SukoonFocusSessionV31 session = SukoonFocusSessionV31(
        id: 'focus-added-$_seq',
        labelAr: 'جلسة تركيز إضافية',
        plannedMinutes: minutes,
        loggedMinutes: minutes,
        completed: true,
      );
      _replace(
        _state.copyWith(
          focusSessions: <SukoonFocusSessionV31>[
            ..._state.focusSessions,
            session,
          ],
        ),
      );
      return session;
    }
    final int logged = next.loggedMinutes + minutes;
    final SukoonFocusSessionV31 updated = next.copyWith(
      loggedMinutes: logged,
      completed: logged >= next.plannedMinutes,
    );
    _replace(
      _state.copyWith(
        focusSessions: <SukoonFocusSessionV31>[
          for (final SukoonFocusSessionV31 s in _state.focusSessions)
            if (s.id == next.id) updated else s,
        ],
      ),
    );
    return updated;
  }

  void reset(SukoonProductivityStateV31 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Widgets — three interactive ledgers on the v28 palette and parts.
// Solid surfaces; the island pill is the only functional-glass element.
// ---------------------------------------------------------------------------

/// Petal corner (v26/v28 mark): three generous corners, one tight
/// bottom-end corner trailing the reading direction.
BorderRadiusDirectional _petalV31(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

class _SectionRuleV31 extends StatelessWidget {
  const _SectionRuleV31({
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
/// 86% measure for the ledger asymmetry. [fraction] is capped for
/// drawing only; labels keep the honest uncapped figure.
class _ProgressBarV31 extends StatelessWidget {
  const _ProgressBarV31({required this.fraction, required this.palette});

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
          borderRadius: _petalV31(8),
          border: Border.all(color: palette.hairline),
        ),
        child: FractionallySizedBox(
          widthFactor: fraction.clamp(0.0, 1.0),
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: _petalV31(8),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressRowV31 extends StatelessWidget {
  const _ProgressRowV31({
    super.key,
    required this.labelAr,
    required this.valueAr,
    required this.noteAr,
    required this.fraction,
    required this.palette,
    this.onTap,
  });

  final String labelAr;
  final String valueAr;
  final String noteAr;
  final double fraction;
  final SukoonV28Palette palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget row = Padding(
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
          _ProgressBarV31(fraction: fraction, palette: palette),
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      label: '$labelAr $valueAr',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: row,
      ),
    );
  }
}

/// A 48px tap chip with a written label. Text, not icons.
class _TapChipV31 extends StatelessWidget {
  const _TapChipV31({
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
            borderRadius: _petalV31(20),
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

/// A tickable ledger row: seed mark in a petal box when done.
class _TickRowV31 extends StatelessWidget {
  const _TickRowV31({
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
                  borderRadius: _petalV31(10),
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
class _KitScaffoldV31 extends StatelessWidget {
  const _KitScaffoldV31({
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

/// The education kit as an interactive ledger: overall permille
/// hero, course progress rows (tap completes that course's next
/// lesson), the current course's lesson tick rows, the quiz with
/// tappable choices and scored feedback, study-week bars with the
/// streak, and the review queue with recalled/forgotten grading.
///
/// Pass [controller] to own the state; omit it and the kit runs on
/// the sample internally. [onEventAr] receives one Arabic line per
/// meaningful action.
class SukoonEducationKitV31 extends StatefulWidget {
  const SukoonEducationKitV31({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonEducationControllerV31? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonEducationKitV31> createState() => _SukoonEducationKitV31State();
}

class _SukoonEducationKitV31State extends State<SukoonEducationKitV31> {
  late final SukoonEducationControllerV31 _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SukoonEducationControllerV31();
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
    final SukoonEducationStateV31 s = _controller.state;
    final SukoonCourseV31? nextCourse = s.nextCourse;
    final SukoonQuizQuestionV31? question = s.nextQuestion;
    final SukoonQuizQuestionV31? lastAnswered = s.lastAnsweredQuestion;
    final List<double> bars = s.weeklyBarFractions();
    return _KitScaffoldV31(
      palette: palette,
      islandAr: s.reviewDueCount > 0
          ? 'مراجعة مستحقة: ${sukoonFormatIntArV31(s.reviewDueCount)} '
                '— أولها ${s.dueReviewItems.first.titleAr}'
          : 'مفيش مراجعة مستحقة — الدرس الجاي '
                '${nextCourse?.nextLesson?.titleAr ?? 'خلصت الكورسات'}',
      eyebrowAr: 'سكون · الإصدار ٣١ · التعليم',
      titleAr:
          '${sukoonFormatIntArV31(s.completedLessons)} من '
          '${sukoonFormatIntArV31(s.totalLessons)} درسًا خلصوا',
      ledeAr:
          'التقدم ${sukoonFormatPermilleArV31(s.overallPermille)} '
          'بالألف المضبوط، وباقي '
          '${sukoonFormatMinutesArV31(s.remainingMinutes)} دروس. '
          'اضغط كورس تخلّص درسه الجاي، والأرقام من السجل.',
      numeral: '31',
      children: <Widget>[
        SukoonHeroTileV28(
          label:
              'تقدم الدروس — باقي '
              '${sukoonFormatIntArV31(s.remainingLessons)} درسًا',
          value: sukoonFormatPermilleArV31(s.overallPermille),
          caption:
              'مذاكرة النهارده ${sukoonFormatMinutesArV31(s.today.minutes)} '
              'من هدف ${sukoonFormatMinutesArV31(s.dailyGoalMinutes)}، '
              'والسلسلة ${sukoonFormatIntArV31(s.studyStreak)} أيام',
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV31(
          titleAr: 'الكورسات',
          trailingAr: 'اضغط كورس لإنهاء درسه الجاي',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (final SukoonCourseV31 c in s.courses)
          _ProgressRowV31(
            key: ValueKey<String>('v31-course-${c.id}'),
            labelAr: c.titleAr,
            valueAr: sukoonFormatPermilleArV31(c.progressPermille),
            noteAr: c.finished
                ? 'خلص — ${sukoonFormatIntArV31(c.totalLessons)} درسًا في '
                      '${sukoonFormatMinutesArV31(c.completedMinutes)}'
                : '${sukoonFormatIntArV31(c.completedLessons)} من '
                      '${sukoonFormatIntArV31(c.totalLessons)} — الجاي: '
                      '${c.nextLesson!.titleAr} '
                      '(${sukoonFormatMinutesArV31(c.nextLesson!.minutes)})',
            fraction: c.progressPermille / 1000,
            palette: palette,
            onTap: c.finished
                ? null
                : () {
                    final String? done = _controller.completeNextLesson(c.id);
                    if (done != null) {
                      widget.onEventAr?.call(
                        'خلص درس «$done» — تقدم ${c.titleAr} بقى '
                        '${sukoonFormatPermilleArV31(_controller.state.courseById(c.id)!.progressPermille)}',
                      );
                    }
                  },
          ),
        if (nextCourse != null) ...<Widget>[
          const SizedBox(height: 28),
          _SectionRuleV31(
            titleAr: 'دروس ${nextCourse.titleAr}',
            trailingAr:
                'خلص ${sukoonFormatIntArV31(nextCourse.completedLessons)} '
                'من ${sukoonFormatIntArV31(nextCourse.totalLessons)}',
            palette: palette,
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < nextCourse.lessons.length; i++)
            _TickRowV31(
              key: ValueKey<String>('v31-lesson-${nextCourse.lessons[i].id}'),
              labelAr: nextCourse.lessons[i].titleAr,
              noteAr:
                  'الدرس ${sukoonFormatIntArV31(i + 1)} · '
                  '${sukoonFormatMinutesArV31(nextCourse.lessons[i].minutes)}',
              valueAr: nextCourse.lessons[i].done ? 'خلص' : 'لسه',
              done: nextCourse.lessons[i].done,
              palette: palette,
              showHairline: i < nextCourse.lessons.length - 1,
              onTap: () {
                _controller.toggleLesson(
                  nextCourse.id,
                  nextCourse.lessons[i].id,
                );
                widget.onEventAr?.call(
                  _controller.state.courseById(nextCourse.id)!.lessons[i].done
                      ? 'خلص درس «${nextCourse.lessons[i].titleAr}»'
                      : 'رجع درس «${nextCourse.lessons[i].titleAr}» لسه',
                );
              },
            ),
        ],
        const SizedBox(height: 28),
        _SectionRuleV31(
          titleAr: s.quizTitleAr,
          trailingAr:
              'نقاطك ${sukoonFormatIntArV31(s.quizEarnedPoints)} من '
              '${sukoonFormatIntArV31(s.quizTotalPoints)} '
              '(${sukoonFormatPermilleArV31(s.quizScorePermille)})',
          palette: palette,
        ),
        const SizedBox(height: 12),
        if (question != null) ...<Widget>[
          Text(
            question.promptAr,
            style: SukoonTypeScaleV26.title(palette.ink)
                .copyWith(fontSize: 16, height: 1.8),
          ),
          Text(
            'السؤال ${sukoonFormatIntArV31(s.quizAnsweredCount + 1)} من '
            '${sukoonFormatIntArV31(s.quiz.length)} · '
            '${sukoonFormatIntArV31(question.points)} نقطة · '
            'أول إجابة هي المحسوبة',
            style: SukoonTypeScaleV26.caption(palette.muted)
                .copyWith(height: 1.8),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (int i = 0; i < question.choicesAr.length; i++)
                _TapChipV31(
                  key: ValueKey<String>('v31-quiz-${question.id}-$i'),
                  labelAr: question.choicesAr[i],
                  palette: palette,
                  onTap: () {
                    final bool correct = question.isCorrect(i);
                    _controller.answerQuiz(question.id, i);
                    widget.onEventAr?.call(
                      correct
                          ? 'إجابة صح — ${question.explanationAr}'
                          : 'إجابة غلط — ${question.explanationAr}',
                    );
                  },
                ),
            ],
          ),
        ] else
          Text(
            s.quizPassed
                ? 'خلص الاختبار: ${sukoonFormatPermilleArV31(s.quizScorePermille)} '
                      '— فوق حد النجاح '
                      '${sukoonFormatPermilleArV31(s.passPermille)}'
                : 'خلص الاختبار: ${sukoonFormatPermilleArV31(s.quizScorePermille)} '
                      '— تحت حد النجاح '
                      '${sukoonFormatPermilleArV31(s.passPermille)}، '
                      'راجع الشرح وحاول تاني',
            style: SukoonTypeScaleV26.body(palette.ink),
          ),
        if (lastAnswered != null) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            '${lastAnswered.isCorrect(s.quizAnswers[lastAnswered.id]!) ? 'آخر إجابة صح' : 'آخر إجابة غلط'}'
            ' — ${lastAnswered.explanationAr}',
            style: SukoonTypeScaleV26.caption(palette.muted)
                .copyWith(height: 1.8),
          ),
        ],
        if (s.quizAnsweredCount > 0) ...<Widget>[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _TapChipV31(
                key: const ValueKey<String>('v31-quiz-reset'),
                labelAr: 'إعادة الاختبار من الأول',
                palette: palette,
                onTap: () => _controller.resetQuiz(),
              ),
            ],
          ),
        ],
        const SizedBox(height: 28),
        _SectionRuleV31(
          titleAr: 'مذاكرة آخر ٧ أيام',
          trailingAr:
              'المجموع ${sukoonFormatMinutesArV31(s.weeklyStudyMinutes)} · '
              'السلسلة ${sukoonFormatIntArV31(s.studyStreak)} أيام',
          palette: palette,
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
                        sukoonFormatIntArV31(s.week[i].minutes),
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
                          borderRadius: _petalV31(10),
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
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _TapChipV31(
              key: const ValueKey<String>('v31-edu-study-15'),
              labelAr: 'سجل ١٥ دقيقة مذاكرة',
              palette: palette,
              filled: true,
              onTap: () {
                _controller.logStudyMinutes(15);
                widget.onEventAr?.call(
                  'مذاكرة النهارده بقت '
                  '${sukoonFormatMinutesArV31(_controller.state.today.minutes)}',
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 28),
        _SectionRuleV31(
          titleAr: 'قائمة المراجعة',
          trailingAr:
              'مستحقة ${sukoonFormatIntArV31(s.reviewDueCount)} من '
              '${sukoonFormatIntArV31(s.reviewItems.length)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (final SukoonReviewItemV31 r in s.reviewQueue)
          Padding(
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
                            r.titleAr,
                            style: SukoonTypeScaleV26.title(palette.ink)
                                .copyWith(fontSize: 16),
                          ),
                          Text(
                            '${r.courseAr} · فاصل '
                            '${sukoonFormatIntArV31(r.intervalDays)} يوم · '
                            'تكرار ${sukoonFormatIntArV31(r.repetitions)}'
                            '${r.lapses > 0 ? ' · نسيان ${sukoonFormatIntArV31(r.lapses)}' : ''}',
                            style: SukoonTypeScaleV26.caption(palette.muted)
                                .copyWith(height: 1.8),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      r.dueLabelAr,
                      textAlign: TextAlign.end,
                      style: SukoonTypeScaleV26.ledgerValue(
                        r.isDue ? palette.accent : palette.ink,
                      ).copyWith(fontSize: 15),
                    ),
                  ],
                ),
                if (r.isDue) ...<Widget>[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      _TapChipV31(
                        key: ValueKey<String>('v31-review-ok-${r.id}'),
                        labelAr: 'فاكرها',
                        palette: palette,
                        filled: true,
                        onTap: () {
                          _controller.gradeReview(r.id, recalled: true);
                          final SukoonReviewItemV31 next = _controller
                              .state
                              .reviewItems
                              .firstWhere(
                                (SukoonReviewItemV31 x) => x.id == r.id,
                              );
                          widget.onEventAr?.call(
                            '«${r.titleAr}» اتجدولت ${next.dueLabelAr}',
                          );
                        },
                      ),
                      _TapChipV31(
                        key: ValueKey<String>('v31-review-no-${r.id}'),
                        labelAr: 'نسيتها',
                        palette: palette,
                        onTap: () {
                          _controller.gradeReview(r.id, recalled: false);
                          widget.onEventAr?.call(
                            '«${r.titleAr}» راجعة بكره للمراجعة',
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: nextCourse == null
              ? 'الكورسات خلصت — سجل ١٥ دقيقة مراجعة'
              : 'إنهاء درس «${nextCourse.nextLesson!.titleAr}»',
          palette: palette,
          onTap: () {
            if (nextCourse == null) {
              _controller.logStudyMinutes(15);
            } else {
              final String? done = _controller.completeNextLesson();
              if (done != null) {
                widget.onEventAr?.call('خلص درس «$done»');
              }
            }
          },
        ),
      ],
    );
  }
}

/// The finance kit as an interactive ledger: balance hero, budget
/// lines with exact shares and honest overspend, the transaction
/// ledger (tap a line to remove a mis-entry), quick-add chips, and
/// the savings goal with its months-to-goal figure.
class SukoonFinanceKitV31 extends StatefulWidget {
  const SukoonFinanceKitV31({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonFinanceControllerV31? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonFinanceKitV31> createState() => _SukoonFinanceKitV31State();
}

class _SukoonFinanceKitV31State extends State<SukoonFinanceKitV31> {
  late final SukoonFinanceControllerV31 _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SukoonFinanceControllerV31();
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
    final SukoonFinanceStateV31 s = _controller.state;
    final List<SukoonBudgetLineV31> lines = s.budgetLines;
    final SukoonSavingsGoalV31 goal = s.savingsGoal;
    final int? months = goal.monthsToGoal;
    final List<SukoonTransactionV31> recent = s.transactions.reversed.toList();
    return _KitScaffoldV31(
      palette: palette,
      islandAr: s.overspentLines.isEmpty
          ? 'مفيش فئة عدّت مخططها — المتبقي ${s.balance.formatAr()}'
          : '${s.overspentLines.first.category.labelAr} زايدة '
                '${s.overspentLines.first.overspend.formatAr()} عن مخططها',
      eyebrowAr: 'سكون · الإصدار ٣١ · المالية',
      titleAr: 'المتبقي ${s.balance.formatAr()} في ${s.monthLabelAr}',
      ledeAr:
          'دخل ${s.incomeTotal.formatAr()} ومصروف '
          '${s.expenseTotal.formatAr()} من '
          '${sukoonFormatIntArV31(s.transactions.length)} معاملة. '
          'كل رقم بالقرش ومتحسب من دفتر المعاملات.',
      numeral: '31',
      children: <Widget>[
        SukoonHeroTileV28(
          label: 'المتبقي من دخل ${s.monthLabelAr}',
          value: s.balance.formatAr(),
          caption:
              '${sukoonFormatPermilleArV31(s.keptPermille)} من الدخل لسه '
              'موجود، والمخطط ${s.plannedTotal.formatAr()} '
              'وغير الموزع ${s.unallocated.formatAr()}',
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV31(
          titleAr: 'فئات الميزانية',
          trailingAr:
              'المخطط ${s.plannedTotal.formatAr()} · الحصص مجموعها ١٠٠٪',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (final SukoonBudgetLineV31 l in lines)
          _ProgressRowV31(
            key: ValueKey<String>('v31-budget-${l.category.id}'),
            labelAr: l.category.labelAr,
            valueAr: l.spent.formatAr(),
            noteAr: l.isOverspent
                ? 'من مخطط ${l.planned.formatAr()} '
                      '(${sukoonFormatPermilleArV31(l.spentPermille)}) — '
                      'زيادة ${l.overspend.formatAr()}، '
                      'حصتها من المخطط '
                      '${sukoonFormatBasisPointsArV31(l.plannedShareBasisPoints)}'
                : 'من مخطط ${l.planned.formatAr()} '
                      '(${sukoonFormatPermilleArV31(l.spentPermille)}) — '
                      'باقي ${l.remaining.formatAr()}، '
                      'حصتها من المخطط '
                      '${sukoonFormatBasisPointsArV31(l.plannedShareBasisPoints)}',
            fraction: l.spentFraction,
            palette: palette,
          ),
        if (s.uncategorisedSpent.minorUnits > 0)
          _ProgressRowV31(
            labelAr: 'من غير فئة',
            valueAr: s.uncategorisedSpent.formatAr(),
            noteAr: 'مصروف مش مربوط بفئة — ظاهر هنا مش مخفي من الإجمالي',
            fraction: 0,
            palette: palette,
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _TapChipV31(
              key: const ValueKey<String>('v31-fin-add-transport-50'),
              labelAr: 'سجل مواصلات ٥٠ ج.م',
              palette: palette,
              filled: true,
              onTap: () {
                _controller.addTransaction(
                  labelAr: 'مواصلات النهارده',
                  kind: SukoonTransactionKindV31.expense,
                  amount: const SukoonMoneyV31.egp(50),
                  categoryId: 'transport',
                );
                widget.onEventAr?.call(
                  'اتسجلت مواصلات ٥٠ ج.م — المتبقي '
                  '${_controller.state.balance.formatAr()}',
                );
              },
            ),
            _TapChipV31(
              key: const ValueKey<String>('v31-fin-add-food-200'),
              labelAr: 'سجل أكل ٢٠٠ ج.م',
              palette: palette,
              onTap: () {
                _controller.addTransaction(
                  labelAr: 'طلبات أكل النهارده',
                  kind: SukoonTransactionKindV31.expense,
                  amount: const SukoonMoneyV31.egp(200),
                  categoryId: 'food',
                );
                widget.onEventAr?.call(
                  'اتسجل أكل ٢٠٠ ج.م — المتبقي '
                  '${_controller.state.balance.formatAr()}',
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 28),
        _SectionRuleV31(
          titleAr: 'هدف ${goal.labelAr}',
          trailingAr: goal.reached
              ? 'الهدف اكتمل'
              : months == null
              ? 'من غير مساهمة شهرية مفيش تاريخ صادق'
              : 'باقي ${sukoonFormatIntArV31(months)} شهور بالمساهمة الحالية',
          palette: palette,
        ),
        const SizedBox(height: 8),
        _ProgressRowV31(
          key: const ValueKey<String>('v31-fin-goal'),
          labelAr: goal.labelAr,
          valueAr: sukoonFormatPermilleArV31(goal.progressPermille),
          noteAr:
              '${goal.saved.formatAr()} من ${goal.target.formatAr()} — '
              'باقي ${goal.remaining.formatAr()}، والمساهمة '
              '${goal.monthlyContribution.formatAr()} شهريًا',
          fraction: goal.progressPermille / 1000,
          palette: palette,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _TapChipV31(
              key: const ValueKey<String>('v31-fin-goal-add-500'),
              labelAr: 'زوّد الهدف ٥٠٠ ج.م',
              palette: palette,
              onTap: () {
                _controller.contributeToGoal(const SukoonMoneyV31.egp(500));
                widget.onEventAr?.call(
                  'هدف ${goal.labelAr} بقى '
                  '${_controller.state.savingsGoal.saved.formatAr()} '
                  '(${sukoonFormatPermilleArV31(_controller.state.savingsGoal.progressPermille)})',
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 28),
        _SectionRuleV31(
          titleAr: 'دفتر المعاملات',
          trailingAr: 'اضغط معاملة لحذفها لو اتسجلت غلط',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < recent.length; i++)
          _TickRowV31(
            key: ValueKey<String>('v31-tx-${recent[i].id}'),
            labelAr: recent[i].labelAr,
            noteAr:
                '${recent[i].kind.labelAr} · ${recent[i].dateLabelAr}'
                '${recent[i].categoryId == null ? '' : ' · ${_categoryLabel(s, recent[i].categoryId!)}'}',
            valueAr: recent[i].signedAmount.formatAr(),
            done: recent[i].kind == SukoonTransactionKindV31.income,
            palette: palette,
            showHairline: i < recent.length - 1,
            onTap: () {
              _controller.removeTransaction(recent[i].id);
              widget.onEventAr?.call(
                'اتحذفت «${recent[i].labelAr}» — المتبقي '
                '${_controller.state.balance.formatAr()}',
              );
            },
          ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr:
              'تحويل ٥٠٠ ج.م لهدف ${goal.labelAr} '
              '(${sukoonFormatPermilleArV31(goal.progressPermille)} دلوقتي)',
          palette: palette,
          onTap: () {
            _controller.contributeToGoal(const SukoonMoneyV31.egp(500));
            widget.onEventAr?.call(
              'هدف ${goal.labelAr} بقى '
              '${_controller.state.savingsGoal.saved.formatAr()}',
            );
          },
        ),
      ],
    );
  }

  String _categoryLabel(SukoonFinanceStateV31 s, String id) {
    for (final SukoonBudgetCategoryV31 c in s.categories) {
      if (c.id == id) return c.labelAr;
    }
    return 'فئة غير معروفة';
  }
}

/// The productivity kit as an interactive ledger: completion hero
/// (by count and by priority weight), the three board columns as
/// ledger sections whose rows advance on tap, and focus sessions
/// with a log-minutes chip.
class SukoonProductivityKitV31 extends StatefulWidget {
  const SukoonProductivityKitV31({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonProductivityControllerV31? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonProductivityKitV31> createState() =>
      _SukoonProductivityKitV31State();
}

class _SukoonProductivityKitV31State extends State<SukoonProductivityKitV31> {
  late final SukoonProductivityControllerV31 _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SukoonProductivityControllerV31();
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
    final SukoonProductivityStateV31 s = _controller.state;
    final SukoonTaskV31? next = s.nextTask;
    return _KitScaffoldV31(
      palette: palette,
      islandAr: next == null
          ? 'كل المهام خلصت — تركيز '
                '${sukoonFormatMinutesArV31(s.focusLoggedMinutes)} النهارده'
          : 'الجاية: ${next.titleAr} (${next.priority.labelAr} · '
                '${next.dueLabelAr})',
      eyebrowAr: 'سكون · الإصدار ٣١ · الإنتاجية',
      titleAr:
          '${sukoonFormatIntArV31(s.doneTasks)} من '
          '${sukoonFormatIntArV31(s.totalTasks)} مهام خلصت '
          '${s.dayLabelAr}',
      ledeAr:
          'الإنجاز ${sukoonFormatPermilleArV31(s.completionPermille)} '
          'بالعدد و${sukoonFormatPermilleArV31(s.weightedCompletionPermille)} '
          'بوزن الأولوية. اضغط مهمة تنقلها خطوة لقدام.',
      numeral: '31',
      children: <Widget>[
        SukoonHeroTileV28(
          label:
              'إنجاز ${s.dayLabelAr} — باقي '
              '${sukoonFormatIntArV31(s.openTasks)} مهام في '
              '${sukoonFormatMinutesArV31(s.openEstimateMinutes)} تقديريًا',
          value: sukoonFormatPermilleArV31(s.completionPermille),
          caption:
              'بوزن الأولوية '
              '${sukoonFormatPermilleArV31(s.weightedCompletionPermille)} '
              '(${sukoonFormatIntArV31(s.doneWeight)} من '
              '${sukoonFormatIntArV31(s.totalWeight)} نقطة)'
              '${s.overdueTasks > 0 ? ' · متأخرة ${sukoonFormatIntArV31(s.overdueTasks)}' : ''}',
          palette: palette,
        ),
        for (final SukoonTaskColumnV31 column in SukoonTaskColumnV31.values)
          ..._columnSection(s, column, palette),
        const SizedBox(height: 28),
        _SectionRuleV31(
          titleAr: 'جلسات التركيز',
          trailingAr:
              'خلصت ${sukoonFormatIntArV31(s.completedSessions)} من '
              '${sukoonFormatIntArV31(s.focusSessions.length)} جلسات',
          palette: palette,
        ),
        const SizedBox(height: 8),
        _ProgressRowV31(
          key: const ValueKey<String>('v31-focus-goal'),
          labelAr: 'هدف تركيز ${s.dayLabelAr}',
          valueAr: sukoonFormatPermilleArV31(s.focusPermille),
          noteAr:
              '${sukoonFormatMinutesArV31(s.focusLoggedMinutes)} من '
              '${sukoonFormatMinutesArV31(s.focusGoalMinutes)} — باقي '
              '${sukoonFormatMinutesArV31(s.focusRemainingMinutes)}',
          fraction: s.focusPermille / 1000,
          palette: palette,
        ),
        for (int i = 0; i < s.focusSessions.length; i++)
          _TickRowV31(
            key: ValueKey<String>('v31-focus-${s.focusSessions[i].id}'),
            labelAr: s.focusSessions[i].labelAr,
            noteAr:
                '${sukoonFormatMinutesArV31(s.focusSessions[i].loggedMinutes)} '
                'من ${sukoonFormatMinutesArV31(s.focusSessions[i].plannedMinutes)}'
                '${s.focusSessions[i].completed ? ' — اكتملت' : ' — باقي ${sukoonFormatMinutesArV31(s.focusSessions[i].remainingMinutes)}'}',
            valueAr: s.focusSessions[i].completed ? 'خلصت' : 'لسه',
            done: s.focusSessions[i].completed,
            palette: palette,
            showHairline: i < s.focusSessions.length - 1,
            onTap: s.focusSessions[i].completed
                ? null
                : () {
                    _controller.logFocusMinutes(
                      s.focusSessions[i].remainingMinutes,
                    );
                    widget.onEventAr?.call(
                      'اكتملت جلسة «${s.focusSessions[i].labelAr}» — '
                      'التركيز بقى '
                      '${sukoonFormatMinutesArV31(_controller.state.focusLoggedMinutes)}',
                    );
                  },
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _TapChipV31(
              key: const ValueKey<String>('v31-focus-add-25'),
              labelAr: 'سجل ٢٥ دقيقة تركيز',
              palette: palette,
              filled: true,
              onTap: () {
                _controller.logFocusMinutes(25);
                widget.onEventAr?.call(
                  'التركيز بقى '
                  '${sukoonFormatMinutesArV31(_controller.state.focusLoggedMinutes)} '
                  'من ${sukoonFormatMinutesArV31(s.focusGoalMinutes)}',
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: next == null
              ? 'المهام خلصت — سجل ٢٥ دقيقة تركيز'
              : next.column == SukoonTaskColumnV31.todo
              ? 'ابدأ «${next.titleAr}»'
              : 'أنهِ «${next.titleAr}»',
          palette: palette,
          onTap: () {
            if (next == null) {
              _controller.logFocusMinutes(25);
            } else {
              final SukoonTaskColumnV31? moved = _controller.advanceTask(
                next.id,
              );
              widget.onEventAr?.call(
                '«${next.titleAr}» بقت ${moved?.labelAr ?? next.column.labelAr}',
              );
            }
          },
        ),
      ],
    );
  }

  List<Widget> _columnSection(
    SukoonProductivityStateV31 s,
    SukoonTaskColumnV31 column,
    SukoonV28Palette palette,
  ) {
    final List<SukoonTaskV31> tasks = s.tasksIn(column);
    return <Widget>[
      const SizedBox(height: 28),
      _SectionRuleV31(
        titleAr: column.labelAr,
        trailingAr:
            '${sukoonFormatIntArV31(tasks.length)} مهام'
            '${column == SukoonTaskColumnV31.done ? '' : ' · اضغط للتقدم'}',
        palette: palette,
      ),
      const SizedBox(height: 8),
      if (tasks.isEmpty)
        Text(
          column == SukoonTaskColumnV31.done
              ? 'لسه مفيش مهمة خلصت — أول واحدة هتظهر هنا'
              : 'العمود ده فاضي دلوقتي',
          style: SukoonTypeScaleV26.caption(palette.muted)
              .copyWith(height: 1.8),
        ),
      for (int i = 0; i < tasks.length; i++)
        _TickRowV31(
          key: ValueKey<String>('v31-task-${tasks[i].id}'),
          labelAr: tasks[i].titleAr,
          noteAr:
              '${tasks[i].noteAr} · أولوية ${tasks[i].priority.labelAr} · '
              '${sukoonFormatMinutesArV31(tasks[i].estimateMinutes)}',
          valueAr: tasks[i].dueLabelAr,
          done: tasks[i].isDone,
          palette: palette,
          showHairline: i < tasks.length - 1,
          onTap: () {
            if (tasks[i].isDone) {
              _controller.toggleDone(tasks[i].id);
              widget.onEventAr?.call('رجعت «${tasks[i].titleAr}» لسه');
            } else {
              final SukoonTaskColumnV31? moved = _controller.advanceTask(
                tasks[i].id,
              );
              widget.onEventAr?.call(
                '«${tasks[i].titleAr}» بقت ${moved?.labelAr ?? ''}',
              );
            }
          },
        ),
    ];
  }
}
