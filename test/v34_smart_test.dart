// Sukoon UI v34 (smart) tests: morning cap linked to the actual
// summary time + a week simulation of reaction-based cap
// adjustment (forecast labelled, applies nothing, urgent always
// immediate, never past 11:00), karaoke measured word timing from
// the host (monotonic validation, estimated fallback labelled) +
// DAW export with linked audio file references (JSON/RPP/text
// deterministic, no invented audio), seat price zones + fair
// waitlist when sold out (offer expiry, promotion) + batch entry
// scanning (duplicates/tampered rejected with Arabic reasons,
// partial-success report), JSON round-trips, audit, widgets.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v31/sukoon_smart_v31.dart';
import 'package:sukoon_ui/src/sukoon/v32/sukoon_smart_v32.dart';
import 'package:sukoon_ui/src/sukoon/v33/sukoon_smart_v33.dart';
import 'package:sukoon_ui/src/sukoon/v34/sukoon_smart_v34.dart';

final DateTime _now = DateTime(2026, 12, 26, 8);

List<SukoonMorningDelayObservationV33> keptHistory({int delay = 30}) =>
    <SukoonMorningDelayObservationV33>[
      for (int i = 1; i <= 4; i++)
        SukoonMorningDelayObservationV33(
          at: _now.subtract(Duration(days: i)),
          delayMinutes: delay,
          reaction: SukoonMorningDelayReactionV33.kept,
        ),
    ];

List<SukoonMorningWeekScenarioDayV34> weekOf(
  SukoonMorningDelayReactionV33 reaction, {
  int requested = 30,
  int urgent = 0,
}) => <SukoonMorningWeekScenarioDayV34>[
  for (int i = 0; i < 7; i++)
    SukoonMorningWeekScenarioDayV34(
      assumedReaction: reaction,
      requestedDelayMinutes: requested,
      urgentCount: urgent,
    ),
];

