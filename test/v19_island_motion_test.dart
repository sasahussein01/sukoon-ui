import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v18/sukoon_island_multi_v18.dart';
import 'package:sukoon_ui/src/sukoon/v19/sukoon_glass_motion_v19.dart';
import 'package:sukoon_ui/src/sukoon/v19/sukoon_island_learning_v19.dart';

Widget _app(Widget child, {bool reduced = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduced),
  child: Directionality(
    textDirection: TextDirection.rtl,
    child: Center(child: SizedBox(width: 400, child: child)),
  ),
);

SukoonLiveActivity _activity(
  String id,
  SukoonLiveActivityKind kind, {
  SukoonActivityPriority priority = SukoonActivityPriority.normal,
  DateTime? startedAt,
  DateTime? expiresAt,
  double? progress,
}) => SukoonLiveActivity(
  id: id,
  kind: kind,
  title: 'نشاط $id',
  priority: priority,
  startedAt: startedAt,
  expiresAt: expiresAt,
  progress: progress,
);

void main() {
  final DateTime t0 = DateTime(2026, 12, 25, 18); // evening

  group('SukoonIslandUsageProfile learning + decay', () {
    test('opens/completions raise affinity, dismissals lower it', () {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        now: () => t0,
      );
      for (int i = 0; i < 6; i++) {
        p.recordOpen(SukoonLiveActivityKind.music, at: t0);
        p.recordDismiss(SukoonLiveActivityKind.flight, at: t0);
      }
      p.recordComplete(SukoonLiveActivityKind.music, at: t0);
      expect(
        p.affinityFor(SukoonLiveActivityKind.music, at: t0),
        greaterThan(0.5),
      );
      expect(
        p.affinityFor(SukoonLiveActivityKind.flight, at: t0),
        lessThan(-0.5),
      );
      expect(p.affinityFor(SukoonLiveActivityKind.timer, at: t0), 0);
      expect(p.rankedKinds(at: t0).first, SukoonLiveActivityKind.music);
      expect(p.totalInteractions, 13);
      p.dispose();
    });

    test('affinity decays toward zero with the half-life', () {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        halfLife: const Duration(days: 10),
        now: () => t0,
      );
      for (int i = 0; i < 8; i++) {
        p.recordOpen(SukoonLiveActivityKind.workout, at: t0);
      }
      final double fresh = p.affinityFor(
        SukoonLiveActivityKind.workout,
        at: t0,
      );
      final double afterOneHalfLife = p.affinityFor(
        SukoonLiveActivityKind.workout,
        at: t0.add(const Duration(days: 10)),
      );
      final double afterFour = p.affinityFor(
        SukoonLiveActivityKind.workout,
        at: t0.add(const Duration(days: 40)),
      );
      expect(afterOneHalfLife, lessThan(fresh));
      expect(afterFour, lessThan(afterOneHalfLife));
      expect(afterFour, greaterThan(0));
      expect(
        SukoonIslandKindUsage.decayFactor(
          const Duration(days: 10),
          const Duration(days: 10),
        ),
        closeTo(0.5, 1e-9),
      );
      // Materialising decay does not change the reading.
      p.decayAll(at: t0.add(const Duration(days: 10)));
      expect(
        p.affinityFor(
          SukoonLiveActivityKind.workout,
          at: t0.add(const Duration(days: 10)),
        ),
        closeTo(afterOneHalfLife, 1e-9),
      );
      p.dispose();
    });

    test('profile persists through JSON (and ignores unknown kinds)', () {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        now: () => t0,
      );
      p.recordOpen(SukoonLiveActivityKind.delivery, at: t0);
      p.recordComplete(SukoonLiveActivityKind.delivery, at: t0);
      p.recordDismiss(SukoonLiveActivityKind.music, at: t0);
      final Map<String, Object?> json =
          jsonDecode(jsonEncode(p.toJson())) as Map<String, Object?>;
      (json['usage']! as Map<String, Object?>)['futureKind'] =
          <String, Object?>{'opens': 99};
      final SukoonIslandUsageProfile restored =
          SukoonIslandUsageProfile.fromJson(json, now: () => t0);
      expect(restored.totalInteractions, 3);
      expect(
        restored.affinityFor(SukoonLiveActivityKind.delivery, at: t0),
        closeTo(p.affinityFor(SukoonLiveActivityKind.delivery, at: t0), 1e-9),
      );
      expect(restored.halfLife, const Duration(days: 14));
      p.dispose();
      restored.dispose();
    });

    test('reset forgets one kind or everything', () {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        now: () => t0,
      );
      p.recordOpen(SukoonLiveActivityKind.music, at: t0);
      p.recordOpen(SukoonLiveActivityKind.timer, at: t0);
      p.reset(SukoonLiveActivityKind.music);
      expect(p.usageFor(SukoonLiveActivityKind.music).totalInteractions, 0);
      expect(p.totalInteractions, 1);
      p.reset();
      expect(p.totalInteractions, 0);
      p.dispose();
    });
  });

  group('SukoonIslandContext + schedule windows', () {
    test('time phase derives from the clock; summary is Arabic', () {
      final SukoonIslandContext ctx = SukoonIslandContext(
        now: DateTime(2026, 12, 25, 5),
        isDriving: true,
        locationTag: SukoonIslandLocationTag.gym,
      );
      expect(ctx.resolvedTimePhase, SukoonIslandTimePhase.dawn);
      expect(ctx.summaryAr, contains('الفجر'));
      expect(ctx.summaryAr, contains('القيادة'));
      final SukoonIslandContext restored = SukoonIslandContext.fromJson(
        jsonDecode(jsonEncode(ctx.toJson())) as Map<String, Object?>,
      );
      expect(restored, ctx);
    });

    test('quiet hours wrap midnight and respect weekdays', () {
      const SukoonIslandScheduleWindow quiet =
          SukoonIslandScheduleWindow.quietHours();
      expect(quiet.contains(DateTime(2026, 12, 25, 23, 30)), isTrue);
      expect(quiet.contains(DateTime(2026, 12, 26, 3)), isTrue);
      expect(quiet.contains(DateTime(2026, 12, 25, 12)), isFalse);
      expect(quiet.contains(DateTime(2026, 12, 25, 7)), isFalse); // end excl.
      // Friday-night window: 2026-12-25 is a Friday; Sat 03:00 still counts
      // as Friday night, Sun 03:00 does not.
      const SukoonIslandScheduleWindow fridayNight =
          SukoonIslandScheduleWindow.quietHours(weekdays: <int>{5});
      expect(fridayNight.contains(DateTime(2026, 12, 25, 23, 30)), isTrue);
      expect(fridayNight.contains(DateTime(2026, 12, 26, 3)), isTrue);
      expect(fridayNight.contains(DateTime(2026, 12, 27, 3)), isFalse);
    });

    test('recurring window applies only to its kinds', () {
      const SukoonIslandScheduleWindow dawnWorkout =
          SukoonIslandScheduleWindow.recurring(
            id: 'dawn-workout',
            labelAr: 'تمرين الفجر',
            startHour: 5,
            endHour: 8,
            kinds: <SukoonLiveActivityKind>{SukoonLiveActivityKind.workout},
          );
      final DateTime dawn = DateTime(2026, 12, 25, 6);
      expect(
        dawnWorkout.appliesTo(SukoonLiveActivityKind.workout, dawn),
        isTrue,
      );
      expect(
        dawnWorkout.appliesTo(SukoonLiveActivityKind.music, dawn),
        isFalse,
      );
      final SukoonIslandScheduleWindow restored =
          SukoonIslandScheduleWindow.fromJson(
            jsonDecode(jsonEncode(dawnWorkout.toJson()))
                as Map<String, Object?>,
          );
      expect(restored, dawnWorkout);
    });
  });

  group('SukoonIslandScheduler scoring', () {
    test('score parts sum to total and explain in Arabic', () {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        now: () => t0,
      );
      for (int i = 0; i < 5; i++) {
        p.recordOpen(SukoonLiveActivityKind.delivery, at: t0);
      }
      final SukoonIslandScheduler s = SukoonIslandScheduler.withQuietHours(
        profile: p,
      );
      final SukoonIslandScore score = s.score(
        SukoonLiveActivities.delivery(title: 'طلبك', etaText: '١٢ د'),
        SukoonIslandContext(now: t0, locationTag: SukoonIslandLocationTag.home),
      );
      final double sum = score.parts.fold(
        0.0,
        (double a, SukoonIslandScorePart part) => a + part.points,
      );
      expect(score.total, closeTo(sum, 1e-9));
      expect(score.basePoints, 70); // delivery defaults to high
      expect(score.learnedPoints, greaterThan(0));
      expect(score.contextPoints, greaterThan(0)); // evening + home
      expect(score.explanationAr, contains('تفتح توصيل غالبًا'));
      expect(score.suggestedPriority, SukoonActivityPriority.high);
      p.dispose();
    });

    test('learned affinity can promote normal to high, never to critical', () {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        now: () => t0,
      );
      for (int i = 0; i < 12; i++) {
        p.recordComplete(SukoonLiveActivityKind.music, at: t0);
      }
      final SukoonIslandScheduler s = SukoonIslandScheduler(profile: p);
      final SukoonIslandScore score = s.score(
        _activity('music', SukoonLiveActivityKind.music),
        SukoonIslandContext(now: DateTime(2026, 12, 25, 12)),
      );
      expect(score.promotes, isTrue);
      expect(score.suggestedPriority, SukoonActivityPriority.high);
      p.dispose();
    });

    test('quiet hours + sleep suppress non-critical, never a call', () {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        now: () => t0,
      );
      final SukoonIslandScheduler s = SukoonIslandScheduler.withQuietHours(
        profile: p,
      );
      final SukoonIslandContext night = SukoonIslandContext(
        now: DateTime(2026, 12, 25, 23, 45),
        focusMode: SukoonIslandFocusMode.sleep,
      );
      final SukoonIslandScore music = s.score(
        _activity('music', SukoonLiveActivityKind.music),
        night,
      );
      expect(music.isSuppressed, isTrue);
      expect(music.suggestedPriority, SukoonActivityPriority.low);
      final SukoonIslandScore call = s.score(
        SukoonLiveActivities.call(name: 'سارة'),
        night,
      );
      expect(call.isSuppressed, isFalse);
      expect(call.suggestedPriority, SukoonActivityPriority.critical);
      expect(call.explanationAr, contains('لا تحجب'));
      p.dispose();
    });

    test('driving + gym + in-call context boosts are deterministic', () {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        now: () => t0,
      );
      final SukoonIslandScheduler s = SukoonIslandScheduler(profile: p);
      final SukoonLiveActivity workout = _activity(
        'workout',
        SukoonLiveActivityKind.workout,
      );
      final double atGym = s
          .score(
            workout,
            SukoonIslandContext(
              now: DateTime(2026, 12, 25, 7),
              locationTag: SukoonIslandLocationTag.gym,
            ),
          )
          .total;
      final double driving = s
          .score(
            workout,
            SukoonIslandContext(
              now: DateTime(2026, 12, 25, 7),
              isDriving: true,
              batterySaver: true,
            ),
          )
          .total;
      expect(atGym, greaterThan(driving));
      // Same inputs, same answer.
      expect(
        s
            .score(workout, SukoonIslandContext(now: DateTime(2026, 12, 25, 7)))
            .total,
        s
            .score(workout, SukoonIslandContext(now: DateTime(2026, 12, 25, 7)))
            .total,
      );
      p.dispose();
    });

    test('expiry urgency lifts a nearly-finished timer', () {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        now: () => t0,
      );
      final SukoonIslandScheduler s = SukoonIslandScheduler(profile: p);
      final SukoonIslandScore soon = s.score(
        _activity(
          'timer',
          SukoonLiveActivityKind.timer,
          expiresAt: t0.add(const Duration(minutes: 5)),
        ),
        SukoonIslandContext(now: t0),
      );
      expect(soon.urgencyPoints, 18);
      p.dispose();
    });

    test('rank is stable: total, then priority, then start, then id', () {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        now: () => t0,
      );
      final SukoonIslandScheduler s = SukoonIslandScheduler(profile: p);
      final List<SukoonIslandScore> ranked = s.rank(<SukoonLiveActivity>[
        _activity('b', SukoonLiveActivityKind.music, startedAt: t0),
        _activity('a', SukoonLiveActivityKind.music, startedAt: t0),
        _activity(
          'call',
          SukoonLiveActivityKind.call,
          priority: SukoonActivityPriority.critical,
        ),
      ], SukoonIslandContext(now: DateTime(2026, 12, 25, 12)));
      expect(ranked.map((SukoonIslandScore e) => e.activity.id), <String>[
        'call',
        'a',
        'b',
      ]);
      p.dispose();
    });

    test('scheduler persists profile + windows + weights', () {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        now: () => t0,
      );
      p.recordOpen(SukoonLiveActivityKind.timer, at: t0);
      final SukoonIslandScheduler s = SukoonIslandScheduler.withQuietHours(
        profile: p,
      );
      final SukoonIslandScheduler restored = SukoonIslandScheduler.fromJson(
        jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>,
        now: () => t0,
      );
      expect(restored.windows.length, 1);
      expect(restored.windows.first.isQuiet, isTrue);
      expect(restored.profile.totalInteractions, 1);
      expect(restored.weights, s.weights);
      p.dispose();
      restored.profile.dispose();
    });
  });

  group('queue adapter (v18 integration)', () {
    test('applyToQueue promotes the learned winner and focuses it', () {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        now: () => t0,
      );
      for (int i = 0; i < 10; i++) {
        p.recordOpen(SukoonLiveActivityKind.music, at: t0);
        p.recordDismiss(SukoonLiveActivityKind.delivery, at: t0);
      }
      final SukoonIslandScheduler s = SukoonIslandScheduler(profile: p);
      final SukoonIslandQueueController queue = SukoonIslandQueueController(
        now: () => t0,
        initial: <SukoonLiveActivity>[
          _activity(
            'delivery',
            SukoonLiveActivityKind.delivery,
            priority: SukoonActivityPriority.high,
          ),
          _activity('music', SukoonLiveActivityKind.music),
        ],
      );
      final SukoonIslandScheduleDecision decision = s.applyToQueue(
        queue,
        SukoonIslandContext(now: DateTime(2026, 12, 25, 12)),
      );
      expect(decision.top!.activity.id, 'music');
      expect(decision.focusedId, 'music');
      expect(queue.primary!.id, 'music');
      expect(decision.promotedIds, contains('music'));
      // Re-applying does not compound the demotion.
      final SukoonActivityPriority afterFirst = queue
          .byId('delivery')!
          .priority;
      s.applyToQueue(
        queue,
        SukoonIslandContext(now: DateTime(2026, 12, 25, 12)),
      );
      expect(queue.byId('delivery')!.priority, afterFirst);
      expect(queue.primary!.id, 'music');
      queue.dispose();
      p.dispose();
    });

    test('a manual user pin is respected', () {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        now: () => t0,
      );
      final SukoonIslandScheduler s = SukoonIslandScheduler(profile: p);
      final SukoonIslandQueueController queue = SukoonIslandQueueController(
        now: () => t0,
        initial: <SukoonLiveActivity>[
          _activity('music', SukoonLiveActivityKind.music),
          _activity(
            'call',
            SukoonLiveActivityKind.call,
            priority: SukoonActivityPriority.critical,
          ),
        ],
      );
      queue.pin('music');
      final SukoonIslandScheduleDecision decision = s.applyToQueue(
        queue,
        SukoonIslandContext(now: t0),
      );
      expect(decision.respectedUserPin, isTrue);
      expect(queue.pinnedId, 'music');
      expect(decision.focusedId, 'music');
      queue.dispose();
      p.dispose();
    });

    test('ingestHistory learns completions exactly once', () {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        now: () => t0,
      );
      final SukoonIslandScheduler s = SukoonIslandScheduler(profile: p);
      final SukoonIslandQueueController queue = SukoonIslandQueueController(
        now: () => t0,
        initial: <SukoonLiveActivity>[
          _activity('delivery', SukoonLiveActivityKind.delivery),
          _activity('music', SukoonLiveActivityKind.music),
        ],
      );
      queue.complete('delivery');
      queue.remove('music');
      expect(s.ingestHistory(queue), 1); // completion only by default
      expect(s.ingestHistory(queue), 0); // deduped
      expect(p.usageFor(SukoonLiveActivityKind.delivery).completions, 1);
      expect(p.usageFor(SukoonLiveActivityKind.music).dismisses, 0);
      queue.dispose();
      p.dispose();
    });
  });

  group('glass morph geometry + controller', () {
    test('stage presets: island is black/solid, lock card blurs most', () {
      final SukoonGlassMorphGeometry island = SukoonGlassMorphGeometry.forStage(
        SukoonGlassMorphStage.island,
      );
      final SukoonGlassMorphGeometry widget = SukoonGlassMorphGeometry.forStage(
        SukoonGlassMorphStage.widget,
      );
      final SukoonGlassMorphGeometry lock = SukoonGlassMorphGeometry.forStage(
        SukoonGlassMorphStage.lockCard,
      );
      expect(island.blur, 0);
      expect(island.dark, isTrue);
      expect(lock.blur, greaterThan(widget.blur));
      expect(lock.size.height, greaterThan(widget.size.height));
      expect(widget.size.height, greaterThan(island.size.height));
      // Width cap for narrow screens.
      expect(
        SukoonGlassMorphGeometry.forStage(
          SukoonGlassMorphStage.lockCard,
          maxWidth: 300,
        ).size.width,
        300,
      );
    });

    test('lerp interpolates size/radius/blur/tint and clamps frost', () {
      final SukoonGlassMorphGeometry a = SukoonGlassMorphGeometry.forStage(
        SukoonGlassMorphStage.island,
      );
      final SukoonGlassMorphGeometry b = SukoonGlassMorphGeometry.forStage(
        SukoonGlassMorphStage.lockCard,
      );
      final SukoonGlassMorphGeometry mid = SukoonGlassMorphGeometry.lerp(
        a,
        b,
        0.5,
      );
      expect(mid.size.width, closeTo((a.size.width + b.size.width) / 2, 0.01));
      expect(mid.radius, closeTo((a.radius + b.radius) / 2, 0.01));
      expect(mid.blur, closeTo(b.blur / 2, 0.01));
      expect(mid.tintOpacity, inInclusiveRange(0, 1));
      // Spring overshoot never makes blur/tint leave their ranges.
      final SukoonGlassMorphGeometry over = SukoonGlassMorphGeometry.lerp(
        a,
        b,
        1.2,
      );
      expect(over.blur, b.blur);
      expect(over.tintOpacity, b.tintOpacity);
      expect(SukoonGlassMorphGeometry.lerp(a, b, 0), a);
      expect(SukoonGlassMorphGeometry.lerp(a, b, 1), b);
    });

    test('controller cycles island → widget → lock → island', () {
      final SukoonGlassMorphController c = SukoonGlassMorphController();
      expect(c.stage, SukoonGlassMorphStage.island);
      c.cycle();
      expect(c.stage, SukoonGlassMorphStage.widget);
      expect(c.previousStage, SukoonGlassMorphStage.island);
      c.cycle();
      expect(c.stage, SukoonGlassMorphStage.lockCard);
      c.cycle();
      expect(c.stage, SukoonGlassMorphStage.island);
      c.cycleBack();
      expect(c.stage, SukoonGlassMorphStage.lockCard);
      c.reset();
      expect(c.stage, SukoonGlassMorphStage.island);
      c.dispose();
    });
  });

  group('morph widgets', () {
    testWidgets('tap cycles the travelling element through all stages', (
      WidgetTester tester,
    ) async {
      final SukoonGlassMorphController c = SukoonGlassMorphController();
      await tester.pumpWidget(
        _app(
          SukoonTravelingGlassElement(
            controller: c,
            title: 'أغنية هادئة',
            progress: 0.4,
          ),
        ),
      );
      expect(find.text('أغنية هادئة'), findsOneWidget);
      await tester.tap(find.byType(SukoonTravelingGlassElement));
      await tester.pumpAndSettle();
      expect(c.stage, SukoonGlassMorphStage.widget);
      expect(find.text('أغنية هادئة'), findsOneWidget);
      await tester.tap(find.byType(SukoonTravelingGlassElement));
      await tester.pumpAndSettle();
      expect(c.stage, SukoonGlassMorphStage.lockCard);
      expect(find.text('بطاقة القفل'), findsOneWidget);
      await tester.tap(find.byType(SukoonTravelingGlassElement));
      await tester.pumpAndSettle();
      expect(c.stage, SukoonGlassMorphStage.island);
      expect(tester.takeException(), isNull);
      c.dispose();
    });

    testWidgets('reduced motion cuts instantly with no pending animation', (
      WidgetTester tester,
    ) async {
      final SukoonGlassMorphController c = SukoonGlassMorphController();
      await tester.pumpWidget(
        _app(
          SukoonTravelingGlassElement(controller: c, title: 'مؤقّت'),
          reduced: true,
        ),
      );
      await tester.tap(find.byType(SukoonTravelingGlassElement));
      await tester.pump();
      expect(c.stage, SukoonGlassMorphStage.widget);
      expect(c.isAnimating, isFalse);
      // No timers/tickers left running: a zero-duration pump is enough.
      await tester.pump(Duration.zero);
      expect(tester.takeException(), isNull);
      c.dispose();
    });

    testWidgets('demo shows chips, caption and travels on tap', (
      WidgetTester tester,
    ) async {
      final SukoonGlassMorphController c = SukoonGlassMorphController();
      await tester.pumpWidget(_app(SukoonIslandWidgetLockMorph(controller: c)));
      expect(find.text('الجزيرة'), findsWidgets);
      expect(find.text('الويدجت'), findsOneWidget);
      expect(find.textContaining('اضغط العنصر الزجاجي'), findsOneWidget);
      await tester.tap(find.text('بطاقة القفل'));
      await tester.pumpAndSettle();
      expect(c.stage, SukoonGlassMorphStage.lockCard);
      expect(find.textContaining('بطاقة زجاجية كبيرة'), findsOneWidget);
      expect(tester.takeException(), isNull);
      c.dispose();
    });

    testWidgets('score explanation card lists Arabic reasons', (
      WidgetTester tester,
    ) async {
      final SukoonIslandUsageProfile p = SukoonIslandUsageProfile(
        now: () => t0,
      );
      final SukoonIslandScheduler s = SukoonIslandScheduler.withQuietHours(
        profile: p,
      );
      final SukoonIslandContext ctx = SukoonIslandContext(
        now: t0,
        locationTag: SukoonIslandLocationTag.home,
      );
      final SukoonIslandScore score = s.score(
        SukoonLiveActivities.delivery(title: 'طلب العشاء', etaText: '١٢ د'),
        ctx,
      );
      await tester.pumpWidget(
        _app(
          SukoonIslandScoreExplanationCard(
            score: score,
            contextSummaryAr: ctx.summaryAr,
          ),
        ),
      );
      expect(find.text('طلب العشاء'), findsOneWidget);
      expect(find.textContaining('أولوية مهم من التطبيق'), findsOneWidget);
      expect(find.textContaining('الأولوية المقترحة'), findsOneWidget);
      expect(tester.takeException(), isNull);
      p.dispose();
    });
  });
}
