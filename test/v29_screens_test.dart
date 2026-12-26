import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_legacy_subscreens_v28.dart';
import 'package:sukoon_ui/src/sukoon/v29/sukoon_remaining_subscreens_v29.dart';

import '../example/lib/v29_screens.dart';

// Sukoon UI v29 part A — remaining legacy sub-screens (settings,
// profile, search, store) recomposed to the v28 ledger standard.
// Data integrity, ship-gate scores, auditInput re-verified through
// SukoonSlopAudit.check, and light/dark rendering of the demo hub
// plus representative screens. "Before" scores are the visual audit
// of the legacy pattern; "after" must stay ≤ 5/30.

bool _hasDigit(String s) => s.runes.any(
  (int r) => (r >= 0x30 && r <= 0x39) || (r >= 0x660 && r <= 0x669),
);

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.rtl,
  child: MediaQuery(
    data: const MediaQueryData(size: Size(390, 844)),
    child: child,
  ),
);

void main() {
  group('remaining sub-screen data integrity', () {
    test('fourteen screens: settings 4, profile 3, search 3, store 4', () {
      expect(sukoonRemainingSubScreensV29, hasLength(14));
      expect(
        SukoonRemainingSubScreensV29.byGroup(SukoonRemainingGroupV29.settings),
        hasLength(4),
      );
      expect(
        SukoonRemainingSubScreensV29.byGroup(SukoonRemainingGroupV29.profile),
        hasLength(3),
      );
      expect(
        SukoonRemainingSubScreensV29.byGroup(SukoonRemainingGroupV29.search),
        hasLength(3),
      );
      expect(
        SukoonRemainingSubScreensV29.byGroup(SukoonRemainingGroupV29.store),
        hasLength(4),
      );
      final Set<String> ids = sukoonRemainingSubScreensV29
          .map((SukoonRemainingSubScreenDataV29 s) => s.id)
          .toSet();
      expect(ids, hasLength(14));
      expect(
        ids,
        containsAll(<String>[
          'settings-general',
          'settings-notifications',
          'settings-privacy',
          'settings-appearance',
          'profile-overview',
          'profile-edit',
          'profile-activity',
          'search-home',
          'search-results',
          'search-filters',
          'store-home',
          'store-product',
          'store-cart',
          'store-checkout',
        ]),
      );
      expect(SukoonRemainingSubScreensV29.byId('store-cart'), isNotNull);
      expect(SukoonRemainingSubScreensV29.byId('nope'), isNull);
      expect(sukoonRemainingSubScreensV29Version, '29.0.0');
      // Folios are the index order, 01–14.
      expect(
        SukoonRemainingSubScreensV29.folioOf(
          sukoonRemainingSubScreensV29.first,
        ),
        '01',
      );
      expect(
        SukoonRemainingSubScreensV29.folioOf(sukoonRemainingSubScreensV29.last),
        '14',
      );
    });

    test('every hero is a specific number, every screen has a ledger', () {
      for (final SukoonRemainingSubScreenDataV29 s
          in sukoonRemainingSubScreensV29) {
        expect(_hasDigit(s.heroValue), isTrue, reason: '${s.id} hero');
        expect(_hasDigit(s.titleAr), isTrue, reason: '${s.id} title');
        expect(_hasDigit(s.heroAr), isTrue, reason: '${s.id} lede');
        expect(_hasDigit(s.islandAr), isTrue, reason: '${s.id} island');
        expect(s.rows.length, inInclusiveRange(4, 5), reason: s.id);
        expect(s.primaryActionAr, isNotEmpty, reason: s.id);
        expect(s.legacySourceAr, contains('v'), reason: s.id);
        // Ledger values are facts: most carry a digit, none is empty.
        final int digitRows = s.rows
            .where((SukoonRemainingRowV29 r) => _hasDigit(r.value))
            .length;
        expect(digitRows, greaterThanOrEqualTo(3), reason: s.id);
        for (final SukoonRemainingRowV29 r in s.rows) {
          expect(r.label, isNotEmpty, reason: s.id);
          expect(r.value, isNotEmpty, reason: s.id);
          expect(r.note, isNotEmpty, reason: s.id);
        }
      }
    });

    test('copy is clean: no emoji icons, no vague phrases', () {
      for (final SukoonRemainingSubScreenDataV29 s
          in sukoonRemainingSubScreensV29) {
        for (final String line in s.copyLines) {
          expect(
            SukoonSlopAudit.containsEmoji(line),
            isFalse,
            reason: '${s.id}: $line',
          );
          for (final String vague in SukoonSlopAudit.vaguePhrasesAr) {
            expect(
              line.contains(vague),
              isFalse,
              reason: '${s.id}: "$vague" in "$line"',
            );
          }
        }
      }
    });

    test('store money adds up: cart rows, shipping, points, checkout', () {
      // ١٬٤٥٠ + ٦٨٠ + ٦٥٥ = ٢٬٧٨٥ products; +٦٠ shipping = ٢٬٨٤٥;
      // −٦٢ points = ٢٬٧٨٣ due. The figures are copy, so pin them.
      final SukoonRemainingSubScreenDataV29 cart =
          SukoonRemainingSubScreensV29.byId('store-cart')!;
      expect(cart.heroValue, '٢٬٨٤٥ ج.م');
      expect(cart.heroCaptionAr, contains('٢٬٧٨٥'));
      final SukoonRemainingSubScreenDataV29 checkout =
          SukoonRemainingSubScreensV29.byId('store-checkout')!;
      expect(checkout.heroValue, '٢٬٧٨٣ ج.م');
      expect(checkout.primaryActionAr, contains('٢٬٧٨٣'));
    });
  });

  group('slop scores and the ship gate', () {
    test('every screen after ≤ 5, before was worse, totals add up', () {
      for (final SukoonRemainingSubScreenDataV29 s
          in sukoonRemainingSubScreensV29) {
        expect(s.scoreAfter, lessThanOrEqualTo(5), reason: s.id);
        expect(s.scoreAfter, greaterThanOrEqualTo(0), reason: s.id);
        expect(s.scoreBefore, greaterThan(s.scoreAfter), reason: s.id);
        expect(s.scoreBefore, lessThanOrEqualTo(30), reason: s.id);
      }
      expect(SukoonRemainingSubScreensV29.allPassShipGate, isTrue);
      expect(
        SukoonRemainingSubScreensV29.totalBefore,
        sukoonRemainingSubScreensV29.fold<int>(
          0,
          (int a, SukoonRemainingSubScreenDataV29 s) => a + s.scoreBefore,
        ),
      );
      expect(SukoonRemainingSubScreensV29.totalBefore, 120);
      expect(SukoonRemainingSubScreensV29.totalAfter, 26);
      // The worst legacy screen was store home (gradient banner +
      // identical product grid, 11/30).
      final SukoonRemainingSubScreenDataV29 home =
          SukoonRemainingSubScreensV29.byId('store-home')!;
      expect(home.scoreBefore, 11);
      expect(home.scoreAfter, lessThanOrEqualTo(5));
    });

    test('recomposed layout description passes SukoonSlopAudit', () {
      for (final SukoonRemainingSubScreenDataV29 s
          in sukoonRemainingSubScreensV29) {
        final SukoonSlopAuditResult r = SukoonSlopAudit.check(s.auditInput);
        expect(r.passed, isTrue, reason: '${s.id}: ${r.summaryAr}');
        expect(r.totalPoints, lessThanOrEqualTo(5), reason: s.id);
        expect(r.items, hasLength(15), reason: s.id);
      }
    });
  });

  group('widgets render light and dark', () {
    testWidgets('demo hub renders, with and without extraTiles', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_host(const V29HubScreen()));
      expect(tester.takeException(), isNull);
      expect(
        find.text(
          '${SukoonRemainingSubScreensV29.totalBefore} ← '
          '${SukoonRemainingSubScreensV29.totalAfter}',
        ),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.textContaining('فهرس الشاشات الـ١٤ — داكن'),
        160,
      );
      expect(find.textContaining('فهرس الشاشات الـ١٤ — داكن'), findsOneWidget);
      // No coordinator rows yet: no «باقي إصدار ٢٩» rule, no placeholders.
      expect(find.text('باقي إصدار ٢٩'), findsNothing);

      await tester.pumpWidget(
        _host(
          const V29HubScreen(extraTiles: <Widget>[Text('صف إضافي من المنسق')]),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(find.text('صف إضافي من المنسق'), 160);
      expect(find.text('باقي إصدار ٢٩'), findsOneWidget);
      expect(find.text('صف إضافي من المنسق'), findsOneWidget);
    });

    testWidgets('index renders light and dark and reports taps', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SukoonRemainingSubScreenDataV29? opened;
      for (final bool dark in <bool>[false, true]) {
        await tester.pumpWidget(
          _host(
            SukoonRemainingSubIndexV29(
              dark: dark,
              onOpen: (SukoonRemainingSubScreenDataV29 s) => opened = s,
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: 'dark=$dark');
        expect(
          find.text(
            '${SukoonRemainingSubScreensV29.totalBefore} ← '
            '${SukoonRemainingSubScreensV29.totalAfter}',
          ),
          findsOneWidget,
        );
        expect(find.text('الإعدادات'), findsWidgets);
        final ColoredBox box = tester.widget<ColoredBox>(
          find.byType(ColoredBox).first,
        );
        expect(box.color, SukoonV28Palette.of(dark).background);
      }
      await tester.scrollUntilVisible(
        find.textContaining('٣ منتجات في سلتك'),
        160,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('٣ منتجات في سلتك'));
      await tester.pump();
      expect(opened?.id, 'store-cart');

      // Group filter shows one family only.
      await tester.pumpWidget(
        _host(
          const SukoonRemainingSubIndexV29(
            group: SukoonRemainingGroupV29.search,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('البحث'), findsWidgets);
      expect(find.text('المتجر'), findsNothing);
    });

    testWidgets('two screens render in both variants, action fires', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final String id in <String>[
        'settings-notifications',
        'store-checkout',
      ]) {
        final SukoonRemainingSubScreenDataV29 screen =
            SukoonRemainingSubScreensV29.byId(id)!;
        for (final bool dark in <bool>[false, true]) {
          int taps = 0;
          await tester.pumpWidget(
            _host(
              SukoonRemainingSubScreenV29(
                key: ValueKey<String>('$id-$dark'),
                data: screen,
                dark: dark,
                onPrimaryAction: () => taps++,
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: '$id $dark');
          expect(find.text(screen.heroValue), findsOneWidget, reason: id);
          expect(find.text(screen.islandAr), findsOneWidget, reason: id);
          final ColoredBox box = tester.widget<ColoredBox>(
            find.byType(ColoredBox).first,
          );
          expect(box.color, SukoonV28Palette.of(dark).background);
          await tester.scrollUntilVisible(
            find.text(screen.primaryActionAr),
            160,
          );
          await tester.tap(find.text(screen.primaryActionAr));
          expect(taps, 1, reason: '$id $dark');
          await tester.scrollUntilVisible(
            find.text('${screen.scoreBefore} ← ${screen.scoreAfter} /30'),
            160,
          );
          expect(
            find.text('${screen.scoreBefore} ← ${screen.scoreAfter} /30'),
            findsOneWidget,
            reason: id,
          );
        }
      }
    });

    testWidgets('every screen renders light and dark without overflow', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final bool dark in <bool>[false, true]) {
        for (final SukoonRemainingSubScreenDataV29 s
            in sukoonRemainingSubScreensV29) {
          await tester.pumpWidget(
            _host(
              SukoonRemainingSubScreenV29(
                key: ValueKey<String>('${s.id}-$dark'),
                data: s,
                dark: dark,
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: '${s.id} $dark');
          expect(find.text(s.heroValue), findsWidgets, reason: s.id);
        }
      }
    });
  });
}
