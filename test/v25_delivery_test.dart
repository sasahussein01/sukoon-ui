import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v25/sukoon_delivery_explain_v25.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 26, 17);

  SukoonDeliveryPredictor seeded({DateTime? clockAt}) {
    final SukoonDeliveryPredictor p = SukoonDeliveryPredictor(
      clock: () => clockAt ?? now,
    );
    for (int d = 1; d <= 14; d++) {
      final DateTime day = now.subtract(Duration(days: d));
      for (final int hour in <int>[19, 20, 20, 21]) {
        p.recordOpen(
          appId: 'shop',
          channelId: 'promo',
          at: DateTime(day.year, day.month, day.day, hour),
        );
      }
    }
    return p;
  }

  const SukoonIncomingNotificationV24 promo = SukoonIncomingNotificationV24(
    id: 'promo',
    appId: 'shop',
    channelId: 'promo',
    title: 'عرض جديد',
  );

  group('delivery explanation', () {
    test('factor weights sum to 1 and every value is bounded', () {
      final SukoonDeliveryPredictor p = seeded();
      final SukoonDeliveryExplanation e =
          SukoonDeliveryExplanation.fromPredictor(
            predictor: p,
            notification: promo,
            now: now,
          );
      final double sum = e.factors.fold(
        0,
        (double a, SukoonDeliveryFactorV25 f) => a + f.weight,
      );
      expect(sum, closeTo(1, 0.0001));
      expect(e.factors, hasLength(6));
      for (final SukoonDeliveryFactorV25 f in e.factors) {
        expect(f.weight, inInclusiveRange(0, 1), reason: f.kind.name);
        expect(f.score, inInclusiveRange(0, 1), reason: f.kind.name);
        expect(f.reasonArabic, isNotEmpty);
      }
      expect(e.confidence, inInclusiveRange(0, 1));
      expect(e.deliverScore, inInclusiveRange(0, 1));
      expect(e.hourScores, hasLength(24));
      expect(e.hourScores.every((double s) => s >= 0 && s <= 1), isTrue);
      expect(e.reasonLinesArabic, isNotEmpty);
      // No corrections yet: weight 0, exposed honestly.
      expect(e.correctionWeight, 0);
      expect(e.factorOf(SukoonDeliveryFactorKindV25.correction).weight, 0);
      // Best window highlighted on the timeline.
      expect(e.bestWindowHours, isNotEmpty);
      expect(e.bestWindowHours.contains(e.bestWindow.startHour), isTrue);
    });

    test('correction weight is exposed and renormalises factors', () {
      final SukoonDeliveryPredictor p = seeded();
      final SukoonDeliveryExplanation e = SukoonDeliveryExplanation.build(
        predictor: p,
        notification: promo,
        decision: p.decideDelivery(promo, now: now),
        now: now,
        correctionWeight: 0.8,
      );
      expect(e.correctionWeight, 0.8);
      final SukoonDeliveryFactorV25 correction = e.factorOf(
        SukoonDeliveryFactorKindV25.correction,
      );
      expect(correction.weight, greaterThan(0));
      expect(correction.score, closeTo(0.9, 0.0001));
      final double sum = e.factors.fold(
        0,
        (double a, SukoonDeliveryFactorV25 f) => a + f.weight,
      );
      expect(sum, closeTo(1, 0.0001));
      expect(
        e.reasonLinesArabic.any((String l) => l.contains('تصحيح')),
        isTrue,
      );
    });

    test('urgent explanation is confident and says never deferred', () {
      final SukoonDeliveryPredictor p = seeded();
      final SukoonDeliveryExplanation e =
          SukoonDeliveryExplanation.fromPredictor(
            predictor: p,
            notification: const SukoonIncomingNotificationV24(
              id: 'otp',
              appId: 'bank',
              channelId: 'otp',
              title: 'كود التحقق',
              urgency: SukoonDeliveryUrgencyV24.urgent,
            ),
            now: DateTime(2026, 12, 26, 2),
          );
      expect(e.decision.action, SukoonDeliveryActionV24.deliverNow);
      expect(e.confidence, greaterThan(0.9));
      expect(e.factorOf(SukoonDeliveryFactorKindV25.urgency).score, 1);
    });

    testWidgets('explain card renders factors, timeline and why lines', (
      WidgetTester tester,
    ) async {
      final SukoonDeliveryPredictor p = seeded();
      final SukoonDeliveryExplanation e =
          SukoonDeliveryExplanation.fromPredictor(
            predictor: p,
            notification: promo,
            now: now,
            correctionWeight: -0.5,
          );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SukoonDeliveryExplainCard(explanation: e),
            ),
          ),
        ),
      );
      expect(find.textContaining('ليه القرار ده؟'), findsOneWidget);
      expect(find.text('ملاءمة الوقت'), findsOneWidget);
      expect(find.text('تصحيحاتك'), findsOneWidget);
      expect(find.text('يومك على مدار الساعة'), findsOneWidget);
      expect(find.text('ليه؟'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('correction learning', () {
    test('repeated deliver-now overrides flip a held decision', () {
      final SukoonDeliveryPredictor p = seeded();
      final SukoonDeliveryCorrectionLearner learner =
          SukoonDeliveryCorrectionLearner(clock: () => now);

      final SukoonCorrectedDecisionV25 before = learner.decideWithCorrections(
        predictor: p,
        notification: promo,
        now: now,
      );
      expect(before.applied, isFalse);
      expect(before.decision.action, isNot(SukoonDeliveryActionV24.deliverNow));

      for (int i = 0; i < 4; i++) {
        learner.recordOverrideFor(
          promo,
          override: SukoonDeliveryOverrideV25.deliverNow,
          originalAction: before.originalDecision.action,
          at: now,
        );
      }
      expect(learner.biasForNotification(promo, at: now), greaterThan(0.35));

      final SukoonCorrectedDecisionV25 after = learner.decideWithCorrections(
        predictor: p,
        notification: promo,
        now: now,
      );
      expect(after.applied, isTrue);
      expect(after.decision.action, SukoonDeliveryActionV24.deliverNow);
      expect(after.correctionWeight, greaterThan(0.35));
      expect(after.reasonArabic, contains('صحّحت'));

      // Explanation exposes the same weight.
      final ({
        SukoonCorrectedDecisionV25 corrected,
        SukoonDeliveryExplanation explanation,
      })
      both = learner.explainWithCorrections(
        predictor: p,
        notification: promo,
        now: now,
      );
      expect(both.explanation.correctionWeight, after.correctionWeight);
      expect(
        both.explanation
            .factorOf(SukoonDeliveryFactorKindV25.correction)
            .weight,
        greaterThan(0),
      );
    });

    test('repeated digest overrides defer a deliver-now decision', () {
      // Inside the best window the predictor delivers now.
      final DateTime inWindow = DateTime(2026, 12, 26, 20);
      final SukoonDeliveryPredictor p = seeded(clockAt: inWindow);
      final SukoonDeliveryCorrectionLearner learner =
          SukoonDeliveryCorrectionLearner(clock: () => inWindow);
      expect(
        p.decideDelivery(promo, now: inWindow).action,
        SukoonDeliveryActionV24.deliverNow,
      );
      for (int i = 0; i < 5; i++) {
        learner.recordOverrideFor(
          promo,
          override: SukoonDeliveryOverrideV25.digest,
          at: inWindow,
        );
      }
      final SukoonCorrectedDecisionV25 after = learner.decideWithCorrections(
        predictor: p,
        notification: promo,
        now: inWindow,
      );
      expect(after.applied, isTrue);
      expect(after.decision.action, SukoonDeliveryActionV24.digest);
      expect(after.decision.deliverAt.isAfter(inWindow), isTrue);
    });

    test('urgent is immune to learned deferral', () {
      final SukoonDeliveryPredictor p = seeded();
      final SukoonDeliveryCorrectionLearner learner =
          SukoonDeliveryCorrectionLearner(clock: () => now);
      const SukoonIncomingNotificationV24 urgent =
          SukoonIncomingNotificationV24(
            id: 'otp',
            appId: 'shop',
            channelId: 'promo',
            title: 'كود',
            urgency: SukoonDeliveryUrgencyV24.urgent,
          );
      for (int i = 0; i < 8; i++) {
        learner.recordOverrideFor(
          urgent,
          override: SukoonDeliveryOverrideV25.digest,
          at: now,
        );
      }
      expect(learner.biasForNotification(urgent, at: now), lessThan(-0.8));
      final SukoonCorrectedDecisionV25 result = learner.decideWithCorrections(
        predictor: p,
        notification: urgent,
        now: now,
      );
      expect(result.decision.action, SukoonDeliveryActionV24.deliverNow);
      expect(result.applied, isFalse);
    });

    test('bias is per channel + hour-bucket and decays', () {
      final SukoonDeliveryCorrectionLearner learner =
          SukoonDeliveryCorrectionLearner(clock: () => now);
      for (int i = 0; i < 4; i++) {
        learner.recordOverrideFor(
          promo,
          override: SukoonDeliveryOverrideV25.deliverNow,
          at: now, // 17:00 bucket
        );
      }
      // Same bucket, other channel: nothing learned.
      expect(learner.biasFor(appId: 'news', channelId: 'promo', at: now), 0);
      // Same channel, morning bucket: nothing learned.
      expect(
        learner.biasForNotification(promo, at: DateTime(2026, 12, 26, 9)),
        0,
      );
      final double fresh = learner.biasForNotification(promo, at: now);
      final double stale = learner.biasForNotification(
        promo,
        at: now.add(const Duration(days: 42)),
      );
      expect(stale, lessThan(fresh));
      expect(stale, greaterThan(0));
    });

    test('JSON round-trips and summary says what was learned', () {
      final SukoonDeliveryCorrectionLearner learner =
          SukoonDeliveryCorrectionLearner(clock: () => now);
      for (int i = 0; i < 3; i++) {
        learner.recordOverrideFor(
          promo,
          override: SukoonDeliveryOverrideV25.deliverNow,
          at: now,
        );
      }
      expect(learner.summaryArabic(at: now), contains('shop/promo'));
      final SukoonDeliveryCorrectionLearner restored =
          SukoonDeliveryCorrectionLearner.decode(
            learner.encode(),
            clock: () => now,
          );
      expect(
        restored.biasForNotification(promo, at: now),
        closeTo(learner.biasForNotification(promo, at: now), 0.0001),
      );
      expect(restored.summaryArabic(at: now), contains('توصّل فورًا'));
      restored.forgetChannel(appId: 'shop', channelId: 'promo');
      expect(restored.biasForNotification(promo, at: now), 0);
    });
  });

  group('night continuity', () {
    SukoonNightContinuity continuity() {
      return SukoonNightContinuity(
        evening: SukoonEveningSummary.sample(
          date: DateTime(2026, 12, 26, 21, 30),
        ),
        wakeAt: DateTime(2026, 12, 27, 7),
        clock: () => DateTime(2026, 12, 26, 21, 30),
      );
    }

    test('evening -> wind-down -> sleep -> wake window -> morning queue', () {
      final SukoonNightContinuity c = continuity();
      expect(c.phase, SukoonNightPhaseV25.evening);
      // Invalid jumps are refused, not thrown.
      expect(c.wakeUp(), isFalse);
      expect(c.completeMorning(), isFalse);

      expect(c.beginWindDown(at: DateTime(2026, 12, 26, 22, 30)), isTrue);
      expect(c.phase, SukoonNightPhaseV25.windDown);
      expect(
        c.live(at: DateTime(2026, 12, 26, 22, 35)).statusArabic,
        contains('مشية'),
      );

      // Wind-down (10 min) elapses -> sleeping via tick.
      expect(c.tick(at: DateTime(2026, 12, 26, 22, 41)), isTrue);
      expect(c.phase, SukoonNightPhaseV25.sleeping);

      final SukoonSleepLive sleeping = c.live(at: DateTime(2026, 12, 27, 3));
      expect(sleeping.countdownToWake, const Duration(hours: 4));
      expect(sleeping.tomorrowFirstItem?.title, 'تمرين الصبح');
      expect(sleeping.unreadCount, 5);
      expect(sleeping.leftoverCount, greaterThan(0));
      expect(sleeping.inGentleAlarmWindow, isFalse);

      // Gentle alarm window opens 30 min before wake.
      expect(c.tick(at: DateTime(2026, 12, 27, 6, 35)), isTrue);
      expect(c.phase, SukoonNightPhaseV25.wakeWindow);
      expect(
        c.live(at: DateTime(2026, 12, 27, 6, 35)).inGentleAlarmWindow,
        isTrue,
      );

      expect(c.wakeUp(at: DateTime(2026, 12, 27, 6, 50)), isTrue);
      expect(c.phase, SukoonNightPhaseV25.morning);

      // Morning queue seeded from evening leftovers: tomorrow's
      // first item first, then unread, then the rest of tomorrow.
      final List<SukoonUnlockReadItemV24> queue = c.morningQueue;
      expect(queue.first.title, 'تمرين الصبح');
      expect(
        queue.any((SukoonUnlockReadItemV24 i) => i.title.contains('واتساب')),
        isTrue,
      );
      expect(
        queue.any((SukoonUnlockReadItemV24 i) => i.title == 'مكالمة مع العميل'),
        isTrue,
      );
      expect(queue.length, 1 + 2 + 2);

      expect(c.completeMorning(), isTrue);
      expect(c.phase, SukoonNightPhaseV25.done);
    });

    test(
      'tick past wake time lands in morning; session starts locked',
      () async {
        final SukoonNightContinuity c = continuity();
        expect(c.beginSleep(at: DateTime(2026, 12, 26, 23)), isTrue);
        expect(c.tick(at: DateTime(2026, 12, 27, 7, 5)), isTrue);
        expect(c.phase, SukoonNightPhaseV25.morning);

        final SukoonMockUnlockReadAdapterV24 adapter =
            SukoonMockUnlockReadAdapterV24();
        final SukoonUnlockReadSession session = c.morningUnlockSession(adapter);
        expect(session.state, SukoonUnlockReadStateV24.locked);
        expect(session.items, hasLength(c.morningQueue.length));
        expect(await session.unlockAndRead(), isTrue);
        expect(session.state, SukoonUnlockReadStateV24.done);
        expect(adapter.spokenItemIds.first, 'night-first');
      },
    );

    test('JSON round-trips phase and leftovers', () {
      final SukoonNightContinuity c = continuity();
      c.beginWindDown(at: DateTime(2026, 12, 26, 22, 30));
      c.beginSleep(at: DateTime(2026, 12, 26, 23));
      final SukoonNightContinuity restored = SukoonNightContinuity.decode(
        c.encode(),
      );
      expect(restored.phase, SukoonNightPhaseV25.sleeping);
      expect(restored.wakeAt, c.wakeAt);
      expect(restored.morningQueue.first.title, 'تمرين الصبح');
      expect(restored.live(at: DateTime(2026, 12, 27, 3)).unreadCount, 5);
    });

    testWidgets('sleep pill and island card render', (
      WidgetTester tester,
    ) async {
      final SukoonNightContinuity c = continuity();
      c.beginSleep(at: DateTime(2026, 12, 26, 23));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  SukoonSleepLivePill(
                    continuity: c,
                    now: DateTime(2026, 12, 27, 3),
                  ),
                  const SizedBox(height: 16),
                  SukoonSleepLiveIslandCard(
                    continuity: c,
                    now: DateTime(2026, 12, 27, 3),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.text('نايم بهدوء'), findsWidgets);
      expect(find.textContaining('تمرين الصبح'), findsWidgets);
      expect(find.textContaining('المنبه اللطيف'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('conversation replies', () {
    final SukoonConversationReplyEngine engine =
        SukoonConversationReplyEngine();

    SukoonConversationContextV25 classify(String text) {
      return engine.classify(<SukoonConversationMessageV25>[
        SukoonConversationMessageV25(text: text),
      ]).context;
    }

    test('Arabic keyword classification per context', () {
      expect(classify('هتيجي امتى؟'), SukoonConversationContextV25.question);
      expect(
        classify('صباح الخير، عامل ايه؟'),
        SukoonConversationContextV25.greeting,
      );
      expect(
        classify('شكرًا جدًا على تعبك معايا'),
        SukoonConversationContextV25.thanks,
      );
      expect(
        classify('نتقابل بكره الساعة خمسة؟'),
        SukoonConversationContextV25.plan,
      );
      expect(
        classify('آسف، معلش اتأخرت عليك'),
        SukoonConversationContextV25.apology,
      );
      expect(
        classify('ضروري ترد عليا حالا، الموضوع عاجل'),
        SukoonConversationContextV25.urgent,
      );
      // Urgent outranks the question mark.
      expect(
        classify('ممكن ترد بسرعة؟ ضروري'),
        SukoonConversationContextV25.urgent,
      );
      expect(
        classify('الجو حلو النهاردة'),
        SukoonConversationContextV25.general,
      );
      // My own messages do not classify.
      expect(
        engine.classify(const <SukoonConversationMessageV25>[
          SukoonConversationMessageV25(text: 'شكرًا', isFromMe: true),
        ]).context,
        SukoonConversationContextV25.general,
      );
    });

    test('templates fill {name} and {time} placeholders', () {
      final SukoonConversationReplySuggestionV25 s = engine.suggest(
        messages: const <SukoonConversationMessageV25>[
          SukoonConversationMessageV25(text: 'نتقابل بكره؟'),
        ],
        contactName: 'أحمد',
        timeLabel: '5 مساءً',
      );
      expect(s.classification.context, SukoonConversationContextV25.plan);
      expect(s.replyTexts.first, contains('5 مساءً'));
      expect(s.replyTexts.every((String t) => !t.contains('{')), isTrue);

      const SukoonReplyTemplateV25 t = SukoonReplyTemplateV25(
        id: 'x',
        context: SukoonConversationContextV25.greeting,
        text: 'أهلًا يا {name}',
      );
      expect(t.render(name: 'سارة'), 'أهلًا يا سارة');
      // Empty name removes the placeholder cleanly.
      expect(t.render(), 'أهلًا');
    });

    test('per-contact override outranks global templates', () {
      final SukoonReplyTemplateStore store = SukoonReplyTemplateStore();
      store.setContactTemplates(
        contactId: 'mom',
        context: SukoonConversationContextV25.thanks,
        texts: const <String>['حاضر يا {name}، ربنا يخليكي ليا'],
      );
      final SukoonConversationReplyEngine e = SukoonConversationReplyEngine(
        store: store,
      );
      final SukoonConversationReplySuggestionV25 forMom = e.suggest(
        messages: const <SukoonConversationMessageV25>[
          SukoonConversationMessageV25(text: 'شكرًا يا حبيبي'),
        ],
        contactId: 'mom',
        contactName: 'ماما',
      );
      expect(forMom.replyTexts.first, 'حاضر يا ماما، ربنا يخليكي ليا');

      final SukoonConversationReplySuggestionV25 forOther = e.suggest(
        messages: const <SukoonConversationMessageV25>[
          SukoonConversationMessageV25(text: 'شكرًا يا حبيبي'),
        ],
        contactId: 'work',
        contactName: 'أستاذ كريم',
      );
      expect(forOther.replyTexts.first, isNot(contains('يخليكي')));
      expect(
        store.hasContactOverride(
          SukoonConversationContextV25.thanks,
          contactId: 'mom',
        ),
        isTrue,
      );
    });

    test('template store JSON round-trips, privacy note present', () {
      final SukoonReplyTemplateStore store = SukoonReplyTemplateStore();
      store.upsertTemplate(
        const SukoonReplyTemplateV25(
          id: 'mine',
          context: SukoonConversationContextV25.general,
          text: 'تمام يا {name}، على رواقة',
          contactId: 'friend',
        ),
      );
      final SukoonReplyTemplateStore restored = SukoonReplyTemplateStore.decode(
        store.encode(),
      );
      expect(restored.templates.length, store.templates.length);
      expect(
        restored
            .templatesFor(
              SukoonConversationContextV25.general,
              contactId: 'friend',
            )
            .first
            .text,
        contains('على رواقة'),
      );
      expect(SukoonReplyTemplateStore.privacyNoteArabic, contains('مفيش شبكة'));
      final SukoonConversationReplySuggestionV25 s = engine.suggest(
        messages: const <SukoonConversationMessageV25>[
          SukoonConversationMessageV25(text: 'ازيك؟'),
        ],
      );
      expect(s.privacyNoteArabic, SukoonReplyTemplateStore.privacyNoteArabic);
      expect(s.replies, isNotEmpty);
    });

    testWidgets('island reply bar shows context, privacy, sends on tap', (
      WidgetTester tester,
    ) async {
      final SukoonConversationReplySuggestionV25 s = engine.suggest(
        messages: const <SukoonConversationMessageV25>[
          SukoonConversationMessageV25(text: 'شكرًا جدًا يا صديقي'),
        ],
        contactName: 'عمر',
      );
      String? sent;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SukoonConversationReplyIslandBar(
                suggestion: s,
                senderLabelArabic: 'عمر',
                incomingPreview: 'شكرًا جدًا يا صديقي',
                onSend: (String text) => sent = text,
              ),
            ),
          ),
        ),
      );
      expect(find.textContaining('شكر'), findsWidgets);
      expect(find.textContaining('مفيش شبكة'), findsOneWidget);
      await tester.tap(find.text(s.replyTexts.first));
      await tester.pump();
      expect(sent, s.replyTexts.first);
      expect(find.textContaining('اتبعت'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
