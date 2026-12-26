// Sukoon UI v28 (part C) tests: Arabic voice-feedback learning,
// duet clock-sync estimation, pure-Dart QR (structure + format BCH
// + codeword round-trip), App Links generators, deflate ZIP,
// flutter-create plan, APK smoke result model, demo hub smoke.
//
// QR correctness note: beyond these structural tests, the encoder
// was cross-verified during development by rendering matrices for
// every version 1-20 at byte capacity and decoding them with an
// independent decoder (zxing-cpp): 20/20 decoded to the payload.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_project_gen_v26.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_smart_v26.dart';
import 'package:sukoon_ui/src/sukoon/v27/sukoon_project_zip_v27.dart';
import 'package:sukoon_ui/src/sukoon/v27/sukoon_smart_v27.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_project_deflate_v28.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_smart_v28.dart';

import '../example/lib/v28_smart_screens.dart';

SukoonRejectionPredictor seededPredictor() {
  final SukoonRejectionPredictor p = SukoonRejectionPredictor(
    clock: () => DateTime(2026, 12, 26, 9),
  );
  for (int d = 1; d <= 8; d++) {
    final DateTime day = DateTime(2026, 12, 26).subtract(Duration(days: d));
    p.record(
      SukoonRejectionEvent(
        appId: 'shop',
        channelId: 'promo',
        at: DateTime(day.year, day.month, day.day, 9),
        outcome: d.isEven
            ? SukoonNotificationOutcome.rejected
            : SukoonNotificationOutcome.dismissed,
      ),
    );
  }
  return p;
}

