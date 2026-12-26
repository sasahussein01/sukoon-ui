// Sukoon UI v36 (smart) tests: morning voice delay learning
// (reactions -> personal window, decay, confidence, quiet hours
// never violated, urgent bypass), multi-singer karaoke alignment
// (per-singer DP/monotonic matching, offset/drift/confidence
// per-mille, DAW marker track per singer, deterministic exports),
// dynamic pricing audience consent (declared bounds, consent
// states, price never above cap, audit log JSON/text exports
// deterministic), JSON round-trips.
//
// Pure Dart on purpose: the v36 smart logic has no Flutter
// dependency, so this file runs standalone with `dart run` in
// staging (relative import below). When the coordinator merges
// into the repo, point the import at
// package:sukoon_ui/src/sukoon/v36/sukoon_smart_v36.dart — the
// harness throws on the first failure either way.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v36/sukoon_smart_v36.dart';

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

SukoonVoiceReactionObservationV36 obs(
  int day,
  int minute,
  SukoonVoiceDeferralReactionV36 reaction, {
  int? delay,
  bool urgent = false,
}) => SukoonVoiceReactionObservationV36(
  dayIndex: day,
  proposedMinuteOfDay: minute,
  reaction: reaction,
  requestedDelayMinutes: delay,
  wasUrgent: urgent,
);

