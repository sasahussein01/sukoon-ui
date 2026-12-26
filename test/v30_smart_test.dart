// Sukoon UI v30 (part B) tests: morning-summary learning (decay,
// rule proposals, apply/undo/dismiss, urgent never blocked, JSON),
// duet recording alignment (offset+drift recovery on synthetic
// onsets with outliers, score/verdict, corrected JSON export),
// audience room (capacity/waitlist, reaction rate limit, host
// controls), demo hub smoke.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v27/sukoon_smart_v27.dart';
import 'package:sukoon_ui/src/sukoon/v29/sukoon_smart_v29.dart';
import 'package:sukoon_ui/src/sukoon/v30/sukoon_smart_v30.dart';

import '../example/lib/v30_smart_screens.dart';

final DateTime morning = DateTime(2026, 12, 26, 7, 30);

/// Promo ignored 9 of 10 mornings, family opened 8 of 9.
SukoonMorningLearningEngine seededEngine() {
  final SukoonMorningLearningEngine engine = SukoonMorningLearningEngine(
    clock: () => morning,
  );
  for (int d = 1; d <= 10; d++) {
    engine.recordOutcome(
      appId: 'shop',
      channelId: 'promo',
      channelLabelAr: 'عروض المتجر',
      outcome: d == 3
          ? SukoonMorningOutcome.opened
          : SukoonMorningOutcome.ignored,
      at: morning.subtract(Duration(days: d)),
    );
  }
  for (int d = 1; d <= 9; d++) {
    engine.recordOutcome(
      appId: 'chat',
      channelId: 'family',
      channelLabelAr: 'العيلة',
      outcome: d == 5
          ? SukoonMorningOutcome.ignored
          : SukoonMorningOutcome.opened,
      at: morning.subtract(Duration(days: d)),
    );
  }
  return engine;
}