SukoonWeeklySharePlaylist demoPlaylist() => SukoonWeeklySharePlaylist(
  titleAr: 'قائمة الأسبوع',
  tracks: const <SukoonShareTrack>[
    SukoonShareTrack(id: 't1', titleAr: 'ليل', artistAr: 'ليان'),
    SukoonShareTrack(id: 't2', titleAr: 'بحر', artistAr: 'عمر'),
  ],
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
  group('voice feedback parser', () {
    test('parses the three canonical phrases', () {
      expect(
        SukoonFeedbackParser.parse('مش مهم').intent,
        SukoonFeedbackIntent.notImportant,
      );
      expect(
        SukoonFeedbackParser.parse('ابعته بعدين').intent,
        SukoonFeedbackIntent.deferLater,
      );
      expect(
        SukoonFeedbackParser.parse('ده مهم').intent,
        SukoonFeedbackIntent.important,
      );
    });

    test('negation wins: مش مهم is never read as مهم', () {
      final SukoonFeedbackParse p = SukoonFeedbackParser.parse(
        'لا ده مش مهم خالص',
      );
      expect(p.intent, SukoonFeedbackIntent.notImportant);
    });

    test('متأجلهوش means important, not defer', () {
      expect(
        SukoonFeedbackParser.parse('متأجلهوش').intent,
        SukoonFeedbackIntent.important,
      );
    });

    test('normalizes diacritics, hamza, ة and ى', () {
      expect(SukoonFeedbackParser.normalize('أجِّلْه'), 'اجله');
      expect(
        SukoonFeedbackParser.parse('أجّله لبكره').intent,
        SukoonFeedbackIntent.deferLater,
      );
      expect(
        SukoonFeedbackParser.parse('دي مهمة جدًا!').intent,
        SukoonFeedbackIntent.important,
      );
    });

    test('mute phrase and unknown text', () {
      expect(
        SukoonFeedbackParser.parse('متزعجنيش تاني').intent,
        SukoonFeedbackIntent.muteChannel,
      );
      final SukoonFeedbackParse unknown = SukoonFeedbackParser.parse(
        'الجو حلو النهاردة',
      );
      expect(unknown.intent, SukoonFeedbackIntent.unknown);
      expect(unknown.confidence, 0);
      expect(unknown.explanationAr, contains('مفيش حاجة اتغيرت'));
    });

    test('exact phrase is more confident than a lone keyword', () {
      expect(
        SukoonFeedbackParser.parse('ده مهم').confidence,
        greaterThan(SukoonFeedbackParser.parse('الموضوع مهم فعلا').confidence),
      );
    });
  });

  group('feedback learner', () {
    test('مش مهم raises bias, ده مهم lowers it, with Arabic explanation', () {
      final SukoonFeedbackLearner learner = SukoonFeedbackLearner(
        clock: () => DateTime(2026, 12, 26, 9),
      );
      final SukoonFeedbackLearningResult r1 = learner.learn(
        text: 'مش مهم',
        appId: 'shop',
        channelId: 'promo',
      );
      expect(r1.biasAfter, greaterThan(0.1));
      expect(r1.explanationAr, contains('بيقل للنص'));
      final SukoonFeedbackLearningResult r2 = learner.learn(
        text: 'ده مهم',
        appId: 'shop',
        channelId: 'promo',
      );
      expect(r2.biasAfter, lessThan(r1.biasAfter));
    });

    test('bias decays with the half-life', () {
      final DateTime t0 = DateTime(2026, 12, 26, 9);
      final SukoonFeedbackLearner learner = SukoonFeedbackLearner(
        halfLifeDays: 14,
        clock: () => t0,
      );
      learner.learn(text: 'مش مهم', appId: 'shop', channelId: 'promo');
      final double now = learner.biasFor('shop', 'promo', at: t0);
      final double later = learner.biasFor(
        'shop',
        'promo',
        at: t0.add(const Duration(days: 14)),
      );
      expect(later, closeTo(now / 2, 0.001));
      final double muchLater = learner.biasFor(
        'shop',
        'promo',
        at: t0.add(const Duration(days: 140)),
      );
      expect(muchLater.abs(), lessThan(0.001));
    });

    test('bias is clamped no matter how often the user repeats', () {
      final SukoonFeedbackLearner learner = SukoonFeedbackLearner(
        clock: () => DateTime(2026, 12, 26, 9),
      );
      for (int i = 0; i < 20; i++) {
        learner.learn(text: 'متزعجنيش تاني', appId: 'shop', channelId: 'promo');
      }
      expect(learner.biasFor('shop', 'promo'), SukoonFeedbackLearner.maxBias);
    });

    test('unknown feedback changes nothing', () {
      final SukoonFeedbackLearner learner = SukoonFeedbackLearner(
        clock: () => DateTime(2026, 12, 26, 9),
      );
      final SukoonFeedbackLearningResult r = learner.learn(
        text: 'تمام ماشي',
        appId: 'shop',
        channelId: 'promo',
      );
      expect(r.delta, 0);
      expect(learner.biases, isEmpty);
    });

    test('adjusted prediction moves with bias; urgent never suppressed', () {
      final SukoonRejectionPredictor predictor = seededPredictor();
      final SukoonFeedbackLearner learner = SukoonFeedbackLearner(
        clock: () => DateTime(2026, 12, 26, 9),
      );
      final SukoonAdjustedPrediction before = learner.predictAdjusted(
        predictor,
        appId: 'shop',
        channelId: 'promo',
        at: DateTime(2026, 12, 26, 9),
      );
      learner.learn(text: 'ده مهم', appId: 'shop', channelId: 'promo');
      learner.learn(text: 'ده مهم', appId: 'shop', channelId: 'promo');
      final SukoonAdjustedPrediction after = learner.predictAdjusted(
        predictor,
        appId: 'shop',
        channelId: 'promo',
        at: DateTime(2026, 12, 26, 9),
      );
      expect(after.adjustedProbability, lessThan(before.adjustedProbability));
      expect(after.explanationAr, contains('كلامك السابق'));

      // Even maximal negative learning cannot suppress urgent, and
      // maximal positive learning cannot either.
      for (int i = 0; i < 10; i++) {
        learner.learn(
          text: 'متزعجنيش تاني',
          appId: 'shop',
          channelId: 'promo',
          urgency: SukoonNotificationUrgency.urgent,
        );
      }
      final SukoonAdjustedPrediction urgent = learner.predictAdjusted(
        predictor,
        appId: 'shop',
        channelId: 'promo',
        urgency: SukoonNotificationUrgency.urgent,
        at: DateTime(2026, 12, 26, 9),
      );
      expect(urgent.action, SukoonRejectionAction.deliverNow);
      expect(urgent.urgentOverride, isTrue);
      expect(urgent.explanationAr, contains('عاجل'));
    });

    test('urgent feedback result states delivery was never at risk', () {
      final SukoonFeedbackLearner learner = SukoonFeedbackLearner(
        clock: () => DateTime(2026, 12, 26, 9),
      );
      final SukoonFeedbackLearningResult r = learner.learn(
        text: 'مش مهم',
        appId: 'bank',
        channelId: 'otp',
        urgency: SukoonNotificationUrgency.urgent,
      );
      expect(r.urgentProtected, isTrue);
      expect(r.explanationAr, contains('العاجل برّه التعلم'));
    });

    test('encode/decode round-trips and survives corrupt data', () {
      final SukoonFeedbackLearner learner = SukoonFeedbackLearner(
        clock: () => DateTime(2026, 12, 26, 9),
      );
      learner.learn(text: 'مش مهم', appId: 'shop', channelId: 'promo');
      final SukoonFeedbackLearner restored = SukoonFeedbackLearner.decode(
        learner.encode(),
        clock: () => DateTime(2026, 12, 26, 9),
      );
      expect(
        restored.biasFor('shop', 'promo'),
        closeTo(learner.biasFor('shop', 'promo'), 1e-9),
      );
      expect(SukoonFeedbackLearner.decode('مش json').biases, isEmpty);
      expect(
        SukoonFeedbackLearner.decode('{"biases":[{"x":1}]}').biases,
        isEmpty,
      );
    });
  });

  group('duet clock sync', () {
    test('sample offset/rtt math (NTP four timestamps)', () {
      const SukoonClockPingSample s = SukoonClockPingSample(
        t0ClientSendMs: 1000,
        t1ServerRecvMs: 1280, // +250 offset, 30ms up-leg
        t2ServerSendMs: 1282,
        t3ClientRecvMs: 1062,
      );
      expect(s.offsetMs, 250);
      expect(s.rttMs, 60);
    });

    test('estimator recovers mock offset and drift', () async {
      final SukoonMockDuetSocketTransport transport =
          SukoonMockDuetSocketTransport(
            trueOffsetMs: 250,
            trueDriftPpm: 40,
            baseRttMs: 60,
            jitterMs: 4,
            pingIntervalMs: 10000,
          );
      final SukoonDuetClockSync sync = SukoonDuetClockSync(
        transport: transport,
      );
      final SukoonClockSyncEstimate est = await sync.sync(rounds: 16);
      // 150s of 40ppm drift move the offset from 250 to ~244ms.
      expect(est.offsetMs, closeTo(244, 6));
      expect(est.driftPpm, closeTo(40, 20));
      expect(est.usedSampleCount, greaterThanOrEqualTo(8));
      expect(est.quality, isNot(SukoonClockSyncQuality.measuring));
      expect(est.verdictAr, contains('مللي ثانية'));
      // Round-trip conversion is consistent.
      const double client = 1700000100000;
      expect(est.toClientMs(est.toServerMs(client)), closeTo(client, 0.01));
    });

    test('few samples = measuring, stated honestly', () {
      final SukoonClockSyncEstimate est = SukoonClockSyncEstimator.estimate(
        const <SukoonClockPingSample>[
          SukoonClockPingSample(
            t0ClientSendMs: 0,
            t1ServerRecvMs: 280,
            t2ServerSendMs: 282,
            t3ClientRecvMs: 62,
          ),
        ],
      );
      expect(est.quality, SukoonClockSyncQuality.measuring);
      expect(est.verdictAr, contains('لسه بنقيس'));
      expect(
        SukoonClockSyncEstimator.estimate(const <SukoonClockPingSample>[])
            .sampleCount,
        0,
      );
    });

    test('outlier RTT samples are gated out', () async {
      final SukoonMockDuetSocketTransport transport =
          SukoonMockDuetSocketTransport(
            trueOffsetMs: 100,
            trueDriftPpm: 0,
            baseRttMs: 40,
            jitterMs: 2,
          );
      final List<SukoonClockPingSample> samples = <SukoonClockPingSample>[
        for (int i = 0; i < 8; i++) await transport.ping(),
        // A detoured sample: huge RTT, bogus offset.
        const SukoonClockPingSample(
          t0ClientSendMs: 1700000010000,
          t1ServerRecvMs: 1700000015000,
          t2ServerSendMs: 1700000015002,
          t3ClientRecvMs: 1700000011002,
        ),
      ];
      final SukoonClockSyncEstimate est = SukoonClockSyncEstimator.estimate(
        samples,
      );
      expect(est.usedSampleCount, lessThan(samples.length));
      expect(est.offsetMs, closeTo(100, 5));
    });

    test(
      'cue scheduling sends through transport and labels in Arabic',
      () async {
        final SukoonMockDuetSocketTransport transport =
            SukoonMockDuetSocketTransport();
        final SukoonDuetClockSync sync = SukoonDuetClockSync(
          transport: transport,
        );
        await sync.sync(rounds: 8);
        final SukoonDuetStartCue cue = await sync.scheduleCue(
          cueId: 'start-1',
          nowClientMs: transport.nowClientMs,
          leadMs: 4000,
        );
        expect(transport.sentCues, hasLength(1));
        expect(cue.countInMs, closeTo(4 * 60000 / 90, 0.001));
        expect(
          cue.labelAr(sync.estimate, transport.nowClientMs),
          contains('العدّ يبدأ بعد'),
        );
      },
    );
  });

  group('QR encoder', () {
    test('capacities match the QR level-M byte table', () {
      const List<int> expected = <int>[
        14,
        26,
        42,
        62,
        84,
        106,
        122,
        152,
        180,
        213,
        251,
        287,
        331,
        362,
        412,
        450,
        504,
        560,
        624,
        666,
      ];
      for (int v = 1; v <= 20; v++) {
        expect(SukoonQrCode.byteCapacityForVersion(v), expected[v - 1]);
      }
    });

    test('auto-selects smallest version; size = 4v+17', () {
      expect(SukoonQrCode.encode('HELLO').version, 1);
      expect(SukoonQrCode.encode('A' * 14).version, 1);
      expect(SukoonQrCode.encode('A' * 15).version, 2);
      expect(SukoonQrCode.encode('A' * 213).version, 10);
      final SukoonQrCode qr = SukoonQrCode.encode('A' * 666);
      expect(qr.version, 20);
      expect(qr.size, 97);
    });

    test('too-large payload throws with Arabic message; tryEncode nulls', () {
      expect(
        () => SukoonQrCode.encode('A' * 667),
        throwsA(isA<SukoonQrTooLargeException>()),
      );
      expect(SukoonQrCode.tryEncode('A' * 667), isNull);
    });

    test('finder patterns, timing, dark module are in place', () {
      final SukoonQrCode qr = SukoonQrCode.encode('HELLO WORLD');
      // Finder centers and rings.
      expect(qr.isDark(3, 3), isTrue);
      expect(qr.isDark(0, 0), isTrue);
      expect(qr.isDark(1, 1), isFalse); // light ring
      expect(qr.isDark(qr.size - 4, 3), isTrue);
      expect(qr.isDark(3, qr.size - 4), isTrue);
      // Timing alternates between finders.
      expect(qr.isDark(8, 6), isTrue);
      expect(qr.isDark(9, 6), isFalse);
      // Dark module always set.
      expect(qr.isDark(8, qr.size - 8), isTrue);
    });

    test('format bits decode to level M + chosen mask, BCH valid', () {
      for (final String payload in <String>[
        'HELLO',
        'https://links.example.com/playlist/v1.abc.0123abcd',
        'C' * 300,
      ]) {
        final SukoonQrCode qr = SukoonQrCode.encode(payload);
        int bits = 0;
        for (int i = 0; i <= 5; i++) {
          if (qr.isDark(8, i)) bits |= 1 << i;
        }
        if (qr.isDark(8, 7)) bits |= 1 << 6;
        if (qr.isDark(8, 8)) bits |= 1 << 7;
        if (qr.isDark(7, 8)) bits |= 1 << 8;
        for (int i = 9; i < 15; i++) {
          if (qr.isDark(14 - i, 8)) bits |= 1 << i;
        }
        final int unmasked = bits ^ 0x5412;
        final int data = unmasked >> 10;
        expect(data >> 3, 0, reason: 'level M format bits are 00');
        expect(data & 7, qr.mask);
        // BCH: recomputing the remainder must match.
        int rem = data;
        for (int i = 0; i < 10; i++) {
          rem = (rem << 1) ^ ((rem >> 9) * 0x537);
        }
        expect(unmasked & 0x3FF, rem);
        // Second format copy agrees with the first.
        int bits2 = 0;
        for (int i = 0; i < 8; i++) {
          if (qr.isDark(qr.size - 1 - i, 8)) bits2 |= 1 << i;
        }
        for (int i = 8; i < 15; i++) {
          if (qr.isDark(8, qr.size - 15 + i)) bits2 |= 1 << i;
        }
        expect(bits2, bits);
      }
    });

    test('forced mask is honored and changes the matrix', () {
      final SukoonQrCode a = SukoonQrCode.encode('HELLO', forceMask: 0);
      final SukoonQrCode b = SukoonQrCode.encode('HELLO', forceMask: 5);
      expect(a.mask, 0);
      expect(b.mask, 5);
      expect(a.modules, isNot(equals(b.modules)));
    });

    test('Arabic payload encodes as UTF-8 bytes', () {
      final SukoonQrCode qr = SukoonQrCode.encode('قائمة الأسبوع');
      // 13 Arabic chars + space = 25 UTF-8 bytes -> version 2 (26).
      expect(utf8.encode('قائمة الأسبوع').length, 25);
      expect(qr.version, 2);
      expect(qr.explanationAr, contains('تصحيح خطأ M'));
    });
  });

  group('App Links generators', () {
    test('https link round-trips through the v27 validator', () {
      final String link = SukoonAppLinks.playlistHttpsLink(
        demoPlaylist(),
        linkConfig,
        issuedAt: DateTime(2026, 12, 26, 9),
      );
      expect(link, startsWith('https://links.example.com/playlist/v1.'));
      final SukoonPlaylistOpenResult opened = SukoonAppLinks.openHttpsLink(
        link,
        now: DateTime(2026, 12, 27),
      );
      expect(opened.ok, isTrue);
      expect(opened.playlist!.tracks, hasLength(2));
      // Tampered payload is rejected by checksum.
      final String tampered = link.replaceFirst('v1.', 'v1.X');
      expect(SukoonAppLinks.openHttpsLink(tampered).ok, isFalse);
      expect(SukoonAppLinks.openHttpsLink('https://x.com/').ok, isFalse);
    });

    test('assetlinks.json is valid JSON with package + fingerprint', () {
      final Object? decoded = jsonDecode(
        SukoonAppLinks.assetLinksJson(linkConfig),
      );
      final List<Object?> list = decoded! as List<Object?>;
      final Map<String, Object?> first = list.first! as Map<String, Object?>;
      final Map<String, Object?> target =
          first['target']! as Map<String, Object?>;
      expect(target['package_name'], 'com.example.sukoon');
      expect(
        (target['sha256_cert_fingerprints']! as List<Object?>).first,
        contains('AA:BB'),
      );
    });

    test('apple-app-site-association has appID and playlist component', () {
      final Object? decoded = jsonDecode(
        SukoonAppLinks.appleAppSiteAssociation(linkConfig),
      );
      final Map<String, Object?> root = decoded! as Map<String, Object?>;
      final Map<String, Object?> applinks =
          root['applinks']! as Map<String, Object?>;
      final Map<String, Object?> detail =
          (applinks['details']! as List<Object?>).first!
              as Map<String, Object?>;
      expect(
        (detail['appIDs']! as List<Object?>).first,
        'ABCDE12345.com.example.sukoon',
      );
      expect(detail['paths'], <String>['/playlist/*']);
    });

    test('intent-filter is autoVerify https + custom scheme fallback', () {
      final String xml = SukoonAppLinks.androidIntentFilterXml(linkConfig);
      expect(xml, contains('android:autoVerify="true"'));
      expect(xml, contains('android:host="links.example.com"'));
      expect(xml, contains('android:pathPrefix="/playlist"'));
      expect(xml, contains('android:scheme="sukoon"'));
    });

    test('config validation names real problems in Arabic', () {
      expect(linkConfig.isReady, isTrue);
      const SukoonAppLinkConfig bad = SukoonAppLinkConfig(
        domain: 'https://links.example.com/',
        androidPackage: 'sukoon',
        sha256CertFingerprints: <String>['not-a-fingerprint'],
        iosTeamId: 'SHORT',
        iosBundleId: '',
      );
      expect(bad.isReady, isFalse);
      expect(bad.problemsAr.length, greaterThanOrEqualTo(4));
      expect(
        SukoonAppLinks.setupChecklistAr(bad),
        contains('مشاكل لازم تتصلح'),
      );
      expect(
        SukoonAppLinks.setupChecklistAr(linkConfig),
        contains('.well-known/assetlinks.json'),
      );
    });

    test('playlist QR bundle encodes the https link', () {
      final SukoonPlaylistQr bundle = SukoonPlaylistQr.build(
        demoPlaylist(),
        linkConfig,
        issuedAt: DateTime(2026, 12, 26, 9),
      );
      expect(bundle.qr, isNotNull);
      expect(bundle.qr!.payload, bundle.httpsLink);
      expect(bundle.sukoonLink, startsWith('sukoon://playlist/v1.'));
      expect(bundle.noteAr, contains('ملفات التحقق'));
    });
  });

  group('deflate ZIP', () {
    List<SukoonZipEntryV27> sampleEntries() => <SukoonZipEntryV27>[
      SukoonZipEntryV27.text('app/lib/main.dart', 'void main() {}\n' * 200),
      SukoonZipEntryV27.text('app/README.md', '# سكون\n' * 100),
      SukoonZipEntryV27(
        path: 'app/icon.bin',
        bytes: List<int>.generate(512, (int i) => (i * 37 + 11) % 256),
      ),
    ];

    test('round-trips through the reader with CRC verification', () {
      final SukoonDeflateZipResult result = SukoonDeflateZipWriter.write(
        sampleEntries(),
      );
      final Map<String, Uint8List>? back = SukoonDeflateZipReader.read(
        result.zipBytes,
      );
      expect(back, isNotNull);
      expect(back!.length, 3);
      expect(utf8.decode(back['app/lib/main.dart']!), 'void main() {}\n' * 200);
      final SukoonZipVerifyReport report = SukoonDeflateZipReader.verify(
        result.zipBytes,
      );
      expect(report.ok, isTrue);
      expect(report.deflatedCount, greaterThanOrEqualTo(2));
      expect(report.summaryAr, contains('سليم'));
    });

    test('text entries deflate; incompressible entries store', () {
      final SukoonDeflateZipResult result = SukoonDeflateZipWriter.write(
        sampleEntries(),
      );
      final SukoonDeflateEntryReport main = result.entries.firstWhere(
        (e) => e.path.endsWith('main.dart'),
      );
      expect(main.method, 8);
      expect(main.ratio, lessThan(0.2));
      // Every entry's stored size never exceeds its raw size.
      for (final SukoonDeflateEntryReport e in result.entries) {
        expect(e.storedBytes, lessThanOrEqualTo(e.rawBytes));
      }
    });

    test('reader also reads v27 stored archives', () {
      final Uint8List stored = SukoonZipWriterV27.write(sampleEntries());
      final Map<String, Uint8List>? back = SukoonDeflateZipReader.read(stored);
      expect(back, isNotNull);
      expect(back!.length, 3);
    });

    test('corrupt archive is rejected with named problems', () {
      final SukoonDeflateZipResult result = SukoonDeflateZipWriter.write(
        sampleEntries(),
      );
      final Uint8List corrupted = Uint8List.fromList(result.zipBytes);
      corrupted[60] ^= 0xFF; // inside first entry payload
      final SukoonZipVerifyReport report = SukoonDeflateZipReader.verify(
        corrupted,
      );
      expect(report.ok, isFalse);
      expect(report.problemsAr, isNotEmpty);
      expect(SukoonDeflateZipReader.read(corrupted), isNull);
      expect(SukoonDeflateZipReader.read(<int>[1, 2, 3]), isNull);
    });

    test('size comparison: deflate beats stored on a real package', () {
      const SukoonProjectRecipeSpec spec = SukoonProjectRecipeSpec(
        appNameAr: 'محفظتي',
        appNameEn: 'Calm Wallet',
        packageId: 'com.example.calmwallet',
      );
      final SukoonProjectPackageV27 package = SukoonProjectPackagerV27.generate(
        spec,
      );
      final List<SukoonZipEntryV27> entries = <SukoonZipEntryV27>[
        for (final MapEntry<String, String> e in package.textFiles.entries)
          SukoonZipEntryV27.text(e.key, e.value),
        for (final MapEntry<String, Uint8List> e in package.iconPngs.entries)
          SukoonZipEntryV27(path: e.key, bytes: e.value),
      ];
      final SukoonZipSizeComparison comparison =
          SukoonZipSizeComparison.compare(entries);
      expect(comparison.deflateBytes, lessThan(comparison.storedBytes));
      expect(comparison.savedPercent, greaterThan(10));
      expect(comparison.summaryAr, contains('وفّرنا'));
      // And the deflated package still verifies end to end.
      expect(
        SukoonDeflateZipReader.verify(comparison.deflateResult.zipBytes).ok,
        isTrue,
      );
    });
  });

  group('flutter create plan + smoke model', () {
    const SukoonProjectRecipeSpec spec = SukoonProjectRecipeSpec(
      appNameAr: 'محفظتي',
      appNameEn: 'Calm Wallet',
      packageId: 'com.example.calmwallet',
    );

    test('plan steps cover create/analyze/test/build/smoke', () {
      final SukoonFlutterCreatePlan plan = SukoonFlutterCreatePlan.generate(
        spec,
        projectDir: 'calm_wallet',
        zipFileName: 'calm_wallet-sukoon-v28.zip',
      );
      final String commands = plan.steps.map((s) => s.command).join('\n');
      expect(commands, contains('unzip -o'));
      expect(commands, contains('flutter create --platforms=android,ios'));
      expect(commands, contains('--org com.example'));
      expect(commands, contains('--project-name calm_wallet'));
      expect(commands, contains('flutter analyze'));
      expect(commands, contains('flutter build apk --debug'));
      expect(commands, contains('adb install -r'));
      expect(plan.steps.last.optional, isTrue);
    });

    test('script is strict, quoted, and guards the device step', () {
      final SukoonFlutterCreatePlan plan = SukoonFlutterCreatePlan.generate(
        spec,
        projectDir: "my proj'ect",
      );
      expect(plan.scriptText, startsWith('#!/usr/bin/env bash'));
      expect(plan.scriptText, contains('set -euo pipefail'));
      expect(plan.scriptText, contains("cd 'my proj'\\''ect'"));
      expect(plan.scriptText, contains('SMOKE: no-device'));
      expect(plan.scriptText, contains('exit 127'));
    });

    test('smoke: not-run is never passed', () {
      final SukoonApkSmokeResult r = SukoonApkSmokeResult.fromExitCodes(
        const SukoonSmokeStageCodes(),
      );
      expect(r.outcome, SukoonSmokeOutcome.notRun);
      expect(r.verdictAr, contains('مش نجاح'));
    });

    test('smoke: stage failure names the stage', () {
      final SukoonApkSmokeResult r = SukoonApkSmokeResult.fromExitCodes(
        const SukoonSmokeStageCodes(analyze: 0, test: 1),
      );
      expect(r.outcome, SukoonSmokeOutcome.failed);
      expect(r.verdictAr, contains('الاختبارات'));
    });

    test('smoke: 127 = tool missing; install fail w/o device = noDevice', () {
      expect(
        SukoonApkSmokeResult.fromExitCodes(
          const SukoonSmokeStageCodes(analyze: 127),
        ).outcome,
        SukoonSmokeOutcome.toolMissing,
      );
      final SukoonApkSmokeResult noDevice = SukoonApkSmokeResult.fromExitCodes(
        const SukoonSmokeStageCodes(
          analyze: 0,
          test: 0,
          buildApk: 0,
          install: 1,
        ),
      );
      expect(noDevice.outcome, SukoonSmokeOutcome.noDevice);
    });

    test('smoke: full pass vs build-only pass are worded differently', () {
      final SukoonApkSmokeResult full = SukoonApkSmokeResult.fromExitCodes(
        const SukoonSmokeStageCodes(
          analyze: 0,
          test: 0,
          buildApk: 0,
          install: 0,
          launch: 0,
        ),
        deviceAttached: true,
      );
      expect(full.outcome, SukoonSmokeOutcome.passed);
      expect(full.verdictAr, contains('جهاز فعلي'));
      final SukoonApkSmokeResult buildOnly = SukoonApkSmokeResult.fromExitCodes(
        const SukoonSmokeStageCodes(analyze: 0, test: 0, buildApk: 0),
      );
      expect(buildOnly.outcome, SukoonSmokeOutcome.passed);
      expect(buildOnly.verdictAr, contains('ما اتجرّبوش'));
    });
  });

  group('widgets', () {
    testWidgets('hub lists four demos and navigates', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: SukoonV28SmartHubScreen()),
          ),
        ),
      );
      expect(find.text('كلامك بيعلّم الإشعارات'), findsOneWidget);
      expect(find.text('قائمة تتصوّر وتتفتح'), findsOneWidget);
      await tester.tap(find.text('ساعتين على إيقاع واحد'));
      await tester.pumpAndSettle();
      expect(find.textContaining('لسه بنقيس'), findsWidgets);
      await tester.tap(find.text('زامن ٨ جولات وابدأ عدّ موحّد'));
      await tester.pumpAndSettle();
      expect(find.textContaining('مزامنة'), findsWidgets);
    });

    testWidgets('QR card renders the code view', (WidgetTester tester) async {
      final SukoonPlaylistQr bundle = SukoonPlaylistQr.build(
        demoPlaylist(),
        linkConfig,
        issuedAt: DateTime(2026, 12, 26, 9),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SingleChildScrollView(
                child: SukoonPlaylistQrCard(bundle: bundle),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(SukoonQrCodeView), findsOneWidget);
      expect(find.text('قائمة الأسبوع'), findsOneWidget);
    });
  });
}