void testVoiceLearning() {
  const SukoonVoiceDelayLearnerV36 learner = SukoonVoiceDelayLearnerV36();

  // Repeated acceptance at 8:00 -> window centred on 8:00.
  final SukoonLearnedVoiceWindowV36 accepted = learner.learn(
    observations: <SukoonVoiceReactionObservationV36>[
      for (int d = 100; d < 110; d++)
        obs(d, 480, SukoonVoiceDeferralReactionV36.accepted),
    ],
    todayDayIndex: 110,
  );
  expectEq(accepted.centerMinuteOfDay, 480, 'accepted centre 8:00');
  expectEq(accepted.usedCount, 10, 'all observations used');
  check(accepted.contains(480), 'window contains 8:00');
  check(
    accepted.confidencePermille >= 300,
    'confidence applies (${accepted.confidencePermille})',
  );
  check(accepted.explanationAr.contains('الثقة'), 'Arabic explanation');

  // Snoozing +60 from 7:30 teaches 8:30, not 7:30.
  final SukoonLearnedVoiceWindowV36 snoozed = learner.learn(
    observations: <SukoonVoiceReactionObservationV36>[
      for (int d = 100; d < 108; d++)
        obs(d, 450, SukoonVoiceDeferralReactionV36.snoozed, delay: 60),
    ],
    todayDayIndex: 108,
  );
  expectEq(snoozed.centerMinuteOfDay, 510, 'snooze shifts centre later');

  // Decay: one ancient 7:00 vs three fresh 9:00 -> near 9:00.
  final SukoonLearnedVoiceWindowV36 decayed = learner.learn(
    observations: <SukoonVoiceReactionObservationV36>[
      obs(0, 420, SukoonVoiceDeferralReactionV36.accepted),
      obs(140, 540, SukoonVoiceDeferralReactionV36.accepted),
      obs(140, 540, SukoonVoiceDeferralReactionV36.accepted),
      obs(140, 540, SukoonVoiceDeferralReactionV36.accepted),
    ],
    todayDayIndex: 140,
  );
  check(
    decayed.centerMinuteOfDay > 520,
    'decay discounts ancient reaction (${decayed.centerMinuteOfDay})',
  );
  final SukoonVoiceLearningContributionV36 ancient =
      decayed.contributions.first;
  check(
    ancient.decayedWeightPermille < ancient.baseWeightPermille ~/ 5,
    'ancient weight decayed hard (${ancient.decayedWeightPermille})',
  );
  // Exactly half weight at the half-life (14 days).
  final SukoonLearnedVoiceWindowV36 halfLife = learner.learn(
    observations: <SukoonVoiceReactionObservationV36>[
      obs(86, 480, SukoonVoiceDeferralReactionV36.accepted),
    ],
    todayDayIndex: 100,
  );
  expectEq(
    halfLife.contributions.single.decayedWeightPermille,
    500,
    'half weight at half-life',
  );

  // Future and urgent observations are excluded, declared.
  final SukoonLearnedVoiceWindowV36 excluded = learner.learn(
    observations: <SukoonVoiceReactionObservationV36>[
      obs(200, 480, SukoonVoiceDeferralReactionV36.accepted),
      obs(99, 480, SukoonVoiceDeferralReactionV36.accepted, urgent: true),
      obs(99, 480, SukoonVoiceDeferralReactionV36.accepted),
    ],
    todayDayIndex: 100,
  );
  expectEq(excluded.usedCount, 1, 'future+urgent excluded');
  expectEq(excluded.excludedCount, 2, 'exclusions counted');

  // No observations: default window, zero confidence, no move.
  final SukoonLearnedVoiceWindowV36 none = learner.learn(
    observations: const <SukoonVoiceReactionObservationV36>[],
    todayDayIndex: 100,
  );
  expectEq(none.confidencePermille, 0, 'no learning, no confidence');
  check(!none.isLearned, 'default window is not learned');
  final SukoonVoiceScheduleDecisionV36 untouched = learner.propose(
    desiredMinuteOfDay: 600,
    window: none,
    quietHours: const SukoonQuietHoursV36(
      startMinuteOfDay: 22 * 60,
      endMinuteOfDay: 7 * 60,
    ),
  );
  expectEq(untouched.minuteOfDay, 600, 'low confidence moves nothing');

  // Confident window clamps the desired minute into it.
  final SukoonVoiceScheduleDecisionV36 clamped = learner.propose(
    desiredMinuteOfDay: 600,
    window: accepted,
    quietHours: const SukoonQuietHoursV36(
      startMinuteOfDay: 22 * 60,
      endMinuteOfDay: 7 * 60,
    ),
  );
  expectEq(
    clamped.minuteOfDay,
    accepted.endMinuteOfDay,
    'desired clamped into learned window',
  );
  check(clamped.movedIntoLearnedWindow, 'move declared');

  // Quiet deferral to quiet end; skip past latest; urgent bypass.
  const SukoonQuietHoursV36 quietTill7 = SukoonQuietHoursV36(
    startMinuteOfDay: 22 * 60,
    endMinuteOfDay: 7 * 60,
  );
  final SukoonVoiceScheduleDecisionV36 deferred = learner.propose(
    desiredMinuteOfDay: 390,
    window: none,
    quietHours: quietTill7,
  );
  expectEq(
    deferred.disposition,
    SukoonVoiceScheduleDispositionV36.deferredByQuiet,
    'deferred by quiet',
  );
  expectEq(deferred.minuteOfDay, 420, 'deferred to quiet end 7:00');
  check(!deferred.quietViolated, 'deferral does not violate quiet');

  final SukoonVoiceScheduleDecisionV36 skipped = learner.propose(
    desiredMinuteOfDay: 480,
    window: none,
    quietHours: const SukoonQuietHoursV36(
      startMinuteOfDay: 22 * 60,
      endMinuteOfDay: 11 * 60 + 40,
    ),
  );
  expectEq(
    skipped.disposition,
    SukoonVoiceScheduleDispositionV36.skippedByQuiet,
    'skipped when quiet passes latest',
  );
  expectEq(skipped.minuteOfDay, null, 'skipped has no minute');

  final SukoonVoiceScheduleDecisionV36 urgent = learner.propose(
    desiredMinuteOfDay: 180,
    window: accepted,
    quietHours: quietTill7,
    urgent: true,
  );
  expectEq(
    urgent.disposition,
    SukoonVoiceScheduleDispositionV36.urgentImmediate,
    'urgent bypasses',
  );
  expectEq(urgent.minuteOfDay, 180, 'urgent speaks at once in quiet');
  check(urgent.quietViolated, 'urgent bypass declared');

  // Sweep: non-urgent voice NEVER lands inside quiet hours.
  for (int desired = 0; desired < 1440; desired += 7) {
    final SukoonVoiceScheduleDecisionV36 d = learner.propose(
      desiredMinuteOfDay: desired,
      window: accepted,
      quietHours: quietTill7,
    );
    check(!d.quietViolated, 'sweep quietViolated false at $desired');
    if (d.minuteOfDay != null) {
      check(
        !quietTill7.isQuietAt(d.minuteOfDay!),
        'sweep minute outside quiet at $desired -> ${d.minuteOfDay}',
      );
    }
  }

  // Window segments outside quiet.
  final List<SukoonMinuteSegmentV36> segments = accepted.segmentsOutsideQuiet(
    const SukoonQuietHoursV36(startMinuteOfDay: 22 * 60, endMinuteOfDay: 480),
  );
  check(segments.isNotEmpty, 'some window outside quiet');
  expectEq(segments.first.startMinuteOfDay, 480, 'segment starts at quiet end');

  // JSON round-trips.
  final SukoonVoiceReactionObservationV36 roundTrip =
      SukoonVoiceReactionObservationV36.fromJson(
        obs(5, 480, SukoonVoiceDeferralReactionV36.snoozed, delay: 45).toJson(),
      );
  expectEq(roundTrip.requestedDelayMinutes, 45, 'observation JSON round-trip');
  final SukoonQuietHoursV36 quietRoundTrip = SukoonQuietHoursV36.fromJson(
    quietTill7.toJson(),
  );
  check(quietRoundTrip.isQuietAt(180), 'quiet JSON round-trip');
  check(
    jsonEncode(accepted.toJson()).contains('confidencePermille'),
    'window JSON encodes',
  );
}

