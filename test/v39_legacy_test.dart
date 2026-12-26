import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_legacy_subscreens_v28.dart';
import 'package:sukoon_ui/src/sukoon/v39/sukoon_legacy_v39.dart';

// Sukoon UI v39 legacy — the signature home, dark
// (99-signature-home-dark.png, measured severity 46.125, four
// findings) recomposed as a solid editorial ledger: the
// balance as one hero number in exact piasters instead of a
// teal glow field, «يومك في سكون» as ledger rows instead of
// equal outlined cards, the weekly seed as a working
// seven-day slider instead of a gradient ribbon, and the
// four dock tabs as written destinations. Sample figures are
// declared sample; percentages derive from piasters; state,
// controller refusals, JSON round-trip, auditInput through
// SukoonSlopAudit.check, tap interactions dark + light.

Widget _host(Widget child, {Size size = const Size(390, 4200)}) =>
    Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: SizedBox(width: size.width, height: size.height, child: child),
      ),
    );

/// Tall viewport so the lazy ListView builds the whole ledger;
/// the golden render (coordinator's) uses the real phone size.
Future<void> _pumpTall(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390, 4200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_host(child));
}

void main() {
  group('legacy facts and exact helpers', () {
    test('measured legacy severity and projection range are stated', () {
      expect(sukoonLegacyV39Version, '39.0.0');
      expect(
        SukoonLegacySignatureSlopV39.legacyFile,
        '99-signature-home-dark.png',
      );
      expect(SukoonLegacySignatureSlopV39.legacySeverity, 46.125);
      expect(SukoonLegacySignatureSlopV39.legacyFindings, 4);
      expect(SukoonLegacySignatureSlopV39.legacyHueBuckets, 5);
      expect(SukoonLegacySignatureSlopV39.legacyCoarseColors, 242);
      expect(SukoonLegacySignatureSlopV39.legacySaturatedPercent, 24);
      expect(SukoonLegacySignatureSlopV39.legacyCards, 4);
      expect(SukoonLegacySignatureSlopV39.legacyDockTabs, 4);
      expect(SukoonLegacySignatureSlopV39.weekDays, 7);
      // Centred on the measured recompositions (2.490–2.527),
      // not v38's undershooting 0.8–1.8 projection.
      expect(SukoonLegacySignatureSlopV39.projectedLow, 1.8);
      expect(SukoonLegacySignatureSlopV39.projectedHigh, 3.0);
      expect(
        SukoonLegacySignatureSlopV39.projectedSumDropMid,
        closeTo(43.725, 0.001),
      );
    });

    test('Arabic digits, grouping, tenths, money and clock are exact', () {
      expect(sukoonLegacyArabicDigitsV39(39), '٣٩');
      expect(sukoonLegacyFormatIntArV39(48250), '٤٨٬٢٥٠');
      expect(sukoonLegacyFormatIntArV39(-36), '−٣٦');
      expect(sukoonLegacyFormatTenthsArV39(461), '٤٦٫١');
      expect(sukoonLegacyFormatTenthsArV39(18), '١٫٨');
      expect(sukoonLegacyFormatTenthsArV39(30), '٣٫٠');
      expect(sukoonLegacyFormatTenthsArV39(-25), '−٢٫٥');
      expect(sukoonLegacyMoneyArV39(4825000), '٤٨٬٢٥٠ ج.م');
      expect(sukoonLegacyMoneyArV39(12345), '١٢٣٫٤٥ ج.م');
      expect(sukoonLegacyMoneyArV39(50000), '٥٠٠ ج.م');
      expect(sukoonLegacyMoneyArV39(-100), '−١ ج.م');
      expect(sukoonLegacyClockArV39(19, 5), '٧:٠٥ مساءً');
      expect(sukoonLegacyClockArV39(0, 5), '١٢:٠٥ ليلًا');
      expect(sukoonLegacyClockArV39(12, 0), '١٢:٠٠ ظهرًا');
      expect(sukoonLegacyClockArV39(9, 30), '٩:٣٠ صباحًا');
    });

    test('identity colours are the solid ledger palette', () {
      expect(SukoonLegacyV39Colors.background, const Color(0xFFF3EFE3));
      expect(SukoonLegacyV39Colors.backgroundDark, const Color(0xFF0E1712));
      expect(SukoonLegacyV39Colors.sage, const Color(0xFF33513D));
      expect(SukoonLegacyV39Colors.sageOnDark, const Color(0xFF9DB8A4));
      expect(SukoonLegacyV39Colors.goldSeed, const Color(0xFFC9A86A));
      expect(SukoonLegacyV39Colors.island, const Color(0xFF050807));
      expect(SukoonV28Palette.light.passesBodyContrast, isTrue);
      expect(SukoonV28Palette.darkPalette.passesBodyContrast, isTrue);
    });
  });

  group('signature state (balance, day rows, week slider)', () {
    test('sample: legacy figures, percentages derived from piasters', () {
      final SukoonLegacySignatureStateV39 s = sukoonLegacySignatureSampleV39();
      expect(s.ownerName, 'سارة');
      expect(s.greetingAr, 'مساء الهدوء');
      expect(s.timeAr, '٧:٠٥ مساءً');
      expect(s.notificationCount, 3);
      expect(s.balanceAr, '٤٨٬٢٥٠ ج.م');
      expect(s.monthStartPiasters, 4308000);
      expect(s.monthGrowthTenthsPercent, 120);
      expect(s.travelPercent, 72);
      expect(s.travelRemainingPiasters, 700000);
      expect(s.travelComplete, isFalse);
      expect(s.entries.length, 3);
      expect(s.selectedEntry?.id, 'agent-mail');
      expect(s.destination, SukoonSignatureDestinationV39.home);
      expect(s.lastWalletAction, isNull);
    });

    test('sample week: Friday picked, +36 since Saturday', () {
      final SukoonLegacySignatureStateV39 s = sukoonLegacySignatureSampleV39();
      expect(s.weeklySeedPoints, <int>[42, 48, 45, 57, 63, 71, 78]);
      expect(s.selectedDayAr, 'الجمعة');
      expect(s.selectedDayPoints, 78);
      expect(s.selectedDayDeltaPoints, 36);
      expect(s.weekDeltaPoints, 36);
      expect(s.bestDayIndex, 6);
      final SukoonLegacySignatureStateV39 sat = s.copyWith(selectedDayIndex: 0);
      expect(sat.selectedDayAr, 'السبت');
      expect(sat.selectedDayDeltaPoints, 0);
    });

    test('greeting follows the declared hour', () {
      final SukoonLegacySignatureStateV39 s = sukoonLegacySignatureSampleV39();
      expect(s.copyWith(hour: 8).greetingAr, 'صباح الهدوء');
      expect(s.copyWith(hour: 13).greetingAr, 'نهار الهدوء');
      expect(s.copyWith(hour: 2).greetingAr, 'ليل الهدوء');
    });

    test('travel seed completes without negative remaining', () {
      final SukoonLegacySignatureStateV39 s = sukoonLegacySignatureSampleV39()
          .copyWith(travelSavedPiasters: 2600000);
      expect(s.travelPercent, 104);
      expect(s.travelRemainingPiasters, 0);
      expect(s.travelComplete, isTrue);
    });

    test('validation refuses impossible clocks, money and weeks', () {
      final SukoonLegacySignatureStateV39 s = sukoonLegacySignatureSampleV39();
      expect(() => s.copyWith(ownerName: ''), throwsArgumentError);
      expect(() => s.copyWith(hour: 24), throwsArgumentError);
      expect(() => s.copyWith(minute: 60), throwsArgumentError);
      expect(() => s.copyWith(notificationCount: -1), throwsArgumentError);
      expect(() => s.copyWith(balancePiasters: -1), throwsArgumentError);
      // Gain eating the whole month-start is not a growth story.
      expect(
        () => s.copyWith(monthGainPiasters: s.balancePiasters),
        throwsArgumentError,
      );
      expect(() => s.copyWith(travelTargetPiasters: 0), throwsArgumentError);
      expect(
        () => s.copyWith(weeklySeedPoints: const <int>[1, 2, 3]),
        throwsArgumentError,
      );
      expect(
        () => s.copyWith(
          weeklySeedPoints: const <int>[42, 48, 45, 57, 63, 71, 101],
        ),
        throwsArgumentError,
      );
      expect(() => s.copyWith(selectedDayIndex: 7), throwsArgumentError);
      expect(
        () => s.copyWith(walletActionAmountPiasters: 0),
        throwsArgumentError,
      );
      expect(
        () => s.copyWith(entries: const <SukoonSignatureEntryV39>[]),
        throwsArgumentError,
      );
      expect(() => s.copyWith(selectedEntryId: 'nope'), throwsArgumentError);
      expect(
        () => s.copyWith(
          entries: <SukoonSignatureEntryV39>[s.entries.first, s.entries.first],
        ),
        throwsArgumentError,
      );
    });

    test('JSON round-trip preserves the whole ledger', () {
      final SukoonLegacySignatureStateV39 s = sukoonLegacySignatureSampleV39()
          .copyWith(
            selectedDayIndex: 3,
            destination: SukoonSignatureDestinationV39.agent,
            lastWalletAction: SukoonSignatureWalletActionV39.transfer,
          );
      final Map<String, Object?> json =
          jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>;
      expect(SukoonLegacySignatureStateV39.fromJson(json), s);
    });

    test('auditInput passes and chrome copy carries the sample label', () {
      final SukoonLegacySignatureStateV39 s = sukoonLegacySignatureSampleV39();
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(s.auditInput);
      expect(result.passed, isTrue, reason: result.summaryAr);
      expect(result.totalPoints, lessThanOrEqualTo(5));
      expect(s.copyLines.join('\n'), contains('عيّنة'));
      expect(s.copyLines.join('\n'), contains('٤٨٬٢٥٠ ج.م'));
      expect(s.copyLines.join('\n'), contains('٧٢٪'));
      expect(s.copyLines.join('\n'), contains('مساء الهدوء، أهلًا سارة'));
    });
  });

  group('controller mutations and named refusals', () {
    test('select entry and destination; unknown entry refuses', () {
      final SukoonLegacySignatureControllerV39 c =
          SukoonLegacySignatureControllerV39();
      expect(
        c.selectEntry('travel-seed'),
        SukoonLegacySignatureResultV39.entrySelected,
      );
      expect(c.state.selectedEntry?.id, 'travel-seed');
      expect(
        c.selectEntry('nope'),
        SukoonLegacySignatureResultV39.refusedUnknownEntry,
      );
      expect(c.state.selectedEntry?.id, 'travel-seed');
      expect(
        c.selectDestination(SukoonSignatureDestinationV39.wallet),
        SukoonLegacySignatureResultV39.destinationChanged,
      );
      expect(c.state.destination, SukoonSignatureDestinationV39.wallet);
      for (final SukoonLegacySignatureResultV39 r
          in SukoonLegacySignatureResultV39.values) {
        expect(r.labelAr, isNotEmpty);
        expect(r.isRefusal, r.name.startsWith('refused'));
      }
      c.dispose();
    });

    test('wallet intent records without moving the balance', () {
      final SukoonLegacySignatureControllerV39 c =
          SukoonLegacySignatureControllerV39();
      final int before = c.state.balancePiasters;
      expect(
        c.recordWalletAction(SukoonSignatureWalletActionV39.transfer),
        SukoonLegacySignatureResultV39.walletActionRecorded,
      );
      expect(c.state.lastWalletAction, SukoonSignatureWalletActionV39.transfer);
      expect(c.state.walletActionAmountPiasters, 50000);
      expect(c.state.balancePiasters, before);
      expect(
        c.recordWalletAction(
          SukoonSignatureWalletActionV39.topUp,
          amountPiasters: 25000,
        ),
        SukoonLegacySignatureResultV39.walletActionRecorded,
      );
      expect(c.state.walletActionAmountPiasters, 25000);
      expect(c.state.balancePiasters, before);
      c.dispose();
    });

    test('wallet refusals: non-positive and over-balance transfer', () {
      final SukoonLegacySignatureControllerV39 c =
          SukoonLegacySignatureControllerV39();
      expect(
        c.recordWalletAction(
          SukoonSignatureWalletActionV39.transfer,
          amountPiasters: 0,
        ),
        SukoonLegacySignatureResultV39.refusedAmountNotPositive,
      );
      expect(
        c.recordWalletAction(
          SukoonSignatureWalletActionV39.transfer,
          amountPiasters: c.state.balancePiasters + 100,
        ),
        SukoonLegacySignatureResultV39.refusedAmountOverBalance,
      );
      expect(c.state.lastWalletAction, isNull);
      // A top-up over the balance is fine — it adds, not spends.
      expect(
        c.recordWalletAction(
          SukoonSignatureWalletActionV39.topUp,
          amountPiasters: c.state.balancePiasters + 100,
        ),
        SukoonLegacySignatureResultV39.walletActionRecorded,
      );
      c.dispose();
    });

    test('day picks walk the week and refuse out of range', () {
      final SukoonLegacySignatureControllerV39 c =
          SukoonLegacySignatureControllerV39();
      expect(c.selectDay(0), SukoonLegacySignatureResultV39.daySelected);
      expect(c.state.selectedDayAr, 'السبت');
      expect(c.selectDay(3), SukoonLegacySignatureResultV39.daySelected);
      expect(c.state.selectedDayPoints, 57);
      expect(
        c.selectDay(7),
        SukoonLegacySignatureResultV39.refusedDayOutOfRange,
      );
      expect(
        c.selectDay(-1),
        SukoonLegacySignatureResultV39.refusedDayOutOfRange,
      );
      expect(c.state.selectedDayIndex, 3);
      c.dispose();
    });

    test('notifications clear once, then refuse by name', () {
      final SukoonLegacySignatureControllerV39 c =
          SukoonLegacySignatureControllerV39();
      expect(c.state.notificationCount, 3);
      expect(
        c.markNotificationsRead(),
        SukoonLegacySignatureResultV39.notificationsCleared,
      );
      expect(c.state.notificationCount, 0);
      expect(
        c.markNotificationsRead(),
        SukoonLegacySignatureResultV39.refusedNoNotifications,
      );
      c.dispose();
    });
  });

  group('widget (dark default, light variant)', () {
    testWidgets('dark renders hero, day rows and destinations', (
      WidgetTester tester,
    ) async {
      await _pumpTall(tester, const SukoonLegacySignatureHomeDarkV39());
      expect(find.text('مساء الهدوء، أهلًا سارة'), findsOneWidget);
      expect(find.text('٤٨٬٢٥٠ ج.م'), findsOneWidget);
      expect(find.textContaining('٧:٠٥ مساءً'), findsWidgets);
      expect(find.text('الوكيل لخّص بريدك'), findsWidgets);
      expect(find.text('هدف السفر يقترب'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('v39-signature-entry-travel-seed')),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey<String>('v39-signature-destination-settings'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('taps record wallet, rows, slider day, destination', (
      WidgetTester tester,
    ) async {
      final SukoonLegacySignatureControllerV39 c =
          SukoonLegacySignatureControllerV39();
      final List<String> events = <String>[];
      final List<(SukoonSignatureWalletActionV39, int)> wallet =
          <(SukoonSignatureWalletActionV39, int)>[];
      SukoonSignatureDestinationV39? opened;
      await _pumpTall(
        tester,
        SukoonLegacySignatureHomeDarkV39(
          controller: c,
          onWalletAction: (SukoonSignatureWalletActionV39 a, int amount) =>
              wallet.add((a, amount)),
          onDestinationChanged: (SukoonSignatureDestinationV39 d) => opened = d,
          onEventAr: events.add,
        ),
      );

      final Finder transfer = find.byKey(
        const ValueKey<String>('v39-signature-wallet-transfer'),
      );
      await tester.ensureVisible(transfer);
      await tester.tap(transfer);
      await tester.pump();
      expect(wallet, <(SukoonSignatureWalletActionV39, int)>[
        (SukoonSignatureWalletActionV39.transfer, 50000),
      ]);
      expect(c.state.balancePiasters, 4825000);

      final Finder meeting = find.byKey(
        const ValueKey<String>('v39-signature-entry-meeting-hour'),
      );
      await tester.ensureVisible(meeting);
      await tester.tap(meeting);
      await tester.pump();
      expect(c.state.selectedEntryId, 'meeting-hour');

      // RTL slider: Saturday at the right edge, Friday at the
      // left. Tapping near the right picks an early day.
      final Finder slider = find.byKey(
        const ValueKey<String>('v39-signature-week-slider'),
      );
      await tester.ensureVisible(slider);
      final Rect rect = tester.getRect(slider);
      await tester.tapAt(Offset(rect.right - 4, rect.center.dy));
      await tester.pump();
      expect(c.state.selectedDayIndex, 0);
      await tester.tapAt(Offset(rect.left + 4, rect.center.dy));
      await tester.pump();
      expect(c.state.selectedDayIndex, 6);

      final Finder bell = find.byKey(
        const ValueKey<String>('v39-signature-notifications'),
      );
      await tester.ensureVisible(bell);
      await tester.tap(bell);
      await tester.pump();
      expect(c.state.notificationCount, 0);
      await tester.tap(bell);
      await tester.pump();
      expect(events.last, contains('مرفوض'));

      final Finder agent = find.byKey(
        const ValueKey<String>('v39-signature-destination-agent'),
      );
      await tester.ensureVisible(agent);
      await tester.tap(agent);
      await tester.pump();
      expect(c.state.destination, SukoonSignatureDestinationV39.agent);
      expect(opened, SukoonSignatureDestinationV39.agent);

      final Finder open = find.byKey(
        const ValueKey<String>('v39-signature-open-destination'),
      );
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pump();
      expect(opened, SukoonSignatureDestinationV39.agent);
      expect(find.text('افتح الوكيل عند المضيف'), findsOneWidget);
      expect(tester.takeException(), isNull);
      c.dispose();
    });

    testWidgets('light variant renders the same ledger', (
      WidgetTester tester,
    ) async {
      await _pumpTall(
        tester,
        const SukoonLegacySignatureHomeDarkV39(dark: false),
      );
      expect(find.text('٤٨٬٢٥٠ ج.م'), findsOneWidget);
      expect(find.text('يومك في سكون'), findsOneWidget);
      expect(find.text('نموّ بذرة هذا الأسبوع'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
