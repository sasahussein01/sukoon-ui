// Sukoon UI v35 (smart) tests: week simulation -> one voice +
// island plan (prediction labelled, applied=false until the user
// applies, quiet-hours defer/skip declared, urgent always
// bypasses, mock TTS declares simulation), karaoke auto-alignment
// from host onset timestamps (DP matching, outlier rejection,
// measured vs estimated per word, per-mille confidence, DAW word
// markers deterministic, no invented audio), dynamic seat pricing
// inside declared floor/ceiling bounds (never above ceiling,
// every change explained) + adjacent-seat waitlist (contiguous
// blocks only, locked offer totals, fair order, expiry),
// JSON round-trips, audit, widgets.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v33/sukoon_smart_v33.dart';
import 'package:sukoon_ui/src/sukoon/v34/sukoon_smart_v34.dart';
import 'package:sukoon_ui/src/sukoon/v35/sukoon_smart_v35.dart';

/// A hand-built v34 simulation result with known landing minutes,
/// so planner expectations are exact. (The demo-simulation path
/// is covered separately.)
SukoonMorningWeekSimulationV34 manualSimulation({
  required List<int> landingMinutes,
  List<int>? urgentCounts,
}) {
  return SukoonMorningWeekSimulationV34(
    days: <SukoonMorningWeekSimDayV34>[
      for (int i = 0; i < landingMinutes.length; i++)
        SukoonMorningWeekSimDayV34(
          dayIndex: i + 1,
          date: DateTime(2026, 12, 27 + i, 7, 45),
          actualSummaryTime: const SukoonActualSummaryTimeV34(
            hour: 7,
            minute: 45,
            sourceLabelAr: 'بيانات اختبار',
          ),
          capBeforeMinutes: 30,
          requestedDelayMinutes: 30,
          effectiveDelayMinutes: 30,
          landingMinuteOfDay: landingMinutes[i],
          assumedReaction: SukoonMorningDelayReactionV33.kept,
          capAfterMinutes: 30,
          confidenceAfterPermille: 800,
          urgentCount: urgentCounts == null ? 0 : urgentCounts[i],
          summaryAlreadyPastLatest: false,
          explanationAr: 'توقع اختبار',
        ),
    ],
    startingCapMinutes: 30,
    endingCapMinutes: 30,
    realObservationsCounted: 4,
    explanationAr: 'محاكاة اختبار',
  );
}