SukoonSingerInputV36 singerA() => const SukoonSingerInputV36(
  singerId: 'a-singer',
  labelAr: 'المغنية الأولى',
  lines: <SukoonSingerLineInputV36>[
    SukoonSingerLineInputV36(text: 'aa bb cc dd', startMs: 0, endMs: 4000),
    SukoonSingerLineInputV36(text: 'ee ff gg hh', startMs: 10000, endMs: 14000),
  ],
  pulses: <SukoonSingerPulseV36>[
    SukoonSingerPulseV36(atMs: 120),
    SukoonSingerPulseV36(atMs: 1120),
    SukoonSingerPulseV36(atMs: 2120),
    SukoonSingerPulseV36(atMs: 3120),
    SukoonSingerPulseV36(atMs: 10220),
    SukoonSingerPulseV36(atMs: 11240),
    SukoonSingerPulseV36(atMs: 12260),
    SukoonSingerPulseV36(atMs: 13280),
  ],
);

void testKaraoke() {
  const SukoonMultiSingerKaraokeAlignerV36 aligner =
      SukoonMultiSingerKaraokeAlignerV36();
  // Singer B pulses at the exact same milliseconds as A: the two
  // alignments must not steal each other's pulses.
  const SukoonSingerInputV36 singerB = SukoonSingerInputV36(
    singerId: 'b-singer',
    labelAr: 'المغني التاني',
    lines: <SukoonSingerLineInputV36>[
      SukoonSingerLineInputV36(text: 'ww xx yy zz', startMs: 0, endMs: 4000),
    ],
    pulses: <SukoonSingerPulseV36>[
      SukoonSingerPulseV36(atMs: 120),
      SukoonSingerPulseV36(atMs: 1120),
      SukoonSingerPulseV36(atMs: 2120),
      SukoonSingerPulseV36(atMs: 3120),
    ],
  );
  final SukoonMultiSingerKaraokeV36 result = aligner.align(
    titleAr: 'أغنية اختبار',
    singers: <SukoonSingerInputV36>[singerB, singerA()],
  );
  final SukoonSingerAlignmentReportV36 a = result.singerById('a-singer')!;
  final SukoonSingerAlignmentReportV36 b = result.singerById('b-singer')!;
  expectEq(a.matchedCount, 8, 'singer A all measured');
  expectEq(b.matchedCount, 4, 'singer B all measured despite same pulses');
  expectEq(a.offsetMs, 170, 'A offset is median delta');
  check(a.driftMeasured, 'A drift measured over wide span');
  check(a.driftPermille > 0, 'A drift positive (${a.driftPermille})');
  expectEq(a.driftMsPerMinute, a.driftPermille * 60, 'drift ms/min');
  check(!b.driftMeasured, 'B drift unmeasured on short span');
  check(
    a.confidencePermille > 0 && a.confidencePermille <= 1000,
    'A confidence permille in range',
  );
  for (final SukoonSingerAlignmentReportV36 r in result.singers) {
    for (int i = 1; i < r.words.length; i++) {
      check(
        r.words[i].startMs > r.words[i - 1].startMs,
        'monotonic starts for ${r.singerId}',
      );
      check(r.words[i - 1].endMs > r.words[i - 1].startMs, 'word span sane');
    }
  }

  // Missing pulse -> estimated word labelled as such.
  const SukoonSingerInputV36 missing = SukoonSingerInputV36(
    singerId: 'c-singer',
    labelAr: 'المغني التالت',
    lines: <SukoonSingerLineInputV36>[
      SukoonSingerLineInputV36(text: 'aa bb cc dd', startMs: 0, endMs: 4000),
    ],
    pulses: <SukoonSingerPulseV36>[
      SukoonSingerPulseV36(atMs: 100),
      SukoonSingerPulseV36(atMs: 2100),
      SukoonSingerPulseV36(atMs: 3100),
    ],
  );
  final SukoonSingerAlignmentReportV36 c = aligner
      .align(titleAr: 'x', singers: <SukoonSingerInputV36>[missing])
      .singers
      .single;
  expectEq(c.matchedCount, 3, 'three measured');
  expectEq(
    c.words[1].source,
    SukoonSingerWordSourceV36.estimatedOffsetDrift,
    'unmatched word estimated with offset',
  );
  expectEq(c.words[1].startMs, 1100, 'estimate = expected + offset');

  // Rejections: duplicate, outlier, outside, weak, extra.
  const SukoonMultiSingerKaraokeAlignerV36 strict =
      SukoonMultiSingerKaraokeAlignerV36(minStrengthPermille: 500);
  const SukoonSingerInputV36 messy = SukoonSingerInputV36(
    singerId: 'd-singer',
    labelAr: 'المغني الرابع',
    lines: <SukoonSingerLineInputV36>[
      SukoonSingerLineInputV36(text: 'aa bb', startMs: 0, endMs: 10000),
    ],
    pulses: <SukoonSingerPulseV36>[
      SukoonSingerPulseV36(atMs: 100, strengthPermille: 900),
      SukoonSingerPulseV36(atMs: 100, strengthPermille: 800),
      SukoonSingerPulseV36(atMs: 2500, strengthPermille: 900),
      SukoonSingerPulseV36(atMs: 5100, strengthPermille: 900),
      SukoonSingerPulseV36(atMs: 5200, strengthPermille: 100),
      SukoonSingerPulseV36(atMs: 20000, strengthPermille: 900),
    ],
  );
  final SukoonSingerAlignmentReportV36 d = strict
      .align(titleAr: 'x', singers: <SukoonSingerInputV36>[messy])
      .singers
      .single;
  final Set<SukoonRejectedPulseReasonV36> reasons = d.rejectedPulses
      .map((SukoonRejectedPulseV36 r) => r.reason)
      .toSet();
  check(
    reasons.contains(SukoonRejectedPulseReasonV36.duplicate),
    'dup rejected',
  );
  check(
    reasons.contains(SukoonRejectedPulseReasonV36.tooWeak),
    'weak rejected',
  );
  check(
    reasons.contains(SukoonRejectedPulseReasonV36.outsideLines),
    'outside rejected',
  );
  check(
    reasons.contains(SukoonRejectedPulseReasonV36.outlierFarFromWords),
    'outlier rejected',
  );
  expectEq(d.matchedCount, 2, 'messy singer still aligns its words');

  // Deterministic DAW exports, one track per singer, sorted ids.
  final SukoonMultiSingerKaraokeV36 again = aligner.align(
    titleAr: 'أغنية اختبار',
    singers: <SukoonSingerInputV36>[singerA(), singerB],
  );
  expectEq(
    result.exportDawJson(),
    again.exportDawJson(),
    'DAW JSON deterministic',
  );
  expectEq(
    result.exportDawText(),
    again.exportDawText(),
    'DAW text deterministic',
  );
  expectEq(
    result.exportReaperRpp(),
    again.exportReaperRpp(),
    'RPP deterministic regardless of input order',
  );
  final String text = result.exportDawText();
  check(
    text.indexOf('a-singer') < text.indexOf('b-singer'),
    'export tracks sorted by singer id',
  );
  expectEq('TRACK'.allMatches(text).length, 2, 'one marker track per singer');
  check(!result.exportReaperRpp().contains('ITEM'), 'no audio items in RPP');
  final Map<String, Object?> daw =
      jsonDecode(result.exportDawJson()) as Map<String, Object?>;
  expectEq((daw['tracks']! as List<Object?>).length, 2, 'DAW JSON tracks');
  check(
    jsonEncode(result.toJson()).contains('driftPermille'),
    'result JSON encodes',
  );

  expectThrows(
    () => aligner.align(
      titleAr: 'x',
      singers: <SukoonSingerInputV36>[singerA(), singerA()],
    ),
    'duplicate singer id throws',
  );
  expectThrows(
    () => aligner.align(titleAr: 'x', singers: const <SukoonSingerInputV36>[]),
    'no singers throws',
  );
}