void main() {
  group('morning cap linked to actual summary time', () {
    test('late actual summary shrinks the cap to the 11:00 room', () {
      final SukoonLinkedMorningCapPlanV34 plan =
          const SukoonMorningCapLinkerV34().link(
            observations: keptHistory(),
            now: _now,
            actualSummaryTime: const SukoonActualSummaryTimeV34(
              hour: 10,
              minute: 40,
            ),
            requestedDelayMinutes: 40,
          );
      expect(plan.suggestion.suggestedCapMinutes, 20);
      expect(plan.roomBeforeLatestMinutes, 20);
      expect(plan.effectiveCapMinutes, 20);
      expect(plan.effectiveDelayMinutes, 20);
      expect(plan.landingMinuteOfDay, 11 * 60);
      expect(plan.cappedByLatest, isTrue);
      expect(plan.summaryAlreadyPastLatest, isFalse);
      expect(plan.explanationAr, contains('العاجل بيوصلك فورًا'));
    });

    test('early actual summary: learned cap is the binding limit', () {
      final SukoonLinkedMorningCapPlanV34 plan =
          const SukoonMorningCapLinkerV34().link(
            observations: keptHistory(),
            now: _now,
            actualSummaryTime: const SukoonActualSummaryTimeV34(
              hour: 7,
              minute: 30,
            ),
            requestedDelayMinutes: 40,
          );
      expect(plan.suggestion.suggestedCapMinutes, 30);
      expect(plan.effectiveCapMinutes, 30);
      expect(plan.effectiveDelayMinutes, 30);
      expect(plan.landingMinuteOfDay, 8 * 60);
      expect(plan.cappedByLearnedCap, isTrue);
      expect(plan.cappedByLatest, isFalse);
    });

    test('linking a blind-learned cap to a late actual time tightens it', () {
      final SukoonMorningCapSuggestionV33 blind =
          const SukoonMorningDelayLearnerV33().suggest(
            observations: keptHistory(),
            now: _now,
          );
      expect(blind.suggestedCapMinutes, 30);
      final SukoonLinkedMorningCapPlanV34 plan =
          const SukoonMorningCapLinkerV34().linkSuggestion(
            suggestion: blind,
            actualSummaryTime: const SukoonActualSummaryTimeV34(
              hour: 10,
              minute: 50,
            ),
            requestedDelayMinutes: 30,
          );
      expect(plan.effectiveCapMinutes, 10);
      expect(plan.effectiveDelayMinutes, 10);
      expect(plan.landingMinuteOfDay, 11 * 60);
    });

    test('actual time already past 11:00: zero delay, stated honestly', () {
      final SukoonLinkedMorningCapPlanV34 plan =
          const SukoonMorningCapLinkerV34().link(
            observations: keptHistory(),
            now: _now,
            actualSummaryTime: const SukoonActualSummaryTimeV34(
              hour: 11,
              minute: 30,
            ),
            requestedDelayMinutes: 30,
          );
      expect(plan.summaryAlreadyPastLatest, isTrue);
      expect(plan.effectiveDelayMinutes, 0);
      expect(plan.roomBeforeLatestMinutes, 0);
      expect(plan.explanationAr, contains('بعد آخر حد'));
    });

    test('urgent delivers immediately under every linked plan', () {
      for (final (int, int) time in <(int, int)>[(7, 30), (10, 59), (11, 30)]) {
        final SukoonLinkedMorningCapPlanV34 plan =
            const SukoonMorningCapLinkerV34().link(
              observations: keptHistory(),
              now: _now,
              actualSummaryTime: SukoonActualSummaryTimeV34(
                hour: time.$1,
                minute: time.$2,
              ),
              requestedDelayMinutes: 45,
            );
        final SukoonMorningDeliveryDecisionV33 urgent = plan.decideDelivery(
          urgent: true,
        );
        expect(urgent.deliverImmediately, isTrue);
        expect(urgent.summaryMinuteOfDay, isNull);
        final SukoonMorningDeliveryDecisionV33 calm = plan.decideDelivery(
          urgent: false,
        );
        expect(calm.deliverImmediately, isFalse);
        expect(calm.summaryMinuteOfDay, plan.landingMinuteOfDay);
      }
    });

    test('plan JSON round-trip + audit', () {
      final SukoonLinkedMorningCapPlanV34 plan =
          SukoonLinkedMorningCapPlanV34.demo();
      final SukoonLinkedMorningCapPlanV34 back =
          SukoonLinkedMorningCapPlanV34.fromJson(
            jsonDecode(plan.exportJson()) as Map<String, Object?>,
          );
      expect(back.effectiveDelayMinutes, plan.effectiveDelayMinutes);
      expect(back.landingMinuteOfDay, plan.landingMinuteOfDay);
      expect(back.actualSummaryTime.minuteOfDay, 7 * 60 + 45);
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(
        plan.auditInput,
      );
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('week simulation of cap adjustment', () {
    SukoonMorningWeekSimulationV34 simulate(
      List<SukoonMorningWeekScenarioDayV34> scenario, {
      List<SukoonMorningDelayObservationV33>? observations,
      SukoonActualSummaryTimeV34 actual = const SukoonActualSummaryTimeV34(
        hour: 7,
        minute: 45,
      ),
    }) => const SukoonMorningWeekSimulatorV34().simulateWeek(
      observations: observations ?? keptHistory(),
      firstMorning: DateTime(2026, 12, 27),
      actualSummaryTime: actual,
      scenario: scenario,
    );

    test('a week of complaints forecasts the cap down, applying nothing', () {
      final List<SukoonMorningDelayObservationV33> history = keptHistory();
      final SukoonMorningWeekSimulationV34 sim = simulate(
        weekOf(SukoonMorningDelayReactionV33.complained, urgent: 1),
        observations: history,
      );
      expect(sim.days, hasLength(7));
      expect(sim.applied, isFalse);
      expect(sim.isForecast, isTrue);
      expect(sim.forecastLabelAr, contains('ما اتطبقش حاجة'));
      expect(sim.explanationAr, contains('ما طبّقتش حاجة'));
      expect(sim.startingCapMinutes, 30);
      expect(sim.endingCapMinutes, lessThan(sim.startingCapMinutes));
      expect(sim.totalUrgentImmediate, 7);
      // The caller's history is untouched: simulation applied nothing.
      expect(history, hasLength(4));
      for (final SukoonMorningWeekSimDayV34 d in sim.days) {
        expect(d.isForecast, isTrue);
        expect(d.urgentDeliverImmediately, isTrue);
        expect(d.landingMinuteOfDay, lessThanOrEqualTo(11 * 60));
        expect(d.explanationAr, contains('توقع'));
        expect(d.explanationAr, contains('ما اتطبقش حاجة'));
      }
      // Cap moves monotonically down under daily complaints.
      for (int i = 1; i < 7; i++) {
        expect(
          sim.days[i].capBeforeMinutes,
          lessThanOrEqualTo(sim.days[i - 1].capBeforeMinutes),
        );
      }
    });

    test('a week of keeps forecasts a steady cap at the kept delay', () {
      final SukoonMorningWeekSimulationV34 sim = simulate(
        weekOf(SukoonMorningDelayReactionV33.kept),
      );
      expect(sim.startingCapMinutes, 30);
      expect(sim.endingCapMinutes, 30);
      for (final SukoonMorningWeekSimDayV34 d in sim.days) {
        expect(d.effectiveDelayMinutes, 30);
        expect(d.landingMinuteOfDay, 7 * 60 + 45 + 30);
      }
    });

    test('late actual time caps every simulated landing at 11:00', () {
      final SukoonMorningWeekSimulationV34 sim = simulate(
        weekOf(SukoonMorningDelayReactionV33.kept, requested: 45),
        actual: const SukoonActualSummaryTimeV34(hour: 10, minute: 50),
      );
      for (final SukoonMorningWeekSimDayV34 d in sim.days) {
        expect(d.effectiveDelayMinutes, lessThanOrEqualTo(10));
        expect(d.landingMinuteOfDay, lessThanOrEqualTo(11 * 60));
      }
    });

    test('per-day actual time moves are honoured in the forecast', () {
      final List<SukoonMorningWeekScenarioDayV34> scenario = weekOf(
        SukoonMorningDelayReactionV33.kept,
      );
      scenario[3] = const SukoonMorningWeekScenarioDayV34(
        assumedReaction: SukoonMorningDelayReactionV33.kept,
        requestedDelayMinutes: 30,
        actualSummaryTime: SukoonActualSummaryTimeV34(hour: 10, minute: 45),
      );
      final SukoonMorningWeekSimulationV34 sim = simulate(scenario);
      expect(sim.days[3].effectiveDelayMinutes, 15);
      expect(sim.days[3].landingMinuteOfDay, 11 * 60);
      expect(sim.days[2].landingMinuteOfDay, 7 * 60 + 45 + 30);
    });

    test('simulation is deterministic and refuses a non-week scenario', () {
      final SukoonMorningWeekSimulationV34 a = simulate(
        weekOf(SukoonMorningDelayReactionV33.undone),
      );
      final SukoonMorningWeekSimulationV34 b = simulate(
        weekOf(SukoonMorningDelayReactionV33.undone),
      );
      expect(a.exportJson(), b.exportJson());
      expect(
        () =>
            simulate(weekOf(SukoonMorningDelayReactionV33.kept).sublist(0, 6)),
        throwsArgumentError,
      );
    });

    test('demo simulation + audit', () {
      final SukoonMorningWeekSimulationV34 sim =
          SukoonMorningWeekSimulationV34.demo();
      expect(sim.days, hasLength(7));
      expect(sim.applied, isFalse);
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(
        sim.auditInput,
      );
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('karaoke measured word timing', () {
    SukoonKaraokeLineV33 line(
      int index,
      String text,
      double start,
      double end,
      List<String> words,
    ) {
      final double span = (end - start) / words.length;
      return SukoonKaraokeLineV33(
        index: index,
        sectionId: 's1',
        sectionLabelAr: 'الكوبليه',
        text: text,
        startMs: start,
        endMs: end,
        sectionOffsetMs: 0,
        wordTimingEstimated: true,
        words: <SukoonKaraokeWordV33>[
          for (int i = 0; i < words.length; i++)
            SukoonKaraokeWordV33(
              text: words[i],
              startMs: start + span * i,
              endMs: start + span * (i + 1),
              lineIndex: index,
              wordIndex: i,
              sectionId: 's1',
            ),
        ],
      );
    }

    SukoonKaraokeTrackV33 track() => SukoonKaraokeTrackV33(
      titleAr: 'اختبار',
      durationMs: 24000,
      explanationAr: 'تراك يدوي للاختبار.',
      warningsAr: const <String>[],
      lines: <SukoonKaraokeLineV33>[
        line(0, 'واحد اتنين', 2000, 6000, <String>['واحد', 'اتنين']),
        line(1, 'تلاتة اربعة', 10000, 14000, <String>['تلاتة', 'اربعة']),
        line(2, 'خمسة', 20000, 24000, <String>['خمسة']),
      ],
    );

    SukoonMeasuredWordTimingV34 m(
      int lineIndex,
      int wordIndex,
      double start,
      double end, {
      String? text,
    }) => SukoonMeasuredWordTimingV34(
      lineIndex: lineIndex,
      wordIndex: wordIndex,
      startMs: start,
      endMs: end,
      text: text,
    );

    test('valid measured timing replaces the estimate, gaps allowed', () {
      final SukoonMeasuredKaraokeResultV34 r =
          const SukoonMeasuredKaraokeBuilderV34().applyMeasured(
            track: track(),
            measured: <SukoonMeasuredWordTimingV34>[
              m(0, 0, 2100, 3500, text: 'واحد'),
              m(0, 1, 3800, 5900, text: 'اتنين'),
            ],
          );
      expect(r.measuredLineCount, 1);
      expect(r.estimatedLineCount, 2);
      expect(r.track.lines[0].wordTimingEstimated, isFalse);
      expect(r.track.lines[0].words[0].startMs, 2100);
      expect(r.track.lines[0].words[1].endMs, 5900);
      expect(r.reportForLine(0)?.source, SukoonWordTimingSourceV34.measured);
      expect(
        r.reportForLine(1)?.source,
        SukoonWordTimingSourceV34.estimatedNoData,
      );
      expect(r.track.lines[1].wordTimingEstimated, isTrue);
      expect(r.track.wordAt(3000)?.text, 'واحد');
      expect(r.track.wordAt(3600), isNull); // the measured pause
      expect(r.explanationAr, contains('قياس حقيقي'));
    });

    test('non-monotonic timing falls back to labelled estimate', () {
      final SukoonKaraokeTrackV33 before = track();
      final SukoonMeasuredKaraokeResultV34 r =
          const SukoonMeasuredKaraokeBuilderV34().applyMeasured(
            track: before,
            measured: <SukoonMeasuredWordTimingV34>[
              m(1, 0, 12000, 13000),
              m(1, 1, 11000, 12500),
            ],
          );
      expect(r.measuredLineCount, 0);
      expect(
        r.reportForLine(1)?.source,
        SukoonWordTimingSourceV34.estimatedFallback,
      );
      expect(r.issuesAr.join(' '), contains('مش ماشي لقدام'));
      expect(r.track.lines[1].wordTimingEstimated, isTrue);
      expect(
        r.track.lines[1].words[0].startMs,
        before.lines[1].words[0].startMs,
      );
    });

    test('overlapping words, partial coverage and text mismatch refuse', () {
      final SukoonMeasuredKaraokeResultV34 overlap =
          const SukoonMeasuredKaraokeBuilderV34().applyMeasured(
            track: track(),
            measured: <SukoonMeasuredWordTimingV34>[
              m(0, 0, 2000, 4500),
              m(0, 1, 4000, 6000),
            ],
          );
      expect(overlap.issuesAr.join(' '), contains('قبل ما اللي قبلها تخلص'));
      expect(overlap.measuredLineCount, 0);

      final SukoonMeasuredKaraokeResultV34 partial =
          const SukoonMeasuredKaraokeBuilderV34().applyMeasured(
            track: track(),
            measured: <SukoonMeasuredWordTimingV34>[m(0, 0, 2000, 4000)],
          );
      expect(partial.issuesAr.join(' '), contains('جزئي'));
      expect(
        partial.reportForLine(0)?.source,
        SukoonWordTimingSourceV34.estimatedFallback,
      );

      final SukoonMeasuredKaraokeResultV34 mismatch =
          const SukoonMeasuredKaraokeBuilderV34().applyMeasured(
            track: track(),
            measured: <SukoonMeasuredWordTimingV34>[
              m(0, 0, 2000, 4000, text: 'تسعة'),
              m(0, 1, 4000, 6000, text: 'اتنين'),
            ],
          );
      expect(mismatch.issuesAr.join(' '), contains('كلمات تانية'));
      expect(mismatch.measuredLineCount, 0);
    });

    test('out-of-line, duplicate and unknown-line timing are reported', () {
      final SukoonMeasuredKaraokeResultV34 r =
          const SukoonMeasuredKaraokeBuilderV34().applyMeasured(
            track: track(),
            measured: <SukoonMeasuredWordTimingV34>[
              m(0, 0, 1000, 3000),
              m(0, 1, 3000, 6000),
              m(2, 0, 20000, 22000),
              m(2, 0, 22000, 24000),
              m(9, 0, 0, 1000),
            ],
          );
      expect(r.issuesAr.join(' '), contains('بره حدود السطر'));
      expect(r.issuesAr.join(' '), contains('قياسين'));
      expect(r.issuesAr.join(' '), contains('مش موجود'));
      expect(r.measuredLineCount, 0);
    });

    test('monotonic across lines: a line cannot start before the '
        'previous measured line ended', () {
      final SukoonKaraokeTrackV33 close = SukoonKaraokeTrackV33(
        titleAr: 'اختبار',
        durationMs: 9000,
        explanationAr: 'تراك يدوي.',
        warningsAr: const <String>[],
        lines: <SukoonKaraokeLineV33>[
          line(0, 'واحد', 2000, 6000, <String>['واحد']),
          line(1, 'اتنين', 5500, 9000, <String>['اتنين']),
        ],
      );
      final SukoonMeasuredKaraokeResultV34 r =
          const SukoonMeasuredKaraokeBuilderV34().applyMeasured(
            track: close,
            measured: <SukoonMeasuredWordTimingV34>[
              m(0, 0, 2000, 5900),
              m(1, 0, 5600, 8000),
            ],
          );
      expect(r.measuredLineCount, 1);
      expect(
        r.reportForLine(1)?.source,
        SukoonWordTimingSourceV34.estimatedFallback,
      );
      expect(r.issuesAr.join(' '), contains('الترتيب العام'));
    });

    test('demo result shows measured + fallback, JSON + audit', () {
      final SukoonMeasuredKaraokeResultV34 r =
          SukoonMeasuredKaraokeResultV34.demo();
      expect(r.measuredLineCount, greaterThanOrEqualTo(1));
      expect(
        r.reports.any(
          (SukoonKaraokeLineTimingReportV34 x) =>
              x.source == SukoonWordTimingSourceV34.estimatedFallback,
        ),
        isTrue,
      );
      final Map<String, Object?> json =
          jsonDecode(r.exportJson()) as Map<String, Object?>;
      expect(json['measuredLineCount'], r.measuredLineCount);
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(r.auditInput);
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('DAW export with linked audio files', () {
    SukoonPcmSamples samples(int frames) => SukoonPcmSamples(
      sampleRate: 8000,
      channels: 1,
      interleaved: List<double>.filled(frames, 0.25),
    );

    SukoonDawProjectV33 projectWithSamples() =>
        const SukoonDawProjectBuilderV33().build(
          alignment: SukoonLyricsAlignmentV32.demo(),
          referenceSamples: samples(8000),
          guestSamples: samples(8000),
          tempoBpm: 90,
        );

    test('unlinked tracks export no item, even with host samples', () {
      final SukoonLinkedDawProjectV34 linked = const SukoonDawAudioLinkerV34()
          .link(
            project: projectWithSamples(),
            fileRefs: const <SukoonDawAudioFileRefV34>[],
          );
      expect(linked.exportableTracks, 0);
      expect(linked.exportRpp(), isNot(contains('<ITEM')));
      expect(linked.exportRpp(), contains('nothing invented'));
      expect(linked.explanationAr, contains('ما اتأكدناش'));
    });

    test('linked file exports its real path in JSON, RPP and text', () {
      final SukoonLinkedDawProjectV34 linked = const SukoonDawAudioLinkerV34()
          .link(
            project: projectWithSamples(),
            fileRefs: const <SukoonDawAudioFileRefV34>[
              SukoonDawAudioFileRefV34(
                trackId: 'reference',
                filePath: 'audio/takes/ref take 2.wav',
                sampleRate: 8000,
                channels: 1,
                formatLabel: 'wav',
              ),
              SukoonDawAudioFileRefV34(
                trackId: 'guest',
                filePath: '/home/host/guest.wav',
                durationMs: 30000,
              ),
            ],
          );
      expect(linked.exportableTracks, 2);
      expect(
        linked.linkedTrack('reference')?.status,
        SukoonDawLinkStatusV34.linkedExportable,
      );
      final String rpp = linked.exportRpp();
      expect(rpp, contains('FILE "audio/takes/ref take 2.wav"'));
      expect(rpp, contains('FILE "/home/host/guest.wav"'));
      expect(rpp, contains('not verified on disk'));
      expect(linked.exportText(), contains('file=audio/takes/ref take 2.wav'));
      expect(
        linked.exportText(),
        contains('fileReferencesVerifiedOnDisk=false'),
      );
      final Map<String, Object?> json =
          jsonDecode(linked.exportJson()) as Map<String, Object?>;
      expect(json['format'], 'sukoon-daw-project-linked');
      expect(json['fileReferencesVerifiedOnDisk'], isFalse);
    });

    test('exports are deterministic regardless of reference order', () {
      const List<SukoonDawAudioFileRefV34> refs = <SukoonDawAudioFileRefV34>[
        SukoonDawAudioFileRefV34(
          trackId: 'guest',
          filePath: 'audio/guest.wav',
          durationMs: 30000,
        ),
        SukoonDawAudioFileRefV34(
          trackId: 'reference',
          filePath: 'audio/ref.wav',
          durationMs: 32000,
        ),
      ];
      final SukoonLinkedDawProjectV34 a = const SukoonDawAudioLinkerV34().link(
        project: SukoonDawProjectV33.demo(),
        fileRefs: refs,
      );
      final SukoonLinkedDawProjectV34 b = const SukoonDawAudioLinkerV34().link(
        project: SukoonDawProjectV33.demo(),
        fileRefs: refs.reversed.toList(),
      );
      expect(a.exportRpp(), b.exportRpp());
      expect(a.exportJson(), b.exportJson());
      expect(a.exportText(), b.exportText());
      expect(a.exportRpp(), a.exportRpp());
    });

    test('linked without any known length exports no invented item', () {
      final SukoonLinkedDawProjectV34 linked = const SukoonDawAudioLinkerV34()
          .link(
            project: SukoonDawProjectV33.demo(),
            fileRefs: const <SukoonDawAudioFileRefV34>[
              SukoonDawAudioFileRefV34(
                trackId: 'guest',
                filePath: 'audio/guest.wav',
              ),
            ],
          );
      expect(
        linked.linkedTrack('guest')?.status,
        SukoonDawLinkStatusV34.linkedNoLength,
      );
      expect(linked.linkedTrack('guest')?.problemAr, contains('مش هنخترع'));
      expect(linked.exportRpp(), isNot(contains('FILE "audio/guest.wav"')));
    });

    test('unknown, duplicate and empty references are reported', () {
      final SukoonLinkedDawProjectV34 linked = const SukoonDawAudioLinkerV34()
          .link(
            project: SukoonDawProjectV33.demo(),
            fileRefs: const <SukoonDawAudioFileRefV34>[
              SukoonDawAudioFileRefV34(
                trackId: 'nope',
                filePath: 'audio/nope.wav',
                durationMs: 1000,
              ),
              SukoonDawAudioFileRefV34(
                trackId: 'guest',
                filePath: 'audio/b.wav',
                durationMs: 1000,
              ),
              SukoonDawAudioFileRefV34(
                trackId: 'guest',
                filePath: 'audio/a.wav',
                durationMs: 1000,
              ),
              SukoonDawAudioFileRefV34(trackId: 'reference', filePath: '  '),
            ],
          );
      expect(linked.issuesAr.join(' '), contains('مش موجود في المشروع'));
      expect(linked.issuesAr.join(' '), contains('أكتر من مرجع'));
      // Sorted first wins, whatever the input order was.
      expect(linked.linkedTrack('guest')?.fileRef?.filePath, 'audio/a.wav');
      expect(
        linked.linkedTrack('reference')?.status,
        SukoonDawLinkStatusV34.invalidRef,
      );
    });

    test('demo linked project + audit', () {
      final SukoonLinkedDawProjectV34 linked = SukoonLinkedDawProjectV34.demo();
      expect(linked.exportableTracks, 1);
      expect(linked.exportRpp(), contains('audio/reference-demo.wav'));
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(
        linked.auditInput,
      );
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('seat price zones', () {
    final DateTime t0 = DateTime(2026, 12, 26, 18);
    SukoonAudienceSeatMapV33 room() => SukoonAudienceSeatMapV33.grid(
      roomId: 'room-1',
      rowCount: 2,
      seatsPerRow: 3,
      pricePiastres: 10000,
      clock: () => t0,
    );
    SukoonSeatPriceZonePlanV34 planFor(SukoonAudienceSeatMapV33 map) =>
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
              pricePiastres: 5000,
              rowFrom: 2,
              rowTo: 2,
              seatFrom: 1,
              seatTo: 2,
            ),
          ],
        );

    test('zone prices, unzoned seats and exact quotes', () {
      final SukoonSeatPriceZonePlanV34 plan = planFor(room());
      expect(plan.zoneForSeat(1, 2)?.id, 'front');
      expect(plan.zoneForSeat(2, 1)?.id, 'back');
      expect(plan.zoneForSeat(2, 3), isNull);
      expect(plan.unzonedCount, 1);
      expect(plan.summaryFor('front').seatCount, 3);
      expect(plan.summaryFor('back').availableCount, 2);
      final SukoonSeatZoneQuoteV34 quote = plan.quote(const <(int, int)>[
        (1, 1),
        (2, 1),
        (2, 3),
      ]);
      expect(quote.success, isTrue);
      expect(quote.totalPiastres, 20000 + 5000 + 10000);
      expect(quote.lines[2].zoneId, isNull);
      expect(quote.reasonAr, contains('بالظبط'));
    });

    test('quote refuses unknown, duplicate and empty requests', () {
      final SukoonSeatPriceZonePlanV34 plan = planFor(room());
      expect(plan.quote(const <(int, int)>[(9, 9)]).success, isFalse);
      expect(
        plan.quote(const <(int, int)>[(1, 1), (1, 1)]).reasonAr,
        contains('مرتين'),
      );
      expect(plan.quote(const <(int, int)>[]).success, isFalse);
    });

    test('overlap: first declared zone wins and it is reported', () {
      final SukoonSeatPriceZonePlanV34 plan =
          const SukoonSeatPriceZonePlannerV34().plan(
            seatMap: room(),
            zones: const <SukoonSeatPriceZoneV34>[
              SukoonSeatPriceZoneV34(
                id: 'all',
                labelAr: 'الكل',
                pricePiastres: 15000,
                rowFrom: 1,
                rowTo: 2,
              ),
              SukoonSeatPriceZoneV34(
                id: 'front',
                labelAr: 'قدام',
                pricePiastres: 20000,
                rowFrom: 1,
                rowTo: 1,
              ),
              SukoonSeatPriceZoneV34(
                id: 'bad',
                labelAr: 'غلط',
                pricePiastres: -100,
                rowFrom: 1,
                rowTo: 1,
              ),
              SukoonSeatPriceZoneV34(
                id: 'all',
                labelAr: 'مكررة',
                pricePiastres: 1,
                rowFrom: 1,
                rowTo: 1,
              ),
            ],
          );
      expect(plan.zones.map((SukoonSeatPriceZoneV34 z) => z.id), <String>[
        'all',
        'front',
      ]);
      expect(plan.zoneForSeat(1, 1)?.id, 'all');
      expect(plan.issuesAr.join(' '), contains('بتتداخل'));
      expect(plan.issuesAr.join(' '), contains('اترفضت'));
      expect(plan.issuesAr.join(' '), contains('مكررة'));
    });

    test('sold-out zone and zone revenue are exact', () {
      final SukoonAudienceSeatMapV33 map = room();
      map.confirmSale(
        const <(int, int)>[(1, 1), (1, 2), (1, 3)],
        holderId: 'buyer',
        allowDirectSale: true,
        at: t0,
      );
      final SukoonSeatPriceZonePlanV34 plan = planFor(map);
      expect(plan.isZoneSoldOut('front'), isTrue);
      expect(plan.isZoneSoldOut('back'), isFalse);
      expect(plan.summaryFor('front').soldRevenuePiastres, 60000);
      expect(plan.soldTotalPiastres, 60000);
      expect(plan.summaryAr, contains('خلصت'));
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(
        plan.auditInput,
      );
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('seat waitlist when sold out', () {
    final DateTime t0 = DateTime(2026, 12, 26, 18);

    test('join refuses while fitting seats are available', () {
      final SukoonAudienceSeatMapV33 map = SukoonAudienceSeatMapV33.grid(
        roomId: 'room-1',
        rowCount: 1,
        seatsPerRow: 2,
        clock: () => t0,
      );
      final SukoonSeatWaitlistV34 queue = SukoonSeatWaitlistV34(
        seatMap: map,
        clock: () => t0,
      );
      final SukoonWaitlistActionResultV34 r = queue.join(
        entryId: 'w1',
        holderId: 'a',
        partySize: 1,
        at: t0,
      );
      expect(r.success, isFalse);
      expect(r.reasonAr, contains('احجز مباشرة'));
    });

    test('fair order, offer expiry promotes next, accept sells', () {
      final SukoonAudienceSeatMapV33 map = SukoonAudienceSeatMapV33.grid(
        roomId: 'room-1',
        rowCount: 1,
        seatsPerRow: 2,
        pricePiastres: 10000,
        clock: () => t0,
      );
      map.pick(
        const <(int, int)>[(1, 1), (1, 2)],
        holderId: 'holder-x',
        holdMinutes: 10,
        at: t0,
      );
      final SukoonSeatWaitlistV34 queue = SukoonSeatWaitlistV34(
        seatMap: map,
        offerMinutes: 15,
        clock: () => t0,
      );
      expect(
        queue.join(entryId: 'w1', holderId: 'a', partySize: 1, at: t0).success,
        isTrue,
      );
      expect(
        queue
            .join(
              entryId: 'w2',
              holderId: 'b',
              partySize: 1,
              at: t0.add(const Duration(minutes: 1)),
            )
            .success,
        isTrue,
      );
      expect(queue.positionOf('w1'), 1);
      expect(queue.positionOf('w2'), 2);
      // One active entry per holder keeps the order fair.
      expect(
        queue.join(entryId: 'w3', holderId: 'a', partySize: 1, at: t0).success,
        isFalse,
      );

      // Hold lapses: both seats free, both waiters offered in order.
      final SukoonWaitlistActionResultV34 swept = queue.sweep(
        at: t0.add(const Duration(minutes: 11)),
      );
      expect(swept.promotedOffers, hasLength(2));
      expect(swept.promotedOffers[0].entryId, 'w1');
      expect(swept.promotedOffers[1].entryId, 'w2');
      expect(map.heldCount, 2);

      // w1 lets the offer expire; w2 accepts and buys.
      final DateTime later = t0.add(const Duration(minutes: 27));
      final SukoonWaitlistActionResultV34 accepted = queue.accept(
        'w2',
        at: t0.add(const Duration(minutes: 20)),
      );
      expect(accepted.success, isTrue);
      expect(accepted.offer?.totalPiastres, 10000);
      expect(map.soldCount, 1);
      expect(map.seatsOf('b').single.state, SukoonSeatStateV33.sold);

      final SukoonWaitlistActionResultV34 expiredSweep = queue.sweep(at: later);
      expect(
        queue.entryById('w1')?.status,
        SukoonWaitlistEntryStatusV34.expired,
      );
      expect(expiredSweep.reasonAr, contains('خلص'));
      expect(map.availableCount, 1);
    });

    test('decline and cancel promote the next in line', () {
      final SukoonAudienceSeatMapV33 map = SukoonAudienceSeatMapV33.grid(
        roomId: 'room-1',
        rowCount: 1,
        seatsPerRow: 1,
        clock: () => t0,
      );
      map.pick(
        const <(int, int)>[(1, 1)],
        holderId: 'holder-x',
        holdMinutes: 5,
        at: t0,
      );
      final SukoonSeatWaitlistV34 queue = SukoonSeatWaitlistV34(
        seatMap: map,
        clock: () => t0,
      );
      queue.join(entryId: 'w1', holderId: 'a', partySize: 1, at: t0);
      queue.join(entryId: 'w2', holderId: 'b', partySize: 1, at: t0);
      queue.join(entryId: 'w3', holderId: 'c', partySize: 1, at: t0);
      queue.sweep(at: t0.add(const Duration(minutes: 6)));
      expect(
        queue.entryById('w1')?.status,
        SukoonWaitlistEntryStatusV34.offered,
      );

      final SukoonWaitlistActionResultV34 declined = queue.decline(
        'w1',
        at: t0.add(const Duration(minutes: 7)),
      );
      expect(declined.success, isTrue);
      expect(declined.promotedOffers.single.entryId, 'w2');
      expect(
        queue.entryById('w2')?.status,
        SukoonWaitlistEntryStatusV34.offered,
      );
      expect(map.cellAt(1, 1)?.holderId, 'b');

      final SukoonWaitlistActionResultV34 cancelled = queue.cancel(
        'w3',
        at: t0.add(const Duration(minutes: 8)),
      );
      expect(cancelled.success, isTrue);
      expect(queue.waitingEntries, isEmpty);
    });

    test('accepting an expired offer refuses and promotes next', () {
      final SukoonAudienceSeatMapV33 map = SukoonAudienceSeatMapV33.grid(
        roomId: 'room-1',
        rowCount: 1,
        seatsPerRow: 1,
        clock: () => t0,
      );
      map.pick(
        const <(int, int)>[(1, 1)],
        holderId: 'holder-x',
        holdMinutes: 5,
        at: t0,
      );
      final SukoonSeatWaitlistV34 queue = SukoonSeatWaitlistV34(
        seatMap: map,
        offerMinutes: 10,
        clock: () => t0,
      );
      queue.join(entryId: 'w1', holderId: 'a', partySize: 1, at: t0);
      queue.join(entryId: 'w2', holderId: 'b', partySize: 1, at: t0);
      queue.sweep(at: t0.add(const Duration(minutes: 6)));
      final SukoonWaitlistActionResultV34 late = queue.accept(
        'w1',
        at: t0.add(const Duration(minutes: 17)),
      );
      expect(late.success, isFalse);
      expect(late.reasonAr, contains('خلص'));
      expect(late.promotedOffers.single.entryId, 'w2');
      expect(map.cellAt(1, 1)?.holderId, 'b');
    });

    test('zone waitlist: sold-out zone queues while others stay open', () {
      final SukoonAudienceSeatMapV33 map = SukoonAudienceSeatMapV33.grid(
        roomId: 'room-1',
        rowCount: 2,
        seatsPerRow: 2,
        pricePiastres: 10000,
        clock: () => t0,
      );
      map.pick(
        const <(int, int)>[(1, 1), (1, 2)],
        holderId: 'holder-x',
        holdMinutes: 5,
        at: t0,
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
                pricePiastres: 5000,
                rowFrom: 2,
                rowTo: 2,
              ),
            ],
          );
      final SukoonSeatWaitlistV34 queue = SukoonSeatWaitlistV34(
        seatMap: map,
        zonePlan: plan,
        clock: () => t0,
      );
      // Anywhere-party can book the back row directly: refused.
      expect(
        queue.join(entryId: 'any', holderId: 'z', partySize: 1, at: t0).success,
        isFalse,
      );
      // Front party queues; when the front hold lapses it is
      // offered a front seat at the front zone price.
      expect(
        queue
            .join(
              entryId: 'w1',
              holderId: 'a',
              partySize: 2,
              zoneId: 'front',
              at: t0,
            )
            .success,
        isTrue,
      );
      final SukoonWaitlistActionResultV34 swept = queue.sweep(
        at: t0.add(const Duration(minutes: 6)),
      );
      expect(swept.promotedOffers.single.entryId, 'w1');
      expect(swept.promotedOffers.single.totalPiastres, 40000);
      expect(
        swept.promotedOffers.single.seats.every(
          (SukoonSeatCellV33 c) => c.row == 1,
        ),
        isTrue,
      );
    });

    test('bigger party keeps its place while a fitting party is offered', () {
      final SukoonAudienceSeatMapV33 map = SukoonAudienceSeatMapV33.grid(
        roomId: 'room-1',
        rowCount: 1,
        seatsPerRow: 3,
        clock: () => t0,
      );
      for (int seat = 1; seat <= 3; seat++) {
        map.pick(
          <(int, int)>[(1, seat)],
          holderId: 'holder-$seat',
          holdMinutes: seat == 2 ? 5 : 60,
          at: t0,
        );
      }
      final SukoonSeatWaitlistV34 queue = SukoonSeatWaitlistV34(
        seatMap: map,
        clock: () => t0,
      );
      queue.join(entryId: 'big', holderId: 'big', partySize: 3, at: t0);
      queue.join(entryId: 'small', holderId: 'small', partySize: 1, at: t0);
      // Only the middle seat frees: big cannot fit, small can.
      final SukoonWaitlistActionResultV34 swept = queue.sweep(
        at: t0.add(const Duration(minutes: 6)),
      );
      expect(swept.promotedOffers.single.entryId, 'small');
      expect(queue.positionOf('big'), 1);
      expect(
        queue.entryById('big')?.status,
        SukoonWaitlistEntryStatusV34.waiting,
      );
    });

    test('waitlist JSON + audit', () {
      final SukoonSeatPriceZonePlanV34 plan = SukoonSeatPriceZonePlanV34.demo();
      final SukoonAudienceSeatMapV33 map = plan.seatMap;
      final SukoonSeatWaitlistV34 queue = SukoonSeatWaitlistV34(
        seatMap: map,
        zonePlan: plan,
        clock: () => t0,
      );
      final Map<String, Object?> json =
          jsonDecode(queue.exportJson()) as Map<String, Object?>;
      expect(json['roomId'], map.roomId);
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(
        queue.auditInput,
      );
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('batch entry scanning', () {
    final DateTime t0 = DateTime(2026, 12, 26, 18);

    ({SukoonAudienceSeatMapV33 map, SukoonCheckInLedgerV32 ledger}) door() {
      final SukoonAudienceSeatMapV33 map = SukoonAudienceSeatMapV33.grid(
        roomId: 'room-1',
        rowCount: 2,
        seatsPerRow: 3,
        clock: () => t0,
      );
      map.confirmSale(
        const <(int, int)>[(1, 1), (1, 2), (1, 3)],
        holderId: 'buyer',
        allowDirectSale: true,
        at: t0,
      );
      return (
        map: map,
        ledger: SukoonCheckInLedgerV32(
          roomId: 'room-1',
          deviceId: 'door-1',
          clock: () => t0,
        ),
      );
    }

    String ticket(
      SukoonAudienceSeatMapV33 map,
      int seat, {
      DateTime? expiresAt,
    }) => map
        .issueTicket(
          row: 1,
          seat: seat,
          ticketId: 't$seat',
          holderId: 'buyer',
          issuedAt: t0.subtract(const Duration(hours: 1)),
          expiresAt: expiresAt ?? t0.add(const Duration(hours: 3)),
        )
        .payload;

    test('partial success: duplicates and tampered refused, good enter', () {
      final ({SukoonAudienceSeatMapV33 map, SukoonCheckInLedgerV32 ledger}) d =
          door();
      final String t1 = ticket(d.map, 1);
      final String t2 = ticket(d.map, 2);
      final String t3 = ticket(
        d.map,
        3,
        expiresAt: t0.subtract(const Duration(minutes: 1)),
      );
      // Tamper: move t2 to seat 3 without fixing the checksum.
      final List<String> parts = t2.split(':');
      parts[5] = '3';
      final String tampered = parts.join(':');

      final SukoonBatchEntryReportV34 report =
          SukoonBatchEntryScannerV34(ledger: d.ledger).scanPayloads(<String?>[
            t1,
            t1,
            tampered,
            'hello',
            null,
            t2,
            t3,
          ], at: t0);
      expect(report.total, 7);
      expect(report.acceptedCount, 2);
      expect(report.duplicateCount, 1);
      expect(report.rejectedCount, 4);
      expect(report.partialSuccess, isTrue);
      expect(report.allAccepted, isFalse);
      expect(
        report.entries.map((SukoonBatchScanEntryV34 e) => e.outcome),
        <SukoonBatchScanOutcomeV34>[
          SukoonBatchScanOutcomeV34.accepted,
          SukoonBatchScanOutcomeV34.duplicateInBatch,
          SukoonBatchScanOutcomeV34.rejectedTampered,
          SukoonBatchScanOutcomeV34.rejectedMalformed,
          SukoonBatchScanOutcomeV34.emptyScan,
          SukoonBatchScanOutcomeV34.accepted,
          SukoonBatchScanOutcomeV34.rejectedExpired,
        ],
      );
      expect(report.entries[1].reasonAr, contains('مكرر'));
      expect(report.entries[1].reasonAr, contains('نفس الدفعة'));
      expect(report.entries[2].reasonAr, contains('اترفض'));
      expect(report.explanationAr, contains('نجاح جزئي'));
      expect(d.ledger.checkedInCount, 2);
      // Input order is the report order.
      expect(report.entries.map((SukoonBatchScanEntryV34 e) => e.index), <int>[
        0,
        1,
        2,
        3,
        4,
        5,
        6,
      ]);
    });

    test('duplicate from before the batch is told apart', () {
      final ({SukoonAudienceSeatMapV33 map, SukoonCheckInLedgerV32 ledger}) d =
          door();
      final String t1 = ticket(d.map, 1);
      d.ledger.checkIn(t1, at: t0);
      final SukoonBatchEntryReportV34 report = SukoonBatchEntryScannerV34(
        ledger: d.ledger,
      ).scanPayloads(<String?>[t1], at: t0);
      expect(
        report.entries.single.outcome,
        SukoonBatchScanOutcomeV34.duplicateAlreadyCheckedIn,
      );
      expect(report.noneAccepted, isTrue);
    });

    test('wrong-room ticket rejected with its Arabic reason', () {
      final ({SukoonAudienceSeatMapV33 map, SukoonCheckInLedgerV32 ledger}) d =
          door();
      final String other = SukoonSeatTicketV32.issue(
        ticketId: 'tx',
        roomId: 'room-2',
        seat: const SukoonSeatAssignmentV32(row: 1, seat: 1),
        issuedAt: t0.subtract(const Duration(hours: 1)),
        expiresAt: t0.add(const Duration(hours: 1)),
      ).payload;
      final SukoonBatchEntryReportV34 report = SukoonBatchEntryScannerV34(
        ledger: d.ledger,
      ).scanPayloads(<String?>[other], at: t0);
      expect(
        report.entries.single.outcome,
        SukoonBatchScanOutcomeV34.rejectedWrongRoom,
      );
      expect(report.entries.single.reasonAr, contains('أوضة تانية'));
    });

    test('empty batch and camera batch with empty reads', () async {
      final ({SukoonAudienceSeatMapV33 map, SukoonCheckInLedgerV32 ledger}) d =
          door();
      final SukoonBatchEntryScannerV34 scanner = SukoonBatchEntryScannerV34(
        ledger: d.ledger,
      );
      final SukoonBatchEntryReportV34 empty = scanner.scanBatch(
        const <SukoonTicketScanV33?>[],
      );
      expect(empty.total, 0);
      expect(empty.explanationAr, contains('فاضية'));

      final SukoonMockTicketCameraAdapterV33 camera =
          SukoonMockTicketCameraAdapterV33(
            payloads: <String>[ticket(d.map, 1)],
            clock: () => t0,
          );
      final SukoonBatchEntryReportV34 report = await scanner
          .scanBatchFromCamera(camera, count: 3);
      expect(report.total, 3);
      expect(report.acceptedCount, 1);
      expect(report.entries[1].outcome, SukoonBatchScanOutcomeV34.emptyScan);
      expect(report.entries[2].outcome, SukoonBatchScanOutcomeV34.emptyScan);
      expect(camera.scanCalls, 3);

      final Map<String, Object?> json =
          jsonDecode(report.exportJson()) as Map<String, Object?>;
      expect(json['acceptedCount'], 1);
      expect(json['partialSuccess'], isTrue);
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(
        report.auditInput,
      );
      expect(result.passed, isTrue, reason: '${result.findings}');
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

    testWidgets('morning week card labels the forecast, apply wired', (
      WidgetTester tester,
    ) async {
      bool applied = false;
      await pump(
        tester,
        SukoonMorningWeekCardV34(
          plan: SukoonLinkedMorningCapPlanV34.demo(),
          simulation: SukoonMorningWeekSimulationV34.demo(),
          onApplyCap: () => applied = true,
        ),
      );
      expect(find.textContaining('وقت الملخص الفعلي'), findsWidgets);
      expect(find.textContaining('محاكاة وتوقع'), findsWidgets);
      expect(find.textContaining('توقع'), findsWidgets);
      await tester.ensureVisible(find.text('خليه الحد ده'));
      await tester.pump();
      await tester.tap(find.text('خليه الحد ده'));
      expect(applied, isTrue);
    });

    testWidgets('measured karaoke card shows sources and linked DAW', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        SukoonMeasuredKaraokeCardV34(
          result: SukoonMeasuredKaraokeResultV34.demo(),
          linkedDaw: SukoonLinkedDawProjectV34.demo(),
          onExportDaw: () {},
        ),
      );
      expect(find.textContaining('كاراوكي بقياس كلمات'), findsOneWidget);
      expect(find.textContaining('قياس حقيقي'), findsWidgets);
      expect(find.textContaining('مشروع بملفات مربوطة'), findsOneWidget);
      expect(find.text('صدّر المشروع'), findsOneWidget);
    });

    testWidgets('zones waitlist card shows zones and queue', (
      WidgetTester tester,
    ) async {
      final SukoonSeatPriceZonePlanV34 plan = SukoonSeatPriceZonePlanV34.demo();
      await pump(
        tester,
        SukoonSeatZonesWaitlistCardV34(
          zonePlan: plan,
          waitlist: SukoonSeatWaitlistV34(
            seatMap: plan.seatMap,
            zonePlan: plan,
          ),
          onJoinWaitlist: () {},
        ),
      );
      expect(find.textContaining('مناطق أسعار'), findsWidgets);
      expect(find.textContaining('قائمة الانتظار'), findsWidgets);
      expect(find.text('ادخل قائمة الانتظار'), findsOneWidget);
    });
  });
}