void main() {
  group('morning learning', () {
    test('decay: an outcome one half-life old weighs half', () {
      final SukoonMorningLearningEngine engine = SukoonMorningLearningEngine(
        halfLifeDays: 14,
        clock: () => morning,
      );
      engine.recordOutcome(
        appId: 'a',
        channelId: 'c',
        outcome: SukoonMorningOutcome.ignored,
        at: morning.subtract(const Duration(days: 14)),
      );
      engine.recordOutcome(
        appId: 'a',
        channelId: 'c',
        outcome: SukoonMorningOutcome.ignored,
        at: morning,
      );
      final SukoonMorningChannelStats stats = engine.statsFor('a', 'c');
      expect(stats.decayedIgnores, closeTo(1.5, 0.001));
      expect(stats.rawIgnores, 2);
      // Two half-lives later the same history weighs a quarter as
      // much again: evidence fades without new behaviour.
      final SukoonMorningChannelStats later = engine.statsFor(
        'a',
        'c',
        at: morning.add(const Duration(days: 28)),
      );
      expect(later.evidence, closeTo(0.375, 0.001));
    });

    test('proposes demotion for ignored, promotion for opened', () {
      final SukoonMorningLearningEngine engine = seededEngine();
      final List<SukoonChannelRuleProposal> proposals = engine.proposals();
      expect(proposals.length, 2);
      final SukoonChannelRuleProposal promo = proposals.firstWhere(
        (p) => p.channelId == 'promo',
      );
      expect(promo.kind, SukoonChannelRuleKind.morningSummaryOnly);
      expect(promo.confidence, inInclusiveRange(0.3, 0.99));
      expect(promo.explanationAr, contains('عروض المتجر'));
      expect(promo.explanationAr, contains('العاجل'));
      final SukoonChannelRuleProposal family = proposals.firstWhere(
        (p) => p.channelId == 'family',
      );
      expect(family.kind, SukoonChannelRuleKind.deliverImmediately);
      // Sorted by confidence, strongest first.
      expect(
        proposals.first.confidence,
        greaterThanOrEqualTo(proposals.last.confidence),
      );
    });

    test('near-total ignoring with deep evidence proposes weekly', () {
      final SukoonMorningLearningEngine engine = SukoonMorningLearningEngine(
        clock: () => morning,
      );
      for (int d = 0; d < 12; d++) {
        engine.recordOutcome(
          appId: 'news',
          channelId: 'alerts',
          channelLabelAr: 'تنبيهات الأخبار',
          outcome: SukoonMorningOutcome.ignored,
          at: morning.subtract(Duration(days: d)),
        );
      }
      final List<SukoonChannelRuleProposal> proposals = engine.proposals();
      expect(proposals.single.kind, SukoonChannelRuleKind.weeklyDigestOnly);
    });

    test('mixed or thin evidence proposes nothing', () {
      final SukoonMorningLearningEngine engine = SukoonMorningLearningEngine(
        clock: () => morning,
      );
      for (int d = 1; d <= 6; d++) {
        engine.recordOutcome(
          appId: 'a',
          channelId: 'mixed',
          outcome: d.isEven
              ? SukoonMorningOutcome.opened
              : SukoonMorningOutcome.ignored,
          at: morning.subtract(Duration(days: d)),
        );
      }
      engine.recordOutcome(
        appId: 'a',
        channelId: 'thin',
        outcome: SukoonMorningOutcome.ignored,
        at: morning,
      );
      expect(engine.proposals(), isEmpty);
    });

    test('urgent outcomes never teach demotion', () {
      final SukoonMorningLearningEngine engine = SukoonMorningLearningEngine(
        clock: () => morning,
      );
      for (int d = 0; d < 10; d++) {
        engine.recordOutcome(
          appId: 'bank',
          channelId: 'security',
          outcome: SukoonMorningOutcome.ignored,
          urgency: SukoonNotificationUrgency.urgent,
          at: morning.subtract(Duration(days: d)),
        );
      }
      final SukoonMorningChannelStats stats = engine.statsFor(
        'bank',
        'security',
      );
      expect(stats.evidence, 0);
      expect(stats.urgentExcluded, 10);
      expect(engine.proposals(), isEmpty);
    });

    test('apply, decide, urgent override, undo restores', () {
      final SukoonMorningLearningEngine engine = seededEngine();
      final SukoonChannelRuleProposal promo = engine.proposals().firstWhere(
        (p) => p.channelId == 'promo',
      );
      engine.applyProposal(promo, at: morning);
      // Applied proposal is not re-proposed.
      expect(engine.proposals().any((p) => p.channelId == 'promo'), isFalse);
      final SukoonChannelRuleDecision held = engine.decide(
        appId: 'shop',
        channelId: 'promo',
      );
      expect(held.action, SukoonRejectionAction.addToDigest);
      expect(held.deliversNow, isFalse);
      // Urgent is never blocked by the demoting rule.
      final SukoonChannelRuleDecision urgent = engine.decideForNotification(
        const SukoonIncomingNotification(
          id: 'n1',
          appId: 'shop',
          channelId: 'promo',
          titleAr: 'تنبيه أمان',
          urgency: SukoonNotificationUrgency.urgent,
        ),
      );
      expect(urgent.deliversNow, isTrue);
      expect(urgent.urgentOverride, isTrue);
      expect(urgent.explanationAr, contains('عاجل'));
      // Undo removes the rule and the proposal can return.
      expect(engine.canUndo, isTrue);
      engine.undoLastApply();
      expect(engine.ruleFor('shop', 'promo'), isNull);
      expect(engine.proposals().any((p) => p.channelId == 'promo'), isTrue);
      expect(
        engine.decide(appId: 'shop', channelId: 'promo').deliversNow,
        isTrue,
      );
    });

    test('undo restores the previous rule, not just none', () {
      final SukoonMorningLearningEngine engine = seededEngine();
      engine.applyRule(
        appId: 'shop',
        channelId: 'promo',
        kind: SukoonChannelRuleKind.morningSummaryOnly,
        at: morning,
      );
      engine.applyRule(
        appId: 'shop',
        channelId: 'promo',
        kind: SukoonChannelRuleKind.weeklyDigestOnly,
        at: morning,
      );
      final SukoonAppliedChannelRule? restored = engine.undoLastApply();
      expect(restored?.kind, SukoonChannelRuleKind.morningSummaryOnly);
      expect(
        engine.ruleFor('shop', 'promo')?.kind,
        SukoonChannelRuleKind.morningSummaryOnly,
      );
    });

    test('dismissed proposal returns only with new evidence', () {
      final SukoonMorningLearningEngine engine = seededEngine();
      final SukoonChannelRuleProposal promo = engine.proposals().firstWhere(
        (p) => p.channelId == 'promo',
      );
      engine.dismissProposal(promo);
      expect(engine.proposals().any((p) => p.channelId == 'promo'), isFalse);
      // One more ignored morning is not enough new evidence.
      engine.recordOutcome(
        appId: 'shop',
        channelId: 'promo',
        channelLabelAr: 'عروض المتجر',
        outcome: SukoonMorningOutcome.ignored,
        at: morning,
      );
      expect(engine.proposals().any((p) => p.channelId == 'promo'), isFalse);
      // Several more and it earns a second hearing.
      for (int i = 0; i < 3; i++) {
        engine.recordOutcome(
          appId: 'shop',
          channelId: 'promo',
          channelLabelAr: 'عروض المتجر',
          outcome: SukoonMorningOutcome.ignored,
          at: morning,
        );
      }
      expect(engine.proposals().any((p) => p.channelId == 'promo'), isTrue);
    });

    test('JSON persistence round-trips events, rules, dismissals', () {
      final SukoonMorningLearningEngine engine = seededEngine();
      final SukoonChannelRuleProposal promo = engine.proposals().firstWhere(
        (p) => p.channelId == 'promo',
      );
      engine.applyProposal(promo, at: morning);
      final SukoonChannelRuleProposal family = engine.proposals().firstWhere(
        (p) => p.channelId == 'family',
      );
      engine.dismissProposal(family);
      final SukoonMorningLearningEngine restored =
          SukoonMorningLearningEngine.decode(
            engine.encode(),
            clock: () => morning,
          );
      expect(restored.events.length, engine.events.length);
      expect(
        restored.ruleFor('shop', 'promo')?.kind,
        SukoonChannelRuleKind.morningSummaryOnly,
      );
      expect(restored.proposals(), isEmpty);
      expect(
        restored.statsFor('shop', 'promo').decayedIgnores,
        closeTo(engine.statsFor('shop', 'promo').decayedIgnores, 0.0001),
      );
      // Corrupt payloads degrade to an empty engine, never throw.
      expect(SukoonMorningLearningEngine.decode('not json').events, isEmpty);
      expect(
        SukoonMorningLearningEngine.decode('{"events":[42,{"x":1}]}').events,
        isEmpty,
      );
    });
  });

  group('duet alignment', () {
    List<double> reference() => <double>[
      for (int i = 0; i < 41; i++) i * 500.0,
    ];

    test('recovers offset and drift despite jitter and outliers', () {
      final List<double> ref = reference();
      const double trueOffset = 320;
      const double trueDrift = 1.0015; // +1500 ppm, +90 ms/minute
      final List<double> guest = <double>[
        for (int i = 0; i < ref.length; i++)
          trueOffset +
              ref[i] * trueDrift +
              ((i * 37) % 11 - 5) * 2.0 +
              (i == 9 ? 280 : 0) +
              (i == 30 ? -240 : 0),
      ];
      final SukoonDuetAlignment a = const SukoonDuetAligner().align(
        referenceOnsetsMs: ref,
        guestOnsetsMs: guest,
      );
      expect(a.sufficientData, isTrue);
      expect(a.offsetMs, closeTo(trueOffset, 15));
      expect(a.driftPpm, closeTo(1500, 250));
      expect(a.driftMsPerMinute, closeTo(90, 15));
      expect(a.medianAbsResidualMs, lessThan(15));
      // The two wrong taps are the only non-inliers.
      expect(a.inlierCount, ref.length - 2);
      expect(a.score, greaterThan(85));
      expect(a.verdictAr, contains('محاذاة'));
      expect(a.explanationAr, contains('متأخر'));
    });

    test('negative offset and reverse drift recover too', () {
      final List<double> ref = reference();
      final List<double> guest = <double>[
        for (int i = 0; i < ref.length; i++) -210 + ref[i] * 0.9988,
      ];
      final SukoonDuetAlignment a = const SukoonDuetAligner().align(
        referenceOnsetsMs: ref,
        guestOnsetsMs: guest,
      );
      expect(a.offsetMs, closeTo(-210, 5));
      expect(a.driftPpm, closeTo(-1200, 100));
      expect(a.score, greaterThan(95));
      expect(a.explanationAr, contains('سابق'));
    });

    test('corrected timeline lands on the reference and exports JSON', () {
      final List<double> ref = reference();
      final List<double> guest = <double>[
        for (int i = 0; i < ref.length; i++) 320 + ref[i] * 1.0015,
      ];
      final SukoonDuetAlignment a = const SukoonDuetAligner().align(
        referenceOnsetsMs: ref,
        guestOnsetsMs: guest,
      );
      for (int i = 0; i < ref.length; i++) {
        expect(a.correctedGuestOnsetsMs[i], closeTo(ref[i], 5));
        expect(a.correctGuestMs(guest[i]), closeTo(ref[i], 5));
        expect(a.guestMsForReference(ref[i]), closeTo(guest[i], 5));
      }
      final Map<String, Object?> exported =
          jsonDecode(a.exportJson()) as Map<String, Object?>;
      expect(exported['version'], sukoonSmartV30Version);
      expect((exported['offsetMs'] as num).toDouble(), closeTo(320, 5));
      expect((exported['onsets'] as List<Object?>).length, ref.length);
      expect(
        (exported['correctedGuestOnsetsMs'] as List<Object?>).length,
        ref.length,
      );
    });

    test('unpaired extras are counted, not fitted', () {
      final SukoonDuetAlignment a = const SukoonDuetAligner().align(
        referenceOnsetsMs: <double>[0, 500, 1000, 1500],
        guestOnsetsMs: <double>[100, 600, 1100, 1600, 2100, 2600],
      );
      expect(a.pairedCount, 4);
      expect(a.unpairedGuest, 2);
      expect(a.unpairedReference, 0);
      expect(a.offsetMs, closeTo(100, 1));
    });

    test('insufficient data is honest, never a fake score', () {
      final SukoonDuetAlignment none = const SukoonDuetAligner().align(
        referenceOnsetsMs: const <double>[],
        guestOnsetsMs: const <double>[100],
      );
      expect(none.sufficientData, isFalse);
      expect(none.score, 0);
      final SukoonDuetAlignment one = const SukoonDuetAligner().align(
        referenceOnsetsMs: const <double>[0],
        guestOnsetsMs: const <double>[250],
      );
      expect(one.sufficientData, isFalse);
      expect(one.offsetMs, 250);
      expect(one.driftRatio, 1);
    });

    test('scattered onsets score low with a retake verdict', () {
      final List<double> ref = reference();
      final List<double> guest = <double>[
        for (int i = 0; i < ref.length; i++) ref[i] + ((i * 173) % 400 - 200),
      ];
      final SukoonDuetAlignment a = const SukoonDuetAligner().align(
        referenceOnsetsMs: ref,
        guestOnsetsMs: guest,
      );
      expect(a.score, lessThan(60));
      expect(a.inlierRatio, lessThan(0.6));
    });
  });

  group('audience room', () {
    SukoonAudienceRoom liveRoom({int capacity = 3}) {
      final SukoonAudienceRoom room = SukoonAudienceRoom(
        hostId: 'host',
        capacity: capacity,
        clock: () => morning,
      );
      room.start(actorId: 'host');
      return room;
    }

    test('capacity queues, leave promotes in order', () {
      final SukoonAudienceRoom room = liveRoom(capacity: 2);
      expect(room.join(memberId: 'a', nameAr: 'أ').accepted, isTrue);
      expect(room.join(memberId: 'b', nameAr: 'ب').accepted, isTrue);
      final SukoonAudienceJoinResult queued = room.join(
        memberId: 'c',
        nameAr: 'ج',
      );
      expect(queued.accepted, isFalse);
      expect(queued.waitlisted, isTrue);
      expect(queued.position, 1);
      expect(room.isFull, isTrue);
      final SukoonAudienceMember? promoted = room.leave('a');
      expect(promoted?.id, 'c');
      expect(room.isMember('c'), isTrue);
      expect(room.waitlist, isEmpty);
      // Host never consumes a listener seat.
      expect(room.join(memberId: 'host', nameAr: 'المضيف').accepted, isFalse);
    });

    test('reactions are rate-limited per listener, shared budget', () {
      final SukoonAudienceRoom room = liveRoom();
      room.join(memberId: 'a', nameAr: 'أ', at: morning);
      room.join(memberId: 'b', nameAr: 'ب', at: morning);
      for (int i = 0; i < 5; i++) {
        final SukoonAudienceReactionResult r = room.react(
          memberId: 'a',
          kind: i.isEven
              ? SukoonAudienceReactionKind.applause
              : SukoonAudienceReactionKind.seed,
          at: morning.add(Duration(seconds: i)),
        );
        expect(r.accepted, isTrue, reason: 'reaction $i');
      }
      final SukoonAudienceReactionResult blocked = room.react(
        memberId: 'a',
        kind: SukoonAudienceReactionKind.applause,
        at: morning.add(const Duration(seconds: 5)),
      );
      expect(blocked.accepted, isFalse);
      expect(blocked.rateLimited, isTrue);
      expect(blocked.retryAfter, isNotNull);
      expect(blocked.retryAfter!.inSeconds, inInclusiveRange(1, 10));
      // Another listener has their own budget.
      expect(
        room
            .react(
              memberId: 'b',
              kind: SukoonAudienceReactionKind.seed,
              at: morning.add(const Duration(seconds: 5)),
            )
            .accepted,
        isTrue,
      );
      // After the window slides past, 'a' may react again.
      expect(
        room
            .react(
              memberId: 'a',
              kind: SukoonAudienceReactionKind.applause,
              at: morning.add(const Duration(seconds: 11)),
            )
            .accepted,
        isTrue,
      );
      expect(room.applauseCount, 4);
      expect(room.seedCount, 3);
    });

    test('reactions need live phase, membership, host toggle', () {
      final SukoonAudienceRoom room = SukoonAudienceRoom(
        hostId: 'host',
        clock: () => morning,
      );
      room.join(memberId: 'a', nameAr: 'أ', at: morning);
      // Waiting phase: no reactions yet.
      expect(
        room
            .react(
              memberId: 'a',
              kind: SukoonAudienceReactionKind.applause,
              at: morning,
            )
            .accepted,
        isFalse,
      );
      room.start(actorId: 'host');
      // Non-member cannot react.
      expect(
        room
            .react(
              memberId: 'ghost',
              kind: SukoonAudienceReactionKind.applause,
              at: morning,
            )
            .accepted,
        isFalse,
      );
      // Host closes reactions; pause also stops them.
      room.setReactionsEnabled(actorId: 'host', enabled: false);
      expect(
        room
            .react(
              memberId: 'a',
              kind: SukoonAudienceReactionKind.seed,
              at: morning,
            )
            .accepted,
        isFalse,
      );
      room.setReactionsEnabled(actorId: 'host', enabled: true);
      room.pause(actorId: 'host');
      expect(
        room
            .react(
              memberId: 'a',
              kind: SukoonAudienceReactionKind.seed,
              at: morning,
            )
            .accepted,
        isFalse,
      );
      room.resume(actorId: 'host');
      expect(
        room
            .react(
              memberId: 'a',
              kind: SukoonAudienceReactionKind.seed,
              at: morning,
            )
            .accepted,
        isTrue,
      );
    });

    test('host controls are host-only and capacity is honest', () {
      final SukoonAudienceRoom room = liveRoom(capacity: 2);
      room.join(memberId: 'a', nameAr: 'أ', at: morning);
      room.join(memberId: 'b', nameAr: 'ب', at: morning);
      room.join(memberId: 'c', nameAr: 'ج', at: morning); // waitlisted
      expect(room.pause(actorId: 'a').applied, isFalse);
      expect(room.end(actorId: 'a').applied, isFalse);
      expect(room.removeListener(actorId: 'a', memberId: 'b').applied, isFalse);
      // Capacity cannot drop below current listeners.
      expect(
        room.setCapacity(actorId: 'host', newCapacity: 1).applied,
        isFalse,
      );
      // Raising it promotes the waitlist.
      expect(room.setCapacity(actorId: 'host', newCapacity: 3).applied, isTrue);
      expect(room.isMember('c'), isTrue);
      // Host removal works and the summary stays readable after end.
      expect(
        room.removeListener(actorId: 'host', memberId: 'c').applied,
        isTrue,
      );
      expect(room.end(actorId: 'host').applied, isTrue);
      expect(room.phase, SukoonAudienceRoomPhase.ended);
      expect(room.join(memberId: 'd', nameAr: 'د').accepted, isFalse);
      expect(room.summaryAr, contains('خلصت الجلسة'));
    });

    test('room JSON round-trips members, phase, reactions', () {
      final SukoonAudienceRoom room = liveRoom(capacity: 4);
      room.join(memberId: 'a', nameAr: 'منى', at: morning);
      room.react(
        memberId: 'a',
        kind: SukoonAudienceReactionKind.applause,
        at: morning,
      );
      final SukoonAudienceRoom restored = SukoonAudienceRoom.decode(
        room.encode(),
        clock: () => morning,
      );
      expect(restored.phase, SukoonAudienceRoomPhase.live);
      expect(restored.listenerCount, 1);
      expect(restored.members.single.nameAr, 'منى');
      expect(restored.applauseCount, 1);
      expect(restored.capacity, 4);
      expect(
        SukoonAudienceRoom.decode('junk').phase,
        SukoonAudienceRoomPhase.waiting,
      );
    });
  });

  group('demo screens', () {
    testWidgets('hub lists the three v30 smart demos', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: SukoonV30SmartHubScreen()),
          ),
        ),
      );
      expect(find.textContaining('ملخص الصبح بيتعلم'), findsWidgets);
      expect(find.textContaining('تسجيلين دويتو'), findsWidgets);
      expect(find.textContaining('مستمعين صامتين'), findsWidgets);
    });

    testWidgets('morning screen shows proposals and urgent note', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: SukoonV30MorningLearningScreen()),
          ),
        ),
      );
      expect(find.textContaining('عروض المتجر'), findsWidgets);
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pump();
      expect(find.textContaining('العاجل برّه القواعد'), findsWidgets);
    });

    testWidgets('alignment and audience screens render', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: SukoonV30AlignmentScreen()),
          ),
        ),
      );
      expect(find.textContaining('محاذاة'), findsWidgets);
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: SukoonV30AudienceScreen()),
          ),
        ),
      );
      expect(find.textContaining('أوضة المستمعين'), findsWidgets);
      expect(find.textContaining('صفق'), findsWidgets);
    });
  });
}
