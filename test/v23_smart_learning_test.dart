// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v23 part A — smart learning notifications + morning summary.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v23/sukoon_smart_learning_v23.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 26, 9);

  SukoonNotificationLearner learner() =>
      SukoonNotificationLearner(clock: () => now);

  void feed(
    SukoonNotificationLearner l, {
    required String appId,
    required String channelId,
    String? appName,
    String? channelName,
    int opens = 0,
    int dismisses = 0,
    int snoozes = 0,
    int hour = 12,
    int importance = 1,
    int daysAgo = 0,
  }) {
    DateTime at(int i) => DateTime(2026, 12, 26 - daysAgo, hour, i % 60);
    for (int i = 0; i < opens; i++) {
      l.recordOpen(
        appId: appId,
        channelId: channelId,
        appName: appName,
        channelName: channelName,
        importance: importance,
        at: at(i),
      );
    }
    for (int i = 0; i < dismisses; i++) {
      l.recordDismiss(
        appId: appId,
        channelId: channelId,
        appName: appName,
        channelName: channelName,
        importance: importance,
        at: at(i),
      );
    }
    for (int i = 0; i < snoozes; i++) {
      l.recordSnooze(
        appId: appId,
        channelId: channelId,
        appName: appName,
        channelName: channelName,
        importance: importance,
        at: at(i),
      );
    }
  }

  group('SukoonNotificationLearner scoring', () {
    test('unknown channel is neutral', () {
      expect(learner().channelScore('a', 'c'), 0.5);
    });

    test('opens raise the score, dismisses lower it', () {
      final SukoonNotificationLearner l = learner();
      feed(l, appId: 'chat', channelId: 'family', opens: 18, dismisses: 2);
      feed(l, appId: 'shop', channelId: 'offers', opens: 1, dismisses: 19);
      expect(l.channelScore('chat', 'family'), greaterThan(0.8));
      expect(l.channelScore('shop', 'offers'), lessThan(0.2));
      expect(l.appScore('chat'), greaterThan(l.appScore('shop')));
    });

    test('snooze is a mild positive, between open and dismiss', () {
      final SukoonNotificationLearner opened = learner();
      feed(opened, appId: 'a', channelId: 'c', opens: 10);
      final SukoonNotificationLearner snoozed = learner();
      feed(snoozed, appId: 'a', channelId: 'c', snoozes: 10);
      final SukoonNotificationLearner dismissed = learner();
      feed(dismissed, appId: 'a', channelId: 'c', dismisses: 10);
      expect(
        snoozed.channelScore('a', 'c'),
        lessThan(opened.channelScore('a', 'c')),
      );
      expect(
        snoozed.channelScore('a', 'c'),
        greaterThan(dismissed.channelScore('a', 'c')),
      );
    });

    test('decay: old dismisses fade behind recent opens', () {
      final SukoonNotificationLearner l = learner();
      // A month of ignoring, then a week of welcoming.
      feed(l, appId: 'a', channelId: 'c', dismisses: 20, daysAgo: 42);
      feed(l, appId: 'a', channelId: 'c', opens: 10, daysAgo: 1);
      expect(l.channelScore('a', 'c'), greaterThan(0.6));
      // Half-life weight is exactly one half at 14 days.
      expect(
        l.decayWeight(now.subtract(const Duration(days: 14)), now: now),
        closeTo(0.5, 0.001),
      );
      expect(l.decayWeight(now, now: now), 1);
    });

    test('hour learning separates day welcome from night rejection', () {
      final SukoonNotificationLearner l = learner();
      feed(l, appId: 'a', channelId: 'c', opens: 12, hour: 10);
      feed(l, appId: 'a', channelId: 'c', dismisses: 12, hour: 23);
      expect(l.hourScore(10), greaterThan(0.75));
      expect(l.hourScore(23), lessThan(0.25));
      expect(l.channelHourScore('a', 'c', 23), lessThan(0.25));
      expect(l.hourlyProfile(appId: 'a', channelId: 'c'), hasLength(24));
    });

    test('stats carry raw + weighted evidence and Arabic summary', () {
      final SukoonNotificationLearner l = learner();
      feed(
        l,
        appId: 'shop',
        channelId: 'offers',
        appName: 'المتجر',
        channelName: 'العروض',
        opens: 2,
        dismisses: 8,
        hour: 23,
      );
      final SukoonChannelStats s = l.statsFor('shop', 'offers');
      expect(s.rawTotal, 10);
      expect(s.nightRawTotal, 10);
      expect(s.nightDismissRate, 0.8);
      expect(s.summaryAr, contains('العروض'));
      expect(l.allChannelStats(), hasLength(1));
    });

    test('prune drops ancient evidence', () {
      final SukoonNotificationLearner l = learner();
      feed(l, appId: 'a', channelId: 'c', opens: 3, daysAgo: 200);
      feed(l, appId: 'a', channelId: 'c', opens: 2, daysAgo: 1);
      expect(l.prune(now: now), 3);
      expect(l.eventCount, 2);
    });
  });

  group('suggested rules', () {
    test('mute at night + bundle suggested for ignored offers', () {
      final SukoonNotificationLearner l = learner();
      feed(
        l,
        appId: 'shop',
        channelId: 'offers',
        appName: 'المتجر',
        channelName: 'العروض',
        opens: 1,
        dismisses: 11,
        hour: 23,
      );
      final List<SukoonSuggestedRule> rules = l.suggestRules();
      final Set<SukoonSuggestedRuleKind> kinds = rules
          .map((SukoonSuggestedRule r) => r.kind)
          .toSet();
      expect(kinds, contains(SukoonSuggestedRuleKind.muteAtNight));
      expect(kinds, contains(SukoonSuggestedRuleKind.bundleLowPriority));
      final SukoonSuggestedRule mute = rules.firstWhere(
        (SukoonSuggestedRule r) =>
            r.kind == SukoonSuggestedRuleKind.muteAtNight,
      );
      expect(mute.startHour, 22);
      expect(mute.endHour, 6);
      expect(mute.coversHour(23), isTrue);
      expect(mute.coversHour(3), isTrue);
      expect(mute.coversHour(12), isFalse);
      expect(mute.explanationAr, contains('العروض'));
      expect(mute.confidence, inInclusiveRange(0.5, 1));
      expect(mute.confidenceLabelAr, contains('ثقة'));
    });

    test('promote suggested for a reliably opened channel', () {
      final SukoonNotificationLearner l = learner();
      feed(
        l,
        appId: 'chat',
        channelId: 'family',
        appName: 'واتساب',
        channelName: 'العائلة',
        opens: 16,
        dismisses: 2,
        importance: 2,
      );
      final List<SukoonSuggestedRule> rules = l.suggestRules();
      expect(
        rules.map((SukoonSuggestedRule r) => r.kind),
        contains(SukoonSuggestedRuleKind.promoteImportant),
      );
    });

    test('quiet hours suggested from global night rejection', () {
      final SukoonNotificationLearner l = learner();
      feed(l, appId: 'a', channelId: 'c1', dismisses: 8, hour: 23);
      feed(l, appId: 'b', channelId: 'c2', dismisses: 8, hour: 1);
      final List<SukoonSuggestedRule> rules = l.suggestRules();
      final SukoonSuggestedRule quiet = rules.firstWhere(
        (SukoonSuggestedRule r) => r.kind == SukoonSuggestedRuleKind.quietHours,
      );
      expect(quiet.appId, isNull);
      expect(quiet.startHour, 23);
      expect(quiet.endHour, 7);
    });

    test('too little evidence suggests nothing', () {
      final SukoonNotificationLearner l = learner();
      feed(l, appId: 'a', channelId: 'c', dismisses: 3, hour: 23);
      expect(l.suggestRules(), isEmpty);
    });

    test('apply / undo lifecycle and delivery decisions', () {
      final SukoonNotificationLearner l = learner();
      feed(
        l,
        appId: 'shop',
        channelId: 'offers',
        opens: 1,
        dismisses: 11,
        hour: 23,
      );
      final SukoonSuggestedRule mute = l.suggestRules().firstWhere(
        (SukoonSuggestedRule r) =>
            r.kind == SukoonSuggestedRuleKind.muteAtNight,
      );
      // Not applied yet: night delivery is normal.
      expect(
        l.decide(appId: 'shop', channelId: 'offers', hour: 23),
        SukoonDeliveryDecision.deliver,
      );
      l.applyRule(mute);
      expect(l.isRuleApplied(mute.id), isTrue);
      expect(
        l.decide(appId: 'shop', channelId: 'offers', hour: 23),
        SukoonDeliveryDecision.mute,
      );
      // Daytime is untouched; urgent always breaks through, promoted.
      expect(
        l.decide(appId: 'shop', channelId: 'offers', hour: 12),
        SukoonDeliveryDecision.deliver,
      );
      expect(
        l.decide(appId: 'shop', channelId: 'offers', hour: 23, importance: 3),
        SukoonDeliveryDecision.promote,
      );
      // Undo: decision reverts and the rule stops being suggested.
      l.undoRule(mute.id);
      expect(l.ruleState(mute.id), SukoonRuleState.undone);
      expect(
        l.decide(appId: 'shop', channelId: 'offers', hour: 23),
        SukoonDeliveryDecision.deliver,
      );
      expect(
        l.suggestRules().map((SukoonSuggestedRule r) => r.id),
        isNot(contains(mute.id)),
      );
      expect(
        l
            .suggestRules(includeUndone: true)
            .map((SukoonSuggestedRule r) => r.id),
        contains(mute.id),
      );
      expect(l.undoRule('nope'), isNull);
    });

    test('applied bundle + promote decisions', () {
      final SukoonNotificationLearner l = learner();
      feed(l, appId: 'shop', channelId: 'offers', opens: 1, dismisses: 11);
      feed(
        l,
        appId: 'chat',
        channelId: 'family',
        opens: 16,
        dismisses: 2,
        importance: 2,
      );
      for (final SukoonSuggestedRule rule in l.suggestRules()) {
        l.applyRule(rule);
      }
      expect(
        l.decide(appId: 'shop', channelId: 'offers', hour: 12),
        SukoonDeliveryDecision.bundle,
      );
      expect(
        l.decide(appId: 'chat', channelId: 'family', hour: 12, importance: 2),
        SukoonDeliveryDecision.promote,
      );
    });
  });

  group('JSON persistence', () {
    test('learner round-trips events, scores and applied rules', () async {
      final SukoonNotificationLearner l = learner();
      feed(
        l,
        appId: 'shop',
        channelId: 'offers',
        appName: 'المتجر',
        channelName: 'العروض',
        opens: 1,
        dismisses: 11,
        hour: 23,
      );
      final SukoonSuggestedRule mute = l.suggestRules().firstWhere(
        (SukoonSuggestedRule r) =>
            r.kind == SukoonSuggestedRuleKind.muteAtNight,
      );
      l.applyRule(mute);

      final SukoonInMemoryLearningStore store = SukoonInMemoryLearningStore();
      await l.persistTo(store);
      final SukoonNotificationLearner? restored =
          await SukoonNotificationLearner.restoreFrom(store, clock: () => now);
      expect(restored, isNotNull);
      expect(restored!.eventCount, l.eventCount);
      expect(
        restored.channelScore('shop', 'offers'),
        closeTo(l.channelScore('shop', 'offers'), 0.0001),
      );
      expect(restored.isRuleApplied(mute.id), isTrue);
      expect(
        restored.decide(appId: 'shop', channelId: 'offers', hour: 23),
        SukoonDeliveryDecision.mute,
      );
      // And the plain string form decodes identically.
      expect(
        SukoonNotificationLearner.decode(
          l.encode(),
          clock: () => now,
        ).eventCount,
        l.eventCount,
      );
    });
  });

  group('SukoonMorningSummary', () {
    test('demo summary assembles headline, sections and spoken text', () {
      final SukoonMorningSummary s = SukoonMorningSummary.demo(date: now);
      expect(s.greetingAr, 'صباح الخير');
      expect(s.presentSections, hasLength(5));
      expect(s.totalUnread, 5);
      expect(s.nextEvent!.titleAr, 'اجتماع الفريق');
      expect(s.topTasks.first.priority, 2);
      expect(s.headlineAr, contains('مواعيد'));
      final String spoken = s.spokenTextAr();
      expect(spoken, contains('صباح الخير'));
      expect(spoken, contains('القاهرة'));
      expect(spoken, contains('اجتماع الفريق'));
      expect(spoken, contains('أمي'));
      expect(spoken, contains('12'));
    });

    test('empty summary is calm, not broken', () {
      final SukoonMorningSummary s = SukoonMorningSummary(date: now);
      expect(s.presentSections, isEmpty);
      expect(s.headlineAr, contains('هادئ'));
      expect(s.spokenTextAr(), contains('صباح الخير'));
      expect(s.nextEvent, isNull);
    });

    test('summary JSON round-trips', () {
      final SukoonMorningSummary s = SukoonMorningSummary.demo(date: now);
      final SukoonMorningSummary back = SukoonMorningSummary.decode(s.encode());
      expect(back.weather!.cityAr, 'القاهرة');
      expect(back.calendar, hasLength(2));
      expect(back.tasks, hasLength(2));
      expect(back.messages.first.important, isTrue);
      expect(back.music!.titleAr, s.music!.titleAr);
      expect(back.heldNotifications, 12);
    });
  });

  group('voice + island adapters', () {
    test('mock voice records utterances and stops', () async {
      final SukoonMockVoiceSummaryAdapter voice =
          SukoonMockVoiceSummaryAdapter();
      await voice.speak(SukoonMorningSummary.demo(date: now).spokenTextAr());
      expect(voice.utterances, hasLength(1));
      expect(voice.lastUtterance, contains('صباح الخير'));
      expect(voice.isSpeaking, isFalse);
      await voice.stop();
      expect(voice.stopCount, 1);
    });

    test('callback voice wraps app TTS', () async {
      String? heard;
      final SukoonCallbackVoiceSummaryAdapter voice =
          SukoonCallbackVoiceSummaryAdapter(
            onSpeak: (String text, String lang) async {
              heard = '$lang:$text';
            },
          );
      await voice.speak('صباح الخير');
      expect(heard, startsWith('ar-EG:'));
      expect(voice.isSpeaking, isFalse);
    });

    test('scheduler builds a gradual expansion plan', () {
      final SukoonMorningScheduler scheduler = SukoonMorningScheduler(
        wakeHour: 7,
        wakeMinute: 30,
        leadMinutes: 10,
        clock: () => now,
      );
      final SukoonIslandExpansionPlan plan = scheduler.planFor(now);
      expect(plan.wakeAt, DateTime(2026, 12, 26, 7, 30));
      expect(
        plan.steps.map((SukoonIslandExpansionStep s) => s.stage),
        <SukoonIslandStage>[
          SukoonIslandStage.seed,
          SukoonIslandStage.pill,
          SukoonIslandStage.expanded,
          SukoonIslandStage.fullCard,
        ],
      );
      // Widths grow monotonically — gradual, never a slam.
      for (int i = 1; i < plan.steps.length; i++) {
        expect(
          plan.steps[i].widthFactor,
          greaterThan(plan.steps[i - 1].widthFactor),
        );
      }
      expect(plan.startsAt, DateTime(2026, 12, 26, 7, 20));
      expect(plan.stepAt(DateTime(2026, 12, 26, 7, 0)), isNull);
      expect(
        plan.stepAt(DateTime(2026, 12, 26, 7, 25))!.stage,
        SukoonIslandStage.seed,
      );
      expect(
        plan.stepAt(DateTime(2026, 12, 26, 7, 30))!.stage,
        SukoonIslandStage.expanded,
      );
      expect(plan.isCompleteAt(DateTime(2026, 12, 26, 7, 33)), isTrue);
      // Plan JSON round-trips.
      final SukoonIslandExpansionPlan back = SukoonIslandExpansionPlan.fromJson(
        plan.toJson(),
      );
      expect(back.steps, hasLength(4));
      expect(back.wakeAt, plan.wakeAt);
    });

    test('next wake rolls to tomorrow once the seed moment passed', () {
      final SukoonMorningScheduler scheduler = SukoonMorningScheduler(
        wakeHour: 7,
        leadMinutes: 10,
      );
      expect(
        scheduler.nextWakeAfter(DateTime(2026, 12, 26, 6, 0)),
        DateTime(2026, 12, 26, 7),
      );
      expect(
        scheduler.nextWakeAfter(DateTime(2026, 12, 26, 6, 55)),
        DateTime(2026, 12, 27, 7),
      );
      expect(scheduler.wakeLabelAr, contains('صباحًا'));
    });

    test('scheduleNext hands the plan to the island adapter', () async {
      final SukoonMockIslandScheduleAdapter island =
          SukoonMockIslandScheduleAdapter();
      final SukoonMorningScheduler scheduler = SukoonMorningScheduler(
        wakeHour: 7,
        adapter: island,
        clock: () => DateTime(2026, 12, 26, 22),
      );
      final SukoonIslandExpansionPlan plan = await scheduler.scheduleNext();
      expect(plan.wakeAt, DateTime(2026, 12, 27, 7));
      expect(island.scheduled, hasLength(1));
      await island.showStage(plan, plan.steps.first);
      expect(island.shownStages, <SukoonIslandStage>[SukoonIslandStage.seed]);
      await scheduler.cancel(plan);
      expect(island.scheduled, isEmpty);
      expect(island.cancelledIds, contains(plan.id));
    });
  });

  group('widgets', () {
    testWidgets('morning card shows sections and speaks via adapter', (
      WidgetTester tester,
    ) async {
      final SukoonMockVoiceSummaryAdapter voice =
          SukoonMockVoiceSummaryAdapter();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SukoonMorningSummaryCard(
                summary: SukoonMorningSummary.demo(date: now),
                voiceAdapter: voice,
              ),
            ),
          ),
        ),
      );
      expect(find.text('صباح الخير'), findsOneWidget);
      expect(find.text('الجو'), findsOneWidget);
      expect(find.text('مواعيدك'), findsOneWidget);
      expect(find.text('موسيقى صباحك'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.volume_up_outlined));
      await tester.pump();
      expect(voice.utterances, hasLength(1));
    });

    testWidgets('rule card applies and panel wires apply/undo', (
      WidgetTester tester,
    ) async {
      final SukoonNotificationLearner l = learner();
      feed(
        l,
        appId: 'shop',
        channelId: 'offers',
        appName: 'المتجر',
        channelName: 'العروض',
        opens: 1,
        dismisses: 11,
        hour: 23,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SukoonSmartLearningPanel(learner: l),
            ),
          ),
        ),
      );
      expect(find.text('التعلم الذكي للإشعارات'), findsOneWidget);
      expect(find.text('طبّق القاعدة'), findsWidgets);
      await tester.tap(find.text('طبّق القاعدة').first);
      await tester.pump();
      expect(l.appliedRules, isNotEmpty);
      expect(find.text('تراجع عن القاعدة'), findsWidgets);
    });
  });
}
