// Sukoon UI v38 (smart) tests: morning island-vs-voice channel
// learning (14-day half-life decay, permille confidence, low
// data refused, quiet never voice, urgent always both), live
// karaoke role switching on the v37 distribution (boundary
// switching, declared mid-line splits, unavailable auto-
// reassign least-load, deterministic DAW role-track exports
// with labelled estimated timing), adaptive collective pricing
// (declared audience bands, monotonic bounded thresholds, v37
// consent semantics, cap never exceeded) and cross-event
// fairness comparison (gini/spread/consent, Arabic verdict, no
// member names in exports).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v36/sukoon_smart_v36.dart';
import 'package:sukoon_ui/src/sukoon/v37/sukoon_smart_v37.dart';
import 'package:sukoon_ui/src/sukoon/v38/sukoon_smart_v38.dart';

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

SukoonMorningChannelEventV38 ev(
  int day,
  SukoonMorningChannelEventKindV38 kind, {
  bool urgent = false,
}) => SukoonMorningChannelEventV38(
  dayIndex: day,
  minuteOfDay: 465,
  kind: kind,
  urgent: urgent,
);

const SukoonQuietHoursV36 quiet22to7 = SukoonQuietHoursV36(
  startMinuteOfDay: 22 * 60,
  endMinuteOfDay: 7 * 60,
);

