// Sukoon UI v39 (smart) tests: per-channel morning timing
// offsets learned from positive reactions only (quiet never
// broken by voice, urgent both immediate, plans are forecasts
// until a host adapter delivers), silent rate-limited
// audience vote for a karaoke role switch at a line boundary
// (live per-singer LRC with estimated timing labelled, no
// voter ids in exports), and a collective-consent threshold
// that learns from past fairness inside declared per-mille
// bounds (clamp last, low consent never lowers, price cap
// never exceeded), including extreme sweeps.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v36/sukoon_smart_v36.dart';
import 'package:sukoon_ui/src/sukoon/v37/sukoon_smart_v37.dart';
import 'package:sukoon_ui/src/sukoon/v38/sukoon_smart_v38.dart';
import 'package:sukoon_ui/src/sukoon/v39/sukoon_smart_v39.dart';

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

const SukoonQuietHoursV36 quiet22to7 = SukoonQuietHoursV36(
  startMinuteOfDay: 22 * 60,
  endMinuteOfDay: 7 * 60,
);

SukoonMorningChannelEventV38 ev(
  int day,
  int minute,
  SukoonMorningChannelEventKindV38 kind, {
  bool urgent = false,
}) => SukoonMorningChannelEventV38(
  dayIndex: day,
  minuteOfDay: minute,
  kind: kind,
  urgent: urgent,
);

