// Sukoon UI v29 (part B) tests: voice learning -> scheduling +
// morning summary, rehearsal room sync model, QR level H with
// centre seed (structure + format-info EC bits + capacities),
// App Links hosting check, demo hub smoke.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v27/sukoon_smart_v27.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_smart_v28.dart';
import 'package:sukoon_ui/src/sukoon/v29/sukoon_smart_v29.dart';

import '../example/lib/v29_smart_screens.dart';

/// Promo history at 9am: 6 dismissed, 4 opened -> p ~= 0.58 (defer).
SukoonRejectionPredictor mixedPredictor() {
  final SukoonRejectionPredictor p = SukoonRejectionPredictor(
    clock: () => DateTime(2026, 12, 26, 9),
  );
  for (int d = 1; d <= 10; d++) {
    p.record(
      SukoonRejectionEvent(
        appId: 'shop',
        channelId: 'promo',
        at: DateTime(2026, 12, 26 - d, 9),
        outcome: d <= 6
            ? SukoonNotificationOutcome.dismissed
            : SukoonNotificationOutcome.opened,
      ),
    );
  }
  return p;
}

SukoonVoiceScheduler schedulerAt(DateTime at) => SukoonVoiceScheduler(
  predictor: mixedPredictor(),
  learner: SukoonFeedbackLearner(clock: () => at),
  clock: () => at,
);

const SukoonIncomingNotification promo = SukoonIncomingNotification(
  id: 'promo-1',
  appId: 'shop',
  channelId: 'promo',
  titleAr: 'خصم ٥٠٪ على كل حاجة',
);

const SukoonAppLinkConfig linkConfig = SukoonAppLinkConfig(
  domain: 'links.example.com',
  androidPackage: 'com.example.sukoon',
  sha256CertFingerprints: <String>[
    'AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:'
        'AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99',
  ],
  iosTeamId: 'ABCDE12345',
  iosBundleId: 'com.example.sukoon',
);

