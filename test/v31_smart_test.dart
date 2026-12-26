// Sukoon UI v31 (smart) tests: personal summary time per channel
// (hour buckets, decay, insufficient/no-hour honesty), week
// simulation of a proposed rule before applying (delivered /
// deferred / digested, urgent always delivered, forecast),
// duet verse/chorus segment alignment + corrected timeline,
// WAV writer/adapter (host samples only, empty = insufficient),
// QR-H audience tickets (checksum/expiry/tamper), live clap
// island (rate limit, decay, pill data), widget smoke.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v27/sukoon_smart_v27.dart';
import 'package:sukoon_ui/src/sukoon/v29/sukoon_smart_v29.dart';
import 'package:sukoon_ui/src/sukoon/v30/sukoon_smart_v30.dart';
import 'package:sukoon_ui/src/sukoon/v31/sukoon_smart_v31.dart';

final DateTime now = DateTime(2026, 12, 26, 12);

SukoonMorningEngagementEvent ev(
  String channel,
  SukoonMorningOutcome outcome,
  DateTime at, {
  SukoonNotificationUrgency urgency = SukoonNotificationUrgency.normal,
}) => SukoonMorningEngagementEvent(
  appId: 'shop',
  channelId: channel,
  channelLabelAr: 'عروض المتجر',
  outcome: outcome,
  at: at,
  urgency: urgency,
);

