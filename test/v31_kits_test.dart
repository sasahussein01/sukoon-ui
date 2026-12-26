import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v31/sukoon_kits_v31.dart';

// Sukoon UI v31 kits — education / finance / productivity as
// interactive ledgers. Exact permille progress, scored quiz,
// study streak, spaced-review queue; budget shares summing to
// exactly ١٠٠٪ in integer piastres with honest overspend;
// kanban moves and exact completion stats. JSON round-trips,
// auditInput re-verified through SukoonSlopAudit.check, and tap
// interactions on the real widgets.

Widget _host(Widget child, {Size size = const Size(390, 844)}) =>
    Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: SizedBox(width: size.width, height: size.height, child: child),
      ),
    );

void main() {
  group('exact helpers (permille, shares, minutes)', () {
    test('permille floors, never flatters', () {
      expect(sukoonPermilleV31(2, 3), 666);
      expect(sukoonPermilleV31(9, 15), 600);
      expect(sukoonPermilleV31(1, 1), 1000);
      expect(sukoonPermilleV31(5, 0), 0);
      expect(sukoonPermilleV31(1720, 1500), 1146);
    });

    test('permille format keeps one decimal only when non-zero', () {
      expect(sukoonFormatPermilleArV31(666), '٦٦٫٦٪');
      expect(sukoonFormatPermilleArV31(600), '٦٠٪');
      expect(sukoonFormatPermilleArV31(1000), '١٠٠٪');
      expect(sukoonFormatPermilleArV31(1146), '١١٤٫٦٪');
      expect(sukoonFormatPermilleArV31(0), '٠٪');
    });

    test('basis-point shares sum to exactly 10000', () {
      final List<int> shares = sukoonBasisPointSharesV31(<int>[
        900000,
        700000,
        250000,
        180000,
        150000,
        600000,
      ]);
      expect(shares.fold<int>(0, (int a, int b) => a + b), 10000);
      expect(
        sukoonBasisPointSharesV31(<int>[1, 1, 1])
            .fold<int>(0, (int a, int b) => a + b),
        10000,
      );
      expect(sukoonBasisPointSharesV31(<int>[0, 0]), <int>[0, 0]);
    });

    test('minutes format', () {
      expect(sukoonFormatMinutesArV31(45), '٤٥ د');
      expect(sukoonFormatMinutesArV31(120), '٢ س');
      expect(sukoonFormatMinutesArV31(122), '٢ س ٢ د');
    });

    test('money alias is the exact v30 type', () {
      expect(const SukoonMoneyV31.egp(285).formatAr(), '٢٨٥ ج.م');
      expect(const SukoonMoneyV31.egp(145, 50).minorUnits, 14550);
      expect(sukoonKitsV31Version, '31.0.0');
    });
  });

  group('education kit logic', () {
    test('sample: ٩ من ١٥ درسًا = ٦٠٠‰ بالضبط', () {
      final SukoonEducationStateV31 s = sukoonEducationSampleV31();
      expect(s.totalLessons, 15);
      expect(s.completedLessons, 9);
      expect(s.remainingLessons, 6);
      expect(s.overallPermille, 600);
      // Remaining: arabic 19+21, math 24+26, history 15+17 = 122.
      expect(s.remainingMinutes, 122);
      expect(s.courseById('arabic')!.progressPermille, 666);
      expect(s.courseById('math')!.progressPermille, 600);
      expect(s.courseById('history')!.progressPermille, 500);
      expect(s.nextCourse!.id, 'arabic');
      expect(s.nextCourse!.nextLesson!.id, 'ar-5');
    });

    test('quiz: weighted points, first answer is the scored one', () {
      final SukoonEducationControllerV31 c = SukoonEducationControllerV31();
      addTearDown(c.dispose);
      // Sample: q1 correct (2 pts), q2 wrong (0 of 3).
      expect(c.state.quizAnsweredCount, 2);
      expect(c.state.quizCorrectCount, 1);
      expect(c.state.quizEarnedPoints, 2);
      expect(c.state.quizTotalPoints, 10);
      expect(c.state.quizScorePermille, 200);
      expect(c.state.nextQuestion!.id, 'q3');
      // Re-answering q1 is a no-op.
      expect(c.answerQuiz('q1', 0), isFalse);
      expect(c.state.quizEarnedPoints, 2);
      // q3 correct (+2), q4 correct (+3) → 7/10 = 700‰ = pass mark.
      expect(c.answerQuiz('q3', 0), isTrue);
      expect(c.state.quizScorePermille, 400);
      expect(c.answerQuiz('q4', 0), isTrue);
      expect(c.state.quizFinished, isTrue);
      expect(c.state.quizScorePermille, 700);
      expect(c.state.quizPassed, isTrue);
      expect(c.state.nextQuestion, isNull);
      c.resetQuiz();
      expect(c.state.quizAnsweredCount, 0);
      expect(c.state.quizScorePermille, 0);
      expect(() => c.answerQuiz('q1', 9), throwsArgumentError);
      expect(c.answerQuiz('nope', 0), isFalse);
    });

    test('failing quiz is reported as failing', () {
      final SukoonEducationControllerV31 c = SukoonEducationControllerV31();
      addTearDown(c.dispose);
      c.answerQuiz('q3', 1);
      c.answerQuiz('q4', 1);
      expect(c.state.quizFinished, isTrue);
      expect(c.state.quizScorePermille, 200);
      expect(c.state.quizPassed, isFalse);
    });

    test('streak: unfinished today does not erase or inflate it', () {
      final SukoonEducationControllerV31 c = SukoonEducationControllerV31();
      addTearDown(c.dispose);
      // Today 35 < 45 goal; yesterday 55 met, day before 20 not.
      expect(c.state.todayGoalMet, isFalse);
      expect(c.state.todayRemainingMinutes, 10);
      expect(c.state.studyStreak, 1);
      expect(c.state.weeklyStudyMinutes, 295);
      c.logStudyMinutes(10);
      expect(c.state.today.minutes, 45);
      expect(c.state.todayGoalMet, isTrue);
      expect(c.state.studyStreak, 2);
      expect(() => c.logStudyMinutes(0), throwsArgumentError);
    });

    test('review queue order and grading math (integer ease)', () {
      final SukoonEducationControllerV31 c = SukoonEducationControllerV31();
      addTearDown(c.dispose);
      expect(c.state.reviewDueCount, 3);
      expect(c.state.reviewOverdueCount, 1);
      expect(
        c.state.reviewQueue.map((SukoonReviewItemV31 r) => r.id).toList(),
        <String>['rev-kan', 'rev-eq', 'rev-hal', 'rev-inna', 'rev-1919'],
      );
      // rev-kan: interval 3, ease 2500‰ → max(4, 3×2500÷1000=7) = 7.
      c.gradeReview('rev-kan', recalled: true);
      final SukoonReviewItemV31 kan = c.state.reviewItems.firstWhere(
        (SukoonReviewItemV31 r) => r.id == 'rev-kan',
      );
      expect(kan.intervalDays, 7);
      expect(kan.dueInDays, 7);
      expect(kan.repetitions, 3);
      expect(kan.lapses, 1);
      expect(c.state.reviewDueCount, 2);
      // rev-eq forgotten: interval resets to 1, ease 2300→2100, lapse+1.
      c.gradeReview('rev-eq', recalled: false);
      final SukoonReviewItemV31 eq = c.state.reviewItems.firstWhere(
        (SukoonReviewItemV31 r) => r.id == 'rev-eq',
      );
      expect(eq.intervalDays, 1);
      expect(eq.dueInDays, 1);
      expect(eq.easePermille, 2100);
      expect(eq.lapses, 3);
      expect(c.state.reviewDueCount, 1);
      expect(eq.dueLabelAr, 'بكره');
    });

    test('lesson toggling moves permille exactly', () {
      final SukoonEducationControllerV31 c = SukoonEducationControllerV31();
      addTearDown(c.dispose);
      expect(c.completeNextLesson(), 'التمييز');
      expect(c.state.completedLessons, 10);
      expect(c.state.overallPermille, 666);
      expect(c.state.courseById('arabic')!.progressPermille, 833);
      c.toggleLesson('arabic', 'ar-5');
      expect(c.state.overallPermille, 600);
      c.toggleLesson('nope', 'ar-5');
      expect(c.state.overallPermille, 600);
    });

    test('education JSON round-trips', () {
      final SukoonEducationStateV31 s = sukoonEducationSampleV31();
      final SukoonEducationStateV31 back = SukoonEducationStateV31.fromJson(
        (jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>),
      );
      expect(back.overallPermille, s.overallPermille);
      expect(back.quizAnswers, s.quizAnswers);
      expect(back.courses, s.courses);
      expect(back.quiz, s.quiz);
      expect(back.week, s.week);
      expect(back.reviewItems, s.reviewItems);
      expect(back.studyStreak, s.studyStreak);
    });
  });

  group('finance kit logic', () {
    test('sample month balances to the piastre', () {
      final SukoonFinanceStateV31 s = sukoonFinanceSampleV31();
      expect(s.incomeTotal, const SukoonMoneyV31.egp(32000));
      // 9000+6000+2350.50+1180.25+640+420.50+1125.75+650+780+940.
      expect(s.expenseTotal, const SukoonMoneyV31.egp(23087));
      expect(s.balance, const SukoonMoneyV31.egp(8913));
      expect(s.plannedTotal, const SukoonMoneyV31.egp(27800));
      expect(s.unallocated, const SukoonMoneyV31.egp(4200));
      expect(s.keptPermille, 278);
      expect(s.uncategorisedSpent, SukoonMoneyV31.zero);
    });

    test('budget shares sum to exactly ١٠٠٪, overspend is honest', () {
      final SukoonFinanceStateV31 s = sukoonFinanceSampleV31();
      final List<SukoonBudgetLineV31> lines = s.budgetLines;
      expect(
        lines.fold<int>(
          0,
          (int a, SukoonBudgetLineV31 l) => a + l.plannedShareBasisPoints,
        ),
        10000,
      );
      expect(
        lines.fold<int>(
          0,
          (int a, SukoonBudgetLineV31 l) => a + l.spentShareBasisPoints,
        ),
        10000,
      );
      final SukoonBudgetLineV31 leisure = lines.firstWhere(
        (SukoonBudgetLineV31 l) => l.category.id == 'leisure',
      );
      expect(leisure.spent, const SukoonMoneyV31.egp(1720));
      expect(leisure.isOverspent, isTrue);
      expect(leisure.overspend, const SukoonMoneyV31.egp(220));
      expect(leisure.spentPermille, 1146);
      expect(leisure.remaining, const SukoonMoneyV31(-22000));
      expect(s.overspentLines, hasLength(1));
      expect(s.totalOverspend, const SukoonMoneyV31.egp(220));
      final SukoonBudgetLineV31 bills = lines.firstWhere(
        (SukoonBudgetLineV31 l) => l.category.id == 'bills',
      );
      expect(bills.spent, const SukoonMoneyV31.egp(1775, 75));
      expect(bills.remaining, const SukoonMoneyV31.egp(24, 25));
      expect(bills.isOverspent, isFalse);
    });

    test('savings goal: permille, remaining, months ceiling', () {
      final SukoonFinanceStateV31 s = sukoonFinanceSampleV31();
      expect(s.savingsGoal.progressPermille, 608);
      expect(s.savingsGoal.remaining, const SukoonMoneyV31.egp(35250));
      expect(s.savingsGoal.monthsToGoal, 6);
      expect(s.savingsGoal.reached, isFalse);
    });

    test('transactions drive spending; removal recomputes', () {
      final SukoonFinanceControllerV31 c = SukoonFinanceControllerV31();
      addTearDown(c.dispose);
      final SukoonTransactionV31 tx = c.addTransaction(
        labelAr: 'مواصلات النهارده',
        kind: SukoonTransactionKindV31.expense,
        amount: const SukoonMoneyV31.egp(50),
        categoryId: 'transport',
      );
      expect(c.state.balance, const SukoonMoneyV31.egp(8863));
      expect(c.state.spentFor('transport'), const SukoonMoneyV31.egp(1110, 50));
      expect(c.removeTransaction(tx.id), isTrue);
      expect(c.state.balance, const SukoonMoneyV31.egp(8913));
      expect(c.removeTransaction(tx.id), isFalse);
      // Uncategorised spending is surfaced, not dropped.
      c.addTransaction(
        labelAr: 'مصروف من غير فئة',
        kind: SukoonTransactionKindV31.expense,
        amount: const SukoonMoneyV31.egp(75),
      );
      expect(c.state.uncategorisedSpent, const SukoonMoneyV31.egp(75));
      expect(c.state.expenseTotal, const SukoonMoneyV31.egp(23162));
      expect(
        () => c.addTransaction(
          labelAr: 'غلط',
          kind: SukoonTransactionKindV31.expense,
          amount: SukoonMoneyV31.zero,
        ),
        throwsArgumentError,
      );
    });

    test('re-planning and goal contribution/withdrawal', () {
      final SukoonFinanceControllerV31 c = SukoonFinanceControllerV31();
      addTearDown(c.dispose);
      c.setPlanned('leisure', const SukoonMoneyV31.egp(1800));
      expect(c.state.overspentLines, isEmpty);
      expect(c.state.plannedTotal, const SukoonMoneyV31.egp(28100));
      c.contributeToGoal(const SukoonMoneyV31.egp(500));
      expect(c.state.savingsGoal.saved, const SukoonMoneyV31.egp(55250));
      expect(c.state.savingsGoal.progressPermille, 613);
      expect(c.state.savingsGoal.monthsToGoal, 6);
      final SukoonMoneyV31 taken = c.withdrawFromGoal(
        const SukoonMoneyV31.egp(999999),
      );
      expect(taken, const SukoonMoneyV31.egp(55250));
      expect(c.state.savingsGoal.saved, SukoonMoneyV31.zero);
      expect(
        () => c.setPlanned('leisure', const SukoonMoneyV31(-1)),
        throwsArgumentError,
      );
    });

    test('finance JSON round-trips', () {
      final SukoonFinanceStateV31 s = sukoonFinanceSampleV31();
      final SukoonFinanceStateV31 back = SukoonFinanceStateV31.fromJson(
        (jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>),
      );
      expect(back.balance, s.balance);
      expect(back.categories, s.categories);
      expect(back.transactions, s.transactions);
      expect(back.savingsGoal, s.savingsGoal);
      expect(back.budgetLines.length, s.budgetLines.length);
    });
  });

  group('productivity kit logic', () {
    test('sample board: exact completion by count and by weight', () {
      final SukoonProductivityStateV31 s = sukoonProductivitySampleV31();
      expect(s.totalTasks, 8);
      expect(s.doneTasks, 3);
      expect(s.countIn(SukoonTaskColumnV31.todo), 3);
      expect(s.countIn(SukoonTaskColumnV31.doing), 2);
      expect(s.completionPermille, 375);
      expect(s.totalWeight, 21);
      expect(s.doneWeight, 7);
      expect(s.weightedCompletionPermille, 333);
      expect(s.overdueTasks, 1);
      expect(s.openEstimateMinutes, 180);
      expect(s.nextTask!.id, 'task-review');
      expect(
        s
            .tasksIn(SukoonTaskColumnV31.todo)
            .map((SukoonTaskV31 t) => t.id)
            .toList(),
        <String>['task-review', 'task-invoice', 'task-files'],
      );
    });

    test('focus: logged minutes only, exact permille', () {
      final SukoonProductivityStateV31 s = sukoonProductivitySampleV31();
      expect(s.focusLoggedMinutes, 95);
      expect(s.focusPlannedMinutes, 120);
      expect(s.focusPermille, 633);
      expect(s.focusRemainingMinutes, 55);
      expect(s.completedSessions, 2);
      expect(s.nextSession!.id, 'focus-evening');
    });

    test('kanban move/advance/toggle and stats follow', () {
      final SukoonProductivityControllerV31 c =
          SukoonProductivityControllerV31();
      addTearDown(c.dispose);
      expect(c.advanceTask('task-review'), SukoonTaskColumnV31.doing);
      expect(c.state.countIn(SukoonTaskColumnV31.doing), 3);
      expect(c.advanceTask('task-review'), SukoonTaskColumnV31.done);
      expect(c.state.doneTasks, 4);
      expect(c.state.completionPermille, 500);
      // Done weight now 7+4=11 of 21 → 523‰.
      expect(c.state.weightedCompletionPermille, 523);
      expect(c.advanceTask('task-review'), SukoonTaskColumnV31.done);
      expect(c.advanceTask('nope'), isNull);
      c.moveTask('task-files', SukoonTaskColumnV31.done);
      expect(c.state.doneTasks, 5);
      c.toggleDone('task-files');
      expect(c.state.taskById('task-files')!.column, SukoonTaskColumnV31.todo);
      c.setPriority('task-files', SukoonTaskPriorityV31.urgent);
      expect(c.state.totalWeight, 23);
      final SukoonTaskV31 added = c.addTask(titleAr: 'مهمة جديدة');
      expect(c.state.totalTasks, 9);
      expect(added.column, SukoonTaskColumnV31.todo);
    });

    test('logging focus completes sessions, overflow is kept', () {
      final SukoonProductivityControllerV31 c =
          SukoonProductivityControllerV31();
      addTearDown(c.dispose);
      final SukoonFocusSessionV31 s1 = c.logFocusMinutes(25);
      expect(s1.id, 'focus-evening');
      expect(s1.completed, isTrue);
      expect(c.state.focusLoggedMinutes, 120);
      expect(c.state.focusPermille, 800);
      expect(c.state.nextSession, isNull);
      final SukoonFocusSessionV31 s2 = c.logFocusMinutes(30);
      expect(s2.completed, isTrue);
      expect(c.state.focusLoggedMinutes, 150);
      expect(c.state.focusPermille, 1000);
      expect(c.state.focusRemainingMinutes, 0);
      expect(() => c.logFocusMinutes(0), throwsArgumentError);
    });

    test('productivity JSON round-trips', () {
      final SukoonProductivityStateV31 s = sukoonProductivitySampleV31();
      final SukoonProductivityStateV31 back =
          SukoonProductivityStateV31.fromJson(
            (jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>),
          );
      expect(back.tasks, s.tasks);
      expect(back.focusSessions, s.focusSessions);
      expect(back.completionPermille, s.completionPermille);
      expect(back.weightedCompletionPermille, s.weightedCompletionPermille);
    });
  });

  group('slop self-check (auditInput)', () {
    test('all three kits pass the ≤5 ship gate on their sample copy', () {
      final List<SukoonSlopAuditInput> inputs = <SukoonSlopAuditInput>[
        sukoonEducationSampleV31().auditInput,
        sukoonFinanceSampleV31().auditInput,
        sukoonProductivitySampleV31().auditInput,
      ];
      for (final SukoonSlopAuditInput input in inputs) {
        final SukoonSlopAuditResult result = SukoonSlopAudit.check(input);
        expect(result.passed, isTrue, reason: result.summaryAr);
        expect(result.totalPoints, lessThanOrEqualTo(5));
      }
      expect(SukoonKitKindV31.values, hasLength(3));
      expect(SukoonKitKindV31.education.labelAr, 'التعليم');
    });
  });

  group('interactive widgets (tap updates state)', () {
    Future<void> scrollTo(WidgetTester tester, Finder finder) async {
      for (int i = 0; i < 24 && finder.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -520));
        await tester.pumpAndSettle();
      }
      expect(finder, findsWidgets);
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
    }

    testWidgets('education: lesson tick, quiz answer, review grade', (
      WidgetTester tester,
    ) async {
      final SukoonEducationControllerV31 c = SukoonEducationControllerV31();
      addTearDown(c.dispose);
      await tester.pumpWidget(_host(SukoonEducationKitV31(controller: c)));
      expect(find.textContaining('٩ من ١٥'), findsWidgets);

      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v31-lesson-ar-5')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v31-lesson-ar-5')));
      await tester.pump();
      expect(c.state.completedLessons, 10);
      expect(c.state.overallPermille, 666);

      // q3 correct choice is index 0.
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v31-quiz-q3-0')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v31-quiz-q3-0')));
      await tester.pump();
      expect(c.state.quizEarnedPoints, 4);
      expect(c.state.nextQuestion!.id, 'q4');

      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v31-review-ok-rev-kan')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v31-review-ok-rev-kan')),
      );
      await tester.pump();
      expect(c.state.reviewDueCount, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('finance: quick-add expense and goal contribution', (
      WidgetTester tester,
    ) async {
      final SukoonFinanceControllerV31 c = SukoonFinanceControllerV31();
      addTearDown(c.dispose);
      await tester.pumpWidget(_host(SukoonFinanceKitV31(controller: c)));
      expect(find.textContaining('٨٬٩١٣'), findsWidgets);

      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v31-fin-add-transport-50')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v31-fin-add-transport-50')),
      );
      await tester.pump();
      expect(c.state.balance, const SukoonMoneyV31.egp(8863));
      expect(c.state.spentFor('transport'), const SukoonMoneyV31.egp(1110, 50));

      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v31-fin-goal-add-500')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v31-fin-goal-add-500')),
      );
      await tester.pump();
      expect(c.state.savingsGoal.saved, const SukoonMoneyV31.egp(55250));
      expect(tester.takeException(), isNull);
    });

    testWidgets('productivity: task advances, focus logs', (
      WidgetTester tester,
    ) async {
      final SukoonProductivityControllerV31 c =
          SukoonProductivityControllerV31();
      addTearDown(c.dispose);
      await tester.pumpWidget(_host(SukoonProductivityKitV31(controller: c)));
      expect(find.textContaining('٣ من ٨'), findsWidgets);

      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v31-task-task-review')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v31-task-task-review')),
      );
      await tester.pump();
      expect(
        c.state.taskById('task-review')!.column,
        SukoonTaskColumnV31.doing,
      );

      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v31-focus-add-25')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v31-focus-add-25')));
      await tester.pump();
      expect(c.state.focusLoggedMinutes, 120);
      expect(c.state.completedSessions, 3);
      expect(tester.takeException(), isNull);
    });

    testWidgets('all kits render light + dark at phone size', (
      WidgetTester tester,
    ) async {
      final List<Widget> screens = <Widget>[
        const SukoonEducationKitV31(),
        const SukoonEducationKitV31(dark: true),
        const SukoonFinanceKitV31(),
        const SukoonFinanceKitV31(dark: true),
        const SukoonProductivityKitV31(),
        const SukoonProductivityKitV31(dark: true),
      ];
      for (final Widget screen in screens) {
        await tester.pumpWidget(_host(screen));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$screen');
      }
    });
  });
}
