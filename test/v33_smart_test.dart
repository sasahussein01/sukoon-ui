// Sukoon UI v33 (smart) tests: morning delay learning from user
// reactions (decay, confidence, hard cap + 11:00 ceiling, urgent
// always immediate) + island/voice schedule plan and adapter
// mock, duet karaoke from the v32 alignment (line/word timing,
// current line/word, sung permille) + DAW project export (JSON
// manifest, deterministic .rpp-like and generic text, host
// samples only), audience seat map (states, pick/release/hold
// expiry, best contiguous, exact piastres) + camera-scan adapter
// feeding the v32 check-in ledger, JSON round-trips, audit
// inputs, widgets.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v31/sukoon_smart_v31.dart';
import 'package:sukoon_ui/src/sukoon/v32/sukoon_smart_v32.dart';
import 'package:sukoon_ui/src/sukoon/v33/sukoon_smart_v33.dart';

final DateTime _now = DateTime(2026, 12, 26, 8);

SukoonMorningDelayObservationV33 obs(
  SukoonMorningDelayReactionV33 reaction,
  int delay, {
  int daysAgo = 1,
}) => SukoonMorningDelayObservationV33(
  at: _now.subtract(Duration(days: daysAgo)),
  delayMinutes: delay,
  reaction: reaction,
);

List<SukoonMorningDelayObservationV33> repeat(
  SukoonMorningDelayReactionV33 reaction,
  int delay,
  int count, {
  int startDaysAgo = 1,
}) => <SukoonMorningDelayObservationV33>[
  for (int i = 0; i < count; i++)
    obs(reaction, delay, daysAgo: startDaysAgo + i),
];

SukoonMorningCapSuggestionV33 suggest(
  List<SukoonMorningDelayObservationV33> observations, {
  int? baseHour = 7,
  int baseMinute = 30,
  int? currentCapMinutes,
  SukoonMorningDelayLearnerV33 learner = const SukoonMorningDelayLearnerV33(),
}) => learner.suggest(
  observations: observations,
  now: _now,
  baseHour: baseHour,
  baseMinute: baseMinute,
  currentCapMinutes: currentCapMinutes,
);

