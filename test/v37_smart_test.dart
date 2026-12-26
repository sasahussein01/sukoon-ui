// Sukoon UI v37 (smart) tests: morning voice window linked to a
// live island (one plan, script from the same items, unapplied
// dispatch refused, quiet defer/cancel declared, urgent always
// passes), group karaoke role distribution from the v36
// alignment (fair rotation, unison chorus, unavailable excluded,
// per-singer synced-lyrics exports), collective-consent pricing
// (declared threshold, no consent or no collective => base,
// clamp last, fairness report, audit exports deterministic).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v36/sukoon_smart_v36.dart';
import 'package:sukoon_ui/src/sukoon/v37/sukoon_smart_v37.dart';

int _passed = 0;

void check(bool condition, String label) {
  if (!condition) throw StateError('FAILED: $label');
  _passed++;
}

void expectEq(Object? actual, Object? expected, String label) {
  if (actual != expected) {
    throw StateError('FAILED: $label — expected $expected, got $actual');
  }
  _passed++;
}

void expectThrows(void Function() body, String label) {
  bool threw = false;
  try {
    body();
  } on ArgumentError {
    threw = true;
  }
  check(threw, label);
}

SukoonLearnedVoiceWindowV36 learnedWindow() =>
    const SukoonVoiceDelayLearnerV36().learn(
      observations: <SukoonVoiceReactionObservationV36>[
        for (int d = 100; d < 110; d++)
          SukoonVoiceReactionObservationV36(
            dayIndex: d,
            proposedMinuteOfDay: 480,
            reaction: SukoonVoiceDeferralReactionV36.accepted,
          ),
      ],
      todayDayIndex: 110,
    );

const List<SukoonMorningSummaryItemV37> morningItems =
    <SukoonMorningSummaryItemV37>[
      SukoonMorningSummaryItemV37(
        itemId: 'weather',
        islandLabelAr: 'الجو مشمس',
        voiceTextAr: 'الجو النهاردة مشمس والحرارة ٢٥.',
      ),
      SukoonMorningSummaryItemV37(
        itemId: 'meeting',
        islandLabelAr: 'اجتماع ١٠',
        voiceTextAr: 'عندك اجتماع الساعة عشرة.',
      ),
      SukoonMorningSummaryItemV37(
        itemId: 'alarm',
        islandLabelAr: 'تنبيه عاجل',
        voiceTextAr: 'فيه تسريب مية في المطبخ.',
        urgent: true,
      ),
    ];

SukoonMorningVoiceIslandPlanV37 makePlan({
  required SukoonQuietHoursV36 quiet,
  int desired = 480,
  List<SukoonMorningSummaryItemV37> items = morningItems,
  bool voiceEnabled = true,
  bool islandEnabled = true,
  SukoonLearnedVoiceWindowV36? window,
}) => const SukoonMorningVoiceIslandPlannerV37().plan(
  dayIndex: 200,
  channelLabelAr: 'ملخص الصبح',
  desiredMinuteOfDay: desired,
  window: window ?? learnedWindow(),
  quietHours: quiet,
  items: items,
  voiceEnabled: voiceEnabled,
  islandEnabled: islandEnabled,
);