void testMorningTiming() {
  // Circular offset arithmetic, short way around the clock.
  expectEq(
    SukoonMorningChannelTimingLearnerV39.circularOffsetMinutes(465, 420),
    45,
    'circular offset plain',
  );
  expectEq(
    SukoonMorningChannelTimingLearnerV39.circularOffsetMinutes(30, 1410),
    60,
    'circular offset wraps midnight',
  );
  expectEq(
    SukoonMorningChannelTimingLearnerV39.circularOffsetMinutes(1410, 30),
    -60,
    'circular offset wraps back',
  );

  // Sample: island opened 6:45, voice heard 7:30, anchor 7:00.
  final SukoonMorningChannelTimingProfileV39 profile =
      SukoonSmartSampleV39.morningTimingProfile();
  expectEq(profile.islandTiming.offsetMinutes, -15, 'island offset -15');
  expectEq(profile.voiceTiming.offsetMinutes, 30, 'voice offset +30');
  check(profile.islandTiming.isLearned, 'island timing learned');
  check(profile.voiceTiming.isLearned, 'voice timing learned');
  expectEq(profile.offsetGapMinutes, -45, 'offset gap');
  expectEq(
    profile.channelProfile.preferredChannel,
    SukoonMorningChannelV38.both,
    'both channels liked',
  );
  expectEq(profile.voiceTiming.negativeEventCount, 1, 'voice ignored counted');
  check(profile.voiceTiming.confidencePermille > 0, 'voice confidence');
  check(profile.summaryAr.contains('الجزيرة'), 'profile summary Arabic');

  // Negative events never move an offset: add dismissals at a
  // wildly different minute, offsets stand.
  final SukoonMorningChannelTimingProfileV39 withNegatives =
      const SukoonMorningChannelTimingLearnerV39().learn(
        events: <SukoonMorningChannelEventV38>[
          ...SukoonSmartSampleV39.morningEvents(),
          for (int d = 195; d <= 199; d++)
            ev(d, 600, SukoonMorningChannelEventKindV38.voiceDismissed),
          for (int d = 195; d <= 199; d++)
            ev(d, 300, SukoonMorningChannelEventKindV38.islandDismissed),
        ],
        todayDayIndex: 200,
        anchorMinuteOfDay: 420,
      );
  expectEq(withNegatives.voiceTiming.offsetMinutes, 30, 'dismissals no timing');
  expectEq(
    withNegatives.islandTiming.offsetMinutes,
    -15,
    'island dismissals no timing',
  );
  check(
    withNegatives.voiceTiming.negativeEventCount >= 5,
    'negatives declared',
  );

  // Thin data refuses per channel: one positive each.
  final SukoonMorningChannelTimingProfileV39 thin =
      const SukoonMorningChannelTimingLearnerV39().learn(
        events: <SukoonMorningChannelEventV38>[
          ev(199, 400, SukoonMorningChannelEventKindV38.islandOpened),
          ev(199, 500, SukoonMorningChannelEventKindV38.voiceHeard),
        ],
        todayDayIndex: 200,
        anchorMinuteOfDay: 420,
      );
  expectEq(thin.islandTiming.offsetMinutes, 0, 'thin island fallback 0');
  expectEq(
    thin.islandTiming.source,
    SukoonChannelOffsetSourceV39.fallback,
    'thin island fallback declared',
  );
  expectEq(thin.voiceTiming.offsetMinutes, 0, 'thin voice fallback 0');
  check(thin.channelProfile.refusedLowData, 'thin channel refused');

  // Clamp last to the declared band, raw mean declared.
  final SukoonMorningChannelTimingProfileV39 clamped =
      const SukoonMorningChannelTimingLearnerV39().learn(
        events: <SukoonMorningChannelEventV38>[
          for (int d = 196; d <= 199; d++)
            ev(d, 720, SukoonMorningChannelEventKindV38.islandOpened),
          for (int d = 196; d <= 199; d++)
            ev(d, 120, SukoonMorningChannelEventKindV38.voiceHeard),
        ],
        todayDayIndex: 200,
        anchorMinuteOfDay: 420,
      );
  expectEq(clamped.islandTiming.rawOffsetMinutes, 300, 'raw island +300');
  expectEq(clamped.islandTiming.offsetMinutes, 180, 'island clamped +180');
  check(clamped.islandTiming.clampedToBand, 'island clamp declared');
  expectEq(clamped.voiceTiming.rawOffsetMinutes, -300, 'raw voice -300');
  expectEq(clamped.voiceTiming.offsetMinutes, -120, 'voice clamped -120');

  // Future events and bad learner bounds throw.
  expectThrows(
    () => const SukoonMorningChannelTimingLearnerV39().learn(
      events: <SukoonMorningChannelEventV38>[
        ev(201, 420, SukoonMorningChannelEventKindV38.islandOpened),
      ],
      todayDayIndex: 200,
      anchorMinuteOfDay: 420,
    ),
    'future event throws',
  );
  expectThrows(
    () =>
        const SukoonMorningChannelTimingLearnerV39(minOffsetMinutes: 10).learn(
          events: const <SukoonMorningChannelEventV38>[],
          todayDayIndex: 200,
          anchorMinuteOfDay: 420,
        ),
    'bad offset band throws',
  );

  // Plan: island 6:45 silent inside quiet, voice 7:30 outside.
  const SukoonMorningChannelTimingPlannerV39 planner =
      SukoonMorningChannelTimingPlannerV39();
  final SukoonMorningChannelTimingPlanV39 plan = planner.plan(
    profile: profile,
    quietHours: quiet22to7,
  );
  check(plan.isForecast && !plan.applied, 'plan is forecast applied=false');
  check(!plan.quietViolated, 'plan quiet unbroken');
  expectEq(plan.deliveries.length, 2, 'both channels planned');
  final SukoonMorningChannelDeliveryV39 island = plan.deliveryFor(
    SukoonMorningChannelV38.island,
  )!;
  final SukoonMorningChannelDeliveryV39 voice = plan.deliveryFor(
    SukoonMorningChannelV38.voice,
  )!;
  expectEq(island.deliveryMinuteOfDay, 405, 'island at 6:45');
  expectEq(
    island.disposition,
    SukoonChannelDeliveryDispositionV39.scheduledSilentInQuiet,
    'island silent in quiet',
  );
  expectEq(voice.deliveryMinuteOfDay, 450, 'voice at 7:30');
  expectEq(
    voice.disposition,
    SukoonChannelDeliveryDispositionV39.scheduled,
    'voice scheduled',
  );
  check(
    plan.deliveries.first.channel == SukoonMorningChannelV38.island,
    'deliveries in time order',
  );

  // Voice held to quiet's end, same morning.
  final SukoonMorningChannelTimingPlanV39 held = planner.plan(
    profile: profile,
    quietHours: quiet22to7,
    anchorMinuteOfDay: 390,
    declaredVoiceOffsetMinutes: 15,
    declaredIslandOffsetMinutes: -30,
  );
  final SukoonMorningChannelDeliveryV39 heldVoice = held.deliveryFor(
    SukoonMorningChannelV38.voice,
  )!;
  expectEq(heldVoice.candidateMinuteOfDay, 405, 'held candidate 6:45');
  expectEq(heldVoice.deliveryMinuteOfDay, 420, 'held voice at 7:00');
  expectEq(heldVoice.heldMinutes, 15, 'held 15 minutes');
  expectEq(
    heldVoice.disposition,
    SukoonChannelDeliveryDispositionV39.heldByQuiet,
    'held disposition',
  );
  expectEq(
    heldVoice.offsetSource,
    SukoonChannelOffsetSourceV39.declared,
    'declared offset labelled',
  );

  // Declared offsets clamp into the band, declared.
  final SukoonMorningChannelTimingPlanV39 declaredClamp = planner.plan(
    profile: profile,
    quietHours: const SukoonQuietHoursV36(
      startMinuteOfDay: 0,
      endMinuteOfDay: 0,
    ),
    declaredVoiceOffsetMinutes: 9999,
    declaredIslandOffsetMinutes: -9999,
  );
  expectEq(
    declaredClamp.deliveryFor(SukoonMorningChannelV38.voice)!.offsetMinutes,
    180,
    'declared voice offset clamped',
  );
  expectEq(
    declaredClamp.deliveryFor(SukoonMorningChannelV38.island)!.offsetMinutes,
    -120,
    'declared island offset clamped',
  );

  // Voice skipped when the hold crosses midnight.
  final SukoonMorningChannelTimingPlanV39 skippedNight = planner.plan(
    profile: profile,
    quietHours: quiet22to7,
    anchorMinuteOfDay: 22 * 60 + 30,
    declaredVoiceOffsetMinutes: 0,
  );
  final SukoonMorningChannelDeliveryV39 skippedVoice = skippedNight.deliveryFor(
    SukoonMorningChannelV38.voice,
  )!;
  expectEq(
    skippedVoice.disposition,
    SukoonChannelDeliveryDispositionV39.skippedByQuiet,
    'voice skipped across midnight',
  );
  expectEq(skippedVoice.deliveryMinuteOfDay, null, 'skipped has no minute');
  check(
    skippedNight.deliveryFor(SukoonMorningChannelV38.island)!.willDeliver,
    'island still delivers when voice skipped',
  );

  // Voice skipped when quiet ends after the latest voice minute.
  final SukoonMorningChannelTimingPlanV39 skippedLate = planner.plan(
    profile: profile,
    quietHours: const SukoonQuietHoursV36(
      startMinuteOfDay: 5 * 60,
      endMinuteOfDay: 11 * 60 + 30,
    ),
    anchorMinuteOfDay: 360,
    declaredVoiceOffsetMinutes: 0,
  );
  expectEq(
    skippedLate.deliveryFor(SukoonMorningChannelV38.voice)!.disposition,
    SukoonChannelDeliveryDispositionV39.skippedByQuiet,
    'voice skipped past latest',
  );

  // Island-only learned channel plans island only.
  final SukoonMorningChannelTimingProfileV39 islandOnly =
      const SukoonMorningChannelTimingLearnerV39().learn(
        events: <SukoonMorningChannelEventV38>[
          for (int d = 193; d <= 199; d++)
            ev(d, 420, SukoonMorningChannelEventKindV38.islandOpened),
          for (int d = 193; d <= 199; d++)
            ev(d, 420, SukoonMorningChannelEventKindV38.voiceDismissed),
        ],
        todayDayIndex: 200,
        anchorMinuteOfDay: 420,
      );
  expectEq(
    islandOnly.channelProfile.preferredChannel,
    SukoonMorningChannelV38.island,
    'island-only learned',
  );
  final SukoonMorningChannelTimingPlanV39 islandPlan = planner.plan(
    profile: islandOnly,
    quietHours: quiet22to7,
  );
  expectEq(islandPlan.deliveries.length, 1, 'island-only one delivery');
  expectEq(
    islandPlan.deliveryFor(SukoonMorningChannelV38.voice),
    null,
    'no voice delivery island-only',
  );

  // Refused profile: both channels, declared fallback.
  final SukoonMorningChannelTimingPlanV39 fallbackPlan = planner.plan(
    profile: thin,
    quietHours: quiet22to7,
    anchorMinuteOfDay: 480,
  );
  check(fallbackPlan.refusedLowData, 'fallback plan refused declared');
  expectEq(fallbackPlan.deliveries.length, 2, 'fallback both channels');
  check(
    fallbackPlan.explanationAr.contains('البديل'),
    'fallback named in Arabic',
  );

  // Urgent: both immediate in quiet, offsets ignored, even refused.
  for (final SukoonMorningChannelTimingProfileV39 p
      in <SukoonMorningChannelTimingProfileV39>[profile, thin]) {
    final SukoonMorningChannelTimingPlanV39 urgent = planner.plan(
      profile: p,
      quietHours: quiet22to7,
      urgent: true,
      nowMinuteOfDay: 180,
    );
    expectEq(urgent.deliveries.length, 2, 'urgent both channels');
    check(
      urgent.deliveries.every(
        (SukoonMorningChannelDeliveryV39 d) =>
            d.immediate &&
            d.deliveryMinuteOfDay == 180 &&
            d.offsetMinutes == 0 &&
            d.willDeliver &&
            !d.quietViolated,
      ),
      'urgent immediate at now',
    );
    check(urgent.isForecast && !urgent.applied, 'urgent plan still forecast');
  }

  // Forecast alias equals plan, byte-for-byte.
  expectEq(
    planner.forecast(profile: profile, quietHours: quiet22to7).exportJson(),
    plan.exportJson(),
    'forecast deterministic',
  );
  check(plan.exportText().contains('applied=false'), 'text labels forecast');
  final Map<String, Object?> planJson =
      jsonDecode(plan.exportJson()) as Map<String, Object?>;
  expectEq(planJson['applied'], false, 'json applied false');
  expectEq(planJson['isForecast'], true, 'json forecast true');

  // Dispatch through a host adapter: applied only on acceptance.
  const SukoonMorningTimingDispatcherV39 dispatcher =
      SukoonMorningTimingDispatcherV39();
  final SukoonMockMorningTimingAdapterV39 mock =
      SukoonMockMorningTimingAdapterV39();
  final SukoonMorningTimingDispatchResultV39 dispatched = dispatcher.dispatch(
    plan: plan,
    adapter: mock,
  );
  check(dispatched.applied, 'dispatch applied on host acceptance');
  expectEq(mock.delivered.length, 2, 'mock delivered both');
  final SukoonMockMorningTimingAdapterV39 failing =
      SukoonMockMorningTimingAdapterV39(
        failingChannels: const <SukoonMorningChannelV38>{
          SukoonMorningChannelV38.voice,
        },
      );
  final SukoonMorningTimingDispatchResultV39 failed = dispatcher.dispatch(
    plan: plan,
    adapter: failing,
  );
  check(!failed.applied, 'dispatch not applied when host fails voice');
  expectEq(failed.failedChannels.length, 1, 'failed channel declared');
  check(!plan.applied, 'plan itself never claims applied');
  // Skipped voice is never handed to the adapter.
  final SukoonMockMorningTimingAdapterV39 mock2 =
      SukoonMockMorningTimingAdapterV39();
  final SukoonMorningTimingDispatchResultV39 skippedDispatch = dispatcher
      .dispatch(plan: skippedNight, adapter: mock2);
  expectEq(skippedDispatch.skippedChannels.length, 1, 'skipped declared');
  check(
    mock2.attempted.every(
      (SukoonMorningChannelDeliveryV39 d) =>
          d.channel == SukoonMorningChannelV38.island,
    ),
    'skipped voice not attempted',
  );

  // Extreme sweep: every anchor/offset/quiet combination —
  // voice never lands in quiet, quiet never violated, island
  // always delivers, urgent always both immediate.
  final List<SukoonQuietHoursV36> quiets = <SukoonQuietHoursV36>[
    quiet22to7,
    const SukoonQuietHoursV36(startMinuteOfDay: 0, endMinuteOfDay: 0),
    const SukoonQuietHoursV36(startMinuteOfDay: 360, endMinuteOfDay: 720),
    const SukoonQuietHoursV36(startMinuteOfDay: 1200, endMinuteOfDay: 60),
    const SukoonQuietHoursV36(startMinuteOfDay: 420, endMinuteOfDay: 419),
  ];
  for (final SukoonQuietHoursV36 quiet in quiets) {
    for (int anchor = 0; anchor < 1440; anchor += 37) {
      for (final int offset in <int>[-9999, -120, -1, 0, 1, 180, 9999]) {
        final SukoonMorningChannelTimingPlanV39 swept = planner.plan(
          profile: profile,
          quietHours: quiet,
          anchorMinuteOfDay: anchor,
          declaredIslandOffsetMinutes: offset,
          declaredVoiceOffsetMinutes: -offset,
        );
        check(!swept.quietViolated, 'sweep quiet unbroken');
        for (final SukoonMorningChannelDeliveryV39 d in swept.deliveries) {
          if (d.isVoice && d.deliveryMinuteOfDay != null) {
            check(
              !quiet.isQuietAt(d.deliveryMinuteOfDay!),
              'sweep voice never in quiet',
            );
          }
          if (!d.isVoice) check(d.willDeliver, 'sweep island delivers');
          check(
            d.offsetMinutes >= -120 && d.offsetMinutes <= 180,
            'sweep offset in band',
          );
        }
        final SukoonMorningChannelTimingPlanV39 urgent = planner.plan(
          profile: profile,
          quietHours: quiet,
          anchorMinuteOfDay: anchor,
          urgent: true,
          nowMinuteOfDay: anchor,
        );
        check(
          urgent.deliveries.length == 2 &&
              urgent.deliveries.every(
                (SukoonMorningChannelDeliveryV39 d) =>
                    d.immediate && d.willDeliver,
              ),
          'sweep urgent always both',
        );
      }
    }
  }
}

