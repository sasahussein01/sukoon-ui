// Sukoon UI v25 part B — music & live depth III tests.
// Alignment editor, remote duet latency, weekly taste, live ETA/HR/cooking.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v23/sukoon_music_v23.dart';
import 'package:sukoon_ui/src/sukoon/v24/sukoon_live_bundle_v24.dart';
import 'package:sukoon_ui/src/sukoon/v24/sukoon_music_v24.dart';
import 'package:sukoon_ui/src/sukoon/v25/sukoon_music_live_v25.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 25, 20); // a Friday evening

  SukoonLyricsAlignmentEditor editor() => SukoonLyricsAlignmentEditor(
    titleAr: 'أغنية تجريبية',
    languageCode: 'en',
    languageLabelAr: 'الإنجليزية',
    lines: const <SukoonAlignedLyricLine>[
      SukoonAlignedLyricLine(
        original: 'على مهل يمشي الليل في الحارة',
        translation: 'Slowly the night walks',
        baseTime: Duration.zero,
        confidence: 0.95,
      ),
      SukoonAlignedLyricLine(
        original: 'وزيتونة تحفظ للدار أسراره',
        translation: 'An olive tree keeps secrets',
        baseTime: Duration(seconds: 14),
        confidence: 0.5,
      ),
      SukoonAlignedLyricLine(
        original: 'نسيم البحر يطرق بابنا',
        baseTime: Duration(seconds: 28),
        confidence: 0,
      ),
    ],
  );

  group('alignment editor', () {
    test('nudge moves ±100ms, clamps, resets, shifts all', () {
      final SukoonLyricsAlignmentEditor e = editor();
      expect(e.nudge(0), 100);
      expect(e.nudge(0, steps: 2), 300);
      expect(e.nudge(0, steps: -1), 200);
      expect(e.lineAt(0).effectiveTime, const Duration(milliseconds: 200));
      expect(e.lineAt(0).offsetLabelAr, '+200 مللي');
      expect(e.nudge(99), isNull);
      // Clamp at maxOffsetMs.
      expect(e.nudge(1, steps: 1000), e.maxOffsetMs);
      e.resetOffset(1);
      expect(e.lineAt(1).offsetMs, 0);
      e.shiftAll(const Duration(milliseconds: -100));
      expect(e.lineAt(0).offsetMs, 100);
      expect(e.lineAt(1).offsetMs, -100);
      // Effective time never goes before zero.
      e.setOffsetMs(0, -5000);
      expect(e.lineAt(0).effectiveTime, Duration.zero);
    });

    test('coverage, confidence and readiness are honest', () {
      final SukoonLyricsAlignmentEditor e = editor();
      expect(e.translatedCount, 2);
      expect(e.coverage, closeTo(2 / 3, 0.001));
      expect(e.meanConfidence, closeTo(0.725, 0.001));
      expect(e.reviewCount, 2); // shaky line + untranslated line
      expect(e.readinessLabelAr, contains('مراجعة'));
      e.setTranslation(2, 'The sea breeze knocks');
      e.setConfidence(1, 0.9);
      expect(e.coverage, 1);
      expect(e.reviewCount, 0);
      expect(e.readinessLabelAr, 'جاهزة للنشر');
      expect(e.toTranslation().coverageOf(3), 1);
    });

    test('split halves words, translation and time; merge rejoins', () {
      final SukoonLyricsAlignmentEditor e = editor();
      expect(e.splitLine(0), isTrue);
      expect(e.lineCount, 4);
      expect(e.lineAt(0).original, 'على مهل يمشي');
      expect(e.lineAt(1).original, 'الليل في الحارة');
      expect(e.lineAt(0).translation, 'Slowly the');
      expect(e.lineAt(1).translation, 'night walks');
      expect(e.lineAt(1).baseTime, greaterThan(e.lineAt(0).baseTime));
      expect(e.lineAt(1).baseTime, lessThan(const Duration(seconds: 14)));
      expect(e.lineAt(0).confidence, closeTo(0.90, 0.001));

      expect(e.mergeWithNext(0), isTrue);
      expect(e.lineCount, 3);
      expect(e.lineAt(0).original, 'على مهل يمشي الليل في الحارة');
      expect(e.lineAt(0).translation, 'Slowly the night walks');
      expect(e.mergeWithNext(2), isFalse); // last line
      expect(e.splitLine(99), isFalse);
    });

    test('merge keeps weakest confidence and one-sided translation', () {
      final SukoonLyricsAlignmentEditor e = editor();
      expect(e.mergeWithNext(1), isTrue);
      expect(e.lineAt(1).confidence, 0); // min(0.5, 0)
      expect(e.lineAt(1).translation, 'An olive tree keeps secrets');
    });

    test('JSON round-trips losslessly', () {
      final SukoonLyricsAlignmentEditor e = editor();
      e.nudge(1, steps: -3);
      final SukoonLyricsAlignmentEditor back =
          SukoonLyricsAlignmentEditor.decode(e.encode());
      expect(back.titleAr, e.titleAr);
      expect(back.languageCode, 'en');
      expect(back.lines, e.lines);
    });

    test('LRC export/import round-trips offset, confidence, translation', () {
      final SukoonLyricsAlignmentEditor e = editor();
      e.nudge(0, steps: 2); // +200ms
      e.nudge(1, steps: -1); // -100ms
      final String lrc = e.exportLrc();
      expect(lrc, contains('[00:00.20]على مهل'));
      expect(lrc, contains('ترجمة: Slowly the night walks'));
      final SukoonLyricsAlignmentEditor back =
          SukoonLyricsAlignmentEditor.importLrc(lrc);
      expect(back.lineCount, 3);
      expect(back.lineAt(0).offsetMs, 200);
      expect(back.lineAt(0).baseTime, Duration.zero);
      expect(back.lineAt(0).confidence, closeTo(0.95, 0.001));
      expect(back.lineAt(0).translation, 'Slowly the night walks');
      expect(back.lineAt(1).offsetMs, -100);
      expect(back.lineAt(1).effectiveTime, const Duration(milliseconds: 13900));
      expect(back.lineAt(2).isTranslated, isFalse);
      expect(back.titleAr, 'أغنية تجريبية');
    });

    test('plain LRC without sukoon comments still imports', () {
      final SukoonLyricsAlignmentEditor back =
          SukoonLyricsAlignmentEditor.importLrc(
            '[ti:Plain]\n[00:05.00]first line\n[00:09.50]second line\n',
          );
      expect(back.lineCount, 2);
      expect(back.lineAt(1).baseTime, const Duration(milliseconds: 9500));
      expect(back.lineAt(0).offsetMs, 0);
    });

    test('fromLines lifts v23 lines + v24 translation track', () {
      final SukoonLyricsAlignmentEditor e =
          SukoonLyricsAlignmentEditor.fromLines(
            SukoonLyricLine.samples,
            translation: SukoonLyricTranslation.sampleEnglish,
          );
      expect(e.lineCount, SukoonLyricLine.samples.length);
      expect(e.coverage, 1);
      expect(e.toLyricLines().first.text, SukoonLyricLine.samples.first.text);
    });

    test('sample has a nudge, a shaky line and a gap', () {
      final SukoonLyricsAlignmentEditor s = SukoonLyricsAlignmentEditor.sample;
      expect(s.lineAt(1).offsetMs, 200);
      expect(s.reviewCount, greaterThanOrEqualTo(2));
      expect(s.coverage, lessThan(1));
    });
  });

  group('remote duet clock sync', () {
    test('median offset estimation ignores a wild outlier', () {
      final SukoonSimulatedDuetTransport link = SukoonSimulatedDuetTransport(
        oneWayLatencyMs: 90,
        clockOffsetMs: 240,
      );
      final SukoonClockSync sync = SukoonClockSync(<SukoonPingSample>[
        for (int i = 0; i < 5; i++) link.pingReply(100000 + i * 1000),
        // A retransmit: 4s RTT, garbage offset — must be trimmed.
        const SukoonPingSample(
          sentAtMs: 200000,
          receivedAtMs: 204000,
          remoteStampMs: 209999,
        ),
      ]);
      final SukoonClockEstimate est = sync.estimate;
      expect(est.offsetMs, closeTo(240, 0.5));
      expect(est.rttMs, 180);
      expect(est.oneWayMs, 90);
      expect(est.usedCount, 5);
      expect(est.isUsable, isTrue);
      expect(sync.toLocalMs(100240), 100000);
      expect(sync.toRemoteMs(100000), 100240);
    });

    test('jittery link reports jitter and earns fairness slack', () {
      final SukoonRemoteDuetSession session = SukoonRemoteDuetSession(
        sessionId: 's1',
        lines: SukoonDuetLine.samples,
      );
      final SukoonSimulatedDuetTransport link = SukoonSimulatedDuetTransport();
      for (int i = 0; i < 7; i++) {
        session.clockSync.addSample(
          link.pingReply(100000 + i * 1000, jitterMs: i.isEven ? 0 : 60),
        );
      }
      expect(session.clock.jitterMs, greaterThan(5));
      expect(session.fairnessWindowMs, greaterThan(0));
      expect(session.latencyLabelAr, contains('اتصال'));
    });

    test('session lifecycle: invite → waiting → countdown → singing', () {
      final SukoonSimulatedDuetTransport transport =
          SukoonSimulatedDuetTransport();
      final SukoonRemoteDuetSession session = SukoonRemoteDuetSession(
        sessionId: 's2',
        lines: SukoonDuetLine.samples,
        partnerName: 'ليان',
        transport: transport,
        countdownSeconds: 3,
      );
      expect(session.state, SukoonRemoteDuetState.invite);
      expect(session.beginCountdown(), isFalse);
      expect(session.invite(), isTrue);
      expect(session.state, SukoonRemoteDuetState.waiting);
      expect(session.statusAr, contains('ليان'));
      // Cannot start before partner joins / clock measured.
      expect(session.beginCountdown(), isFalse);
      expect(session.partnerJoined(), isTrue);
      expect(session.beginCountdown(), isFalse); // clock unmeasured
      for (int i = 0; i < 4; i++) {
        session.clockSync.addSample(transport.pingReply(50000 + i * 1000));
      }
      expect(session.beginCountdown(), isTrue);
      expect(session.state, SukoonRemoteDuetState.countdown);
      expect(session.tickCountdown(), 2);
      expect(session.tickCountdown(), 1);
      expect(session.tickCountdown(), 0);
      expect(session.state, SukoonRemoteDuetState.singing);
      expect(
        transport.sent.map((SukoonRemoteDuetMessage m) => m.kind),
        contains(SukoonRemoteDuetMessageKind.invite),
      );
    });

    test('turn schedule alternates and hints in Arabic', () {
      final SukoonRemoteDuetSession session = SukoonRemoteDuetSession(
        sessionId: 's3',
        lines: SukoonDuetLine.samples,
      );
      expect(session.schedule.length, SukoonDuetLine.samples.length);
      expect(
        session.turnAt(const Duration(seconds: 1))!.singer,
        SukoonDuetSinger.you,
      );
      expect(
        session.turnAt(const Duration(seconds: 9))!.singer,
        SukoonDuetSinger.partner,
      );
      expect(
        session.turnHintAr(SukoonDuetSinger.you, Duration.zero),
        'دورك دلوقتي',
      );
      expect(
        session.turnHintAr(
          SukoonDuetSinger.partner,
          const Duration(seconds: 2),
        ),
        contains('بعد'),
      );
      expect(
        session
            .nextTurnFor(SukoonDuetSinger.you, const Duration(seconds: 33))!
            .singer,
        SukoonDuetSinger.together,
      );
    });

    test('partner stamped tap is corrected by clock offset', () {
      final SukoonRemoteDuetSession session = SukoonRemoteDuetSession.sample();
      // Sample link: offset +240ms. Song starts at local 1,000,000.
      // Partner line 1 starts at 8s; she taps exactly on time on her
      // clock, so her stamp is start + 8000 + 240.
      final SukoonRemoteTapOutcome outcome = session.recordPartnerStampedTap(
        lineIndex: 1,
        remoteTapStampMs: 1000000 + 8000 + 240,
        songStartLocalMs: 1000000,
      );
      expect(outcome.rawOffset, const Duration(milliseconds: 240));
      expect(outcome.adjustedOffset, Duration.zero);
      expect(outcome.correctionMs, 240);
      expect(outcome.result!.judgement, SukoonTapJudgement.perfect);
      expect(outcome.explanationAr, contains('صححنا'));
      expect(session.partnerScore.perfectCount, 1);
    });

    test('partner arrived tap is corrected by one-way latency', () {
      final SukoonRemoteDuetSession session = SukoonRemoteDuetSession.sample();
      // One-way 90ms: a tap arriving 90ms after line 3 (24s) was sung
      // exactly on time.
      final SukoonRemoteTapOutcome outcome = session.recordPartnerArrivedTap(
        lineIndex: 3,
        arrivedAtLocalMs: 1000000 + 24000 + 90,
        songStartLocalMs: 1000000,
      );
      expect(outcome.rawOffset, const Duration(milliseconds: 90));
      expect(outcome.adjustedOffset, Duration.zero);
      expect(outcome.result!.judgement, SukoonTapJudgement.perfect);
      // Without correction 90ms would still be perfect; push it out:
      // arriving 380ms late = really 290ms late = good, not miss.
      final SukoonRemoteDuetSession s2 = SukoonRemoteDuetSession.sample();
      final SukoonRemoteTapOutcome late = s2.recordPartnerArrivedTap(
        lineIndex: 3,
        arrivedAtLocalMs: 1000000 + 24000 + 380,
        songStartLocalMs: 1000000,
      );
      expect(late.adjustedOffset, const Duration(milliseconds: 290));
      expect(late.result!.judgement, SukoonTapJudgement.good);
    });

    test('local tap uncorrected; finish expires and grades', () {
      final SukoonRemoteDuetSession session = SukoonRemoteDuetSession.sample();
      session.invite();
      session.partnerJoined();
      expect(session.beginCountdown(), isTrue);
      while (session.state == SukoonRemoteDuetState.countdown) {
        session.tickCountdown();
      }
      final SukoonRemoteTapOutcome mine = session.recordLocalTap(
        0,
        const Duration(milliseconds: 40),
      );
      expect(mine.correctionMs, 0);
      expect(mine.result!.judgement, SukoonTapJudgement.perfect);
      final SukoonDuetScore score = session.finish();
      expect(session.state, SukoonRemoteDuetState.results);
      expect(score.judgedCount, SukoonDuetLine.samples.length);
      expect(score.missCount, SukoonDuetLine.samples.length - 1);
      expect(session.winnerLabelAr, isNotEmpty);
      expect(session.toJson()['state'], 'results');
    });

    test('wire message JSON round-trips', () {
      const SukoonRemoteDuetMessage msg = SukoonRemoteDuetMessage(
        kind: SukoonRemoteDuetMessageKind.tap,
        sessionId: 'abc',
        lineIndex: 2,
        stampMs: 123456,
      );
      final SukoonRemoteDuetMessage back = SukoonRemoteDuetMessage.decode(
        msg.encode(),
      );
      expect(back.kind, SukoonRemoteDuetMessageKind.tap);
      expect(back.lineIndex, 2);
      expect(back.stampMs, 123456);
    });
  });

  group('weekly taste profile', () {
    SukoonSmartTrack track(
      String id,
      String genre,
      SukoonTrackMood mood, {
      int plays = 0,
    }) => SukoonSmartTrack(
      id: id,
      title: 'أغنية $id',
      artist: 'فنان $id',
      genre: genre,
      moods: <SukoonTrackMood>{mood},
      playCount: plays,
    );

    test('aggregation by genre/mood/weekday/hour with decay', () {
      final SukoonWeeklyTasteProfile profile = SukoonWeeklyTasteProfile();
      final SukoonSmartTrack tarab = track('a', 'طرب', SukoonTrackMood.calm);
      // Recent Friday-evening tarab likes.
      for (int i = 0; i < 4; i++) {
        profile.recordTrack(
          tarab,
          signal: SukoonListeningSignal.like,
          at: DateTime(2026, 12, 25, 20 + (i % 2)),
        );
      }
      // One old electronic skip, 42 days ago = two half-lives.
      profile.recordTrack(
        track('b', 'إلكتروني', SukoonTrackMood.energetic),
        signal: SukoonListeningSignal.skip,
        at: now.subtract(const Duration(days: 42)),
        listenedFraction: 0.1,
      );
      expect(profile.topGenre(now), 'طرب');
      expect(profile.topMood(now), SukoonTrackMood.calm);
      expect(profile.peakWeekday(now), DateTime.friday);
      expect(profile.peakHour(now), anyOf(20, 21));
      expect(profile.genreAffinity('طرب', now), greaterThan(5));
      // Decayed early skip: -1.8 * 0.25 = -0.45.
      expect(profile.genreAffinity('إلكتروني', now), closeTo(-0.45, 0.05));
      expect(profile.hourAffinity(20, now), greaterThan(0));
      expect(profile.weekdayAffinity(DateTime.friday, now), greaterThan(0));
    });

    test('smart queue puts loved genre first, skipped last, with reasons', () {
      final SukoonWeeklyTasteProfile profile = SukoonWeeklyTasteProfile.sample(
        now,
      );
      final List<SukoonSmartTrack> library = <SukoonSmartTrack>[
        track('e1', 'إلكتروني', SukoonTrackMood.energetic, plays: 90),
        track('t1', 'طرب', SukoonTrackMood.calm, plays: 5),
        track('p1', 'بيانو', SukoonTrackMood.focus, plays: 5),
      ];
      final List<SukoonTasteMatch> queue = profile.smartQueue(
        library,
        SukoonTasteContext.of(now), // Friday 20:00
        now: now,
      );
      expect(queue.first.track.id, 't1');
      expect(queue.last.track.id, 'e1');
      expect(queue.first.reasonsAr, isNotEmpty);
      expect(queue.first.score, greaterThan(queue.last.score));
      expect(
        profile
            .smartQueue(library, SukoonTasteContext.of(now), now: now, limit: 2)
            .length,
        2,
      );
    });

    test('context mood/genre requests steer the queue', () {
      final SukoonWeeklyTasteProfile profile = SukoonWeeklyTasteProfile();
      final List<SukoonSmartTrack> library = <SukoonSmartTrack>[
        track('c1', 'طرب', SukoonTrackMood.calm, plays: 50),
        track('j1', 'بوب', SukoonTrackMood.joyful, plays: 1),
      ];
      final List<SukoonTasteMatch> queue = profile.smartQueue(
        library,
        const SukoonTasteContext(
          weekday: DateTime.friday,
          hour: 20,
          mood: SukoonTrackMood.joyful,
        ),
        now: now,
      );
      expect(queue.first.track.id, 'j1');
      expect(queue.first.reasonAr, contains('مبهج'));
    });

    test('weekly summary card data in Arabic', () {
      final SukoonWeeklyTasteProfile profile = SukoonWeeklyTasteProfile.sample(
        now,
      );
      final SukoonWeeklyTasteSummary s = profile.summary(now);
      expect(s.headlineAr, contains('طرب'));
      expect(s.topGenre, 'طرب');
      expect(s.totalPlays, greaterThan(s.totalSkips));
      expect(s.skipRate, inInclusiveRange(0, 0.5));
      expect(s.weekdayBars.length, 7);
      expect(s.hourBars.length, 24);
      expect(s.weekdayBars.reduce((double a, double b) => a > b ? a : b), 1);
      expect(s.linesAr.join(' '), contains('الجمعة'));
      expect(s.toJson()['topGenre'], 'طرب');
    });

    test('empty profile summarises honestly; JSON round-trips', () {
      final SukoonWeeklyTasteProfile empty = SukoonWeeklyTasteProfile();
      expect(empty.summary(now).headlineAr, contains('بيبدأ'));
      expect(empty.summary(now).peakWeekday, isNull);

      final SukoonWeeklyTasteProfile profile = SukoonWeeklyTasteProfile.sample(
        now,
      );
      final SukoonWeeklyTasteProfile back = SukoonWeeklyTasteProfile.decode(
        profile.encode(),
      );
      expect(back.eventCount, profile.eventCount);
      expect(back.topGenre(now), profile.topGenre(now));
      expect(back.halfLife, profile.halfLife);
    });
  });

  group('map ETA live', () {
    SukoonMapEtaLive eta({double minutes = 30, double variance = 0.3}) =>
        SukoonMapEtaLive(
          id: 'eta',
          destinationAr: 'البيت',
          expectedArrival: now.add(Duration(minutes: minutes.round())),
          etaMinutes: minutes,
          trafficVariance: variance,
          distanceKm: 20,
          remainingKm: 12,
        );

    test('interval widens with traffic variance, narrows near arrival', () {
      final double calm = eta(variance: 0.05).intervalHalfWidthMinutes;
      final double messy = eta(variance: 0.9).intervalHalfWidthMinutes;
      expect(messy, greaterThan(calm * 2));
      final double far = eta(minutes: 60).intervalHalfWidthMinutes;
      final double near = eta(minutes: 8).intervalHalfWidthMinutes;
      expect(near, lessThan(far));
      expect(
        eta().confidencePercent,
        greaterThan(eta(variance: 0.9).confidencePercent),
      );
      expect(eta(variance: 0.9).trafficLabelAr, contains('زحمة'));
      expect(eta(variance: 0.05).trafficLabelAr, 'حركة خفيفة');
    });

    test('bounds bracket the expected arrival', () {
      final SukoonMapEtaLive e = eta();
      expect(e.earliestArrival.isBefore(e.expectedArrival), isTrue);
      expect(e.latestArrival.isAfter(e.expectedArrival), isTrue);
      expect(e.earliestEtaMinutes, lessThan(e.etaMinutes));
      expect(e.latestEtaMinutes, greaterThan(e.etaMinutes));
      expect(e.headlineAr, contains('±'));
      expect(e.rangeLabelAr, contains('ثقة'));
      expect(e.progress, closeTo(0.4, 0.001));
      // Traffic settles: same ETA, lower variance → tighter interval.
      final SukoonMapEtaLive settled = e.withTraffic(trafficVariance: 0.05);
      expect(
        settled.intervalHalfWidthMinutes,
        lessThan(e.intervalHalfWidthMinutes),
      );
      final SukoonMapEtaLive arrived = e.withTraffic(isArrived: true);
      expect(arrived.intervalHalfWidthMinutes, 0);
      expect(arrived.headlineAr, contains('وصلت'));
    });

    test('ETA JSON round-trips', () {
      final SukoonMapEtaLive e = SukoonMapEtaLive.sample(now);
      final SukoonMapEtaLive back = SukoonMapEtaLive.fromJson(e.toJson());
      expect(back.destinationAr, e.destinationAr);
      expect(back.etaMinutes, e.etaMinutes);
      expect(back.trafficVariance, e.trafficVariance);
      expect(back.expectedArrival, e.expectedArrival);
    });
  });

  group('heart rate live', () {
    test('zones reuse v24 thresholds', () {
      SukoonHeartRateLive hr(int bpm) =>
          SukoonHeartRateLive(id: 'hr', currentBpm: bpm, maxHeartRate: 190);
      expect(hr(60).zone, SukoonHeartRateZone.rest);
      expect(hr(110).zone, SukoonHeartRateZone.warmUp);
      expect(hr(125).zone, SukoonHeartRateZone.fatBurn);
      expect(hr(145).zone, SukoonHeartRateZone.cardio);
      expect(hr(160).zone, SukoonHeartRateZone.peak);
      expect(hr(180).zone, SukoonHeartRateZone.max);
    });

    test('trend, sparkline, alert threshold, resting delta', () {
      const SukoonHeartRateLive rising = SukoonHeartRateLive(
        id: 'hr',
        currentBpm: 150,
        restingBpm: 60,
        samples: <int>[90, 95, 100, 120, 135, 145, 150],
        alertThresholdBpm: 145,
      );
      expect(rising.trend, SukoonHrTrend.rising);
      expect(rising.isAboveAlert, isTrue);
      expect(rising.urgency, SukoonLiveUrgency.urgent);
      expect(rising.aboveRestingBpm, 90);
      final List<double> points = rising.sparklinePoints;
      expect(points.length, 7);
      expect(points.first, 0);
      expect(points.last, 1);

      expect(SukoonHeartRateLive.sample.trend, SukoonHrTrend.falling);
      const SukoonHeartRateLive flat = SukoonHeartRateLive(
        id: 'hr',
        currentBpm: 70,
        samples: <int>[70, 70, 70],
      );
      expect(flat.sparklinePoints, <double>[0.5, 0.5, 0.5]);
      expect(flat.trend, SukoonHrTrend.steady);
    });

    test('withSample appends, caps history, JSON round-trips', () {
      SukoonHeartRateLive hr = const SukoonHeartRateLive(
        id: 'hr',
        currentBpm: 70,
      );
      for (int i = 0; i < 80; i++) {
        hr = hr.withSample(70 + i);
      }
      expect(hr.samples.length, 60);
      expect(hr.currentBpm, 149);
      final SukoonHeartRateLive back = SukoonHeartRateLive.fromJson(
        hr.toJson(),
      );
      expect(back.currentBpm, hr.currentBpm);
      expect(back.samples, hr.samples);
      expect(back.alertThresholdBpm, hr.alertThresholdBpm);
    });
  });

  group('cooking voice live', () {
    test('Arabic intent parsing incl. diacritics and timer phrases', () {
      SukoonCookingVoiceIntent parse(String s) =>
          SukoonCookingVoiceParser.parse(s).intent;
      expect(parse('اللي بعده'), SukoonCookingVoiceIntent.next);
      expect(parse('الخطوة التالية'), SukoonCookingVoiceIntent.next);
      expect(parse('كمّل'), SukoonCookingVoiceIntent.next);
      expect(parse('ارجع للي قبله'), SukoonCookingVoiceIntent.previous);
      expect(parse('كرّر الخطوة'), SukoonCookingVoiceIntent.repeat);
      expect(parse('قول تاني'), SukoonCookingVoiceIntent.repeat);
      expect(parse('وقّف المؤقت'), SukoonCookingVoiceIntent.pause);
      expect(parse('استنى شوية'), SukoonCookingVoiceIntent.pause);
      expect(parse('كمّل المؤقت'), SukoonCookingVoiceIntent.resume);
      expect(parse('شغّل المؤقت'), SukoonCookingVoiceIntent.startTimer);
      expect(parse('فاضل قد إيه؟'), SukoonCookingVoiceIntent.howLong);
      expect(parse('كم باقي'), SukoonCookingVoiceIntent.howLong);
      expect(parse('إحنا فين'), SukoonCookingVoiceIntent.currentStep);
      expect(parse('خلصنا'), SukoonCookingVoiceIntent.finish);
      expect(parse('شغل أغنية'), SukoonCookingVoiceIntent.unknown);
      expect(parse(''), SukoonCookingVoiceIntent.unknown);
    });

    test('step flow: next/prev/repeat/pause/resume/howLong/finish', () {
      SukoonCookingVoiceLive cooking = SukoonCookingVoiceLive.sample(now);
      expect(cooking.currentStepIndex, 1);
      expect(cooking.handsFree, isTrue);
      expect(cooking.spokenStepAr, contains('الخطوة 2 من 3'));

      SukoonCookingVoiceOutcome out = cooking.applyVoiceText(
        'فاضل قد إيه',
        now,
      );
      expect(out.handled, isTrue);
      expect(out.spokenReplyAr, contains('فاضل 7 دقائق'));
      cooking = out.live;

      out = cooking.applyVoiceText('كرر', now);
      expect(out.live.repeatCount, 1);
      expect(out.spokenReplyAr, contains('يتسبّك'));
      cooking = out.live;

      out = cooking.applyVoiceText('وقف المؤقت', now);
      expect(out.live.isPaused, isTrue);
      expect(
        out.live.remainingAt(now.add(const Duration(hours: 1))),
        const Duration(minutes: 7, seconds: 24),
      );
      cooking = out.live;

      out = cooking.applyVoiceText('كمل المؤقت', now);
      expect(out.live.isPaused, isFalse);
      expect(out.live.isTimerRunning, isTrue);
      cooking = out.live;

      out = cooking.applyVoiceText('اللي بعده', now);
      expect(out.live.currentStepIndex, 2);
      expect(out.live.isLastStep, isTrue);
      cooking = out.live;

      out = cooking.applyVoiceText('ارجع', now);
      expect(out.live.currentStepIndex, 1);
      cooking = out.live;

      out = cooking.applyVoiceText('اللي بعده', now);
      out = out.live.applyVoiceText('اللي بعده', now); // past last
      expect(out.live.isFinished, isTrue);
      expect(out.spokenReplyAr, contains('بالهنا'));
    });

    test('unknown intent changes nothing but answers with options', () {
      final SukoonCookingVoiceLive cooking = SukoonCookingVoiceLive.sample(now);
      final SukoonCookingVoiceOutcome out = cooking.applyVoiceText(
        'افتح الشباك',
        now,
      );
      expect(out.handled, isFalse);
      expect(out.live.currentStepIndex, cooking.currentStepIndex);
      expect(out.spokenReplyAr, contains('ما فهمتش'));
      expect(out.live.lastIntent, SukoonCookingVoiceIntent.unknown);
    });

    test('previous at first step and JSON round-trip', () {
      final SukoonCookingVoiceLive cooking = SukoonCookingVoiceLive(
        id: 'c1',
        recipeAr: 'شوربة',
        steps: const <SukoonCookingStep>[
          SukoonCookingStep(
            titleAr: 'اغلي المية',
            duration: Duration(minutes: 5),
          ),
          SukoonCookingStep(
            titleAr: 'حط الخضار',
            duration: Duration(minutes: 10),
          ),
        ],
      ).startedAt(now);
      final SukoonCookingVoiceOutcome out = cooking.applyVoiceText(
        'السابق',
        now,
      );
      expect(out.handled, isFalse);
      expect(out.live.currentStepIndex, 0);

      final SukoonCookingVoiceLive back = SukoonCookingVoiceLive.fromJson(
        cooking.toJson(),
      );
      expect(back.recipeAr, 'شوربة');
      expect(back.steps.length, 2);
      expect(back.stepEndsAt, cooking.stepEndsAt);
      expect(back.handsFree, isTrue);
    });
  });

  group('widgets smoke', () {
    Future<void> pump(WidgetTester tester, Widget child) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: const Color(0xFF101410),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: child,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('alignment editor renders and nudges via chips', (
      WidgetTester tester,
    ) async {
      final SukoonLyricsAlignmentEditor e = editor();
      await pump(tester, SukoonLyricsAlignmentEditorView(editor: e));
      expect(find.textContaining('مترجم 2 من 3'), findsOneWidget);
      expect(find.text('بدون ترجمة لسه'), findsOneWidget);
      await tester.tap(find.text('+100 مللي').first);
      await tester.pump();
      expect(e.lineAt(0).offsetMs, 100);
      expect(find.text('+100 مللي'), findsWidgets);
    });

    testWidgets('remote duet + weekly taste cards render', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        Column(
          children: <Widget>[
            SukoonRemoteDuetCard(session: SukoonRemoteDuetSession.sample()),
            const SizedBox(height: 16),
            SukoonWeeklyTasteCard(
              profile: SukoonWeeklyTasteProfile.sample(now),
              now: now,
            ),
          ],
        ),
      );
      expect(find.textContaining('ابعت الدعوة'), findsOneWidget);
      expect(find.textContaining('طرب'), findsWidgets);
    });

    testWidgets('live pills and cards render without overflow', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonMapEtaPill(eta: SukoonMapEtaLive.sample(now)),
            const SizedBox(height: 12),
            SukoonMapEtaCard(eta: SukoonMapEtaLive.sample(now)),
            const SizedBox(height: 12),
            const SukoonHeartRatePill(heartRate: SukoonHeartRateLive.sample),
            const SizedBox(height: 12),
            const SukoonHeartRateCard(heartRate: SukoonHeartRateLive.sample),
            const SizedBox(height: 12),
            SukoonCookingVoicePill(
              cooking: SukoonCookingVoiceLive.sample(now),
              now: now,
            ),
            const SizedBox(height: 12),
            SukoonCookingVoiceCard(
              cooking: SukoonCookingVoiceLive.sample(now),
              now: now,
            ),
          ],
        ),
      );
      expect(find.textContaining('بيت ماما'), findsWidgets);
      expect(find.textContaining('118 نبضة'), findsWidgets);
      expect(find.textContaining('يتسبّك'), findsWidgets);
      expect(find.textContaining('بدون لمس'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