void main() {
  group('morning delay learning', () {
    test('kept delays teach a cap at the kept delay', () {
      final SukoonMorningCapSuggestionV33 s = suggest(
        repeat(SukoonMorningDelayReactionV33.kept, 30, 4),
      );
      expect(s.status, SukoonMorningCapStatusV33.learned);
      expect(s.suggestedCapMinutes, 30);
      expect(s.observationsCounted, 4);
      expect(s.acceptingWeight, greaterThan(s.negativeWeight));
      expect(s.confidencePermille, greaterThan(400));
      expect(s.explanationAr, contains('العاجل بيوصلك فورًا'));
      expect(s.latestLandingMinuteOfDay, 8 * 60);
    });

    test('complaints pull the cap below the complained delay', () {
      final SukoonMorningCapSuggestionV33 s = suggest(
        repeat(SukoonMorningDelayReactionV33.complained, 45, 3),
      );
      expect(s.suggestedCapMinutes, 15);
      expect(s.negativeWeight, greaterThan(0));
      expect(s.acceptingWeight, 0);
    });

    test('repeated complaints at 30 teach no delay at all', () {
      final SukoonMorningCapSuggestionV33 s = suggest(
        repeat(SukoonMorningDelayReactionV33.complained, 30, 3),
      );
      expect(s.suggestedCapMinutes, 0);
      expect(s.capLabelAr, 'من غير تأخير');
      expect(s.explanationAr, contains('الحد الشخصي صفر'));
    });

    test('undone and opened-early vote below the applied delay', () {
      expect(SukoonMorningDelayReactionV33.undone.targetCapMinutes(45), 30);
      expect(
        SukoonMorningDelayReactionV33.openedEarly.targetCapMinutes(45),
        30,
      );
      expect(SukoonMorningDelayReactionV33.complained.targetCapMinutes(20), 0);
      expect(SukoonMorningDelayReactionV33.kept.targetCapMinutes(20), 20);
      final SukoonMorningCapSuggestionV33 s = suggest(
        <SukoonMorningDelayObservationV33>[
          ...repeat(SukoonMorningDelayReactionV33.undone, 45, 2),
          ...repeat(SukoonMorningDelayReactionV33.openedEarly, 45, 2),
        ],
      );
      expect(s.suggestedCapMinutes, 30);
    });

    test('hard cap holds even when every keep was beyond it', () {
      final SukoonMorningCapSuggestionV33 s = suggest(
        repeat(SukoonMorningDelayReactionV33.kept, 60, 4),
      );
      expect(s.suggestedCapMinutes, 45);
      expect(s.cappedByHardCap, isTrue);
      expect(s.explanationAr, contains('الحد الصلب'));
    });

    test('custom hard cap is respected', () {
      final SukoonMorningCapSuggestionV33 s = suggest(
        repeat(SukoonMorningDelayReactionV33.kept, 45, 4),
        learner: const SukoonMorningDelayLearnerV33(hardCapMinutes: 20),
      );
      expect(s.suggestedCapMinutes, 20);
      expect(s.hardCapMinutes, 20);
    });

    test('never lands after 11:00: late base squeezes the cap', () {
      final SukoonMorningCapSuggestionV33 s = suggest(
        repeat(SukoonMorningDelayReactionV33.kept, 45, 4),
        baseHour: 10,
        baseMinute: 45,
      );
      expect(s.suggestedCapMinutes, 15);
      expect(s.cappedByLatest, isTrue);
      expect(s.latestLandingMinuteOfDay, 11 * 60);
    });

    test('base at or past 11:00 leaves no room for delay', () {
      for (final (int, int) base in <(int, int)>[(11, 0), (12, 30)]) {
        final SukoonMorningCapSuggestionV33 s = suggest(
          repeat(SukoonMorningDelayReactionV33.kept, 45, 4),
          baseHour: base.$1,
          baseMinute: base.$2,
        );
        expect(s.suggestedCapMinutes, 0, reason: 'base $base');
      }
    });

    test('insufficient evidence keeps the current cap, labelled', () {
      final SukoonMorningCapSuggestionV33 s = suggest(
        repeat(SukoonMorningDelayReactionV33.kept, 30, 1),
        currentCapMinutes: 20,
      );
      expect(s.status, SukoonMorningCapStatusV33.insufficientEvidence);
      expect(s.suggestedCapMinutes, 20);
      expect(s.explanationAr, contains('مش هنخمّن'));
    });

    test('no observations: stated default, zero confidence', () {
      final SukoonMorningCapSuggestionV33 s = suggest(
        const <SukoonMorningDelayObservationV33>[],
      );
      expect(s.status, SukoonMorningCapStatusV33.insufficientEvidence);
      expect(s.suggestedCapMinutes, 15);
      expect(s.confidencePermille, 0);
      expect(s.observationsCounted, 0);
    });

    test('insufficient cap still clamped by the 11:00 room', () {
      final SukoonMorningCapSuggestionV33 s = suggest(
        const <SukoonMorningDelayObservationV33>[],
        baseHour: 10,
        baseMinute: 50,
        currentCapMinutes: 30,
      );
      expect(s.suggestedCapMinutes, 10);
    });

    test('decay: old complaints barely move recent keeps', () {
      const SukoonMorningDelayLearnerV33 learner =
          SukoonMorningDelayLearnerV33();
      expect(learner.decayForAgeDays(0), 1);
      expect(learner.decayForAgeDays(14), closeTo(0.5, 0.001));
      expect(learner.decayForAgeDays(28), closeTo(0.25, 0.001));
      final SukoonMorningCapSuggestionV33 s = suggest(
        <SukoonMorningDelayObservationV33>[
          ...repeat(SukoonMorningDelayReactionV33.kept, 30, 3),
          ...repeat(
            SukoonMorningDelayReactionV33.complained,
            30,
            3,
            startDaysAgo: 60,
          ),
        ],
      );
      expect(s.suggestedCapMinutes, 30);
      expect(s.negativeWeight, lessThan(0.3));
    });

    test('future-dated observations are ignored and counted', () {
      final SukoonMorningCapSuggestionV33 s = suggest(
        <SukoonMorningDelayObservationV33>[
          ...repeat(SukoonMorningDelayReactionV33.kept, 30, 4),
          SukoonMorningDelayObservationV33(
            at: _now.add(const Duration(days: 2)),
            delayMinutes: 30,
            reaction: SukoonMorningDelayReactionV33.complained,
          ),
        ],
      );
      expect(s.observationsIgnored, 1);
      expect(s.suggestedCapMinutes, 30);
      expect(s.explanationAr, contains('المستقبل'));
    });

    test('disagreement lowers confidence vs unanimous evidence', () {
      final SukoonMorningCapSuggestionV33 unanimous = suggest(
        repeat(SukoonMorningDelayReactionV33.kept, 30, 6),
      );
      final SukoonMorningCapSuggestionV33 split = suggest(
        <SukoonMorningDelayObservationV33>[
          ...repeat(SukoonMorningDelayReactionV33.kept, 45, 3),
          ...repeat(SukoonMorningDelayReactionV33.complained, 45, 3),
        ],
      );
      expect(split.confidencePermille, lessThan(unanimous.confidencePermille));
      expect(split.suggestedCapMinutes, inInclusiveRange(20, 30));
    });

    test('more evidence raises confidence', () {
      final SukoonMorningCapSuggestionV33 few = suggest(
        repeat(SukoonMorningDelayReactionV33.kept, 30, 2),
      );
      final SukoonMorningCapSuggestionV33 many = suggest(
        repeat(SukoonMorningDelayReactionV33.kept, 30, 10),
      );
      expect(many.confidencePermille, greaterThan(few.confidencePermille));
      expect(many.confidencePermille, lessThanOrEqualTo(1000));
    });

    test('cap held against a v32 sleep-linked plan', () {
      const SukoonMorningDelayLearnerV33 learner =
          SukoonMorningDelayLearnerV33();
      final SukoonSleepLinkedSummaryPlanV32 plan =
          SukoonSleepLinkedSummaryPlanV32.demo();
      expect(plan.shiftMinutes, 30);
      final SukoonMorningCapSuggestionV33 cap = suggest(
        repeat(SukoonMorningDelayReactionV33.complained, 45, 3),
      );
      expect(learner.cappedShiftForPlan(plan, cap), 15);
    });

    test('urgent delivers immediately under every cap', () {
      const SukoonMorningDelayLearnerV33 learner =
          SukoonMorningDelayLearnerV33();
      final SukoonMorningDeliveryDecisionV33 d = learner.decideDelivery(
        urgent: true,
        plan: SukoonSleepLinkedSummaryPlanV32.demo(),
        suggestion: suggest(
          repeat(SukoonMorningDelayReactionV33.complained, 30, 3),
        ),
      );
      expect(d.deliverImmediately, isTrue);
      expect(d.summaryMinuteOfDay, isNull);
      expect(d.reasonAr, contains('فورًا'));
    });

    test('non-urgent lands with the capped summary, never past 11', () {
      const SukoonMorningDelayLearnerV33 learner =
          SukoonMorningDelayLearnerV33();
      final SukoonMorningDeliveryDecisionV33 d = learner.decideDelivery(
        urgent: false,
        plan: SukoonSleepLinkedSummaryPlanV32.demo(),
        suggestion: suggest(
          repeat(SukoonMorningDelayReactionV33.complained, 45, 3),
        ),
      );
      expect(d.deliverImmediately, isFalse);
      expect(d.summaryMinuteOfDay, 7 * 60 + 45);
    });

    test('suggestion + observation JSON round-trip', () {
      final SukoonMorningCapSuggestionV33 s =
          SukoonMorningCapSuggestionV33.demo();
      final SukoonMorningCapSuggestionV33 back =
          SukoonMorningCapSuggestionV33.fromJson(
            jsonDecode(s.exportJson()) as Map<String, Object?>,
          );
      expect(back.suggestedCapMinutes, s.suggestedCapMinutes);
      expect(back.confidencePermille, s.confidencePermille);
      expect(back.explanationAr, s.explanationAr);
      final SukoonMorningDelayObservationV33 o = obs(
        SukoonMorningDelayReactionV33.openedEarly,
        30,
      );
      final SukoonMorningDelayObservationV33 oBack =
          SukoonMorningDelayObservationV33.fromJson(o.toJson());
      expect(oBack.reaction, o.reaction);
      expect(oBack.at, o.at);
    });

    test('demo suggestion is learned and audit-clean', () {
      final SukoonMorningCapSuggestionV33 s =
          SukoonMorningCapSuggestionV33.demo();
      expect(s.learned, isTrue);
      expect(s.suggestedCapMinutes, inInclusiveRange(20, 35));
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(s.auditInput);
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('island + voice schedule plan', () {
    const SukoonIslandVoiceSchedulerV33 scheduler =
        SukoonIslandVoiceSchedulerV33();

    test('plain morning: pill leads, voice follows', () {
      final SukoonIslandVoiceSchedulePlanV33 p = scheduler.plan(
        channelLabelAr: 'عروض المتجر',
        summaryMinuteOfDay: 8 * 60,
        quietStartMinuteOfDay: 22 * 60,
        quietEndMinuteOfDay: 7 * 60 + 30,
      );
      expect(p.islandShowMinuteOfDay, 7 * 60 + 50);
      expect(p.islandHideMinuteOfDay, 8 * 60 + 20);
      expect(p.voiceMinuteOfDay, 8 * 60 + 2);
      expect(p.voiceDeferredByQuiet, isFalse);
      expect(p.urgentBypassesAll, isTrue);
      expect(p.phaseAt(7 * 60), SukoonIslandVoicePhaseV33.waiting);
      expect(p.phaseAt(7 * 60 + 55), SukoonIslandVoicePhaseV33.islandPill);
      expect(p.phaseAt(8 * 60 + 2), SukoonIslandVoicePhaseV33.voiceDue);
      expect(p.phaseAt(9 * 60), SukoonIslandVoicePhaseV33.done);
      expect(p.explanationAr, contains('العاجل بره الجدول'));
    });

    test('voice defers to quiet end, pill waits for summary', () {
      final SukoonIslandVoiceSchedulePlanV33 p = scheduler.plan(
        channelLabelAr: 'عروض',
        summaryMinuteOfDay: 6 * 60 + 30,
        quietStartMinuteOfDay: 22 * 60,
        quietEndMinuteOfDay: 7 * 60,
      );
      expect(p.voiceMinuteOfDay, 7 * 60);
      expect(p.voiceDeferredByQuiet, isTrue);
      expect(p.islandShowMinuteOfDay, 6 * 60 + 30);
      expect(p.islandDelayedByQuiet, isTrue);
      expect(p.isQuietAt(6 * 60 + 40), isTrue);
      expect(p.isQuietAt(7 * 60), isFalse);
      expect(p.isQuietAt(23 * 60), isTrue);
      expect(p.phaseAt(6 * 60 + 40), SukoonIslandVoicePhaseV33.quietHold);
      expect(p.explanationAr, contains('الصوت ما بيتكلمش في الهدوء'));
    });

    test('pill lead into quiet shows at summary, voice on time', () {
      final SukoonIslandVoiceSchedulePlanV33 p = scheduler.plan(
        channelLabelAr: 'عروض',
        summaryMinuteOfDay: 7 * 60 + 5,
        quietStartMinuteOfDay: 22 * 60,
        quietEndMinuteOfDay: 7 * 60,
      );
      expect(p.islandShowMinuteOfDay, 7 * 60 + 5);
      expect(p.islandDelayedByQuiet, isTrue);
      expect(p.voiceMinuteOfDay, 7 * 60 + 7);
      expect(p.voiceDeferredByQuiet, isFalse);
    });

    test('quiet past 11:00 skips voice, summary still lands', () {
      final SukoonIslandVoiceSchedulePlanV33 p = scheduler.plan(
        channelLabelAr: 'عروض',
        summaryMinuteOfDay: 6 * 60 + 30,
        quietStartMinuteOfDay: 22 * 60,
        quietEndMinuteOfDay: 11 * 60 + 30,
      );
      expect(p.voiceMinuteOfDay, isNull);
      expect(p.voiceSkippedByQuiet, isTrue);
      expect(p.summaryMinuteOfDay, 6 * 60 + 30);
      expect(p.voiceLabelAr, contains('اتلغى'));
      expect(p.explanationAr, contains('الملخص المكتوب واصل'));
    });

    test('disabled island/voice are null, not invented', () {
      final SukoonIslandVoiceSchedulePlanV33 p = scheduler.plan(
        channelLabelAr: 'عروض',
        summaryMinuteOfDay: 8 * 60,
        islandEnabled: false,
        voiceEnabled: false,
      );
      expect(p.islandShowMinuteOfDay, isNull);
      expect(p.voiceMinuteOfDay, isNull);
      expect(p.voiceSkippedByQuiet, isFalse);
      expect(p.hasIsland, isFalse);
      expect(p.hasVoice, isFalse);
    });

    test('empty quiet window (start == end) is no quiet', () {
      final SukoonIslandVoiceSchedulePlanV33 p = scheduler.plan(
        channelLabelAr: 'عروض',
        summaryMinuteOfDay: 6 * 60 + 30,
        quietStartMinuteOfDay: 7 * 60,
        quietEndMinuteOfDay: 7 * 60,
      );
      expect(p.isQuietAt(6 * 60 + 30), isFalse);
      expect(p.voiceMinuteOfDay, 6 * 60 + 32);
      expect(p.islandShowMinuteOfDay, 6 * 60 + 20);
    });

    test('plan from v32 summary held to learned cap', () {
      final SukoonIslandVoiceSchedulePlanV33 p = scheduler.planForSummary(
        SukoonSleepLinkedSummaryPlanV32.demo(),
        cap: suggest(repeat(SukoonMorningDelayReactionV33.complained, 45, 3)),
        quietEndMinuteOfDay: 7 * 60,
      );
      expect(p.summaryMinuteOfDay, 7 * 60 + 45);
      expect(p.voiceMinuteOfDay, 7 * 60 + 47);
    });

    test('no summary time: scheduling refuses to invent one', () {
      const SukoonSleepLinkedSummaryPlanV32 noTime =
          SukoonSleepLinkedSummaryPlanV32(
            status: SukoonSleepLinkStatusV32.noPersonalTime,
            channelLabelAr: 'عروض',
            baseHour: null,
            baseMinute: null,
            adjustedHour: null,
            adjustedMinute: null,
            shiftMinutes: 0,
            debtHours: 0,
            band: SukoonSleepDebtBandV32.unknown,
            nightsCounted: 0,
            latestMinuteOfDay: 660,
            cappedByLatest: false,
            explanationAr: 'لسه مفيش وقت شخصي.',
          );
      expect(
        () => scheduler.planForSummary(noTime),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('mock adapter records and honestly schedules nothing', () async {
      final SukoonMockIslandVoiceScheduleAdapterV33 mock =
          SukoonMockIslandVoiceScheduleAdapterV33();
      final SukoonIslandVoiceScheduleResultV33 r = await mock.schedule(
        SukoonIslandVoiceSchedulePlanV33.demo(),
      );
      expect(r.scheduled, isFalse);
      expect(r.simulated, isTrue);
      expect(mock.plans, hasLength(1));
      expect(r.explanationAr, contains('ما جدوَلش'));
    });

    test('schedule JSON round-trip + audit', () {
      final SukoonIslandVoiceSchedulePlanV33 p =
          SukoonIslandVoiceSchedulePlanV33.demo();
      final SukoonIslandVoiceSchedulePlanV33 back =
          SukoonIslandVoiceSchedulePlanV33.fromJson(
            jsonDecode(p.exportJson()) as Map<String, Object?>,
          );
      expect(back.summaryMinuteOfDay, p.summaryMinuteOfDay);
      expect(back.voiceMinuteOfDay, p.voiceMinuteOfDay);
      expect(back.explanationAr, p.explanationAr);
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(p.auditInput);
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('duet karaoke from alignment', () {
    SukoonKaraokeTrackV33 customTrack() =>
        const SukoonDuetKaraokeBuilderV33().buildFromParsed(
          const SukoonLyricsParserV32().parse('''
[ti:أغنية اختبار]
[00:00.00] a bb ccc
[00:06.00] dd ee
[اللازمة]
[00:12.00] ff
'''),
          songDurationMs: 16000,
        );

    test('line spans from stamps, words by length, last word exact', () {
      final SukoonKaraokeTrackV33 t = customTrack();
      expect(t.lines, hasLength(3));
      expect(t.lines[0].startMs, 0);
      expect(t.lines[0].endMs, 6000);
      expect(t.lines[0].words.map((SukoonKaraokeWordV33 w) => w.text), <String>[
        'a',
        'bb',
        'ccc',
      ]);
      expect(t.lines[0].words[0].endMs, closeTo(1000, 0.001));
      expect(t.lines[0].words[1].endMs, closeTo(3000, 0.001));
      expect(t.lines[0].words[2].endMs, 6000);
      expect(t.lines[0].wordTimingEstimated, isTrue);
      expect(t.lines[2].sectionLabelAr, 'اللازمة');
      expect(t.totalWords, 6);
      expect(t.explanationAr, contains('تقدير معلن'));
    });

    test('position: before, singing word, finished, sung permille', () {
      final SukoonKaraokeTrackV33 t = customTrack();
      final SukoonKaraokePositionV33 before = t.positionAt(-500);
      expect(before.phase, SukoonKaraokePhaseV33.beforeFirst);
      expect(before.sungPermille, 0);
      final SukoonKaraokePositionV33 mid = t.positionAt(2000);
      expect(mid.phase, SukoonKaraokePhaseV33.singing);
      expect(mid.lineIndex, 0);
      expect(mid.word?.text, 'bb');
      expect(mid.wordIndex, 1);
      expect(mid.wordsSung, 1);
      // 1 word + half of bb = 1.5 of 6 words = 250 permille.
      expect(mid.sungPermille, 250);
      expect(mid.lineProgressPermille, 333);
      expect(mid.nextLine?.text, 'dd ee');
      expect(t.lineAt(2000)?.text, 'a bb ccc');
      expect(t.wordAt(2000)?.text, 'bb');
      final SukoonKaraokePositionV33 done = t.positionAt(999999);
      expect(done.phase, SukoonKaraokePhaseV33.finished);
      expect(done.sungPermille, 1000);
      expect(done.wordsSung, 6);
      expect(t.lineAt(999999), isNull);
      expect(t.wordAt(999999), isNull);
    });

    test('before first line and between lines on a gapped track', () {
      const SukoonKaraokeTrackV33 t = SukoonKaraokeTrackV33(
        titleAr: 'اختبار',
        durationMs: 20000,
        explanationAr: 'تراك يدوي للاختبار.',
        warningsAr: <String>[],
        lines: <SukoonKaraokeLineV33>[
          SukoonKaraokeLineV33(
            index: 0,
            sectionId: 's1',
            sectionLabelAr: 'الكوبليه',
            text: 'واحد اتنين',
            startMs: 2000,
            endMs: 6000,
            sectionOffsetMs: 0,
            wordTimingEstimated: true,
            words: <SukoonKaraokeWordV33>[
              SukoonKaraokeWordV33(
                text: 'واحد',
                startMs: 2000,
                endMs: 4000,
                lineIndex: 0,
                wordIndex: 0,
                sectionId: 's1',
              ),
              SukoonKaraokeWordV33(
                text: 'اتنين',
                startMs: 4000,
                endMs: 6000,
                lineIndex: 0,
                wordIndex: 1,
                sectionId: 's1',
              ),
            ],
          ),
          SukoonKaraokeLineV33(
            index: 1,
            sectionId: 's1',
            sectionLabelAr: 'الكوبليه',
            text: 'تلاتة',
            startMs: 10000,
            endMs: 12000,
            sectionOffsetMs: 0,
            wordTimingEstimated: true,
            words: <SukoonKaraokeWordV33>[
              SukoonKaraokeWordV33(
                text: 'تلاتة',
                startMs: 10000,
                endMs: 12000,
                lineIndex: 1,
                wordIndex: 0,
                sectionId: 's1',
              ),
            ],
          ),
        ],
      );
      final SukoonKaraokePositionV33 before = t.positionAt(1000);
      expect(before.phase, SukoonKaraokePhaseV33.beforeFirst);
      expect(before.lineIndex, -1);
      expect(before.nextLine?.text, 'واحد اتنين');
      expect(before.sungPermille, 0);
      final SukoonKaraokePositionV33 between = t.positionAt(8000);
      expect(between.phase, SukoonKaraokePhaseV33.betweenLines);
      expect(between.wordsSung, 2);
      expect(between.sungPermille, 667);
      expect(between.nextLine?.text, 'تلاتة');
      expect(t.lineAt(8000), isNull);
    });

    test('demo alignment becomes karaoke with section offsets', () {
      final SukoonLyricsAlignmentV32 alignment =
          SukoonLyricsAlignmentV32.demo();
      final SukoonKaraokeTrackV33 t = const SukoonDuetKaraokeBuilderV33().build(
        alignment: alignment,
      );
      expect(t.lines.length, alignment.parsed.lines.length);
      expect(t.lines.first.startMs, 2000);
      expect(
        t.lines.first.sectionOffsetMs,
        closeTo(alignment.segmented.segments.first.localOffsetMs, 0.001),
      );
      final SukoonKaraokePositionV33 pos = t.positionAt(31000);
      expect(pos.phase, SukoonKaraokePhaseV33.singing);
      expect(pos.line?.sectionLabelAr, 'اللازمة');
      expect(pos.sungPermille, inInclusiveRange(1, 999));
    });

    test('insufficient alignment warns, karaoke still on reference', () {
      final SukoonLyricsAlignmentV32 alignment =
          const SukoonLyricsSectionAlignerV32().align(
            parsed: SukoonParsedLyricsV32.demo(),
            referenceTapsMs: const <double>[],
            guestTapsMs: const <double>[],
          );
      final SukoonKaraokeTrackV33 t = const SukoonDuetKaraokeBuilderV33().build(
        alignment: alignment,
      );
      expect(t.lines, isNotEmpty);
      expect(t.warningsAr.join(' '), contains('بياناتها قليلة'));
    });

    test('empty lyrics: empty track, honest phase, no invented words', () {
      final SukoonKaraokeTrackV33 t = const SukoonDuetKaraokeBuilderV33()
          .buildFromParsed(const SukoonLyricsParserV32().parse(''));
      expect(t.isEmpty, isTrue);
      expect(t.totalWords, 0);
      final SukoonKaraokePositionV33 pos = t.positionAt(1000);
      expect(pos.phase, SukoonKaraokePhaseV33.empty);
      expect(pos.sungPermille, 0);
      expect(pos.statusAr, contains('ما بنخترعش كلمات'));
    });

    test('karaoke JSON round-trip + audit', () {
      final SukoonKaraokeTrackV33 t = SukoonKaraokeTrackV33.demo();
      final SukoonKaraokeTrackV33 back = SukoonKaraokeTrackV33.fromJson(
        jsonDecode(t.exportJson()) as Map<String, Object?>,
      );
      expect(back.lines.length, t.lines.length);
      expect(back.totalWords, t.totalWords);
      expect(back.lines.first.words.first.text, t.lines.first.words.first.text);
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(t.auditInput);
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('DAW project export', () {
    SukoonPcmSamples samples(int frames) => SukoonPcmSamples(
      sampleRate: 8000,
      channels: 1,
      interleaved: List<double>.filled(frames, 0.25),
    );

    test('demo: markers per segment, no samples, no phantom items', () {
      final SukoonDawProjectV33 p = SukoonDawProjectV33.demo();
      expect(p.markers, hasLength(3));
      expect(
        p.markers.every(
          (SukoonDawMarkerV33 m) => m.kind == SukoonDawMarkerKindV33.section,
        ),
        isTrue,
      );
      expect(p.tracks.map((SukoonDawTrackV33 t) => t.id), contains('guest'));
      expect(p.exportableTracks, 0);
      expect(p.sampleRate, 0);
      expect(p.tempoBpm, isNull);
      final String rpp = p.exportRpp();
      expect(rpp, contains('<REAPER_PROJECT'));
      expect(rpp, contains('MARKER 1 2.000'));
      expect(rpp, contains('no host samples'));
      expect(rpp, isNot(contains('<ITEM')));
      expect(rpp, isNot(contains('TEMPO')));
      expect(rpp, isNot(contains('SAMPLERATE')));
      expect(p.warningsAr.join(' '), contains('مش هنخترع'));
    });

    test('exports are deterministic byte-for-byte', () {
      final SukoonDawProjectV33 a = SukoonDawProjectV33.demo();
      final SukoonDawProjectV33 b = SukoonDawProjectV33.demo();
      expect(a.exportRpp(), b.exportRpp());
      expect(a.exportJson(), b.exportJson());
      expect(a.exportText(), b.exportText());
      expect(a.exportRpp(), a.exportRpp());
    });

    test('host samples: items, tempo, rate, line markers, gains', () {
      final SukoonDawProjectV33 p = const SukoonDawProjectBuilderV33().build(
        alignment: SukoonLyricsAlignmentV32.demo(),
        referenceSamples: samples(8000),
        guestSamples: samples(8000),
        tempoBpm: 90,
        includeLineMarkers: true,
      );
      expect(p.sampleRate, 8000);
      expect(p.tempoBpm, 90);
      expect(p.exportableTracks, greaterThanOrEqualTo(2));
      final SukoonDawTrackV33 guest = p.tracks.firstWhere(
        (SukoonDawTrackV33 t) => t.id == 'guest',
      );
      expect(guest.hasHostSamples, isTrue);
      expect(guest.gainDb, -1);
      expect(guest.gainLinear, closeTo(0.891251, 0.000001));
      expect(guest.itemPositionMs, greaterThanOrEqualTo(0));
      final String rpp = p.exportRpp();
      expect(rpp, contains('SAMPLERATE 8000'));
      expect(rpp, contains('TEMPO 90.000 4 4'));
      expect(rpp, contains('<ITEM'));
      expect(rpp, contains('FILE "reference.wav"'));
      expect(rpp, contains('VOLPAN 0.891251'));
      // 3 section markers + 10 line markers.
      expect(p.markers, hasLength(13));
      expect(p.exportText(), contains('track id=guest'));
      expect(p.exportText(), contains('tempoBpm=90.000'));
    });

    test('gain clamps through the manifest with a warning', () {
      final SukoonDawProjectV33 p = const SukoonDawProjectBuilderV33().build(
        alignment: SukoonLyricsAlignmentV32.demo(),
        guestGainDb: 30,
      );
      final SukoonDawTrackV33 guest = p.tracks.firstWhere(
        (SukoonDawTrackV33 t) => t.id == 'guest',
      );
      expect(guest.gainDb, 12);
      expect(p.warningsAr, isNotEmpty);
    });

    test('host manifest is reused as-is for tracks', () {
      final SukoonMultitrackManifestV32 manifest =
          SukoonMultitrackManifestV32.demo();
      final SukoonDawProjectV33 p = const SukoonDawProjectBuilderV33().build(
        alignment: SukoonLyricsAlignmentV32.demo(),
        manifest: manifest,
      );
      expect(p.tracks.length, manifest.tracks.length);
      expect(p.tracks.first.id, manifest.tracks.first.id);
      expect(p.tracks.first.offsetMs, manifest.tracks.first.offsetMs);
    });

    test('DAW JSON round-trip + audit', () {
      final SukoonDawProjectV33 p = SukoonDawProjectV33.demo();
      final SukoonDawProjectV33 back = SukoonDawProjectV33.fromJson(
        jsonDecode(p.exportJson()) as Map<String, Object?>,
      );
      expect(back.tracks.length, p.tracks.length);
      expect(back.markers.length, p.markers.length);
      expect(back.exportRpp(), p.exportRpp());
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(p.auditInput);
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('audience seat map', () {
    final DateTime t0 = DateTime(2026, 12, 26, 18);
    SukoonAudienceSeatMapV33 room() => SukoonAudienceSeatMapV33.grid(
      roomId: 'room-1',
      rowCount: 5,
      seatsPerRow: 10,
      pricePiastres: 10000,
      blockedKeys: const <String>{'r1s1'},
      clock: () => t0,
    );

    test('exact piastre labels, integer money only', () {
      expect(sukoonPiastresLabelArV33(12550), '١٢٥ جنيه و٥٠ قرش');
      expect(sukoonPiastresLabelArV33(50), '٥٠ قرش');
      expect(sukoonPiastresLabelArV33(10000), '١٠٠ جنيه');
      expect(sukoonPiastresLabelArV33(0), '٠ قرش');
      expect(sukoonPiastresLabelArV33(-150), '−١ جنيه و٥٠ قرش');
      expect(sukoonPiastresLabelArV33(9999), '٩٩ جنيه و٩٩ قرش');
    });

    test('grid counts and blocked seat', () {
      final SukoonAudienceSeatMapV33 m = room();
      expect(m.capacity, 50);
      expect(m.blockedCount, 1);
      expect(m.availableCount, 49);
      expect(m.cellAt(1, 1)?.state, SukoonSeatStateV33.blocked);
      expect(m.cellAt(9, 9), isNull);
      expect(m.summaryAr, contains('متاح'));
    });

    test('pick holds, sale confirms, exact total', () {
      final SukoonAudienceSeatMapV33 m = room();
      final SukoonSeatActionResultV33 held = m.pick(
        const <(int, int)>[(2, 5), (2, 6)],
        holderId: 'guest-a',
        holdMinutes: 10,
        at: t0,
      );
      expect(held.success, isTrue);
      expect(held.outcome, SukoonSeatActionOutcomeV33.held);
      expect(held.totalPiastres, 20000);
      expect(held.holdExpiresAt, t0.add(const Duration(minutes: 10)));
      expect(m.heldCount, 2);
      final SukoonSeatActionResultV33 sold = m.confirmSale(
        const <(int, int)>[(2, 5), (2, 6)],
        holderId: 'guest-a',
        at: t0.add(const Duration(minutes: 3)),
      );
      expect(sold.success, isTrue);
      expect(sold.totalPiastres, 20000);
      expect(sold.totalLabelAr, '٢٠٠ جنيه');
      expect(m.soldCount, 2);
      expect(m.soldTotalPiastres, 20000);
      expect(m.seatsOf('guest-a'), hasLength(2));
    });

    test('hold expiry returns seats, exactly at expiry too', () {
      final SukoonAudienceSeatMapV33 m = room();
      m.pick(const <(int, int)>[(3, 3)], holderId: 'a', at: t0);
      expect(m.expireHolds(at: t0.add(const Duration(minutes: 9))), isEmpty);
      final List<SukoonSeatCellV33> freed = m.expireHolds(
        at: t0.add(const Duration(minutes: 10)),
      );
      expect(freed, hasLength(1));
      expect(m.cellAt(3, 3)?.state, SukoonSeatStateV33.available);
      // Another holder can now pick it.
      final SukoonSeatActionResultV33 again = m.pick(
        const <(int, int)>[(3, 3)],
        holderId: 'b',
        at: t0.add(const Duration(minutes: 11)),
      );
      expect(again.success, isTrue);
    });

    test('expired hold cannot be sold by its old holder', () {
      final SukoonAudienceSeatMapV33 m = room();
      m.pick(const <(int, int)>[(3, 3)], holderId: 'a', holdMinutes: 5, at: t0);
      final SukoonSeatActionResultV33 sold = m.confirmSale(
        const <(int, int)>[(3, 3)],
        holderId: 'a',
        at: t0.add(const Duration(minutes: 6)),
      );
      expect(sold.success, isFalse);
      expect(m.soldCount, 0);
      expect(m.availableCount, 49);
    });

    test('pick is all-or-nothing and names the refusing seat', () {
      final SukoonAudienceSeatMapV33 m = room();
      m.pick(const <(int, int)>[(2, 5)], holderId: 'a', at: t0);
      m.confirmSale(const <(int, int)>[(2, 5)], holderId: 'a', at: t0);
      final SukoonSeatActionResultV33 r = m.pick(
        const <(int, int)>[(2, 4), (2, 5), (2, 6)],
        holderId: 'b',
        at: t0,
      );
      expect(r.success, isFalse);
      expect(r.reasonAr, contains('مباع'));
      expect(m.heldCount, 0);
      expect(m.cellAt(2, 4)?.isAvailable, isTrue);
    });

    test('bad requests refuse with Arabic reasons', () {
      final SukoonAudienceSeatMapV33 m = room();
      expect(
        m.pick(const <(int, int)>[], holderId: 'a', at: t0).success,
        isFalse,
      );
      expect(
        m
            .pick(const <(int, int)>[(2, 2), (2, 2)], holderId: 'a', at: t0)
            .reasonAr,
        contains('مرتين'),
      );
      expect(
        m.pick(const <(int, int)>[(9, 9)], holderId: 'a', at: t0).reasonAr,
        contains('مفيش مقعد'),
      );
      expect(
        m.pick(const <(int, int)>[(2, 2)], holderId: ' ', at: t0).success,
        isFalse,
      );
      expect(
        m
            .pick(
              const <(int, int)>[(2, 2)],
              holderId: 'a',
              holdMinutes: 0,
              at: t0,
            )
            .success,
        isFalse,
      );
      expect(
        m.pick(const <(int, int)>[(1, 1)], holderId: 'a', at: t0).reasonAr,
        contains('مقفول'),
      );
    });

    test('only the holder releases or buys a hold', () {
      final SukoonAudienceSeatMapV33 m = room();
      m.pick(const <(int, int)>[(2, 5)], holderId: 'a', at: t0);
      expect(
        m.release(const <(int, int)>[(2, 5)], holderId: 'b', at: t0).success,
        isFalse,
      );
      expect(
        m
            .confirmSale(const <(int, int)>[(2, 5)], holderId: 'b', at: t0)
            .reasonAr,
        contains('محجوز لحد تاني'),
      );
      final SukoonSeatActionResultV33 freed = m.release(
        const <(int, int)>[(2, 5)],
        holderId: 'a',
        at: t0,
      );
      expect(freed.success, isTrue);
      expect(m.availableCount, 49);
    });

    test('re-picking your own hold extends it', () {
      final SukoonAudienceSeatMapV33 m = room();
      m.pick(const <(int, int)>[(2, 5)], holderId: 'a', holdMinutes: 5, at: t0);
      final SukoonSeatActionResultV33 again = m.pick(
        const <(int, int)>[(2, 5)],
        holderId: 'a',
        holdMinutes: 5,
        at: t0.add(const Duration(minutes: 4)),
      );
      expect(again.success, isTrue);
      expect(again.holdExpiresAt, t0.add(const Duration(minutes: 9)));
    });

    test('direct door sale only when allowed', () {
      final SukoonAudienceSeatMapV33 m = room();
      expect(
        m
            .confirmSale(const <(int, int)>[(2, 5)], holderId: 'a', at: t0)
            .success,
        isFalse,
      );
      final SukoonSeatActionResultV33 sold = m.confirmSale(
        const <(int, int)>[(2, 5)],
        holderId: 'a',
        allowDirectSale: true,
        at: t0,
      );
      expect(sold.success, isTrue);
      // Sold is terminal.
      expect(
        m.release(const <(int, int)>[(2, 5)], holderId: 'a', at: t0).success,
        isFalse,
      );
      expect(m.block(const <(int, int)>[(2, 5)], at: t0).success, isFalse);
    });

    test('block/unblock only moves available/blocked seats', () {
      final SukoonAudienceSeatMapV33 m = room();
      expect(m.block(const <(int, int)>[(4, 4)], at: t0).success, isTrue);
      expect(m.blockedCount, 2);
      m.pick(const <(int, int)>[(4, 5)], holderId: 'a', at: t0);
      expect(m.block(const <(int, int)>[(4, 5)], at: t0).success, isFalse);
      expect(m.unblock(const <(int, int)>[(4, 4)], at: t0).success, isTrue);
      expect(m.unblock(const <(int, int)>[(4, 4)], at: t0).success, isFalse);
    });

    test('best contiguous: preferred row, centred, deterministic', () {
      final SukoonAudienceSeatMapV33 m = room();
      final SukoonBestSeatsResultV33 best = m.findBestContiguous(2, at: t0);
      expect(best.found, isTrue);
      expect(best.block?.row, 2);
      expect(best.block?.firstSeat, 5);
      expect(best.block?.lastSeat, 6);
      expect(best.block?.totalPiastres, 20000);
      // Sell the centre; ٣–٤ and ٧–٨ tie, lower seats win.
      m.pick(const <(int, int)>[(2, 5), (2, 6)], holderId: 'a', at: t0);
      m.confirmSale(const <(int, int)>[(2, 5), (2, 6)], holderId: 'a', at: t0);
      final SukoonBestSeatsResultV33 next = m.findBestContiguous(2, at: t0);
      expect(next.block?.row, 2);
      expect(next.block?.firstSeat, 3);
    });

    test('best contiguous honours preferred row and price ceiling', () {
      final SukoonAudienceSeatMapV33 m = SukoonAudienceSeatMapV33(
        roomId: 'room-2',
        clock: () => t0,
        rows: const <SukoonSeatRowSpecV33>[
          SukoonSeatRowSpecV33(row: 1, seatCount: 6, pricePiastres: 20000),
          SukoonSeatRowSpecV33(row: 2, seatCount: 6, pricePiastres: 5000),
          SukoonSeatRowSpecV33(row: 3, seatCount: 6, pricePiastres: 5000),
        ],
      );
      final SukoonBestSeatsResultV33 front = m.findBestContiguous(
        2,
        preferredRow: 1,
        at: t0,
      );
      expect(front.block?.row, 1);
      expect(front.block?.totalPiastres, 40000);
      final SukoonBestSeatsResultV33 cheap = m.findBestContiguous(
        2,
        preferredRow: 1,
        maxTotalPiastres: 15000,
        at: t0,
      );
      expect(cheap.block?.row, 2);
      expect(cheap.block?.totalPiastres, 10000);
      final SukoonBestSeatsResultV33 none = m.findBestContiguous(
        2,
        maxTotalPiastres: 100,
        at: t0,
      );
      expect(none.found, isFalse);
      expect(none.reasonAr, contains('سقف'));
    });

    test('no contiguous run: honest none; count zero refused', () {
      final SukoonAudienceSeatMapV33 m = SukoonAudienceSeatMapV33.grid(
        roomId: 'room-3',
        rowCount: 1,
        seatsPerRow: 6,
        blockedKeys: const <String>{'r1s2', 'r1s4', 'r1s6'},
        clock: () => t0,
      );
      final SukoonBestSeatsResultV33 r = m.findBestContiguous(2, at: t0);
      expect(r.found, isFalse);
      expect(r.reasonAr, contains('جنب بعض'));
      expect(m.findBestContiguous(0, at: t0).found, isFalse);
      expect(m.findBestContiguous(1, at: t0).found, isTrue);
    });

    test('best contiguous frees expired holds first', () {
      final SukoonAudienceSeatMapV33 m = SukoonAudienceSeatMapV33.grid(
        roomId: 'room-4',
        rowCount: 1,
        seatsPerRow: 4,
        clock: () => t0,
      );
      m.pick(
        const <(int, int)>[(1, 2), (1, 3)],
        holderId: 'a',
        holdMinutes: 5,
        at: t0,
      );
      expect(m.findBestContiguous(4, at: t0).found, isFalse);
      final SukoonBestSeatsResultV33 later = m.findBestContiguous(
        4,
        at: t0.add(const Duration(minutes: 6)),
      );
      expect(later.found, isTrue);
      expect(later.block?.firstSeat, 1);
    });

    test('exact totals with odd piastres, no rounding', () {
      final SukoonAudienceSeatMapV33 m = SukoonAudienceSeatMapV33.grid(
        roomId: 'room-5',
        rowCount: 1,
        seatsPerRow: 3,
        pricePiastres: 3333,
        clock: () => t0,
      );
      m.pick(const <(int, int)>[(1, 1), (1, 2), (1, 3)], holderId: 'a', at: t0);
      final SukoonSeatActionResultV33 sold = m.confirmSale(
        const <(int, int)>[(1, 1), (1, 2), (1, 3)],
        holderId: 'a',
        at: t0,
      );
      expect(sold.totalPiastres, 9999);
      expect(sold.totalLabelAr, '٩٩ جنيه و٩٩ قرش');
      expect(m.soldTotalPiastres, 9999);
    });

    test('ticket issues only for a sold seat, verifies at the door', () {
      final SukoonAudienceSeatMapV33 m = room();
      expect(
        () => m.issueTicket(
          row: 2,
          seat: 5,
          ticketId: 't-1',
          issuedAt: t0,
          expiresAt: t0.add(const Duration(hours: 5)),
        ),
        throwsA(isA<ArgumentError>()),
      );
      m.pick(const <(int, int)>[(2, 5)], holderId: 'a', at: t0);
      m.confirmSale(const <(int, int)>[(2, 5)], holderId: 'a', at: t0);
      expect(
        () => m.issueTicket(
          row: 2,
          seat: 5,
          ticketId: 't-1',
          holderId: 'someone-else',
          issuedAt: t0,
          expiresAt: t0.add(const Duration(hours: 5)),
        ),
        throwsA(isA<ArgumentError>()),
      );
      final SukoonSeatTicketV32 ticket = m.issueTicket(
        row: 2,
        seat: 5,
        ticketId: 't-1',
        holderId: 'a',
        issuedAt: t0,
        expiresAt: t0.add(const Duration(hours: 5)),
      );
      expect(ticket.seat.row, 2);
      expect(ticket.seat.seat, 5);
      final SukoonSeatTicketVerificationV32 v = sukoonVerifySeatTicketV32(
        ticket.payload,
        at: t0.add(const Duration(hours: 1)),
        expectedRoomId: 'room-1',
      );
      expect(v.valid, isTrue);
    });

    test('seat map JSON round-trip keeps states and holds', () {
      final SukoonAudienceSeatMapV33 m = room();
      m.pick(const <(int, int)>[(2, 5)], holderId: 'a', at: t0);
      m.pick(const <(int, int)>[(2, 6)], holderId: 'b', at: t0);
      m.confirmSale(const <(int, int)>[(2, 6)], holderId: 'b', at: t0);
      final SukoonAudienceSeatMapV33 back = SukoonAudienceSeatMapV33.decode(
        m.exportJson(),
        clock: () => t0,
      );
      expect(back.capacity, m.capacity);
      expect(back.soldCount, 1);
      expect(back.heldCount, 1);
      expect(back.cellAt(2, 5)?.holderId, 'a');
      expect(
        back.cellAt(2, 5)?.holdExpiresAt,
        t0.add(const Duration(minutes: 10)),
      );
      expect(back.soldTotalPiastres, m.soldTotalPiastres);
    });

    test('demo map counts + audit', () {
      final SukoonAudienceSeatMapV33 m = SukoonAudienceSeatMapV33.demo();
      expect(m.capacity, 32);
      expect(m.soldCount, 2);
      expect(m.heldCount, 1);
      expect(m.blockedCount, 2);
      expect(m.availableCount, 27);
      expect(m.soldTotalPiastres, 30000);
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(m.auditInput);
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('camera scan into check-in ledger', () {
    final DateTime t0 = DateTime(2026, 12, 26, 19);

    SukoonSeatTicketV32 ticketFor(SukoonAudienceSeatMapV33 m) => m.issueTicket(
      row: 2,
      seat: 4,
      ticketId: 'scan-1',
      holderId: 'demo-holder',
      issuedAt: DateTime(2026, 12, 26, 18),
      expiresAt: DateTime(2026, 12, 26, 23),
    );

    test('mock camera queues in order, then honestly null', () async {
      final SukoonMockTicketCameraAdapterV33 camera =
          SukoonMockTicketCameraAdapterV33(
            payloads: const <String>['one', 'two'],
            clock: () => t0,
          );
      expect((await camera.scanOnce())?.payload, 'one');
      expect((await camera.scanOnce())?.payload, 'two');
      expect(await camera.scanOnce(), isNull);
      expect(camera.scanCalls, 3);
      camera.queuePayload('three');
      expect(camera.queuedCount, 1);
    });

    test(
      'scan checks in, rescan is a duplicate, ledger unchanged rules',
      () async {
        final SukoonAudienceSeatMapV33 m = SukoonAudienceSeatMapV33.demo();
        final SukoonSeatTicketV32 ticket = ticketFor(m);
        final SukoonCheckInLedgerV32 ledger = SukoonCheckInLedgerV32(
          roomId: 'demo-room',
          deviceId: 'door-1',
          capacity: m.capacity,
          clock: () => t0,
        );
        final SukoonSeatScanCheckInServiceV33 service =
            SukoonSeatScanCheckInServiceV33(
              ledger: ledger,
              camera: SukoonMockTicketCameraAdapterV33(
                payloads: <String>[ticket.payload, ticket.payload],
                clock: () => t0,
              ),
            );
        final SukoonTicketScanCheckInV33 first = await service.scanAndCheckIn();
        expect(first.accepted, isTrue);
        expect(first.explanationAr, contains('كاميرا تجريبية'));
        expect(ledger.checkedInCount, 1);
        final SukoonTicketScanCheckInV33 second = await service
            .scanAndCheckIn();
        expect(second.accepted, isFalse);
        expect(second.result?.outcome, SukoonCheckInOutcomeV32.duplicate);
        expect(ledger.checkedInCount, 1);
      },
    );

    test('no scan, no check-in; forged payload refused by ledger', () async {
      final SukoonCheckInLedgerV32 ledger = SukoonCheckInLedgerV32(
        roomId: 'demo-room',
        deviceId: 'door-1',
        clock: () => t0,
      );
      final SukoonSeatScanCheckInServiceV33 empty =
          SukoonSeatScanCheckInServiceV33(
            ledger: ledger,
            camera: SukoonMockTicketCameraAdapterV33(clock: () => t0),
          );
      final SukoonTicketScanCheckInV33 none = await empty.scanAndCheckIn();
      expect(none.hadScan, isFalse);
      expect(none.result, isNull);
      expect(none.explanationAr, contains('ما قرتش رمز'));
      final SukoonTicketScanCheckInV33 forged = empty.checkInScan(
        SukoonTicketScanV33(payload: 'not-a-ticket', scannedAt: t0),
      );
      expect(forged.accepted, isFalse);
      expect(ledger.checkedInCount, 0);
    });

    test('scan JSON round-trip', () {
      final SukoonTicketScanV33 scan = SukoonTicketScanV33(
        payload: 'sukoon-seat:v1:x',
        scannedAt: t0,
        confidencePermille: 950,
      );
      final SukoonTicketScanV33 back = SukoonTicketScanV33.fromJson(
        scan.toJson(),
      );
      expect(back.payload, scan.payload);
      expect(back.scannedAt, t0);
      expect(back.confidencePermille, 950);
    });
  });

  group('widgets', () {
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

    testWidgets('morning cap card with schedule renders Arabic copy', (
      WidgetTester tester,
    ) async {
      bool applied = false;
      await pump(
        tester,
        SukoonMorningCapCardV33(
          suggestion: SukoonMorningCapSuggestionV33.demo(),
          schedule: SukoonIslandVoiceSchedulePlanV33.demo(),
          onApplyCap: () => applied = true,
        ),
      );
      expect(find.textContaining('الحد الشخصي'), findsWidgets);
      expect(find.textContaining('حبة الجزيرة'), findsWidgets);
      expect(find.textContaining('الملخص بالصوت'), findsWidgets);
      await tester.ensureVisible(find.text('خليه الحد ده'));
      await tester.pump();
      await tester.tap(find.text('خليه الحد ده'));
      expect(applied, isTrue);
    });

    testWidgets('karaoke card shows current line and DAW counts', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        SukoonKaraokeCardV33(
          track: SukoonKaraokeTrackV33.demo(),
          positionMs: 31000,
          dawProject: SukoonDawProjectV33.demo(),
          onExportDaw: () {},
        ),
      );
      expect(find.textContaining('كاراوكي الدويتو'), findsOneWidget);
      expect(find.textContaining('غني معايا'), findsWidgets);
      expect(find.textContaining('مشروع الـDAW'), findsWidgets);
      expect(find.text('صدّر مشروع الـDAW'), findsOneWidget);
    });

    testWidgets('seat map card renders rows and seat taps', (
      WidgetTester tester,
    ) async {
      SukoonSeatCellV33? tapped;
      await pump(
        tester,
        SukoonSeatMapCardV33(
          seatMap: SukoonAudienceSeatMapV33.demo(),
          onSeatTap: (SukoonSeatCellV33 cell) => tapped = cell,
        ),
      );
      expect(find.textContaining('خريطة مقاعد'), findsOneWidget);
      expect(find.textContaining('مقعد متاح من'), findsWidgets);
      expect(find.text('صف ١'), findsOneWidget);
      await tester.tap(find.text('٣').first);
      expect(tapped, isNotNull);
      expect(tapped?.seat, 3);
    });
  });
}