void testMorning() {
  // Decay table: exact half-life, integer deterministic.
  expectEq(
    SukoonMorningChannelLearnerV38.decayWeightPermille(0),
    1000,
    'decay today',
  );
  expectEq(
    SukoonMorningChannelLearnerV38.decayWeightPermille(7),
    707,
    'decay week',
  );
  expectEq(
    SukoonMorningChannelLearnerV38.decayWeightPermille(14),
    500,
    'decay half-life',
  );
  expectEq(
    SukoonMorningChannelLearnerV38.decayWeightPermille(28),
    250,
    'decay month',
  );
  expectEq(
    SukoonMorningChannelLearnerV38.decayWeightPermille(42),
    125,
    'decay 42d',
  );
  int previous = 1001;
  for (int age = 0; age <= 140; age++) {
    final int w = SukoonMorningChannelLearnerV38.decayWeightPermille(age);
    check(w <= previous && w >= 0, 'decay monotonic at $age');
    previous = w;
  }
  expectThrows(
    () => SukoonMorningChannelLearnerV38.decayWeightPermille(-1),
    'negative age throws',
  );

  // Sample profile: exact figures.
  final SukoonMorningChannelProfileV38 sample =
      SukoonSmartSampleV38.morningProfile();
  expectEq(
    sample.preferredChannel,
    SukoonMorningChannelV38.island,
    'sample island',
  );
  expectEq(sample.islandScorePermille, 826, 'sample island score');
  expectEq(sample.voiceScorePermille, -761, 'sample voice score');
  expectEq(sample.confidencePermille, 869, 'sample confidence');
  expectEq(sample.eventCount, 13, 'sample events learned');
  expectEq(sample.urgentSetAsideCount, 1, 'urgent set aside declared');
  expectEq(sample.refusedLowData, false, 'sample not refused');
  check(
    sample.explanationAr.contains('نص عمر ١٤ يوم'),
    'explanation states half-life',
  );
  check(sample.summaryAr.contains('الجزيرة بس'), 'summary Arabic channel');

  // Deterministic regardless of input order.
  final SukoonMorningChannelProfileV38 reversed =
      const SukoonMorningChannelLearnerV38().learn(
        events: SukoonSmartSampleV38.morningEvents().reversed.toList(),
        todayDayIndex: SukoonSmartSampleV38.sampleTodayDayIndex,
      );
  expectEq(
    reversed.exportJson(),
    sample.exportJson(),
    'order-independent profile bytes',
  );

  // Voice-leaning, both-liked, both-disliked, tie.
  SukoonMorningChannelProfileV38 learn(List<SukoonMorningChannelEventV38> e) =>
      const SukoonMorningChannelLearnerV38().learn(
        events: e,
        todayDayIndex: 100,
      );
  final SukoonMorningChannelProfileV38 voiceLean = learn(
    <SukoonMorningChannelEventV38>[
      for (int d = 94; d < 100; d++)
        ev(d, SukoonMorningChannelEventKindV38.voiceHeard),
      for (int d = 94; d < 100; d++)
        ev(d, SukoonMorningChannelEventKindV38.islandDismissed),
    ],
  );
  expectEq(
    voiceLean.preferredChannel,
    SukoonMorningChannelV38.voice,
    'voice leaning',
  );
  final SukoonMorningChannelProfileV38 bothLiked = learn(
    <SukoonMorningChannelEventV38>[
      for (int d = 94; d < 100; d++)
        ev(d, SukoonMorningChannelEventKindV38.islandOpened),
      for (int d = 94; d < 100; d++)
        ev(d, SukoonMorningChannelEventKindV38.voiceHeard),
    ],
  );
  expectEq(
    bothLiked.preferredChannel,
    SukoonMorningChannelV38.both,
    'both liked -> both',
  );
  final SukoonMorningChannelProfileV38 bothDisliked = learn(
    <SukoonMorningChannelEventV38>[
      for (int d = 94; d < 100; d++)
        ev(d, SukoonMorningChannelEventKindV38.islandDismissed),
      for (int d = 94; d < 100; d++)
        ev(d, SukoonMorningChannelEventKindV38.voiceDismissed),
    ],
  );
  expectEq(
    bothDisliked.preferredChannel,
    SukoonMorningChannelV38.island,
    'both disliked -> quietest island',
  );
  check(
    bothDisliked.explanationAr.contains('الأهدى'),
    'both-disliked declared',
  );
  final SukoonMorningChannelProfileV38 tie = learn(
    <SukoonMorningChannelEventV38>[
      ev(99, SukoonMorningChannelEventKindV38.islandOpened),
      ev(98, SukoonMorningChannelEventKindV38.islandIgnored),
      ev(97, SukoonMorningChannelEventKindV38.islandIgnored),
      ev(99, SukoonMorningChannelEventKindV38.voiceHeard),
      ev(98, SukoonMorningChannelEventKindV38.voiceIgnored),
      ev(97, SukoonMorningChannelEventKindV38.voiceIgnored),
    ],
  );
  expectEq(tie.preferredChannel, SukoonMorningChannelV38.both, 'tie -> both');
  check(tie.explanationAr.contains('تعادل'), 'tie declared');

  // Low data refused whole, in all its forms.
  final SukoonMorningChannelProfileV38 thin = learn(
    <SukoonMorningChannelEventV38>[
      ev(99, SukoonMorningChannelEventKindV38.islandOpened),
      ev(99, SukoonMorningChannelEventKindV38.voiceDismissed),
    ],
  );
  check(
    thin.refusedLowData && thin.preferredChannel == null,
    'thin data refused',
  );
  final SukoonMorningChannelProfileV38 oneSided = learn(
    <SukoonMorningChannelEventV38>[
      for (int d = 90; d < 100; d++)
        ev(d, SukoonMorningChannelEventKindV38.islandOpened),
    ],
  );
  check(oneSided.refusedLowData, 'untried voice channel refused');
  final SukoonMorningChannelProfileV38 stale = learn(
    <SukoonMorningChannelEventV38>[
      for (int d = 0; d < 6; d++)
        ev(d, SukoonMorningChannelEventKindV38.islandOpened),
      for (int d = 0; d < 6; d++)
        ev(d, SukoonMorningChannelEventKindV38.voiceDismissed),
    ],
  );
  check(stale.refusedLowData, 'decayed-away evidence refused');
  final SukoonMorningChannelProfileV38 empty = learn(
    const <SukoonMorningChannelEventV38>[],
  );
  check(
    empty.refusedLowData && empty.confidencePermille == 0,
    'empty refused zero confidence',
  );

  // Refused fallback is declared, quiet still wins, urgent bypasses.
  final SukoonMorningChannelRecommendationV38 fallback = thin.recommendAt(
    minuteOfDay: 465,
    quietHours: quiet22to7,
  );
  expectEq(
    fallback.effectiveChannel,
    SukoonMorningChannelV38.both,
    'fallback both',
  );
  check(
    fallback.learnedChannel == null && fallback.refusedLowData,
    'fallback not dressed as learning',
  );
  check(fallback.explanationAr.contains('مش تعلم'), 'fallback declared');
  final SukoonMorningChannelRecommendationV38 fallbackQuiet = thin.recommendAt(
    minuteOfDay: 360,
    quietHours: quiet22to7,
  );
  expectEq(
    fallbackQuiet.effectiveChannel,
    SukoonMorningChannelV38.island,
    'fallback quiet island',
  );
  final SukoonMorningChannelRecommendationV38 urgentThin = thin.recommendAt(
    minuteOfDay: 360,
    quietHours: quiet22to7,
    urgent: true,
  );
  expectEq(
    urgentThin.effectiveChannel,
    SukoonMorningChannelV38.both,
    'urgent both despite refusal',
  );
  check(
    urgentThin.immediate && !urgentThin.quietViolated,
    'urgent immediate declared exception',
  );

  // Quiet hours never voice, however strong the voice learning.
  final SukoonMorningChannelRecommendationV38 quietVoice = voiceLean
      .recommendAt(minuteOfDay: 360, quietHours: quiet22to7);
  expectEq(
    quietVoice.learnedChannel,
    SukoonMorningChannelV38.voice,
    'learned voice kept visible',
  );
  expectEq(
    quietVoice.effectiveChannel,
    SukoonMorningChannelV38.island,
    'quiet forces island',
  );
  expectEq(
    quietVoice.voiceHeldUntilMinuteOfDay,
    420,
    'voice held to quiet end',
  );
  check(
    !quietVoice.quietViolated && !quietVoice.immediate,
    'quiet not violated',
  );
  expectEq(
    voiceLean
        .recommendAt(minuteOfDay: 420, quietHours: quiet22to7)
        .effectiveChannel,
    SukoonMorningChannelV38.voice,
    'quiet end minute speaks',
  );
  expectEq(
    voiceLean
        .recommendAt(minuteOfDay: 1319, quietHours: quiet22to7)
        .effectiveChannel,
    SukoonMorningChannelV38.voice,
    'before quiet speaks',
  );
  expectEq(
    voiceLean
        .recommendAt(minuteOfDay: 1320, quietHours: quiet22to7)
        .effectiveChannel,
    SukoonMorningChannelV38.island,
    'quiet start minute silent',
  );
  final SukoonMorningChannelRecommendationV38 urgentQuiet = voiceLean
      .recommendAt(minuteOfDay: 180, quietHours: quiet22to7, urgent: true);
  expectEq(
    urgentQuiet.effectiveChannel,
    SukoonMorningChannelV38.both,
    'urgent both in quiet',
  );
  check(urgentQuiet.immediate, 'urgent immediate in quiet');

  // Confidence grows with evidence and with margin; bounded permille.
  SukoonMorningChannelProfileV38 pattern(int days) =>
      learn(<SukoonMorningChannelEventV38>[
        for (int d = 100 - days; d < 100; d++)
          ev(d, SukoonMorningChannelEventKindV38.islandOpened),
        for (int d = 100 - days; d < 100; d++)
          ev(d, SukoonMorningChannelEventKindV38.voiceDismissed),
      ]);
  check(
    pattern(10).confidencePermille > pattern(3).confidencePermille,
    'more evidence more confidence',
  );
  check(
    voiceLean.confidencePermille > tie.confidencePermille,
    'bigger margin more confidence',
  );
  for (final SukoonMorningChannelProfileV38 p
      in <SukoonMorningChannelProfileV38>[
        sample,
        voiceLean,
        bothLiked,
        bothDisliked,
        tie,
        thin,
        stale,
      ]) {
    check(
      p.confidencePermille >= 0 && p.confidencePermille <= 1000,
      'confidence permille bounds',
    );
    check(
      p.islandScorePermille >= -1000 && p.islandScorePermille <= 1000,
      'score bounds',
    );
  }

  // Urgent events never teach; future events throw.
  final SukoonMorningChannelProfileV38 urgentNoise = learn(
    <SukoonMorningChannelEventV38>[
      ...SukoonSmartSampleV38.morningEvents().map(
        (SukoonMorningChannelEventV38 e) => SukoonMorningChannelEventV38(
          dayIndex: e.dayIndex - 100,
          minuteOfDay: e.minuteOfDay,
          kind: e.kind,
          urgent: e.urgent,
        ),
      ),
      for (int d = 90; d < 100; d++)
        ev(d, SukoonMorningChannelEventKindV38.voiceHeard, urgent: true),
    ],
  );
  expectEq(
    urgentNoise.preferredChannel,
    SukoonMorningChannelV38.island,
    'urgent noise does not sway',
  );
  expectEq(urgentNoise.urgentSetAsideCount, 11, 'all urgent set aside');
  expectThrows(
    () => learn(<SukoonMorningChannelEventV38>[
      ev(101, SukoonMorningChannelEventKindV38.islandOpened),
    ]),
    'future event throws',
  );

  // Contributions carry the decay; JSON round-trips.
  for (final SukoonMorningChannelContributionV38 c in sample.contributions) {
    expectEq(
      c.weightPermille,
      SukoonMorningChannelLearnerV38.decayWeightPermille(c.ageDays),
      'contribution weight is decay',
    );
  }
  final SukoonMorningChannelEventV38 roundTrip =
      SukoonMorningChannelEventV38.fromJson(
        jsonDecode(
          jsonEncode(
            ev(99, SukoonMorningChannelEventKindV38.voiceHeard).toJson(),
          ),
        ) as Map<String, Object?>,
      );
  expectEq(
    roundTrip.kind,
    SukoonMorningChannelEventKindV38.voiceHeard,
    'event json roundtrip',
  );
  final Map<String, Object?> profileJson =
      jsonDecode(sample.exportJson()) as Map<String, Object?>;
  expectEq(profileJson['preferredChannel'], 'island', 'profile json channel');
  expectEq(profileJson['halfLifeDays'], 14, 'profile json half-life');
  final Map<String, Object?> recJson =
      jsonDecode(quietVoice.exportJson()) as Map<String, Object?>;
  expectEq(recJson['effectiveChannel'], 'island', 'recommendation json');
  expectEq(recJson['quietViolated'], false, 'recommendation json quiet');
}

