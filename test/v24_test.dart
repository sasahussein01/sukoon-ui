import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  final now = DateTime(2026, 12, 26, 15);

  group('delivery prediction', () {
    SukoonDeliveryPredictor seeded() {
      final p = SukoonDeliveryPredictor(clock: () => now);
      for (var d = 1; d <= 14; d++) {
        final day = now.subtract(Duration(days: d));
        for (final hour in [19, 20, 20, 21]) {
          p.recordOpen(
            appId: 'shop',
            channelId: 'promo',
            at: DateTime(day.year, day.month, day.day, hour),
          );
        }
      }
      return p;
    }

    test('predicts evening window from open habits', () {
      final window = seeded().predictBestWindow(
        appId: 'shop',
        channelId: 'promo',
      );
      expect(window.startHour, inInclusiveRange(18, 21));
      expect(window.confidence, greaterThan(0.5));
      expect(window.reasonArabic, isNotEmpty);
    });

    test('urgent is never held, normal promo waits', () {
      final p = seeded();
      final urgent = p.decideDelivery(
        const SukoonIncomingNotificationV24(
          id: 'otp',
          appId: 'bank',
          channelId: 'otp',
          title: 'كود',
          urgency: SukoonDeliveryUrgencyV24.urgent,
        ),
      );
      expect(urgent.action, SukoonDeliveryActionV24.deliverNow);
      final promo = p.decideDelivery(
        const SukoonIncomingNotificationV24(
          id: 'promo',
          appId: 'shop',
          channelId: 'promo',
          title: 'عرض',
        ),
        now: DateTime(2026, 12, 26, 17),
      );
      expect(promo.action, isNot(SukoonDeliveryActionV24.deliverNow));
    });

    test('predictor JSON round-trips', () {
      final p = seeded();
      final restored = SukoonDeliveryPredictor.decode(
        p.encode(),
        clock: () => now,
      );
      expect(
        restored
            .predictBestWindow(appId: 'shop', channelId: 'promo')
            .startHour,
        p.predictBestWindow(appId: 'shop', channelId: 'promo').startHour,
      );
    });
  });

  group('evening + unlock + quick replies', () {
    test('evening sample speaks Arabic and round-trips', () {
      final summary = SukoonEveningSummary.sample(date: now);
      expect(summary.spokenTextArabic(), contains('بكرة'));
      final restored = SukoonEveningSummary.fromJson(summary.toJson());
      expect(restored.doneToday.length, summary.doneToday.length);
    });

    test('unlock read reads sequentially after unlock only', () async {
      final adapter = SukoonMockUnlockReadAdapterV24();
      final session = SukoonUnlockReadSession(
        items: const [
          SukoonUnlockReadItemV24(id: 'a', title: 'أ', spokenText: 'أول'),
          SukoonUnlockReadItemV24(id: 'b', title: 'ب', spokenText: 'ثاني'),
        ],
        adapter: adapter,
      );
      expect(session.state, SukoonUnlockReadStateV24.locked);
      await session.unlockAndRead();
      expect(session.state, SukoonUnlockReadStateV24.done);
      expect(adapter.spokenItemIds, ['a', 'b']);
    });

    test('quick reply learner ranks chosen replies first', () {
      final learner = SukoonQuickReplyLearner();
      final replies = SukoonQuickReply.suggestedDefaults;
      for (var i = 0; i < 5; i++) {
        learner.recordChosen(replies.last, contextKey: 'family', at: now);
      }
      final ranked = learner.rank(replies, contextKey: 'family', at: now);
      expect(ranked.first.text, replies.last.text);
    });
  });

  group('music v24', () {
    test('translation sample covers lyric lines', () {
      final translation = SukoonLyricTranslation.sampleEnglish;
      expect(translation.lines, isNotEmpty);
      expect(translation.languageCode, 'en');
    });

    test('duet scorer judges offsets and combo', () {
      final scorer = SukoonDuetScorer();
      expect(
        scorer.judgeOffset(const Duration(milliseconds: 40)),
        SukoonTapJudgement.perfect,
      );
      expect(
        scorer.judgeOffset(const Duration(milliseconds: 900)),
        SukoonTapJudgement.miss,
      );
      scorer.recordTap(
        lineIndex: 0,
        singer: SukoonDuetSinger.you,
        offset: const Duration(milliseconds: 30),
      );
      expect(scorer.combo, 1);
      expect(
        scorer.recordTap(
          lineIndex: 0,
          singer: SukoonDuetSinger.you,
          offset: Duration.zero,
        ),
        isNull,
      );
    });

    test('skip learner penalizes skipped tracks', () {
      final learner = SukoonSkipLearner();
      final skipped = SukoonSmartTrack.samples.first;
      final liked = SukoonSmartTrack.samples.last;
      for (var i = 0; i < 5; i++) {
        learner.recordSkip(skipped, at: now.subtract(Duration(days: i)));
      }
      learner.recordLike(liked, at: now);
      expect(
        learner.penaltyFor(skipped, now: now).points,
        greaterThan(learner.penaltyFor(liked, now: now).points),
      );
      expect(learner.avoidances(now: now), isNotEmpty);
    });
  });

  group('live + bundle v24', () {
    test('delivery/workout/cooking samples have progress', () {
      expect(SukoonDeliveryLive.sample(now).progressAt(now), inInclusiveRange(0, 1));
      expect(SukoonWorkoutLive.sample.progress, inInclusiveRange(0, 1));
      expect(
        SukoonCookingTimerLive.sample(now).progressAt(now),
        inInclusiveRange(0, 1),
      );
    });

    test('live share link round-trips and expires', () {
      final share = SukoonLiveShareLink.fromDelivery(
        SukoonDeliveryLive.sample(now),
        now: now,
      );
      final parsed = SukoonLiveShareLink.parse(share.link, now: now);
      expect(parsed.kind, SukoonLiveShareKind.delivery);
      expect(
        () => SukoonLiveShareLink.parse(
          share.link,
          now: now.add(const Duration(days: 1)),
        ),
        throwsA(anything),
      );
    });

    test('PNG icons are real PNGs at every size', () {
      for (final size in SukoonPngIconGenerator.sizes) {
        final bytes = SukoonPngIconGenerator.generate(size);
        expect(SukoonPngIconGenerator.isPng(bytes), isTrue, reason: '$size');
        expect(bytes.length, SukoonPngIconGenerator.encodedLength(size));
        final ihdr = SukoonPngIconGenerator.readIhdr(bytes);
        expect(ihdr?.width, size);
        expect(ihdr?.height, size);
      }
    });

    test('manifest checker reports missing requirements in Arabic', () {
      final report = SukoonManifestMergeChecker.checkAndroidManifest(
        '<manifest></manifest>',
      );
      expect(report.requirementsChecked, greaterThan(0));
      expect(report.issues, isNotEmpty);
      expect(report.issues.first.messageAr, isNotEmpty);
    });
  });
}
