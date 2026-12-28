// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_device/sukoon_device.dart';
// Hide core names that collide with this package's own public API
// (the package's SukoonDeepLink is the one used here).
import 'package:sukoon_ui/sukoon_ui.dart' hide SukoonDeepLink;

void main() {
  group('SukoonBattery intensity mapping (pure)', () {
    test('unknown level stays at full intensity', () {
      expect(SukoonBattery.intensityFor(level: null), 1.0);
      expect(SukoonBattery.budgetFor(level: null), SukoonEffectBudget.full);
    });

    test('level bands step down as charge drains', () {
      expect(SukoonBattery.intensityFor(level: 100), 1.0);
      expect(SukoonBattery.intensityFor(level: 50), 1.0);
      expect(SukoonBattery.intensityFor(level: 49), 0.85);
      expect(SukoonBattery.intensityFor(level: 35), 0.85);
      expect(SukoonBattery.intensityFor(level: 34), 0.55);
      expect(SukoonBattery.intensityFor(level: 20), 0.55);
      expect(SukoonBattery.intensityFor(level: 19), 0.4);
      expect(SukoonBattery.intensityFor(level: 15), 0.4);
      expect(SukoonBattery.intensityFor(level: 14), 0.2);
      expect(SukoonBattery.intensityFor(level: 0), 0.2);
    });

    test('plugged in lifts the floor, power-save caps everything', () {
      expect(SukoonBattery.intensityFor(level: 20, pluggedIn: true), 0.85);
      expect(SukoonBattery.intensityFor(level: 5, pluggedIn: true), 0.55);
      expect(SukoonBattery.intensityFor(level: 90, powerSaveMode: true), 0.2);
      expect(
        SukoonBattery.intensityFor(
          level: 90,
          pluggedIn: true,
          powerSaveMode: true,
        ),
        0.2,
      );
    });

    test('budget aligns with core thresholds plus adjustments', () {
      expect(SukoonBattery.budgetFor(level: 35), SukoonEffectBudget.full);
      expect(SukoonBattery.budgetFor(level: 34), SukoonEffectBudget.reduced);
      expect(SukoonBattery.budgetFor(level: 15), SukoonEffectBudget.reduced);
      expect(SukoonBattery.budgetFor(level: 14), SukoonEffectBudget.minimal);
      expect(
        SukoonBattery.budgetFor(level: 20, pluggedIn: true),
        SukoonEffectBudget.full,
      );
      expect(
        SukoonBattery.budgetFor(level: 90, powerSaveMode: true),
        SukoonEffectBudget.minimal,
      );
    });

    test('state mapping and Arabic snapshot label', () {
      expect(
        SukoonBattery.mapState(BatteryState.charging),
        SukoonBatteryState.charging,
      );
      expect(
        SukoonBattery.mapState(BatteryState.connectedNotCharging),
        SukoonBatteryState.connectedNotCharging,
      );
      const SukoonBatterySnapshot snap = SukoonBatterySnapshot(
        level: 85,
        state: SukoonBatteryState.charging,
      );
      expect(snap.arabicLabel, '٨٥٪ — يتم الشحن');
      expect(snap.effectIntensity, 1.0);
      expect(const SukoonBatterySnapshot().isAvailable, isFalse);
    });
  });

  group('SukoonConnectivity state mapping (pure)', () {
    test('wifi is online, none is offline', () {
      final SukoonConnectivityState wifi = SukoonConnectivityState.fromResults(
        <ConnectivityResult>[ConnectivityResult.wifi],
      );
      expect(wifi.isOnline, isTrue);
      expect(wifi.primary, SukoonConnectionKind.wifi);
      expect(wifi.arabicLabel, 'متصل — واي فاي');

      final SukoonConnectivityState none = SukoonConnectivityState.fromResults(
        <ConnectivityResult>[ConnectivityResult.none],
      );
      expect(none.isOffline, isTrue);
      expect(none.arabicLabel, 'غير متصل بالإنترنت');
    });

    test('none alongside a transport is ignored', () {
      final SukoonConnectivityState state = SukoonConnectivityState.fromResults(
        <ConnectivityResult>[
          ConnectivityResult.none,
          ConnectivityResult.mobile,
        ],
      );
      expect(state.isOnline, isTrue);
      expect(state.isMetered, isTrue);
      expect(state.primary, SukoonConnectionKind.mobile);
    });

    test('bluetooth alone is not an internet path', () {
      final SukoonConnectivityState state = SukoonConnectivityState.fromResults(
        <ConnectivityResult>[ConnectivityResult.bluetooth],
      );
      expect(state.isOffline, isTrue);
    });

    test('satellite is online but constrained and metered', () {
      final SukoonConnectivityState state = SukoonConnectivityState.fromResults(
        <ConnectivityResult>[
          ConnectivityResult.mobile,
          ConnectivityResult.satellite,
        ],
      );
      expect(state.isOnline, isTrue);
      expect(state.isConstrained, isTrue);
      expect(state.isMetered, isTrue);
    });

    test('empty results and unknown fail open (treated online)', () {
      expect(
        SukoonConnectivityState.fromResults(const <ConnectivityResult>[]),
        SukoonConnectivityState.unknown,
      );
      expect(SukoonConnectivityState.unknown.isOnline, isTrue);
      expect(SukoonConnectivityState.unknown.isOffline, isFalse);
    });

    test('primary prefers wifi over mobile and vpn', () {
      final SukoonConnectivityState state = SukoonConnectivityState.fromResults(
        <ConnectivityResult>[
          ConnectivityResult.vpn,
          ConnectivityResult.mobile,
          ConnectivityResult.wifi,
        ],
      );
      expect(state.primary, SukoonConnectionKind.wifi);
    });
  });

  group('SukoonRichHaptics patterns (pure)', () {
    test('every pattern has matching segments and silent waits', () {
      for (final SukoonRichHapticPattern pattern
          in SukoonRichHapticPattern.values) {
        final SukoonHapticSpec spec = SukoonRichHaptics.specFor(pattern);
        expect(
          spec.pattern.length,
          spec.intensities.length,
          reason: '$pattern segment mismatch',
        );
        expect(spec.pattern.first, 0, reason: '$pattern must start waiting');
        for (int i = 0; i < spec.pattern.length; i++) {
          expect(spec.intensities[i], inInclusiveRange(0, 255));
          if (i.isEven) {
            expect(spec.intensities[i], 0, reason: '$pattern wait not silent');
          } else {
            expect(spec.pattern[i], greaterThan(0));
            expect(spec.intensities[i], greaterThan(0));
          }
        }
        expect(spec.totalDuration, greaterThan(Duration.zero));
        expect(spec.vibrateDuration, lessThanOrEqualTo(spec.totalDuration));
      }
    });

    test('known durations: seed tap, success, heartbeat', () {
      expect(
        SukoonRichHaptics.specFor(SukoonRichHapticPattern.seedTap)
            .totalDuration,
        const Duration(milliseconds: 18),
      );
      expect(
        SukoonRichHaptics.specFor(SukoonRichHapticPattern.success)
            .vibrateDuration,
        const Duration(milliseconds: 135),
      );
      final SukoonHapticSpec heartbeat = SukoonRichHaptics.specFor(
        SukoonRichHapticPattern.heartbeat,
      );
      expect(heartbeat.totalDuration, const Duration(milliseconds: 890));
      expect(heartbeat.arabicLabel, 'نبض القلب');
    });

    test('error is stronger than seed tap', () {
      int peak(SukoonRichHapticPattern p) =>
          SukoonRichHaptics.specFor(p).intensities
              .reduce((int a, int b) => a > b ? a : b);
      expect(
        peak(SukoonRichHapticPattern.error),
        greaterThan(peak(SukoonRichHapticPattern.seedTap)),
      );
    });
  });

  group('SukoonDeepLink parsing (pure)', () {
    test('custom scheme: host becomes first route segment', () {
      final SukoonDeepLink? link = SukoonDeepLink.parse(
        'sukoon://wallet/send?amount=50&to=sara',
      );
      expect(link, isNotNull);
      expect(link!.route, '/wallet/send');
      expect(link.segments, <String>['wallet', 'send']);
      expect(link.feature, 'wallet');
      expect(link.param('to'), 'sara');
      expect(link.intParam('amount'), 50);
      expect(link.isWebLink, isFalse);
    });

    test('https universal link keeps host out of the route', () {
      final SukoonDeepLink? link = SukoonDeepLink.parse(
        'https://sukoon.app/orders/42/',
      );
      expect(link!.route, '/orders/42');
      expect(link.host, 'sukoon.app');
      expect(link.isWebLink, isTrue);
      expect(link.intParam('missing'), isNull);
    });

    test('root and invalid links', () {
      expect(SukoonDeepLink.parse('sukoon://')!.route, '/');
      expect(SukoonDeepLink.parse(''), isNull);
      expect(SukoonDeepLink.parse(null), isNull);
      expect(SukoonDeepLink.parse('not a link'), isNull);
      expect(SukoonDeepLink.parse('/relative/path'), isNull);
    });
  });

  group('sensors (pure)', () {
    test('tilt normalisation clamps to -1..1', () {
      final ({double x, double y}) flat = sukoonTiltNormalize(0, 9.8);
      expect(flat.x, 0);
      expect(flat.y, closeTo(0, 0.001));
      final ({double x, double y}) hard = sukoonTiltNormalize(99, -99);
      expect(hard.x, 1);
      expect(hard.y, inInclusiveRange(-1, 1));
    });

    test('shake detector fires once per cooldown window', () {
      final SukoonShakeDetector detector = SukoonShakeDetector(
        threshold: 16,
        cooldown: const Duration(seconds: 1),
      );
      final DateTime t0 = DateTime(2026, 12, 24, 12);
      expect(detector.addSample(1, 1, 1, now: t0), isFalse);
      expect(detector.addSample(20, 0, 0, now: t0), isTrue);
      expect(
        detector.addSample(
          20,
          0,
          0,
          now: t0.add(const Duration(milliseconds: 200)),
        ),
        isFalse,
      );
      expect(
        detector.addSample(0, 0, 25, now: t0.add(const Duration(seconds: 2))),
        isTrue,
      );
    });
  });

  group('review gate, location, permissions, biometric (pure)', () {
    test('review gate honours launches, cooldown and reviewed flag', () {
      final DateTime now = DateTime(2026, 12, 24);
      expect(SukoonReviewGate.shouldAsk(launchCount: 1, now: now), isFalse);
      expect(SukoonReviewGate.shouldAsk(launchCount: 3, now: now), isTrue);
      expect(
        SukoonReviewGate.shouldAsk(
          launchCount: 30,
          alreadyReviewed: true,
          now: now,
        ),
        isFalse,
      );
      expect(
        SukoonReviewGate.shouldAsk(
          launchCount: 30,
          lastAskedAt: now.subtract(const Duration(days: 10)),
          now: now,
        ),
        isFalse,
      );
      expect(
        SukoonReviewGate.shouldAsk(
          launchCount: 30,
          lastAskedAt: now.subtract(const Duration(days: 120)),
          now: now,
        ),
        isTrue,
      );
    });

    test('haversine distance Cairo → Alexandria is ~180 km', () {
      final double meters = SukoonLocation.distanceMeters(
        30.0444,
        31.2357,
        31.2001,
        29.9187,
      );
      expect(meters, inInclusiveRange(170000, 190000));
      expect(SukoonLocation.arabicDistance(350), 'على بعد ٣٥٠ م');
      expect(SukoonLocation.arabicDistance(2400), 'على بعد ٢٫٤ كم');
      expect(SukoonLocation.demoSnapshot().status, SukoonLocationStatus.demo);
      expect(SukoonLocation.demoSnapshot().mapsUrl, contains('30.0444'));
    });

    test('permission info and status labels are Arabic', () {
      expect(
        SukoonPermissions.infoFor(Permission.camera).title,
        'السماح بالكاميرا',
      );
      expect(
        SukoonPermissions.infoFor(Permission.locationWhenInUse).icon,
        Icons.location_on_rounded,
      );
      expect(
        SukoonPermissions.statusLabel(PermissionStatus.permanentlyDenied),
        'مرفوض نهائيًا',
      );
    });

    test('biometric names, icons and error mapping', () {
      expect(
        SukoonBiometric.arabicName(BiometricType.face),
        'التعرف على الوجه',
      );
      expect(
        SukoonBiometric.iconFor(<BiometricType>[BiometricType.face]),
        Icons.face_retouching_natural_rounded,
      );
      expect(
        SukoonBiometric.iconFor(const <BiometricType>[]),
        Icons.fingerprint_rounded,
      );
    });
  });

  group('guarded APIs never throw on the test platform', () {
    test('battery / connectivity / location resolve to data', () async {
      final SukoonBatterySnapshot battery = await SukoonBattery.current();
      expect(battery.effectIntensity, inInclusiveRange(0, 1));
      final SukoonConnectivityState conn = await SukoonConnectivity.current();
      expect(conn.kinds, isNotEmpty);
      final SukoonLocationSnapshot loc = await SukoonLocation.current(
        demoFallback: true,
      );
      expect(loc.isAvailable, isTrue); // demo fallback guarantees a point
    });

    test('biometric / review / share / sync degrade gracefully', () async {
      expect(await SukoonBiometric.isAvailable(), isA<bool>());
      expect(await SukoonBiometric.authenticate(), isFalse);
      expect(await SukoonReview.isAvailable(), isA<bool>());
      expect(await SukoonReview.maybeAsk(null, launchCount: 1), isFalse);
      expect(
        await SukoonShare.text(null, 'مرحبًا', islandConfirmation: false),
        isA<ShareResultStatus>(),
      );
      expect(await SukoonBackgroundSync.registerPeriodic(), isA<bool>());
      expect(await SukoonBackgroundSync.cancelAll(), isA<bool>());
      expect(
        await SukoonRichHaptics.play(SukoonRichHapticPattern.bloom),
        isA<bool>(),
      );
    });

    test('system notifications init/show/cancel resolve', () async {
      expect(
        await SukoonSystemNotifications.init(requestPermission: false),
        isA<bool>(),
      );
      expect(
        await SukoonSystemNotifications.show(id: 42, title: 'اختبار'),
        isA<bool>(),
      );
      expect(await SukoonSystemNotifications.pendingIds(), isA<List<int>>());
      expect(await SukoonSystemNotifications.cancel(42), isA<bool>());
    });

    test('deep link watch emits nothing and cancels cleanly', () async {
      final List<SukoonDeepLink> seen = <SukoonDeepLink>[];
      final sub = SukoonDeepLinks.watch().listen(seen.add);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await sub.cancel();
      expect(seen, isEmpty);
      expect(await SukoonDeepLinks.initial(), isNull);
    });
  });

  group('widgets (Arabic RTL)', () {
    Widget host(Widget child) => MaterialApp(
      theme: SukoonTheme.light(),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: child),
      ),
    );

    testWidgets('device sheet shows Arabic actions and fires primary', (
      WidgetTester tester,
    ) async {
      bool tapped = false;
      await tester.pumpWidget(
        host(
          SukoonDeviceSheet(
            icon: Icons.photo_camera_rounded,
            title: 'السماح بالكاميرا',
            body: 'نحتاج الكاميرا لالتقاط الصور.',
            primaryLabel: 'السماح',
            onPrimary: () => tapped = true,
          ),
        ),
      );
      expect(find.text('السماح بالكاميرا'), findsOneWidget);
      await tester.tap(find.text('السماح'));
      expect(tapped, isTrue);
    });

    testWidgets('shake privacy veil reveals on tap', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          const SukoonShakePrivacy(
            initiallyHidden: true,
            enabled: false,
            child: SizedBox(width: 200, height: 120, child: Text('الرصيد')),
          ),
        ),
      );
      expect(find.text('محتوى خاص — اضغط للإظهار'), findsOneWidget);
      await tester.tap(find.text('محتوى خاص — اضغط للإظهار'));
      await tester.pump(SukoonMotion.bloom + const Duration(milliseconds: 50));
      final AnimatedOpacity opacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(opacity.opacity, 0);
    });

    testWidgets('tilt and location card render their content', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          Column(
            children: <Widget>[
              const SukoonTilt(enabled: false, child: Text('بطاقة')),
              SukoonLocationCard(snapshot: SukoonLocation.demoSnapshot()),
            ],
          ),
        ),
      );
      expect(find.text('بطاقة'), findsOneWidget);
      expect(find.text('موقعك الحالي'), findsOneWidget);
      expect(find.text('تجريبي'), findsOneWidget);
    });

    testWidgets('battery indicator renders without a battery', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(host(const SukoonBatteryIndicator()));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(SukoonBatteryIndicator), findsOneWidget);
      // Unmount so the polling timer is cancelled before test end.
      await tester.pumpWidget(const SizedBox());
    });
  });
}