void testAudienceVote() {
  SukoonAudienceVoteKaraokeSessionV39 fresh() =>
      SukoonAudienceVoteKaraokeSessionV39(
        distribution: SukoonSmartSampleV38.karaokeDistribution(),
      );

  // Silent accepted vote, tally share, no announcement.
  final SukoonAudienceVoteKaraokeSessionV39 session = fresh();
  final SukoonAudienceVoteResultV39 vote = session.castVote(
    voterId: 'secret-voter-xyz',
    singerId: 'omar',
    toRole: SukoonKaraokeRoleV37.lead,
    atMs: 9000,
  );
  check(vote.accepted && !vote.announced, 'vote silent accepted');
  expectEq(vote.votesForTarget, 1, 'tally after one vote');
  expectEq(session.liveTally.first.sharePermille, 1000, 'sole tally share');

  // Changing a vote moves the tally, never doubles it.
  final SukoonAudienceVoteResultV39 changed = session.castVote(
    voterId: 'secret-voter-xyz',
    singerId: 'laila',
    toRole: SukoonKaraokeRoleV37.lead,
    atMs: 9200,
  );
  expectEq(
    changed.outcome,
    SukoonAudienceVoteOutcomeV39.voteChanged,
    'vote change declared',
  );
  expectEq(session.liveVoteCount, 1, 'change keeps one live vote');
  expectEq(session.liveTally.first.singerId, 'laila', 'tally moved');

  // Rate limit: 3 attempts per 10s window, 4th refused with
  // retry delay; after the window the voter may vote again.
  final SukoonAudienceVoteKaraokeSessionV39 limited = fresh();
  for (int i = 0; i < 3; i++) {
    final SukoonAudienceVoteResultV39 r = limited.castVote(
      voterId: 'spammer',
      singerId: i.isEven ? 'omar' : 'laila',
      toRole: SukoonKaraokeRoleV37.lead,
      atMs: 1000 + i * 100,
    );
    check(r.accepted, 'attempt ${i + 1} inside limit');
  }
  final SukoonAudienceVoteResultV39 blocked = limited.castVote(
    voterId: 'spammer',
    singerId: 'omar',
    toRole: SukoonKaraokeRoleV37.lead,
    atMs: 1300,
  );
  expectEq(
    blocked.outcome,
    SukoonAudienceVoteOutcomeV39.rateLimited,
    'fourth attempt rate limited',
  );
  check(
    blocked.retryAfterMs != null && blocked.retryAfterMs! > 0,
    'retry delay stated',
  );
  final SukoonAudienceVoteResultV39 afterWindow = limited.castVote(
    voterId: 'spammer',
    singerId: 'omar',
    toRole: SukoonKaraokeRoleV37.lead,
    atMs: 1300 + blocked.retryAfterMs! + 1,
  );
  check(afterWindow.accepted, 'vote accepted after window');
  // A different voter is not throttled by the spammer.
  check(
    limited
        .castVote(
          voterId: 'calm-voter',
          singerId: 'nour',
          toRole: SukoonKaraokeRoleV37.harmony,
          atMs: 12000,
        )
        .accepted,
    'rate limit is per voter',
  );

  // Refusals: unknown singer, unison, empty voter, out of order.
  final SukoonAudienceVoteKaraokeSessionV39 refusals = fresh();
  expectEq(
    refusals
        .castVote(
          voterId: 'v1',
          singerId: 'ghost',
          toRole: SukoonKaraokeRoleV37.lead,
          atMs: 100,
        )
        .outcome,
    SukoonAudienceVoteOutcomeV39.unknownSinger,
    'unknown singer refused',
  );
  expectEq(
    refusals
        .castVote(
          voterId: 'v2',
          singerId: 'omar',
          toRole: SukoonKaraokeRoleV37.unison,
          atMs: 200,
        )
        .outcome,
    SukoonAudienceVoteOutcomeV39.invalidRole,
    'unison vote refused',
  );
  expectEq(
    refusals
        .castVote(
          voterId: '  ',
          singerId: 'omar',
          toRole: SukoonKaraokeRoleV37.lead,
          atMs: 300,
        )
        .outcome,
    SukoonAudienceVoteOutcomeV39.emptyVoter,
    'empty voter refused',
  );
  refusals.castVote(
    voterId: 'v3',
    singerId: 'omar',
    toRole: SukoonKaraokeRoleV37.lead,
    atMs: 5000,
  );
  expectEq(
    refusals
        .castVote(
          voterId: 'v4',
          singerId: 'omar',
          toRole: SukoonKaraokeRoleV37.lead,
          atMs: 4000,
        )
        .outcome,
    SukoonAudienceVoteOutcomeV39.outOfOrder,
    'out-of-order vote refused',
  );
  expectEq(refusals.liveVoteCount, 1, 'refusals never tally');
  check(refusals.voteLog.length >= 5, 'refusals logged');

  // Quorum not met: nobody switches, round archives and reopens.
  final SukoonAudienceVoteKaraokeSessionV39 quorum = fresh();
  final List<String> leadsBefore = quorum.session.assignments
      .map((SukoonGroupLineAssignmentV37 a) => a.leadSingerId)
      .toList();
  quorum.castVote(
    voterId: 'a',
    singerId: 'omar',
    toRole: SukoonKaraokeRoleV37.lead,
    atMs: 9000,
  );
  quorum.castVote(
    voterId: 'b',
    singerId: 'omar',
    toRole: SukoonKaraokeRoleV37.lead,
    atMs: 9100,
  );
  final SukoonAudienceVoteDecisionV39 noQuorum = quorum.closeVoting(atMs: 9200);
  check(!noQuorum.applied && !noQuorum.quorumMet, 'no quorum no switch');
  expectEq(noQuorum.winnerSingerId, null, 'no quorum no winner');
  expectEq(quorum.roundNumber, 2, 'round reopened');
  expectEq(quorum.liveVoteCount, 0, 'votes archived');
  expectEq(
    quorum.session.assignments
        .map((SukoonGroupLineAssignmentV37 a) => a.leadSingerId)
        .join(','),
    leadsBefore.join(','),
    'assignments untouched without quorum',
  );

  // Empty round close is honest.
  final SukoonAudienceVoteDecisionV39 empty = fresh().closeVoting(atMs: 100);
  check(!empty.applied && empty.totalVotes == 0, 'empty round no switch');

  // Winner switches at the next line boundary, never mid-line.
  final SukoonAudienceVoteKaraokeSessionV39 live = fresh();
  final String leadLine2Before = live.session.assignments[2].leadSingerId;
  for (int i = 1; i <= 5; i++) {
    live.castVote(
      voterId: 'fan-$i',
      singerId: 'omar',
      toRole: SukoonKaraokeRoleV37.lead,
      atMs: 9000 + i * 100,
    );
  }
  live.castVote(
    voterId: 'fan-6',
    singerId: 'laila',
    toRole: SukoonKaraokeRoleV37.lead,
    atMs: 9700,
  );
  // Forecast first: winner known, nothing mutates.
  final SukoonAudienceVoteDecisionV39 forecast = live.forecastDecision(
    atMs: 9900,
  );
  check(forecast.isForecast && !forecast.applied, 'forecast applied=false');
  expectEq(forecast.winnerSingerId, 'omar', 'forecast winner');
  expectEq(forecast.effectiveLineIndex, 3, 'forecast boundary line');
  expectEq(live.liveVoteCount, 6, 'forecast keeps round open');
  expectEq(live.decisions.length, 0, 'forecast archives nothing');
  expectEq(
    live.session.assignments[2].leadSingerId,
    leadLine2Before,
    'forecast switches nothing',
  );
  final SukoonAudienceVoteDecisionV39 decision = live.closeVoting(atMs: 9900);
  check(decision.applied && !decision.isForecast, 'decision applied');
  expectEq(decision.winnerVotes, 5, 'winner votes');
  expectEq(decision.effectiveLineIndex, 3, 'switch at next boundary');
  check(decision.deferredToBoundary, 'mid-line close deferred declared');
  expectEq(
    live.session.assignments[2].leadSingerId,
    leadLine2Before,
    'line playing untouched',
  );
  expectEq(
    live.session.assignments[3].leadSingerId,
    'omar',
    'omar leads from boundary',
  );
  check(
    live.session.switchLog.every(
      (SukoonLiveSwitchLogEntryV38 e) => !e.midLineDeclared,
    ),
    'vote session never mid-line',
  );

  // Tie broken by least current lead load.
  final SukoonAudienceVoteKaraokeSessionV39 tie = fresh();
  final List<SukoonSingerRoleLoadV37> loads =
      tie.session.loads
          .where((SukoonSingerRoleLoadV37 l) => l.available)
          .toList()
        ..sort(
          (SukoonSingerRoleLoadV37 a, SukoonSingerRoleLoadV37 b) =>
              a.leadWords.compareTo(b.leadWords),
        );
  final String leastLoaded = loads.first.singerId;
  final String mostLoaded = loads.last.singerId;
  check(leastLoaded != mostLoaded, 'tie fixture has spread');
  for (int i = 0; i < 2; i++) {
    tie.castVote(
      voterId: 'tie-a-$i',
      singerId: mostLoaded,
      toRole: SukoonKaraokeRoleV37.lead,
      atMs: 100 + i * 100,
    );
    tie.castVote(
      voterId: 'tie-b-$i',
      singerId: leastLoaded,
      toRole: SukoonKaraokeRoleV37.lead,
      atMs: 150 + i * 100,
    );
  }
  final SukoonAudienceVoteDecisionV39 tieDecision = tie.closeVoting(atMs: 500);
  check(tieDecision.tieBroken, 'tie declared');
  expectEq(tieDecision.winnerSingerId, leastLoaded, 'tie to least loaded');

  // Winner the v38 session refuses (unavailable singer):
  // decision declares it, no role changes.
  final SukoonAudienceVoteKaraokeSessionV39 unavailable = fresh();
  for (int i = 0; i < 4; i++) {
    unavailable.castVote(
      voterId: 'u-$i',
      singerId: 'karim',
      toRole: SukoonKaraokeRoleV37.lead,
      atMs: 1000 + i * 100,
    );
  }
  final SukoonAudienceVoteDecisionV39 refusedSwitch = unavailable.closeVoting(
    atMs: 2000,
  );
  check(!refusedSwitch.applied, 'unavailable winner not applied');
  expectEq(refusedSwitch.winnerSingerId, 'karim', 'winner still named');
  check(
    refusedSwitch.explanationAr.contains('رفضت'),
    'refusal explained Arabic',
  );

  // Live LRC per singer: measured vs [estimated] labelled.
  final String saraLrc = live.exportLiveLyricsFor('sara');
  check(saraLrc.contains('[ti:'), 'lrc title header');
  check(
    !saraLrc
        .split('\n')
        .any((String l) => l.startsWith('[') && l.contains('[estimated]')),
    'sara measured cues unlabelled estimated',
  );
  final String omarLrc = live.exportLiveLyricsFor('omar');
  final List<String> omarCues = omarLrc
      .split('\n')
      .where((String l) => l.startsWith('[0'))
      .toList();
  check(omarCues.isNotEmpty, 'omar has cues');
  check(
    omarCues.every((String l) => l.contains('[estimated]')),
    'omar estimated cues labelled in line',
  );
  check(
    omarCues.any((String l) => l.contains('[LEAD]')),
    'omar lead cue after vote',
  );
  check(omarLrc.contains('estimatedCues='), 'lrc header counts estimated');
  expectThrows(
    () => live.exportLiveLyricsFor('ghost'),
    'lrc unknown singer throws',
  );
  final List<SukoonLiveLyricCueV39> omarCueData = live.liveCuesFor('omar');
  check(
    omarCueData.every((SukoonLiveLyricCueV39 c) => !c.timingMeasured),
    'omar cue timing estimated in data',
  );
  check(
    live
        .liveCuesFor('sara')
        .every((SukoonLiveLyricCueV39 c) => c.timingMeasured),
    'sara cue timing measured in data',
  );

  // Exports deterministic and free of voter ids.
  final String allLyrics = live.exportAllLiveLyrics();
  expectEq(allLyrics, live.exportAllLiveLyrics(), 'lyrics deterministic');
  check(!allLyrics.contains('fan-1'), 'no voter ids in lyrics');
  check(!live.exportJson().contains('fan-1'), 'no voter ids in json');
  check(!live.exportVoteAuditText().contains('fan-1'), 'no voter ids in audit');
  check(
    !session.exportJson().contains('secret-voter-xyz'),
    'distinctive voter id nowhere',
  );
  check(live.summaryAr.contains('تصويت'), 'session summary Arabic');

  // Constructor bounds throw.
  expectThrows(
    () => SukoonAudienceVoteKaraokeSessionV39(
      distribution: SukoonSmartSampleV38.karaokeDistribution(),
      quorumVotes: 0,
    ),
    'zero quorum throws',
  );
  expectThrows(
    () => SukoonAudienceVoteKaraokeSessionV39(
      distribution: SukoonSmartSampleV38.karaokeDistribution(),
      maxVoteAttemptsPerWindow: 0,
    ),
    'zero rate cap throws',
  );

  // Extreme sweep: 240 voters across singers/roles, tally
  // sums exactly, winner holds the max, shares sum ≤ 1000.
  final SukoonAudienceVoteKaraokeSessionV39 crowd = fresh();
  const List<String> singerIds = <String>['sara', 'omar', 'laila', 'nour'];
  const List<SukoonKaraokeRoleV37> roles = <SukoonKaraokeRoleV37>[
    SukoonKaraokeRoleV37.lead,
    SukoonKaraokeRoleV37.harmony,
    SukoonKaraokeRoleV37.rest,
  ];
  for (int i = 0; i < 240; i++) {
    final SukoonAudienceVoteResultV39 r = crowd.castVote(
      voterId: 'crowd-$i',
      singerId: singerIds[i % singerIds.length],
      toRole: roles[(i ~/ singerIds.length) % roles.length],
      atMs: 100 + i,
    );
    check(r.accepted, 'crowd vote $i accepted');
  }
  expectEq(crowd.liveVoteCount, 240, 'crowd tally total');
  final int tallySum = crowd.liveTally.fold(
    0,
    (int sum, SukoonAudienceVoteTallyEntryV39 e) => sum + e.votes,
  );
  expectEq(tallySum, 240, 'tally sums to votes');
  final int shareSum = crowd.liveTally.fold(
    0,
    (int sum, SukoonAudienceVoteTallyEntryV39 e) => sum + e.sharePermille,
  );
  check(shareSum <= 1000 && shareSum > 900, 'shares sum sane');
  final SukoonAudienceVoteDecisionV39 crowdDecision = crowd.closeVoting(
    atMs: 1000,
  );
  expectEq(crowdDecision.totalVotes, 240, 'crowd decision total');
  check(
    crowdDecision.tally.every(
      (SukoonAudienceVoteTallyEntryV39 e) =>
          e.votes <= crowdDecision.winnerVotes,
    ),
    'winner holds max votes',
  );
  check(!crowd.exportJson().contains('crowd-7'), 'crowd ids not exported');
}