void main() {
  group('week simulation -> voice + island plan', () {
    test('quiet hours defer voice to quiet end, pill waits too', () {
      final SukoonMorningVoiceIslandPlanV35 plan =
          const SukoonMorningVoiceIslandPlannerV35().planFromSimulation(
            simulation: manualSimulation(
              landingMinutes: <int>[8 * 60 + 15],
              urgentCounts: <int>[2],
            ),
            channelLabelAr: 'عروض المتجر',
            quietHours: const SukoonQuietHoursV35(
              startMinuteOfDay: 22 * 60,
              endMinuteOfDay: 8 * 60 + 30,
            ),
            voiceTextsAr: const <String?>['ملخص اليوم'],
          );
      final SukoonMorningVoiceIslandDayPlanV35 day = plan.days.single;
      expect(day.summaryMinuteOfDay, 8 * 60 + 15);
      // Pill lead (8:05) is in quiet, so it shows with the summary.
      expect(day.islandShowMinuteOfDay, 8 * 60 + 15);
      expect(day.islandDelayedByQuiet, isTrue);
      expect(day.islandHideMinuteOfDay, 8 * 60 + 35);
      // Voice due 8:17 is in quiet: deferred to 8:30, declared.
      expect(day.voiceDisposition, SukoonVoiceDispositionV35.deferredByQuiet);
      expect(day.voiceMinuteOfDay, 8 * 60 + 30);
      expect(day.explanationAr, contains('اتأجل'));
      expect(day.isForecast, isTrue);
      expect(day.urgentBypassesAll, isTrue);
      // Timeline carries every beat, urgent first with no slot.
      expect(
        day.events.first.kind,
        SukoonMorningTimelineKindV35.urgentImmediate,
      );
      expect(day.events.first.minuteOfDay, isNull);
      expect(
        day.events.map((SukoonMorningTimelineEventV35 e) => e.kind),
        containsAll(<SukoonMorningTimelineKindV35>[
          SukoonMorningTimelineKindV35.islandShow,
          SukoonMorningTimelineKindV35.summaryLands,
          SukoonMorningTimelineKindV35.voiceDeferred,
          SukoonMorningTimelineKindV35.voiceDue,
          SukoonMorningTimelineKindV35.islandHide,
        ]),
      );
      // Pill states along the morning.
      expect(day.pillStateAt(8 * 60 + 10), SukoonIslandPillStateV35.waiting);
      expect(day.pillStateAt(8 * 60 + 20), SukoonIslandPillStateV35.quietHold);
      expect(day.pillStateAt(8 * 60 + 31), SukoonIslandPillStateV35.voiceDue);
      expect(day.pillStateAt(8 * 60 + 46), SukoonIslandPillStateV35.done);
      expect(plan.applied, isFalse);
      expect(plan.isPrediction, isTrue);
      expect(plan.voiceDeferredDays, 1);
      expect(plan.totalUrgentImmediate, 2);
    });

    test('quiet past 11:00 skips voice that morning, declared', () {
      final SukoonMorningVoiceIslandPlanV35 plan =
          const SukoonMorningVoiceIslandPlannerV35().planFromSimulation(
            simulation: manualSimulation(landingMinutes: <int>[7 * 60]),
            channelLabelAr: 'عروض المتجر',
            quietHours: const SukoonQuietHoursV35(
              startMinuteOfDay: 22 * 60,
              endMinuteOfDay: 11 * 60 + 30,
            ),
            voiceTextsAr: const <String?>['ملخص اليوم'],
          );
      final SukoonMorningVoiceIslandDayPlanV35 day = plan.days.single;
      expect(day.voiceDisposition, SukoonVoiceDispositionV35.skippedByQuiet);
      expect(day.voiceMinuteOfDay, isNull);
      expect(day.voiceLabelAr, contains('اتلغى'));
      expect(
        day.events.map((SukoonMorningTimelineEventV35 e) => e.kind),
        contains(SukoonMorningTimelineKindV35.voiceSkipped),
      );
      expect(
        day.events
            .firstWhere(
              (SukoonMorningTimelineEventV35 e) =>
                  e.kind == SukoonMorningTimelineKindV35.voiceSkipped,
            )
            .explanationAr,
        contains('الملخص المكتوب واصل'),
      );
      expect(plan.voiceSkippedDays, 1);
    });

    test('outside quiet: pill leads, voice follows summary', () {
      final SukoonMorningVoiceIslandPlanV35 plan =
          const SukoonMorningVoiceIslandPlannerV35().planFromSimulation(
            simulation: manualSimulation(landingMinutes: <int>[9 * 60]),
            channelLabelAr: 'عروض المتجر',
            quietHours: const SukoonQuietHoursV35(
              startMinuteOfDay: 22 * 60,
              endMinuteOfDay: 7 * 60,
            ),
          );
      final SukoonMorningVoiceIslandDayPlanV35 day = plan.days.single;
      expect(day.islandShowMinuteOfDay, 8 * 60 + 50);
      expect(day.islandDelayedByQuiet, isFalse);
      expect(day.voiceDisposition, SukoonVoiceDispositionV35.scheduled);
      expect(day.voiceMinuteOfDay, 9 * 60 + 2);
      expect(day.pillStateAt(8 * 60 + 55), SukoonIslandPillStateV35.showing);
      // No host text: slot held, no words invented.
      expect(day.voiceTextAr, isNull);
    });

    test('voice/island off are declared, not silently dropped', () {
      final SukoonMorningVoiceIslandPlanV35 plan =
          const SukoonMorningVoiceIslandPlannerV35().planFromSimulation(
            simulation: manualSimulation(landingMinutes: <int>[9 * 60]),
            channelLabelAr: 'عروض المتجر',
            voiceEnabled: false,
            islandEnabled: false,
          );
      final SukoonMorningVoiceIslandDayPlanV35 day = plan.days.single;
      expect(day.voiceDisposition, SukoonVoiceDispositionV35.disabled);
      expect(day.voiceMinuteOfDay, isNull);
      expect(day.islandShowMinuteOfDay, isNull);
      expect(day.islandLabelAr, contains('مقفولة'));
    });

    test('unapplied plan never reaches TTS; applied dispatches', () async {
      final SukoonMorningVoiceIslandPlanV35 plan =
          const SukoonMorningVoiceIslandPlannerV35().planFromSimulation(
            simulation: manualSimulation(
              landingMinutes: <int>[9 * 60, 7 * 60, 9 * 60],
            ),
            channelLabelAr: 'عروض المتجر',
            quietHours: const SukoonQuietHoursV35(
              startMinuteOfDay: 22 * 60,
              endMinuteOfDay: 11 * 60 + 30,
            ),
            voiceTextsAr: const <String?>['ملخص أول', 'ملخص تاني', null],
          );
      // Day 1 lands 9:00 inside quiet until 11:30 -> skipped too.
      // Rebuild with quiet ending 7:30 for a scheduled+textless mix:
      final SukoonMorningVoiceIslandPlanV35 plan2 =
          const SukoonMorningVoiceIslandPlannerV35().planFromSimulation(
            simulation: manualSimulation(landingMinutes: <int>[9 * 60, 9 * 60]),
            channelLabelAr: 'عروض المتجر',
            quietHours: const SukoonQuietHoursV35(
              startMinuteOfDay: 22 * 60,
              endMinuteOfDay: 7 * 60 + 30,
            ),
            voiceTextsAr: const <String?>['ملخص أول', null],
          );
      expect(plan.voiceSkippedDays, 3);
      final SukoonMockTtsAdapterV35 mock = SukoonMockTtsAdapterV35();
      const SukoonMorningPlanDispatcherV35 dispatcher =
          SukoonMorningPlanDispatcherV35();

      final SukoonMorningPlanDispatchResultV35 refused = await dispatcher
          .dispatchVoice(plan2, mock);
      expect(refused.dispatched, isFalse);
      expect(refused.reasonAr, contains('ما اتطبقتش'));
      expect(mock.requests, isEmpty);

      final SukoonMorningPlanApplyResultV35 applied = plan2.applyByUser(
        at: DateTime(2026, 12, 26, 20),
      );
      expect(applied.success, isTrue);
      expect(plan2.applied, isTrue);
      expect(plan2.appliedAt, DateTime(2026, 12, 26, 20));
      // Applying twice refuses.
      expect(
        plan2.applyByUser(at: DateTime(2026, 12, 26, 21)).success,
        isFalse,
      );

      final SukoonMorningPlanDispatchResultV35 sent = await dispatcher
          .dispatchVoice(plan2, mock);
      expect(sent.dispatched, isTrue);
      expect(sent.requests, hasLength(1));
      expect(sent.requests.single.textAr, 'ملخص أول');
      expect(sent.requests.single.scheduledMinuteOfDay, 9 * 60 + 2);
      expect(sent.requests.single.isForecast, isTrue);
      // Textless morning reported, not given invented words.
      expect(sent.skippedAr, hasLength(1));
      expect(sent.skippedAr.single, contains('ما اخترعناش كلمات'));
      // Mock declares simulation, never claims it spoke.
      expect(sent.results.single.spoken, isFalse);
      expect(sent.results.single.simulated, isTrue);
      expect(sent.results.single.explanationAr, contains('محاكاة'));
      expect(mock.requests, hasLength(1));
    });

    test('urgent voice bypasses plan and quiet, always', () async {
      final SukoonMockTtsAdapterV35 mock = SukoonMockTtsAdapterV35();
      final SukoonTtsSpeakResultV35 result =
          await const SukoonMorningPlanDispatcherV35().dispatchUrgent(
            textAr: 'تنبيه عاجل',
            adapter: mock,
          );
      expect(mock.requests.single.urgent, isTrue);
      expect(mock.requests.single.scheduledMinuteOfDay, isNull);
      expect(mock.requests.single.isForecast, isFalse);
      expect(result.simulated, isTrue);
      expect(result.spoken, isFalse);
    });

    test('quiet hours wrap, length and none are exact', () {
      const SukoonQuietHoursV35 quiet = SukoonQuietHoursV35(
        startMinuteOfDay: 22 * 60,
        endMinuteOfDay: 7 * 60,
      );
      expect(quiet.lengthMinutes, 540);
      expect(quiet.isQuietAt(23 * 60), isTrue);
      expect(quiet.isQuietAt(6 * 60 + 59), isTrue);
      expect(quiet.isQuietAt(7 * 60), isFalse);
      expect(quiet.isQuietAt(12 * 60), isFalse);
      const SukoonQuietHoursV35 none = SukoonQuietHoursV35(
        startMinuteOfDay: 600,
        endMinuteOfDay: 600,
      );
      expect(none.isNone, isTrue);
      expect(none.lengthMinutes, 0);
      expect(none.isQuietAt(600), isFalse);
      expect(SukoonQuietHoursV35.fromJson(quiet.toJson()).lengthMinutes, 540);
    });

    test('planner refuses empty simulation and text mismatch', () {
      expect(
        () => const SukoonMorningVoiceIslandPlannerV35().planFromSimulation(
          simulation: manualSimulation(landingMinutes: <int>[]),
          channelLabelAr: 'x',
        ),
        throwsArgumentError,
      );
      expect(
        () => const SukoonMorningVoiceIslandPlannerV35().planFromSimulation(
          simulation: manualSimulation(landingMinutes: <int>[540, 540]),
          channelLabelAr: 'x',
          voiceTextsAr: const <String?>['واحد بس'],
        ),
        throwsArgumentError,
      );
    });

    test('demo plan: 7 forecast mornings, unapplied, audit', () {
      final SukoonMorningVoiceIslandPlanV35 plan =
          SukoonMorningVoiceIslandPlanV35.demo();
      expect(plan.days, hasLength(7));
      expect(plan.applied, isFalse);
      expect(plan.timeline, isNotEmpty);
      expect(
        plan.days.every((SukoonMorningVoiceIslandDayPlanV35 d) => d.isForecast),
        isTrue,
      );
      expect(plan.urgentBypassesAll, isTrue);
      expect(plan.predictionLabelAr, contains('ما اتطبقتش'));
      final Map<String, Object?> json =
          jsonDecode(plan.exportJson()) as Map<String, Object?>;
      expect(json['applied'], isFalse);
      expect(json['isPrediction'], isTrue);
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(
        plan.auditInput,
      );
      expect(result.passed, isTrue, reason: result.summaryAr);
    });
  });

  group('karaoke auto-alignment from host onsets', () {
    test('demo: measured words, one estimated, outlier rejected', () {
      final SukoonAutoAlignedKaraokeV35 r = SukoonAutoAlignedKaraokeV35.demo();
      expect(r.words, hasLength(7));
      expect(r.measuredWordCount, 6);
      expect(r.estimatedWordCount, 1);
      expect(r.allMeasured, isFalse);
      expect(r.hostOnsetCount, 7);
      // The clap between lines is an outlier, reported.
      expect(r.rejectedOnsets, hasLength(1));
      expect(r.rejectedOnsets.single.atMs, 5450);
      expect(
        r.rejectedOnsets.single.reason,
        SukoonRejectedOnsetReasonV35.outlierFarFromWords,
      );
      // First word measured at its onset.
      final SukoonAlignedWordV35 first = r.words.first;
      expect(first.source, SukoonAlignedWordSourceV35.measuredOnset);
      expect(first.startMs, 1010);
      expect(first.matchedOnsetMs, 1010);
      expect(first.matchDistanceMs, 10);
      // Second line's middle word: estimated between anchors.
      final SukoonAlignedWordV35 middle = r.words[5];
      expect(middle.text, 'فوقنا');
      expect(middle.source, SukoonAlignedWordSourceV35.estimatedInterpolated);
      expect(middle.matchedOnsetMs, isNull);
      expect(middle.confidencePermille, 450);
      expect(middle.startMs, greaterThan(r.words[4].startMs));
      expect(middle.startMs, lessThan(r.words[6].startMs));
      // Starts strictly increase; ends after starts.
      for (int i = 1; i < r.words.length; i++) {
        expect(r.words[i].startMs, greaterThan(r.words[i - 1].startMs));
      }
      for (final SukoonAlignedWordV35 w in r.words) {
        expect(w.endMs, greaterThan(w.startMs));
        expect(w.confidencePermille, inInclusiveRange(0, 1000));
      }
      expect(r.lineReports[0].allMeasured, isTrue);
      expect(r.lineReports[1].measuredCount, 2);
      expect(r.explanationAr, contains('ما سجلناش'));
      final SukoonSlopAuditResult audit = SukoonSlopAudit.check(r.auditInput);
      expect(audit.passed, isTrue, reason: audit.summaryAr);
    });

    test('confidence formula is exact integer per-mille', () {
      // Two equal words, expected starts 0 and 1000.
      SukoonAutoAlignedKaraokeV35 align(List<SukoonHostOnsetV35> onsets) =>
          const SukoonKaraokeAutoAlignerV35().align(
            titleAr: 'اختبار',
            lines: const <SukoonLyricsLineInputV35>[
              SukoonLyricsLineInputV35(text: 'aa bb', startMs: 0, endMs: 2000),
            ],
            onsets: onsets,
          );
      // Onset exactly at expected, no strength: 1000.
      expect(
        align(const <SukoonHostOnsetV35>[
          SukoonHostOnsetV35(atMs: 0),
          SukoonHostOnsetV35(atMs: 1000),
        ]).words.first.confidencePermille,
        1000,
      );
      // Distance 300 of cap 600: 1000 - 300*700/600 = 650.
      final SukoonAutoAlignedKaraokeV35 far = align(const <SukoonHostOnsetV35>[
        SukoonHostOnsetV35(atMs: 300),
        SukoonHostOnsetV35(atMs: 1000),
      ]);
      expect(far.words.first.confidencePermille, 650);
      // Strength 0 tempers: 650 * 600 / 1000 = 390.
      final SukoonAutoAlignedKaraokeV35 weak = align(const <SukoonHostOnsetV35>[
        SukoonHostOnsetV35(atMs: 300, strengthPermille: 0),
        SukoonHostOnsetV35(atMs: 1000),
      ]);
      expect(weak.words.first.confidencePermille, 390);
    });

    test('DP matching is monotonic and optimal, spare reported', () {
      final SukoonAutoAlignedKaraokeV35 r = const SukoonKaraokeAutoAlignerV35()
          .align(
            titleAr: 'اختبار',
            lines: const <SukoonLyricsLineInputV35>[
              SukoonLyricsLineInputV35(text: 'aa bb', startMs: 0, endMs: 2000),
            ],
            onsets: const <SukoonHostOnsetV35>[
              SukoonHostOnsetV35(atMs: 1010),
              SukoonHostOnsetV35(atMs: 30),
              SukoonHostOnsetV35(atMs: 10),
            ],
          );
      expect(r.words[0].matchedOnsetMs, 10);
      expect(r.words[1].matchedOnsetMs, 1010);
      expect(r.rejectedOnsets, hasLength(1));
      expect(r.rejectedOnsets.single.atMs, 30);
      expect(
        r.rejectedOnsets.single.reason,
        SukoonRejectedOnsetReasonV35.unusedSpare,
      );
    });

    test('far onset inside a line is an outlier, word estimated', () {
      final SukoonAutoAlignedKaraokeV35 r = const SukoonKaraokeAutoAlignerV35()
          .align(
            titleAr: 'اختبار',
            lines: const <SukoonLyricsLineInputV35>[
              SukoonLyricsLineInputV35(text: 'واحدة', startMs: 0, endMs: 10000),
            ],
            onsets: const <SukoonHostOnsetV35>[SukoonHostOnsetV35(atMs: 9000)],
          );
      expect(r.measuredWordCount, 0);
      expect(
        r.words.single.source,
        SukoonAlignedWordSourceV35.estimatedProportional,
      );
      expect(r.words.single.confidencePermille, 250);
      expect(
        r.rejectedOnsets.single.reason,
        SukoonRejectedOnsetReasonV35.outlierFarFromWords,
      );
      expect(r.rejectedOnsets.single.nearestExpectedDistanceMs, 9000);
    });

    test('duplicate, outside and too-weak onsets are reported', () {
      final SukoonAutoAlignedKaraokeV35 r =
          const SukoonKaraokeAutoAlignerV35(minStrengthPermille: 200).align(
            titleAr: 'اختبار',
            recordingDurationMs: 5000,
            lines: const <SukoonLyricsLineInputV35>[
              SukoonLyricsLineInputV35(text: 'aa bb', startMs: 0, endMs: 2000),
            ],
            onsets: const <SukoonHostOnsetV35>[
              SukoonHostOnsetV35(atMs: 10, strengthPermille: 900),
              SukoonHostOnsetV35(atMs: 10, strengthPermille: 800),
              SukoonHostOnsetV35(atMs: -50),
              SukoonHostOnsetV35(atMs: 6000),
              SukoonHostOnsetV35(atMs: 1010, strengthPermille: 100),
            ],
          );
      final Map<SukoonRejectedOnsetReasonV35, int> byReason =
          <SukoonRejectedOnsetReasonV35, int>{};
      for (final SukoonRejectedOnsetV35 rejected in r.rejectedOnsets) {
        byReason[rejected.reason] = (byReason[rejected.reason] ?? 0) + 1;
      }
      expect(byReason[SukoonRejectedOnsetReasonV35.duplicate], 1);
      expect(byReason[SukoonRejectedOnsetReasonV35.outsideRecording], 2);
      expect(byReason[SukoonRejectedOnsetReasonV35.tooWeak], 1);
      expect(r.words[0].isMeasured, isTrue);
      // Second word lost its only onset to the strength floor.
      expect(r.words[1].isMeasured, isFalse);
      expect(r.words[1].confidencePermille, 350);
    });

    test('no onsets: everything estimated, declared, none invented', () {
      final SukoonAutoAlignedKaraokeV35 r = const SukoonKaraokeAutoAlignerV35()
          .align(
            titleAr: 'اختبار',
            lines: const <SukoonLyricsLineInputV35>[
              SukoonLyricsLineInputV35(
                text: 'يا سكون الليل',
                startMs: 1000,
                endMs: 4000,
              ),
            ],
            onsets: const <SukoonHostOnsetV35>[],
          );
      expect(r.measuredWordCount, 0);
      expect(
        r.words.every(
          (SukoonAlignedWordV35 w) =>
              w.source == SukoonAlignedWordSourceV35.estimatedProportional,
        ),
        isTrue,
      );
      expect(r.issuesAr.join(' '), contains('ما ادّاش أي بداية صوت'));
    });

    test('edge words shift by the nearest anchor', () {
      // Four equal words expected at 0/1000/2000/3000; only the
      // third has an onset, 100ms late.
      final SukoonAutoAlignedKaraokeV35 r = const SukoonKaraokeAutoAlignerV35()
          .align(
            titleAr: 'اختبار',
            lines: const <SukoonLyricsLineInputV35>[
              SukoonLyricsLineInputV35(
                text: 'aa bb cc dd',
                startMs: 0,
                endMs: 4000,
              ),
            ],
            onsets: const <SukoonHostOnsetV35>[SukoonHostOnsetV35(atMs: 2100)],
          );
      expect(r.words[2].startMs, 2100);
      expect(r.words[0].startMs, 100);
      expect(r.words[1].startMs, 1100);
      expect(r.words[3].startMs, 3100);
      expect(r.words[0].confidencePermille, 350);
      expect(
        r.words[0].source,
        SukoonAlignedWordSourceV35.estimatedInterpolated,
      );
    });

    test('DAW exports: word markers, deterministic, no audio item', () {
      SukoonAutoAlignedKaraokeV35 build(List<SukoonHostOnsetV35> onsets) =>
          const SukoonKaraokeAutoAlignerV35().align(
            titleAr: 'أغنية',
            recordingLabelAr: 'تسجيل المضيف',
            lines: const <SukoonLyricsLineInputV35>[
              SukoonLyricsLineInputV35(
                text: 'يا سكون',
                startMs: 1000,
                endMs: 3000,
              ),
            ],
            onsets: onsets,
          );
      final SukoonAutoAlignedKaraokeV35 a = build(const <SukoonHostOnsetV35>[
        SukoonHostOnsetV35(atMs: 1010),
        SukoonHostOnsetV35(atMs: 2100),
      ]);
      // Shuffled host order, same alignment, byte-identical exports.
      final SukoonAutoAlignedKaraokeV35 b = build(const <SukoonHostOnsetV35>[
        SukoonHostOnsetV35(atMs: 2100),
        SukoonHostOnsetV35(atMs: 1010),
      ]);
      expect(a.exportJson(), b.exportJson());
      expect(a.exportRpp(), b.exportRpp());
      expect(a.exportText(), b.exportText());
      final String rpp = a.exportRpp();
      expect(rpp, contains('MARKER'));
      expect(rpp, contains('يا [measuredOnset'));
      expect(rpp, contains('no audio item'));
      expect(rpp, isNot(contains('<ITEM')));
      expect(rpp, isNot(contains('FILE')));
      expect(a.exportText(), contains('word line=0 index=0'));
      expect(a.exportText(), contains('source=measuredOnset'));
      final Map<String, Object?> json =
          jsonDecode(a.exportJson()) as Map<String, Object?>;
      expect(json['format'], 'sukoon-auto-aligned-karaoke');
      expect(json['measuredWordCount'], 2);
    });

    test('v33 track conversion keeps line honesty', () {
      final SukoonKaraokeTrackV33 track = SukoonAutoAlignedKaraokeV35.demo()
          .toKaraokeTrackV33();
      expect(track.lines, hasLength(2));
      expect(track.lines[0].wordTimingEstimated, isFalse);
      // One estimated word keeps the line declared estimated.
      expect(track.lines[1].wordTimingEstimated, isTrue);
      expect(track.totalWords, 7);
    });

    test('malformed lines refuse with Arabic reasons', () {
      expect(
        () => const SukoonKaraokeAutoAlignerV35().align(
          titleAr: 'x',
          lines: const <SukoonLyricsLineInputV35>[],
          onsets: const <SukoonHostOnsetV35>[],
        ),
        throwsArgumentError,
      );
      expect(
        () => const SukoonKaraokeAutoAlignerV35().align(
          titleAr: 'x',
          lines: const <SukoonLyricsLineInputV35>[
            SukoonLyricsLineInputV35(text: 'aa', startMs: 0, endMs: 2000),
            SukoonLyricsLineInputV35(text: 'bb', startMs: 1000, endMs: 3000),
          ],
          onsets: const <SukoonHostOnsetV35>[],
        ),
        throwsArgumentError,
      );
      expect(
        () => const SukoonKaraokeAutoAlignerV35().align(
          titleAr: 'x',
          lines: const <SukoonLyricsLineInputV35>[
            SukoonLyricsLineInputV35(text: '  ', startMs: 0, endMs: 2000),
          ],
          onsets: const <SukoonHostOnsetV35>[],
        ),
        throwsArgumentError,
      );
    });
  });

  group('dynamic seat pricing with declared bounds', () {
    final DateTime now = DateTime(2026, 12, 26, 18);

    SukoonDynamicSeatPricingV35 buildPricing({
      int rows = 2,
      int seatsPerRow = 4,
      bool boundBack = true,
    }) {
      final SukoonAudienceSeatMapV33 map = SukoonAudienceSeatMapV33.grid(
        roomId: 'hall',
        rowCount: rows,
        seatsPerRow: seatsPerRow,
        pricePiastresForRow: (int row) => row == 1 ? 20000 : 12000,
        clock: () => now,
      );
      final SukoonSeatPriceZonePlanV34 plan =
          const SukoonSeatPriceZonePlannerV34().plan(
            seatMap: map,
            zones: const <SukoonSeatPriceZoneV34>[
              SukoonSeatPriceZoneV34(
                id: 'front',
                labelAr: 'قدام',
                pricePiastres: 20000,
                rowFrom: 1,
                rowTo: 1,
              ),
              SukoonSeatPriceZoneV34(
                id: 'back',
                labelAr: 'ورا',
                pricePiastres: 12000,
                rowFrom: 2,
                rowTo: 99,
              ),
            ],
          );
      return SukoonDynamicSeatPricingV35(
        zonePlan: plan,
        clock: () => now,
        bounds: <SukoonDynamicPriceBoundsV35>[
          const SukoonDynamicPriceBoundsV35(
            zoneId: 'front',
            basePiastres: 20000,
            floorPiastres: 16000,
            ceilingPiastres: 26000,
          ),
          if (boundBack)
            const SukoonDynamicPriceBoundsV35(
              zoneId: 'back',
              basePiastres: 12000,
              floorPiastres: 9000,
              ceilingPiastres: 15000,
            ),
        ],
      );
    }

    void sell(SukoonAudienceSeatMapV33 map, List<(int, int)> seats) {
      map.pick(seats, holderId: 'buyer', at: now);
      map.confirmSale(seats, holderId: 'buyer', at: now);
    }

    test('occupancy + waitlist move price by the stated rule', () {
      final SukoonDynamicSeatPricingV35 pricing = buildPricing();
      sell(pricing.seatMap, const <(int, int)>[(1, 1), (1, 2)]);
      pricing.seatMap.pick(
        const <(int, int)>[(1, 3)],
        holderId: 'holder',
        at: now,
      );
      // Occupancy (2 sold + 1 held) / 4 = 750 per-mille.
      expect(pricing.occupancyPermilleFor('front'), 750);
      final SukoonDynamicPriceChangeV35 change = pricing.reprice(
        zoneId: 'front',
        waitlistLength: 10,
        minutesToEvent: 2880,
        at: now,
      );
      // 20000 + 20000*250/2000 + 20000*10/200 = 23500 exactly.
      expect(change.rawPiastres, 23500);
      expect(change.newPiastres, 23500);
      expect(change.previousPiastres, 20000);
      expect(change.boundHit, SukoonPriceBoundHitV35.none);
      expect(change.withinBounds, isTrue);
      expect(change.explanationAr, contains('فحص الحدود'));
      expect(pricing.currentPricePiastres('front'), 23500);
      expect(pricing.history, hasLength(1));
    });

    test('never above ceiling, even at extreme demand', () {
      final SukoonDynamicSeatPricingV35 pricing = buildPricing();
      sell(pricing.seatMap, const <(int, int)>[(1, 1), (1, 2), (1, 3), (1, 4)]);
      expect(pricing.occupancyPermilleFor('front'), 1000);
      final SukoonDynamicPriceChangeV35 change = pricing.reprice(
        zoneId: 'front',
        waitlistLength: 500,
        minutesToEvent: 30,
        at: now,
      );
      // Raw would be 20000+5000+2000+1000 = 28000; ceiling wins.
      expect(change.rawPiastres, 28000);
      expect(change.newPiastres, 26000);
      expect(change.boundHit, SukoonPriceBoundHitV35.ceiling);
      expect(change.neverAboveCeiling, isTrue);
      expect(change.explanationAr, contains('ما يعدّيش الحد الأقصى'));
      // Sweep demand inputs: bounds always hold.
      for (final int waitlist in <int>[0, 1, 7, 20, 1000]) {
        for (final int minutes in <int>[-5, 0, 60, 1440, 10000, 999999]) {
          final SukoonDynamicPriceChangeV35 c = pricing.reprice(
            zoneId: 'front',
            waitlistLength: waitlist,
            minutesToEvent: minutes,
            at: now,
          );
          expect(c.newPiastres, lessThanOrEqualTo(26000));
          expect(c.newPiastres, greaterThanOrEqualTo(16000));
          expect(c.withinBounds, isTrue);
        }
      }
    });

    test('floor catches a quiet room; rounding cannot cross bounds', () {
      final SukoonDynamicSeatPricingV35 pricing = buildPricing();
      final SukoonDynamicPriceChangeV35 change = pricing.reprice(
        zoneId: 'front',
        waitlistLength: 0,
        minutesToEvent: 99999,
        at: now,
      );
      // 20000 - 5000 - 1000 = 14000 raw; floor 16000 wins.
      expect(change.rawPiastres, 14000);
      expect(change.newPiastres, 16000);
      expect(change.boundHit, SukoonPriceBoundHitV35.floor);

      // Ceiling not on a step: stepped price above it clamps down.
      final SukoonAudienceSeatMapV33 map = SukoonAudienceSeatMapV33.grid(
        roomId: 'hall2',
        rowCount: 1,
        seatsPerRow: 2,
        pricePiastres: 20000,
        clock: () => now,
      );
      final SukoonDynamicSeatPricingV35 odd = SukoonDynamicSeatPricingV35(
        zonePlan: const SukoonSeatPriceZonePlannerV34().plan(
          seatMap: map,
          zones: const <SukoonSeatPriceZoneV34>[
            SukoonSeatPriceZoneV34(
              id: 'only',
              labelAr: 'الوحيدة',
              pricePiastres: 20000,
              rowFrom: 1,
              rowTo: 1,
            ),
          ],
        ),
        clock: () => now,
        bounds: const <SukoonDynamicPriceBoundsV35>[
          SukoonDynamicPriceBoundsV35(
            zoneId: 'only',
            basePiastres: 20000,
            floorPiastres: 16050,
            ceilingPiastres: 25950,
          ),
        ],
      );
      sell(map, const <(int, int)>[(1, 1), (1, 2)]);
      final SukoonDynamicPriceChangeV35 clamped = odd.reprice(
        zoneId: 'only',
        waitlistLength: 100,
        minutesToEvent: 10,
        at: now,
      );
      expect(clamped.steppedPiastres, 28000);
      expect(clamped.newPiastres, 25950);
      expect(clamped.neverAboveCeiling, isTrue);
    });

    test('unchanged reprice is still recorded in the ledger', () {
      final SukoonDynamicSeatPricingV35 pricing = buildPricing();
      // Occupancy 500 per-mille, no waitlist, mid-range time: raw
      // equals base, so the price stays — and the ledger says so.
      sell(pricing.seatMap, const <(int, int)>[(1, 1), (1, 2)]);
      final SukoonDynamicPriceChangeV35 change = pricing.reprice(
        zoneId: 'front',
        waitlistLength: 0,
        minutesToEvent: 10000,
        at: now,
      );
      expect(change.changed, isFalse);
      expect(change.newPiastres, 20000);
      expect(change.explanationAr, contains('فضل زي ما هو'));
      expect(pricing.history, hasLength(1));
    });

    test('unbounded zone stays fixed and refuses to move', () {
      final SukoonDynamicSeatPricingV35 pricing = buildPricing(
        boundBack: false,
      );
      expect(pricing.isDynamic('back'), isFalse);
      expect(pricing.currentPricePiastres('back'), 12000);
      expect(pricing.summaryAr, contains('ثابتة'));
      expect(
        () => pricing.reprice(
          zoneId: 'back',
          waitlistLength: 10,
          minutesToEvent: 60,
          at: now,
        ),
        throwsArgumentError,
      );
      expect(pricing.currentPricePiastres('nope'), isNull);
    });

    test('constructor refuses hidden or malformed bounds', () {
      final SukoonDynamicSeatPricingV35 base = buildPricing();
      expect(
        () => SukoonDynamicSeatPricingV35(
          zonePlan: base.zonePlan,
          bounds: const <SukoonDynamicPriceBoundsV35>[
            SukoonDynamicPriceBoundsV35(
              zoneId: 'front',
              basePiastres: 19000, // not the published zone price
              floorPiastres: 16000,
              ceilingPiastres: 26000,
            ),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonDynamicSeatPricingV35(
          zonePlan: base.zonePlan,
          bounds: const <SukoonDynamicPriceBoundsV35>[
            SukoonDynamicPriceBoundsV35(
              zoneId: 'ghost',
              basePiastres: 10000,
              floorPiastres: 5000,
              ceilingPiastres: 15000,
            ),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonDynamicSeatPricingV35(
          zonePlan: base.zonePlan,
          bounds: const <SukoonDynamicPriceBoundsV35>[
            SukoonDynamicPriceBoundsV35(
              zoneId: 'front',
              basePiastres: 20000,
              floorPiastres: 27000, // floor above ceiling
              ceilingPiastres: 26000,
            ),
          ],
        ),
        throwsArgumentError,
      );
    });

    test('quote is exact at current dynamic prices', () {
      final SukoonDynamicSeatPricingV35 pricing = buildPricing();
      sell(pricing.seatMap, const <(int, int)>[(1, 1), (1, 2)]);
      pricing.seatMap.pick(
        const <(int, int)>[(1, 3)],
        holderId: 'holder',
        at: now,
      );
      pricing.reprice(
        zoneId: 'front',
        waitlistLength: 10,
        minutesToEvent: 2880,
        at: now,
      );
      final SukoonDynamicQuoteV35 quote = pricing.quote(const <(int, int)>[
        (1, 4),
        (2, 1),
      ]);
      expect(quote.success, isTrue);
      // Front now 23500, back still at base 12000.
      expect(quote.totalPiastres, 35500);
      expect(pricing.quote(const <(int, int)>[]).success, isFalse);
      expect(
        pricing.quote(const <(int, int)>[(1, 4), (1, 4)]).success,
        isFalse,
      );
      expect(pricing.quote(const <(int, int)>[(9, 9)]).success, isFalse);
    });

    test('demo pricing exact prices, JSON and audit', () {
      final SukoonDynamicSeatPricingV35 pricing =
          SukoonDynamicSeatPricingV35.demo();
      expect(pricing.currentPricePiastres('front'), 16900);
      expect(pricing.currentPricePiastres('back'), 9400);
      expect(pricing.history, hasLength(2));
      final Map<String, Object?> json =
          jsonDecode(pricing.exportJson()) as Map<String, Object?>;
      expect(json['roomId'], 'demo-room');
      final SukoonSlopAuditResult audit = SukoonSlopAudit.check(
        pricing.auditInput,
      );
      expect(audit.passed, isTrue, reason: audit.summaryAr);
    });
  });

  group('adjacent-seat waitlist', () {
    final DateTime now = DateTime(2026, 12, 26, 18);

    SukoonDynamicSeatPricingV35 buildPricing({
      int rows = 2,
      int seatsPerRow = 6,
    }) {
      final SukoonAudienceSeatMapV33 map = SukoonAudienceSeatMapV33.grid(
        roomId: 'hall',
        rowCount: rows,
        seatsPerRow: seatsPerRow,
        pricePiastresForRow: (int row) => row == 1 ? 20000 : 12000,
        clock: () => now,
      );
      return SukoonDynamicSeatPricingV35(
        zonePlan: const SukoonSeatPriceZonePlannerV34().plan(
          seatMap: map,
          zones: const <SukoonSeatPriceZoneV34>[
            SukoonSeatPriceZoneV34(
              id: 'front',
              labelAr: 'قدام',
              pricePiastres: 20000,
              rowFrom: 1,
              rowTo: 1,
            ),
            SukoonSeatPriceZoneV34(
              id: 'back',
              labelAr: 'ورا',
              pricePiastres: 12000,
              rowFrom: 2,
              rowTo: 99,
            ),
          ],
        ),
        clock: () => now,
        bounds: const <SukoonDynamicPriceBoundsV35>[
          SukoonDynamicPriceBoundsV35(
            zoneId: 'front',
            basePiastres: 20000,
            floorPiastres: 16000,
            ceilingPiastres: 26000,
          ),
          SukoonDynamicPriceBoundsV35(
            zoneId: 'back',
            basePiastres: 12000,
            floorPiastres: 9000,
            ceilingPiastres: 15000,
          ),
        ],
      );
    }

    test('scattered seats do not refuse join; adjacent available does', () {
      final SukoonDynamicSeatPricingV35 pricing = buildPricing();
      // Fragment the front row: holds at 2 and 4 leave 1,3,5,6 —
      // four available, best adjacent run is only 5-6.
      pricing.seatMap.pick(
        const <(int, int)>[(1, 2), (1, 4)],
        holderId: 'blocker',
        holdMinutes: 600,
        at: now,
      );
      final SukoonAdjacentSeatWaitlistV35 queue = SukoonAdjacentSeatWaitlistV35(
        pricing: pricing,
        clock: () => now,
      );
      final SukoonAdjacentWaitlistResultV35 joined = queue.join(
        entryId: 'fam',
        holderId: 'family',
        partySize: 3,
        zoneId: 'front',
        at: now,
      );
      expect(joined.success, isTrue);
      expect(joined.offer, isNull);
      expect(joined.reasonAr, contains('مش متجاورين'));
      expect(queue.positionOf('fam'), 1);
      // A pair fits adjacently right now: book directly instead.
      final SukoonAdjacentWaitlistResultV35 pair = queue.join(
        entryId: 'pair',
        holderId: 'pair-holder',
        partySize: 2,
        zoneId: 'front',
        at: now,
      );
      expect(pair.success, isFalse);
      expect(pair.reasonAr, contains('احجز مباشرة'));
    });

    test('offer holds real adjacent block, locked total, accept sells', () {
      final SukoonDynamicSeatPricingV35 pricing = buildPricing();
      pricing.seatMap.pick(
        const <(int, int)>[(1, 2), (1, 4)],
        holderId: 'blocker',
        holdMinutes: 600,
        at: now,
      );
      final SukoonAdjacentSeatWaitlistV35 queue = SukoonAdjacentSeatWaitlistV35(
        pricing: pricing,
        clock: () => now,
      );
      queue.join(
        entryId: 'fam',
        holderId: 'family',
        partySize: 3,
        zoneId: 'front',
        at: now,
      );
      // Free seat 4: now 3-4-5 (and 4-5-6) are adjacent triples.
      pricing.seatMap.release(
        const <(int, int)>[(1, 4)],
        holderId: 'blocker',
        at: now,
      );
      final SukoonAdjacentWaitlistResultV35 swept = queue.sweep(at: now);
      expect(swept.promotedOffers, hasLength(1));
      final SukoonAdjacentSeatOfferV35 offer = swept.promotedOffers.single;
      expect(offer.isAdjacent, isTrue);
      expect(offer.seats, hasLength(3));
      expect(offer.totalPiastres, 60000);
      expect(offer.ceilingTotalPiastres, 78000);
      expect(offer.withinCeiling, isTrue);
      expect(offer.expiresAt, now.add(const Duration(minutes: 15)));
      // Seats are really held on the map.
      for (final SukoonSeatCellV33 cell in offer.seats) {
        expect(
          pricing.seatMap.cellAt(cell.row, cell.seat)!.state,
          SukoonSeatStateV33.held,
        );
        expect(pricing.seatMap.cellAt(cell.row, cell.seat)!.holderId, 'family');
      }
      // Price moves after the offer; the locked total stands.
      pricing.reprice(
        zoneId: 'front',
        waitlistLength: 20,
        minutesToEvent: 60,
        at: now,
      );
      expect(pricing.currentPricePiastres('front'), greaterThan(20000));
      final SukoonAdjacentWaitlistResultV35 accepted = queue.accept(
        'fam',
        at: now.add(const Duration(minutes: 5)),
      );
      expect(accepted.success, isTrue);
      expect(accepted.offer!.totalPiastres, 60000);
      expect(accepted.reasonAr, contains('مقفول'));
      for (final SukoonSeatCellV33 cell in offer.seats) {
        expect(
          pricing.seatMap.cellAt(cell.row, cell.seat)!.state,
          SukoonSeatStateV33.sold,
        );
      }
    });

    test('fair order: big party keeps place, fitting party offered', () {
      final SukoonDynamicSeatPricingV35 pricing = buildPricing(seatsPerRow: 8);
      // Checkerboard holds: no two adjacent available anywhere.
      pricing.seatMap.pick(
        const <(int, int)>[(1, 2), (1, 4), (1, 6), (1, 8)],
        holderId: 'blocker',
        holdMinutes: 600,
        at: now,
      );
      pricing.seatMap.pick(
        const <(int, int)>[(2, 2), (2, 4), (2, 6), (2, 8)],
        holderId: 'blocker',
        holdMinutes: 600,
        at: now,
      );
      final SukoonAdjacentSeatWaitlistV35 queue = SukoonAdjacentSeatWaitlistV35(
        pricing: pricing,
        clock: () => now,
      );
      queue.join(
        entryId: 'big',
        holderId: 'big-holder',
        partySize: 4,
        zoneId: 'front',
        at: now,
      );
      queue.join(
        entryId: 'small',
        holderId: 'small-holder',
        partySize: 2,
        zoneId: 'front',
        at: now.add(const Duration(minutes: 1)),
      );
      // Free seat 4: a triple exists, a quad does not.
      pricing.seatMap.release(
        const <(int, int)>[(1, 4)],
        holderId: 'blocker',
        at: now,
      );
      final SukoonAdjacentWaitlistResultV35 swept = queue.sweep(at: now);
      expect(swept.promotedOffers, hasLength(1));
      expect(swept.promotedOffers.single.entryId, 'small');
      expect(queue.positionOf('big'), 1);
      // Small declines; more seats free; big finally fits.
      queue.decline('small', at: now);
      pricing.seatMap.release(
        const <(int, int)>[(1, 6), (1, 8)],
        holderId: 'blocker',
        at: now,
      );
      final SukoonAdjacentWaitlistResultV35 swept2 = queue.sweep(at: now);
      expect(swept2.promotedOffers, hasLength(1));
      expect(swept2.promotedOffers.single.entryId, 'big');
      expect(swept2.promotedOffers.single.isAdjacent, isTrue);
      expect(swept2.promotedOffers.single.seats, hasLength(4));
    });

    test('expired offer refuses accept and promotes next', () {
      final SukoonDynamicSeatPricingV35 pricing = buildPricing(
        rows: 1,
        seatsPerRow: 4,
      );
      final SukoonAdjacentSeatWaitlistV35 queue = SukoonAdjacentSeatWaitlistV35(
        pricing: pricing,
        offerMinutes: 15,
        clock: () => now,
      );
      final SukoonAdjacentWaitlistResultV35 first = queue.join(
        entryId: 'first',
        holderId: 'first-holder',
        partySize: 2,
        allowWhenAvailable: true,
        at: now,
      );
      expect(first.offer, isNotNull);
      expect(first.offer!.isAdjacent, isTrue);
      final SukoonAdjacentWaitlistResultV35 second = queue.join(
        entryId: 'second',
        holderId: 'second-holder',
        partySize: 2,
        allowWhenAvailable: true,
        at: now.add(const Duration(minutes: 1)),
      );
      // Remaining seats are scattered (1 and 4): second waits.
      expect(second.offer, isNull);
      final SukoonAdjacentWaitlistResultV35 late = queue.accept(
        'first',
        at: now.add(const Duration(minutes: 16)),
      );
      expect(late.success, isFalse);
      expect(late.reasonAr, contains('خلص قبل ما تقبل'));
      expect(late.promotedOffers, hasLength(1));
      expect(late.promotedOffers.single.entryId, 'second');
      expect(late.promotedOffers.single.isAdjacent, isTrue);
      expect(
        queue.entryById('first')!.status,
        SukoonWaitlistEntryStatusV34.expired,
      );
    });

    test('max total gates the offer until price falls inside bounds', () {
      final SukoonDynamicSeatPricingV35 pricing = buildPricing();
      final SukoonAdjacentSeatWaitlistV35 queue = SukoonAdjacentSeatWaitlistV35(
        pricing: pricing,
        clock: () => now,
      );
      // Adjacent pairs exist at 40000, above the party ceiling.
      final SukoonAdjacentWaitlistResultV35 joined = queue.join(
        entryId: 'frugal',
        holderId: 'frugal-holder',
        partySize: 2,
        zoneId: 'front',
        maxTotalPiastres: 35000,
        at: now,
      );
      expect(joined.success, isTrue);
      expect(joined.offer, isNull);
      // Quiet room reprices front to its floor 16000: pair 32000.
      pricing.reprice(
        zoneId: 'front',
        waitlistLength: 0,
        minutesToEvent: 99999,
        at: now,
      );
      expect(pricing.currentPricePiastres('front'), 16000);
      final SukoonAdjacentWaitlistResultV35 swept = queue.sweep(at: now);
      expect(swept.promotedOffers, hasLength(1));
      expect(swept.promotedOffers.single.totalPiastres, 32000);
      expect(swept.promotedOffers.single.withinCeiling, isTrue);
    });

    test('join refusals: duplicate, unknown zone, bad party', () {
      final SukoonDynamicSeatPricingV35 pricing = buildPricing();
      final SukoonAdjacentSeatWaitlistV35 queue = SukoonAdjacentSeatWaitlistV35(
        pricing: pricing,
        clock: () => now,
      );
      queue.join(
        entryId: 'a',
        holderId: 'holder-a',
        partySize: 6,
        zoneId: 'front',
        allowWhenAvailable: true,
        at: now,
      );
      expect(
        queue
            .join(
              entryId: 'a',
              holderId: 'other',
              partySize: 2,
              allowWhenAvailable: true,
              at: now,
            )
            .success,
        isFalse,
      );
      expect(
        queue
            .join(
              entryId: 'b',
              holderId: 'holder-a',
              partySize: 2,
              allowWhenAvailable: true,
              at: now,
            )
            .success,
        isFalse,
      );
      expect(
        queue
            .join(
              entryId: 'c',
              holderId: 'holder-c',
              partySize: 2,
              zoneId: 'ghost',
              at: now,
            )
            .success,
        isFalse,
      );
      expect(
        queue
            .join(entryId: 'd', holderId: 'holder-d', partySize: 0, at: now)
            .success,
        isFalse,
      );
      expect(queue.accept('ghost', at: now).success, isFalse);
      expect(queue.cancel('ghost', at: now).success, isFalse);
    });

    test('demo queue offers adjacent blocks, JSON and audit', () {
      final SukoonAdjacentSeatWaitlistV35 queue =
          SukoonAdjacentSeatWaitlistV35.demo();
      expect(queue.activeEntries, hasLength(2));
      for (final SukoonAdjacentWaitlistEntryV35 entry in queue.activeEntries) {
        expect(entry.offer, isNotNull);
        expect(entry.offer!.isAdjacent, isTrue);
        expect(entry.offer!.withinCeiling, isTrue);
      }
      final Map<String, Object?> json =
          jsonDecode(queue.exportJson()) as Map<String, Object?>;
      expect(json['roomId'], 'demo-room');
      final SukoonSlopAuditResult audit = SukoonSlopAudit.check(
        queue.auditInput,
      );
      expect(audit.passed, isTrue, reason: audit.summaryAr);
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

    testWidgets('morning plan card labels prediction, apply wired', (
      WidgetTester tester,
    ) async {
      bool applied = false;
      await pump(
        tester,
        SukoonMorningVoiceIslandCardV35(
          plan: SukoonMorningVoiceIslandPlanV35.demo(),
          onApply: () => applied = true,
        ),
      );
      expect(find.textContaining('خطة متوقعة'), findsWidgets);
      expect(find.textContaining('ما اتطبقتش'), findsWidgets);
      expect(find.textContaining('ساعات الهدوء'), findsWidgets);
      await tester.ensureVisible(find.text('طبّق الخطة'));
      await tester.pump();
      await tester.tap(find.text('طبّق الخطة'));
      expect(applied, isTrue);
    });

    testWidgets('auto-aligned karaoke card shows measured/estimated', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        SukoonAutoAlignedKaraokeCardV35(
          result: SukoonAutoAlignedKaraokeV35.demo(),
          onExportDaw: () {},
        ),
      );
      expect(find.textContaining('كاراوكي بمحاذاة'), findsOneWidget);
      expect(find.textContaining('كلمة مقاسة'), findsWidgets);
      expect(find.textContaining('اترفضت'), findsWidgets);
      expect(find.text('صدّر علامات الكلمات'), findsOneWidget);
    });

    testWidgets('dynamic pricing card shows bounds and queue', (
      WidgetTester tester,
    ) async {
      final SukoonAdjacentSeatWaitlistV35 queue =
          SukoonAdjacentSeatWaitlistV35.demo();
      await pump(
        tester,
        SukoonDynamicSeatPricingCardV35(
          pricing: queue.pricing,
          waitlist: queue,
          onJoinWaitlist: () {},
        ),
      );
      expect(find.textContaining('أسعار متحركة بحدود معلنة'), findsOneWidget);
      expect(find.textContaining('ما تعدّيش الحد الأقصى'), findsWidgets);
      expect(find.textContaining('انتظار مقاعد متجاورة'), findsWidgets);
      expect(find.text('ادخل انتظار المتجاور'), findsOneWidget);
    });
  });
}
