// Sukoon Plus state tests — purchase state machine, analytics
// sinks/funnels, guarded helpers, directions math, device parsing,
// URL normalization, BLE sorting, voice level normalization.

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_plus/sukoon_plus.dart';

void main() {
  group('purchase state machine', () {
    test('happy path: load → buy → pending → purchased → owned', () {
      SukoonPurchaseState state = const SukoonPurchaseState();
      state = sukoonPurchaseReduce(state, const SukoonProductsLoading());
      expect(state.phase, SukoonPurchasePhase.loadingProducts);
      state = sukoonPurchaseReduce(
        state,
        const SukoonProductsLoaded(SukoonMockProducts.all),
      );
      expect(state.phase, SukoonPurchasePhase.ready);
      state = sukoonPurchaseReduce(
        state,
        const SukoonPurchaseStarted('sukoon_plus_monthly'),
      );
      expect(state.phase, SukoonPurchasePhase.purchasing);
      expect(state.isBusy, isTrue);
      state = sukoonPurchaseReduce(
        state,
        const SukoonPurchasePending('sukoon_plus_monthly'),
      );
      expect(state.phase, SukoonPurchasePhase.pending);
      state = sukoonPurchaseReduce(
        state,
        const SukoonPurchaseSucceeded('sukoon_plus_monthly'),
      );
      expect(state.phase, SukoonPurchasePhase.purchased);
      expect(state.owns('sukoon_plus_monthly'), isTrue);
    });

    test('illogical transitions are ignored', () {
      const SukoonPurchaseState idle = SukoonPurchaseState();
      // Success without a started purchase changes nothing.
      final SukoonPurchaseState after = sukoonPurchaseReduce(
        idle,
        const SukoonPurchaseSucceeded('x'),
      );
      expect(after.phase, SukoonPurchasePhase.idle);
      expect(after.ownedIds, isEmpty);
      // Buy before products load is ignored.
      expect(
        sukoonPurchaseReduce(idle, const SukoonPurchaseStarted('x')).phase,
        SukoonPurchasePhase.idle,
      );
    });

    test('restore grants ownership; cancel/error carry Arabic messages', () {
      SukoonPurchaseState state = sukoonPurchaseReduce(
        const SukoonPurchaseState(),
        const SukoonPurchaseSucceeded('y', restored: true),
      );
      expect(state.phase, SukoonPurchasePhase.restored);
      expect(state.owns('y'), isTrue);
      state = sukoonPurchaseReduce(state, const SukoonPurchaseCancelled());
      expect(state.messageAr, contains('أُلغيت'));
      state = sukoonPurchaseReduce(state, const SukoonStoreUnavailable());
      expect(state.phase, SukoonPurchasePhase.unavailable);
    });

    test('mock store completes a purchase end to end', () async {
      final SukoonPayments payments = SukoonPayments(
        config: const SukoonPaymentsConfig(mockDelay: Duration.zero),
      );
      await payments.loadProducts();
      expect(payments.state.products.length, 3);
      await payments.buy(payments.state.products.first);
      expect(payments.state.phase, SukoonPurchasePhase.purchased);
      expect(payments.state.owns('sukoon_plus_monthly'), isTrue);
      await payments.restore();
      expect(payments.state.phase, SukoonPurchasePhase.restored);
      payments.dispose();
    });

    test('failed verification blocks the entitlement', () async {
      final SukoonPayments payments = SukoonPayments(
        config: SukoonPaymentsConfig(
          mockDelay: Duration.zero,
          verifyPurchase: (String id, String? purchaseId) async => false,
        ),
      );
      await payments.loadProducts();
      await payments.buy(payments.state.products.first);
      expect(payments.state.phase, SukoonPurchasePhase.error);
      expect(payments.state.ownedIds, isEmpty);
      payments.dispose();
    });
  });

  group('analytics', () {
    test('event names are sanitized to Firebase rules', () {
      expect(sukoonSanitizeEventName('Add To Cart!'), 'add_to_cart');
      expect(sukoonSanitizeEventName('123 go'), 'event_123_go');
      expect(sukoonSanitizeEventName(''), 'event_');
      expect(sukoonSanitizeEventName('a' * 60).length, 40);
    });

    test('memory sink records, caps and counts', () async {
      final SukoonMemoryAnalyticsSink sink = SukoonMemoryAnalyticsSink(
        capacity: 3,
      );
      final SukoonAnalytics analytics = SukoonAnalytics(
        sinks: <SukoonAnalyticsSink>[sink],
      );
      for (int i = 0; i < 5; i++) {
        await analytics.logEvent('tap', <String, Object>{'i': i});
      }
      expect(sink.events.length, 3);
      expect(sink.countOf('tap'), 3);
      await analytics.setUserId('user-1');
      expect(sink.userId, 'user-1');
    });

    test('funnel completion ratio', () async {
      final SukoonAnalytics analytics = SukoonAnalytics();
      for (int i = 0; i < 4; i++) {
        await analytics.funnelStep('checkout', 'cart');
      }
      await analytics.funnelStep('checkout', 'pay');
      await analytics.funnelStep('checkout', 'pay');
      await analytics.funnelStep('checkout', 'done');
      expect(
        analytics.funnelCompletion('checkout', <String>['cart', 'pay', 'done']),
        0.25,
      );
      expect(analytics.funnelCompletion('nope', <String>['a']), 0);
      expect(analytics.memorySink!.countOf('funnel_step'), 7);
    });

    test('a throwing sink does not break the others', () async {
      final SukoonMemoryAnalyticsSink memory = SukoonMemoryAnalyticsSink();
      final SukoonAnalytics analytics = SukoonAnalytics(
        sinks: <SukoonAnalyticsSink>[_ThrowingSink(), memory],
      );
      await analytics.logEvent('hello');
      expect(memory.countOf('hello'), 1);
    });
  });

  group('guarded helpers + Arabic formatting', () {
    test('guard converts throws to Arabic failures', () async {
      final SukoonPlusResult<int> ok = await sukoonPlusGuard<int>(
        () async => 7,
      );
      expect(ok.isOk, isTrue);
      expect(ok.value, 7);
      final SukoonPlusResult<int> bad = await sukoonPlusGuard<int>(
        () async => throw StateError('boom'),
      );
      expect(bad.isOk, isFalse);
      expect(bad.errorAr, isNotEmpty);
    });

    test('Arabic digits, durations, distances', () {
      expect(sukoonPlusArabicDigits('49.5'), '٤٩٫٥');
      expect(sukoonPlusArabicDuration(const Duration(seconds: 30)), '٣٠ ثانية');
      expect(sukoonPlusArabicDuration(const Duration(minutes: 45)), '٤٥ دقيقة');
      expect(
        sukoonPlusArabicDuration(const Duration(hours: 1, minutes: 20)),
        'ساعة و٢٠ دقيقة',
      );
      expect(sukoonPlusArabicDistance(850), '٨٥٠ م');
      expect(sukoonPlusArabicDistance(2400), '٢٫٤ كم');
    });
  });

  group('directions', () {
    test('mock Cairo route totals and ETA', () {
      const SukoonRoute route = SukoonRoute.mockCairo;
      expect(route.totalDistanceMeters, 12650);
      // 3+7+5+6+9 = 30 min + 6 traffic = 36.
      expect(route.totalDuration, const Duration(minutes: 36));
      final DateTime arrival = route.arrivalAt(DateTime(2026, 1, 1, 10, 0));
      expect(arrival, DateTime(2026, 1, 1, 10, 36));
      expect(route.progressAfter(const Duration(minutes: 18)), 0.5);
      expect(sukoonArabicClock(DateTime(2026, 1, 1, 10, 45)), '١٠:٤٥ ص');
      expect(sukoonArabicClock(DateTime(2026, 1, 1, 13, 5)), '١:٠٥ م');
    });

    test('OSRM maneuver mapping', () {
      expect(
        SukoonManeuverStyle.fromOsrm('turn', 'left'),
        SukoonManeuver.turnLeft,
      );
      expect(
        SukoonManeuverStyle.fromOsrm('roundabout', null),
        SukoonManeuver.roundabout,
      );
      expect(
        SukoonManeuverStyle.fromOsrm('arrive', null),
        SukoonManeuver.arrive,
      );
      expect(
        SukoonManeuverStyle.fromOsrm('continue', 'straight'),
        SukoonManeuver.straight,
      );
    });
  });

  group('device + browser + links (pure parts)', () {
    test('device map parsing (Android + iOS shapes)', () {
      final android = sukoonParseDeviceMap(<String, dynamic>{
        'brand': 'samsung',
        'model': 'SM-A725F',
        'isPhysicalDevice': true,
        'version': <String, dynamic>{'release': '13', 'sdkInt': 33},
      });
      expect(android.model, 'SM-A725F');
      expect(android.os, contains('Android 13'));
      final ios = sukoonParseDeviceMap(<String, dynamic>{
        'name': 'iPhone',
        'model': 'iPhone15,2',
        'systemName': 'iOS',
        'systemVersion': '17.4',
        'isPhysicalDevice': true,
      });
      expect(ios.os, 'iOS 17.4');
    });

    test('URL normalization', () {
      expect(
        sukoonNormalizeUrl('example.com')!.toString(),
        'https://example.com',
      );
      expect(sukoonNormalizeUrl('https://sukoon.dev/x')!.host, 'sukoon.dev');
      expect(
        sukoonNormalizeUrl('أفضل قهوة في القاهرة')!.host,
        'duckduckgo.com',
      );
      expect(sukoonNormalizeUrl('   '), isNull);
      expect(sukoonIsSecureUrl(Uri.parse('https://a.b')), isTrue);
      expect(sukoonIsSecureUrl(Uri.parse('http://a.b')), isFalse);
    });

    test('link classification', () {
      expect(sukoonClassifyLink('tel:+20100'), SukoonLinkKind.phone);
      expect(sukoonClassifyLink('mailto:a@b.c'), SukoonLinkKind.email);
      expect(sukoonClassifyLink('geo:30,31'), SukoonLinkKind.maps);
      expect(sukoonClassifyLink('https://x.dev'), SukoonLinkKind.web);
    });

    test('mock geocoder returns Cairo without a device', () async {
      final SukoonGeocoder geocoder = SukoonGeocoder();
      final SukoonPlusResult<SukoonPlace> result = await geocoder.fromAddress(
        'التحرير',
      );
      expect(result.isOk, isTrue);
      expect(result.value!.isMock, isTrue);
      expect(result.value!.latitude, closeTo(30.0444, 0.001));
    });
  });

  group('hardware + voice (pure/mock parts)', () {
    test('BLE sorting, filtering and signal labels', () {
      final List<SukoonBleDevice> sorted = sukoonSortBleDevices(
        SukoonMockBleScanner.demoDevices,
      );
      expect(sorted.first.nameAr, 'سماعات سكون');
      expect(sorted.last.rssi, -91);
      expect(
        sukoonSortBleDevices(
          SukoonMockBleScanner.demoDevices,
          connectableOnly: true,
        ).length,
        3,
      );
      expect(sorted.first.signalLabelAr, 'ممتازة');
      expect(sorted.first.signalStrength, inInclusiveRange(0, 1));
    });

    test('mock BLE scanner streams devices gradually', () async {
      final SukoonMockBleScanner scanner = SukoonMockBleScanner(
        stepDelay: Duration.zero,
      );
      final List<List<SukoonBleDevice>> emissions = await scanner
          .scan()
          .toList();
      expect(emissions.length, 4);
      expect(emissions.last.length, 4);
      expect(scanner.status, SukoonPlusStatus.mockReady);
    });

    test('sound level normalization clamps to 0..1', () {
      expect(sukoonNormalizeSoundLevel(-10), 0);
      expect(sukoonNormalizeSoundLevel(20), 1);
      expect(sukoonNormalizeSoundLevel(4), closeTo(0.5, 0.01));
    });

    test('mock voice listens and speaks without permission', () async {
      final SukoonVoice voice = SukoonVoice(
        config: const SukoonVoiceConfig(
          mockDelay: Duration(milliseconds: 30),
          mockPhraseAr: 'افتح الخريطة',
        ),
      );
      expect(await voice.initialize(), SukoonPlusStatus.mockReady);
      final List<SukoonSpeechResult> results = <SukoonSpeechResult>[];
      await voice.listen(onResult: results.add);
      for (
        int i = 0;
        i < 100 && (results.isEmpty || !results.last.isFinal);
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      expect(results.last.isFinal, isTrue);
      expect(results.last.text, 'افتح الخريطة');
      expect(results.last.isMock, isTrue);
      expect(await voice.speak('أهلًا'), isTrue);
      voice.dispose();
    });

    test('mock NFC reports availability and delivers a tag', () async {
      final SukoonNfcReader reader = SukoonNfcReader();
      expect(await reader.availability(), SukoonNfcAvailability.mock);
      SukoonNfcTag? tag;
      final bool started = await reader.start(
        onTag: (SukoonNfcTag t) => tag = t,
      );
      expect(started, isTrue);
      expect(tag?.isMock, isTrue);
      await reader.stop();
    });
  });

  group('media/system bridges (mock)', () {
    test('home widget mirror saves and reads', () async {
      final SukoonHomeWidget widget = SukoonHomeWidget();
      expect(
        await widget.saveAndUpdate(<String, Object?>{'title': 'سكون'}),
        isTrue,
      );
      expect(await widget.read('title'), 'سكون');
    });

    test('quick actions install in mock mode', () async {
      final SukoonQuickActions actions = SukoonQuickActions();
      expect(
        await actions.install(
          SukoonQuickActions.defaultsAr,
          onAction: (String type) {},
        ),
        isTrue,
      );
      expect(actions.installed.length, 3);
      await actions.clear();
      expect(actions.installed, isEmpty);
    });

    test('background service mock start/stop state', () async {
      final SukoonBackgroundService service = SukoonBackgroundService();
      expect(await service.isRunning(), isFalse);
      expect(await service.configure(onStart: (dynamic instance) {}), isTrue);
      expect(await service.start(), isTrue);
      expect(await service.isRunning(), isTrue);
    });

    test('audio handler queue + play/pause state', () async {
      final List<String> played = <String>[];
      final SukoonAudioHandler handler = SukoonAudioHandler(
        onPlayTrack: (SukoonAudioTrack track) async => played.add(track.id),
      );
      await handler.loadQueue(const <SukoonAudioTrack>[
        SukoonAudioTrack(id: '1', titleAr: 'أغنية هادئة'),
        SukoonAudioTrack(id: '2', titleAr: 'بودكاست سكون'),
      ]);
      expect(handler.currentTrack!.id, '1');
      await handler.play();
      expect(played, <String>['1']);
      expect(handler.playbackState.value.playing, isTrue);
      await handler.skipToNext();
      expect(handler.currentTrack!.id, '2');
      await handler.pause();
      expect(handler.playbackState.value.playing, isFalse);
    });

    test('stripe mock pays without config; live needs pk_ key', () async {
      final SukoonStripe mock = SukoonStripe(
        config: const SukoonStripeConfig(mockDelay: Duration.zero),
      );
      expect(mock.status, SukoonPlusStatus.mockReady);
      expect(
        await mock.pay(clientSecretProvider: () async => null),
        SukoonStripeOutcome.mockPaid,
      );
      SukoonStripe unconfigured = SukoonStripe(
        config: SukoonStripeConfig(mode: SukoonPlusMode.live),
      );
      expect(unconfigured.status, SukoonPlusStatus.needsConfig);
      expect(
        await unconfigured.pay(clientSecretProvider: () async => 'secret'),
        SukoonStripeOutcome.needsConfig,
      );
    });

    test('crash bridge without DSN keeps local breadcrumbs', () async {
      final SukoonCrash crash = SukoonCrash();
      bool ran = false;
      await crash.init(() async => ran = true);
      expect(ran, isTrue);
      await crash.breadcrumb('فتح الشاشة الرئيسية');
      await crash.captureException(StateError('x'), hintAr: 'خطأ تجريبي');
      expect(crash.breadcrumbs.length, 2);
      expect(crash.status, SukoonPlusStatus.mockReady);
    });

    test('ads init in mock mode needs no account', () async {
      expect(
        await SukoonAds.initialize(const SukoonAdsConfig()),
        SukoonPlusStatus.mockReady,
      );
      expect(
        await SukoonAds.initialize(
          const SukoonAdsConfig(mode: SukoonPlusMode.live),
        ),
        SukoonPlusStatus.needsConfig,
      );
    });
  });
}

class _ThrowingSink implements SukoonAnalyticsSink {
  @override
  String get nameAr => 'فاشل';

  @override
  Future<void> log(SukoonAnalyticsEvent event) async =>
      throw StateError('sink down');

  @override
  Future<void> setUserId(String? userId) async => throw StateError('down');

  @override
  Future<void> setUserProperty(String name, String? value) async =>
      throw StateError('down');
}