Future<void> testMorning() async {
  // Scheduled: desired 8:20 clamps into the learned window
  // (centre 8:00, half-width 15) -> summary/voice 8:15.
  final SukoonMorningVoiceIslandPlanV37 plan = makePlan(
    quiet: const SukoonQuietHoursV36(
      startMinuteOfDay: 22 * 60,
      endMinuteOfDay: 7 * 60,
    ),
    desired: 500,
  );
  check(plan.windowApplied, 'learned window applied');
  expectEq(plan.summaryMinuteOfDay, 495, 'summary clamped into window');
  expectEq(plan.voiceMinuteOfDay, 495, 'voice at summary minute');
  expectEq(
    plan.voiceDisposition,
    SukoonMorningVoiceDispositionV37.scheduled,
    'scheduled disposition',
  );
  expectEq(plan.islandShowMinuteOfDay, 485, 'island lead 10m');
  expectEq(plan.islandHideMinuteOfDay, 525, 'island hold 30m');
  check(!plan.applied, 'plan starts unapplied');
  check(plan.urgentBypassesAll, 'urgent bypasses plan');
  expectEq(plan.urgentCount, 1, 'urgent item counted');
  // Script from the same items; urgent text not re-spoken.
  check(plan.voiceScriptAr!.contains('الجو النهاردة مشمس'), 'script item 1');
  check(plan.voiceScriptAr!.contains('اجتماع الساعة عشرة'), 'script item 2');
  check(!plan.voiceScriptAr!.contains('تسريب'), 'urgent not in script');
  check(plan.explanationAr.contains('لسه ما اتطبقتش'), 'unapplied declared');

  // Live island readings off the same plan.
  expectEq(
    plan.liveStateAt(480).state,
    SukoonLiveIslandStateV37.waiting,
    'live waiting',
  );
  expectEq(plan.liveStateAt(480).nextTransitionMinuteOfDay, 485, 'next=show');
  final SukoonLiveIslandReadingV37 showing = plan.liveStateAt(490);
  expectEq(showing.state, SukoonLiveIslandStateV37.showing, 'live showing');
  check(showing.pillLabelAr!.contains('الجو مشمس'), 'pill label from item');
  check(
    showing.progressPermille > 0 && showing.progressPermille < 1000,
    'progress permille inside span',
  );
  expectEq(
    plan.liveStateAt(495).state,
    SukoonLiveIslandStateV37.voiceDue,
    'live voice due',
  );
  final SukoonLiveIslandReadingV37 done = plan.liveStateAt(525);
  expectEq(done.state, SukoonLiveIslandStateV37.done, 'live done');
  expectEq(done.progressPermille, 1000, 'done progress');
  expectEq(done.nextTransitionMinuteOfDay, null, 'done has no next');
  check(!plan.liveStateAt(495).quietViolated, 'quiet never violated');

  // Low-confidence window does not move the desired minute.
  final SukoonLearnedVoiceWindowV36 unlearned =
      const SukoonVoiceDelayLearnerV36().learn(
        observations: const <SukoonVoiceReactionObservationV36>[],
        todayDayIndex: 110,
      );
  final SukoonMorningVoiceIslandPlanV37 lowConf = makePlan(
    quiet: const SukoonQuietHoursV36(
      startMinuteOfDay: 22 * 60,
      endMinuteOfDay: 7 * 60,
    ),
    desired: 600,
    window: unlearned,
  );
  check(!lowConf.windowApplied, 'low confidence window not applied');
  expectEq(lowConf.summaryMinuteOfDay, 600, 'desired kept');

  // Quiet deferral: quiet until 8:30, summary 8:00 inside it.
  final SukoonMorningVoiceIslandPlanV37 deferred = makePlan(
    quiet: const SukoonQuietHoursV36(
      startMinuteOfDay: 22 * 60,
      endMinuteOfDay: 8 * 60 + 30,
    ),
  );
  expectEq(
    deferred.voiceDisposition,
    SukoonMorningVoiceDispositionV37.deferredByQuiet,
    'deferred disposition',
  );
  expectEq(deferred.voiceMinuteOfDay, 510, 'voice at quiet end');
  check(deferred.islandDelayedByQuiet, 'island lead delayed by quiet');
  expectEq(deferred.islandShowMinuteOfDay, 480, 'island shows with summary');
  expectEq(deferred.islandHideMinuteOfDay, 540, 'island extends past voice');
  final SukoonLiveIslandReadingV37 hold = deferred.liveStateAt(490);
  expectEq(hold.state, SukoonLiveIslandStateV37.quietHold, 'live quiet hold');
  check(hold.pillLabelAr!.contains('بعد الهدوء'), 'hold declared on pill');
  expectEq(hold.nextTransitionMinuteOfDay, 510, 'hold next = voice');
  expectEq(
    deferred.liveStateAt(510).state,
    SukoonLiveIslandStateV37.voiceDue,
    'deferred voice due',
  );

  // Quiet cancellation: quiet until 11:30, past latest 11:00.
  final SukoonMorningVoiceIslandPlanV37 cancelled = makePlan(
    quiet: const SukoonQuietHoursV36(
      startMinuteOfDay: 22 * 60,
      endMinuteOfDay: 11 * 60 + 30,
    ),
  );
  expectEq(
    cancelled.voiceDisposition,
    SukoonMorningVoiceDispositionV37.cancelledByQuiet,
    'cancelled disposition',
  );
  expectEq(cancelled.voiceMinuteOfDay, null, 'cancelled has no voice minute');
  expectEq(
    cancelled.liveStateAt(490).state,
    SukoonLiveIslandStateV37.voiceCancelled,
    'live voice cancelled',
  );
  check(
    cancelled.explanationAr.contains('اتلغى'),
    'cancellation declared in plan',
  );

  // Quiet changed after planning: live reading re-checks and
  // defers, then cancels under a longer quiet — never speaks
  // through. A cancelled plan is not resurrected by shorter quiet.
  final SukoonLiveIslandReadingV37 reDeferred = plan.liveStateAt(
    495,
    currentQuietHours: const SukoonQuietHoursV36(
      startMinuteOfDay: 400,
      endMinuteOfDay: 520,
    ),
  );
  expectEq(
    reDeferred.voiceDisposition,
    SukoonMorningVoiceDispositionV37.deferredByQuiet,
    'changed quiet defers live',
  );
  expectEq(reDeferred.voiceMinuteOfDay, 520, 'live defer to new quiet end');
  expectEq(reDeferred.state, SukoonLiveIslandStateV37.quietHold, 'live hold');
  final SukoonLiveIslandReadingV37 reCancelled = plan.liveStateAt(
    495,
    currentQuietHours: const SukoonQuietHoursV36(
      startMinuteOfDay: 400,
      endMinuteOfDay: 700,
    ),
  );
  expectEq(
    reCancelled.voiceDisposition,
    SukoonMorningVoiceDispositionV37.cancelledByQuiet,
    'changed quiet cancels live',
  );
  expectEq(reCancelled.voiceMinuteOfDay, null, 'live cancel no minute');
  final SukoonLiveIslandReadingV37 notResurrected = cancelled.liveStateAt(
    490,
    currentQuietHours: const SukoonQuietHoursV36(
      startMinuteOfDay: 22 * 60,
      endMinuteOfDay: 7 * 60,
    ),
  );
  expectEq(
    notResurrected.voiceDisposition,
    SukoonMorningVoiceDispositionV37.cancelledByQuiet,
    'cancelled stays cancelled',
  );

  // Disabled voice / nothing to say / island off.
  final SukoonMorningVoiceIslandPlanV37 voiceOff = makePlan(
    quiet: const SukoonQuietHoursV36(
      startMinuteOfDay: 22 * 60,
      endMinuteOfDay: 7 * 60,
    ),
    voiceEnabled: false,
  );
  expectEq(
    voiceOff.voiceDisposition,
    SukoonMorningVoiceDispositionV37.disabled,
    'voice disabled',
  );
  final SukoonMorningVoiceIslandPlanV37 urgentOnly = makePlan(
    quiet: const SukoonQuietHoursV36(
      startMinuteOfDay: 22 * 60,
      endMinuteOfDay: 7 * 60,
    ),
    items: const <SukoonMorningSummaryItemV37>[
      SukoonMorningSummaryItemV37(
        itemId: 'alarm',
        islandLabelAr: 'تنبيه',
        voiceTextAr: 'تسريب مية.',
        urgent: true,
      ),
    ],
  );
  expectEq(
    urgentOnly.voiceDisposition,
    SukoonMorningVoiceDispositionV37.nothingToSay,
    'urgent-only nothing to say',
  );
  expectEq(urgentOnly.voiceScriptAr, null, 'no invented script');
  final SukoonMorningVoiceIslandPlanV37 islandOff = makePlan(
    quiet: const SukoonQuietHoursV36(
      startMinuteOfDay: 22 * 60,
      endMinuteOfDay: 7 * 60,
    ),
    islandEnabled: false,
  );
  expectEq(islandOff.islandShowMinuteOfDay, null, 'island off no show');
  expectEq(
    islandOff.liveStateAt(470).state,
    SukoonLiveIslandStateV37.disabled,
    'island off live disabled',
  );

  // Dispatch: unapplied refused whole, adapter hears nothing.
  const SukoonMorningPlanDispatcherV37 dispatcher =
      SukoonMorningPlanDispatcherV37();
  final SukoonMockMorningAdapterV37 adapter = SukoonMockMorningAdapterV37();
  final SukoonMorningPlanDispatchOutcomeV37 refused = await dispatcher
      .dispatchPlan(deferred, adapter);
  check(!refused.dispatched, 'unapplied dispatch refused');
  check(adapter.requests.isEmpty, 'adapter heard nothing');
  check(refused.reasonAr.contains('ما اتطبقتش'), 'refusal declared');

  // Apply once; second apply refuses. Then dispatch deferred:
  // one request, voice at deferred minute with the same script.
  check(deferred.applyByUser(atMinute: 1000).success, 'apply succeeds');
  check(!deferred.applyByUser(atMinute: 1001).success, 'second apply refuses');
  final SukoonMorningPlanDispatchOutcomeV37 sent = await dispatcher
      .dispatchPlan(deferred, adapter);
  check(sent.dispatched, 'applied dispatch sent');
  expectEq(adapter.requests.length, 1, 'exactly one request');
  expectEq(sent.request!.voiceMinuteOfDay, 510, 'deferred minute dispatched');
  check(
    sent.request!.voiceScriptAr!.contains('الجو النهاردة'),
    'dispatched script from plan items',
  );
  check(sent.result!.simulated && !sent.result!.accepted, 'mock is honest');
  check(sent.reasonAr.contains('مؤجل'), 'deferral declared at dispatch');

  // Cancelled plan dispatches island-only, no voice text at all.
  cancelled.applyByUser(atMinute: 1000);
  final SukoonMorningPlanDispatchOutcomeV37 islandOnly = await dispatcher
      .dispatchPlan(cancelled, adapter);
  check(islandOnly.dispatched, 'cancelled plan still shows island');
  expectEq(islandOnly.request!.voiceMinuteOfDay, null, 'no voice minute');
  expectEq(islandOnly.request!.voiceScriptAr, null, 'no voice text sent');
  check(islandOnly.reasonAr.contains('ملغي'), 'cancel declared at dispatch');

  // Urgent always passes: no plan applied, deep in quiet hours.
  final SukoonMorningDispatchResultV37 urgent = await dispatcher.dispatchUrgent(
    textAr: 'تسريب مية في المطبخ.',
    adapter: adapter,
  );
  check(urgent.simulated, 'urgent mock honest');
  check(adapter.requests.last.urgent, 'urgent request flagged');
  expectEq(adapter.requests.last.voiceMinuteOfDay, null, 'urgent no slot');

  // Deterministic JSON; invalid items throw.
  expectEq(plan.exportJson(), plan.exportJson(), 'plan json deterministic');
  check(
    (jsonDecode(plan.exportJson()) as Map<String, Object?>)['applied'] == false,
    'plan json applied flag',
  );
  expectThrows(
    () => makePlan(
      quiet: const SukoonQuietHoursV36(
        startMinuteOfDay: 22 * 60,
        endMinuteOfDay: 7 * 60,
      ),
      items: const <SukoonMorningSummaryItemV37>[
        SukoonMorningSummaryItemV37(
          itemId: 'x',
          islandLabelAr: 'أ',
          voiceTextAr: 'أ.',
        ),
        SukoonMorningSummaryItemV37(
          itemId: 'x',
          islandLabelAr: 'ب',
          voiceTextAr: 'ب.',
        ),
      ],
    ),
    'duplicate item id throws',
  );
}

