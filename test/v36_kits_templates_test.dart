import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_project_gen_v26.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_project_deflate_v28.dart';
import 'package:sukoon_ui/src/sukoon/v30/sukoon_templates_v30.dart';
import 'package:sukoon_ui/src/sukoon/v31/sukoon_templates_v31.dart';
import 'package:sukoon_ui/src/sukoon/v32/sukoon_templates_v32.dart';
import 'package:sukoon_ui/src/sukoon/v33/sukoon_templates_v33.dart';
import 'package:sukoon_ui/src/sukoon/v34/sukoon_templates_v34.dart';
import 'package:sukoon_ui/src/sukoon/v35/sukoon_templates_v35.dart';
import 'package:sukoon_ui/src/sukoon/v36/sukoon_kits_v36.dart';
import 'package:sukoon_ui/src/sukoon/v36/sukoon_templates_v36.dart';

// Sukoon UI v36 — mental health / habits / journal kits and
// templates (kits sixteen to eighteen). Mood check-ins with
// exact permille averages, band shares summing to 10000,
// breathing seconds from whole cycles, and a crisis
// disclaimer that says plainly this is not medical care;
// habits with weekly targets, counted streaks, completion
// permille and a derived next reminder; journal entries with
// word counts derived from the text and tag shares summing
// to 10000. Templates: complete deterministic 22-file
// projects pinned to v36.0.0, deflate ZIP round-trip, the
// eighteen-kit map registry cross-checked against the real
// v30–v36 template catalogues (18/18, previous 15/15 and
// earlier 12/12 stated), pre-publish v36 (layered on v35)
// catching planted secrets / stale refs / vague domains, and
// the APK smoke model never claiming a built APK it did not
// build. JSON round-trips, auditInput re-verified through
// SukoonSlopAudit.check, tap interactions light + dark.

Widget _host(Widget child, {Size size = const Size(390, 844)}) =>
    Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: SizedBox(width: size.width, height: size.height, child: child),
      ),
    );