SukoonLiveKaraokeSessionV38 freshSession({bool midLine = false}) =>
    SukoonLiveKaraokeSessionV38(
      distribution: SukoonSmartSampleV38.karaokeDistribution(),
      allowMidLineSwitch: midLine,
    );

void testKaraoke() {
  final SukoonLiveKaraokeSessionV38 base = freshSession();
  expectEq(base.assignments.length, 8, 'eight lines');
  check(
    base.assignments.every(
      (SukoonGroupLineAssignmentV37 a) =>
          a.roleOf('karim') == SukoonKaraokeRoleV37.rest,
    ),
    'unavailable karim never assigned',
  );
  expectEq(base.assignments[0].leadSingerId, 'sara', 'base lead line1');
  expectEq(base.lineOrderAtMs(9000), 2, 'line order at ms');
  expectEq(base.lineOrderAtMs(3800), null, 'gap has no line');

  // Mid-line switch defers to the next boundary, declared.
  final SukoonLiveKaraokeSessionV38 s1 = freshSession();
  final SukoonLiveSwitchResultV38 deferred = s1.switchRole(
    singerId: 'omar',
    toRole: SukoonKaraokeRoleV37.lead,
    atMs: 9000,
  );
  check(deferred.success && deferred.deferredToBoundary, 'mid-line deferred');
  expectEq(deferred.effectiveLineIndex, 3, 'effective next line');
  expectEq(deferred.effectiveAtMs, 12000, 'effective at boundary ms');
  expectEq(s1.assignments[2].leadSingerId, 'laila', 'current line untouched');
  expectEq(s1.assignments[3].leadSingerId, 'omar', 'next line switched');
  expectEq(s1.assignments[7].leadSingerId, 'omar', 'switch persists to end');
  check(deferred.explanationAr.contains('استنى حد السطر'), 'deferral declared');

  // Exact boundary and gap requests.
  final SukoonLiveKaraokeSessionV38 s2 = freshSession();
  final SukoonLiveSwitchResultV38 boundary = s2.switchRole(
    singerId: 'nour',
    toRole: SukoonKaraokeRoleV37.lead,
    atMs: 8000,
  );
  check(
    boundary.success && !boundary.deferredToBoundary,
    'boundary applies now',
  );
  expectEq(s2.assignments[2].leadSingerId, 'nour', 'boundary line switched');
  final SukoonLiveKaraokeSessionV38 s3 = freshSession();
  final SukoonLiveSwitchResultV38 gap = s3.switchRole(
    singerId: 'nour',
    toRole: SukoonKaraokeRoleV37.lead,
    atMs: 3800,
  );
  check(gap.success && gap.deferredToBoundary, 'gap waits for next line');
  expectEq(gap.effectiveLineIndex, 1, 'gap effective line2');

  // Switch back: latest lead switch holds, previous demoted.
  final SukoonLiveSwitchResultV38 back = s1.switchRole(
    singerId: 'laila',
    toRole: SukoonKaraokeRoleV37.lead,
    atMs: 13000,
  );
  check(back.success, 'switch back succeeds');
  expectEq(s1.assignments[3].leadSingerId, 'omar', 'line4 still omar');
  expectEq(
    s1.assignments[4].leadSingerId,
    'laila',
    'laila leads from boundary',
  );
  check(
    s1.assignments[4].roleOf('omar') != SukoonKaraokeRoleV37.lead,
    'omar demoted',
  );

  // Rest switch vacates lead; least-load replacement, logged.
  final SukoonLiveKaraokeSessionV38 s4 = freshSession();
  final SukoonLiveSwitchResultV38 rest = s4.switchRole(
    singerId: 'sara',
    toRole: SukoonKaraokeRoleV37.rest,
    atMs: 0,
  );
  check(rest.success, 'rest switch succeeds');
  check(
    s4.assignments.every(
      (SukoonGroupLineAssignmentV37 a) =>
          a.roleOf('sara') == SukoonKaraokeRoleV37.rest,
    ),
    'sara rests everywhere after',
  );
  check(rest.replacementSingerIds.isNotEmpty, 'rest replacement declared');
  check(s4.autoReassignCount > 0, 'rest auto-reassign logged');

  // Unavailable lead auto-reassigns by least load, rotating.
  final SukoonLiveKaraokeSessionV38 s5 = freshSession();
  final SukoonLiveSwitchResultV38 gone = s5.markUnavailable(
    singerId: 'sara',
    atMs: 0,
  );
  check(gone.success, 'mark unavailable succeeds');
  check(
    s5.assignments.every(
      (SukoonGroupLineAssignmentV37 a) =>
          a.leadSingerId != 'sara' && a.harmonySingerId != 'sara',
    ),
    'unavailable never assigned',
  );
  expectEq(
    s5.assignments[0].leadSingerId,
    'omar',
    'least load first replacement',
  );
  check(
    gone.replacementSingerIds.length >= 2,
    'replacements rotate, not dumped on one singer: ${gone.replacementSingerIds}',
  );
  check(
    s5.switchLog.any(
      (SukoonLiveSwitchLogEntryV38 e) =>
          e.kind == SukoonLiveSwitchKindV38.autoReassign &&
          e.affectedLineIndexes.isNotEmpty,
    ),
    'auto-reassign log lists lines',
  );

  // Unavailable mid-line: current line finishes as planned.
  final SukoonLiveKaraokeSessionV38 s6 = freshSession();
  final String leadBefore = s6.assignments[0].leadSingerId;
  final SukoonLiveSwitchResultV38 goneMid = s6.markUnavailable(
    singerId: 'sara',
    atMs: 1000,
  );
  check(goneMid.deferredToBoundary, 'unavailable deferred to boundary');
  expectEq(
    s6.assignments[0].leadSingerId,
    leadBefore,
    'current line untouched',
  );

  // Return restores base roles from the boundary; past stands.
  final SukoonLiveSwitchResultV38 returned = s5.markAvailable(
    singerId: 'sara',
    atMs: 9000,
  );
  check(returned.success, 'mark available succeeds');
  expectEq(s5.assignments[0].leadSingerId, 'omar', 'past reassignment stands');
  expectEq(s5.assignments[4].leadSingerId, 'sara', 'base lead restored later');

  // Refusals: unknown, unison target, no-op, unavailable lead,
  // out-of-order, past the end, mid last line. All logged.
  final SukoonLiveKaraokeSessionV38 s7 = freshSession();
  check(
    !s7
        .switchRole(
          singerId: 'ghost',
          toRole: SukoonKaraokeRoleV37.lead,
          atMs: 0,
        )
        .success,
    'unknown refused',
  );
  check(
    !s7
        .switchRole(
          singerId: 'omar',
          toRole: SukoonKaraokeRoleV37.unison,
          atMs: 0,
        )
        .success,
    'unison target refused',
  );
  check(
    !s7
        .switchRole(
          singerId: 'karim',
          toRole: SukoonKaraokeRoleV37.lead,
          atMs: 0,
        )
        .success,
    'unavailable lead refused',
  );
  check(
    s7
        .switchRole(
          singerId: 'omar',
          toRole: SukoonKaraokeRoleV37.lead,
          atMs: 9000,
        )
        .success,
    'lead switch ok',
  );
  check(
    !s7
        .switchRole(
          singerId: 'omar',
          toRole: SukoonKaraokeRoleV37.lead,
          atMs: 10000,
        )
        .success,
    'no-op refused',
  );
  check(
    !s7
        .switchRole(
          singerId: 'nour',
          toRole: SukoonKaraokeRoleV37.lead,
          atMs: 5000,
        )
        .success,
    'out-of-order refused',
  );
  check(
    !s7
        .switchRole(
          singerId: 'nour',
          toRole: SukoonKaraokeRoleV37.lead,
          atMs: 999999,
        )
        .success,
    'past end refused',
  );
  final SukoonLiveKaraokeSessionV38 s8 = freshSession();
  check(
    !s8
        .switchRole(
          singerId: 'nour',
          toRole: SukoonKaraokeRoleV37.lead,
          atMs: 29000,
        )
        .success,
    'mid last line no boundary refused',
  );
  check(
    s7.switchLog
            .where(
              (SukoonLiveSwitchLogEntryV38 e) =>
                  e.kind == SukoonLiveSwitchKindV38.refused,
            )
            .length >=
        5,
    'refusals logged',
  );
  for (int i = 0; i < s7.switchLog.length; i++) {
    expectEq(s7.switchLog[i].sequence, i + 1, 'log gapless');
  }

  // Last singer standing cannot rest or vanish.
  final SukoonGroupKaraokeDistributionV37 solo =
      const SukoonGroupKaraokeRoleDistributorV37().distribute(
        titleAr: 'منفرد',
        lines: const <SukoonGroupLineInputV37>[
          SukoonGroupLineInputV37(
            lineIndex: 0,
            text: 'سطر واحد بس',
            startMs: 0,
            endMs: 3000,
          ),
          SukoonGroupLineInputV37(
            lineIndex: 1,
            text: 'سطر تاني بس',
            startMs: 4000,
            endMs: 7000,
          ),
        ],
        singers: const <SukoonGroupSingerV37>[
          SukoonGroupSingerV37(singerId: 'solo', labelAr: 'منفرد'),
        ],
        alignment: const SukoonMultiSingerKaraokeV36(
          titleAr: 'منفرد',
          singers: <SukoonSingerAlignmentReportV36>[],
          explanationAr: 'عينة',
        ),
      );
  final SukoonLiveKaraokeSessionV38 soloSession = SukoonLiveKaraokeSessionV38(
    distribution: solo,
  );
  check(
    !soloSession.markUnavailable(singerId: 'solo', atMs: 0).success,
    'last singer unavailable refused',
  );
  check(
    !soloSession
        .switchRole(
          singerId: 'solo',
          toRole: SukoonKaraokeRoleV37.rest,
          atMs: 0,
        )
        .success,
    'last singer rest refused',
  );

  // Declared mid-line switching splits the line and labels it.
  final SukoonLiveKaraokeSessionV38 s9 = freshSession(midLine: true);
  final SukoonLiveSwitchResultV38 split = s9.switchRole(
    singerId: 'omar',
    toRole: SukoonKaraokeRoleV37.lead,
    atMs: 9000,
  );
  check(
    split.success && split.midLineDeclared && !split.deferredToBoundary,
    'declared mid-line split',
  );
  expectEq(split.effectiveLineIndex, 2, 'split effective same line');
  expectEq(s9.assignments[2].leadSingerId, 'omar', 'split line new lead');
  final List<SukoonRoleSegmentV38> line2 = s9
      .roleSegments()
      .where(
        (SukoonRoleSegmentV38 seg) =>
            seg.lineIndex == 2 && seg.role == SukoonKaraokeRoleV37.lead,
      )
      .toList();
  check(line2.length == 2, 'split produces two lead segments: $line2');
  check(
    line2.any(
      (SukoonRoleSegmentV38 seg) =>
          seg.singerId == 'laila' && seg.endMs == 9000,
    ),
    'old lead segment ends at split',
  );
  check(
    line2.any(
      (SukoonRoleSegmentV38 seg) =>
          seg.singerId == 'omar' && seg.startMs == 9000,
    ),
    'new lead segment starts at split',
  );
  check(
    line2.every((SukoonRoleSegmentV38 seg) => !seg.timingMeasured),
    'split timing never measured',
  );
  check(
    line2.first.timingSourceAr.contains('معلنة'),
    'split timing labelled declared',
  );

  // Exports deterministic byte-for-byte; estimated labelled.
  SukoonLiveKaraokeSessionV38 scripted() {
    final SukoonLiveKaraokeSessionV38 session = freshSession();
    session.switchRole(
      singerId: 'omar',
      toRole: SukoonKaraokeRoleV37.lead,
      atMs: 9000,
    );
    session.markUnavailable(singerId: 'sara', atMs: 17000);
    session.switchRole(
      singerId: 'nour',
      toRole: SukoonKaraokeRoleV37.lead,
      atMs: 21000,
    );
    return session;
  }

  final SukoonLiveKaraokeSessionV38 a = scripted();
  final SukoonLiveKaraokeSessionV38 b = scripted();
  expectEq(a.exportDawJson(), b.exportDawJson(), 'daw json byte-for-byte');
  expectEq(a.exportReaperRpp(), b.exportReaperRpp(), 'rpp byte-for-byte');
  expectEq(a.exportText(), b.exportText(), 'text byte-for-byte');
  expectEq(a.exportJson(), b.exportJson(), 'session json byte-for-byte');
  expectEq(a.exportDawJson(), a.exportDawJson(), 'export twice identical');
  final String rpp = a.exportReaperRpp();
  check(
    rpp.contains('<TRACK') && rpp.contains('MARKER'),
    'rpp tracks and markers',
  );
  check(!rpp.contains('ITEM'), 'rpp no audio items');
  check(rpp.contains('[estimated]'), 'rpp estimated labelled');
  final Map<String, Object?> daw =
      jsonDecode(a.exportDawJson()) as Map<String, Object?>;
  final List<Object?> tracks = daw['tracks']! as List<Object?>;
  final List<String> trackIds = <String>[
    for (final Object? t in tracks)
      (t! as Map<String, Object?>)['singerId']! as String,
  ];
  final List<String> sortedIds = List<String>.of(trackIds)..sort();
  expectEq(trackIds.join(','), sortedIds.join(','), 'daw tracks sorted by id');
  final List<SukoonRoleSegmentV38> segments = a.roleSegments();
  check(
    segments.any(
      (SukoonRoleSegmentV38 seg) =>
          seg.singerId == 'sara' && seg.timingMeasured,
    ),
    'sara measured segment',
  );
  check(
    segments
        .where((SukoonRoleSegmentV38 seg) => seg.singerId == 'omar')
        .every((SukoonRoleSegmentV38 seg) => !seg.timingMeasured),
    'omar estimated segments labelled',
  );
  check(
    a.roleSegments(includeRestSegments: true).length > segments.length,
    'rest segments on request',
  );
  check(
    a
        .roleSegments(includeRestSegments: true)
        .any(
          (SukoonRoleSegmentV38 seg) =>
              seg.singerId == 'karim' && seg.role == SukoonKaraokeRoleV37.rest,
        ),
    'karim rest segments exported on request',
  );
  check(a.exportText().contains('LOG '), 'text export has log');
  check(a.summaryAr.contains('جلسة كاريوكي حية'), 'summary Arabic');
  final int shareSum = a.loads.fold(
    0,
    (int sum, SukoonSingerRoleLoadV37 l) => sum + l.leadSharePermille,
  );
  check(
    shareSum > 990 && shareSum <= 1000,
    'lead shares sum to permille: $shareSum',
  );
}

