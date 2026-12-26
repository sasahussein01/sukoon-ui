// Sukoon UI v32 (smart) tests: morning summary linked to sleep
// debt (bands, cap, wake floor, honest missing data) + voice
// script/adapter mock, month (30-day) rule simulation vs current
// (urgent always delivers, forecast labelled, applies nothing),
// duet auto section alignment from LRC lyrics (parse, assign
// taps, per-section offset/drift/score, multitrack manifest +
// per-track WAV from host samples), audience seat tickets
// (allocator, QR-H payload, expiry/tamper/seat checks) and the
// offline check-in ledger with sync merge (first wins,
// duplicates reported), JSON round-trips, audit inputs, widgets.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_smart_v26.dart';
import 'package:sukoon_ui/src/sukoon/v27/sukoon_smart_v27.dart';
import 'package:sukoon_ui/src/sukoon/v30/sukoon_smart_v30.dart';
import 'package:sukoon_ui/src/sukoon/v31/sukoon_smart_v31.dart';
import 'package:sukoon_ui/src/sukoon/v32/sukoon_smart_v32.dart';

SukoonSleepDebt debtOf(List<double> actualHours) => SukoonSleepDebt(
  nights: <SukoonSleepNight>[
    for (int i = 0; i < actualHours.length; i++)
      SukoonSleepNight(
        date: DateTime(2026, 12, 20 + i),
        actualHours: actualHours[i],
      ),
  ],
);

SukoonSleepLinkedSummaryPlanV32 planFor(
  List<double> nights, {
  int baseHour = 7,
  int baseMinute = 30,
}) => const SukoonSleepLinkedSummaryTimeV32().adjust(
  channelLabelAr: 'عروض المتجر',
  baseHour: baseHour,
  baseMinute: baseMinute,
  sleepDebt: debtOf(nights),
);

