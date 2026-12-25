// Sukoon UI v20 — island weekly pattern learning + proactive scheduling.
//
// Deterministic throughout: fixed calendar dates (2026-12-21 is a
// Monday) and injected clocks, never DateTime.now.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/glass/sukoon_glass_tokens.dart';
import 'package:sukoon_ui/src/sukoon/v18/sukoon_island_multi_v18.dart';
import 'package:sukoon_ui/src/sukoon/v19/sukoon_island_learning_v19.dart';
import 'package:sukoon_ui/src/sukoon/v20/sukoon_island_weekly_v20.dart';

Widget _app(Widget child) => Directionality(
  textDirection: TextDirection.rtl,
  child: Center(child: SizedBox(width: 380, child: child)),
);

/// Mondays at 19:00 (evening): 2026-11-30, 12-07, 12-14, 12-21.
final List<DateTime> _mondayEvenings = <DateTime>[
  DateTime(2026, 11, 30, 19),
  DateTime(2026, 12, 7, 19),
  DateTime(2026, 12, 14, 19),
  DateTime(2026, 12, 21, 19),
];

SukoonIslandWeeklyPattern _workoutPattern({int weeks = 4}) {
  final SukoonIslandWeeklyPattern pattern = SukoonIslandWeeklyPattern(
    now: () => DateTime(2026, 12, 21, 12),
  );
  for (final DateTime at in _mondayEvenings.take(weeks)) {
    pattern.record(
      SukoonLiveActivityKind.workout,
      SukoonIslandInteraction.completed,
      at: at,
    );
  }
  return pattern;
}