void main() {
  group('voice learning -> scheduling', () {
    test('mixed history defers to a better hour with Arabic reason', () {
      final SukoonVoiceScheduleDecision d = schedulerAt(
        DateTime(2026, 12, 26, 9),
      ).decide(promo);
      expect(d.action, SukoonRejectionAction.deferToBetterHour);
      expect(d.deliverAt.hour, 10);
      expect(d.biasApplied, 0);
      expect(d.explanationAr, contains('هيتأجل'));
    });

    test('«مش مهم» twice pushes the same notification to digest', () {
      final SukoonVoiceScheduler s = schedulerAt(DateTime(2026, 12, 26, 9));
      s.learnAndDecide('مش مهم', promo);
      final SukoonVoiceScheduleOutcome out = s.learnAndDecide('مش مهم', promo);
      expect(out.decision.action, SukoonRejectionAction.addToDigest);
      expect(out.decision.biasApplied, greaterThan(0.2));
      expect(out.decision.deliverAt.hour, 7); // morning digest
      expect(out.decision.explanationAr, contains('مش مهم'));
    });

    test('«ده مهم» pulls a deferral back to deliver-now', () {
      final SukoonVoiceScheduler s = schedulerAt(DateTime(2026, 12, 26, 9));
      final SukoonVoiceScheduleOutcome out = s.learnAndDecide('ده مهم', promo);
      expect(out.decision.action, SukoonRejectionAction.deliverNow);
      expect(out.decision.biasApplied, lessThan(0));
      expect(out.decision.explanationAr, contains('ده مهم'));
    });

    test('unknown phrase changes nothing and bias stays zero', () {
      final SukoonVoiceScheduler s = schedulerAt(DateTime(2026, 12, 26, 9));
      final SukoonVoiceScheduleOutcome out = s.learnAndDecide(
        'الجو حلو النهاردة',
        promo,
      );
      expect(out.learning.parse.intent, SukoonFeedbackIntent.unknown);
      expect(out.decision.biasApplied, 0);
      expect(out.decision.action, SukoonRejectionAction.deferToBetterHour);
    });

    test('quiet hours hold non-urgent for the morning digest', () {
      final SukoonVoiceScheduleDecision d = schedulerAt(
        DateTime(2026, 12, 26, 1, 30),
      ).decide(promo);
      expect(d.action, SukoonRejectionAction.addToDigest);
      expect(d.inQuietHours, isTrue);
      expect(d.deliverAt, DateTime(2026, 12, 26, 7));
      expect(d.explanationAr, contains('ساعات الهدوء'));
    });

    test('urgent always delivers, quiet hours and voice included', () {
      final SukoonVoiceScheduler s = schedulerAt(DateTime(2026, 12, 26, 2));
      const SukoonIncomingNotification urgent = SukoonIncomingNotification(
        id: 'bank-1',
        appId: 'shop',
        channelId: 'promo',
        titleAr: 'تنبيه أمان',
        urgency: SukoonNotificationUrgency.urgent,
      );
      s.learnAndDecide('متزعجنيش تاني', urgent);
      final SukoonVoiceScheduleDecision d = s.decide(urgent);
      expect(d.action, SukoonRejectionAction.deliverNow);
      expect(d.urgentOverride, isTrue);
      expect(d.explanationAr, contains('عاجل'));
    });

    test('nextHour rolls to tomorrow when the hour passed', () {
      expect(
        SukoonVoiceScheduler.nextHour(DateTime(2026, 12, 26, 9), 7),
        DateTime(2026, 12, 27, 7),
      );
      expect(
        SukoonVoiceScheduler.nextHour(DateTime(2026, 12, 26, 6), 7),
        DateTime(2026, 12, 26, 7),
      );
    });
  });

  group('morning summary ledger', () {
    SukoonScheduleLedger nightLedger() {
      final SukoonVoiceScheduler s = schedulerAt(DateTime(2026, 12, 26, 1, 30));
      final SukoonScheduleLedger ledger = SukoonScheduleLedger();
      ledger.record(
        s.decide(
          const SukoonIncomingNotification(
            id: 'news-1',
            appId: 'news',
            channelId: 'headlines',
            titleAr: 'عناوين آخر الليل',
          ),
          at: DateTime(2026, 12, 26, 1, 30),
        ),
      );
      ledger.record(
        s.decide(
          const SukoonIncomingNotification(
            id: 'bank-1',
            appId: 'bank',
            channelId: 'alerts',
            titleAr: 'تنبيه أمان من البنك',
            urgency: SukoonNotificationUrgency.urgent,
          ),
          at: DateTime(2026, 12, 26, 3),
        ),
      );
      return ledger;
    }

    test('names what was deferred and what needs attention', () {
      final SukoonMorningVoiceSummary summary = nightLedger().morningSummary(
        at: DateTime(2026, 12, 26, 7, 5),
      );
      expect(summary.deferred.length, 1);
      expect(summary.deliveredCount, 1);
      expect(summary.heroLineAr, contains('أجّلنا 1'));
      expect(summary.deferredLineAr, contains('عناوين آخر الليل'));
      // Urgent delivered + the held item now due at 7:00.
      expect(summary.needsAttention.length, 2);
      expect(summary.attentionLineAr, contains('تنبيه أمان من البنك'));
    });

    test('empty ledger says the night was quiet', () {
      final SukoonMorningVoiceSummary summary = SukoonScheduleLedger()
          .morningSummary(at: DateTime(2026, 12, 26, 7));
      expect(summary.heroLineAr, contains('ليلة هادية'));
      expect(summary.needsAttention, isEmpty);
    });

    test('encode/decode round-trips and skips corrupt rows', () {
      final SukoonScheduleLedger ledger = nightLedger();
      final SukoonScheduleLedger back = SukoonScheduleLedger.decode(
        ledger.encode(),
      );
      expect(back.decisions.length, 2);
      expect(back.decisions.first.notification.titleAr, 'عناوين آخر الليل');
      expect(
        SukoonScheduleLedger.decode('{"decisions":[42]}').decisions,
        isEmpty,
      );
      expect(SukoonScheduleLedger.decode('not json').decisions, isEmpty);
    });

    test('pruneBefore drops shown decisions', () {
      final SukoonScheduleLedger ledger = nightLedger();
      expect(ledger.pruneBefore(DateTime(2026, 12, 26, 7)), 2);
      expect(ledger.decisions, isEmpty);
    });
  });

  group('rehearsal room', () {
    SukoonRehearsalRoomState room(double partnerDrift) =>
        SukoonRehearsalRoomState(
          phase: SukoonRehearsalPhase.countIn,
          bpm: 90,
          currentBeat: 1,
          singers: <SukoonRehearsalSinger>[
            const SukoonRehearsalSinger(
              id: 'me',
              nameAr: 'انت',
              partAr: 'اللحن الأساسي',
              driftMs: -6,
              isLocal: true,
              ready: true,
            ),
            SukoonRehearsalSinger(
              id: 'partner',
              nameAr: 'ليان',
              partAr: 'هارموني فوق',
              driftMs: partnerDrift,
              ready: true,
            ),
          ],
        );

    test('spread, quality and canStart follow the drift', () {
      expect(room(10).spreadMs, 16);
      expect(room(10).syncQuality, SukoonClockSyncQuality.excellent);
      expect(room(10).canStart, isTrue);
      expect(room(55).syncQuality, SukoonClockSyncQuality.fair);
      expect(room(140).syncQuality, SukoonClockSyncQuality.poor);
      expect(room(140).canStart, isFalse);
      expect(room(140).verdictAr, contains('هيتسمع'));
    });

    test('count-in remaining and labels', () {
      expect(room(10).countInRemaining, 3);
      expect(room(10).countInLabelAr, contains('العدّ'));
      expect(room(10).singers[1].driftLabelAr, contains('متأخر 10'));
      expect(room(10).singers[0].driftLabelAr, contains('سابق 6'));
    });

    test('measuring estimate blocks a quality claim', () {
      const SukoonRehearsalRoomState state = SukoonRehearsalRoomState(
        singers: <SukoonRehearsalSinger>[
          SukoonRehearsalSinger(
            id: 'me',
            nameAr: 'انت',
            partAr: 'لحن',
            ready: true,
            estimate: SukoonClockSyncEstimate(
              offsetMs: 0,
              driftPpm: 0,
              bestRttMs: 40,
              jitterMs: 2,
              uncertaintyMs: 999,
              sampleCount: 1,
              usedSampleCount: 1,
              atClientMs: 0,
            ),
          ),
        ],
      );
      expect(state.syncQuality, SukoonClockSyncQuality.measuring);
      expect(state.canStart, isFalse);
      expect(state.verdictAr, contains('لسه بنقيس'));
    });

    testWidgets('room card renders verdict, beats and singers', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: SukoonRehearsalRoomCard(state: room(24))),
          ),
        ),
      );
      expect(find.textContaining('مزامنة'), findsWidgets);
      expect(find.textContaining('ليان'), findsOneWidget);
      expect(find.textContaining('متأخر 24'), findsOneWidget);
    });
  });

  group('QR level H', () {
    test('byte capacities match the spec table for versions 1-20', () {
      const List<int> expected = <int>[
        7,
        14,
        24,
        34,
        44,
        58,
        64,
        84,
        98,
        119,
        137,
        155,
        177,
        194,
        220,
        250,
        280,
        310,
        338,
        382,
      ];
      for (int v = 1; v <= 20; v++) {
        expect(SukoonQrCodeH.byteCapacityForVersion(v), expected[v - 1]);
      }
    });

    test('version auto-selects at capacity boundaries', () {
      expect(SukoonQrCodeH.encode('a' * 7).version, 1);
      expect(SukoonQrCodeH.encode('a' * 8).version, 2);
      expect(SukoonQrCodeH.encode('a' * 119).version, 10);
      expect(SukoonQrCodeH.encode('a' * 120).version, 11);
      expect(SukoonQrCodeH.encode('a' * 382).version, 20);
      expect(SukoonQrCodeH.tryEncode('a' * 383), isNull);
      expect(
        () => SukoonQrCodeH.encode('a' * 383),
        throwsA(isA<SukoonQrHTooLargeException>()),
      );
    });

    test('format info in the matrix decodes to EC level H (0b10)', () {
      for (final String payload in <String>[
        'hi',
        'https://links.example.com/playlist/weekly',
        'x' * 200,
        'قائمة الأسبوع',
      ]) {
        final SukoonQrCodeH qr = SukoonQrCodeH.encode(payload);
        expect(
          SukoonQrCodeH.decodeFormatEcBits(qr.modules),
          0x2,
          reason: payload,
        );
        expect(qr.size, qr.version * 4 + 17);
      }
      // And level M from v28 really is a different matrix/level.
      final SukoonQrCode m = SukoonQrCode.encode('hi');
      expect(SukoonQrCodeH.decodeFormatEcBits(m.modules), 0x0);
    });

    test('function patterns: finders, timing, dark module', () {
      final SukoonQrCodeH qr = SukoonQrCodeH.encode('sukoon');
      // Finder centres and corners.
      expect(qr.isDark(3, 3), isTrue);
      expect(qr.isDark(0, 0), isTrue);
      expect(qr.isDark(1, 1), isFalse);
      expect(qr.isDark(qr.size - 4, 3), isTrue);
      expect(qr.isDark(3, qr.size - 4), isTrue);
      // Timing alternates.
      expect(qr.isDark(8, 6), isTrue);
      expect(qr.isDark(9, 6), isFalse);
      // Dark module always set.
      expect(qr.isDark(8, qr.size - 8), isTrue);
    });

    test('deterministic, and forced mask is honoured', () {
      final SukoonQrCodeH a = SukoonQrCodeH.encode('sukoon-ui');
      final SukoonQrCodeH b = SukoonQrCodeH.encode('sukoon-ui');
      expect(a.modules, b.modules);
      expect(a.mask, b.mask);
      final SukoonQrCodeH forced = SukoonQrCodeH.encode(
        'sukoon-ui',
        forceMask: 5,
      );
      expect(forced.mask, 5);
      expect(SukoonQrCodeH.decodeFormatEcBits(forced.modules), 0x2);
    });

    test('seed badge fraction clamps to the 20% ceiling', () {
      final SukoonQrCodeH qr = SukoonQrCodeH.encode('sukoon');
      expect(
        SukoonQrSeedView(qr: qr, logoFraction: 0.5).effectiveLogoFraction,
        SukoonQrSeedView.maxLogoFraction,
      );
      expect(
        SukoonQrSeedView(qr: qr, logoFraction: 0.18).logoModules,
        closeTo(0.18 * qr.size, 0.001),
      );
    });

    testWidgets('seed card renders code and honest note', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SingleChildScrollView(
                child: SukoonQrSeedCard(
                  qr: SukoonQrCodeH.encode(
                    'https://links.example.com/playlist/weekly',
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(SukoonQrSeedView), findsOneWidget);
      expect(find.textContaining('تصحيح H'), findsWidgets);
    });
  });

  group('hosting check', () {
    test('generated files hosted correctly pass clean', () {
      final SukoonHostingCheckReport
      report = SukoonAppLinksHostingCheck.checkBoth(
        assetLinksUrl: 'https://links.example.com/.well-known/assetlinks.json',
        assetLinksBody: SukoonAppLinks.assetLinksJson(linkConfig),
        assetLinksContentType: 'application/json',
        aasaUrl:
            'https://links.example.com/.well-known/apple-app-site-association',
        aasaBody: SukoonAppLinks.appleAppSiteAssociation(linkConfig),
        aasaContentType: 'application/json',
        expected: linkConfig,
      );
      expect(report.errorCount, 0, reason: report.verdictAr);
      expect(report.isReady, isTrue);
      expect(report.verdictAr, contains('سليمة'));
    });

    test('http + wrong path + HTML body are named errors', () {
      final SukoonHostingCheckReport report =
          SukoonAppLinksHostingCheck.checkAssetLinks(
            url: 'http://links.example.com/assetlinks.json',
            body: '<html><body>Not found</body></html>',
            contentType: 'text/html',
            expected: linkConfig,
          );
      expect(report.isReady, isFalse);
      expect(report.errorCount, greaterThanOrEqualTo(3));
      final String titles = report.findings.map((f) => f.titleAr).join(' ');
      expect(titles, contains('مش https'));
      expect(titles, contains('HTML'));
    });

    test('wrong package and bad fingerprint fail with fixes', () {
      final SukoonHostingCheckReport report =
          SukoonAppLinksHostingCheck.checkAssetLinks(
            url: 'https://links.example.com/.well-known/assetlinks.json',
            body:
                '[{"relation":["delegate_permission/common.handle_all_urls"],'
                '"target":{"namespace":"android_app",'
                '"package_name":"com.other.app",'
                '"sha256_cert_fingerprints":["AB:CD"]}}]',
            contentType: 'application/json',
            expected: linkConfig,
          );
      expect(report.isReady, isFalse);
      final String all = report.findings
          .map((f) => '${f.titleAr} ${f.detailAr} ${f.fixAr ?? ''}')
          .join(' ');
      expect(all, contains('مش مطابق'));
      expect(all, contains('بصمة'));
    });

    test('AASA wrong appID and uncovered path fail', () {
      final SukoonHostingCheckReport
      report = SukoonAppLinksHostingCheck.checkAppleAppSiteAssociation(
        url: 'https://links.example.com/.well-known/apple-app-site-association',
        body:
            '{"applinks":{"details":[{"appIDs":["ZZZZZ99999.com.other"],'
            '"components":[{"/":"/other/*"}]}]}}',
        contentType: 'application/json',
        expected: linkConfig,
      );
      expect(report.isReady, isFalse);
      expect(report.errorCount, greaterThanOrEqualTo(2));
    });

    test('missing platform is a warning, not silent success', () {
      final SukoonHostingCheckReport report =
          SukoonAppLinksHostingCheck.checkBoth(
            assetLinksUrl:
                'https://links.example.com/.well-known/assetlinks.json',
            assetLinksBody: SukoonAppLinks.assetLinksJson(linkConfig),
            assetLinksContentType: 'application/json',
            expected: linkConfig,
          );
      expect(report.isReady, isTrue);
      expect(report.warningCount, greaterThanOrEqualTo(1));
      expect(report.verdictAr, contains('تنبيه'));
    });

    test('malformed JSON and empty body are errors, never throws', () {
      for (final String body in <String>['', '{oops', '[]', '42']) {
        final SukoonHostingCheckReport report =
            SukoonAppLinksHostingCheck.checkAssetLinks(
              url: 'https://links.example.com/.well-known/assetlinks.json',
              body: body,
              contentType: 'application/json',
            );
        expect(report.isReady, isFalse, reason: body);
      }
    });
  });

  group('demo hub', () {
    testWidgets('hub lists four entries and opens voice screen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: SukoonV29SmartHubScreen()),
          ),
        ),
      );
      expect(find.textContaining('سكون ٢٩'), findsOneWidget);
      await tester.tap(find.textContaining('كلامك بيجدول'));
      await tester.pumpAndSettle();
      expect(find.byType(SukoonVoiceScheduleCard), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byType(SukoonMorningVoiceCard),
        200,
      );
      expect(find.byType(SukoonMorningVoiceCard), findsOneWidget);
    });
  });
}