List<String> roster(String prefix, int count) => <String>[
  for (int i = 1; i <= count; i++) '$prefix-${i.toString().padLeft(3, '0')}',
];

SukoonAdaptiveCollectivePricingV38 pricingFor(
  List<String> members, {
  SukoonAdaptiveThresholdScheduleV38? schedule,
}) => SukoonAdaptiveCollectivePricingV38(
  bounds: SukoonSmartSampleV38.sampleBounds(),
  rosterMemberIds: members,
  schedule: schedule ?? SukoonAdaptiveThresholdScheduleV38.standard(),
  declaredAtMinute: 0,
);

void testPricing() {
  final SukoonAdaptiveThresholdScheduleV38 standard =
      SukoonAdaptiveThresholdScheduleV38.standard();
  // Declared bands at their boundaries.
  expectEq(standard.thresholdFor(1), 800, 'band small start');
  expectEq(standard.thresholdFor(20), 800, 'band small end');
  expectEq(standard.thresholdFor(21), 700, 'band medium start');
  expectEq(standard.thresholdFor(100), 700, 'band medium end');
  expectEq(standard.thresholdFor(101), 600, 'band theatre start');
  expectEq(standard.thresholdFor(500), 600, 'band theatre end');
  expectEq(standard.thresholdFor(501), 550, 'band large start');
  expectEq(standard.thresholdFor(2000), 550, 'band large end');
  expectEq(standard.thresholdFor(2001), 500, 'band stadium');
  expectEq(standard.thresholdFor(100000), 500, 'band stadium huge');
  expectEq(standard.requiredConsentingFor(12), 10, 'required small');
  expectEq(standard.requiredConsentingFor(21), 15, 'required medium ceil');
  expectEq(standard.requiredConsentingFor(200), 120, 'required theatre');
  expectEq(standard.requiredConsentingFor(2001), 1001, 'required stadium ceil');
  check(standard.isMonotonicNonIncreasing, 'standard monotonic');
  int previous = 1001;
  for (int size = 1; size <= 3000; size++) {
    final int t = standard.thresholdFor(size);
    check(t <= previous, 'threshold monotonic at $size');
    check(t >= 500 && t <= 800, 'threshold in bounds at $size');
    previous = t;
  }
  expectThrows(() => standard.thresholdFor(0), 'zero audience throws');

  // Invalid schedules refuse whole.
  SukoonAudienceBandV38 band(int min, int? max, int thr) =>
      SukoonAudienceBandV38(
        minAudience: min,
        maxAudience: max,
        thresholdPermille: thr,
        labelAr: 'شريحة $min',
      );
  expectThrows(
    () => SukoonAdaptiveThresholdScheduleV38(
      bands: <SukoonAudienceBandV38>[band(1, 20, 600), band(21, null, 700)],
    ),
    'rising threshold throws',
  );
  expectThrows(
    () => SukoonAdaptiveThresholdScheduleV38(
      bands: <SukoonAudienceBandV38>[band(1, 20, 800), band(22, null, 700)],
    ),
    'gap throws',
  );
  expectThrows(
    () => SukoonAdaptiveThresholdScheduleV38(
      bands: <SukoonAudienceBandV38>[band(1, 20, 800), band(20, null, 700)],
    ),
    'overlap throws',
  );
  expectThrows(
    () => SukoonAdaptiveThresholdScheduleV38(
      bands: <SukoonAudienceBandV38>[band(1, null, 990)],
    ),
    'above bounds throws',
  );
  expectThrows(
    () => SukoonAdaptiveThresholdScheduleV38(
      bands: <SukoonAudienceBandV38>[band(1, 20, 800), band(21, 100, 700)],
    ),
    'closed last band throws',
  );
  expectThrows(
    () => SukoonAdaptiveThresholdScheduleV38(
      bands: <SukoonAudienceBandV38>[band(2, null, 800)],
    ),
    'first band not 1 throws',
  );
  expectThrows(
    () => SukoonAdaptiveThresholdScheduleV38(
      bands: <SukoonAudienceBandV38>[band(1, null, 800), band(21, null, 700)],
    ),
    'open band not last throws',
  );
  expectThrows(
    () => SukoonAdaptiveThresholdScheduleV38(
      bands: const <SukoonAudienceBandV38>[],
    ),
    'empty bands throws',
  );
  expectThrows(
    () => SukoonAdaptiveThresholdScheduleV38(
      bands: <SukoonAudienceBandV38>[band(1, null, 800)],
      minThresholdPermille: 900,
      maxThresholdPermille: 800,
    ),
    'inverted bounds throw',
  );

  // v37 semantics under the adapted threshold: before it all
  // base, after it only consenters move, clamp last.
  final List<String> small = roster('m', 12);
  final SukoonAdaptiveCollectivePricingV38 pricing = pricingFor(small);
  expectEq(pricing.thresholdPermille, 800, 'small threshold adapted');
  expectEq(pricing.requiredConsentingCount, 10, 'small required');
  for (int i = 0; i < 9; i++) {
    pricing.grant(memberId: small[i], atMinute: 10 + i);
  }
  check(!pricing.gateAt(50).active, 'gate closed at 9/12');
  final SukoonCollectivePriceQuoteV37 before = pricing.quote(
    memberId: small[0],
    atMinute: 50,
    demandPermille: 1000,
    waitlistLength: 100,
  );
  expectEq(before.pricePiastres, 10000, 'before threshold consenter pays base');
  check(!before.dynamicApplied, 'before threshold no dynamic');
  pricing.grant(memberId: small[9], atMinute: 60);
  check(pricing.gateAt(61).active, 'gate opens at 10/12');
  final SukoonCollectivePriceQuoteV37 after = pricing.quote(
    memberId: small[0],
    atMinute: 61,
    demandPermille: 900,
    waitlistLength: 5,
  );
  expectEq(after.pricePiastres, 12300, 'after threshold consenter moves');
  check(after.dynamicApplied, 'after threshold dynamic applied');
  final SukoonCollectivePriceQuoteV37 outsider = pricing.quote(
    memberId: small[11],
    atMinute: 61,
    demandPermille: 1000,
    waitlistLength: 100,
  );
  expectEq(outsider.pricePiastres, 10000, 'non-consenter stays base');
  pricing.decline(memberId: small[10], atMinute: 62);
  expectEq(
    pricing
        .quote(memberId: small[10], atMinute: 63, demandPermille: 1000)
        .pricePiastres,
    10000,
    'declined stays base',
  );

  // Cap never exceeded: extreme sweep, personal cap included.
  pricing.grant(memberId: small[11], atMinute: 64, personalCapPiastres: 11000);
  for (final int demand in <int>[-500, 0, 250, 500, 750, 1000, 5000]) {
    for (final int waitlist in <int>[0, 20, 10000]) {
      for (final String member in <String>[small[0], small[11]]) {
        final SukoonCollectivePriceQuoteV37 q = pricing.quote(
          memberId: member,
          atMinute: 70,
          demandPermille: demand,
          waitlistLength: waitlist,
        );
        check(q.pricePiastres != null, 'sweep priced');
        check(q.pricePiastres! <= 13000, 'sweep never above declared cap');
        check(q.pricePiastres! >= 8000, 'sweep never below floor');
        check(q.neverAboveCap && q.withinBounds, 'sweep bound facts');
        if (member == small[11]) {
          check(q.pricePiastres! <= 11000, 'sweep never above personal cap');
        }
      }
    }
  }
  final SukoonCollectivePriceQuoteV37 capped = pricing.quote(
    memberId: small[0],
    atMinute: 71,
    demandPermille: 1000,
    waitlistLength: 10000,
  );
  expectEq(capped.pricePiastres, 13000, 'clamp last lands on cap');
  expectEq(
    capped.boundHit,
    SukoonPriceBoundHitV36.declaredCap,
    'cap hit declared',
  );

  // Growing the audience lowers the threshold; consent carries.
  final List<String> room20 = roster('r', 20);
  final SukoonAdaptiveCollectivePricingV38 growing = pricingFor(room20);
  for (int i = 0; i < 16; i++) {
    growing.grant(memberId: room20[i], atMinute: 10 + i);
  }
  check(growing.gateAt(50).active, 'small room gate active 16/20');
  final SukoonAudienceAdaptationV38 grew = growing.adaptAudience(
    newRosterMemberIds: <String>[...room20, ...roster('x', 100)],
    atMinute: 60,
    reasonAr: 'القاعة كبرت',
  );
  expectEq(grew.oldThresholdPermille, 800, 'grow old threshold');
  expectEq(grew.newThresholdPermille, 600, 'grow new threshold');
  expectEq(grew.requiredConsentingCount, 72, 'grow required');
  expectEq(grew.carriedConsentCount, 16, 'grow consent carried');
  expectEq(grew.addedMemberIds.length, 100, 'grow added declared');
  check(
    grew.thresholdFell && !grew.gateActiveAfter,
    'grow gate closes until consent catches up',
  );
  expectEq(
    growing
        .quote(memberId: room20[0], atMinute: 61, demandPermille: 1000)
        .pricePiastres,
    10000,
    'after grow consenter back to base until threshold',
  );
  for (int i = 0; i < 56; i++) {
    growing.grant(memberId: roster('x', 100)[i], atMinute: 70 + i);
  }
  check(growing.gateAt(200).active, 'gate reopens at 72/120');
  check(
    growing
        .quote(
          memberId: room20[0],
          atMinute: 201,
          demandPermille: 900,
          waitlistLength: 5,
        )
        .dynamicApplied,
    'dynamic after regrowth consent',
  );

  // Shrinking raises the threshold and can switch dynamic off;
  // past quotes stand.
  final List<String> hall100 = roster('h', 100);
  final SukoonAdaptiveCollectivePricingV38 shrinking = pricingFor(hall100);
  expectEq(shrinking.thresholdPermille, 700, 'hall threshold');
  for (int i = 10; i < 80; i++) {
    shrinking.grant(memberId: hall100[i], atMinute: 10 + i);
  }
  check(shrinking.gateAt(200).active, 'hall gate active 70/100');
  final SukoonCollectivePriceQuoteV37 pastQuote = shrinking.quote(
    memberId: hall100[15],
    atMinute: 200,
    demandPermille: 900,
    waitlistLength: 5,
  );
  expectEq(pastQuote.pricePiastres, 12300, 'past quote dynamic');
  final SukoonAudienceAdaptationV38 shrank = shrinking.adaptAudience(
    newRosterMemberIds: hall100.sublist(0, 20),
    atMinute: 210,
  );
  expectEq(shrank.newThresholdPermille, 800, 'shrink threshold rises');
  expectEq(shrank.carriedConsentCount, 10, 'shrink carried consenters');
  expectEq(shrank.droppedMemberIds.length, 80, 'shrink dropped declared');
  check(shrank.thresholdRose && !shrank.gateActiveAfter, 'shrink gate closes');
  expectEq(pastQuote.pricePiastres, 12300, 'past quote never rewritten');
  expectEq(
    shrinking
        .quote(memberId: hall100[15], atMinute: 211, demandPermille: 1000)
        .pricePiastres,
    10000,
    'after shrink everyone base again',
  );

  // Personal caps, declines, expiries carry; revoked resets.
  final List<String> carry20 = roster('c', 20);
  final SukoonAdaptiveCollectivePricingV38 carry = pricingFor(carry20);
  carry.grant(memberId: carry20[0], atMinute: 1, personalCapPiastres: 11000);
  carry.decline(memberId: carry20[1], atMinute: 2);
  carry.grant(memberId: carry20[2], atMinute: 3);
  carry.revoke(memberId: carry20[2], atMinute: 4);
  carry.grant(memberId: carry20[3], atMinute: 5, validUntilMinute: 50);
  final SukoonAudienceAdaptationV38 carried = carry.adaptAudience(
    newRosterMemberIds: <String>[...carry20, ...roster('y', 10)],
    atMinute: 40,
  );
  expectEq(carried.carriedConsentCount, 2, 'carried live consents');
  expectEq(carried.carriedDeclinedCount, 1, 'carried decline');
  expectEq(carried.resetToNotAskedCount, 1, 'revoked reset declared');
  expectEq(
    carry.recordFor(carry20[0]).personalCapPiastres,
    11000,
    'personal cap carried',
  );
  expectEq(
    carry.recordFor(carry20[1]).state,
    SukoonPricingConsentStateV36.declined,
    'decline carried',
  );
  expectEq(
    carry.recordFor(carry20[2]).state,
    SukoonPricingConsentStateV36.notAsked,
    'revoked restarted not-asked',
  );
  expectEq(carry.recordFor(carry20[3]).validUntilMinute, 50, 'expiry carried');
  expectEq(carry.generationCount, 2, 'two generations kept');

  // Invalid adaptation changes nothing.
  final int audienceBefore = carry.audienceSize;
  final int thresholdBefore = carry.thresholdPermille;
  expectThrows(
    () =>
        carry.adaptAudience(newRosterMemberIds: const <String>[], atMinute: 41),
    'empty roster adaptation throws',
  );
  expectThrows(
    () => carry.adaptAudience(
      newRosterMemberIds: const <String>['dup', 'dup'],
      atMinute: 41,
    ),
    'duplicate roster adaptation throws',
  );
  expectEq(
    carry.audienceSize,
    audienceBefore,
    'failed adaptation audience unchanged',
  );
  expectEq(
    carry.thresholdPermille,
    thresholdBefore,
    'failed adaptation threshold unchanged',
  );
  expectEq(carry.generationCount, 2, 'failed adaptation no new generation');

  // Audit exports deterministic and complete.
  SukoonAdaptiveCollectivePricingV38 scriptedPricing() {
    final SukoonAdaptiveCollectivePricingV38 p = pricingFor(roster('s', 20));
    for (int i = 0; i < 16; i++) {
      p.grant(memberId: roster('s', 20)[i], atMinute: 10 + i);
    }
    p.quote(memberId: roster('s', 20)[0], atMinute: 50, demandPermille: 900);
    p.adaptAudience(
      newRosterMemberIds: <String>[...roster('s', 20), ...roster('t', 100)],
      atMinute: 60,
    );
    return p;
  }

  final SukoonAdaptiveCollectivePricingV38 pa = scriptedPricing();
  final SukoonAdaptiveCollectivePricingV38 pb = scriptedPricing();
  expectEq(
    pa.exportAuditJson(),
    pb.exportAuditJson(),
    'audit json byte-for-byte',
  );
  expectEq(
    pa.exportAuditText(),
    pb.exportAuditText(),
    'audit text byte-for-byte',
  );
  check(pa.exportAuditText().contains('BAND '), 'audit text bands');
  check(pa.exportAuditText().contains('ADAPT '), 'audit text adaptations');
  check(
    pa.exportAuditText().contains('generation=2'),
    'audit text generations',
  );
  final Map<String, Object?> auditJson =
      jsonDecode(pa.exportAuditJson()) as Map<String, Object?>;
  expectEq(
    (auditJson['generations']! as List<Object?>).length,
    2,
    'audit json generations',
  );
  check(pa.summaryAr.contains('متكيّف'), 'pricing summary Arabic');
}