SukoonSingerAlignmentReportV36 manualReport(
  String singerId,
  List<SukoonSingerAlignedWordV36> words,
) => SukoonSingerAlignmentReportV36(
  singerId: singerId,
  labelAr: singerId,
  words: words,
  rejectedPulses: const <SukoonRejectedPulseV36>[],
  offsetMs: 0,
  driftPermille: 0,
  driftMsPerMinute: 0,
  driftMeasured: false,
  confidencePermille: 800,
  explanationAr: 'تقرير اختبار',
);

void testKaraoke() {
  // Singer "a" has measured aligned words on line 0 starting at
  // 120ms (line span starts 0); others have no report.
  final SukoonMultiSingerKaraokeV36 alignment = SukoonMultiSingerKaraokeV36(
    titleAr: 'أغنية المجموعة',
    singers: <SukoonSingerAlignmentReportV36>[
      manualReport('a', <SukoonSingerAlignedWordV36>[
        const SukoonSingerAlignedWordV36(
          singerId: 'a',
          text: 'يا',
          lineIndex: 0,
          wordIndex: 0,
          startMs: 120,
          endMs: 400,
          expectedStartMs: 0,
          source: SukoonSingerWordSourceV36.measuredPulse,
          confidencePermille: 900,
          matchedPulseMs: 120,
          explanationAr: 'مقاس',
        ),
        const SukoonSingerAlignedWordV36(
          singerId: 'a',
          text: 'ليل',
          lineIndex: 0,
          wordIndex: 1,
          startMs: 500,
          endMs: 900,
          expectedStartMs: 500,
          source: SukoonSingerWordSourceV36.measuredPulse,
          confidencePermille: 900,
          matchedPulseMs: 500,
          explanationAr: 'مقاس',
        ),
      ]),
    ],
    explanationAr: 'محاذاة اختبار',
  );

  final List<SukoonGroupLineInputV37> lines = <SukoonGroupLineInputV37>[
    for (int i = 0; i < 6; i++)
      SukoonGroupLineInputV37(
        lineIndex: i,
        text: 'يا ليل يا عين',
        startMs: i * 4000,
        endMs: i * 4000 + 3000,
      ),
    const SukoonGroupLineInputV37(
      lineIndex: 6,
      text: 'كلنا مع بعض هنا',
      startMs: 24000,
      endMs: 28000,
      kind: SukoonGroupLineKindV37.chorus,
    ),
    const SukoonGroupLineInputV37(
      lineIndex: 7,
      text: 'كلنا مع بعض هنا',
      startMs: 28000,
      endMs: 32000,
      kind: SukoonGroupLineKindV37.chorus,
    ),
  ];
  const List<SukoonGroupSingerV37> singers = <SukoonGroupSingerV37>[
    SukoonGroupSingerV37(singerId: 'a', labelAr: 'أحمد'),
    SukoonGroupSingerV37(singerId: 'b', labelAr: 'بسمة'),
    SukoonGroupSingerV37(singerId: 'c', labelAr: 'كريم'),
    SukoonGroupSingerV37(singerId: 'd', labelAr: 'دينا', available: false),
  ];

  final SukoonGroupKaraokeDistributionV37 dist =
      const SukoonGroupKaraokeRoleDistributorV37().distribute(
        titleAr: 'أغنية المجموعة',
        lines: lines,
        singers: singers,
        alignment: alignment,
      );

  // Fair rotation: 8 lead lines over 3 singers, equal words per
  // line -> lead lines 3/3/2 in roster rotation order.
  expectEq(
    dist.assignments
        .map((SukoonGroupLineAssignmentV37 x) => x.leadSingerId)
        .join(','),
    'a,b,c,a,b,c,a,b',
    'lead fair rotation',
  );
  expectEq(dist.loadOf('a')!.leadLines, 3, 'a lead lines');
  expectEq(dist.loadOf('c')!.leadLines, 2, 'c lead lines');
  check(dist.leadShareSpreadPermille <= 130, 'lead share spread small');
  // Harmony never the lead, rotates among the others.
  for (final SukoonGroupLineAssignmentV37 x in dist.assignments) {
    if (!x.isUnison) {
      check(x.harmonySingerId != null, 'harmony assigned');
      check(x.harmonySingerId != x.leadSingerId, 'harmony is not lead');
    } else {
      expectEq(x.harmonySingerId, null, 'chorus has no separate harmony');
      for (final String id in <String>['a', 'b', 'c']) {
        check(
          x.roleOf(id) == SukoonKaraokeRoleV37.lead ||
              x.roleOf(id) == SukoonKaraokeRoleV37.unison,
          'chorus everyone sings',
        );
      }
    }
    expectEq(x.roleOf('d'), SukoonKaraokeRoleV37.rest, 'unavailable rests');
  }
  expectEq(dist.excludedSingerIds.join(','), 'd', 'excluded declared');
  expectEq(dist.loadOf('d')!.leadWords, 0, 'unavailable no load');
  check(dist.explanationAr.contains('اتستبعد'), 'exclusion in explanation');
  expectEq(
    dist.loadOf('a')!.alignmentConfidencePermille,
    800,
    'alignment confidence reported',
  );
  expectEq(
    dist.loadOf('b')!.alignmentConfidencePermille,
    null,
    'no report confidence null',
  );

  // Per-singer synced lyrics: role cues, LRC timestamps, own
  // aligned timing where present, labelled estimate elsewhere.
  final String sheetA = dist.exportSyncedLyricsFor('a');
  check(sheetA.contains('[00:00.120][LEAD]'), 'a cue uses aligned timing');
  check(sheetA.contains('[UNISON]'), 'a sheet has unison cue');
  final List<SukoonSingerLyricCueV37> cuesA = dist.cuesFor('a');
  check(cuesA.first.timingMeasured, 'a line0 timing measured');
  expectEq(cuesA.first.startMs, 120, 'a line0 start from alignment');
  final List<SukoonSingerLyricCueV37> cuesB = dist.cuesFor('b');
  check(
    cuesB.every((SukoonSingerLyricCueV37 c) => !c.timingMeasured),
    'b timings labelled estimates',
  );
  check(
    cuesB.first.timingSourceAr.contains('تقدير'),
    'estimate declared in Arabic',
  );
  // Rest cues excluded by default, included on request.
  final int withRest = dist.cuesFor('a', includeRestCues: true).length;
  check(withRest > cuesA.length, 'rest cues on request');
  expectEq(withRest, 8, 'all lines with rest cues');
  // Unavailable singer's sheet is empty of cues but exists.
  check(dist.cuesFor('d').isEmpty, 'unavailable no cues');

  // Deterministic whole-group exports.
  expectEq(dist.exportText(), dist.exportText(), 'karaoke text deterministic');
  expectEq(dist.exportJson(), dist.exportJson(), 'karaoke json deterministic');
  check(dist.exportText().contains('LOAD singer=a'), 'fairness ledger line');
  check(
    (jsonDecode(dist.exportJson()) as Map<String, Object?>)['totalLeadWords'] ==
        32,
    'total lead words 8 lines x 4',
  );

  // Unequal lines: least lead WORDS wins, not just line count.
  final SukoonGroupKaraokeDistributionV37 uneven =
      const SukoonGroupKaraokeRoleDistributorV37().distribute(
        titleAr: 'غير متساوي',
        lines: const <SukoonGroupLineInputV37>[
          SukoonGroupLineInputV37(
            lineIndex: 0,
            text: 'واحد اتنين تلاتة أربعة خمسة ستة سبعة تمانية',
            startMs: 0,
            endMs: 8000,
          ),
          SukoonGroupLineInputV37(
            lineIndex: 1,
            text: 'قصير',
            startMs: 8000,
            endMs: 9000,
          ),
          SukoonGroupLineInputV37(
            lineIndex: 2,
            text: 'قصير',
            startMs: 9000,
            endMs: 10000,
          ),
        ],
        singers: const <SukoonGroupSingerV37>[
          SukoonGroupSingerV37(singerId: 'a', labelAr: 'أحمد'),
          SukoonGroupSingerV37(singerId: 'b', labelAr: 'بسمة'),
        ],
        alignment: alignment,
      );
  expectEq(
    uneven.assignments
        .map((SukoonGroupLineAssignmentV37 x) => x.leadSingerId)
        .join(','),
    'a,b,b',
    'least lead words leads again',
  );

  // Single available singer: leads everything, no harmony.
  final SukoonGroupKaraokeDistributionV37 solo =
      const SukoonGroupKaraokeRoleDistributorV37().distribute(
        titleAr: 'منفرد',
        lines: lines.sublist(0, 2),
        singers: const <SukoonGroupSingerV37>[
          SukoonGroupSingerV37(singerId: 'a', labelAr: 'أحمد'),
          SukoonGroupSingerV37(
            singerId: 'b',
            labelAr: 'بسمة',
            available: false,
          ),
        ],
        alignment: alignment,
      );
  check(
    solo.assignments.every(
      (SukoonGroupLineAssignmentV37 x) =>
          x.leadSingerId == 'a' && x.harmonySingerId == null,
    ),
    'solo leads all, no harmony',
  );

  expectThrows(
    () => const SukoonGroupKaraokeRoleDistributorV37().distribute(
      titleAr: 'x',
      lines: lines,
      singers: const <SukoonGroupSingerV37>[
        SukoonGroupSingerV37(singerId: 'a', labelAr: 'أ', available: false),
      ],
      alignment: alignment,
    ),
    'nobody available throws',
  );
  expectThrows(
    () => dist.exportSyncedLyricsFor('nobody'),
    'unknown singer sheet throws',
  );
  expectThrows(
    () => const SukoonGroupKaraokeRoleDistributorV37().distribute(
      titleAr: 'x',
      lines: const <SukoonGroupLineInputV37>[
        SukoonGroupLineInputV37(
          lineIndex: 0,
          text: 'أ',
          startMs: 0,
          endMs: 1000,
        ),
        SukoonGroupLineInputV37(
          lineIndex: 0,
          text: 'ب',
          startMs: 1000,
          endMs: 2000,
        ),
      ],
      singers: singers,
      alignment: alignment,
    ),
    'duplicate line throws',
  );
}