void main() {
  group('SukoonIslandWeeklyPattern learning', () {
    test('repeated slot raises affinity; other slots stay neutral', () {
      final SukoonIslandWeeklyPattern once = _workoutPattern(weeks: 1);
      final SukoonIslandWeeklyPattern often = _workoutPattern();
      final DateTime mondayEvening = DateTime(2026, 12, 28, 19);
      final DateTime tuesdayEvening = DateTime(2026, 12, 29, 19);

      final double affinityOnce = once.affinityAt(
        SukoonLiveActivityKind.workout,
        mondayEvening,
      );
      final double affinityOften = often.affinityAt(
        SukoonLiveActivityKind.workout,
        mondayEvening,
      );
      expect(affinityOften, greaterThan(affinityOnce));
      expect(affinityOften, greaterThan(0.3));
      expect(
        often.affinityAt(SukoonLiveActivityKind.workout, tuesdayEvening),
        0,
      );
      expect(
        often.confidenceAt(SukoonLiveActivityKind.workout, mondayEvening),
        greaterThan(
          once.confidenceAt(SukoonLiveActivityKind.workout, mondayEvening),
        ),
      );
      expect(often.totalInteractions, 4);
      expect(often.interactionsFor(SukoonLiveActivityKind.workout), 4);
    });

    test('dismissals in a slot push its affinity negative', () {
      final SukoonIslandWeeklyPattern pattern = SukoonIslandWeeklyPattern();
      for (final DateTime at in _mondayEvenings) {
        pattern.recordDismiss(SukoonLiveActivityKind.music, at: at);
      }
      expect(
        pattern.affinityAt(
          SukoonLiveActivityKind.music,
          DateTime(2026, 12, 28, 19),
        ),
        lessThan(0),
      );
      // A dismissed slot is never a "routine".
      expect(pattern.strongestSlots(SukoonLiveActivityKind.music), isEmpty);
      expect(pattern.topRoutines(), isEmpty);
    });

    test('decay fades affinity and confidence over time', () {
      final SukoonIslandWeeklyPattern pattern = _workoutPattern();
      final DateTime soon = DateTime(2026, 12, 28, 19);
      // Eight weeks later = two half-lives (28 days each).
      final DateTime muchLater = DateTime(2027, 2, 22, 19);
      expect(muchLater.weekday, DateTime.monday);
      expect(
        pattern.affinityAt(SukoonLiveActivityKind.workout, muchLater),
        lessThan(pattern.affinityAt(SukoonLiveActivityKind.workout, soon)),
      );
      expect(
        pattern.confidenceAt(SukoonLiveActivityKind.workout, muchLater),
        lessThan(pattern.confidenceAt(SukoonLiveActivityKind.workout, soon)),
      );
      // Materialising decay does not change readings.
      final double before = pattern.affinityAt(
        SukoonLiveActivityKind.workout,
        soon,
      );
      pattern.decayAll(at: soon);
      expect(
        pattern.affinityAt(SukoonLiveActivityKind.workout, soon),
        closeTo(before, 1e-9),
      );
    });

    test('strongest slots and heatmap point at Monday evening', () {
      final SukoonIslandWeeklyPattern pattern = _workoutPattern();
      pattern.recordOpen(
        SukoonLiveActivityKind.workout,
        at: DateTime(2026, 12, 25, 8), // Friday morning, once.
      );
      final DateTime at = DateTime(2026, 12, 28, 12);

      final List<SukoonIslandWeeklySlot> slots = pattern.strongestSlots(
        SukoonLiveActivityKind.workout,
        at: at,
      );
      expect(slots.first.weekday, DateTime.monday);
      expect(slots.first.phase, SukoonIslandTimePhase.evening);
      expect(slots.first.routineAr, contains('عادةً تتمرّن مساء الاثنين'));
      expect(slots.first.routineAr, contains('4 مرات'));

      final List<List<double>> grid = pattern.heatmapFor(
        SukoonLiveActivityKind.workout,
        at: at,
      );
      expect(grid, hasLength(7));
      for (final List<double> row in grid) {
        expect(row, hasLength(6));
      }
      // Monday row, evening column is the strongest cell: exactly 1.
      expect(grid[0][SukoonIslandTimePhase.evening.index], 1);
      // Friday morning is real but weaker; Tuesday is empty.
      expect(
        grid[4][SukoonIslandTimePhase.morning.index],
        inExclusiveRange(0, 1),
      );
      expect(grid[1][SukoonIslandTimePhase.evening.index], 0);
      // An unlearned kind is a flat zero grid.
      expect(
        pattern
            .heatmapFor(SukoonLiveActivityKind.flight, at: at)
            .expand((List<double> r) => r),
        everyElement(0),
      );
    });

    test('JSON round-trip preserves the pattern', () {
      final SukoonIslandWeeklyPattern pattern = _workoutPattern();
      pattern.recordOpen(
        SukoonLiveActivityKind.music,
        at: DateTime(2026, 12, 25, 8),
      );
      pattern.recordDismiss(
        SukoonLiveActivityKind.timer,
        at: DateTime(2026, 12, 22, 13),
      );
      final DateTime at = DateTime(2026, 12, 28, 19);

      final SukoonIslandWeeklyPattern restored =
          SukoonIslandWeeklyPattern.fromJson(pattern.toJson());
      expect(restored.halfLife, pattern.halfLife);
      expect(restored.totalInteractions, pattern.totalInteractions);
      expect(
        restored.affinityAt(SukoonLiveActivityKind.workout, at),
        closeTo(pattern.affinityAt(SukoonLiveActivityKind.workout, at), 1e-9),
      );
      expect(
        restored.confidenceAt(SukoonLiveActivityKind.workout, at),
        closeTo(pattern.confidenceAt(SukoonLiveActivityKind.workout, at), 1e-9),
      );
      expect(
        restored.heatmapFor(SukoonLiveActivityKind.workout, at: at),
        pattern.heatmapFor(SukoonLiveActivityKind.workout, at: at),
      );
      expect(
        restored
            .strongestSlots(SukoonLiveActivityKind.workout, at: at)
            .first
            .routineAr,
        pattern
            .strongestSlots(SukoonLiveActivityKind.workout, at: at)
            .first
            .routineAr,
      );

      // Garbage / future-version payloads never crash.
      final SukoonIslandWeeklyPattern tolerant =
          SukoonIslandWeeklyPattern.fromJson(<String, Object?>{
            'cells': <String, Object?>{
              'unknownKind': <Object?>[],
              'workout': 'not-a-list',
            },
          });
      expect(tolerant.totalInteractions, 0);
    });

    test('reset forgets one kind or everything', () {
      final SukoonIslandWeeklyPattern pattern = _workoutPattern();
      pattern.recordOpen(
        SukoonLiveActivityKind.music,
        at: DateTime(2026, 12, 25, 8),
      );
      pattern.reset(SukoonLiveActivityKind.workout);
      expect(pattern.interactionsFor(SukoonLiveActivityKind.workout), 0);
      expect(pattern.interactionsFor(SukoonLiveActivityKind.music), 1);
      pattern.reset();
      expect(pattern.totalInteractions, 0);
      expect(pattern.confidence, 0);
    });
  });

  group('SukoonIslandProactiveScheduler', () {
    test('suggests the learned Monday-evening workout in next 24h', () {
      final SukoonIslandWeeklyPattern pattern = _workoutPattern(weeks: 3);
      final SukoonIslandProactiveScheduler scheduler =
          SukoonIslandProactiveScheduler(
            pattern: pattern,
            now: () => DateTime(2026, 12, 21, 12), // Monday noon.
          );
      final List<SukoonIslandProactiveSuggestion> suggestions = scheduler
          .next24h();
      expect(suggestions, hasLength(1));
      final SukoonIslandProactiveSuggestion s = suggestions.single;
      expect(s.kind, SukoonLiveActivityKind.workout);
      expect(s.suggestedAt, DateTime(2026, 12, 21, 19));
      expect(s.reasonAr, contains('عادةً تتمرّن مساء الاثنين'));
      expect(s.confidence, greaterThanOrEqualTo(0.35));
      expect(s.titleAr, contains('تمرين'));

      // Deterministic: same pattern + clock, same answer.
      expect(scheduler.next24h(), suggestions);
      // A week horizon from Monday noon ends next Monday noon, so it
      // sees this evening only; eight days sees both Mondays.
      expect(scheduler.nextWeek(), hasLength(1));
      expect(
        scheduler.suggestions(horizon: const Duration(days: 8)),
        hasLength(2),
      );
    });

    test('respects quiet hours by default and when customised', () {
      // A Monday 23:30 routine: learned, but inside default quiet
      // hours (23:00–07:00), so it is never suggested.
      final SukoonIslandWeeklyPattern nightPattern =
          SukoonIslandWeeklyPattern();
      for (final DateTime monday in _mondayEvenings.take(3)) {
        nightPattern.recordOpen(
          SukoonLiveActivityKind.recording,
          at: DateTime(monday.year, monday.month, monday.day, 23, 30),
        );
      }
      final DateTime mondayNoon = DateTime(2026, 12, 21, 12);
      expect(
        SukoonIslandProactiveScheduler(pattern: nightPattern)
            .next24h(from: mondayNoon),
        isEmpty,
      );
      // With quiet hours disabled the same routine is suggested.
      final List<SukoonIslandProactiveSuggestion> allowed =
          SukoonIslandProactiveScheduler(
            pattern: nightPattern,
            quietHours: null,
          ).next24h(from: mondayNoon);
      expect(allowed.single.kind, SukoonLiveActivityKind.recording);
      expect(allowed.single.suggestedAt, DateTime(2026, 12, 21, 23));

      // A custom quiet window over the evening silences the workout.
      final SukoonIslandProactiveScheduler custom =
          SukoonIslandProactiveScheduler(
            pattern: _workoutPattern(weeks: 3),
            quietHours: const SukoonIslandScheduleWindow.quietHours(
              startHour: 18,
              endHour: 23,
            ),
          );
      expect(custom.isQuietAt(DateTime(2026, 12, 21, 19)), isTrue);
      expect(custom.next24h(from: mondayNoon), isEmpty);
    });

    test('weak evidence stays below the confidence floor', () {
      final SukoonIslandWeeklyPattern pattern = _workoutPattern(weeks: 1);
      final DateTime mondayNoon = DateTime(2026, 12, 7, 12);
      // One completion a week ago is not a routine yet.
      expect(
        SukoonIslandProactiveScheduler(pattern: pattern)
            .next24h(from: mondayNoon),
        isEmpty,
      );
      // Lowering the floor explicitly lets the same evidence speak.
      expect(
        SukoonIslandProactiveScheduler(
          pattern: pattern,
          minConfidence: 0.1,
        ).next24h(from: mondayNoon),
        hasLength(1),
      );
    });

    test('maxPerDay keeps the strongest suggestions only', () {
      final SukoonIslandWeeklyPattern pattern = SukoonIslandWeeklyPattern();
      for (final DateTime at in _mondayEvenings.take(3)) {
        pattern.recordComplete(SukoonLiveActivityKind.workout, at: at);
        pattern.recordOpen(SukoonLiveActivityKind.music, at: at);
        pattern.recordOpen(SukoonLiveActivityKind.timer, at: at);
      }
      final DateTime mondayNoon = DateTime(2026, 12, 21, 12);
      final List<SukoonIslandProactiveSuggestion> capped =
          SukoonIslandProactiveScheduler(
            pattern: pattern,
            maxPerDay: 1,
          ).next24h(from: mondayNoon);
      expect(capped, hasLength(1));
      // Completions weigh most, so the workout wins the single slot.
      expect(capped.single.kind, SukoonLiveActivityKind.workout);

      final List<SukoonIslandProactiveSuggestion> two =
          SukoonIslandProactiveScheduler(
            pattern: pattern,
            maxPerDay: 2,
          ).next24h(from: mondayNoon);
      expect(two, hasLength(2));
      expect(two.first.score, greaterThanOrEqualTo(two.last.score));
    });

    test('suggestion JSON round-trips', () {
      final SukoonIslandProactiveSuggestion s = SukoonIslandProactiveSuggestion(
        kind: SukoonLiveActivityKind.workout,
        suggestedAt: DateTime(2026, 12, 21, 19),
        reasonAr: 'عادةً تتمرّن مساء الاثنين — تكرّر 4 مرات',
        confidence: 0.72,
        affinity: 0.5,
      );
      expect(SukoonIslandProactiveSuggestion.fromJson(s.toJson()), s);
      expect(s.timeAr, 'الاثنين 19:00');
    });
  });

  group('weekly widgets', () {
    testWidgets('heatmap pumps with Arabic labels and a gold seed', (
      WidgetTester tester,
    ) async {
      final SukoonIslandWeeklyPattern pattern = _workoutPattern();
      await tester.pumpWidget(
        _app(
          SukoonIslandWeeklyHeatmap(
            pattern: pattern,
            kind: SukoonLiveActivityKind.workout,
            at: DateTime(2026, 12, 28, 12),
          ),
        ),
      );
      expect(find.text('نمط الأسبوع · تمرين'), findsOneWidget);
      expect(find.text('اثنين'), findsOneWidget);
      expect(find.text('أحد'), findsOneWidget);
      expect(find.text('مساء'), findsOneWidget);
      expect(find.textContaining('الأقوى: مساء الاثنين'), findsOneWidget);
      // Header seed + strongest-cell seed.
      expect(find.byType(SukoonGlassSeed), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('heatmap empty state is honest', (WidgetTester tester) async {
      await tester.pumpWidget(
        _app(
          SukoonIslandWeeklyHeatmap(
            pattern: SukoonIslandWeeklyPattern(),
            kind: SukoonLiveActivityKind.music,
          ),
        ),
      );
      expect(find.textContaining('لا نمط بعد'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('proactive card reports accept and dismiss', (
      WidgetTester tester,
    ) async {
      final SukoonIslandProactiveSuggestion suggestion =
          SukoonIslandProactiveSuggestion(
            kind: SukoonLiveActivityKind.workout,
            suggestedAt: DateTime(2026, 12, 21, 19),
            reasonAr: 'عادةً تتمرّن مساء الاثنين — تكرّر 4 مرات',
            confidence: 0.72,
            affinity: 0.5,
          );
      SukoonIslandProactiveSuggestion? accepted;
      SukoonIslandProactiveSuggestion? dismissed;
      await tester.pumpWidget(
        _app(
          SukoonIslandProactiveCard(
            suggestion: suggestion,
            onAccept: (SukoonIslandProactiveSuggestion s) => accepted = s,
            onDismiss: (SukoonIslandProactiveSuggestion s) => dismissed = s,
          ),
        ),
      );
      expect(find.textContaining('عادةً تتمرّن مساء الاثنين'), findsOneWidget);
      expect(find.text('ثقة 72٪'), findsOneWidget);

      await tester.tap(find.text('ابدأ الآن'));
      expect(accepted, suggestion);
      await tester.tap(find.text('ليس الآن'));
      expect(dismissed, suggestion);
      expect(tester.takeException(), isNull);
    });

    testWidgets('insight card lists top routines in Arabic', (
      WidgetTester tester,
    ) async {
      final SukoonIslandWeeklyPattern pattern = _workoutPattern();
      pattern.recordOpen(
        SukoonLiveActivityKind.music,
        at: DateTime(2026, 12, 25, 8),
      );
      await tester.pumpWidget(
        _app(
          SukoonIslandWeeklyInsightCard(
            pattern: pattern,
            at: DateTime(2026, 12, 28, 12),
          ),
        ),
      );
      expect(find.text('إيقاعك الأسبوعي'), findsOneWidget);
      expect(find.textContaining('عادةً تتمرّن مساء الاثنين'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Learning something new rebuilds the card (ChangeNotifier).
      pattern.recordComplete(
        SukoonLiveActivityKind.music,
        at: DateTime(2026, 12, 25, 8),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
