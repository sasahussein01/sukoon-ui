import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v30/sukoon_kits_v30.dart';

import '../example/lib/v30_kits_screens.dart';

// Sukoon UI v30 phase 16 part A — deeper health/travel/food kits as
// interactive ledgers. Exact minor-unit money, budget shares that
// sum to ١٠٠٪, water/dose/checklist/cart mutations through the
// controllers, JSON round-trips, auditInput re-verified through
// SukoonSlopAudit.check, and tap interactions on the real widgets.

Widget _host(Widget child, {Size size = const Size(390, 844)}) =>
    Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: SizedBox(width: size.width, height: size.height, child: child),
      ),
    );

void main() {
  group('exact money (minor units)', () {
    test('format: whole pounds stay whole, piastres show two decimals', () {
      expect(const SukoonMoneyV30.egp(285).formatAr(), '٢٨٥ ج.م');
      expect(const SukoonMoneyV30.egp(145, 50).formatAr(), '١٤٥٫٥٠ ج.م');
      expect(const SukoonMoneyV30.egp(1234567).formatAr(), '١٬٢٣٤٬٥٦٧ ج.م');
      expect(const SukoonMoneyV30(-7000).formatAr(), '−٧٠ ج.م');
      expect(SukoonMoneyV30.zero.formatAr(), '٠ ج.م');
    });

    test('percentBasisPoints is half-up integer math', () {
      // 14% of 375.00 = 52.50 exactly.
      expect(
        const SukoonMoneyV30.egp(375).percentBasisPoints(1400),
        const SukoonMoneyV30.egp(52, 50),
      );
      // 14% of 10.05 = 1.407 → 1.41.
      expect(
        const SukoonMoneyV30.egp(10, 5).percentBasisPoints(1400),
        const SukoonMoneyV30(141),
      );
      // 14% of 0.25 = 0.035 → 0.04 (half rounds up, not to even).
      expect(
        const SukoonMoneyV30(25).percentBasisPoints(1400),
        const SukoonMoneyV30(4),
      );
      expect(
        () => SukoonMoneyV30.zero.percentBasisPoints(-1),
        throwsArgumentError,
      );
    });

    test('splitExact parts sum back to the whole, piastre by piastre', () {
      final List<SukoonMoneyV30> shares = const SukoonMoneyV30.egp(100)
          .splitExact(3);
      expect(shares, <SukoonMoneyV30>[
        const SukoonMoneyV30(3334),
        const SukoonMoneyV30(3333),
        const SukoonMoneyV30(3333),
      ]);
      expect(
        shares.fold<SukoonMoneyV30>(
          SukoonMoneyV30.zero,
          (SukoonMoneyV30 a, SukoonMoneyV30 b) => a + b,
        ),
        const SukoonMoneyV30.egp(100),
      );
      expect(() => SukoonMoneyV30.zero.splitExact(0), throwsArgumentError);
    });

    test('basis-point shares sum to exactly 10000 (largest remainder)', () {
      final List<int> shares = sukoonBasisPointSharesV30(<int>[
        22000,
        6000,
        4500,
        2000,
        2500,
      ]);
      expect(shares.fold<int>(0, (int a, int b) => a + b), 10000);
      // Each share is the floor or the ceil of the exact share.
      const List<int> weights = <int>[22000, 6000, 4500, 2000, 2500];
      for (int i = 0; i < weights.length; i++) {
        final int floor = (weights[i] * 10000) ~/ 37000;
        expect(shares[i], anyOf(floor, floor + 1));
      }
      expect(sukoonBasisPointSharesV30(<int>[0, 0]), <int>[0, 0]);
      expect(sukoonFormatBasisPointsArV30(6250), '٦٢٫٥٪');
      expect(sukoonFormatBasisPointsArV30(6000), '٦٠٪');
    });

    test('money JSON round-trips', () {
      const SukoonMoneyV30 money = SukoonMoneyV30.egp(462, 50);
      expect(SukoonMoneyV30.fromJson(money.toJson()), money);
    });
  });

  group('health kit logic', () {
    test('sample day figures are computed from the week', () {
      final SukoonHealthStateV30 s = sukoonHealthSampleV30();
      expect(s.week, hasLength(7));
      expect(s.today.weekdayAr, 'السبت');
      expect(s.stepsRemaining, 10000 - 7340);
      expect(s.waterRemainingMl, 1000);
      expect(s.dosesTaken, 1);
      expect(s.nextDose?.id, 'dose-noon');
      expect(s.weeklyAverageSteps, 9497);
      expect(s.stepsGoalStreak, 0); // today has not met the goal yet
      final List<double> bars = s.weeklyBarFractions(
        SukoonHealthMetricV30.steps,
      );
      expect(bars, hasLength(7));
      expect(bars[3], 1.0); // Wednesday 11830 is the peak
      expect(bars.last, closeTo(7340 / 11830, 0.0001));
      expect(s.dayProgress, inInclusiveRange(0.0, 1.0));
    });

    test('add water / remove water / log + undo dose through controller', () {
      final SukoonHealthControllerV30 c = SukoonHealthControllerV30();
      addTearDown(c.dispose);
      int notifications = 0;
      c.addListener(() => notifications++);

      c.addWater(250);
      expect(c.state.today.waterMl, 1750);
      c.addWater(750);
      expect(c.state.today.waterMl, 2500);
      expect(c.state.waterRemainingMl, 0);
      expect(c.state.waterProgress, 1.0);
      c.removeWater(250);
      expect(c.state.today.waterMl, 2250);
      expect(() => c.addWater(0), throwsArgumentError);

      c.logDose('dose-noon', takenAtLabelAr: 'اتاخدت ٢:٠٥ ظهرًا');
      expect(c.state.dosesTaken, 2);
      expect(c.state.nextDose?.id, 'dose-night');
      // Logging again is a no-op, not a double dose.
      final int before = notifications;
      c.logDose('dose-noon');
      expect(notifications, before);
      expect(c.state.dosesTaken, 2);

      c.undoDose('dose-noon');
      expect(c.state.dosesTaken, 1);
      expect(c.state.doses[1].takenAtLabelAr, isNull);
      c.toggleDose('dose-night');
      expect(c.state.dosesTaken, 2);
      expect(notifications, greaterThan(0));
    });

    test('health JSON round-trips', () {
      final SukoonHealthStateV30 s = sukoonHealthSampleV30();
      final SukoonHealthStateV30 back = SukoonHealthStateV30.fromJson(
        s.toJson(),
      );
      expect(back.week, s.week);
      expect(back.doses, s.doses);
      expect(back.stepsGoal, s.stepsGoal);
      expect(back.waterGoalMl, s.waterGoalMl);
    });
  });

  group('travel kit logic', () {
    test('budget totals, shares and per-traveller split are exact', () {
      final SukoonTravelStateV30 s = sukoonTravelSampleV30(
        now: DateTime(2026, 12, 26, 9),
      );
      expect(s.plannedTotal, const SukoonMoneyV30.egp(37000));
      expect(s.spentTotal, const SukoonMoneyV30.egp(26870));
      expect(s.remainingTotal, const SukoonMoneyV30.egp(10130));
      expect(s.legsTotal, const SukoonMoneyV30.egp(25420));
      final List<int> shares = s.budgetShareBasisPoints;
      expect(shares.fold<int>(0, (int a, int b) => a + b), 10000);
      final List<SukoonMoneyV30> perTraveller = s.perTravellerShares;
      expect(perTraveller, hasLength(3));
      expect(
        perTraveller.fold<SukoonMoneyV30>(
          SukoonMoneyV30.zero,
          (SukoonMoneyV30 a, SukoonMoneyV30 b) => a + b,
        ),
        s.plannedTotal,
      );
      expect(perTraveller.first, const SukoonMoneyV30(1233334));
      // The stay line is honestly over budget by 70, not clamped.
      expect(
        s.overBudgetLines.map((SukoonBudgetLineV30 b) => b.id),
        contains('budget-stay'),
      );
      expect(s.budget.first.remaining, const SukoonMoneyV30.egp(-70));
    });

    test('countdown from an injected now, past and future', () {
      final DateTime now = DateTime(2026, 12, 26, 9);
      final SukoonTravelStateV30 s = sukoonTravelSampleV30(now: now);
      final SukoonCountdownV30 cd = s.countdown(now);
      expect(cd.days, 6);
      expect(cd.hours, 4);
      expect(cd.minutes, 25);
      expect(cd.past, isFalse);
      final SukoonCountdownV30 after = s.countdown(
        now.add(const Duration(days: 7)),
      );
      expect(after.past, isTrue);
      expect(after.labelAr, contains('عدّى على الإقلاع'));
    });

    test('checklist toggling and spending through controller', () {
      final SukoonTravelControllerV30 c = SukoonTravelControllerV30(
        sukoonTravelSampleV30(now: DateTime(2026, 12, 26, 9)),
      );
      addTearDown(c.dispose);
      expect(c.state.checklistDone, 2);
      c.toggleChecklistItem('check-boarding');
      expect(c.state.checklistDone, 3);
      expect(c.state.checklistProgress, 0.5);
      c.toggleChecklistItem('check-boarding');
      expect(c.state.checklistDone, 2);
      c.setChecklistItem('check-meds', done: true);
      expect(c.state.nextChecklistItem?.id, 'check-boarding');

      c.addSpent('budget-food', const SukoonMoneyV30.egp(550));
      expect(c.state.budget[1].spent, const SukoonMoneyV30.egp(2000));
      expect(c.state.spentTotal, const SukoonMoneyV30.egp(27420));
      expect(
        () => c.addSpent('budget-food', const SukoonMoneyV30(-1)),
        throwsArgumentError,
      );

      c.toggleLegDone('leg-flight-out');
      expect(c.state.legsDone, 1);
    });

    test('travel JSON round-trips', () {
      final SukoonTravelStateV30 s = sukoonTravelSampleV30(
        now: DateTime(2026, 12, 26, 9),
      );
      final SukoonTravelStateV30 back = SukoonTravelStateV30.fromJson(
        s.toJson(),
      );
      expect(back.destinationAr, s.destinationAr);
      expect(back.departure, s.departure);
      expect(back.legs, s.legs);
      expect(back.budget, s.budget);
      expect(back.checklist, s.checklist);
      expect(back.travellers, 3);
    });
  });

  group('food kit logic', () {
    test('sample cart: subtotal + delivery + tax = total, exactly', () {
      final SukoonFoodStateV30 s = sukoonFoodSampleV30();
      // طاجن 285 + سلطة 45×2 = 375; delivery 35 (under the 400
      // free threshold); tax 14% of 375 = 52.50; total 462.50.
      expect(s.subtotal, const SukoonMoneyV30.egp(375));
      expect(s.deliveryCharged, const SukoonMoneyV30.egp(35));
      expect(s.amountToFreeDelivery, const SukoonMoneyV30.egp(25));
      expect(s.tax, const SukoonMoneyV30.egp(52, 50));
      expect(s.total, const SukoonMoneyV30.egp(462, 50));
      expect(s.itemCount, 3);
      expect(s.prepMinutes, 35);
    });

    test('crossing the free-delivery threshold recomputes everything', () {
      final SukoonFoodControllerV30 c = SukoonFoodControllerV30();
      addTearDown(c.dispose);
      c.addItem('item-feteer'); // +145.50 → subtotal 520.50
      expect(c.state.subtotal, const SukoonMoneyV30.egp(520, 50));
      expect(c.state.deliveryIsFree, isTrue);
      expect(c.state.deliveryCharged, SukoonMoneyV30.zero);
      expect(c.state.tax, const SukoonMoneyV30.egp(72, 87));
      expect(c.state.total, const SukoonMoneyV30.egp(593, 37));
      c.removeOne('item-feteer');
      expect(c.state.total, const SukoonMoneyV30.egp(462, 50));
      // Sold-out and unknown items are refused.
      c.addItem('item-kunafa');
      c.addItem('item-nope');
      expect(c.state.quantityOf('item-kunafa'), 0);
      expect(c.state.itemCount, 3);
      // Quantity zero removes the line; cart keeps menu order.
      c.setQuantity('item-salad', 0);
      expect(c.state.cart.map((SukoonCartLineV30 l) => l.itemId), <String>[
        'item-bamia',
      ]);
      expect(() => c.setQuantity('item-salad', -1), throwsArgumentError);
    });

    test('place order freezes money, tracking advances, reorder restores', () {
      final SukoonFoodControllerV30 c = SukoonFoodControllerV30();
      addTearDown(c.dispose);
      final SukoonOrderV30? order = c.placeOrder(id: 'طلب ١٢٤٨');
      expect(order, isNotNull);
      expect(order!.total, const SukoonMoneyV30.egp(462, 50));
      expect(order.step, SukoonOrderStepV30.placed);
      expect(c.state.cartIsEmpty, isTrue);
      expect(c.state.total, SukoonMoneyV30.zero);
      // Empty cart cannot place a second order.
      expect(c.placeOrder(id: 'طلب ١٢٤٩'), isNull);

      c.advanceOrderStep();
      expect(c.state.lastOrder!.step, SukoonOrderStepV30.preparing);
      expect(c.state.lastOrder!.etaMinutes, 30);
      c.advanceOrderStep();
      c.advanceOrderStep();
      expect(c.state.lastOrder!.isDelivered, isTrue);
      expect(c.state.lastOrder!.trackingProgress, 1.0);
      c.advanceOrderStep(); // no-op once delivered
      expect(c.state.lastOrder!.step, SukoonOrderStepV30.delivered);

      final int restored = c.reorder();
      expect(restored, 2);
      expect(c.state.quantityOf('item-bamia'), 1);
      expect(c.state.quantityOf('item-salad'), 2);
      expect(c.state.total, const SukoonMoneyV30.egp(462, 50));
    });

    test('reorder of the sample delivered order recomputes its total', () {
      final SukoonFoodControllerV30 c = SukoonFoodControllerV30();
      addTearDown(c.dispose);
      c.clearCart();
      expect(c.reorder(), 2);
      // ملوخية 320 + شوربة 60×2 = 440, free delivery, tax 61.60.
      expect(c.state.subtotal, const SukoonMoneyV30.egp(440));
      expect(c.state.deliveryCharged, SukoonMoneyV30.zero);
      expect(c.state.total, const SukoonMoneyV30.egp(501, 60));
    });

    test('food JSON round-trips including the last order', () {
      final SukoonFoodStateV30 s = sukoonFoodSampleV30();
      final SukoonFoodStateV30 back = SukoonFoodStateV30.fromJson(s.toJson());
      expect(back.menu, s.menu);
      expect(back.cart, s.cart);
      expect(back.total, s.total);
      expect(back.lastOrder!.id, s.lastOrder!.id);
      expect(back.lastOrder!.total, s.lastOrder!.total);
      expect(back.lastOrder!.step, SukoonOrderStepV30.delivered);
    });
  });

  group('slop self-check (auditInput)', () {
    test('all three kits pass the ≤5 ship gate on their sample copy', () {
      final List<SukoonSlopAuditInput> inputs = <SukoonSlopAuditInput>[
        sukoonHealthSampleV30().auditInput,
        sukoonTravelSampleV30(now: DateTime(2026, 12, 26, 9)).auditInput,
        sukoonFoodSampleV30().auditInput,
      ];
      for (final SukoonSlopAuditInput input in inputs) {
        final SukoonSlopAuditResult result = SukoonSlopAudit.check(input);
        expect(result.passed, isTrue, reason: result.summaryAr);
        expect(result.totalPoints, lessThanOrEqualTo(5));
      }
      expect(sukoonKitsV30Version, '30.0.0');
    });
  });

  group('interactive widgets (tap updates state)', () {
    Future<void> scrollUp(WidgetTester tester) async {
      await tester.drag(find.byType(ListView).first, const Offset(0, 2400));
      await tester.pumpAndSettle();
    }

    Future<void> scrollTo(WidgetTester tester, Finder finder) async {
      for (int i = 0; i < 24 && finder.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -520));
        await tester.pumpAndSettle();
      }
      expect(finder, findsWidgets);
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
    }

    testWidgets('health: water chip and dose row update the ledger', (
      WidgetTester tester,
    ) async {
      final SukoonHealthControllerV30 c = SukoonHealthControllerV30();
      addTearDown(c.dispose);
      await tester.pumpWidget(_host(SukoonHealthKitV30(controller: c)));
      await scrollTo(tester, find.text('١٬٥٠٠ / ٢٬٥٠٠ مل'));
      expect(find.text('١٬٥٠٠ / ٢٬٥٠٠ مل'), findsOneWidget);

      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v30-health-add-water-250')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v30-health-add-water-250')),
      );
      await tester.pump();
      expect(c.state.today.waterMl, 1750);
      await scrollUp(tester);
      await scrollTo(tester, find.text('١٬٧٥٠ / ٢٬٥٠٠ مل'));
      expect(find.text('١٬٧٥٠ / ٢٬٥٠٠ مل'), findsOneWidget);

      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v30-dose-dose-noon')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v30-dose-dose-noon')),
      );
      await tester.pump();
      expect(c.state.dosesTaken, 2);
      expect(find.text('اتاخدت ٢ من ٣'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('travel: checklist row ticks and progress follows', (
      WidgetTester tester,
    ) async {
      final SukoonTravelControllerV30 c = SukoonTravelControllerV30(
        sukoonTravelSampleV30(now: DateTime(2026, 12, 26, 9)),
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _host(
          SukoonTravelKitV30(controller: c, now: DateTime(2026, 12, 26, 9)),
        ),
      );
      await scrollTo(tester, find.text('خلص ٢ من ٦'));
      expect(find.text('خلص ٢ من ٦'), findsOneWidget);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v30-check-check-meds')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v30-check-check-meds')),
      );
      await tester.pump();
      expect(c.state.checklistDone, 3);
      await scrollUp(tester);
      await scrollTo(tester, find.text('خلص ٣ من ٦'));
      expect(find.text('خلص ٣ من ٦'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('food: stepper re-adds the total; primary places order', (
      WidgetTester tester,
    ) async {
      final SukoonFoodControllerV30 c = SukoonFoodControllerV30();
      addTearDown(c.dispose);
      await tester.pumpWidget(_host(SukoonFoodKitV30(controller: c)));
      expect(find.text('٤٦٢٫٥٠ ج.م'), findsWidgets);

      // +1 سلطة (45) → subtotal 420, free delivery, tax 58.80.
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v30-menu-item-salad')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v30-food-add-item-salad')),
      );
      await tester.pump();
      expect(c.state.quantityOf('item-salad'), 3);
      expect(c.state.total, const SukoonMoneyV30.egp(478, 80));

      await scrollTo(tester, find.text('اطلب دلوقتي بـ٤٧٨٫٨٠ ج.م'));
      await tester.tap(find.text('اطلب دلوقتي بـ٤٧٨٫٨٠ ج.م'));
      await tester.pump();
      expect(c.state.cartIsEmpty, isTrue);
      expect(c.state.lastOrder!.step, SukoonOrderStepV30.placed);

      await scrollUp(tester);
      await scrollTo(tester, find.text('تتبع طلب ١٢٤٨'));
      expect(find.text('تتبع طلب ١٢٤٨'), findsOneWidget);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v30-food-advance-order')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v30-food-advance-order')),
      );
      await tester.pump();
      expect(c.state.lastOrder!.step, SukoonOrderStepV30.preparing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('hub and all kits render light + dark at phone size', (
      WidgetTester tester,
    ) async {
      final List<Widget> screens = <Widget>[
        const V30KitsHubScreen(),
        const V30HealthScreen(),
        const V30HealthScreen(dark: true),
        const V30TravelScreen(),
        const V30TravelScreen(dark: true),
        const V30FoodScreen(),
        const V30FoodScreen(dark: true),
      ];
      for (final Widget screen in screens) {
        await tester.pumpWidget(_host(screen));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$screen');
      }
      // Hub extraTiles hook renders coordinator rows.
      await tester.pumpWidget(
        _host(const V30KitsHubScreen(extraTiles: <Widget>[Text('سطر المنسق')])),
      );
      await tester.pump();
      await scrollTo(tester, find.text('سطر المنسق'));
      expect(find.text('باقي إصدار ٣٠'), findsOneWidget);
      expect(find.text('سطر المنسق'), findsOneWidget);
    });
  });
}