SukoonConsentedDynamicPricingV36 pricingEngine() =>
    SukoonConsentedDynamicPricingV36(
      bounds: const SukoonDeclaredPriceBoundsV36(
        basePiastres: 10000,
        floorPiastres: 8000,
        ceilingPiastres: 12000,
      ),
      declaredAtMinute: 0,
    );

void testPricing() {
  final SukoonConsentedDynamicPricingV36 engine = pricingEngine();
  expectEq(engine.auditLog.length, 1, 'bounds declared is first audit entry');
  expectEq(
    engine.auditLog.first.kind,
    SukoonPricingAuditKindV36.boundsDeclared,
    'first entry declares bounds',
  );

  // Not asked: base price whatever the demand.
  final SukoonConsentedPriceQuoteV36 notAsked = engine.quote(
    memberId: 'm-not-asked',
    atMinute: 10,
    demandPermille: 1000,
    waitlistLength: 50,
  );
  expectEq(notAsked.pricePiastres, 10000, 'not-asked pays base');
  check(!notAsked.dynamicApplied, 'not-asked: no dynamic');
  expectEq(
    notAsked.consentState,
    SukoonPricingConsentStateV36.notAsked,
    'not-asked state',
  );

  // Granted: demand spike clamps at the declared cap, never above.
  engine.grant(memberId: 'm-granted', atMinute: 11);
  final SukoonConsentedPriceQuoteV36 capped = engine.quote(
    memberId: 'm-granted',
    atMinute: 12,
    demandPermille: 1000,
    waitlistLength: 50,
  );
  expectEq(capped.rawPiastres, 13500, 'raw above cap before clamp');
  expectEq(capped.pricePiastres, 12000, 'price clamped at declared cap');
  expectEq(
    capped.boundHit,
    SukoonPriceBoundHitV36.declaredCap,
    'cap hit declared',
  );
  check(capped.neverAboveCap && capped.withinBounds, 'cap checks pass');
  // Low demand moves down but not below the floor.
  final SukoonConsentedPriceQuoteV36 floored = engine.quote(
    memberId: 'm-granted',
    atMinute: 13,
    demandPermille: 0,
  );
  check(
    floored.pricePiastres! >= 8000,
    'price never below floor (${floored.pricePiastres})',
  );

  // Granted with a personal cap: the lower cap rules.
  engine.grant(memberId: 'm-capped', atMinute: 14, personalCapPiastres: 11000);
  final SukoonConsentedPriceQuoteV36 personal = engine.quote(
    memberId: 'm-capped',
    atMinute: 15,
    demandPermille: 1000,
    waitlistLength: 50,
  );
  expectEq(personal.pricePiastres, 11000, 'personal cap rules');
  expectEq(
    personal.boundHit,
    SukoonPriceBoundHitV36.personalCap,
    'personal cap hit declared',
  );

  // Personal cap below the floor: honest refusal, no price.
  engine.grant(memberId: 'm-low', atMinute: 16, personalCapPiastres: 7000);
  final SukoonConsentedPriceQuoteV36 refused = engine.quote(
    memberId: 'm-low',
    atMinute: 17,
    demandPermille: 900,
  );
  check(!refused.success, 'cap below floor refuses quote');
  expectEq(refused.pricePiastres, null, 'refused quote has no price');
  check(refused.neverAboveCap, 'refusal never above cap');

  // Declined / revoked / expired all pay base.
  engine.decline(memberId: 'm-declined', atMinute: 18);
  expectEq(
    engine
        .quote(memberId: 'm-declined', atMinute: 19, demandPermille: 1000)
        .pricePiastres,
    10000,
    'declined pays base',
  );
  engine.grant(memberId: 'm-revoked', atMinute: 20);
  check(
    engine.revoke(memberId: 'm-revoked', atMinute: 21).success,
    'revoke live consent succeeds',
  );
  expectEq(
    engine
        .quote(memberId: 'm-revoked', atMinute: 22, demandPermille: 1000)
        .pricePiastres,
    10000,
    'revoked pays base',
  );
  final SukoonConsentTransitionResultV36 badRevoke = engine.revoke(
    memberId: 'm-declined',
    atMinute: 23,
  );
  check(!badRevoke.success, 'revoking non-consent refused and logged');

  engine.grant(memberId: 'm-expiring', atMinute: 24, validUntilMinute: 100);
  final SukoonConsentedPriceQuoteV36 expiredQuote = engine.quote(
    memberId: 'm-expiring',
    atMinute: 100,
    demandPermille: 1000,
  );
  expectEq(
    expiredQuote.consentState,
    SukoonPricingConsentStateV36.expired,
    'expiry applied at quote time',
  );
  expectEq(expiredQuote.pricePiastres, 10000, 'expired pays base');
  expectEq(engine.expireSweep(atMinute: 100), 1, 'sweep materialises expiry');
  expectEq(engine.expireSweep(atMinute: 101), 0, 'second sweep expires none');

  // Sweep: price never exceeds cap / never below floor.
  final SukoonConsentedDynamicPricingV36 sweep = pricingEngine();
  sweep.grant(memberId: 's1', atMinute: 1);
  sweep.grant(memberId: 's2', atMinute: 1, personalCapPiastres: 10500);
  sweep.grant(memberId: 's3', atMinute: 1, personalCapPiastres: 20000);
  for (int demand = 0; demand <= 1000; demand += 37) {
    for (final String id in <String>['s1', 's2', 's3']) {
      final SukoonConsentedPriceQuoteV36 q = sweep.quote(
        memberId: id,
        atMinute: 2,
        demandPermille: demand,
        waitlistLength: demand ~/ 10,
      );
      check(q.neverAboveCap, 'sweep never above cap $id/$demand');
      check(q.neverAboveDeclaredCap, 'sweep never above declared cap');
      check(q.withinBounds, 'sweep within bounds');
    }
  }
  // Cap above declared ceiling: declared ceiling still rules.
  expectEq(
    sweep
        .quote(
          memberId: 's3',
          atMinute: 3,
          demandPermille: 1000,
          waitlistLength: 99,
        )
        .pricePiastres,
    12000,
    'declared cap beats higher personal cap',
  );

  // Coverage + quoteAll ordering.
  final SukoonConsentCoverageV36 coverage = sweep.coverage(atMinute: 5);
  expectEq(coverage.totalMembers, 3, 'coverage total');
  expectEq(coverage.dynamicAllowedCount, 3, 'coverage allowed');
  expectEq(coverage.dynamicAllowedPermille, 1000, 'coverage permille');
  final int auditBefore = sweep.auditLog.length;
  final List<SukoonConsentedPriceQuoteV36> all = sweep.quoteAll(
    memberIds: <String>['s3', 's1', 's2'],
    atMinute: 6,
    demandPermille: 800,
  );
  expectEq(all.first.memberId, 's1', 'quoteAll sorted by member id');
  expectEq(
    sweep.auditLog[auditBefore].memberId,
    's1',
    'audit order follows sorted ids',
  );
  expectThrows(
    () => sweep.quoteAll(
      memberIds: <String>['s1', 's1'],
      atMinute: 7,
      demandPermille: 500,
    ),
    'duplicate member in quoteAll throws',
  );

  // Audit exports deterministic for identical histories.
  SukoonConsentedDynamicPricingV36 buildHistory() {
    final SukoonConsentedDynamicPricingV36 e = pricingEngine();
    e.grant(memberId: 'a', atMinute: 1, personalCapPiastres: 11000);
    e.decline(memberId: 'b', atMinute: 2);
    e.quote(memberId: 'a', atMinute: 3, demandPermille: 950, waitlistLength: 9);
    e.quote(memberId: 'b', atMinute: 3, demandPermille: 950);
    e.revoke(memberId: 'a', atMinute: 4);
    e.quote(memberId: 'a', atMinute: 5, demandPermille: 950);
    return e;
  }

  final SukoonConsentedDynamicPricingV36 h1 = buildHistory();
  final SukoonConsentedDynamicPricingV36 h2 = buildHistory();
  expectEq(
    h1.exportAuditJson(),
    h2.exportAuditJson(),
    'audit JSON deterministic',
  );
  expectEq(
    h1.exportAuditText(),
    h2.exportAuditText(),
    'audit text deterministic',
  );
  for (int i = 0; i < h1.auditLog.length; i++) {
    expectEq(h1.auditLog[i].sequence, i + 1, 'audit sequence gapless');
  }
  final Map<String, Object?> auditDoc =
      jsonDecode(h1.exportAuditJson()) as Map<String, Object?>;
  expectEq(
    (auditDoc['entries']! as List<Object?>).length,
    h1.auditLog.length,
    'audit JSON entries match log',
  );
  check(
    h1.exportAuditText().contains('boundsDeclared'),
    'audit text names entry kinds',
  );

  // Invalid bounds throw in Arabic.
  expectThrows(
    () => SukoonConsentedDynamicPricingV36(
      bounds: const SukoonDeclaredPriceBoundsV36(
        basePiastres: 10000,
        floorPiastres: 8000,
        ceilingPiastres: 9000,
      ),
      declaredAtMinute: 0,
    ),
    'base above ceiling throws',
  );
}

void _runAll() {
  testVoiceLearning();
  testKaraoke();
  testPricing();
  // ignore: avoid_print
  print('v36 smart: all $_passed checks passed');
}

void main() {
  test('v36 smart harness', _runAll);
}