SukoonPastFairnessEventV39 past(
  String label, {
  required int gini,
  required int spread,
  required int consent,
  int threshold = 600,
  int priced = 100,
  int roster = 200,
  bool active = true,
}) => SukoonPastFairnessEventV39(
  eventLabelAr: label,
  giniPermille: gini,
  spreadPermilleOfBase: spread,
  consentRatePermille: consent,
  thresholdPermille: threshold,
  pricedCount: priced,
  rosterCount: roster,
  collectiveActive: active,
);

void testLearnedThreshold() {
  const SukoonThresholdFairnessLearnerV39 learner =
      SukoonThresholdFairnessLearnerV39();

  // Unfair past raises: sample events U=250, delta +35.
  final SukoonLearnedThresholdV39 raised = learner.learn(
    events: SukoonSmartSampleV39.unfairPastEvents(),
    currentThresholdPermille: 600,
    minThresholdPermille: 500,
    maxThresholdPermille: 850,
  );
  expectEq(raised.unfairnessPermille, 250, 'sample unfairness 250');
  expectEq(raised.direction, SukoonThresholdDirectionV39.raise, 'raise');
  expectEq(raised.newThresholdPermille, 635, 'raised to 635');
  check(raised.isForecast && !raised.applied, 'learned is forecast');
  check(raised.withinBounds && !raised.clampedToBounds, 'raise in bounds');
  expectEq(raised.contributions.length, 2, 'contributions per event');

  // Fair past with strong consent lowers a stated step:
  // U=14, delta = -(10 + 23 + 10) = -43.
  final SukoonLearnedThresholdV39 lowered = learner.learn(
    events: <SukoonPastFairnessEventV39>[
      past('عادل أ', gini: 10, spread: 20, consent: 900),
      past('عادل ب', gini: 10, spread: 20, consent: 900),
    ],
    currentThresholdPermille: 600,
    minThresholdPermille: 500,
    maxThresholdPermille: 850,
  );
  expectEq(lowered.unfairnessPermille, 14, 'fair unfairness 14');
  expectEq(lowered.direction, SukoonThresholdDirectionV39.lower, 'lower');
  expectEq(lowered.newThresholdPermille, 557, 'lowered to 557');

  // Fair but weak consent NEVER lowers.
  final SukoonLearnedThresholdV39 weakConsent = learner.learn(
    events: <SukoonPastFairnessEventV39>[
      past('عادل ضعيف أ', gini: 10, spread: 20, consent: 400),
      past('عادل ضعيف ب', gini: 10, spread: 20, consent: 400),
    ],
    currentThresholdPermille: 600,
    minThresholdPermille: 500,
    maxThresholdPermille: 850,
  );
  expectEq(
    weakConsent.direction,
    SukoonThresholdDirectionV39.hold,
    'weak consent holds',
  );
  expectEq(weakConsent.newThresholdPermille, 600, 'weak consent no lower');
  check(
    weakConsent.explanationAr.contains('عمرها ما تخفض'),
    'weak consent rule stated',
  );

  // Middling history holds.
  final SukoonLearnedThresholdV39 held = learner.learn(
    events: <SukoonPastFairnessEventV39>[
      past('وسط أ', gini: 100, spread: 100, consent: 800),
      past('وسط ب', gini: 100, spread: 100, consent: 800),
    ],
    currentThresholdPermille: 600,
    minThresholdPermille: 500,
    maxThresholdPermille: 850,
  );
  expectEq(held.direction, SukoonThresholdDirectionV39.hold, 'middling hold');
  expectEq(held.deltaPermille, 0, 'hold delta zero');

  // Clamp last at both bounds, however extreme the history.
  final SukoonLearnedThresholdV39 clampMax = learner.learn(
    events: <SukoonPastFairnessEventV39>[
      past('ظالم أ', gini: 1000, spread: 5000, consent: 0, priced: 500),
      past('ظالم ب', gini: 1000, spread: 5000, consent: 0, priced: 500),
    ],
    currentThresholdPermille: 840,
    minThresholdPermille: 500,
    maxThresholdPermille: 850,
  );
  expectEq(clampMax.rawThresholdPermille, 890, 'raw above max');
  expectEq(clampMax.newThresholdPermille, 850, 'clamped at max');
  check(clampMax.clampedToBounds && clampMax.withinBounds, 'clamp declared');
  final SukoonLearnedThresholdV39 clampMin = learner.learn(
    events: <SukoonPastFairnessEventV39>[
      past('عادل جدًا أ', gini: 0, spread: 0, consent: 1000, priced: 500),
      past('عادل جدًا ب', gini: 0, spread: 0, consent: 1000, priced: 500),
    ],
    currentThresholdPermille: 520,
    minThresholdPermille: 500,
    maxThresholdPermille: 850,
  );
  check(clampMin.rawThresholdPermille < 500, 'raw below min');
  expectEq(clampMin.newThresholdPermille, 500, 'clamped at min');

  // Thin history refuses: one event, or too few priced quotes.
  final SukoonLearnedThresholdV39 oneEvent = learner.learn(
    events: <SukoonPastFairnessEventV39>[
      past('وحيد', gini: 900, spread: 900, consent: 900),
    ],
    currentThresholdPermille: 600,
    minThresholdPermille: 500,
    maxThresholdPermille: 850,
  );
  check(oneEvent.refused, 'one event refused');
  expectEq(oneEvent.newThresholdPermille, 600, 'refused threshold stands');
  final SukoonLearnedThresholdV39 fewPriced = learner.learn(
    events: <SukoonPastFairnessEventV39>[
      past('صغير أ', gini: 900, spread: 900, consent: 900, priced: 3),
      past('صغير ب', gini: 900, spread: 900, consent: 900, priced: 3),
    ],
    currentThresholdPermille: 600,
    minThresholdPermille: 500,
    maxThresholdPermille: 850,
  );
  check(fewPriced.refused, 'few priced refused');

  // Gate-shut events weigh half, declared in contributions.
  final SukoonLearnedThresholdV39 gateShut = learner.learn(
    events: <SukoonPastFairnessEventV39>[
      past(
        'مقفول',
        gini: 0,
        spread: 0,
        consent: 300,
        priced: 40,
        active: false,
      ),
      past('مفتوح', gini: 200, spread: 200, consent: 800, priced: 40),
    ],
    currentThresholdPermille: 600,
    minThresholdPermille: 500,
    maxThresholdPermille: 850,
  );
  expectEq(gateShut.contributions.first.weight, 20, 'gate-shut weight half');
  expectEq(gateShut.contributions.last.weight, 40, 'active weight full');
  check(
    gateShut.contributions.first.explanationAr.contains('مقفولة'),
    'gate-shut declared',
  );

  // Invalid inputs throw.
  expectThrows(
    () => learner.learn(
      events: <SukoonPastFairnessEventV39>[
        past('غلط', gini: 1001, spread: 0, consent: 500),
        past('غلط ب', gini: 0, spread: 0, consent: 500),
      ],
      currentThresholdPermille: 600,
      minThresholdPermille: 500,
      maxThresholdPermille: 850,
    ),
    'impossible gini throws',
  );
  expectThrows(
    () => learner.learn(
      events: SukoonSmartSampleV39.unfairPastEvents(),
      currentThresholdPermille: 900,
      minThresholdPermille: 500,
      maxThresholdPermille: 850,
    ),
    'current outside bounds throws',
  );

  // Engine: preview is a simulation, apply rebuilds with
  // consent carried, past quotes never rewritten.
  final List<String> roster = <String>[
    for (int i = 1; i <= 40; i++) 'distinctive-member-$i',
  ];
  final SukoonFairnessLearnedPricingV39 pricing =
      SukoonFairnessLearnedPricingV39(
        bounds: SukoonSmartSampleV39.sampleBounds(),
        rosterMemberIds: roster,
        minThresholdPermille: 500,
        maxThresholdPermille: 850,
        initialThresholdPermille: 600,
        declaredAtMinute: 0,
      );
  for (int i = 0; i < 26; i++) {
    pricing.grant(
      memberId: roster[i],
      atMinute: 10 + i,
      personalCapPiastres: i == 0 ? 12000 : null,
      validUntilMinute: i == 1 ? 10000 : null,
    );
  }
  pricing.decline(memberId: roster[30], atMinute: 50);
  pricing.grant(memberId: roster[31], atMinute: 51);
  pricing.revoke(memberId: roster[31], atMinute: 52);
  check(pricing.gateAt(60).active, 'gate open at 600 with 26 consent');
  final SukoonCollectivePriceQuoteV37 quoteBefore = pricing.quote(
    memberId: roster[2],
    atMinute: 60,
    demandPermille: 1000,
    waitlistLength: 100,
  );
  check(quoteBefore.pricePiastres! <= 13000, 'quote under cap before');
  final int auditBefore = pricing.learningAuditLog.length;
  final SukoonLearnedThresholdV39 preview = pricing.previewThreshold(
    events: SukoonSmartSampleV39.unfairPastEvents(),
    atMinute: 100,
  );
  check(!preview.applied, 'preview applied=false');
  expectEq(pricing.thresholdPermille, 600, 'preview changes no threshold');
  expectEq(pricing.generationCount, 1, 'preview no new generation');
  expectEq(pricing.learningAuditLog.length, auditBefore + 1, 'preview audited');
  expectEq(
    pricing.learningAuditLog.last.kind,
    SukoonThresholdAuditKindV39.previewed,
    'preview audit kind',
  );

  final SukoonLearnedThresholdV39 applied = pricing.applyLearnedThreshold(
    events: SukoonSmartSampleV39.unfairPastEvents(),
    atMinute: 110,
  );
  expectEq(applied.newThresholdPermille, 635, 'applied threshold 635');
  expectEq(pricing.thresholdPermille, 635, 'engine threshold learned');
  expectEq(pricing.generationCount, 2, 'apply new generation');
  expectEq(pricing.requiredConsentingCount, 26, 'required at 635 of 40');
  check(pricing.gateAt(120).active, 'gate still open after raise');
  // Consent carried: personal cap and expiry survive the rebuild.
  expectEq(
    pricing.recordFor(roster[0]).personalCapPiastres,
    12000,
    'personal cap carried',
  );
  expectEq(
    pricing.recordFor(roster[1]).validUntilMinute,
    10000,
    'expiry carried',
  );
  expectEq(
    pricing.recordFor(roster[30]).effectiveStateAt(120),
    SukoonPricingConsentStateV36.declined,
    'decline carried',
  );
  expectEq(
    pricing.recordFor(roster[31]).effectiveStateAt(120),
    SukoonPricingConsentStateV36.notAsked,
    'revoked resets declared',
  );
  expectEq(
    pricing.learningAuditLog.last.kind,
    SukoonThresholdAuditKindV39.applied,
    'apply audited',
  );
  expectEq(
    pricing.learningAuditLog.last.carriedConsentCount,
    26,
    'carried consent counted',
  );
  // Past quote object stands exactly as quoted.
  check(quoteBefore.thresholdPermille == 600, 'past quote threshold stands');

  // Refused apply changes nothing.
  final SukoonLearnedThresholdV39 refusedApply = pricing.applyLearnedThreshold(
    events: <SukoonPastFairnessEventV39>[
      past('وحيد', gini: 900, spread: 900, consent: 900),
    ],
    atMinute: 130,
  );
  check(refusedApply.refused, 'refused apply declared');
  expectEq(pricing.thresholdPermille, 635, 'refused apply keeps threshold');
  expectEq(pricing.generationCount, 2, 'refused apply no generation');

  // Raised threshold can switch the gate off, declared; then
  // everyone pays base, consenters included.
  final SukoonFairnessLearnedPricingV39 gateOff =
      SukoonFairnessLearnedPricingV39(
        bounds: SukoonSmartSampleV39.sampleBounds(),
        rosterMemberIds: roster,
        minThresholdPermille: 500,
        maxThresholdPermille: 850,
        initialThresholdPermille: 600,
        declaredAtMinute: 0,
      );
  for (int i = 0; i < 24; i++) {
    gateOff.grant(memberId: roster[i], atMinute: 10 + i);
  }
  check(gateOff.gateAt(60).active, 'gate open at exactly 24/40');
  gateOff.applyLearnedThreshold(
    events: SukoonSmartSampleV39.unfairPastEvents(),
    atMinute: 110,
  );
  check(!gateOff.gateAt(120).active, 'raise switches gate off');
  final SukoonCollectivePriceQuoteV37 baseQuote = gateOff.quote(
    memberId: roster[0],
    atMinute: 120,
    demandPermille: 1000,
    waitlistLength: 50,
  );
  expectEq(baseQuote.pricePiastres, 10000, 'gate off consenter pays base');
  check(!baseQuote.dynamicApplied, 'gate off no dynamic');

  // From a real v38 fairness report into learning.
  final SukoonFairnessEventReportV38 report = pricing.fairnessEventReport(
    eventLabelAr: 'حدث حقيقي الشكل (عينة)',
    quotes: pricing.quoteAudience(
      memberIds: roster,
      atMinute: 200,
      demandPermille: 900,
      waitlistLength: 5,
    ),
    atMinute: 200,
  );
  final SukoonPastFairnessEventV39 fromReport =
      SukoonPastFairnessEventV39.fromReport(report);
  expectEq(fromReport.giniPermille, report.giniPermille, 'fromReport gini');
  expectEq(fromReport.pricedCount, 40, 'fromReport priced');
  check(fromReport.isWellFormed, 'fromReport well formed');

  // Audit exports: learning audit anonymised, operator audit
  // deterministic with generations.
  check(
    !pricing.exportLearningAuditJson().contains('distinctive-member'),
    'learning audit no member ids',
  );
  expectEq(
    pricing.exportAuditJson(),
    pricing.exportAuditJson(),
    'operator audit deterministic',
  );
  check(
    pricing.exportAuditText().contains('LEARN'),
    'audit text learning lines',
  );
  check(pricing.summaryAr.contains('عتبة'), 'pricing summary Arabic');

  // Constructor bounds throw.
  expectThrows(
    () => SukoonFairnessLearnedPricingV39(
      bounds: SukoonSmartSampleV39.sampleBounds(),
      rosterMemberIds: roster,
      minThresholdPermille: 700,
      maxThresholdPermille: 850,
      initialThresholdPermille: 600,
      declaredAtMinute: 0,
    ),
    'initial below band throws',
  );

  // Extreme sweep: learner grid always inside bounds, step
  // capped, low consent never lowers.
  for (final int gini in <int>[0, 50, 150, 400, 1000]) {
    for (final int spread in <int>[0, 100, 500, 2000, 10000]) {
      for (final int consent in <int>[0, 300, 699, 700, 1000]) {
        for (final int current in <int>[500, 600, 850]) {
          final SukoonLearnedThresholdV39 swept = learner.learn(
            events: <SukoonPastFairnessEventV39>[
              past('مسح أ', gini: gini, spread: spread, consent: consent),
              past('مسح ب', gini: gini, spread: spread, consent: consent),
            ],
            currentThresholdPermille: current,
            minThresholdPermille: 500,
            maxThresholdPermille: 850,
          );
          check(swept.withinBounds, 'sweep threshold in bounds');
          check(swept.deltaPermille.abs() <= 50, 'sweep step capped');
          if (consent < 700) {
            check(swept.deltaPermille >= 0, 'sweep low consent never lowers');
          }
          check(
            swept.confidencePermille >= 0 && swept.confidencePermille <= 1000,
            'sweep confidence in range',
          );
        }
      }
    }
  }

  // Extreme sweep: price cap never exceeded at any demand or
  // waitlist, floor respected, non-consenters pay base.
  final SukoonFairnessLearnedPricingV39 sweepPricing =
      SukoonSmartSampleV39.learnedPricing();
  final List<String> sweepRoster = sweepPricing.rosterMemberIds;
  for (final int demand in <int>[-100000, -1, 0, 250, 500, 750, 1000, 100000]) {
    for (final int waitlist in <int>[0, 1, 20, 100, 100000]) {
      for (final String member in <String>[
        sweepRoster.first,
        sweepRoster[27],
        sweepRoster.last,
      ]) {
        final SukoonCollectivePriceQuoteV37 q = sweepPricing.quote(
          memberId: member,
          atMinute: 300,
          demandPermille: demand,
          waitlistLength: waitlist,
        );
        if (q.pricePiastres != null) {
          check(q.pricePiastres! <= 13000, 'sweep price never above cap');
          check(q.pricePiastres! >= 8000, 'sweep price never below floor');
          check(q.neverAboveDeclaredCap, 'sweep cap flag');
        }
        if (!q.consentState.allowsDynamic) {
          check(
            q.pricePiastres == null || q.pricePiastres == 10000,
            'sweep non-consenter base',
          );
        }
      }
    }
  }
}

