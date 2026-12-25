// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/kits/sukoon_glass_kits_v16.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _host(Widget kit) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: kit),
    ),
  );
}

Future<void> _pumpKit(WidgetTester tester, Widget kit) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_host(kit));
  await tester.pump(const Duration(milliseconds: 350));
  expect(tester.takeException(), isNull);
}

Future<void> _dragUntil(WidgetTester tester, Finder finder) async {
  for (int i = 0; i < 10 && finder.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -520));
    await tester.pump(const Duration(milliseconds: 300));
  }
  expect(finder, findsWidgets);
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 250));
  expect(tester.takeException(), isNull);
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    320,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump(const Duration(milliseconds: 250));
  expect(tester.takeException(), isNull);
}

void main() {
  group('v16 models', () {
    test('money + date formatting', () {
      expect(sukoonGlassMoney(12500), '12,500 ج.م');
      expect(sukoonGlassMoney(99.5), '99.50 ج.م');
      expect(sukoonGlassMoney(0), '0 ج.م');
      // 2026-12-25 is a Friday.
      expect(sukoonGlassDateLabel(DateTime(2026, 12, 25)), 'الجمعة 25 ديسمبر');
    });

    test('booking summary arithmetic + island data', () {
      final SukoonTravelSelection selection = SukoonTravelSelection(
        destination: SukoonTravelDestination.demo.first,
        checkIn: DateTime(2027, 1, 10),
        checkOut: DateTime(2027, 1, 13),
        guests: 2,
        rooms: 1,
      );
      expect(selection.nights, 3);
      final SukoonBookingSummary summary = SukoonBookingSummary.compute(
        selection: selection,
        flight: SukoonFlightOffer.demo.first, // 3450 × 2 guests
        hotel: SukoonHotelOffer.demo.first, // 1850 × 3 nights
      );
      expect(summary.flightTotal, 6900);
      expect(summary.hotelTotal, 5550);
      expect(summary.taxesAndFees, closeTo(12450 * 0.12, 0.001));
      expect(summary.grandTotal, closeTo(12450 * 1.12, 0.001));
      final SukoonIslandV5Data island = summary.toIslandData();
      expect(island.title, 'تم تأكيد الحجز');
      expect(island.valueText, summary.confirmationCode);
    });

    test('cart is immutable and totals correctly', () {
      const SukoonCart empty = SukoonCart();
      final SukoonMenuItem item = SukoonMenuItem.demo.first;
      final SukoonCart cart = empty.add(item).add(item);
      expect(empty.isEmpty, isTrue);
      expect(cart.itemCount, 2);
      expect(cart.subtotal, item.price * 2);
      expect(cart.total(deliveryFee: 20), item.price * 2 + 20);
      expect(cart.removeOne(item).quantityOf(item.id), 1);
      expect(cart.withQuantity(item, 0).isEmpty, isTrue);
      expect(const SukoonCart().total(deliveryFee: 20), 0);
    });

    test('order tracking advances and builds island data', () {
      const SukoonOrderTracking start = SukoonOrderTracking(
        stage: SukoonOrderStage.confirmed,
        etaMinutes: 30,
      );
      final SukoonOrderTracking next = start.advance();
      expect(next.stage, SukoonOrderStage.preparing);
      expect(next.etaMinutes, lessThan(30));
      expect(next.progress, closeTo(1 / 3, 0.001));
      final SukoonOrderTracking done = next.advance().advance();
      expect(done.stage.isDelivered, isTrue);
      expect(done.etaMinutes, 0);
      expect(done.advance().stage, SukoonOrderStage.delivered);
      final SukoonIslandV5Data island = next.toIslandData();
      expect(island.progress, next.progress);
      expect(island.valueText, contains('د'));
    });

    test('camera settings clamp, cycle and label', () {
      const SukoonCameraSettings settings = SukoonCameraSettings();
      expect(settings.copyWith(zoom: 99).zoom, 5);
      expect(settings.copyWith(zoom: 0.1).zoom, 0.5);
      expect(settings.copyWith(zoom: 2).zoomLabel, '2×');
      expect(settings.flash.next, SukoonFlashMode.on);
      expect(SukoonFlashMode.on.next, SukoonFlashMode.off);
      expect(settings.nextTimerSeconds, 3);
      expect(settings.copyWith(timerSeconds: 3).nextTimerSeconds, 10);
      expect(settings.copyWith(timerSeconds: 10).nextTimerSeconds, 0);
      expect(SukoonGlassCameraMode.video.isVideo, isTrue);
    });

    test('route steps clamp and build navigation island data', () {
      const SukoonRouteSummary route = SukoonRouteSummary();
      expect(route.stepAt(99), route.steps.last);
      expect(route.stepAt(-2), route.steps.first);
      final SukoonIslandV5Data island = route.stepAt(1).toIslandData();
      expect(island.kind, SukoonIslandV5Kind.navigation);
      expect(island.title, route.steps[1].instruction);
    });
  });

  group('SukoonGlassTravelKit', () {
    testWidgets('pumps at 390, books, island confirms', (
      WidgetTester tester,
    ) async {
      SukoonBookingSummary? booked;
      await _pumpKit(
        tester,
        SukoonGlassTravelKit(onBooked: (SukoonBookingSummary s) => booked = s),
      );
      expect(find.text('سافر بهدوء'), findsOneWidget);
      expect(find.text('سيوة'), findsWidgets);
      expect(find.text('وجهات مختارة'), findsOneWidget);

      // Switch results to hotels.
      await _scrollTo(tester, find.text('الفنادق'));
      await tester.tap(find.text('الفنادق'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('بيت النخيل'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Confirm the booking from the summary card.
      await _scrollTo(tester, find.text('تأكيد الحجز'));
      await tester.tap(find.text('تأكيد الحجز'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(booked, isNotNull);
      expect(booked!.grandTotal, greaterThan(0));
      expect(find.text('تم تأكيد الحجز'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('date/guest sheet opens and confirms', (
      WidgetTester tester,
    ) async {
      SukoonTravelSelection? changed;
      await _pumpKit(
        tester,
        SukoonGlassTravelKit(
          onSelectionChanged: (SukoonTravelSelection s) => changed = s,
        ),
      );
      await _scrollTo(tester, find.byIcon(Icons.calendar_month_outlined));
      await tester.tap(find.byIcon(Icons.calendar_month_outlined));
      await tester.pumpAndSettle();
      expect(find.text('التواريخ والضيوف'), findsOneWidget);
      expect(find.text('يوم الوصول'), findsOneWidget);
      await tester.ensureVisible(find.text('تأكيد التواريخ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تأكيد التواريخ'));
      await tester.pumpAndSettle();
      expect(find.text('التواريخ والضيوف'), findsNothing);
      expect(changed, isNotNull);
      expect(tester.takeException(), isNull);
    });
  });

  group('SukoonGlassFoodKit', () {
    testWidgets('pumps at 390, cart sheet, order + tracking', (
      WidgetTester tester,
    ) async {
      SukoonCart? placed;
      SukoonOrderTracking? tracking;
      await _pumpKit(
        tester,
        SukoonGlassFoodKit(
          onPlaceOrder: (SukoonCart c) => placed = c,
          onTrackingChanged: (SukoonOrderTracking t) => tracking = t,
        ),
      );
      expect(find.text('طعام يصل بهدوء'), findsOneWidget);
      expect(find.text('مطبخ الزيتون'), findsWidgets);
      // Island live-tracking state is on screen.
      expect(find.byType(SukoonOrderIslandLive), findsOneWidget);
      expect(find.text('يُحضَّر الآن'), findsWidgets);

      // Add the first dish, open the cart sheet, check out.
      await _dragUntil(tester, find.byIcon(Icons.add_rounded));
      await tester.tap(find.byIcon(Icons.add_rounded).first);
      await tester.pump(const Duration(milliseconds: 300));
      await _scrollTo(tester, find.textContaining('عرض السلة'));
      await tester.tap(find.textContaining('عرض السلة'));
      await tester.pumpAndSettle();
      expect(find.text('سلة الطلب'), findsOneWidget);
      expect(find.text('إتمام الطلب'), findsOneWidget);
      await tester.ensureVisible(find.text('إتمام الطلب'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إتمام الطلب'));
      await tester.pumpAndSettle();
      expect(placed, isNotNull);
      expect(placed!.itemCount, 1);
      expect(tracking!.stage, SukoonOrderStage.confirmed);
      expect(tester.takeException(), isNull);

      // Timeline + simulated advance.
      await _dragUntil(tester, find.text('محاكاة تقدّم الطلب'));
      expect(find.byType(SukoonOrderTimeline), findsOneWidget);
      await tester.tap(find.text('محاكاة تقدّم الطلب'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tracking!.stage, SukoonOrderStage.preparing);
      expect(tester.takeException(), isNull);
    });
  });

  group('SukoonGlassCameraKit', () {
    testWidgets('chrome only: capture, modes, flash, zoom, record', (
      WidgetTester tester,
    ) async {
      SukoonCameraSettings? captured;
      bool? recording;
      await _pumpKit(
        tester,
        SukoonGlassCameraKit(
          onCapture: (SukoonCameraSettings s) => captured = s,
          onRecordToggle: (bool r, SukoonCameraSettings s) => recording = r,
        ),
      );
      expect(find.text('صورة'), findsOneWidget);
      expect(find.textContaining('واجهة كاميرا زجاجية فقط'), findsOneWidget);
      expect(find.byType(SukoonCameraViewfinder), findsOneWidget);

      // Flash cycles auto -> on.
      await tester.tap(find.byIcon(Icons.flash_auto_outlined));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byIcon(Icons.flash_on_outlined), findsOneWidget);

      // Zoom preset.
      await tester.tap(find.text('2×'));
      await tester.pump(const Duration(milliseconds: 250));

      // Shutter captures with current settings; thumbnail badge appears.
      await tester.tap(find.byType(SukoonCameraShutterButton));
      await tester.pump(const Duration(milliseconds: 300));
      expect(captured, isNotNull);
      expect(captured!.flash, SukoonFlashMode.on);
      expect(captured!.zoom, 2);
      expect(find.text('1'), findsWidgets);

      // Video mode records instead of capturing.
      await tester.tap(find.text('فيديو'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.byType(SukoonCameraShutterButton));
      await tester.pump(const Duration(milliseconds: 300));
      expect(recording, isTrue);
      expect(find.text('جارٍ التسجيل'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('SukoonGlassMapsKit', () {
    testWidgets('procedural canvas, place card, island navigation', (
      WidgetTester tester,
    ) async {
      SukoonPlace? selected;
      SukoonRouteStep? step;
      await _pumpKit(
        tester,
        SukoonGlassMapsKit(
          onPlaceSelected: (SukoonPlace p) => selected = p,
          onStepChanged: (SukoonRouteStep s) => step = s,
        ),
      );
      expect(find.byType(SukoonGlassMapCanvas), findsOneWidget);
      expect(find.text('مقهى البتلة'), findsWidgets);
      expect(find.textContaining('ليست بلاطات حقيقية'), findsOneWidget);

      // Start navigation: island turn state + route summary appear.
      await tester.tap(find.text('الاتجاهات'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(SukoonNavigationIsland), findsOneWidget);
      expect(find.text('تابع في شارع الزيتون'), findsWidgets);
      expect(step!.instruction, 'تابع في شارع الزيتون');

      await tester.tap(find.text('الخطوة التالية (محاكاة)'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(step!.instruction, 'انعطف يمينًا عند النخلة');
      expect(find.text('انعطف يمينًا عند النخلة'), findsWidgets);

      // Selecting another place exits navigation to its card.
      await tester.tap(find.text('حديقة السكون').last);
      await tester.pump(const Duration(milliseconds: 500));
      expect(selected!.name, 'حديقة السكون');
      expect(find.byType(SukoonPlaceCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('one-liner app shells', () {
    testWidgets('SukoonGlassTravelApp pumps at 390', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const SukoonGlassTravelApp());
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('سافر بهدوء'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
