// Pure-logic tests for sukoon_media: confetti config, QR payloads,
// animate preset timing, attachment type mapping, formatters.
// No plugins are exercised (they need a device); adapters guard those.

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_media/sukoon_media.dart';
// Hide core names that collide with this package's own public API
// (the package's SukoonQrCode is the one used here).
import 'package:sukoon_ui/sukoon_ui.dart' hide SukoonQrCode;

void main() {
  group('SukoonConfettiConfig', () {
    test('calm defaults are sane and already sanitized', () {
      const SukoonConfettiConfig config = SukoonConfettiConfig.calm;
      expect(config.sanitized(), config);
      expect(config.particles, greaterThan(0));
      expect(config.maxBlastForce, greaterThan(config.minBlastForce));
      expect(config.gravity, inInclusiveRange(0, 1));
    });

    test('grand is bigger and explosive', () {
      expect(
        SukoonConfettiConfig.grand.particles,
        greaterThan(SukoonConfettiConfig.calm.particles),
      );
      expect(SukoonConfettiConfig.grand.explosive, isTrue);
      expect(
        SukoonConfettiConfig.grand.duration,
        greaterThan(SukoonConfettiConfig.calm.duration),
      );
    });

    test('sanitized clamps values the plugin asserts on', () {
      const SukoonConfettiConfig bad = SukoonConfettiConfig(
        particles: 0,
        duration: Duration.zero,
        emissionFrequency: 5,
        maxBlastForce: 2,
        minBlastForce: 10,
        gravity: 3,
        particleDrag: -1,
      );
      final SukoonConfettiConfig safe = bad.sanitized();
      expect(safe.particles, 1);
      expect(safe.duration, greaterThan(Duration.zero));
      expect(safe.emissionFrequency, 1);
      expect(safe.maxBlastForce, greaterThan(safe.minBlastForce));
      expect(safe.gravity, 1);
      expect(safe.particleDrag, 0);
    });

    test('seed particle path has real bounds', () {
      final Rect bounds = sukoonSeedParticlePath(const Size(20, 20))
          .getBounds();
      expect(bounds.width, greaterThan(10));
      expect(bounds.height, greaterThan(15));
    });

    test('colors derive from the scheme when not provided', () {
      final ColorScheme scheme = SukoonTheme.colorScheme(Brightness.light);
      final List<Color> colors = SukoonConfettiConfig.calm.resolveColors(
        scheme,
        dark: false,
      );
      expect(colors, contains(scheme.primary));
      expect(colors, contains(SukoonColors.lightSeed));
    });
  });

  group('SukoonQrData', () {
    test('pay payload is EMV TLV with a valid CRC', () {
      final String payload = SukoonQrData.pay(
        merchantName: 'Noor Store',
        accountId: '01001234567',
        amount: 250,
      );
      expect(payload, startsWith('000201'));
      expect(payload, contains('010212')); // dynamic (has amount)
      expect(payload, contains('5303818')); // EGP
      expect(payload, contains('5406250.00'));
      expect(payload, contains('5802EG'));
      expect(payload, contains('5910Noor Store'));
      // CRC covers everything up to and including the 6304 tag.
      final String body = payload.substring(0, payload.length - 4);
      expect(body, endsWith('6304'));
      final String crc = SukoonQrData.emvCrc16(body)
          .toRadixString(16)
          .toUpperCase()
          .padLeft(4, '0');
      expect(payload, endsWith(crc));
    });

    test('pay without amount is static and omits the amount tag', () {
      final String payload = SukoonQrData.pay(
        merchantName: 'Noor',
        accountId: '123',
      );
      expect(payload, contains('010211')); // static
      expect(payload, isNot(contains('54')));
    });

    test('emvCrc16 matches the known CCITT-FALSE check value', () {
      // CRC-16/CCITT-FALSE of "123456789" is 0x29B1.
      expect(SukoonQrData.emvCrc16('123456789'), 0x29B1);
    });

    test('twoFactor builds an otpauth TOTP URI with clean secret', () {
      final String uri = SukoonQrData.twoFactor(
        issuer: 'Sukoon',
        account: 'ar@example.com',
        secret: 'jbsw y3dp eb3w',
      );
      expect(uri, startsWith('otpauth://totp/Sukoon:ar%40example.com?'));
      expect(uri, contains('secret=JBSWY3DPEB3W'));
      expect(uri, contains('issuer=Sukoon'));
      expect(uri, contains('digits=6'));
      expect(uri, contains('period=30'));
    });

    test('link validates scheme', () {
      expect(
        SukoonQrData.link('https://example.com/x'),
        'https://example.com/x',
      );
      expect(
        () => SukoonQrData.link('javascript:alert(1)'),
        throwsArgumentError,
      );
      expect(() => SukoonQrData.link('not a url'), throwsArgumentError);
    });

    test('wifi escapes separators', () {
      final String payload = SukoonQrData.wifi(
        ssid: 'Home;Net',
        password: 'p:ss',
      );
      expect(payload, r'WIFI:T:WPA;S:Home\;Net;P:p\:ss;;');
    });

    test('contact builds a vCard', () {
      final String payload = SukoonQrData.contact(
        name: 'سارة',
        phone: '+201000000000',
      );
      expect(payload, contains('BEGIN:VCARD'));
      expect(payload, contains('FN:سارة'));
      expect(payload, contains('TEL:+201000000000'));
      expect(payload, endsWith('END:VCARD'));
    });
  });

  group('SukoonAnimatePresets', () {
    test('durations come from SukoonMotion tokens', () {
      expect(SukoonAnimatePresets.bloomInDuration, SukoonMotion.settle);
      expect(SukoonAnimatePresets.seedPopDuration, SukoonMotion.bloom);
      expect(SukoonAnimatePresets.petalSlideDuration, SukoonMotion.travel);
    });

    test('bloom is quicker than settle; pop starts smaller than bloom', () {
      expect(
        SukoonAnimatePresets.seedPopDuration,
        lessThan(SukoonAnimatePresets.bloomInDuration),
      );
      expect(
        SukoonAnimatePresets.seedPopBeginScale,
        lessThan(SukoonAnimatePresets.bloomInBeginScale),
      );
      expect(SukoonAnimatePresets.bloomInBeginScale, lessThan(1));
    });

    test('curves are the Seed Bloom signature curves', () {
      expect(SukoonAnimatePresets.bloomCurve, SukoonMotion.bloomCurve);
      expect(SukoonAnimatePresets.travelCurve, SukoonMotion.travelCurve);
      expect(SukoonAnimatePresets.stagger, const Duration(milliseconds: 60));
    });
  });

  group('attachment type mapping', () {
    test('maps known extensions case-insensitively', () {
      expect(sukoonAttachmentKindFor('photo.JPG'), SukoonAttachmentKind.image);
      expect(sukoonAttachmentKindFor('clip.mp4'), SukoonAttachmentKind.video);
      expect(sukoonAttachmentKindFor('song.m4a'), SukoonAttachmentKind.audio);
      expect(
        sukoonAttachmentKindFor('report.PDF'),
        SukoonAttachmentKind.document,
      );
      expect(
        sukoonAttachmentKindFor('backup.zip'),
        SukoonAttachmentKind.archive,
      );
      expect(sukoonAttachmentKindFor('png'), SukoonAttachmentKind.image);
    });

    test('unknown and extensionless files are other', () {
      expect(sukoonAttachmentKindFor('data.xyz'), SukoonAttachmentKind.other);
      expect(sukoonAttachmentKindFor('README'), SukoonAttachmentKind.other);
      expect(sukoonAttachmentKindFor(''), SukoonAttachmentKind.other);
    });

    test('attachment subtitle carries Arabic kind and size', () {
      const SukoonAttachment a = SukoonAttachment(
        name: 'photo.jpg',
        sizeBytes: 1536,
      );
      expect(a.kind, SukoonAttachmentKind.image);
      expect(a.subtitle, contains('صورة'));
      expect(a.subtitle, contains('ك.ب'));
      const SukoonAttachment b = SukoonAttachment(name: 'x.pdf');
      expect(b.subtitle, 'مستند');
    });
  });

  group('formatters', () {
    test('duration formatting', () {
      expect(sukoonFormatDuration(Duration.zero), '0:00');
      expect(sukoonFormatDuration(const Duration(seconds: 75)), '1:15');
      expect(
        sukoonFormatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
      expect(sukoonFormatDuration(const Duration(seconds: -5)), '0:00');
    });

    test('byte formatting in Arabic units', () {
      expect(sukoonFormatBytes(512), '512 بايت');
      expect(sukoonFormatBytes(1536), '1.5 ك.ب');
      expect(sukoonFormatBytes(5 * 1024 * 1024), '5.0 م.ب');
      expect(sukoonFormatBytes(-1), '0 بايت');
    });

    test('progress fraction clamps safely', () {
      expect(
        sukoonProgressFraction(
          const Duration(seconds: 30),
          const Duration(seconds: 60),
        ),
        0.5,
      );
      expect(sukoonProgressFraction(Duration.zero, Duration.zero), 0);
      expect(
        sukoonProgressFraction(
          const Duration(seconds: 90),
          const Duration(seconds: 60),
        ),
        1,
      );
    });
  });

  group('widgets (smoke)', () {
    testWidgets('SukoonQrCode renders pay QR with caption', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        SukoonApp(
          home: Scaffold(
            body: Center(
              child: SukoonQrCode(
                data: SukoonQrData.pay(
                  merchantName: 'Noor',
                  accountId: '0100',
                  amount: 10,
                ),
                caption: 'امسح للدفع',
              ),
            ),
          ),
        ),
      );
      expect(find.text('امسح للدفع'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('SukoonQrCode empty data shows the error seed', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const SukoonApp(
          home: Scaffold(
            body: Center(child: SukoonQrCode(data: '')),
          ),
        ),
      );
      expect(find.text('لا توجد بيانات للرمز'), findsOneWidget);
    });

    testWidgets('attachment chips render and remove', (
      WidgetTester tester,
    ) async {
      SukoonAttachment? removed;
      await tester.pumpWidget(
        SukoonApp(
          home: Scaffold(
            body: SukoonAttachmentChips(
              attachments: const <SukoonAttachment>[
                SukoonAttachment(name: 'photo.jpg', sizeBytes: 2048),
              ],
              onRemove: (SukoonAttachment a) => removed = a,
            ),
          ),
        ),
      );
      expect(find.text('photo.jpg'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      expect(removed?.name, 'photo.jpg');
    });

    testWidgets('confetti overlay respects reduced motion', (
      WidgetTester tester,
    ) async {
      final SukoonConfettiController controller = SukoonConfettiController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        SukoonApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: SukoonConfettiOverlay(controller: controller),
            ),
          ),
        ),
      );
      expect(find.byType(SukoonConfettiOverlay), findsOneWidget);
      expect(tester.takeException(), isNull);
      controller.celebrate();
      expect(controller.isCelebrating, isTrue);
      controller.stop(clear: true);
      expect(controller.isCelebrating, isFalse);
    });
  });
}