void testSample() {
  final List<String> lines = SukoonSmartSampleV39.summaryLinesAr();
  expectEq(lines.length, 6, 'sample summary lines');
  check(
    lines.every((String l) => l.trim().isNotEmpty),
    'sample lines non-empty',
  );
  expectEq(
    SukoonSmartSampleV39.summaryLinesAr().join('\n'),
    lines.join('\n'),
    'sample deterministic',
  );
  check(lines[2].contains('توقع'), 'sample plan labelled forecast');
  check(lines[3].contains('عاجل'), 'sample urgent line');
  final SukoonAudienceVoteKaraokeSessionV39 voteSession =
      SukoonSmartSampleV39.karaokeVoteSession();
  expectEq(voteSession.decisions.length, 1, 'sample one vote round');
  check(voteSession.decisions.first.applied, 'sample vote applied');
  expectEq(
    voteSession.decisions.first.winnerSingerId,
    'omar',
    'sample vote winner',
  );
  final SukoonFairnessLearnedPricingV39 pricing =
      SukoonSmartSampleV39.learnedPricing();
  expectEq(pricing.thresholdPermille, 635, 'sample learned threshold');
  expectEq(pricing.generationCount, 2, 'sample generations');
  check(
    pricing.learningAuditLog.any(
      (SukoonThresholdAuditEntryV39 e) =>
          e.kind == SukoonThresholdAuditKindV39.previewed,
    ),
    'sample preview audited',
  );
}

void _runAll() {
  testMorningTiming();
  testAudienceVote();
  testLearnedThreshold();
  testSample();
  // ignore: avoid_print
  print('v39 smart: all $_passed checks passed');
}

void main() {
  test('v39 smart harness', _runAll);
}