void main() {
  group('exact helpers (permille, streaks, clocks)', () {
    test('permille floors and formats in Arabic', () {
      expect(sukoonKitsV36Version, '36.0.0');
      expect(sukoonPermilleV36(10, 14), 714);
      expect(sukoonPermilleV36(76, 104), 730);
      expect(sukoonPermilleV36(2, 3), 666);
      expect(sukoonPermilleV36(5, 0), 0);
      expect(sukoonFormatPermilleArV36(650), '٦٥٪');
      expect(sukoonFormatPermilleArV36(714), '٧١٫٤٪');
      expect(sukoonBasisPointSharesV36(<int>[1, 1, 1]), <int>[
        3334,
        3333,
        3333,
      ]);
      expect(sukoonFormatSecondsArV36(398), '٦ د ٣٨ ث');
      expect(sukoonFormatSecondsArV36(60), '١ د');
      expect(sukoonFormatMinuteOfDayArV36(540), '٠٩:٠٠');
      expect(sukoonFormatTenthsArV36(72), '٧٫٢');
    });

    test('streaks count consecutive days, gaps stop them', () {
      expect(sukoonCurrentStreakV36(<int>{0, 1, 2, 4}), 3);
      expect(sukoonCurrentStreakV36(<int>{1, 2, 3}), 3);
      expect(sukoonCurrentStreakV36(<int>{2, 3}), 0);
      expect(sukoonCurrentStreakV36(<int>{}), 0);
      expect(sukoonLongestStreakV36(<int>{0, 1, 3, 4, 5, 9}), 3);
      expect(sukoonWordCountV36('  كلمة   كلمتين  '), 2);
      expect(sukoonWordCountV36(''), 0);
    });

    test('kit kinds name the three new domains', () {
      expect(SukoonKitKindV36.values, hasLength(3));
      expect(SukoonKitKindV36.mentalHealth.labelAr, 'الصحة النفسية');
      expect(SukoonKitKindV36.habits.labelAr, 'العادات');
      expect(SukoonKitKindV36.journal.labelAr, 'اليوميات');
      expect(SukoonKitKindV36.mentalHealth.kitId, 'mental-health');
      expect(SukoonKitKindV36.habits.kitId, 'habits');
      expect(SukoonKitKindV36.journal.kitId, 'journal');
    });
  });

  group('mental health state (mood permille, breathing, disclaimer)', () {
    test('sample: averages, coverage, streak derived exactly', () {
      final SukoonMentalHealthStateV36 s = sukoonMentalHealthSampleV36();
      expect(s.checkInCount, 10);
      expect(s.windowDays, 14);
      expect(s.coveragePermille, 714);
      expect(s.missingDays, 4);
      expect(s.currentStreak, 4);
      expect(s.longestStreak, 4);
      expect(s.checkedInToday, isTrue);
      expect(s.todayCheckIn!.moodScore, 7);
      // Mood total 65 over 10 check-ins: 650 permille of ten.
      expect(s.moodScoreTotal, 65);
      expect(s.moodPermille, 650);
      expect(s.energyPermille, 560);
      expect(s.sleepTenthsTotal, 726);
      expect(s.averageSleepTenths, 72);
      expect(s.lowMoodDays, 1);
    });

    test('band shares are basis points summing to exactly 10000', () {
      final SukoonMentalHealthStateV36 s = sukoonMentalHealthSampleV36();
      expect(s.countInBand(SukoonMoodBandV36.low), 0);
      expect(s.countInBand(SukoonMoodBandV36.mid), 5);
      expect(s.countInBand(SukoonMoodBandV36.good), 4);
      expect(s.countInBand(SukoonMoodBandV36.high), 1);
      expect(s.bandShareBasisPoints, <int>[0, 5000, 4000, 1000]);
      expect(
        s.bandShareBasisPoints.fold<int>(0, (int a, int b) => a + b),
        10000,
      );
      expect(SukoonMoodBandV36X.ofScore(3), SukoonMoodBandV36.low);
      expect(SukoonMoodBandV36X.ofScore(9), SukoonMoodBandV36.high);
    });

    test('breathing seconds are whole-cycle math, partial stays partial', () {
      final SukoonMentalHealthStateV36 s = sukoonMentalHealthSampleV36();
      expect(s.breathingSessionCount, 4);
      expect(s.completedSessionCount, 2);
      expect(s.partialSessionCount, 2);
      expect(s.plannedCyclesTotal, 36);
      expect(s.completedCyclesTotal, 30);
      expect(s.breathingCyclePermille, 833);
      // Planned 128+120+114+96, completed 128+84+114+72.
      expect(s.plannedBreathingSeconds, 458);
      expect(s.completedBreathingSeconds, 398);
      expect(s.breathingSecondsPermille, 868);
      expect(s.sessionById('b2')!.completionPermille, 700);
      expect(s.sessionById('b2')!.isComplete, isFalse);
    });

    test('crisis disclaimer is honest: not medical, no invented number', () {
      final SukoonMentalHealthStateV36 s = sukoonMentalHealthSampleV36();
      expect(s.crisisDisclaimerAr, contains('مش رعاية طبية'));
      expect(s.crisisDisclaimerAr, contains('مش تشخيص'));
      expect(s.crisisDisclaimerAr, contains('مش علاج'));
      expect(s.crisisDisclaimerAr, contains('الطوارئ المحلية'));
      expect(s.disclaimerAcknowledged, isFalse);
      // Sample contacts declare themselves placeholders.
      expect(s.supportContacts, hasLength(2));
      expect(s.supportContacts.first.contactAr, contains('مفيش رقم مخترع'));
      expect(s.copyLines.join(' '), contains('مش رعاية طبية'));
    });

    test('controller: record, refusals named, cycles, acknowledge', () {
      final SukoonMentalHealthControllerV36 c =
          SukoonMentalHealthControllerV36();
      addTearDown(c.dispose);
      // Duplicate day and duplicate id are refused by name.
      expect(
        c.recordCheckIn(
          const SukoonMoodCheckInV36(
            id: 'new',
            daysAgo: 0,
            moodScore: 8,
            energyScore: 8,
            sleepTenths: 80,
            noteAr: 'تكرار',
          ),
        ),
        SukoonMentalHealthResultV36.refusedDuplicateDay,
      );
      expect(
        c.recordCheckIn(
          const SukoonMoodCheckInV36(
            id: 'm0',
            daysAgo: 4,
            moodScore: 8,
            energyScore: 8,
            sleepTenths: 80,
            noteAr: 'تكرار معرف',
          ),
        ),
        SukoonMentalHealthResultV36.refusedDuplicateId,
      );
      expect(
        c.recordCheckIn(
          const SukoonMoodCheckInV36(
            id: 'bad',
            daysAgo: 4,
            moodScore: 11,
            energyScore: 8,
            sleepTenths: 80,
            noteAr: 'درجة بره المقياس',
          ),
        ),
        SukoonMentalHealthResultV36.refusedInvalidScore,
      );
      // Filling the day-4 gap extends the streak to 7.
      expect(
        c.recordCheckIn(
          const SukoonMoodCheckInV36(
            id: 'm4',
            daysAgo: 4,
            moodScore: 6,
            energyScore: 6,
            sleepTenths: 70,
            noteAr: 'يوم اتسجل متأخر',
          ),
        ),
        SukoonMentalHealthResultV36.recorded,
      );
      expect(c.state.checkInCount, 11);
      expect(c.state.currentStreak, 7);
      expect(c.state.coveragePermille, 785);
      expect(
        c.removeCheckIn('nope'),
        SukoonMentalHealthResultV36.refusedUnknownCheckIn,
      );
      // Breathing: complete b2 cycle by cycle, then refuse extra.
      expect(
        c.recordBreathingCycle('b2'),
        SukoonMentalHealthResultV36.cycleRecorded,
      );
      expect(
        c.recordBreathingCycle('b2'),
        SukoonMentalHealthResultV36.cycleRecorded,
      );
      expect(
        c.recordBreathingCycle('b2'),
        SukoonMentalHealthResultV36.sessionCompleted,
      );
      expect(c.state.sessionById('b2')!.isComplete, isTrue);
      expect(
        c.recordBreathingCycle('b2'),
        SukoonMentalHealthResultV36.refusedSessionComplete,
      );
      expect(
        c.recordBreathingCycle('nope'),
        SukoonMentalHealthResultV36.refusedUnknownSession,
      );
      expect(c.acknowledgeDisclaimer(), isTrue);
      expect(c.acknowledgeDisclaimer(), isFalse);
      expect(c.state.disclaimerAcknowledged, isTrue);
    });

    test('invalid ledgers are refused at construction', () {
      expect(
        () => SukoonMentalHealthStateV36(
          checkIns: const <SukoonMoodCheckInV36>[
            SukoonMoodCheckInV36(
              id: 'a',
              daysAgo: 0,
              moodScore: 0,
              energyScore: 5,
              sleepTenths: 70,
              noteAr: 'مزاج صفر',
            ),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonMentalHealthStateV36(
          checkIns: const <SukoonMoodCheckInV36>[],
          breathingSessions: const <SukoonBreathingSessionV36>[
            SukoonBreathingSessionV36(
              id: 'b',
              labelAr: 'زيادة عن المخطط',
              inhaleSeconds: 4,
              holdSeconds: 0,
              exhaleSeconds: 4,
              holdAfterSeconds: 0,
              plannedCycles: 5,
              completedCycles: 6,
              daysAgo: 0,
            ),
          ],
        ),
        throwsArgumentError,
      );
    });
  });

  group('habits state (targets, streaks, completion, reminders)', () {
    test('sample: today and overall completion in exact permille', () {
      final SukoonHabitsStateV36 s = sukoonHabitsSampleV36();
      expect(s.habitCount, 5);
      expect(s.windowDays, 28);
      expect(s.doneTodayCount, 4);
      expect(s.remainingTodayCount, 1);
      expect(s.todayPermille, 800);
      expect(s.totalCompletions, 76);
      expect(s.totalExpected, 104);
      expect(s.overallCompletionPermille, 730);
      expect(s.bestCurrentStreak, 7);
      expect(s.longestStreakHabit!.id, 'reading');
    });

    test('per-habit streaks and completion permille', () {
      final SukoonHabitsStateV36 s = sukoonHabitsSampleV36();
      final SukoonHabitV36 reading = s.habitById('reading')!;
      expect(reading.currentStreak, 7);
      expect(reading.longestStreak, 7);
      expect(reading.completionsInWindow(28), 23);
      expect(reading.expectedInWindow(28), 28);
      expect(reading.completionPermille(28), 821);
      final SukoonHabitV36 writing = s.habitById('writing')!;
      expect(writing.doneToday, isFalse);
      expect(writing.currentStreak, 1);
      expect(writing.completionPermille(28), 750);
      expect(s.habitById('water')!.completionPermille(28), 571);
      expect(s.habitById('walking')!.completionPermille(28), 800);
      expect(s.habitById('exercise')!.completionPermille(28), 750);
    });

    test('next reminder derived from the declared minute', () {
      final SukoonHabitsStateV36 s = sukoonHabitsSampleV36();
      expect(s.nowMinuteOfDay, 480);
      expect(s.remindersEnabledCount, 4);
      expect(s.nextReminderHabit!.id, 'water');
      expect(s.minutesUntilNextReminder, 60);
      expect(s.nextReminderIsTomorrow, isFalse);
      final SukoonHabitsStateV36 late = s.copyWith(nowMinuteOfDay: 1300);
      expect(late.nextReminderHabit!.id, 'walking');
      expect(late.minutesUntilNextReminder, 590);
      expect(late.nextReminderIsTomorrow, isTrue);
    });

    test('controller: toggle today, reminders, refusals named', () {
      final SukoonHabitsControllerV36 c = SukoonHabitsControllerV36();
      addTearDown(c.dispose);
      expect(c.toggleToday('writing'), SukoonHabitResultV36.markedDone);
      expect(c.state.doneTodayCount, 5);
      expect(c.state.todayPermille, 1000);
      expect(c.state.habitById('writing')!.currentStreak, 2);
      expect(c.toggleToday('writing'), SukoonHabitResultV36.unmarked);
      expect(c.state.doneTodayCount, 4);
      expect(c.markDone('reading'), SukoonHabitResultV36.refusedAlreadyDone);
      expect(c.unmarkDone('writing'), SukoonHabitResultV36.refusedNotDone);
      expect(c.markDone('nope'), SukoonHabitResultV36.refusedUnknownHabit);
      expect(
        c.markDone('writing', daysAgo: 28),
        SukoonHabitResultV36.refusedInvalidDay,
      );
      expect(
        c.setReminderEnabled('writing', true),
        SukoonHabitResultV36.reminderOn,
      );
      expect(c.state.remindersEnabledCount, 5);
      expect(
        c.setReminderMinute('writing', 1440),
        SukoonHabitResultV36.refusedInvalidMinute,
      );
      expect(
        c.setReminderMinute('writing', 500),
        SukoonHabitResultV36.reminderMoved,
      );
      // Now the next reminder is writing at 08:20, in 20 minutes.
      expect(c.state.nextReminderHabit!.id, 'writing');
      expect(c.state.minutesUntilNextReminder, 20);
      expect(c.setNowMinute(1439), isTrue);
      expect(c.setNowMinute(1440), isFalse);
    });

    test('invalid ledgers are refused at construction', () {
      expect(
        () => SukoonHabitsStateV36(
          habits: const <SukoonHabitV36>[],
          windowDays: 30,
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonHabitsStateV36(
          habits: const <SukoonHabitV36>[
            SukoonHabitV36(
              id: 'x',
              labelAr: 'هدف مستحيل',
              noteAr: 'تمن أيام في الأسبوع',
              targetPerWeek: 8,
              completedDaysAgo: <int>[],
              reminderMinuteOfDay: 480,
              reminderEnabled: true,
            ),
          ],
        ),
        throwsArgumentError,
      );
    });
  });

  group('journal state (derived words, tags, streak)', () {
    test('sample: words derived from the texts, week, streak', () {
      final SukoonJournalStateV36 s = sukoonJournalSampleV36();
      expect(s.entryCount, 8);
      expect(s.totalWords, 88);
      expect(s.averageWords, 11);
      expect(s.longestEntry!.id, 'j1');
      expect(s.longestEntry!.wordCount, 13);
      expect(s.pinnedCount, 2);
      expect(s.entriesThisWeek, 5);
      expect(s.wordsThisWeek, 56);
      expect(s.writingDayCount, 8);
      expect(s.currentStreak, 3);
      expect(s.longestStreak, 3);
      expect(s.entryById('j3')!.wordCount, 12);
      expect(s.entryById('j3')!.estimatedReadingSeconds, 5);
    });

    test('tag counts and shares summing to exactly 10000', () {
      final SukoonJournalStateV36 s = sukoonJournalSampleV36();
      expect(s.distinctTagCount, 6);
      expect(s.tagOccurrenceTotal, 12);
      expect(s.tagCounts['شغل'], 3);
      expect(s.tagCounts['تركيز'], 1);
      expect(s.topTag, 'شغل');
      expect(s.tagShareBasisPoints.values.toList(), <int>[
        2500,
        833,
        1667,
        1667,
        1667,
        1666,
      ]);
      expect(
        s.tagShareBasisPoints.values.fold<int>(0, (int a, int b) => a + b),
        10000,
      );
      expect(s.entriesWithTag('شغل'), hasLength(3));
    });

    test('controller: add, pin, tags, refusals named', () {
      final SukoonJournalControllerV36 c = SukoonJournalControllerV36();
      addTearDown(c.dispose);
      expect(
        c.addEntry(
          const SukoonJournalEntryV36(
            id: 'j1',
            titleAr: 'مكررة',
            bodyAr: 'نص مكرر المعرف',
            daysAgo: 0,
            tagsAr: <String>[],
          ),
        ),
        SukoonJournalResultV36.refusedDuplicateId,
      );
      expect(
        c.addEntry(
          const SukoonJournalEntryV36(
            id: 'j9',
            titleAr: 'فاضية',
            bodyAr: '   ',
            daysAgo: 0,
            tagsAr: <String>[],
          ),
        ),
        SukoonJournalResultV36.refusedEmptyEntry,
      );
      expect(
        c.addEntry(
          const SukoonJournalEntryV36(
            id: 'j9',
            titleAr: 'مدخلة جديدة',
            bodyAr: 'كتبت سطرين قبل ما أنام الليلة',
            daysAgo: 3,
            tagsAr: <String>['شغل'],
          ),
        ),
        SukoonJournalResultV36.added,
      );
      // Day 3 filled: streak 0-1-2-3 then gap at 4? j4 is day 4,
      // so the run continues to day 5 as well.
      expect(c.state.currentStreak, 6);
      expect(c.state.totalWords, 88 + 6);
      expect(c.setPinned('j2', true), SukoonJournalResultV36.pinned);
      expect(c.state.pinnedCount, 3);
      expect(
        c.addTag('j2', 'عيلة'),
        SukoonJournalResultV36.refusedDuplicateTag,
      );
      expect(c.addTag('j2', 'أكل'), SukoonJournalResultV36.tagAdded);
      expect(
        c.removeTag('j2', 'شغل'),
        SukoonJournalResultV36.refusedUnknownTag,
      );
      expect(c.removeTag('j2', 'أكل'), SukoonJournalResultV36.tagRemoved);
      expect(c.removeEntry('nope'), SukoonJournalResultV36.refusedUnknownEntry);
      expect(c.removeEntry('j9'), SukoonJournalResultV36.removed);
      expect(c.state.entryCount, 8);
    });

    test('invalid ledgers are refused at construction', () {
      expect(
        () => SukoonJournalStateV36(
          entries: const <SukoonJournalEntryV36>[
            SukoonJournalEntryV36(
              id: 'a',
              titleAr: 'وسم مكرر',
              bodyAr: 'نص فيه كلام',
              daysAgo: 0,
              tagsAr: <String>['شغل', 'شغل'],
            ),
          ],
        ),
        throwsArgumentError,
      );
    });
  });

  group('JSON round-trips and audit', () {
    test('all three states survive JSON exactly', () {
      final SukoonMentalHealthControllerV36 mc =
          SukoonMentalHealthControllerV36();
      addTearDown(mc.dispose);
      mc.recordBreathingCycle('b2');
      mc.acknowledgeDisclaimer();
      final SukoonMentalHealthStateV36 mental2 =
          SukoonMentalHealthStateV36.fromJson(
            jsonDecode(jsonEncode(mc.state.toJson())) as Map<String, Object?>,
          );
      expect(jsonEncode(mental2.toJson()), jsonEncode(mc.state.toJson()));
      expect(mental2.moodPermille, 650);
      expect(mental2.disclaimerAcknowledged, isTrue);

      final SukoonHabitsControllerV36 hc = SukoonHabitsControllerV36();
      addTearDown(hc.dispose);
      hc.toggleToday('writing');
      final SukoonHabitsStateV36 habits2 = SukoonHabitsStateV36.fromJson(
        jsonDecode(jsonEncode(hc.state.toJson())) as Map<String, Object?>,
      );
      expect(jsonEncode(habits2.toJson()), jsonEncode(hc.state.toJson()));
      expect(habits2.todayPermille, 1000);

      final SukoonJournalControllerV36 jc = SukoonJournalControllerV36();
      addTearDown(jc.dispose);
      jc.setPinned('j2', true);
      final SukoonJournalStateV36 journal2 = SukoonJournalStateV36.fromJson(
        jsonDecode(jsonEncode(jc.state.toJson())) as Map<String, Object?>,
      );
      expect(jsonEncode(journal2.toJson()), jsonEncode(jc.state.toJson()));
      expect(journal2.totalWords, 88);
    });

    test('auditInput passes SukoonSlopAudit for all three kits', () {
      final List<SukoonSlopAuditInput> inputs = <SukoonSlopAuditInput>[
        sukoonMentalHealthSampleV36().auditInput,
        sukoonHabitsSampleV36().auditInput,
        sukoonJournalSampleV36().auditInput,
      ];
      for (final SukoonSlopAuditInput input in inputs) {
        final SukoonSlopAuditResult result = SukoonSlopAudit.check(input);
        expect(result.passed, isTrue, reason: result.summaryAr);
        expect(result.totalPoints, lessThanOrEqualTo(5));
        for (final String line in input.copyLines) {
          expect(SukoonSlopAudit.containsEmoji(line), isFalse, reason: line);
        }
      }
    });
  });

  group('interactive widgets (tap updates state, light + dark)', () {
    Future<void> scrollTo(WidgetTester tester, Finder finder) async {
      for (int i = 0; i < 24 && finder.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -520));
        await tester.pumpAndSettle();
      }
      expect(finder, findsWidgets);
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
    }

    testWidgets('mental health: breathing cycle and disclaimer', (
      WidgetTester tester,
    ) async {
      final SukoonMentalHealthControllerV36 c =
          SukoonMentalHealthControllerV36();
      addTearDown(c.dispose);
      final List<String> events = <String>[];
      await tester.pumpWidget(
        _host(SukoonMentalHealthKitV36(controller: c, onEventAr: events.add)),
      );
      expect(find.textContaining('متوسط المزاج'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v36-breath-cycle-b2')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v36-breath-cycle-b2')),
      );
      await tester.pumpAndSettle();
      expect(c.state.sessionById('b2')!.completedCycles, 8);
      await scrollTo(tester, find.textContaining('مش رعاية طبية'));
      expect(find.textContaining('مش رعاية طبية'), findsWidgets);
      await scrollTo(tester, find.textContaining('قرأت التنبيه'));
      await tester.tap(find.textContaining('قرأت التنبيه'));
      await tester.pumpAndSettle();
      expect(c.state.disclaimerAcknowledged, isTrue);
      expect(events, isNotEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('habits dark: mark today and flip reminder', (
      WidgetTester tester,
    ) async {
      final SukoonHabitsControllerV36 c = SukoonHabitsControllerV36();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _host(SukoonHabitsKitV36(controller: c, dark: true)),
      );
      expect(find.textContaining('عادات اتعملت النهارده'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v36-habit-toggle-writing')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v36-habit-toggle-writing')),
      );
      await tester.pumpAndSettle();
      expect(c.state.doneTodayCount, 5);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v36-habit-reminder-writing')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v36-habit-reminder-writing')),
      );
      await tester.pumpAndSettle();
      expect(c.state.remindersEnabledCount, 5);
      expect(tester.takeException(), isNull);
    });

    testWidgets('journal: pin an entry and add the sample entry', (
      WidgetTester tester,
    ) async {
      final SukoonJournalControllerV36 c = SukoonJournalControllerV36();
      addTearDown(c.dispose);
      await tester.pumpWidget(_host(SukoonJournalKitV36(controller: c)));
      expect(find.textContaining('مدخلات و'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v36-journal-pin-j2')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v36-journal-pin-j2')),
      );
      await tester.pumpAndSettle();
      expect(c.state.pinnedCount, 3);
      await scrollTo(tester, find.textContaining('اكتب مدخلة تجريبية'));
      await tester.tap(find.textContaining('اكتب مدخلة تجريبية'));
      await tester.pumpAndSettle();
      expect(c.state.entryCount, 9);
      expect(tester.takeException(), isNull);
    });

    testWidgets('all three kits render dark without overflow', (
      WidgetTester tester,
    ) async {
      for (final Widget kit in <Widget>[
        const SukoonMentalHealthKitV36(dark: true),
        const SukoonHabitsKitV36(dark: true),
        const SukoonJournalKitV36(dark: true),
      ]) {
        await tester.pumpWidget(_host(kit));
        await tester.pumpAndSettle();
        expect(find.byType(ListView), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('template catalogue', () {
    test('mental-health + habits + journal, pinned v36 ref, honest kits', () {
      expect(SukoonAppTemplateV36.values, hasLength(3));
      expect(
        SukoonAppTemplateV36.byId('mental-health'),
        SukoonAppTemplateV36.mentalHealth,
      );
      expect(SukoonAppTemplateV36.byId('habits'), SukoonAppTemplateV36.habits);
      expect(
        SukoonAppTemplateV36.byId('journal'),
        SukoonAppTemplateV36.journal,
      );
      expect(SukoonAppTemplateV36.byId('finance'), isNull);
      expect(sukoonTemplatesV36GitRef, 'v36.0.0');
      expect(sukoonTemplatesV36Version, '36.0.0');
      // No v26 glass kit honestly matches these domains.
      for (final SukoonAppTemplateV36 t in SukoonAppTemplateV36.values) {
        expect(t.kit, isNull, reason: t.id);
        expect(t.kitId, t.id, reason: t.id);
        expect(t.mediaSession, isFalse, reason: t.id);
        expect(t.screenFiles, hasLength(3), reason: t.id);
        expect(t.screenClasses, hasLength(3), reason: t.id);
        expect(t.recipe.kits, isEmpty, reason: t.id);
      }
      expect(SukoonAppTemplateV36.mentalHealth.appNameAr, 'سكون صحة نفسية');
      expect(SukoonAppTemplateV36.habits.appNameAr, 'سكون عادات');
      expect(SukoonAppTemplateV36.journal.appNameAr, 'سكون يوميات');
    });
  });

  group('eighteen-kit map registry', () {
    test('18 kits, 18 templates, coverage stated exactly', () {
      expect(SukoonKitMapV36.entries, hasLength(18));
      expect(SukoonKitMapV36.totalKits, 18);
      expect(SukoonKitMapV36.templatedKits, 18);
      expect(SukoonKitMapV36.missingTemplates, isEmpty);
      expect(SukoonKitMapV36.isComplete, isTrue);
      expect(SukoonKitMapV36.coveragePermille, 1000);
      expect(SukoonKitMapV36.coverageLabel, '18/18');
      expect(SukoonKitMapV36.previousCoverageLabel, '15/15');
      expect(SukoonKitMapV36.earlierCoverageLabel, '12/12');
      expect(SukoonKitMapV36.summaryAr, contains('18/18'));
      expect(SukoonKitMapV36.summaryAr, contains('15/15'));
      final Set<String> kitIds = SukoonKitMapV36.entries
          .map((SukoonKitMapEntryV36 e) => e.kitId)
          .toSet();
      expect(kitIds, hasLength(18));
      final Map<String, Object?> json = SukoonKitMapV36.toJson();
      expect(json['coverage'], '18/18');
      expect(json['previousCoverage'], '15/15');
      expect(json['earlierCoverage'], '12/12');
      expect(json['isComplete'], isTrue);
      expect(json['entries'], hasLength(18));
    });

    test('first fifteen rows reuse the v35 registry exactly', () {
      for (int i = 0; i < SukoonKitMapV35.entries.length; i++) {
        final SukoonKitMapEntryV35 old = SukoonKitMapV35.entries[i];
        final SukoonKitMapEntryV36 row = SukoonKitMapV36.entries[i];
        expect(row.kitId, old.kitId, reason: old.kitId);
        expect(row.labelAr, old.labelAr, reason: old.kitId);
        expect(row.kitVersion, old.kitVersion, reason: old.kitId);
        expect(row.templateId, old.templateId, reason: old.kitId);
        expect(row.templateVersion, old.templateVersion, reason: old.kitId);
        expect(row.addedInV36, isFalse, reason: old.kitId);
      }
    });

    test('the three v36 kits arrive with their templates', () {
      for (final String kitId in <String>[
        'mental-health',
        'habits',
        'journal',
      ]) {
        final SukoonKitMapEntryV36 entry = SukoonKitMapV36.byKitId(kitId)!;
        expect(entry.kitVersion, '36.0.0', reason: kitId);
        expect(entry.templateId, kitId, reason: kitId);
        expect(entry.templateVersion, '36.0.0', reason: kitId);
        expect(entry.addedInV36, isTrue, reason: kitId);
        expect(entry.hasTemplate, isTrue, reason: kitId);
      }
      expect(SukoonKitMapV36.byKitId('wallet'), isNull);
      expect(
        SukoonKitMapV36.entries
            .where((SukoonKitMapEntryV36 e) => e.addedInV36)
            .length,
        3,
      );
    });

    test('every registry template id exists in its real catalogue', () {
      // Cross-check against the shipped catalogues, not just
      // the registry's own claims (v30–v36).
      final Set<String> shippedTemplateIds = <String>{
        for (final SukoonAppTemplateV30 t in SukoonAppTemplateV30.values) t.id,
        for (final SukoonAppTemplateV31 t in SukoonAppTemplateV31.values) t.id,
        for (final SukoonAppTemplateV32 t in SukoonAppTemplateV32.values) t.id,
        for (final SukoonAppTemplateV33 t in SukoonAppTemplateV33.values) t.id,
        for (final SukoonAppTemplateV34 t in SukoonAppTemplateV34.values) t.id,
        for (final SukoonAppTemplateV35 t in SukoonAppTemplateV35.values) t.id,
        for (final SukoonAppTemplateV36 t in SukoonAppTemplateV36.values) t.id,
      };
      for (final SukoonKitMapEntryV36 e in SukoonKitMapV36.entries) {
        expect(
          shippedTemplateIds,
          contains(e.templateId),
          reason: '${e.kitId} -> ${e.templateId}',
        );
      }
      expect(
        shippedTemplateIds,
        containsAll(<String>[
          'education',
          'health',
          'travel',
          'food',
          'social',
          'commerce',
          'media',
          'news',
          'sports',
          'real-estate',
          'finance',
          'productivity',
          'local-ai',
          'privacy',
          'offline',
          'mental-health',
          'habits',
          'journal',
        ]),
      );
    });
  });

  group('generated file sets', () {
    for (final SukoonAppTemplateV36 template in SukoonAppTemplateV36.values) {
      test('${template.id}: complete runnable project, 22 files', () {
        final SukoonTemplateProjectV36 project = SukoonTemplatesV36.generate(
          template,
        );
        final List<String> required = <String>[
          'pubspec.yaml',
          'analysis_options.yaml',
          '.gitignore',
          'lib/main.dart',
          template.domainFile,
          ...template.screenFiles,
          'test/widget_test.dart',
          'test/domain_test.dart',
          'android/AndroidManifest.sukoon-patch.xml',
          'ios/Info.plist.sukoon-patch.xml',
          'sukoon/icon_spec.json',
          'sukoon/recipe.json',
          'sukoon/template.json',
          'README.md',
        ];
        for (final String path in required) {
          expect(project.textFiles, contains(path), reason: path);
          expect(project.textFiles[path], isNotEmpty, reason: path);
        }
        // 16 text + 6 PNG icons = 22 files.
        expect(project.textFiles, hasLength(16));
        expect(project.iconPngs, hasLength(6));
        expect(project.fileCount, 22);
        expect(project.iconPngs.keys, contains('store/icon-512.png'));
        for (final Uint8List png in project.iconPngs.values) {
          expect(png.sublist(0, 8), <int>[137, 80, 78, 71, 13, 10, 26, 10]);
        }
        // Pubspec pinned to the exact v36 ref, no stale refs.
        final String pubspec = project.textFiles['pubspec.yaml']!;
        expect(pubspec, contains('ref: v36.0.0'));
        expect(pubspec, isNot(contains('v26.0.0')));
        expect(pubspec, isNot(contains('v35.0.0')));
        expect(pubspec, contains('name: ${project.spec.dartPackageName}'));
        // Arabic README: permissions, privacy, smoke honesty.
        final String readme = project.textFiles['README.md']!;
        expect(readme, contains('الأذونات وليه'));
        expect(readme, contains('سياسة الخصوصية'));
        expect(readme, contains('v36.0.0'));
        expect(readme, contains('18/18'));
        expect(readme, contains('15/15'));
        expect(readme, contains('12/12'));
        expect(readme, contains('flutter build apk --debug'));
        // Template metadata agrees with the pin and the map.
        final Map<String, Object?> meta = jsonDecode(
          project.textFiles['sukoon/template.json']!,
        ) as Map<String, Object?>;
        expect(meta['template'], template.id);
        expect(meta['kitId'], template.kitId);
        expect(meta['sukoonVersion'], '36.0.0');
        expect(meta['sukoonGitRef'], 'v36.0.0');
        expect(meta['domainFile'], template.domainFile);
        expect(meta['kitMapCoverage'], '18/18');
        expect(meta['previousKitMapCoverage'], '15/15');
        expect(meta['earlierKitMapCoverage'], '12/12');
        expect(project.summaryAr, contains('22 ملف'));
        expect(project.summaryAr, contains('18/18'));
      });

      test('${template.id}: generated code uses real Sukoon APIs', () {
        final SukoonTemplateProjectV36 project = SukoonTemplatesV36.generate(
          template,
        );
        final String main = project.textFiles['lib/main.dart']!;
        expect(main, contains("import 'package:sukoon_ui/sukoon_ui.dart';"));
        expect(main, contains('void main()'));
        expect(main, contains('SukoonApp('));
        expect(main, contains('preset: SukoonPreset.sukoon'));
        expect(main, contains('island: true'));
        for (int i = 0; i < 3; i++) {
          expect(main, contains('${template.screenClasses[i]}()'));
          final String screen = project.textFiles[template.screenFiles[i]]!;
          expect(screen, contains('SukoonEditorialHeader('));
          expect(screen, contains('SukoonSpecimenRow('));
          expect(
            screen,
            contains(
              "import '../domain/${template.domainFile.split('/').last}';",
            ),
          );
          expect(screen, contains('تجريبية'));
        }
        final String allDart = project.textFiles.entries
            .where((MapEntry<String, String> e) => e.key.endsWith('.dart'))
            .map((MapEntry<String, String> e) => e.value)
            .join('\n');
        expect(allDart, isNot(contains('letterSpacing')));
        expect(allDart, isNot(contains('ShaderMask')));
        expect(allDart, isNot(contains('LinearGradient')));
        expect(allDart, contains('height: 1.8'));
        // No stale version stamps anywhere in generated text.
        final String allText = project.textFiles.values.join('\n');
        expect(allText, isNot(contains('v35.0.0')));
        expect(allText, isNot(contains('v34.0.0')));
        expect(allText, isNot(contains('v26.0.0')));
      });

      test('${template.id}: deterministic files and ZIP bytes', () {
        final SukoonTemplateProjectV36 a = SukoonTemplatesV36.generate(
          template,
        );
        final SukoonTemplateProjectV36 b = SukoonTemplatesV36.generate(
          template,
        );
        expect(a.textFiles, b.textFiles);
        expect(a.zipBytes, b.zipBytes);
        expect(a.zipFileName, endsWith('-sukoon-v36.zip'));
      });

      test('${template.id}: ZIP round-trips with CRC verification', () {
        final SukoonTemplateProjectV36 project = SukoonTemplatesV36.generate(
          template,
        );
        expect(project.zipBytes.sublist(0, 4), <int>[0x50, 0x4B, 0x03, 0x04]);
        final SukoonZipVerifyReport verify = SukoonDeflateZipReader.verify(
          project.zipBytes,
        );
        expect(verify.ok, isTrue, reason: verify.summaryAr);
        expect(verify.entryCount, project.fileCount);
        expect(verify.deflatedCount, greaterThan(0));
        final Map<String, Uint8List>? back = SukoonDeflateZipReader.read(
          project.zipBytes,
        );
        expect(back, isNotNull);
        final String root = project.spec.dartPackageName;
        expect(
          utf8.decode(back!['$root/pubspec.yaml']!),
          project.textFiles['pubspec.yaml'],
        );
        expect(
          utf8.decode(back['$root/${template.domainFile}']!),
          project.textFiles[template.domainFile],
        );
        expect(
          back['$root/store/icon-512.png'],
          project.iconPngs['store/icon-512.png'],
        );
        final Uint8List broken = Uint8List.fromList(project.zipBytes);
        broken[broken.length ~/ 2] ^= 0xFF;
        expect(SukoonDeflateZipReader.verify(broken).ok, isFalse);
      });
    }

    test('custom spec renames the app, template keeps its screens', () {
      final SukoonTemplateProjectV36 project =
          SukoonTemplatesV36.generateHabits(
            spec: const SukoonProjectRecipeSpec(
              appNameAr: 'عادات الحي',
              appNameEn: 'Home Habits',
              packageId: 'com.example.habits',
              kits: <SukoonProjectKit>[],
            ),
          );
      expect(project.textFiles['lib/main.dart'], contains('عادات الحي'));
      expect(project.zipFileName, contains('home_habits'));
      expect(project.fileCount, 22);
    });
  });

  group('exact math in generated domain code', () {
    test('mental health: mood permille, band shares, disclaimer', () {
      final SukoonTemplateProjectV36 project =
          SukoonTemplatesV36.generateMentalHealth();
      final String domain =
          project.textFiles['lib/domain/mental_health_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('crisisDisclaimerAr'));
      expect(domain, contains('moodPermille'));
      expect(domain, contains('مش رعاية طبية'));
      expect(domain, contains('تجريبية'));
      // The generated tests pin the exact arithmetic.
      expect(domainTest, contains('650'));
      expect(domainTest, contains('[0, 5000, 4000, 1000]'));
      expect(domainTest, contains('458'));
      expect(domainTest, contains('398'));
      expect(domainTest, contains('مش تشخيص'));
    });

    test('habits: completion permille, streaks, next reminder', () {
      final SukoonTemplateProjectV36 project =
          SukoonTemplatesV36.generateHabits();
      final String domain = project.textFiles['lib/domain/habits_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('completionPermille'));
      expect(domain, contains('currentStreak'));
      expect(domain, contains('minutesUntilNextReminder'));
      expect(domain, contains('تجريبية'));
      expect(domainTest, contains('730'));
      expect(domainTest, contains('821'));
      expect(domainTest, contains('590'));
    });

    test('journal: derived words, tag shares sum 10000', () {
      final SukoonTemplateProjectV36 project =
          SukoonTemplatesV36.generateJournal();
      final String domain =
          project.textFiles['lib/domain/journal_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('wordCount'));
      expect(domain, contains('tagShareBasisPoints'));
      expect(domain, contains('10000'));
      expect(domain, contains('تجريبية'));
      expect(domainTest, contains('88'));
      expect(domainTest, contains('[2500, 833, 1667, 1667, 1667, 1666]'));
    });
  });

  group('pre-publish check v36', () {
    test('clean templates pass with a high score', () {
      for (final SukoonTemplateProjectV36 project
          in SukoonTemplatesV36.generateAll()) {
        final SukoonPrePublishReportV36 report = project.prePublish();
        expect(
          report.readyToPublish,
          isTrue,
          reason:
              '${project.template.id}: '
              '${report.findings.map((SukoonPublishFinding f) => f.titleAr).join('؛ ')}',
        );
        expect(report.errors, 0);
        expect(report.score, greaterThanOrEqualTo(95));
        expect(report.antiSlopFindings, isEmpty);
        expect(report.extraFindings, isEmpty);
        expect(report.summaryAr, contains('${report.score}/100'));
        final Map<String, Object?> json = report.toJson();
        expect(json['checkVersion'], '36.0.0');
        expect(json['kitMapCoverage'], '18/18');
        expect(json['previousKitMapCoverage'], '15/15');
        expect(json['score'], report.score);
      }
    });

    test('planted secrets are caught through the inherited layers', () {
      final SukoonTemplateProjectV36 project =
          SukoonTemplatesV36.generateMentalHealth();
      final Map<String, String> dirty = <String, String>{
        ...project.textFiles,
        'lib/config.dart': "const String apiKey = 'abcd1234efgh5678';\n",
      };
      final SukoonPrePublishReportV36 report =
          SukoonPrePublishCheckV36.checkFiles(
            dirty,
            binaryPaths: project.iconPngs.keys,
          );
      expect(report.readyToPublish, isFalse);
      expect(report.errors, greaterThanOrEqualTo(1));
      expect(
        report.findings.any(
          (SukoonPublishFinding f) => f.id.startsWith('secret-scan'),
        ),
        isTrue,
      );
    });

    test('v36 layer: stale v35 ref, vague domains, undeclared map', () {
      final SukoonTemplateProjectV36 mental =
          SukoonTemplatesV36.generateMentalHealth();
      final Map<String, String> stale = <String, String>{
        ...mental.textFiles,
        'README.md': '${mental.textFiles['README.md']}\nمثبتة على v35.0.0\n',
      };
      final SukoonPrePublishReportV36 staleReport =
          SukoonPrePublishCheckV36.checkFiles(
            stale,
            binaryPaths: mental.iconPngs.keys,
          );
      expect(
        staleReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'stale-ref-v36',
        ),
        isTrue,
      );

      final Map<String, String> vagueMental = <String, String>{
        ...mental.textFiles,
        'lib/domain/mental_health_domain.dart':
            '// دومين مزاج من غير تنبيه\n'
            'class Mood { const Mood(); }\n',
      };
      final SukoonPrePublishReportV36 vagueMentalReport =
          SukoonPrePublishCheckV36.checkFiles(
            vagueMental,
            binaryPaths: mental.iconPngs.keys,
          );
      expect(
        vagueMentalReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'mental-health-disclaimer-v36',
        ),
        isTrue,
      );

      final SukoonTemplateProjectV36 habits =
          SukoonTemplatesV36.generateHabits();
      final Map<String, String> vagueHabits = <String, String>{
        ...habits.textFiles,
        'lib/domain/habits_domain.dart':
            '// دومين عادات من غير إتمام ولا سلاسل\n'
            'class Habit { const Habit(); }\n',
      };
      final SukoonPrePublishReportV36 vagueHabitsReport =
          SukoonPrePublishCheckV36.checkFiles(
            vagueHabits,
            binaryPaths: habits.iconPngs.keys,
          );
      expect(
        vagueHabitsReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'habits-completion-v36',
        ),
        isTrue,
      );

      final SukoonTemplateProjectV36 journal =
          SukoonTemplatesV36.generateJournal();
      final Map<String, String> vagueJournal = <String, String>{
        ...journal.textFiles,
        'lib/domain/journal_domain.dart':
            '// دومين يوميات من غير عدّ ولا حصص\n'
            'class Entry { const Entry(); }\n',
      };
      final SukoonPrePublishReportV36 vagueJournalReport =
          SukoonPrePublishCheckV36.checkFiles(
            vagueJournal,
            binaryPaths: journal.iconPngs.keys,
          );
      expect(
        vagueJournalReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'journal-exact-v36',
        ),
        isTrue,
      );

      final Map<String, String> undeclared = <String, String>{
        ...mental.textFiles,
        'sukoon/template.json': mental.textFiles['sukoon/template.json']!
            .replaceAll('18/18', '15/18'),
      };
      final SukoonPrePublishReportV36 undeclaredReport =
          SukoonPrePublishCheckV36.checkFiles(
            undeclared,
            binaryPaths: mental.iconPngs.keys,
          );
      expect(
        undeclaredReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'kit-map-v36',
        ),
        isTrue,
      );
    });

    test('moving ref is caught', () {
      final SukoonTemplateProjectV36 project =
          SukoonTemplatesV36.generateJournal();
      final Map<String, String> unpinned = <String, String>{
        ...project.textFiles,
        'pubspec.yaml': project.textFiles['pubspec.yaml']!.replaceAll(
          'ref: v36.0.0',
          'ref: main',
        ),
      };
      final SukoonPrePublishReportV36 report =
          SukoonPrePublishCheckV36.checkFiles(
            unpinned,
            binaryPaths: project.iconPngs.keys,
          );
      expect(report.readyToPublish, isFalse);
      expect(
        report.findings.any(
          (SukoonPublishFinding f) => f.id.startsWith('unpinned-ref'),
        ),
        isTrue,
      );
    });
  });

  group('APK smoke plan / result model', () {
    test('plan has the six stages with exact commands', () {
      final SukoonTemplateProjectV36 project =
          SukoonTemplatesV36.generateMentalHealth();
      final SukoonApkSmokePlanV36 plan = project.smokePlan;
      expect(plan.steps, hasLength(6));
      expect(
        plan.steps.map((SukoonApkSmokeStepV36 s) => s.stage).toList(),
        SukoonApkSmokeStageV36.values,
      );
      expect(plan.steps.last.command, 'flutter build apk --debug');
      expect(
        plan.steps[1].command,
        contains('--project-name sukoon_mental_health'),
      );
      expect(plan.summaryAr, contains('مش إثبات'));
    });

    test('not-run and blocked results never claim a built APK', () {
      final SukoonApkSmokePlanV36 plan =
          SukoonTemplatesV36.generateHabits().smokePlan;
      final SukoonApkSmokeResultV36 notRun = SukoonApkSmokeResultV36.notRun(
        plan,
      );
      expect(notRun.apkBuilt, isFalse);
      expect(notRun.summaryAr, contains('مفيش APK مبني'));

      final List<SukoonApkSmokeStepV36> steps = <SukoonApkSmokeStepV36>[
        for (final SukoonApkSmokeStepV36 s in plan.steps)
          switch (s.stage) {
            SukoonApkSmokeStageV36.buildApk => s.copyWith(
              status: SukoonApkSmokeStatusV36.blocked,
              exitCode: 1,
              detailAr: 'Gradle: Connection refused (sandbox)',
            ),
            SukoonApkSmokeStageV36.analyze || SukoonApkSmokeStageV36.test =>
              s.copyWith(status: SukoonApkSmokeStatusV36.passed, exitCode: 0),
            _ => s.copyWith(status: SukoonApkSmokeStatusV36.passed),
          },
      ];
      final SukoonApkSmokeResultV36 blocked = SukoonApkSmokeResultV36(
        templateId: plan.templateId,
        steps: steps,
      );
      expect(blocked.apkBuilt, isFalse);
      expect(blocked.analyzePassed, isTrue);
      expect(blocked.testsPassed, isTrue);
      expect(blocked.summaryAr, contains('اتحجب'));
      expect(blocked.summaryAr, contains('Connection refused'));
      expect(blocked.toJson()['apkBuilt'], isFalse);
    });

    test('apkBuilt only when the build step passed', () {
      final SukoonApkSmokePlanV36 plan =
          SukoonTemplatesV36.generateJournal().smokePlan;
      final SukoonApkSmokeResultV36 done = SukoonApkSmokeResultV36(
        templateId: plan.templateId,
        steps: <SukoonApkSmokeStepV36>[
          for (final SukoonApkSmokeStepV36 s in plan.steps)
            s.copyWith(status: SukoonApkSmokeStatusV36.passed, exitCode: 0),
        ],
      );
      expect(done.apkBuilt, isTrue);
      expect(done.summaryAr, contains('اتبنى فعلًا'));
    });
  });

  group('ledger cards', () {
    testWidgets('templates card lists three templates with scores', (
      WidgetTester tester,
    ) async {
      final List<SukoonTemplateProjectV36> projects =
          SukoonTemplatesV36.generateAll();
      SukoonAppTemplateV36? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SukoonTemplatesCardV36(
            projects: projects,
            onTemplateTap: (SukoonAppTemplateV36 t) => tapped = t,
          ),
        ),
      );
      expect(find.textContaining('تطبيق صحة نفسية'), findsOneWidget);
      expect(find.textContaining('تطبيق عادات'), findsOneWidget);
      expect(find.textContaining('تطبيق يوميات'), findsOneWidget);
      expect(find.textContaining('18/18'), findsWidgets);
      expect(find.textContaining('/100'), findsNWidgets(3));
      await tester.tap(find.textContaining('تطبيق عادات'));
      expect(tapped, SukoonAppTemplateV36.habits);
      expect(tester.takeException(), isNull);
    });

    testWidgets('kit map card lists all eighteen kits as templated', (
      WidgetTester tester,
    ) async {
      SukoonKitMapEntryV36? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            child: SukoonKitMapCardV36(
              dark: true,
              onEntryTap: (SukoonKitMapEntryV36 e) => tapped = e,
            ),
          ),
        ),
      );
      expect(find.textContaining('خريطة الكيتس 18/18'), findsOneWidget);
      expect(find.text('قالب كامل'), findsNWidgets(18));
      expect(find.text('ناقص'), findsNothing);
      expect(find.textContaining('جديد في v36'), findsNWidgets(3));
      await tester.ensureVisible(find.text('العادات'));
      await tester.tap(find.text('العادات'));
      expect(tapped?.kitId, 'habits');
      expect(tester.takeException(), isNull);
    });
  });
}