void main() {
  group('morning summary linked to sleep debt', () {
    test('rested night: personal time stands, no delay invented', () {
      final SukoonSleepLinkedSummaryPlanV32 p = planFor(<double>[8, 8.5]);
      expect(p.status, SukoonSleepLinkStatusV32.adjusted);
      expect(p.band, SukoonSleepDebtBandV32.rested);
      expect(p.shiftMinutes, 0);
      expect(p.adjustedHour, 7);
      expect(p.adjustedMinute, 30);
      expect(p.explanationAr, contains('العاجل بيوصلك فورًا'));
    });

    test('light debt delays a quarter hour', () {
      final SukoonSleepLinkedSummaryPlanV32 p = planFor(<double>[7]);
      expect(p.band, SukoonSleepDebtBandV32.light);
      expect(p.debtHours, closeTo(1, 0.001));
      expect(p.shiftMinutes, 15);
      expect(p.adjustedLabelAr, contains('٧:٤٥'));
    });

    test('moderate debt delays half an hour (demo plan)', () {
      final SukoonSleepLinkedSummaryPlanV32 p =
          SukoonSleepLinkedSummaryPlanV32.demo();
      expect(p.band, SukoonSleepDebtBandV32.moderate);
      expect(p.shiftMinutes, 30);
      expect(p.adjustedHour, 8);
      expect(p.adjustedMinute, 0);
      expect(p.nightsCounted, 3);
      expect(p.explanationAr, contains('دين نومك'));
    });

    test('high debt delays three quarters, capped by maxShift', () {
      final SukoonSleepLinkedSummaryPlanV32 p = planFor(<double>[4, 4]);
      expect(p.band, SukoonSleepDebtBandV32.high);
      expect(p.shiftMinutes, 45);
      expect(p.adjustedHour, 8);
      expect(p.adjustedMinute, 15);
    });

    test('never past the latest summary time; cap is stated', () {
      final SukoonSleepLinkedSummaryPlanV32 p = planFor(
        <double>[4, 4],
        baseHour: 10,
        baseMinute: 45,
      );
      expect(p.adjustedHour, 11);
      expect(p.adjustedMinute, 0);
      expect(p.shiftMinutes, 15);
      expect(p.cappedByLatest, isTrue);
      expect(p.explanationAr, contains('آخر حد'));
    });

    test('base already past latest: no move, honest reason', () {
      final SukoonSleepLinkedSummaryPlanV32 p = planFor(
        <double>[4, 4],
        baseHour: 12,
        baseMinute: 0,
      );
      expect(p.shiftMinutes, 0);
      expect(p.adjustedHour, 12);
      expect(p.explanationAr, contains('آخر حد مسموح'));
    });

    test('never before wake + buffer', () {
      // Base 6:30, habitual wake 7:00, light debt wants 6:45;
      // the wake floor holds it to 7:15.
      final SukoonSleepLinkedSummaryPlanV32 p = planFor(
        <double>[7],
        baseHour: 6,
        baseMinute: 30,
      );
      expect(p.adjustedHour, 7);
      expect(p.adjustedMinute, 15);
      expect(p.shiftMinutes, 45);
    });

    test('no sleep nights: unknown band, base stands', () {
      final SukoonSleepLinkedSummaryPlanV32 p =
          const SukoonSleepLinkedSummaryTimeV32().adjust(
            channelLabelAr: 'عروض المتجر',
            baseHour: 7,
            baseMinute: 30,
          );
      expect(p.status, SukoonSleepLinkStatusV32.noSleepData);
      expect(p.band, SukoonSleepDebtBandV32.unknown);
      expect(p.shiftMinutes, 0);
      expect(p.adjustedHour, 7);
      expect(p.explanationAr, contains('مش هنخمّنه'));
    });

    test('adjusts a ready v31 suggestion by the debt', () {
      final List<SukoonMorningEngagementEvent> events =
          <SukoonMorningEngagementEvent>[
            for (int d = 1; d <= 8; d++)
              SukoonMorningEngagementEvent(
                appId: 'shop',
                channelId: 'promo',
                channelLabelAr: 'عروض المتجر',
                outcome: SukoonMorningOutcome.opened,
                at: DateTime(2026, 12, 26 - d, 7, 30),
              ),
            for (int d = 1; d <= 6; d++)
              SukoonMorningEngagementEvent(
                appId: 'shop',
                channelId: 'promo',
                channelLabelAr: 'عروض المتجر',
                outcome: SukoonMorningOutcome.ignored,
                at: DateTime(2026, 12, 26 - d, 9),
              ),
          ];
      final SukoonSummaryTimeSuggestion suggestion =
          const SukoonPersonalSummaryTimeLearner().suggest(
            events: events,
            appId: 'shop',
            channelId: 'promo',
            currentHour: 9,
            at: DateTime(2026, 12, 26, 12),
          );
      expect(suggestion.suggestedHour, 7);
      final SukoonSleepLinkedSummaryPlanV32 p =
          const SukoonSleepLinkedSummaryTimeV32().adjustSuggestion(
            suggestion,
            sleepDebt: debtOf(<double>[6.5, 7, 6]),
          );
      expect(p.baseHour, 7);
      expect(p.baseMinute, 30);
      expect(p.adjustedHour, 8);
      expect(p.shiftMinutes, 30);
    });

    test('no personal time: nothing invented to adjust', () {
      const SukoonSummaryTimeSuggestion suggestion =
          SukoonSummaryTimeSuggestion(
            appId: 'shop',
            channelId: 'promo',
            channelLabelAr: 'عروض المتجر',
            status: SukoonSummaryTimeStatus.insufficientData,
            suggestedHour: null,
            suggestedMinute: null,
            confidence: 0,
            explanationAr: 'لسه البيانات قليلة.',
            hours: <SukoonSummaryHourStats>[],
            evidence: 1,
            urgentExcluded: 0,
            currentHour: null,
          );
      final SukoonSleepLinkedSummaryPlanV32 p =
          const SukoonSleepLinkedSummaryTimeV32().adjustSuggestion(
            suggestion,
            sleepDebt: debtOf(<double>[5]),
          );
      expect(p.status, SukoonSleepLinkStatusV32.noPersonalTime);
      expect(p.adjustedHour, isNull);
      expect(p.hasTime, isFalse);
      expect(p.adjustedLabelAr, contains('خليك على وقتك الحالي'));
    });

    test('band boundaries are the stated ones', () {
      expect(
        SukoonSleepLinkedSummaryTimeV32.bandFor(
          debtHours: 0.1,
          nightsCounted: 3,
        ),
        SukoonSleepDebtBandV32.rested,
      );
      expect(
        SukoonSleepLinkedSummaryTimeV32.bandFor(
          debtHours: 1.9,
          nightsCounted: 3,
        ),
        SukoonSleepDebtBandV32.light,
      );
      expect(
        SukoonSleepLinkedSummaryTimeV32.bandFor(
          debtHours: 4.9,
          nightsCounted: 3,
        ),
        SukoonSleepDebtBandV32.moderate,
      );
      expect(
        SukoonSleepLinkedSummaryTimeV32.bandFor(debtHours: 5, nightsCounted: 3),
        SukoonSleepDebtBandV32.high,
      );
      expect(
        SukoonSleepLinkedSummaryTimeV32.bandFor(debtHours: 9, nightsCounted: 0),
        SukoonSleepDebtBandV32.unknown,
      );
    });

    test('plan JSON round-trips', () {
      final SukoonSleepLinkedSummaryPlanV32 p =
          SukoonSleepLinkedSummaryPlanV32.demo();
      final SukoonSleepLinkedSummaryPlanV32 back =
          SukoonSleepLinkedSummaryPlanV32.fromJson(
            jsonDecode(p.exportJson()) as Map<String, Object?>,
          );
      expect(back.adjustedHour, p.adjustedHour);
      expect(back.shiftMinutes, p.shiftMinutes);
      expect(back.band, p.band);
      expect(back.explanationAr, p.explanationAr);
    });

    test('plan audit input passes the slop audit', () {
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(
        SukoonSleepLinkedSummaryPlanV32.demo().auditInput,
      );
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('voice summary script + adapter', () {
    test('script: sleep line, urgent stated, channels counted', () {
      final SukoonMorningVoiceSummaryV32 s =
          SukoonMorningVoiceSummaryV32.demo();
      expect(s.totalItems, 6);
      expect(s.urgentItems, 1);
      expect(s.isEmptyMorning, isFalse);
      expect(s.localeTag, 'ar-EG');
      expect(s.linesAr.first, contains('اتأخر ٣٠ دقيقة'));
      expect(s.scriptAr, contains('العاجل ما بيستناش الملخص أبدًا'));
      expect(s.scriptAr, contains('عروض المتجر'));
      expect(s.scriptAr, contains('اجتماع الساعة ١١ اتأكد'));
      expect(s.estimatedSeconds, greaterThan(0));
      expect(s.wordCount, greaterThan(20));
    });

    test('empty morning reads as empty, no invented news', () {
      final SukoonMorningVoiceSummaryV32 s =
          const SukoonMorningVoiceSummaryBuilderV32().build(
            plan: planFor(<double>[8]),
            items: const <SukoonMorningSummaryItemV32>[
              SukoonMorningSummaryItemV32(channelLabelAr: 'عروض', count: 0),
            ],
          );
      expect(s.isEmptyMorning, isTrue);
      expect(s.totalItems, 0);
      expect(s.scriptAr, contains('مفيش حاجة مستنية'));
      expect(s.scriptAr, isNot(contains('عاجل')));
    });

    test('mock adapter records and honestly speaks nothing', () async {
      final SukoonMockVoiceSummaryAdapterV32 adapter =
          SukoonMockVoiceSummaryAdapterV32();
      final SukoonVoiceSummaryResultV32 result = await adapter.speak(
        SukoonVoiceSummaryRequestV32(
          summary: SukoonMorningVoiceSummaryV32.demo(),
        ),
      );
      expect(result.spoken, isFalse);
      expect(result.simulated, isTrue);
      expect(result.adapterId, 'mock');
      expect(result.explanationAr, contains('ما نطقش صوت حقيقي'));
      expect(adapter.requests, hasLength(1));
    });

    test('voice summary + item JSON round-trip', () {
      final SukoonMorningVoiceSummaryV32 s =
          SukoonMorningVoiceSummaryV32.demo();
      final SukoonMorningVoiceSummaryV32 back =
          SukoonMorningVoiceSummaryV32.fromJson(
            jsonDecode(s.exportJson()) as Map<String, Object?>,
          );
      expect(back.linesAr, s.linesAr);
      expect(back.totalItems, s.totalItems);
      const SukoonMorningSummaryItemV32 item = SukoonMorningSummaryItemV32(
        channelLabelAr: 'شغل',
        count: 3,
        urgentCount: 1,
      );
      final SukoonMorningSummaryItemV32 itemBack =
          SukoonMorningSummaryItemV32.fromJson(item.toJson());
      expect(itemBack.count, 3);
      expect(itemBack.urgentCount, 1);
    });
  });

  group('month rule simulation', () {
    List<SukoonSimulatedNotification> monthNotifications() =>
        <SukoonSimulatedNotification>[
          for (int d = 0; d < 30; d++) ...<SukoonSimulatedNotification>[
            for (int i = 0; i < 2; i++)
              SukoonSimulatedNotification(
                appId: 'shop',
                channelId: 'promo',
                at: DateTime(2026, 12, 1 + d, 10 + i),
              ),
            if (d < 5)
              SukoonSimulatedNotification(
                appId: 'shop',
                channelId: 'promo',
                at: DateTime(2026, 12, 1 + d, 12),
                urgency: SukoonNotificationUrgency.urgent,
              ),
          ],
          // Other channel + outside window: reported, not counted.
          for (int i = 0; i < 3; i++)
            SukoonSimulatedNotification(
              appId: 'shop',
              channelId: 'news',
              at: DateTime(2026, 12, 2, 9),
            ),
          SukoonSimulatedNotification(
            appId: 'shop',
            channelId: 'promo',
            at: DateTime(2027, 1, 15, 9),
          ),
          SukoonSimulatedNotification(
            appId: 'shop',
            channelId: 'promo',
            at: DateTime(2026, 11, 30, 9),
          ),
        ];

    test('replay 30 days: proposed vs current, urgent always in', () {
      final SukoonRuleMonthSimulationV32 s =
          const SukoonChannelRuleMonthSimulatorV32().simulate(
            appId: 'shop',
            channelId: 'promo',
            channelLabelAr: 'عروض المتجر',
            proposedKind: SukoonChannelRuleKind.morningSummaryOnly,
            notifications: monthNotifications(),
            startAt: DateTime(2026, 12, 1),
          );
      expect(s.days, hasLength(30));
      expect(s.isForecast, isFalse);
      expect(s.proposed.delivered, 5); // urgent only
      expect(s.proposed.deferred, 60);
      expect(s.proposed.digested, 0);
      expect(s.current.delivered, 65);
      expect(s.urgentDelivered, 5);
      expect(s.current.urgentDelivered, 5);
      expect(s.interruptionDelta, -60);
      expect(s.outsideWindow, 2);
      expect(s.otherChannels, 3);
      expect(s.verdictAr, contains('شهر أهدى'));
      expect(s.explanationAr, contains('شهر حقيقي'));
      expect(s.explanationAr, contains('ما بتمسكش العاجل أبدًا'));
      expect(s.explanationAr, contains('لسه ما طبّقناش حاجة'));
    });

    test('weeks chunk 7/7/7/7/2 and sum to the month', () {
      final SukoonRuleMonthSimulationV32 s =
          const SukoonChannelRuleMonthSimulatorV32().simulate(
            appId: 'shop',
            channelId: 'promo',
            proposedKind: SukoonChannelRuleKind.weeklyDigestOnly,
            currentKind: SukoonChannelRuleKind.morningSummaryOnly,
            notifications: monthNotifications(),
            startAt: DateTime(2026, 12, 1),
          );
      expect(
        s.weeks.map((SukoonRuleMonthWeekV32 w) => w.dayCount).toList(),
        <int>[7, 7, 7, 7, 2],
      );
      expect(s.proposed.digested, 60);
      expect(s.current.deferred, 60);
      expect(s.interruptionDelta, 0);
      int weekDelivered = 0;
      for (final SukoonRuleMonthWeekV32 w in s.weeks) {
        weekDelivered += w.proposed.delivered;
      }
      expect(weekDelivered, s.proposed.delivered);
      expect(s.verdictAr, contains('نفس الشهر'));
    });

    test('forecast is labelled a forecast everywhere', () {
      final SukoonRuleMonthSimulationV32 s =
          SukoonRuleMonthSimulationV32.demo();
      expect(s.isForecast, isTrue);
      expect(s.total, 90); // 3/day x 30
      expect(s.urgentDelivered, 6); // 0.2/day x 30
      expect(s.proposed.delivered, 6);
      expect(s.proposed.deferred, 84);
      expect(s.verdictAr, contains('توقع'));
      expect(s.explanationAr, contains('توقع، مش شهر حصل فعلًا'));
      expect(s.copyLines.first, contains('توقع، مش شهر حصل'));
    });

    test('fractional forecast spreads by cumulative rounding', () {
      final SukoonRuleMonthSimulationV32 s =
          const SukoonChannelRuleMonthSimulatorV32().simulateForecast(
            appId: 'shop',
            channelId: 'promo',
            proposedKind: SukoonChannelRuleKind.deliverImmediately,
            expectedPerDay: 2.5,
            urgentPerDay: 99, // clamped to the total
            startAt: DateTime(2026, 12, 1),
          );
      expect(s.total, 75);
      expect(s.urgentDelivered, 75);
      expect(s.proposed.delivered, 75);
    });

    test('empty month says so', () {
      final SukoonRuleMonthSimulationV32 s =
          const SukoonChannelRuleMonthSimulatorV32().simulate(
            appId: 'shop',
            channelId: 'promo',
            channelLabelAr: 'عروض المتجر',
            proposedKind: SukoonChannelRuleKind.morningSummaryOnly,
            notifications: const <SukoonSimulatedNotification>[],
            startAt: DateTime(2026, 12, 1),
          );
      expect(s.sufficientData, isFalse);
      expect(s.days, hasLength(30));
      expect(s.verdictAr, contains('مفيش إشعارات'));
    });

    test('simulating a proposal applies nothing', () {
      final SukoonMorningLearningEngine engine = SukoonMorningLearningEngine(
        clock: () => DateTime(2026, 12, 26, 12),
      );
      for (int d = 1; d <= 8; d++) {
        engine.recordOutcome(
          appId: 'shop',
          channelId: 'promo',
          channelLabelAr: 'عروض المتجر',
          outcome: SukoonMorningOutcome.ignored,
          at: DateTime(2026, 12, 26 - d, 8),
        );
      }
      final List<SukoonChannelRuleProposal> proposals = engine.proposals(
        at: DateTime(2026, 12, 26, 12),
      );
      expect(proposals, isNotEmpty);
      expect(engine.ruleFor('shop', 'promo'), isNull);
      final SukoonRuleMonthSimulationV32 s =
          const SukoonChannelRuleMonthSimulatorV32().simulateProposal(
            engine: engine,
            proposal: proposals.first,
            notifications: monthNotifications(),
            startAt: DateTime(2026, 12, 1),
          );
      expect(s.days, hasLength(30));
      expect(s.urgentDelivered, 5);
      // The whole point: still nothing applied.
      expect(engine.ruleFor('shop', 'promo'), isNull);
      expect(engine.appliedRules, isEmpty);
    });

    test('month simulation JSON round-trips', () {
      final SukoonRuleMonthSimulationV32 s =
          SukoonRuleMonthSimulationV32.demo();
      final SukoonRuleMonthSimulationV32 back =
          SukoonRuleMonthSimulationV32.fromJson(
            jsonDecode(s.exportJson()) as Map<String, Object?>,
          );
      expect(back.days, hasLength(30));
      expect(back.weeks, hasLength(5));
      expect(back.proposed.deferred, s.proposed.deferred);
      expect(back.isForecast, isTrue);
      expect(back.verdictAr, s.verdictAr);
    });

    test('month audit input passes', () {
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(
        SukoonRuleMonthSimulationV32.demo().auditInput,
      );
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('lyrics parser (LRC + sections)', () {
    test('demo sheet: metadata, intro, verse, Arabic chorus', () {
      final SukoonParsedLyricsV32 p = SukoonParsedLyricsV32.demo();
      expect(p.title, 'أغنية تجريبية');
      expect(p.artist, 'صوتان');
      expect(p.sections, hasLength(3));
      expect(p.sections[0].kind, SukoonDuetSegmentKind.intro);
      expect(p.sections[0].labelAr, 'البداية');
      expect(p.sections[1].kind, SukoonDuetSegmentKind.verse);
      expect(p.sections[1].labelAr, 'الكوبليه ١');
      expect(p.sections[1].startMs, 10000);
      expect(p.sections[1].endMs, 30000);
      expect(p.sections[2].kind, SukoonDuetSegmentKind.chorus);
      expect(p.sections[2].labelAr, 'اللازمة');
      expect(p.sections[2].endMs, 60000);
      expect(p.sections[2].endIsEstimated, isFalse);
      expect(p.lines, hasLength(10));
      expect(p.ignoredLineCount, 0);
    });

    test('offset applies to every stamp; multi-stamp repeats', () {
      final SukoonParsedLyricsV32 p = const SukoonLyricsParserV32().parse(
        '[offset:+250]\n'
        '[Verse]\n'
        '[00:10.00][00:20.50] سطر بيتكرر\n'
        '[00:30] سطر تاني\n',
      );
      expect(p.offsetMs, 250);
      expect(p.sections, hasLength(1));
      expect(p.lines.map((SukoonLyricLineV32 l) => l.atMs).toList(), <double>[
        10250,
        20750,
        30250,
      ]);
      // No duration given: last end is the last stamp, flagged.
      expect(p.sections.single.endMs, 30250);
      expect(p.sections.single.endIsEstimated, isTrue);
    });

    test('inline section tag starts a section at that line', () {
      final SukoonParsedLyricsV32 p = const SukoonLyricsParserV32().parse(
        '[00:05.00] بداية\n'
        '[00:10.00] [Chorus] لازمة هنا\n'
        '[00:14.00] تكملة اللازمة\n',
        songDurationMs: 20000,
      );
      expect(p.sections, hasLength(2));
      expect(p.sections[1].kind, SukoonDuetSegmentKind.chorus);
      expect(p.sections[1].startMs, 10000);
      expect(p.sections[1].lines.first.text, 'لازمة هنا');
    });

    test('no markers: one whole-song section, warning stated', () {
      final SukoonParsedLyricsV32 p = const SukoonLyricsParserV32().parse(
        '[00:05.00] سطر\n[00:09.00] سطر تاني\n',
      );
      expect(p.sections, hasLength(1));
      expect(p.sections.single.labelAr, 'الأغنية كلها');
      expect(p.warningsAr.join(), contains('مفيش علامات أقسام'));
    });

    test('malformed and untimed lines warn, never crash', () {
      final SukoonParsedLyricsV32 p = const SukoonLyricsParserV32().parse(
        'سطر من غير توقيت\n'
        '[Verse 2]\n'
        '[00:10.00] سطر سليم\n'
        '[Chorus]\n',
      );
      expect(p.sections, hasLength(1));
      expect(p.sections.single.labelAr, 'الكوبليه ٢');
      expect(p.ignoredLineCount, 1);
      expect(p.warningsAr.join(), contains('من غير توقيت'));
      expect(p.warningsAr.join(), contains('مفيش بعده سطور'));
    });

    test('empty lyrics: no sections, warning, no invention', () {
      final SukoonParsedLyricsV32 p = const SukoonLyricsParserV32().parse('');
      expect(p.sections, isEmpty);
      expect(p.hasSections, isFalse);
      expect(p.warningsAr.join(), contains('مفيش سطور موقوتة'));
    });

    test('custom section keeps its written name', () {
      final (SukoonDuetSegmentKind kind, String label) =
          SukoonLyricsParserV32.describeSection('Solo');
      expect(kind, SukoonDuetSegmentKind.custom);
      expect(label, 'Solo');
      final (SukoonDuetSegmentKind kind2, String label2) =
          SukoonLyricsParserV32.describeSection('اللازمة ٢');
      expect(kind2, SukoonDuetSegmentKind.chorus);
      expect(label2, 'اللازمة ٢');
    });

    test('parsed lyrics JSON round-trips', () {
      final SukoonParsedLyricsV32 p = SukoonParsedLyricsV32.demo();
      final SukoonParsedLyricsV32 back = SukoonParsedLyricsV32.fromJson(
        jsonDecode(p.exportJson()) as Map<String, Object?>,
      );
      expect(back.sections, hasLength(3));
      expect(back.lines, hasLength(10));
      expect(back.sections[2].labelAr, 'اللازمة');
      expect(back.title, p.title);
    });
  });

  group('duet auto section alignment from lyrics', () {
    test('demo: taps auto-assigned, per-section offset/score', () {
      final SukoonLyricsAlignmentV32 a = SukoonLyricsAlignmentV32.demo();
      expect(a.sufficientData, isTrue);
      expect(a.assignments, hasLength(3));
      expect(a.assignments[1].referenceTapsMs, hasLength(4));
      expect(a.assignments[2].guestTapsMs, hasLength(4));
      expect(a.unassignedReferenceMs, isEmpty);
      expect(a.unassignedGuestMs, isEmpty);
      final SukoonDuetSegmentAlignment verse = a.segmented.segments[1];
      final SukoonDuetSegmentAlignment chorus = a.segmented.segments[2];
      expect(verse.localOffsetMs, closeTo(120, 1));
      expect(chorus.localOffsetMs, closeTo(180, 1));
      expect(verse.alignment.score, greaterThan(90));
      expect(chorus.verdictAr, contains('اللازمة'));
      expect(chorus.verdictAr, contains('متأخر'));
      expect(a.explanationAr, contains('اتوزعت النقرات'));
    });

    test('drifting chorus is visible beside a tight verse', () {
      final SukoonParsedLyricsV32 parsed = SukoonParsedLyricsV32.demo();
      final List<double> reference = <double>[
        for (final SukoonLyricLineV32 l in parsed.lines) l.atMs,
      ];
      // Guest tight in intro/verse; in the chorus it drifts
      // irregularly, so no single offset/drift fit rescues it.
      const List<double> chorusOffsets = <double>[100, 210, 130, 280];
      int chorusIndex = 0;
      final List<double> guest = <double>[
        for (final SukoonLyricLineV32 l in parsed.lines)
          l.atMs + (l.atMs >= 30000 ? chorusOffsets[chorusIndex++] : 0),
      ];
      final SukoonLyricsAlignmentV32 a = const SukoonLyricsSectionAlignerV32()
          .align(
            parsed: parsed,
            referenceTapsMs: reference,
            guestTapsMs: guest,
          );
      final SukoonDuetSegmentAlignment chorus = a.segmented.segments[2];
      expect(chorus.driftMsPerMinute, greaterThan(100));
      expect(a.worstSection!.segment.id, chorus.segment.id);
      expect(a.explanationAr, contains('أضعف جزء'));
    });

    test('taps outside every section are reported, not dropped', () {
      final SukoonParsedLyricsV32 parsed = SukoonParsedLyricsV32.demo();
      final SukoonLyricsAlignmentV32 a = const SukoonLyricsSectionAlignerV32()
          .align(
            parsed: parsed,
            referenceTapsMs: const <double>[10000, 14000, 999999],
            guestTapsMs: const <double>[10120, 14120, 500],
          );
      expect(a.unassignedReferenceMs, <double>[999999]);
      expect(a.unassignedGuestMs, <double>[500]);
      expect(a.explanationAr, contains('بره كل الأقسام'));
    });

    test('boundary grace assigns an early chorus tap to chorus', () {
      final SukoonParsedLyricsV32 parsed = SukoonParsedLyricsV32.demo();
      const SukoonLyricsSectionAlignerV32 strict =
          SukoonLyricsSectionAlignerV32();
      const SukoonLyricsSectionAlignerV32 grace = SukoonLyricsSectionAlignerV32(
        boundaryGraceMs: 500,
      );
      // 29.8s is inside the verse window [10s, 30s): grace must
      // not steal a tap an earlier section already contains.
      expect(strict.sectionForTap(parsed, 29800)!.labelAr, 'الكوبليه ١');
      expect(grace.sectionForTap(parsed, 29800)!.labelAr, 'الكوبليه ١');
      // Before the first section: grace reaches the intro start.
      expect(strict.sectionForTap(parsed, 1800), isNull);
      expect(grace.sectionForTap(parsed, 1800)!.labelAr, 'البداية');
    });

    test('too few taps: insufficient, no grade invented', () {
      final SukoonLyricsAlignmentV32 a = const SukoonLyricsSectionAlignerV32()
          .alignLyrics(
            lyrics: SukoonLyricsParserV32.demoLyrics,
            referenceTapsMs: const <double>[10000],
            guestTapsMs: const <double>[10100],
            songDurationMs: 60000,
          );
      expect(a.sufficientData, isFalse);
      expect(a.verdictAr, contains('مش كفاية'));
      expect(
        a.segmented.segments[1].grade,
        SukoonAlignmentGrade.insufficientData,
      );
    });

    test('alignment JSON round-trips through re-alignment', () {
      final SukoonLyricsAlignmentV32 a = SukoonLyricsAlignmentV32.demo();
      final SukoonLyricsAlignmentV32 back = SukoonLyricsAlignmentV32.fromJson(
        jsonDecode(a.exportJson()) as Map<String, Object?>,
      );
      expect(back.segmented.segments, hasLength(3));
      expect(
        back.segmented.segments[2].localOffsetMs,
        closeTo(a.segmented.segments[2].localOffsetMs, 0.01),
      );
      expect(back.verdictAr, a.verdictAr);
    });

    test('alignment audit input passes', () {
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(
        SukoonLyricsAlignmentV32.demo().auditInput,
      );
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('multitrack manifest + per-track WAV', () {
    SukoonPcmSamples samples(int frames, {double value = 0.25}) =>
        SukoonPcmSamples(
          sampleRate: 8000,
          channels: 1,
          interleaved: List<double>.filled(frames, value),
        );

    test('manifest offsets/gains from the fit; no samples = honest', () {
      final SukoonMultitrackManifestV32 m = SukoonMultitrackManifestV32.demo();
      expect(m.tracks, hasLength(5)); // ref + guest + 3 sections
      expect(m.trackById('reference')!.offsetMs, 0);
      // Guest ran late, so the correction shifts it earlier.
      expect(m.trackById('guest')!.offsetMs, lessThan(0));
      expect(m.trackById('guest')!.gainDb, -1);
      expect(m.exportableTracks, 0);
      expect(m.trackById('guest')!.problemAr, contains('مفيش عينات'));
      expect(m.explanationAr, contains('مستني عينات'));
    });

    test('with host samples tracks export real PCM16 WAV', () {
      const SukoonMultitrackManifestBuilderV32 builder =
          SukoonMultitrackManifestBuilderV32();
      final SukoonLyricsAlignmentV32 a = SukoonLyricsAlignmentV32.demo();
      // 60s at 8kHz mono for both takes.
      final SukoonPcmSamples ref = samples(480000);
      final SukoonPcmSamples guest = samples(480000, value: 0.5);
      final SukoonMultitrackManifestV32 m = builder.build(
        alignment: a,
        referenceSamples: ref,
        guestSamples: guest,
        includeSectionTracks: true,
      );
      expect(m.exportableTracks, 5);
      expect(m.trackById('reference')!.wavByteCount, 44 + 480000 * 2);
      final List<SukoonMultitrackWavExportV32> exports = builder.exportWavs(
        manifest: m,
        referenceSamples: ref,
        guestSamples: guest,
      );
      expect(exports, hasLength(5));
      for (final SukoonMultitrackWavExportV32 e in exports) {
        expect(e.sufficientData, isTrue, reason: e.trackId);
        final SukoonWavHeader? header = SukoonWavHeader.parse(e.bytes);
        expect(header, isNotNull);
        expect(header!.audioFormat, 1); // PCM
        expect(header.bitsPerSample, 16);
        expect(header.sampleRate, 8000);
      }
      // Chorus section track slices its window: 30s of audio.
      final SukoonMultitrackWavExportV32 chorus = exports.firstWhere(
        (SukoonMultitrackWavExportV32 e) => e.trackId == 'guest-section-3',
      );
      expect(chorus.result.header!.frameCount, closeTo(240000, 2000));
      // Guest gain -1dB is applied to the samples, not just noted.
      final SukoonMultitrackWavExportV32 guestExport = exports.firstWhere(
        (SukoonMultitrackWavExportV32 e) => e.trackId == 'guest',
      );
      final ByteData data = ByteData.sublistView(guestExport.bytes);
      final int first = data.getInt16(44, Endian.little);
      expect(first, closeTo(0.5 * 0.891 * 32767, 30));
    });

    test('missing samples export empty bytes with Arabic reason', () {
      const SukoonMultitrackManifestBuilderV32 builder =
          SukoonMultitrackManifestBuilderV32();
      final SukoonMultitrackManifestV32 m = SukoonMultitrackManifestV32.demo();
      final List<SukoonMultitrackWavExportV32> exports = builder.exportWavs(
        manifest: m,
      );
      for (final SukoonMultitrackWavExportV32 e in exports) {
        expect(e.sufficientData, isFalse);
        expect(e.bytes, isEmpty);
        expect(e.result.explanationAr, contains('عينات'));
      }
    });

    test('gain clamps to -24..+12 with a warning', () {
      final SukoonMultitrackManifestV32 m =
          const SukoonMultitrackManifestBuilderV32().build(
            alignment: SukoonLyricsAlignmentV32.demo(),
            guestGainDb: 30,
            referenceGainDb: -40,
          );
      expect(m.trackById('guest')!.gainDb, 12);
      expect(m.trackById('reference')!.gainDb, -24);
      expect(m.warningsAr.join(), contains('اتحدد'));
      expect(m.trackById('guest')!.gainLinear, closeTo(3.981, 0.01));
    });

    test('manifest JSON round-trips', () {
      final SukoonMultitrackManifestV32 m = SukoonMultitrackManifestV32.demo();
      final SukoonMultitrackManifestV32 back =
          SukoonMultitrackManifestV32.fromJson(
            jsonDecode(m.exportJson()) as Map<String, Object?>,
          );
      expect(back.tracks, hasLength(m.tracks.length));
      expect(
        back.trackById('guest')!.offsetMs,
        closeTo(m.trackById('guest')!.offsetMs, 0.001),
      );
      expect(back.titleAr, m.titleAr);
    });

    test('manifest audit input passes', () {
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(
        SukoonMultitrackManifestV32.demo().auditInput,
      );
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('seat allocator', () {
    test('next free seat is row-major and deterministic', () {
      final SukoonSeatAllocatorV32 a = SukoonSeatAllocatorV32.demo();
      expect(a.capacity, 60);
      expect(a.takenCount, 3);
      expect(a.remaining, 57);
      final SukoonSeatAssignmentV32 next = a.assignNext()!;
      expect(next.row, 1);
      expect(next.seat, 3);
      expect(a.isTaken(next), isTrue);
      expect(a.assignNext(preferredRow: 2)!.seat, 1);
    });

    test('specific seat, taken seat, release, full room', () {
      final SukoonSeatAllocatorV32 a = SukoonSeatAllocatorV32(
        rows: 1,
        seatsPerRow: 2,
      );
      const SukoonSeatAssignmentV32 s1 = SukoonSeatAssignmentV32(
        row: 1,
        seat: 1,
      );
      expect(a.assignSpecific(s1), isNotNull);
      expect(a.assignSpecific(s1), isNull); // already taken
      expect(
        a.assignSpecific(const SukoonSeatAssignmentV32(row: 9, seat: 1)),
        isNull,
      ); // outside the room
      expect(a.assignNext()!.seat, 2);
      expect(a.isFull, isTrue);
      expect(a.assignNext(), isNull); // reported, not overbooked
      expect(a.summaryAr, contains('الأوضة كملت'));
      expect(a.release(s1), isTrue);
      expect(a.assignNext()!.seat, 1);
    });

    test('bad seat and bad room throw Arabic reasons', () {
      expect(
        () => SukoonSeatAssignmentV32.checked(row: 0, seat: 3),
        throwsArgumentError,
      );
      expect(
        () => SukoonSeatAllocatorV32(rows: 0, seatsPerRow: 5),
        throwsArgumentError,
      );
    });

    test('allocator JSON round-trips', () {
      final SukoonSeatAllocatorV32 a = SukoonSeatAllocatorV32.demo();
      a.assignNext();
      final SukoonSeatAllocatorV32 back = SukoonSeatAllocatorV32.fromJson(
        jsonDecode(a.exportJson()) as Map<String, Object?>,
      );
      expect(back.takenCount, a.takenCount);
      expect(back.remaining, a.remaining);
    });
  });

  group('audience seat tickets (QR-H)', () {
    final DateTime issued = DateTime(2026, 12, 26, 18);
    final DateTime expires = DateTime(2026, 12, 26, 23);
    final DateTime during = DateTime(2026, 12, 26, 20);

    SukoonSeatTicketV32 ticket({
      String ticketId = 't-7',
      String roomId = 'room-a',
      int row = 3,
      int seat = 7,
    }) => SukoonSeatTicketV32.issue(
      ticketId: ticketId,
      roomId: roomId,
      seat: SukoonSeatAssignmentV32(row: row, seat: seat),
      issuedAt: issued,
      expiresAt: expires,
      nonce: 'n1',
    );

    test('payload carries seat and renders as QR-H', () {
      final SukoonSeatTicketV32 t = ticket();
      expect(t.payload, startsWith('sukoon-seat:v1:'));
      expect(t.payload.split(':'), hasLength(10));
      expect(t.tryQr, isNotNull);
      expect(t.qr.size, greaterThan(21));
      expect(t.seat.labelAr, 'صف ٣ · مقعد ٧');
      expect(SukoonSeatTicketV32.checksumNoteAr, contains('مش توقيع'));
    });

    test('valid ticket verifies with its seat named', () {
      final SukoonSeatTicketVerificationV32 v = sukoonVerifySeatTicketV32(
        ticket().payload,
        at: during,
        expectedRoomId: 'room-a',
        expectedSeat: const SukoonSeatAssignmentV32(row: 3, seat: 7),
      );
      expect(v.valid, isTrue);
      expect(v.seat!.row, 3);
      expect(v.reasonAr, contains('صف ٣'));
    });

    test('edited seat is tampering, caught before expiry', () {
      final List<String> parts = ticket().payload.split(':');
      parts[5] = '1'; // move to seat 1 without fixing checksum
      final SukoonSeatTicketVerificationV32 v = sukoonVerifySeatTicketV32(
        parts.join(':'),
        at: DateTime(2027, 1, 1), // also expired: tamper wins
      );
      expect(v.status, SukoonSeatTicketStatusV32.tampered);
      expect(v.reasonAr, contains('مش مطابقة'));
    });

    test('expired and not-yet-valid are distinct Arabic reasons', () {
      expect(
        sukoonVerifySeatTicketV32(
          ticket().payload,
          at: DateTime(2026, 12, 26, 23),
        ).status,
        SukoonSeatTicketStatusV32.expired,
      );
      expect(
        sukoonVerifySeatTicketV32(
          ticket().payload,
          at: DateTime(2026, 12, 26, 17),
        ).status,
        SukoonSeatTicketStatusV32.notYetValid,
      );
    });

    test('wrong room and wrong seat are distinct', () {
      expect(
        sukoonVerifySeatTicketV32(
          ticket().payload,
          at: during,
          expectedRoomId: 'room-b',
        ).status,
        SukoonSeatTicketStatusV32.wrongRoom,
      );
      final SukoonSeatTicketVerificationV32 v = sukoonVerifySeatTicketV32(
        ticket().payload,
        at: during,
        expectedSeat: const SukoonSeatAssignmentV32(row: 3, seat: 8),
      );
      expect(v.status, SukoonSeatTicketStatusV32.wrongSeat);
      expect(v.reasonAr, contains('مقعد تاني'));
    });

    test('malformed payloads and v31 payloads are not seat tickets', () {
      expect(
        sukoonVerifySeatTicketV32('hello', at: during).status,
        SukoonSeatTicketStatusV32.malformed,
      );
      final SukoonAudienceTicket old = SukoonAudienceTicket.issue(
        ticketId: 't-1',
        roomId: 'room-a',
        issuedAt: issued,
        expiresAt: expires,
      );
      expect(
        sukoonVerifySeatTicketV32(old.payload, at: during).status,
        SukoonSeatTicketStatusV32.malformed,
      );
    });

    test('issue validation throws Arabic reasons', () {
      expect(
        () => SukoonSeatTicketV32.issue(
          ticketId: '',
          roomId: 'room-a',
          seat: const SukoonSeatAssignmentV32(row: 1, seat: 1),
          issuedAt: issued,
          expiresAt: expires,
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonSeatTicketV32.issue(
          ticketId: 't',
          roomId: 'room-a',
          seat: const SukoonSeatAssignmentV32(row: 1, seat: 1),
          issuedAt: expires,
          expiresAt: issued,
        ),
        throwsArgumentError,
      );
    });

    test('ticket JSON round-trips; edited JSON is refused', () {
      final SukoonSeatTicketV32 t = SukoonSeatTicketV32.demo();
      final SukoonSeatTicketV32 back = SukoonSeatTicketV32.fromJson(
        jsonDecode(t.exportJson()) as Map<String, Object?>,
      );
      expect(back.payload, t.payload);
      expect(back.seat, t.seat);
      final Map<String, Object?> edited =
          jsonDecode(t.exportJson()) as Map<String, Object?>;
      (edited['seat']! as Map<String, Object?>)['seat'] = 1;
      expect(() => SukoonSeatTicketV32.fromJson(edited), throwsFormatException);
    });

    test('ticket audit input passes', () {
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(
        SukoonSeatTicketV32.demo().auditInput,
      );
      expect(result.passed, isTrue, reason: '${result.findings}');
    });
  });

  group('offline check-in ledger + sync merge', () {
    final DateTime issued = DateTime(2026, 12, 26, 18);
    final DateTime expires = DateTime(2026, 12, 26, 23);

    SukoonSeatTicketV32 ticket(
      String id, {
      String roomId = 'room-a',
      int row = 3,
      int seat = 7,
    }) => SukoonSeatTicketV32.issue(
      ticketId: id,
      roomId: roomId,
      seat: SukoonSeatAssignmentV32(row: row, seat: seat),
      issuedAt: issued,
      expiresAt: expires,
      nonce: 'n-$id',
    );

    SukoonCheckInLedgerV32 ledger(String device) => SukoonCheckInLedgerV32(
      roomId: 'room-a',
      deviceId: device,
      capacity: 60,
    );

    test('first check-in accepted offline, duplicate refused', () {
      final SukoonCheckInLedgerV32 l = ledger('door-a');
      final SukoonCheckInResultV32 first = l.checkInTicket(
        ticket('t-7'),
        at: DateTime(2026, 12, 26, 19, 5),
      );
      expect(first.accepted, isTrue);
      expect(first.record!.recordId, 'door-a:t-7');
      expect(first.reasonAr, contains('هيتزامن'));
      final SukoonCheckInResultV32 second = l.checkInTicket(
        ticket('t-7'),
        at: DateTime(2026, 12, 26, 19, 20),
      );
      expect(second.outcome, SukoonCheckInOutcomeV32.duplicate);
      expect(second.existingRecord!.recordId, 'door-a:t-7');
      expect(second.reasonAr, contains('أول دخول هو اللي بيتحسب'));
      expect(l.checkedInCount, 1);
      expect(l.duplicateAttempts, 1);
      expect(l.attempts, hasLength(2));
      expect(l.pendingSyncRecords, hasLength(1));
      expect(l.occupancyFraction, closeTo(1 / 60, 0.001));
    });

    test('same seat, different ticket: duplicate seat refused', () {
      final SukoonCheckInLedgerV32 l = ledger('door-a');
      l.checkInTicket(ticket('t-7'), at: DateTime(2026, 12, 26, 19, 5));
      final SukoonCheckInResultV32 r = l.checkInTicket(
        ticket('t-9'), // same seat 3/7
        at: DateTime(2026, 12, 26, 19, 10),
      );
      expect(r.outcome, SukoonCheckInOutcomeV32.duplicate);
      expect(r.reasonAr, contains('المقعد'));
      expect(l.checkedInCount, 1);
    });

    test('tampered, expired and wrong-room payloads rejected', () {
      final SukoonCheckInLedgerV32 l = ledger('door-a');
      final List<String> parts = ticket('t-7').payload.split(':');
      parts[4] = '1';
      expect(
        l.checkIn(parts.join(':'), at: DateTime(2026, 12, 26, 20)).outcome,
        SukoonCheckInOutcomeV32.rejected,
      );
      expect(
        l
            .checkInTicket(ticket('t-8', seat: 8), at: expires)
            .verification!
            .status,
        SukoonSeatTicketStatusV32.expired,
      );
      expect(
        l
            .checkInTicket(
              ticket('t-9', roomId: 'room-b', seat: 9),
              at: DateTime(2026, 12, 26, 20),
            )
            .verification!
            .status,
        SukoonSeatTicketStatusV32.wrongRoom,
      );
      expect(l.checkedInCount, 0);
      expect(l.rejectedAttempts, 3);
    });

    test('merge: first check-in wins, duplicate reported Arabic', () {
      final SukoonCheckInLedgerV32 a = ledger('door-a');
      a.checkInTicket(ticket('t-7'), at: DateTime(2026, 12, 26, 19, 5));
      final SukoonCheckInLedgerV32 b = ledger('door-b');
      b.checkInTicket(
        ticket('t-7'),
        at: DateTime(2026, 12, 26, 19, 12),
        gateLabelAr: 'الباب الجانبي',
      );
      b.checkInTicket(
        ticket('t-8', seat: 8),
        at: DateTime(2026, 12, 26, 19, 13),
        gateLabelAr: 'الباب الجانبي',
      );
      final SukoonCheckInMergeResultV32 merged = a.merge(b);
      expect(merged.ledger.checkedInCount, 2);
      expect(merged.acceptedRecords, hasLength(1));
      expect(merged.acceptedRecords.single.ticketId, 't-8');
      expect(merged.conflicts, hasLength(1));
      expect(merged.conflicts.single.keptRecord.deviceId, 'door-a');
      expect(merged.conflicts.single.rejectedRecord.deviceId, 'door-b');
      expect(merged.conflicts.single.reasonAr, contains('أول دخول بيكسب'));
      expect(merged.summaryAr, contains('اترفض ١ تكرار'));
      // Pure: originals unchanged.
      expect(a.checkedInCount, 1);
      expect(b.checkedInCount, 2);
    });

    test('merge seat conflict across doors; absorb applies it', () {
      final SukoonCheckInLedgerV32 a = ledger('door-a');
      a.checkInTicket(ticket('t-7'), at: DateTime(2026, 12, 26, 19, 5));
      final SukoonCheckInLedgerV32 b = ledger('door-b');
      // Different ticket, same seat, checked in earlier offline:
      // the earlier record wins even though it arrives second.
      b.checkInTicket(ticket('t-9'), at: DateTime(2026, 12, 26, 19, 1));
      final SukoonCheckInMergeResultV32 merged = a.absorb(b);
      expect(merged.conflicts, hasLength(1));
      expect(merged.conflicts.single.reasonAr, contains('تكرار مقعد'));
      expect(merged.conflicts.single.keptRecord.ticketId, 't-9');
      expect(a.checkedInCount, 1);
      expect(
        a
            .recordForSeat(const SukoonSeatAssignmentV32(row: 3, seat: 7))!
            .ticketId,
        't-9',
      );
    });

    test('merge sets wrong-room records aside; synced flag ORs', () {
      final SukoonCheckInLedgerV32 a = ledger('door-a');
      a.checkInTicket(ticket('t-7'), at: DateTime(2026, 12, 26, 19, 5));
      final SukoonCheckInLedgerV32 otherRoom = SukoonCheckInLedgerV32(
        roomId: 'room-b',
        deviceId: 'door-c',
      );
      otherRoom.checkInTicket(
        ticket('t-1', roomId: 'room-b', seat: 1),
        at: DateTime(2026, 12, 26, 19, 6),
      );
      final SukoonCheckInMergeResultV32 merged = a.merge(otherRoom);
      expect(merged.ledger.checkedInCount, 1);
      expect(merged.wrongRoomRecords, hasLength(1));
      expect(merged.summaryAr, contains('أوضة تانية'));

      // Same record on both devices, synced on one: kept synced.
      final SukoonCheckInLedgerV32 copy = SukoonCheckInLedgerV32.decode(
        a.exportJson(),
      );
      copy.markSynced(<String>['door-a:t-7']);
      final SukoonCheckInMergeResultV32 merged2 = a.merge(copy);
      expect(merged2.ledger.checkedInCount, 1);
      expect(merged2.conflicts, isEmpty);
      expect(merged2.ledger.pendingSyncRecords, isEmpty);
    });

    test('markSynced flips only known pending records', () {
      final SukoonCheckInLedgerV32 l = SukoonCheckInLedgerV32.demo();
      expect(l.checkedInCount, 1);
      expect(l.duplicateAttempts, 1);
      expect(l.markSynced(<String>['nope']), 0);
      expect(l.markSynced(<String>['door-a:demo-ticket-7']), 1);
      expect(l.markSynced(<String>['door-a:demo-ticket-7']), 0);
      expect(l.pendingSyncRecords, isEmpty);
    });

    test('demo merge reports the duplicate', () {
      final SukoonCheckInMergeResultV32 merged =
          SukoonCheckInLedgerV32.demoMerge();
      expect(merged.ledger.checkedInCount, 1);
      expect(merged.conflicts, hasLength(1));
      expect(merged.summaryAr, contains('أول دخول بيكسب'));
    });

    test('ledger JSON round-trips records and attempts', () {
      final SukoonCheckInLedgerV32 l = SukoonCheckInLedgerV32.demo();
      final SukoonCheckInLedgerV32 back = SukoonCheckInLedgerV32.decode(
        l.exportJson(),
      );
      expect(back.checkedInCount, 1);
      expect(back.attempts, hasLength(2));
      expect(back.records.single.seat.row, 3);
      expect(back.capacity, 60);
    });

    test('ledger + merge audit inputs pass', () {
      expect(
        SukoonSlopAudit.check(SukoonCheckInLedgerV32.demo().auditInput).passed,
        isTrue,
      );
      expect(
        SukoonSlopAudit.check(SukoonCheckInLedgerV32.demoMerge().auditInput)
            .passed,
        isTrue,
      );
    });
  });

  group('widgets (RTL smoke)', () {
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

    testWidgets('sleep-linked + voice cards render Arabic copy', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        Column(
          children: <Widget>[
            SukoonSleepLinkedSummaryCardV32(
              plan: SukoonSleepLinkedSummaryPlanV32.demo(),
              onApply: () {},
            ),
            SukoonMorningVoiceSummaryCardV32(
              summary: SukoonMorningVoiceSummaryV32.demo(),
              onSpeak: () {},
            ),
          ],
        ),
      );
      expect(find.textContaining('الملخص النهاردة'), findsWidgets);
      expect(find.textContaining('ملخص الصبح بالصوت'), findsOneWidget);
      expect(find.text('اقراه بصوت'), findsOneWidget);
    });

    testWidgets('month simulation card shows forecast label + weeks', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        SukoonRuleMonthSimulationCardV32(
          simulation: SukoonRuleMonthSimulationV32.demo(),
          onApply: () {},
        ),
      );
      expect(find.textContaining('توقع، مش شهر حصل'), findsWidgets);
      expect(find.textContaining('الأسبوع ٥'), findsOneWidget);
      expect(find.text('طبّق القاعدة'), findsOneWidget);
    });

    testWidgets('lyrics alignment + manifest cards render', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        Column(
          children: <Widget>[
            SukoonLyricsAlignmentCardV32(
              alignment: SukoonLyricsAlignmentV32.demo(),
            ),
            SukoonMultitrackManifestCardV32(
              manifest: SukoonMultitrackManifestV32.demo(),
            ),
          ],
        ),
      );
      expect(find.textContaining('محاذاة الدويتو من الكلمات'), findsWidgets);
      expect(find.textContaining('اللازمة'), findsWidgets);
      expect(find.textContaining('بيان التراكات'), findsWidgets);
      expect(find.textContaining('مستني عينات'), findsWidgets);
    });

    testWidgets('seat ticket + ledger cards render QR and counts', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        Column(
          children: <Widget>[
            SukoonSeatTicketCardV32(ticket: SukoonSeatTicketV32.demo()),
            SukoonCheckInLedgerCardV32(
              ledger: SukoonCheckInLedgerV32.demo(),
              mergeResult: SukoonCheckInLedgerV32.demoMerge(),
            ),
          ],
        ),
      );
      expect(find.textContaining('صف ٣ · مقعد ٧'), findsWidgets);
      expect(find.textContaining('مش توقيع'), findsWidgets);
      expect(find.textContaining('سجل دخول الأوضة'), findsWidgets);
    });
  });
}