SukoonCollectiveConsentPricingV37 makePricing({
  List<String> roster = const <String>[
    'member-alpha',
    'member-beta',
    'member-gamma',
    'member-delta',
  ],
  int threshold = 500,
}) => SukoonCollectiveConsentPricingV37(
  bounds: const SukoonDeclaredPriceBoundsV36(
    basePiastres: 10000,
    floorPiastres: 8000,
    ceilingPiastres: 13000,
  ),
  rosterMemberIds: roster,
  thresholdPermille: threshold,
  declaredAtMinute: 0,
);

void testPricing() {
  final SukoonCollectiveConsentPricingV37 pricing = makePricing();
  expectEq(pricing.requiredConsentingCount, 2, 'threshold 50% of 4 = 2');
  expectEq(
    pricing.auditLog.first.kind,
    SukoonCollectiveAuditKindV37.collectiveDeclared,
    'declaration is first audit entry',
  );
  check(
    pricing.auditLog.first.explanationAr.contains('عتبة'),
    'threshold declared up front',
  );
  check(!pricing.gateAt(0).active, 'gate inactive at start');

  // One consent is below threshold: even the consenter pays base.
  pricing.grant(memberId: 'member-alpha', atMinute: 10);
  final SukoonCollectivePriceQuoteV37 below = pricing.quote(
    memberId: 'member-alpha',
    atMinute: 11,
    demandPermille: 1000,
    waitlistLength: 20,
  );
  expectEq(below.pricePiastres, 10000, 'below threshold consenter pays base');
  check(!below.dynamicApplied, 'below threshold no dynamic');
  check(!below.collectiveActive, 'gate reported inactive');
  check(below.explanationAr.contains('ناقص'), 'missing consenters declared');
  check(below.baseWhenNoConsent, 'base promise holds');

  // Second consent activates the collective, audited as a flip.
  final SukoonCollectiveConsentResultV37 activated = pricing.grant(
    memberId: 'member-beta',
    atMinute: 12,
  );
  check(activated.gate.active, 'gate active at threshold');
  check(
    pricing.auditLog.any(
      (SukoonCollectiveAuditEntryV37 e) =>
          e.kind == SukoonCollectiveAuditKindV37.collectiveActivated,
    ),
    'activation audited',
  );

  // Consenter moves: demand 100% -> +25% of base = 12500.
  final SukoonCollectivePriceQuoteV37 dynamic = pricing.quote(
    memberId: 'member-alpha',
    atMinute: 13,
    demandPermille: 1000,
  );
  expectEq(dynamic.pricePiastres, 12500, 'dynamic price exact');
  check(dynamic.dynamicApplied, 'dynamic applied under collective');
  check(dynamic.neverAboveCap && dynamic.withinBounds, 'cap respected');

  // Clamp last: demand + waitlist would exceed the declared cap.
  final SukoonCollectivePriceQuoteV37 clamped = pricing.quote(
    memberId: 'member-alpha',
    atMinute: 14,
    demandPermille: 1000,
    waitlistLength: 50,
  );
  expectEq(clamped.pricePiastres, 13000, 'clamped to declared cap');
  expectEq(
    clamped.boundHit,
    SukoonPriceBoundHitV36.declaredCap,
    'declared cap hit',
  );

  // No consent => base, even with the gate active. Outsider too.
  final SukoonCollectivePriceQuoteV37 noConsent = pricing.quote(
    memberId: 'member-gamma',
    atMinute: 15,
    demandPermille: 1000,
  );
  expectEq(noConsent.pricePiastres, 10000, 'no consent pays base');
  check(!noConsent.dynamicApplied, 'no consent no dynamic');
  final SukoonCollectivePriceQuoteV37 outsider = pricing.quote(
    memberId: 'stranger',
    atMinute: 15,
    demandPermille: 1000,
  );
  expectEq(outsider.pricePiastres, 10000, 'outsider pays base');
  check(!outsider.inRoster, 'outsider flagged');
  check(
    !pricing.grant(memberId: 'stranger', atMinute: 16).success,
    'outsider consent refused',
  );
  expectEq(pricing.gateAt(16).consentingCount, 2, 'outsider not counted');

  // Personal cap clamps below the declared cap.
  pricing.grant(
    memberId: 'member-gamma',
    atMinute: 17,
    personalCapPiastres: 11000,
  );
  final SukoonCollectivePriceQuoteV37 personal = pricing.quote(
    memberId: 'member-gamma',
    atMinute: 18,
    demandPermille: 1000,
  );
  expectEq(personal.pricePiastres, 11000, 'personal cap clamps last');
  expectEq(
    personal.boundHit,
    SukoonPriceBoundHitV36.personalCap,
    'personal cap hit',
  );

  // Declined pays base; revocations drop the gate off again.
  pricing.decline(memberId: 'member-delta', atMinute: 19);
  expectEq(
    pricing
        .quote(memberId: 'member-delta', atMinute: 20, demandPermille: 1000)
        .pricePiastres,
    10000,
    'declined pays base',
  );
  pricing.revoke(memberId: 'member-beta', atMinute: 21);
  check(pricing.gateAt(21).active, 'still active with alpha+gamma');
  pricing.revoke(memberId: 'member-gamma', atMinute: 22);
  check(!pricing.gateAt(22).active, 'gate off after revocations');
  check(
    pricing.auditLog.any(
      (SukoonCollectiveAuditEntryV37 e) =>
          e.kind == SukoonCollectiveAuditKindV37.collectiveDeactivated,
    ),
    'deactivation audited',
  );
  expectEq(
    pricing
        .quote(memberId: 'member-alpha', atMinute: 23, demandPermille: 1000)
        .pricePiastres,
    10000,
    'consenter back to base when gate off',
  );
  check(
    !pricing.revoke(memberId: 'member-delta', atMinute: 24).success,
    'revoke without consent refused',
  );

  // Exact threshold ceiling: 50% of 3 needs 2, not 1.
  final SukoonCollectiveConsentPricingV37 trio = makePricing(
    roster: const <String>['x1', 'x2', 'x3'],
  );
  expectEq(trio.requiredConsentingCount, 2, 'ceil(50% of 3) = 2');
  trio.grant(memberId: 'x1', atMinute: 1);
  check(!trio.gateAt(1).active, '1 of 3 below 50%');
  trio.grant(memberId: 'x2', atMinute: 2);
  check(trio.gateAt(2).active, '2 of 3 meets 50%');

  // Expiry by passing time flips the gate at the next quote.
  final SukoonCollectiveConsentPricingV37 expiring = makePricing(
    roster: const <String>['y1', 'y2'],
    threshold: 1000,
  );
  expiring.grant(memberId: 'y1', atMinute: 0, validUntilMinute: 100);
  expiring.grant(memberId: 'y2', atMinute: 0);
  check(
    expiring
        .quote(memberId: 'y2', atMinute: 50, demandPermille: 1000)
        .dynamicApplied,
    'dynamic before expiry',
  );
  final SukoonCollectivePriceQuoteV37 afterExpiry = expiring.quote(
    memberId: 'y2',
    atMinute: 100,
    demandPermille: 1000,
  );
  expectEq(afterExpiry.pricePiastres, 10000, 'base after collective expiry');
  check(
    expiring.auditLog.any(
      (SukoonCollectiveAuditEntryV37 e) =>
          e.kind == SukoonCollectiveAuditKindV37.collectiveDeactivated,
    ),
    'expiry flip audited at quote',
  );
  expectEq(expiring.expireSweep(atMinute: 100), 1, 'sweep materialises expiry');

  // Personal cap below floor refuses; below base with gate off
  // refuses instead of breaking the cap with the base price.
  final SukoonCollectiveConsentPricingV37 caps = makePricing(
    roster: const <String>['z1', 'z2'],
    threshold: 1000,
  );
  caps.grant(memberId: 'z1', atMinute: 0, personalCapPiastres: 7000);
  final SukoonCollectivePriceQuoteV37 refusedLow = caps.quote(
    memberId: 'z1',
    atMinute: 1,
    demandPermille: 500,
  );
  check(
    !refusedLow.success && refusedLow.pricePiastres == null,
    'cap<floor refused',
  );
  final SukoonCollectiveConsentPricingV37 caps2 = makePricing(
    roster: const <String>['z1', 'z2'],
    threshold: 1000,
  );
  caps2.grant(memberId: 'z1', atMinute: 0, personalCapPiastres: 9000);
  check(
    !caps2.quote(memberId: 'z1', atMinute: 1, demandPermille: 500).success,
    'cap<base refused while gate off',
  );
  caps2.grant(memberId: 'z2', atMinute: 2);
  final SukoonCollectivePriceQuoteV37 underBase = caps2.quote(
    memberId: 'z1',
    atMinute: 3,
    demandPermille: 0,
  );
  check(underBase.success, 'cap honoured once dynamic can go below base');
  check(underBase.pricePiastres! <= 9000, 'price within personal cap');

  // Batch under one snapshot + fairness report for the audience.
  final SukoonCollectiveConsentPricingV37 batch = makePricing();
  batch.grant(memberId: 'member-alpha', atMinute: 1);
  batch.grant(memberId: 'member-beta', atMinute: 1);
  final List<SukoonCollectivePriceQuoteV37> quotes = batch.quoteAudience(
    memberIds: const <String>[
      'member-delta',
      'member-alpha',
      'member-gamma',
      'member-beta',
    ],
    atMinute: 2,
    demandPermille: 1000,
  );
  expectEq(
    quotes.map((SukoonCollectivePriceQuoteV37 q) => q.memberId).join(','),
    'member-alpha,member-beta,member-delta,member-gamma',
    'batch sorted by member id',
  );
  check(
    quotes.every((SukoonCollectivePriceQuoteV37 q) => q.collectiveActive),
    'one gate snapshot for batch',
  );
  final SukoonPricingFairnessReportV37 report = batch.fairnessReport(
    quotes: quotes,
    atMinute: 2,
  );
  expectEq(report.pricedCount, 4, 'fairness priced count');
  expectEq(report.dynamicCount, 2, 'fairness dynamic count');
  expectEq(report.aboveBaseCount, 2, 'two above base');
  expectEq(report.atBaseCount, 2, 'two at base');
  expectEq(report.minPricePiastres, 10000, 'fairness min');
  expectEq(report.maxPricePiastres, 12500, 'fairness max');
  expectEq(report.spreadPiastres, 2500, 'fairness spread');
  expectEq(report.spreadPermilleOfBase, 250, 'spread permille of base');
  check(report.giniPermille > 0, 'gini positive when prices differ');
  final String audience = report.exportAudienceText();
  check(!audience.contains('member-alpha'), 'audience report anonymised');
  check(audience.contains('thresholdPermille=500'), 'threshold published');
  expectEq(report.exportJson(), report.exportJson(), 'fairness json stable');

  // Everyone at base => gini 0, spread 0.
  final SukoonCollectiveConsentPricingV37 flat = makePricing();
  final SukoonPricingFairnessReportV37 flatReport = flat.fairnessReport(
    quotes: flat.quoteAudience(
      memberIds: flat.rosterMemberIds,
      atMinute: 1,
      demandPermille: 1000,
    ),
    atMinute: 1,
  );
  expectEq(flatReport.giniPermille, 0, 'gini zero when all base');
  expectEq(flatReport.spreadPiastres, 0, 'spread zero when all base');
  expectEq(flatReport.atBasePermille, 1000, 'all at base permille');

  // Audit exports deterministic for the same history; gapless.
  SukoonCollectiveConsentPricingV37 history() {
    final SukoonCollectiveConsentPricingV37 p = makePricing();
    p.grant(memberId: 'member-alpha', atMinute: 1);
    p.grant(memberId: 'member-beta', atMinute: 2);
    p.quote(memberId: 'member-alpha', atMinute: 3, demandPermille: 900);
    p.decline(memberId: 'member-gamma', atMinute: 4);
    return p;
  }

  expectEq(
    history().exportAuditJson(),
    history().exportAuditJson(),
    'audit json deterministic',
  );
  expectEq(
    history().exportAuditText(),
    history().exportAuditText(),
    'audit text deterministic',
  );
  final SukoonCollectiveConsentPricingV37 h = history();
  for (int i = 0; i < h.auditLog.length; i++) {
    expectEq(h.auditLog[i].sequence, i + 1, 'audit sequence gapless');
  }
  check(
    h.exportAuditText().contains('collectiveActivated'),
    'audit text names flips',
  );

  expectThrows(() => makePricing(threshold: 0), 'zero threshold throws');
  expectThrows(
    () => makePricing(roster: const <String>[]),
    'empty roster throws',
  );
  expectThrows(
    () => makePricing(roster: const <String>['a', 'a']),
    'duplicate roster throws',
  );
  expectThrows(
    () => batch.quoteAudience(
      memberIds: const <String>['member-alpha', 'member-alpha'],
      atMinute: 5,
      demandPermille: 500,
    ),
    'duplicate batch member throws',
  );
}

Future<void> _runAll() async {
  await testMorning();
  testKaraoke();
  testPricing();
  // ignore: avoid_print
  print('v37 smart: all $_passed checks passed');
}

void main() {
  test('v37 smart harness', _runAll);
}