void testFairnessComparison() {
  final SukoonFairnessComparisonV38 comparison =
      SukoonSmartSampleV38.fairnessComparison();
  expectEq(comparison.entries.length, 2, 'two events compared');
  expectEq(
    comparison.fairestLabelAr,
    'قاعة صغيرة (عينة)',
    'small room fairest',
  );
  expectEq(comparison.entries[0].giniPermille, 26, 'small gini');
  expectEq(comparison.entries[1].giniPermille, 45, 'theatre gini');
  expectEq(comparison.entries[0].spreadPermilleOfBase, 230, 'small spread');
  expectEq(
    comparison.entries[0].consentRatePermille,
    833,
    'small consent rate',
  );
  expectEq(
    comparison.entries[1].consentRatePermille,
    650,
    'theatre consent rate',
  );
  expectEq(
    comparison.entries[0].thresholdPermille,
    800,
    'small threshold in comparison',
  );
  expectEq(
    comparison.entries[1].thresholdPermille,
    600,
    'theatre threshold in comparison',
  );
  expectEq(comparison.entries[1].deltaGiniVsFairestPermille, 19, 'gini delta');
  expectEq(comparison.giniRangePermille, 19, 'gini range');
  check(!comparison.practicallyTied, 'not tied');
  check(comparison.verdictAr.contains('الأعدل بالأرقام'), 'verdict Arabic');
  check(comparison.verdictAr.contains('من غير'), 'verdict no-names declared');

  // No member names/ids in either export.
  for (final String exported in <String>[
    comparison.exportJson(),
    comparison.exportText(),
  ]) {
    check(!exported.contains('small-member'), 'no small member ids exported');
    check(
      !exported.contains('theatre-member'),
      'no theatre member ids exported',
    );
  }
  expectEq(
    comparison.exportJson(),
    comparison.exportJson(),
    'comparison json deterministic',
  );
  expectEq(
    comparison.exportText(),
    comparison.exportText(),
    'comparison text deterministic',
  );

  // Input order does not change the ranking or bytes.
  final SukoonAdaptiveCollectivePricingV38 small =
      SukoonSmartSampleV38.smallRoomPricing();
  final SukoonAdaptiveCollectivePricingV38 theatre =
      SukoonSmartSampleV38.theatrePricing();
  SukoonFairnessEventReportV38 eventOf(
    SukoonAdaptiveCollectivePricingV38 p,
    String label,
  ) => p.fairnessEventReport(
    eventLabelAr: label,
    quotes: p.quoteAudience(
      memberIds: p.rosterMemberIds,
      atMinute: 100,
      demandPermille: 900,
      waitlistLength: 5,
    ),
    atMinute: 100,
  );
  final SukoonFairnessComparisonV38 reversedOrder =
      SukoonFairnessComparisonV38.compare(
        events: <SukoonFairnessEventReportV38>[
          eventOf(theatre, 'مسرح (عينة)'),
          eventOf(small, 'قاعة صغيرة (عينة)'),
        ],
      );
  expectEq(
    reversedOrder.exportText(),
    comparison.exportText(),
    'ranking input-order independent',
  );

  // Practical tie + cautions: identical events, small sample,
  // inactive gate.
  final SukoonAdaptiveCollectivePricingV38 tiny = pricingFor(roster('tiny', 5));
  final SukoonFairnessEventReportV38 tinyEvent = tiny.fairnessEventReport(
    eventLabelAr: 'حدث صغير',
    quotes: tiny.quoteAudience(
      memberIds: tiny.rosterMemberIds,
      atMinute: 10,
      demandPermille: 900,
    ),
    atMinute: 10,
  );
  final SukoonAdaptiveCollectivePricingV38 tiny2 = pricingFor(
    roster('tiny2', 5),
  );
  final SukoonFairnessEventReportV38 tinyEvent2 = tiny2.fairnessEventReport(
    eventLabelAr: 'حدث صغير تاني',
    quotes: tiny2.quoteAudience(
      memberIds: tiny2.rosterMemberIds,
      atMinute: 10,
      demandPermille: 900,
    ),
    atMinute: 10,
  );
  final SukoonFairnessComparisonV38 tied = SukoonFairnessComparisonV38.compare(
    events: <SukoonFairnessEventReportV38>[tinyEvent2, tinyEvent],
  );
  check(tied.practicallyTied, 'identical gini practical tie');
  expectEq(tied.giniRangePermille, 0, 'tie gini range zero');
  check(
    tied.cautionsAr.any((String c) => c.contains('تعادل عملي')),
    'tie caution declared',
  );
  check(
    tied.cautionsAr.any((String c) => c.contains('عينته صغيرة')),
    'small sample caution',
  );
  check(
    tied.cautionsAr.any(
      (String c) => c.contains('بوابته الجماعية كانت مقفولة'),
    ),
    'inactive gate caution',
  );
  expectEq(
    tied.fairestLabelAr,
    'حدث صغير',
    'tie broken by label deterministically',
  );

  expectThrows(
    () => SukoonFairnessComparisonV38.compare(
      events: <SukoonFairnessEventReportV38>[tinyEvent],
    ),
    'single event comparison throws',
  );
  expectThrows(
    () => SukoonFairnessComparisonV38.compare(
      events: <SukoonFairnessEventReportV38>[tinyEvent, tinyEvent],
    ),
    'duplicate labels throw',
  );
}

void testSample() {
  final List<String> lines = SukoonSmartSampleV38.summaryLinesAr();
  expectEq(lines.length, 9, 'sample summary lines');
  check(
    lines.every((String l) => l.trim().isNotEmpty),
    'sample lines non-empty',
  );
  expectEq(
    SukoonSmartSampleV38.summaryLinesAr().join('\n'),
    lines.join('\n'),
    'sample deterministic',
  );
  check(lines[1].contains('٨٧٪'), 'sample confidence figure');
  check(lines[4].contains('عاجل فورًا'), 'sample urgent line');
  final SukoonLiveKaraokeSessionV38 session =
      SukoonSmartSampleV38.karaokeSession();
  check(session.switchCount == 2, 'sample two switches');
  check(session.autoReassignCount > 0, 'sample auto-reassigns');
  check(session.summaryAr.contains('إعادة إسناد'), 'sample session summary');
}

void _runAll() {
  testMorning();
  testKaraoke();
  testPricing();
  testFairnessComparison();
  testSample();
  // ignore: avoid_print
  print('v38 smart: all $_passed checks passed');
}

void main() {
  test('v38 smart harness', _runAll);
}