void main() {
  group('personal summary time', () {
    test('learns the hour the channel actually gets opened', () {
      final List<SukoonMorningEngagementEvent> events =
          <SukoonMorningEngagementEvent>[
            // Opened at 7:30 on 8 recent mornings.
            for (int d = 1; d <= 8; d++)
              ev(
                'promo',
                SukoonMorningOutcome.opened,
                DateTime(2026, 12, 26 - d, 7, 30),
              ),
            // Ignored at 9 on 6 mornings.
            for (int d = 1; d <= 6; d++)
              ev(
                'promo',
                SukoonMorningOutcome.ignored,
                DateTime(2026, 12, 26 - d, 9),
              ),
          ];
      final SukoonSummaryTimeSuggestion s =
          const SukoonPersonalSummaryTimeLearner().suggest(
            events: events,
            appId: 'shop',
            channelId: 'promo',
            currentHour: 9,
            at: now,
          );
      expect(s.status, SukoonSummaryTimeStatus.ready);
      expect(s.suggestedHour, 7);
      expect(s.suggestedMinute, 30);
      expect(s.deltaHours, -2);
      expect(s.confidence, greaterThan(0.4));
      expect(s.confidence, lessThan(1));
      expect(s.explanationAr, contains('عروض المتجر'));
      expect(s.hours.first.hour, 7);
      expect(jsonDecode(s.exportJson())['suggestedHour'], 7);
    });

    test('insufficient data suggests nothing, honestly', () {
      final SukoonSummaryTimeSuggestion s =
          const SukoonPersonalSummaryTimeLearner().suggest(
            events: <SukoonMorningEngagementEvent>[
              ev(
                'promo',
                SukoonMorningOutcome.opened,
                DateTime(2026, 12, 25, 7),
              ),
            ],
            appId: 'shop',
            channelId: 'promo',
            currentHour: 8,
            at: now,
          );
      expect(s.status, SukoonSummaryTimeStatus.insufficientData);
      expect(s.suggestedHour, isNull);
      expect(s.confidence, 0);
      expect(s.explanationAr, contains('خليك على وقتك الحالي'));
    });

    test('ignored in every hour: timing is not the problem', () {
      final List<SukoonMorningEngagementEvent> events =
          <SukoonMorningEngagementEvent>[
            for (int d = 1; d <= 6; d++) ...<SukoonMorningEngagementEvent>[
              ev(
                'promo',
                SukoonMorningOutcome.ignored,
                DateTime(2026, 12, 26 - d, 7),
              ),
              ev(
                'promo',
                SukoonMorningOutcome.ignored,
                DateTime(2026, 12, 26 - d, 20),
              ),
            ],
          ];
      final SukoonSummaryTimeSuggestion s =
          const SukoonPersonalSummaryTimeLearner().suggest(
            events: events,
            appId: 'shop',
            channelId: 'promo',
            at: now,
          );
      expect(s.status, SukoonSummaryTimeStatus.noHourWorks);
      expect(s.suggestedHour, isNull);
    });

    test('urgent outcomes are excluded from learning', () {
      final List<SukoonMorningEngagementEvent> events =
          <SukoonMorningEngagementEvent>[
            for (int d = 1; d <= 8; d++)
              ev(
                'promo',
                SukoonMorningOutcome.opened,
                DateTime(2026, 12, 26 - d, 7),
                urgency: SukoonNotificationUrgency.urgent,
              ),
          ];
      final SukoonSummaryTimeSuggestion s =
          const SukoonPersonalSummaryTimeLearner().suggest(
            events: events,
            appId: 'shop',
            channelId: 'promo',
            at: now,
          );
      expect(s.urgentExcluded, 8);
      expect(s.evidence, 0);
      expect(s.status, SukoonSummaryTimeStatus.insufficientData);
    });

    test('recent habit outweighs an old one (decay)', () {
      final List<SukoonMorningEngagementEvent> events =
          <SukoonMorningEngagementEvent>[
            // Old habit: opened at 6, two months ago.
            for (int d = 55; d <= 62; d++)
              ev(
                'promo',
                SukoonMorningOutcome.opened,
                now.subtract(Duration(days: d)).copyWith(hour: 6, minute: 0),
              ),
            // New habit: opened at 21 this week.
            for (int d = 1; d <= 6; d++)
              ev(
                'promo',
                SukoonMorningOutcome.opened,
                DateTime(2026, 12, 26 - d, 21),
              ),
          ];
      final SukoonSummaryTimeSuggestion s =
          const SukoonPersonalSummaryTimeLearner().suggest(
            events: events,
            appId: 'shop',
            channelId: 'promo',
            at: now,
          );
      expect(s.suggestedHour, 21);
    });

    test('suggestAll covers every channel, ready first', () {
      final SukoonMorningLearningEngine engine = SukoonMorningLearningEngine(
        clock: () => now,
      );
      for (int d = 1; d <= 8; d++) {
        engine.recordOutcome(
          appId: 'shop',
          channelId: 'promo',
          outcome: SukoonMorningOutcome.opened,
          at: DateTime(2026, 12, 26 - d, 7),
        );
      }
      engine.recordOutcome(
        appId: 'chat',
        channelId: 'family',
        outcome: SukoonMorningOutcome.opened,
        at: DateTime(2026, 12, 25, 8),
      );
      const SukoonPersonalSummaryTimeLearner learner =
          SukoonPersonalSummaryTimeLearner();
      final List<SukoonSummaryTimeSuggestion> all = learner.suggestAll(
        events: engine.events,
        at: now,
      );
      expect(all, hasLength(2));
      expect(all.first.channelId, 'promo');
      expect(all.first.sufficientData, isTrue);
      expect(
        learner
            .suggestFromEngine(
              engine,
              appId: 'shop',
              channelId: 'promo',
              at: now,
            )
            .suggestedHour,
        7,
      );
    });
  });

  group('week simulation before applying', () {
    List<SukoonSimulatedNotification> week() => <SukoonSimulatedNotification>[
      // 7 days x (4 normal + 1 urgent) on the channel.
      for (int d = 0; d < 7; d++) ...<SukoonSimulatedNotification>[
        for (int i = 0; i < 4; i++)
          SukoonSimulatedNotification(
            appId: 'shop',
            channelId: 'promo',
            at: DateTime(2026, 12, 20 + d, 10 + i),
          ),
        SukoonSimulatedNotification(
          appId: 'shop',
          channelId: 'promo',
          at: DateTime(2026, 12, 20 + d, 18),
          urgency: SukoonNotificationUrgency.urgent,
        ),
      ],
      // Noise: other channel + outside the window.
      SukoonSimulatedNotification(
        appId: 'chat',
        channelId: 'family',
        at: DateTime(2026, 12, 21, 10),
      ),
      SukoonSimulatedNotification(
        appId: 'shop',
        channelId: 'promo',
        at: DateTime(2026, 12, 29, 10),
      ),
    ];

    test('morning-only proposal: deferred, urgent still delivered', () {
      final SukoonRuleWeekSimulation s = const SukoonChannelRuleWeekSimulator()
          .simulate(
            appId: 'shop',
            channelId: 'promo',
            channelLabelAr: 'عروض المتجر',
            proposedKind: SukoonChannelRuleKind.morningSummaryOnly,
            notifications: week(),
            startAt: DateTime(2026, 12, 20, 15),
          );
      expect(s.days, hasLength(7));
      expect(s.proposed.delivered, 7); // urgent only
      expect(s.proposed.urgentDelivered, 7);
      expect(s.proposed.deferred, 28);
      expect(s.proposed.digested, 0);
      expect(s.current.delivered, 35); // no rule: all delivered
      expect(s.interruptionDelta, -28);
      expect(s.otherChannels, 1);
      expect(s.outsideWindow, 1);
      expect(s.verdictAr, contains('أهدى'));
      expect(s.explanationAr, contains('ما طبّقناش'));
      expect(s.days.first.proposed.deferred, 4);
    });

    test('weekly proposal digests; promotion warns of interruptions', () {
      const SukoonChannelRuleWeekSimulator sim =
          SukoonChannelRuleWeekSimulator();
      final SukoonRuleWeekSimulation weekly = sim.simulate(
        appId: 'shop',
        channelId: 'promo',
        proposedKind: SukoonChannelRuleKind.weeklyDigestOnly,
        currentKind: SukoonChannelRuleKind.morningSummaryOnly,
        notifications: week(),
        startAt: DateTime(2026, 12, 20),
      );
      expect(weekly.proposed.digested, 28);
      expect(weekly.current.deferred, 28);
      expect(weekly.interruptionDelta, 0);

      final SukoonRuleWeekSimulation promote = sim.simulate(
        appId: 'shop',
        channelId: 'promo',
        proposedKind: SukoonChannelRuleKind.deliverImmediately,
        currentKind: SukoonChannelRuleKind.morningSummaryOnly,
        notifications: week(),
        startAt: DateTime(2026, 12, 20),
      );
      expect(promote.interruptionDelta, 28);
      expect(promote.verdictAr, contains('أكتر'));
    });

    test('urgent fate is delivered under every rule', () {
      for (final SukoonChannelRuleKind? kind in <SukoonChannelRuleKind?>[
        null,
        ...SukoonChannelRuleKind.values,
      ]) {
        expect(
          SukoonChannelRuleWeekSimulator.fateFor(
            kind: kind,
            urgency: SukoonNotificationUrgency.urgent,
          ),
          SukoonSimulatedFate.delivered,
        );
      }
    });

    test('simulating a proposal applies nothing to the engine', () {
      final SukoonMorningLearningEngine engine = SukoonMorningLearningEngine(
        clock: () => now,
      );
      for (int d = 1; d <= 10; d++) {
        engine.recordOutcome(
          appId: 'shop',
          channelId: 'promo',
          channelLabelAr: 'عروض المتجر',
          outcome: SukoonMorningOutcome.ignored,
          at: now.subtract(Duration(days: d)),
        );
      }
      final SukoonChannelRuleProposal proposal = engine.proposals().first;
      final SukoonRuleWeekSimulation s = const SukoonChannelRuleWeekSimulator()
          .simulateProposal(
            engine: engine,
            proposal: proposal,
            notifications: week(),
            startAt: DateTime(2026, 12, 20),
          );
      expect(s.sufficientData, isTrue);
      expect(engine.ruleFor('shop', 'promo'), isNull);
      expect(engine.canUndo, isFalse);
    });

    test('forecast spreads fractional volume and labels itself', () {
      final SukoonRuleWeekSimulation s = const SukoonChannelRuleWeekSimulator()
          .simulateForecast(
            appId: 'shop',
            channelId: 'promo',
            proposedKind: SukoonChannelRuleKind.morningSummaryOnly,
            expectedPerDay: 2.5,
            urgentPerDay: 0.5,
            startAt: DateTime(2026, 12, 20),
          );
      expect(s.isForecast, isTrue);
      expect(s.total, 18); // 2.5 x 7 = 17.5, cumulative rounding
      expect(s.proposed.urgentDelivered, 4); // 0.5 x 7 = 3.5 -> 4
      expect(s.proposed.delivered, s.proposed.urgentDelivered);
      expect(s.explanationAr, contains('حجم متوقع'));
    });

    test('empty week is insufficient, not a fake verdict', () {
      final SukoonRuleWeekSimulation s = const SukoonChannelRuleWeekSimulator()
          .simulate(
            appId: 'shop',
            channelId: 'promo',
            proposedKind: SukoonChannelRuleKind.morningSummaryOnly,
            notifications: const <SukoonSimulatedNotification>[],
            startAt: DateTime(2026, 12, 20),
          );
      expect(s.sufficientData, isFalse);
      expect(s.days, hasLength(7));
    });
  });

  group('duet segment alignment', () {
    SukoonSegmentedDuetAlignment seeded() {
      // Verse: guest +120ms, no drift. Chorus: guest +120ms and
      // drifting +30ms/min with jitter. Bridge: one onset only.
      final List<double> verseRef = <double>[
        for (int i = 0; i < 10; i++) i * 1000.0,
      ];
      final List<double> chorusRef = <double>[
        for (int i = 0; i < 10; i++) 20000 + i * 2000.0,
      ];
      return const SukoonDuetSegmentAligner().align(<SukoonDuetSegmentInput>[
        SukoonDuetSegmentInput(
          id: 'verse1',
          labelAr: 'الكوبليه الأول',
          kind: SukoonDuetSegmentKind.verse,
          referenceStartMs: 0,
          referenceEndMs: 10000,
          referenceOnsetsMs: verseRef,
          guestOnsetsMs: <double>[for (final double t in verseRef) t + 120],
          guestStartMs: 120,
          guestEndMs: 10120,
        ),
        SukoonDuetSegmentInput(
          id: 'chorus1',
          labelAr: 'اللازمة',
          kind: SukoonDuetSegmentKind.chorus,
          referenceStartMs: 20000,
          referenceEndMs: 40000,
          referenceOnsetsMs: chorusRef,
          guestOnsetsMs: <double>[
            for (int i = 0; i < chorusRef.length; i++)
              chorusRef[i] * 1.0005 + 120 + (i.isEven ? 25 : -25),
          ],
        ),
        const SukoonDuetSegmentInput(
          id: 'bridge',
          labelAr: 'الجسر',
          kind: SukoonDuetSegmentKind.bridge,
          referenceStartMs: 40000,
          referenceEndMs: 48000,
          referenceOnsetsMs: <double>[41000],
          guestOnsetsMs: <double>[41150],
        ),
      ]);
    }

    test('per-segment offset, drift and grade', () {
      final SukoonSegmentedDuetAlignment a = seeded();
      final SukoonDuetSegmentAlignment verse = a.segments[0];
      expect(verse.grade, SukoonAlignmentGrade.excellent);
      expect(verse.localOffsetMs, closeTo(120, 1));
      expect(verse.driftMsPerMinute, closeTo(0, 1));

      final SukoonDuetSegmentAlignment chorus = a.segments[1];
      expect(chorus.driftMsPerMinute, closeTo(30, 8));
      expect(chorus.localOffsetMs, greaterThan(120));
      expect(chorus.alignment.score, lessThan(verse.alignment.score));

      final SukoonDuetSegmentAlignment bridge = a.segments[2];
      expect(bridge.grade, SukoonAlignmentGrade.insufficientData);
      expect(bridge.verdictAr, contains('مش كفاية'));
      expect(a.insufficientSegments, 1);
      expect(a.worstSegment!.segment.id, 'chorus1');
      expect(a.bestSegment!.segment.id, 'verse1');
      expect(a.sufficientData, isTrue);
      expect(a.explanationAr, contains('اللازمة'));
    });

    test('corrected timeline export lands guest on reference', () {
      final SukoonSegmentedDuetAlignment a = seeded();
      final List<SukoonCorrectedSegmentTimeline> timeline = a.correctedTimeline;
      expect(timeline, hasLength(3));
      expect(timeline[0].correctedGuestStartMs, closeTo(0, 1));
      expect(timeline[0].correctedGuestEndMs, closeTo(10000, 1));
      expect(timeline[0].boundsDerivedFromOnsets, isFalse);
      expect(timeline[0].correctedGuestOnsetsMs.first, closeTo(0, 1));
      // Chorus bounds derived from onsets, and flagged as such.
      expect(timeline[1].boundsDerivedFromOnsets, isTrue);
      expect(timeline[1].correctedGuestStartMs, closeTo(20000, 60));
      final Map<String, Object?> json =
          jsonDecode(a.exportJson()) as Map<String, Object?>;
      expect(json['version'], sukoonSmartV31Version);
      expect((json['segments'] as List<Object?>), hasLength(3));
      expect((json['correctedTimeline'] as List<Object?>), hasLength(3));
    });

    test('no segments / no onsets: honest insufficient', () {
      const SukoonDuetSegmentAligner aligner = SukoonDuetSegmentAligner();
      final SukoonSegmentedDuetAlignment empty = aligner.align(
        const <SukoonDuetSegmentInput>[],
      );
      expect(empty.sufficientData, isFalse);
      expect(empty.overallGrade, SukoonAlignmentGrade.insufficientData);
      expect(empty.worstSegment, isNull);

      final SukoonSegmentedDuetAlignment silent = aligner.align(
        const <SukoonDuetSegmentInput>[
          SukoonDuetSegmentInput(
            id: 'v',
            labelAr: 'الكوبليه',
            kind: SukoonDuetSegmentKind.verse,
            referenceStartMs: 0,
            referenceEndMs: 10000,
            referenceOnsetsMs: <double>[],
            guestOnsetsMs: <double>[],
          ),
        ],
      );
      expect(silent.sufficientData, isFalse);
      expect(silent.correctedTimeline.single.correctedGuestStartMs, isNull);
    });
  });

  group('WAV export', () {
    test('writer emits a canonical PCM16 WAV', () {
      final Uint8List bytes = const SukoonWavWriter().writePcm16(
        const SukoonPcmSamples(
          sampleRate: 8000,
          channels: 1,
          interleaved: <double>[0, 0.5, -0.5, 1, -1, 2],
        ),
      );
      expect(bytes.length, 44 + 12);
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
      final SukoonWavHeader header = SukoonWavHeader.parse(bytes)!;
      expect(header.audioFormat, 1);
      expect(header.channels, 1);
      expect(header.sampleRate, 8000);
      expect(header.bitsPerSample, 16);
      expect(header.frameCount, 6);
      final ByteData data = ByteData.sublistView(bytes);
      expect(data.getInt16(44, Endian.little), 0);
      expect(data.getInt16(46, Endian.little), 16384); // 0.5 x 32767
      expect(data.getInt16(48, Endian.little), -16384);
      expect(data.getInt16(50, Endian.little), 32767);
      expect(data.getInt16(52, Endian.little), -32768);
      expect(data.getInt16(54, Endian.little), 32767); // clamped
      expect(SukoonWavHeader.parse(<int>[1, 2, 3]), isNull);
    });

    test('stereo int16 round-trips through the writer', () {
      final Uint8List bytes = const SukoonWavWriter().writePcm16FromInt16(
        sampleRate: 44100,
        channels: 2,
        interleaved: <int>[1000, -1000, 32767, -32768],
      );
      final SukoonWavHeader header = SukoonWavHeader.parse(bytes)!;
      expect(header.channels, 2);
      expect(header.frameCount, 2);
      final ByteData data = ByteData.sublistView(bytes);
      expect(data.getInt16(44, Endian.little), closeTo(1000, 1));
      expect(data.getInt16(50, Endian.little), -32768);
    });

    test(
      'empty samples: adapter reports insufficient, no fake audio',
      () async {
        const SukoonInMemoryWavExportAdapter adapter =
            SukoonInMemoryWavExportAdapter();
        final SukoonWavExportResult empty = await adapter.exportWav(
          const SukoonWavExportRequest(
            fileName: 'duet.wav',
            samples: SukoonPcmSamples(
              sampleRate: 44100,
              channels: 2,
              interleaved: <double>[],
            ),
          ),
        );
        expect(empty.sufficientData, isFalse);
        expect(empty.bytes, isEmpty);
        expect(empty.explanationAr, contains('ما بنسجلش'));

        final SukoonWavExportResult ok = await adapter.exportWav(
          const SukoonWavExportRequest(
            fileName: 'duet.wav',
            samples: SukoonPcmSamples(
              sampleRate: 8000,
              channels: 1,
              interleaved: <double>[0.1, -0.1, 0.2],
            ),
            alignmentJson: '{"version":"31.0.0"}',
          ),
        );
        expect(ok.sufficientData, isTrue);
        expect(ok.header!.sampleRate, 8000);
        expect(ok.alignmentJson, isNotNull);
        expect(
          () => const SukoonWavWriter().writePcm16(
            const SukoonPcmSamples(
              sampleRate: 0,
              channels: 1,
              interleaved: <double>[0],
            ),
          ),
          throwsArgumentError,
        );
      },
    );
  });

  group('audience QR-H tickets', () {
    SukoonAudienceTicket ticket() => SukoonAudienceTicket.issue(
      ticketId: 't-42',
      roomId: 'room-7',
      holderLabelAr: 'سارة',
      seatLabelAr: 'صف ٢',
      issuedAt: DateTime(2026, 12, 26, 18),
      expiresAt: DateTime(2026, 12, 26, 23),
      nonce: 'n1',
    );

    test('payload verifies and renders as QR-H', () {
      final SukoonAudienceTicket t = ticket();
      expect(t.payload, startsWith('sukoon-ticket:v1:'));
      final SukoonQrCodeH qr = t.qr;
      expect(qr.payload, t.payload);
      expect(SukoonQrCodeH.decodeFormatEcBits(qr.modules), 0x2); // H
      final SukoonTicketVerification v = sukoonVerifyAudienceTicket(
        t.payload,
        at: DateTime(2026, 12, 26, 20),
        expectedRoomId: 'room-7',
      );
      expect(v.valid, isTrue);
      expect(v.ticketId, 't-42');
      expect(v.roomId, 'room-7');
      expect(v.reasonAr, contains('أهلًا'));
    });

    test('tampered expiry is tampering, not a longer ticket', () {
      final SukoonAudienceTicket t = ticket();
      final List<String> parts = t.payload.split(':');
      parts[5] = '${int.parse(parts[5]) + 86400}'; // +1 day, stale checksum
      final SukoonTicketVerification v = sukoonVerifyAudienceTicket(
        parts.join(':'),
        at: DateTime(2026, 12, 27, 20),
      );
      expect(v.status, SukoonTicketStatus.tampered);
      expect(v.valid, isFalse);
      expect(v.reasonAr, contains('اتعدّلت'));
    });

    test('expired, not-yet, wrong room, malformed: Arabic reasons', () {
      final SukoonAudienceTicket t = ticket();
      expect(
        sukoonVerifyAudienceTicket(
          t.payload,
          at: DateTime(2026, 12, 26, 23),
        ).status,
        SukoonTicketStatus.expired,
      );
      expect(
        sukoonVerifyAudienceTicket(
          t.payload,
          at: DateTime(2026, 12, 26, 17),
        ).status,
        SukoonTicketStatus.notYetValid,
      );
      expect(
        sukoonVerifyAudienceTicket(
          t.payload,
          at: DateTime(2026, 12, 26, 20),
          expectedRoomId: 'room-9',
        ).status,
        SukoonTicketStatus.wrongRoom,
      );
      expect(
        sukoonVerifyAudienceTicket('https://example.com').status,
        SukoonTicketStatus.malformed,
      );
      expect(
        () => SukoonAudienceTicket.issue(
          ticketId: 'x',
          roomId: 'r',
          issuedAt: DateTime(2026, 12, 26, 23),
          expiresAt: DateTime(2026, 12, 26, 18),
        ),
        throwsArgumentError,
      );
    });
  });

  group('live clap island', () {
    test('rate limit per listener, retryAfter, others unaffected', () {
      final SukoonLiveClapIsland island = SukoonLiveClapIsland(
        maxClapsPerWindow: 3,
        window: const Duration(seconds: 10),
        clock: () => now,
      );
      for (int i = 0; i < 3; i++) {
        expect(
          island
              .clap(
                memberId: 'a',
                at: now.add(Duration(seconds: i)),
              )
              .accepted,
          isTrue,
        );
      }
      final SukoonClapResult blocked = island.clap(
        memberId: 'a',
        at: now.add(const Duration(seconds: 3)),
      );
      expect(blocked.accepted, isFalse);
      expect(blocked.rateLimited, isTrue);
      expect(blocked.retryAfter, const Duration(seconds: 7));
      expect(island.rejectedClaps, 1);
      expect(
        island
            .clap(memberId: 'b', at: now.add(const Duration(seconds: 3)))
            .accepted,
        isTrue,
      );
      // After the window slides, clapping works again.
      expect(
        island
            .clap(memberId: 'a', at: now.add(const Duration(seconds: 11)))
            .accepted,
        isTrue,
      );
    });

    test('level decays by half-life; pill shows then quiets', () {
      final SukoonLiveClapIsland island = SukoonLiveClapIsland(
        decayHalfLife: const Duration(seconds: 6),
        clock: () => now,
      );
      expect(island.pillAt(at: now).visible, isFalse);
      for (int i = 0; i < 10; i++) {
        island.clap(memberId: 'm$i', at: now);
      }
      final SukoonClapIslandPillData hot = island.pillAt(at: now);
      expect(hot.visible, isTrue);
      expect(hot.level, closeTo(10, 0.001));
      expect(hot.intensity, closeTo(10 / 18, 0.001));
      expect(hot.recentClaps, 10);
      expect(hot.activeClappers, 10);
      expect(hot.widthFactor, greaterThan(0.35));

      final SukoonClapIslandPillData later = island.pillAt(
        at: now.add(const Duration(seconds: 6)),
      );
      expect(later.level, closeTo(5, 0.001)); // one half-life
      final SukoonClapIslandPillData quiet = island.pillAt(
        at: now.add(const Duration(minutes: 5)),
      );
      expect(quiet.visible, isFalse);
      expect(quiet.labelAr, contains('هادية'));
      // Reading the pill changed nothing.
      expect(island.totalClaps, 10);
    });

    test('encode/decode round-trips; corrupt payload is a fresh island', () {
      final SukoonLiveClapIsland island = SukoonLiveClapIsland(
        clock: () => now,
      );
      island.clap(memberId: 'a', at: now);
      island.clap(memberId: 'b', at: now);
      final SukoonLiveClapIsland restored = SukoonLiveClapIsland.decode(
        island.encode(),
        clock: () => now,
      );
      expect(restored.totalClaps, 2);
      expect(restored.levelAt(at: now), closeTo(2, 0.001));
      expect(SukoonLiveClapIsland.decode('not json').totalClaps, 0);
    });
  });

  group('widgets', () {
    testWidgets('all v31 cards render in RTL ledger style', (
      WidgetTester tester,
    ) async {
      final SukoonSummaryTimeSuggestion suggestion =
          const SukoonPersonalSummaryTimeLearner().suggest(
            events: <SukoonMorningEngagementEvent>[
              for (int d = 1; d <= 8; d++)
                ev(
                  'promo',
                  SukoonMorningOutcome.opened,
                  DateTime(2026, 12, 26 - d, 7, 30),
                ),
            ],
            appId: 'shop',
            channelId: 'promo',
            currentHour: 9,
            at: now,
          );
      final SukoonRuleWeekSimulation simulation =
          const SukoonChannelRuleWeekSimulator().simulateForecast(
            appId: 'shop',
            channelId: 'promo',
            channelLabelAr: 'عروض المتجر',
            proposedKind: SukoonChannelRuleKind.morningSummaryOnly,
            expectedPerDay: 5,
            urgentPerDay: 1,
            startAt: DateTime(2026, 12, 20),
          );
      final SukoonSegmentedDuetAlignment segments =
          const SukoonDuetSegmentAligner().align(<SukoonDuetSegmentInput>[
            SukoonDuetSegmentInput(
              id: 'v',
              labelAr: 'الكوبليه',
              kind: SukoonDuetSegmentKind.verse,
              referenceStartMs: 0,
              referenceEndMs: 10000,
              referenceOnsetsMs: <double>[0, 1000, 2000, 3000],
              guestOnsetsMs: <double>[120, 1120, 2120, 3120],
            ),
          ]);
      final SukoonAudienceTicket ticket = SukoonAudienceTicket.issue(
        ticketId: 't-1',
        roomId: 'room-7',
        holderLabelAr: 'سارة',
        issuedAt: DateTime(2026, 12, 26, 18),
        expiresAt: DateTime(2026, 12, 26, 23),
      );
      final SukoonLiveClapIsland island = SukoonLiveClapIsland(
        clock: () => now,
      );
      for (int i = 0; i < 6; i++) {
        island.clap(memberId: 'm$i', at: now);
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    SukoonSummaryTimeSuggestionCard(
                      suggestion: suggestion,
                      onApply: () {},
                      onKeepCurrent: () {},
                    ),
                    SukoonRuleWeekSimulationCard(
                      simulation: simulation,
                      onApply: () {},
                      onKeepCurrent: () {},
                    ),
                    SukoonDuetSegmentAlignmentCard(
                      alignment: segments,
                      onExportTimeline: () {},
                    ),
                    SukoonAudienceTicketCard(
                      ticket: ticket,
                      verification: sukoonVerifyAudienceTicket(
                        ticket.payload,
                        at: DateTime(2026, 12, 26, 20),
                      ),
                    ),
                    SukoonLiveClapIslandCard(
                      island: island,
                      at: now,
                      onClap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining('وقت الملخص الشخصي'), findsOneWidget);
      expect(find.textContaining('معاينة أسبوع'), findsOneWidget);
      expect(find.textContaining('محاذاة الدويتو'), findsOneWidget);
      expect(find.textContaining('تذكرة مستمع صامت'), findsOneWidget);
      expect(find.textContaining('جزيرة التصفيق'), findsOneWidget);
      expect(find.byType(SukoonLiveClapIslandPill), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
