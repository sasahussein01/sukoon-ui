// Sukoon UI v26 part B — smart feature logic tests.
// Rejection learning, what-if timeline, sleep debt, reply templates,
// duet rooms, weekly share playlist, multimodal ETA, parallel cooking.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_smart_v26.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 26, 17);

  group('rejection learner', () {
    test('untouched factors weigh 1 and summary is honest', () {
      final SukoonRejectionLearner l = SukoonRejectionLearner(clock: () => now);
      for (final SukoonExplanationFactor f in SukoonExplanationFactor.values) {
        expect(l.weightFor(f), 1);
      }
      expect(l.topRejectedFactor(), isNull);
      expect(l.summaryAr(), contains('لسه ما اتعلمناش'));
      expect(l.verdictCount, 0);
    });

    test('rejections demote a factor, acceptances lift it a little', () {
      final SukoonRejectionLearner l = SukoonRejectionLearner(clock: () => now);
      l.recordRejection(SukoonExplanationFactor.timing, at: now);
      expect(l.weightFor(SukoonExplanationFactor.timing), closeTo(0.82, 1e-9));
      l.recordRejection(SukoonExplanationFactor.timing, at: now);
      expect(l.weightFor(SukoonExplanationFactor.timing), closeTo(0.64, 1e-9));
      l.recordAcceptance(SukoonExplanationFactor.relevance, at: now);
      expect(
        l.weightFor(SukoonExplanationFactor.relevance),
        closeTo(1.06, 1e-9),
      );
      expect(l.rejectionCount, 2);
      expect(l.acceptanceCount, 1);
      expect(l.topRejectedFactor(), SukoonExplanationFactor.timing);
      expect(l.rankedFactors().first, SukoonExplanationFactor.relevance);
      expect(l.rankedFactors().last, SukoonExplanationFactor.timing);
    });

    test('weights are clamped, never silenced or runaway', () {
      final SukoonRejectionLearner l = SukoonRejectionLearner(clock: () => now);
      for (int i = 0; i < 40; i++) {
        l.recordRejection(SukoonExplanationFactor.frequency, at: now);
        l.recordAcceptance(SukoonExplanationFactor.senderTrust, at: now);
      }
      expect(l.weightFor(SukoonExplanationFactor.frequency), l.minWeight);
      expect(l.weightFor(SukoonExplanationFactor.senderTrust), l.maxWeight);
    });

    test('influence decays with the half-life', () {
      final SukoonRejectionLearner l = SukoonRejectionLearner(
        halfLifeDays: 14,
        clock: () => now,
      );
      l.recordRejection(
        SukoonExplanationFactor.timing,
        at: now.subtract(const Duration(days: 14)),
      );
      // One half-life old: pressure 0.5 -> weight 1 - 0.18*0.5.
      expect(
        l.rejectionPressure(SukoonExplanationFactor.timing),
        closeTo(0.5, 1e-6),
      );
      expect(l.weightFor(SukoonExplanationFactor.timing), closeTo(0.91, 1e-6));
      final double fresh = SukoonRejectionLearner(clock: () => now)
          .weightFor(SukoonExplanationFactor.timing, now: now);
      expect(fresh, 1);
    });

    test('strength scales the lesson and is clamped to 0..2', () {
      final SukoonRejectionLearner l = SukoonRejectionLearner(clock: () => now);
      l.recordRejection(
        SukoonExplanationFactor.quietHours,
        at: now,
        strength: 99,
      );
      expect(l.verdicts.single.strength, 2);
      expect(
        l.weightFor(SukoonExplanationFactor.quietHours),
        closeTo(1 - 0.36, 1e-9),
      );
    });

    test('adjustedScore blends with learned weights', () {
      final SukoonRejectionLearner l = SukoonRejectionLearner(clock: () => now);
      const Map<SukoonExplanationFactor, double> scores =
          <SukoonExplanationFactor, double>{
            SukoonExplanationFactor.timing: 1,
            SukoonExplanationFactor.relevance: 0,
          };
      expect(l.adjustedScore(scores), closeTo(0.5, 1e-9));
      for (int i = 0; i < 5; i++) {
        l.recordRejection(SukoonExplanationFactor.timing, at: now);
      }
      // Timing demoted -> the zero relevance drags the blend down.
      expect(l.adjustedScore(scores), lessThan(0.35));
      expect(l.adjustedScore(const <SukoonExplanationFactor, double>{}), 0);
    });

    test('normalized weights sum to 1; lead explanation avoids rejected', () {
      final SukoonRejectionLearner l = SukoonRejectionLearner(clock: () => now);
      for (int i = 0; i < 4; i++) {
        l.recordRejection(SukoonExplanationFactor.timing, at: now);
      }
      final double sum = l.normalizedWeights().values.fold<double>(
        0,
        (a, b) => a + b,
      );
      expect(sum, closeTo(1, 1e-9));
      expect(
        l.leadExplanationAr(
          candidates: const <SukoonExplanationFactor>[
            SukoonExplanationFactor.timing,
            SukoonExplanationFactor.relevance,
          ],
        ),
        SukoonExplanationFactor.relevance.explanationAr,
      );
      expect(l.summaryAr(), contains('التوقيت'));
      expect(l.summaryAr(), contains('٪'));
    });

    test('JSON round-trips and bad data never throws', () {
      final SukoonRejectionLearner l = SukoonRejectionLearner(clock: () => now);
      l.recordRejection(SukoonExplanationFactor.contentType, at: now);
      l.recordAcceptance(SukoonExplanationFactor.relevance, at: now);
      final SukoonRejectionLearner restored = SukoonRejectionLearner.decode(
        l.encode(),
        clock: () => now,
      );
      expect(restored.verdictCount, 2);
      expect(
        restored.weightFor(SukoonExplanationFactor.contentType),
        closeTo(l.weightFor(SukoonExplanationFactor.contentType), 1e-9),
      );
      expect(SukoonRejectionLearner.decode('not json').verdictCount, 0);
      expect(
        SukoonRejectionLearner.fromJson(<String, Object?>{
          'verdicts': <Object?>[
            <String, Object?>{'factor': 'nope', 'at': 'x'},
            'garbage',
          ],
        }).verdictCount,
        0,
      );
      l.reset();
      expect(l.verdictCount, 0);
    });
  });

  group('what-if timeline', () {
    SukoonWhatIfTimeline timeline({SukoonRejectionLearner? learner}) =>
        SukoonWhatIfTimeline(
          hourlyActivity: const <int, double>{
            8: 0.3,
            9: 0.5,
            12: 0.6,
            19: 0.95,
            20: 1,
            21: 0.9,
            22: 0.5,
            23: 0.2,
          },
          relevance: 0.8,
          senderTrust: 0.7,
          quietHours: const <int>{22, 23},
          learner: learner,
          now: now,
        );

    test('simulates 8..23 inclusive, scores bounded', () {
      final List<SukoonWhatIfSlot> slots = timeline().simulate();
      expect(slots.length, 16);
      expect(slots.first.hour, 8);
      expect(slots.last.hour, 23);
      for (final SukoonWhatIfSlot s in slots) {
        expect(s.score, inInclusiveRange(0, 100));
        expect(s.reasonsAr, isNotEmpty);
      }
    });

    test('peak activity wins, quiet hours are capped', () {
      final SukoonWhatIfTimeline t = timeline();
      expect(t.bestSlot.hour, 20);
      expect(t.simulateHour(22).isQuiet, isTrue);
      expect(t.simulateHour(22).score, lessThanOrEqualTo(12));
      expect(t.simulateHour(22).verdictAr, contains('هدوء'));
      expect(t.improvementVs(8), greaterThan(0));
      expect(t.improvementVs(20), 0);
      expect(t.summaryAr(insteadOfHour: 8), contains('أحسن'));
      expect(t.summaryAr(insteadOfHour: 20), contains('أصلًا'));
    });

    test('best window is contiguous and labelled', () {
      final List<SukoonWhatIfSlot> window = timeline().bestWindow();
      expect(window.length, 2);
      expect(window[1].hour, window[0].hour + 1);
      expect(window.map((s) => s.hour), contains(20));
      expect(timeline().bestWindowLabelAr, contains('أفضل نافذة'));
      expect(timeline().bestWindow(windowHours: 99).length, 16);
    });

    test('recent notifications and rejected timing change scores', () {
      final SukoonWhatIfTimeline spammed = SukoonWhatIfTimeline(
        hourlyActivity: const <int, double>{20: 1},
        recentNotificationsAtHour: const <int, int>{20: 3},
        now: now,
      );
      final SukoonWhatIfTimeline clean = SukoonWhatIfTimeline(
        hourlyActivity: const <int, double>{20: 1},
        now: now,
      );
      expect(
        spammed.simulateHour(20).score,
        lessThan(clean.simulateHour(20).score),
      );
      expect(spammed.simulateHour(20).reasonsAr.join(), contains('إشعار'));

      final SukoonRejectionLearner learner = SukoonRejectionLearner(
        clock: () => now,
      );
      for (int i = 0; i < 5; i++) {
        learner.recordRejection(SukoonExplanationFactor.timing, at: now);
      }
      // With timing distrusted, the activity gap matters less.
      final double gapBefore =
          timeline().simulateHour(20).score - timeline().simulateHour(8).score;
      final double gapAfter =
          timeline(learner: learner).simulateHour(20).score -
          timeline(learner: learner).simulateHour(8).score;
      expect(gapAfter, lessThan(gapBefore));
    });

    test('hour labels are Arabic and wrap', () {
      expect(sukoonV26HourLabelAr(8), '8 صباحًا');
      expect(sukoonV26HourLabelAr(20), '8 مساءً');
      expect(sukoonV26HourLabelAr(12), '12 ظهرًا');
      expect(sukoonV26ClockLabel(23 * 60 + 30), '23:30');
      expect(sukoonV26ClockLabel(1500), '01:00');
      expect(sukoonV26ClockLabel(-30), '23:30');
    });
  });

  group('sleep debt', () {
    SukoonSleepDebt debt() => SukoonSleepDebt(
      nights: <SukoonSleepNight>[
        SukoonSleepNight(date: DateTime(2026, 12, 24), actualHours: 6), // -2
        SukoonSleepNight(
          date: DateTime(2026, 12, 25),
          actualHours: 6.5,
        ), // -1.5
        SukoonSleepNight(date: DateTime(2026, 12, 26), actualHours: 7), // -1
      ],
      needHours: 8,
      currentBedtimeMinutes: 23 * 60 + 30,
      wakeMinutes: 7 * 60,
    );

    test('raw and recency-weighted debt', () {
      final SukoonSleepDebt d = debt();
      expect(d.rawDebtHours, closeTo(4.5, 1e-9));
      // Weighted: 1 + 1.5*0.85 + 2*0.85^2 = 3.72
      expect(d.debtHours, closeTo(1 + 1.275 + 1.445, 1e-6));
      expect(d.averageActualHours, closeTo(6.5, 1e-9));
      expect(d.severityLabelAr, contains('متوسط'));
      expect(d.severity, inInclusiveRange(0, 1));
    });

    test('surplus offsets debt and never goes negative', () {
      final SukoonSleepDebt d = SukoonSleepDebt(
        nights: <SukoonSleepNight>[
          SukoonSleepNight(date: DateTime(2026, 12, 25), actualHours: 10),
          SukoonSleepNight(date: DateTime(2026, 12, 26), actualHours: 9),
        ],
      );
      expect(d.debtHours, 0);
      expect(d.surplusHours, 3);
      expect(d.severityLabelAr, 'مفيش دين نوم');
      expect(d.summaryAr(), contains('متوازن'));
    });

    test('per-night need overrides the default', () {
      final SukoonSleepDebt d = SukoonSleepDebt(
        nights: <SukoonSleepNight>[
          SukoonSleepNight(
            date: DateTime(2026, 12, 26),
            actualHours: 7,
            needHours: 7,
          ),
        ],
        needHours: 9,
      );
      expect(d.debtHours, 0);
    });

    test('recommendation shifts at most 15 minutes earlier', () {
      final SukoonSleepDebt d = debt();
      expect(d.shiftTonightMinutes, 15);
      expect(d.recommendedBedtimeLabel, '23:15');
      expect(d.idealBedtimeMinutes % 1440, 23 * 60); // 07:00 - 8h
    });

    test('plan shifts <=15/day, repays, and terminates', () {
      final SukoonSleepDebt d = debt();
      final List<SukoonSleepPlanDay> plan = d.plan();
      expect(plan, isNotEmpty);
      int prev = d.currentBedtimeMinutes;
      for (final SukoonSleepPlanDay day in plan) {
        expect((day.bedtimeMinutes - prev).abs(), lessThanOrEqualTo(15));
        prev = day.bedtimeMinutes;
      }
      expect(plan.last.projectedDebtHoursAfter, lessThan(d.debtHours));
      expect(d.nightsToRepay, plan.length);
      expect(d.planAr().first, contains('النهاردة'));
      expect(d.summaryAr(), contains('دين نوم'));
      expect(d.summaryAr(), contains('15 دقيقة'));
    });

    test('after-midnight bedtime arithmetic wraps correctly', () {
      final SukoonSleepDebt d = SukoonSleepDebt(
        nights: <SukoonSleepNight>[
          SukoonSleepNight(date: DateTime(2026, 12, 26), actualHours: 5),
        ],
        currentBedtimeMinutes: 30, // 00:30
        wakeMinutes: 7 * 60,
      );
      expect(d.shiftTonightMinutes, 15);
      expect(d.recommendedBedtimeLabel, '00:15');
    });

    test('empty history is honest', () {
      final SukoonSleepDebt d = SukoonSleepDebt(
        nights: const <SukoonSleepNight>[],
      );
      expect(d.debtHours, 0);
      expect(d.summaryAr(), contains('لسه ما سجلناش'));
      expect(d.plan(), isNotEmpty);
    });
  });

  group('reply templates', () {
    final SukoonReplyTemplatePackV26 pack = SukoonReplyTemplatePackV26();

    test('pack covers 5 categories x 3 tones x 2 phrasings', () {
      expect(pack.templates.length, 30);
      for (final SukoonReplyCategory c in SukoonReplyCategory.values) {
        expect(pack.byCategory(c).length, 6, reason: c.labelAr);
        for (final SukoonReplyTone t in SukoonReplyTone.values) {
          expect(
            pack.templates.where((x) => x.category == c && x.tone == t).length,
            2,
            reason: '${c.labelAr}/${t.labelAr}',
          );
        }
      }
      expect(
        pack.templates.map((t) => t.id).toSet().length,
        pack.templates.length,
      );
    });

    test('fill replaces variables, missing stays visible', () {
      final SukoonReplyTemplate t = pack.templates.firstWhere(
        (x) => x.id == 'appt-friendly-1',
      );
      expect(t.usesName, isTrue);
      expect(t.usesTime, isTrue);
      expect(
        t.fill(name: 'سارة', time: 'بكرة 8 مساءً'),
        'تمام يا سارة، نتقابل بكرة 8 مساءً إن شاء الله، مستنيك!',
      );
      expect(t.fill(), contains('{name}'));
      expect(
        t.fill(fallbackName: 'صديقي', fallbackTime: 'قريب'),
        isNot(contains('{')),
      );
    });

    test('category detection from Arabic context', () {
      expect(
        pack.detectCategory('الاجتماع بكرة الساعة كام؟ نتقابل فين'),
        SukoonReplyCategory.appointment,
      );
      expect(
        pack.detectCategory('آسف على التأخير، أنا غلطان'),
        SukoonReplyCategory.apology,
      );
      expect(
        pack.detectCategory('ماما بتقولك تعالى البيت'),
        SukoonReplyCategory.family,
      );
      expect(pack.detectCategory('xyz'), isNull);
    });

    test('normalisation folds hamza/taa-marbuta/diacritics', () {
      expect(sukoonV26NormalizeAr('أَسْف'), sukoonV26NormalizeAr('اسف'));
      expect(sukoonV26NormalizeAr('مقابلة'), sukoonV26NormalizeAr('مقابله'));
      expect(
        pack.detectCategory('شكرًا على المساعدة الجميلة'),
        SukoonReplyCategory.thanks,
      );
    });

    test('ranking prefers matching category, tone and keywords', () {
      final List<SukoonRankedReply> ranked = pack.rank(
        'المدير عايز التقرير والتسليم بكرة',
        preferredTone: SukoonReplyTone.formal,
        name: 'أستاذ كريم',
        time: 'بكرة الصبح',
      );
      expect(ranked.first.template.category, SukoonReplyCategory.work);
      expect(ranked.first.template.tone, SukoonReplyTone.formal);
      expect(ranked.first.filledTextAr, contains('أستاذ كريم'));
      expect(ranked.first.matchedKeywordsAr, isNotEmpty);
      for (int i = 1; i < ranked.length; i++) {
        expect(ranked[i - 1].score, greaterThanOrEqualTo(ranked[i].score));
      }
      final List<String> suggestions = pack.suggest(
        'تسلم على الهدية الجميلة',
        name: 'نور',
      );
      expect(suggestions.length, 3);
      expect(suggestions.first, contains('نور'));
    });

    test('explicit category overrides detection', () {
      final List<SukoonRankedReply> ranked = pack.rank(
        'الاجتماع بكرة',
        category: SukoonReplyCategory.family,
        limit: 30,
      );
      expect(ranked.first.template.category, SukoonReplyCategory.family);
      expect(pack.rank('أي حاجة', limit: 0), isEmpty);
    });
  });

  group('duet room', () {
    SukoonDuetRoom room() {
      final SukoonDuetRoom r = SukoonDuetRoom(titleAr: 'ليلة الخميس');
      r.addSinger(
        const SukoonDuetRoomSinger(
          id: 'a',
          nameAr: 'ليان',
          part: SukoonDuetPart.harmony,
          latencyMs: 40,
        ),
      );
      r.addSinger(
        const SukoonDuetRoomSinger(
          id: 'b',
          nameAr: 'عمر',
          part: SukoonDuetPart.lead,
          latencyMs: 180,
        ),
      );
      r.addSinger(
        const SukoonDuetRoomSinger(
          id: 'c',
          nameAr: 'سارة',
          part: SukoonDuetPart.bass,
          latencyMs: 60,
        ),
      );
      return r;
    }

    test('caps at 6 singers and rejects duplicates', () {
      final SukoonDuetRoom r = SukoonDuetRoom(titleAr: 'x');
      for (int i = 0; i < 6; i++) {
        expect(
          r.addSinger(SukoonDuetRoomSinger(id: 's$i', nameAr: 'مغني $i')),
          isTrue,
        );
      }
      expect(r.isFull, isTrue);
      expect(
        r.addSinger(const SukoonDuetRoomSinger(id: 's6', nameAr: 'زيادة')),
        isFalse,
      );
      expect(
        r.addSinger(const SukoonDuetRoomSinger(id: 's0', nameAr: 'مكرر')),
        isFalse,
      );
      expect(r.singerCount, 6);
      expect(r.removeSinger('s0'), isTrue);
      expect(r.removeSinger('nope'), isFalse);
      expect(
        r.addSinger(const SukoonDuetRoomSinger(id: 's6', nameAr: 'زيادة')),
        isTrue,
      );
    });

    test('turn order by part then join order, wraps around', () {
      final SukoonDuetRoom r = room();
      expect(
        r.turnOrder().map((s) => s.id).toList(),
        <String>['b', 'a', 'c'], // lead, harmony, bass
      );
      expect(r.nextTurn()!.id, 'b');
      expect(r.nextTurn('b')!.id, 'a');
      expect(r.nextTurn('c')!.id, 'b');
      expect(r.nextTurn('unknown')!.id, 'b');
      expect(SukoonDuetRoom(titleAr: 'فاضية').nextTurn(), isNull);
      expect(r.assignPart('c', SukoonDuetPart.lead), isTrue);
      expect(r.turnOrder().first.id, 'b'); // joined before c
      expect(r.assignPart('nope', SukoonDuetPart.lead), isFalse);
    });

    test('latency fairness: buffer, index, compensation', () {
      final SukoonDuetRoom r = room();
      expect(r.recommendedBufferMs, 180);
      expect(r.fairnessIndex, closeTo(1 - 140 / 300, 1e-9));
      expect(r.fairnessLabelAr, contains('التعويض'));
      // Omar (180ms) heard 90ms late: half his latency forgiven.
      final SukoonDuetTurnScore score = r.recordScore(
        'b',
        rawScore: 80,
        timingErrorMs: 90,
      )!;
      expect(score.compensatedErrorMs, 0);
      expect(score.adjustedScore, closeTo(83.6, 1e-9));
      // Lian (40ms) with the same error keeps most of it.
      final SukoonDuetTurnScore score2 = r.recordScore(
        'a',
        rawScore: 80,
        timingErrorMs: 90,
      )!;
      expect(score2.compensatedErrorMs, 70);
      expect(score2.adjustedScore, lessThan(score.adjustedScore));
      expect(r.recordScore('ghost', rawScore: 1, timingErrorMs: 0), isNull);
      expect(r.setLatency('b', -5), isTrue);
      expect(r.singerById('b')!.latencyMs, 0);
    });

    test('leaderboard averages adjusted scores, unsung sink last', () {
      final SukoonDuetRoom r = room();
      r.recordScore('a', rawScore: 90, timingErrorMs: 0);
      r.recordScore('a', rawScore: 80, timingErrorMs: 0);
      r.recordScore('b', rawScore: 95, timingErrorMs: 0);
      final List<SukoonDuetStanding> board = r.leaderboard();
      expect(board.map((s) => s.singer.id).toList(), <String>['b', 'a', 'c']);
      expect(board[1].averageAdjusted, closeTo(85, 1e-9));
      expect(board[1].bestAdjusted, 90);
      expect(board.last.turns, 0);
      expect(board.last.labelAr, contains('لسه ما غنّاش'));
      expect(board.first.rank, 1);
      expect(r.summaryAr(), contains('عمر'));
      r.removeSinger('b');
      expect(r.scores.where((s) => s.singerId == 'b'), isEmpty);
    });
  });

  group('weekly share playlist', () {
    List<SukoonShareTrack> library() => const <SukoonShareTrack>[
      SukoonShareTrack(
        id: '1',
        titleAr: 'ليل الحارة',
        artistAr: 'فرقة النور',
        genreAr: 'طربي',
        moodAr: 'هادي',
        plays: 20,
        likes: 5,
        durationMinutes: 4,
      ),
      SukoonShareTrack(
        id: '2',
        titleAr: 'صبح جديد',
        artistAr: 'فرقة النور',
        genreAr: 'طربي',
        moodAr: 'مبهج',
        plays: 18,
        likes: 4,
        durationMinutes: 3,
      ),
      SukoonShareTrack(
        id: '3',
        titleAr: 'تالتة لنفس الفنان',
        artistAr: 'فرقة النور',
        genreAr: 'طربي',
        plays: 30,
        likes: 9,
        durationMinutes: 3,
      ),
      SukoonShareTrack(
        id: '4',
        titleAr: 'نبض المدينة',
        artistAr: 'ريم',
        genreAr: 'بوب',
        moodAr: 'مبهج',
        plays: 15,
        likes: 6,
        durationMinutes: 3.5,
      ),
      SukoonShareTrack(
        id: '5',
        titleAr: 'أغنية بتتخطى',
        artistAr: 'حد',
        genreAr: 'بوب',
        plays: 2,
        skips: 10,
      ),
    ];

    test('builds from taste with artist cap, skips excluded', () {
      final SukoonWeeklySharePlaylist p =
          SukoonWeeklySharePlaylist.buildFromTaste(library(), limit: 10);
      expect(p.tracks.map((t) => t.id), isNot(contains('5')));
      expect(
        p.tracks.where((t) => t.artistAr == 'فرقة النور').length,
        lessThanOrEqualTo(2),
      );
      // Highest taste first overall, genres interleaved after.
      expect(p.tracks.first.id, '3');
      expect(p.tracks[1].genreAr, isNot(p.tracks[0].genreAr));
      expect(p.trackCount, 3);
    });

    test('share text and JSON round-trip', () {
      final SukoonWeeklySharePlaylist p =
          SukoonWeeklySharePlaylist.buildFromTaste(
            library(),
            titleAr: 'أسبوعي الهادي',
          );
      final String text = p.shareTextAr();
      expect(text, contains('أسبوعي الهادي'));
      expect(text, contains('1.'));
      expect(text, contains('Sukoon UI'));
      expect(p.totalDurationMinutes, greaterThan(0));
      expect(p.durationLabelAr, contains('دقيقة'));
      final SukoonWeeklySharePlaylist? restored =
          SukoonWeeklySharePlaylist.decode(p.encode());
      expect(restored, isNotNull);
      expect(
        restored!.tracks.map((t) => t.id).toList(),
        p.tracks.map((t) => t.id).toList(),
      );
      expect(SukoonWeeklySharePlaylist.decode('{bad'), isNull);
    });

    test('empty library is honest', () {
      final SukoonWeeklySharePlaylist p =
          SukoonWeeklySharePlaylist.buildFromTaste(const <SukoonShareTrack>[]);
      expect(p.isEmpty, isTrue);
      expect(p.shareTextAr(), contains('فاضية'));
      expect(p.dominantMoodAr, isNull);
    });
  });

  group('multimodal ETA', () {
    test('total = legs + waits + transfer buffers', () {
      final SukoonMultimodalEta eta = SukoonMultimodalEta.sample(now);
      // 6 + (18+4) + (9+3) + 2 transfers * 3 = 46
      expect(eta.totalMinutes, 46);
      expect(eta.transferCount, 2);
      expect(eta.arrivalAt, now.add(const Duration(minutes: 46)));
      expect(eta.chainLabelAr, 'مشي ← مترو ← سيارة');
      expect(eta.summaryAr(), contains('46 دقيقة'));
      expect(eta.totalDistanceKm, closeTo(12.7, 1e-9));
    });

    test('confidence blends reliability and transfer risk', () {
      final SukoonMultimodalEta calm = SukoonMultimodalEta(
        legs: const <SukoonEtaLeg>[
          SukoonEtaLeg(
            mode: SukoonTravelMode.metro,
            minutes: 20,
            reliability: 0.95,
          ),
        ],
      );
      expect(calm.transferRisk, 0);
      expect(calm.transferRiskLabelAr, 'من غير تبديل');
      expect(calm.confidence, closeTo(0.95, 1e-9));
      expect(calm.confidenceLabelAr, 'ثقة عالية');

      final SukoonMultimodalEta risky = SukoonMultimodalEta(
        transferBufferMinutes: 0,
        legs: const <SukoonEtaLeg>[
          SukoonEtaLeg(
            mode: SukoonTravelMode.ride,
            minutes: 15,
            reliability: 0.4,
          ),
          SukoonEtaLeg(
            mode: SukoonTravelMode.metro,
            minutes: 20,
            waitMinutes: 0,
            reliability: 0.9,
          ),
        ],
      );
      expect(risky.transferRisk, greaterThan(0.4));
      expect(risky.transferRiskLabelAr, contains('ضيّق'));
      expect(risky.tightestTransferIndex, 1);
      expect(risky.confidence, lessThan(0.65));
      expect(risky.uncertaintyMinutes, greaterThan(calm.uncertaintyMinutes));
      expect(calm.minutesSavedVs(risky), 15); // 20 min vs 35 min
    });

    test('same-mode legs are not transfers; empty is honest', () {
      final SukoonMultimodalEta eta = SukoonMultimodalEta(
        legs: const <SukoonEtaLeg>[
          SukoonEtaLeg(mode: SukoonTravelMode.walk, minutes: 5),
          SukoonEtaLeg(mode: SukoonTravelMode.walk, minutes: 5),
        ],
      );
      expect(eta.transferCount, 0);
      expect(eta.totalMinutes, 10);
      final SukoonMultimodalEta empty = SukoonMultimodalEta(
        legs: const <SukoonEtaLeg>[],
      );
      expect(empty.confidence, 0);
      expect(empty.summaryAr(), contains('مفيش طريق'));
      expect(empty.arrivalAt, isNull);
    });
  });

  group('parallel cooking', () {
    SukoonParallelCooking cooking() => SukoonParallelCooking(
      clock: () => now,
      timers: <SukoonCookingTimer>[
        const SukoonCookingTimer(
          id: 'chicken',
          labelAr: 'فراخ في الفرن',
          duration: Duration(minutes: 45),
          temperatureC: 200,
        ),
        const SukoonCookingTimer(
          id: 'rice',
          labelAr: 'رز',
          duration: Duration(minutes: 20),
        ),
        const SukoonCookingTimer(
          id: 'salad',
          labelAr: 'سلطة',
          duration: Duration(minutes: 10),
        ),
      ],
    );

    test('add/start/reset with duplicate protection', () {
      final SukoonParallelCooking c = cooking();
      expect(
        c.addTimer(
          const SukoonCookingTimer(
            id: 'rice',
            labelAr: 'مكرر',
            duration: Duration(minutes: 1),
          ),
        ),
        isFalse,
      );
      expect(c.start('rice', at: now), isTrue);
      expect(c.start('ghost'), isFalse);
      expect(c.timerById('rice')!.isStarted, isTrue);
      expect(c.reset('rice'), isTrue);
      expect(c.timerById('rice')!.isStarted, isFalse);
      expect(c.removeTimer('salad'), isTrue);
      expect(c.timerCount, 2);
    });

    test('next finishing, progress, done detection', () {
      final SukoonParallelCooking c = cooking();
      c.start('chicken', at: now.subtract(const Duration(minutes: 30)));
      c.start('rice', at: now.subtract(const Duration(minutes: 12)));
      // Rice finishes in 8, chicken in 15.
      expect(c.nextFinishing(now: now)!.id, 'rice');
      expect(c.finishingOrder(now: now).map((t) => t.id).toList(), <String>[
        'rice',
        'chicken',
      ]);
      expect(c.timerById('rice')!.remainingAt(now), const Duration(minutes: 8));
      expect(c.timerById('rice')!.progressAt(now), closeTo(0.6, 1e-9));
      expect(c.timerById('rice')!.remainingLabelAr(now), contains('8 دقيقة'));
      final DateTime later = now.add(const Duration(minutes: 9));
      expect(c.doneAt(later).map((t) => t.id), contains('rice'));
      expect(c.timerById('rice')!.remainingLabelAr(later), contains('خلص'));
      expect(c.allDone, isFalse);
      expect(c.summaryAr(now: now), contains('رز'));
      expect(c.lastFinishAt, now.add(const Duration(minutes: 15)));
    });

    test('staggered plan works backwards from serving time', () {
      final SukoonParallelCooking c = cooking();
      final DateTime serve = DateTime(2026, 12, 26, 20);
      final List<SukoonCookingStartStep> steps = c.staggeredPlan(serve);
      expect(steps.map((s) => s.timer.id).toList(), <String>[
        'chicken',
        'rice',
        'salad',
      ]);
      expect(steps.first.startAt, DateTime(2026, 12, 26, 19, 15));
      expect(steps.last.startAt, DateTime(2026, 12, 26, 19, 50));
      for (final SukoonCookingStartStep s in steps) {
        expect(s.finishAt, serve);
        expect(s.labelAr, contains(s.timer.labelAr));
      }
      expect(steps.first.labelAr, contains('200°'));
      expect(c.planSpan(), const Duration(minutes: 45));
      expect(
        c.staggeredPlan(serve, restMinutes: 5).first.finishAt,
        serve.subtract(const Duration(minutes: 5)),
      );
      expect(c.summaryAr(now: now, serveAt: serve), contains('19:15'));
    });

    test('empty cooking is honest; sample has a next finisher', () {
      final SukoonParallelCooking empty = SukoonParallelCooking(
        clock: () => now,
      );
      expect(empty.nextFinishing(), isNull);
      expect(empty.summaryAr(), contains('مفيش مؤقتات'));
      expect(empty.staggeredPlan(now), isEmpty);
      final SukoonParallelCooking sample = SukoonParallelCooking.sample(
        startedAt: now,
      );
      expect(sample.timerCount, 3);
      expect(sample.nextFinishing(now: now)!.id, 'rice');
    });
  });

  group('widgets render (RTL, calm glass)', () {
    Future<void> pump(WidgetTester tester, Widget child) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: SingleChildScrollView(child: child)),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('learner card + what-if timeline', (tester) async {
      final SukoonRejectionLearner learner = SukoonRejectionLearner(
        clock: () => now,
      );
      learner.recordRejection(SukoonExplanationFactor.timing, at: now);
      SukoonExplanationFactor? rejected;
      await pump(
        tester,
        Column(
          children: <Widget>[
            SukoonRejectionLearnerCard(
              learner: learner,
              now: now,
              onReject: (f) => rejected = f,
            ),
            SukoonWhatIfTimelineView(
              timeline: SukoonWhatIfTimeline(
                hourlyActivity: const <int, double>{20: 1, 8: 0.2},
                quietHours: const <int>{23},
                learner: learner,
                now: now,
              ),
              selectedHour: 20,
            ),
          ],
        ),
      );
      expect(find.text('اتعلمنا من رفضك'), findsOneWidget);
      expect(find.text('ماذا لو بعتنا في وقت تاني؟'), findsOneWidget);
      await tester.tap(find.text('مش ده السبب').first);
      expect(rejected, isNotNull);
    });

    testWidgets('sleep debt card', (tester) async {
      await pump(
        tester,
        SukoonSleepDebtCard(
          sleepDebt: SukoonSleepDebt(
            nights: <SukoonSleepNight>[
              SukoonSleepNight(date: DateTime(2026, 12, 26), actualHours: 6),
            ],
          ),
        ),
      );
      expect(find.text('دين النوم'), findsOneWidget);
      expect(find.textContaining('نام النهاردة'), findsOneWidget);
    });

    testWidgets('reply chips pick a filled reply', (tester) async {
      String? picked;
      await pump(
        tester,
        SukoonReplyTemplateChips(
          pack: SukoonReplyTemplatePackV26(),
          contextAr: 'نتقابل بكرة؟ الاجتماع الساعة 8',
          name: 'سارة',
          time: 'بكرة 8 مساءً',
          onPick: (text) => picked = text,
        ),
      );
      expect(find.text('ردود جاهزة'), findsOneWidget);
      expect(find.text('موعد'), findsWidgets);
      await tester.tap(find.textContaining('سارة').first);
      expect(picked, isNotNull);
      expect(picked, contains('سارة'));
    });

    testWidgets('duet room + playlist views', (tester) async {
      final SukoonDuetRoom room = SukoonDuetRoom(titleAr: 'ليلة الخميس');
      room.addSinger(
        const SukoonDuetRoomSinger(
          id: 'a',
          nameAr: 'ليان',
          part: SukoonDuetPart.lead,
        ),
      );
      room.recordScore('a', rawScore: 90, timingErrorMs: 10);
      String? shared;
      await pump(
        tester,
        Column(
          children: <Widget>[
            SukoonDuetRoomView(room: room, currentSingerId: 'a'),
            SukoonWeeklySharePlaylistView(
              playlist: SukoonWeeklySharePlaylist.buildFromTaste(
                const <SukoonShareTrack>[
                  SukoonShareTrack(
                    id: '1',
                    titleAr: 'ليل الحارة',
                    artistAr: 'فرقة النور',
                    plays: 10,
                    likes: 2,
                  ),
                ],
              ),
              onShareText: (text) => shared = text,
            ),
          ],
        ),
      );
      expect(find.textContaining('غرفة دويتو'), findsOneWidget);
      expect(find.textContaining('ليل الحارة'), findsOneWidget);
      await tester.tap(find.text('مشاركة كنص'));
      expect(shared, contains('ليل الحارة'));
    });

    testWidgets('ETA pill/card + cooking view', (tester) async {
      String? started;
      await pump(
        tester,
        Column(
          children: <Widget>[
            SukoonMultimodalEtaPill(eta: SukoonMultimodalEta.sample(now)),
            SukoonMultimodalEtaCard(eta: SukoonMultimodalEta.sample(now)),
            SukoonParallelCookingView(
              cooking: SukoonParallelCooking.sample(startedAt: now),
              now: now,
              serveAt: DateTime(2026, 12, 26, 20),
              onStartTimer: (id) => started = id,
            ),
          ],
        ),
      );
      expect(find.textContaining('46 دقيقة'), findsWidgets);
      expect(find.text('طبخ متوازي'), findsOneWidget);
      expect(find.textContaining('خطة البدء المتدرجة'), findsOneWidget);
      await tester.ensureVisible(find.text('ابدأ'));
      await tester.tap(find.text('ابدأ'));
      expect(started, 'salad');
    });
  });
}
