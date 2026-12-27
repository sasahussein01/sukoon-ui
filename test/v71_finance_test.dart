// v71 finance + wallet tests: keypad, eye toggle, owed actions,
// segmented filter, gauge clamp, AA contrast, one-primary audit,
// wallet actions, composition guard good/bad, pay sheet QR.
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('ar'),
  supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  builder: (context, built) =>
      Directionality(textDirection: TextDirection.rtl, child: built!),
  home: Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: child,
    ),
  ),
);

void main() {
  group('keypad composer', () {
    testWidgets('input, decimal guard, delete, submit amount', (tester) async {
      double? submitted;
      await tester.pumpWidget(
        _wrap(SukoonKeypadComposer(onSubmit: (a) => submitted = a)),
      );
      for (final k in ['2', '5', '0', '.', '5', '.', '7']) {
        await tester.tap(find.byKey(ValueKey('sukoon-key-$k')));
        await tester.pump();
      }
      // Second dot ignored, two decimals kept: 250.57
      expect(find.text('250.57'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('sukoon-key-⌫')));
      await tester.pump();
      expect(find.text('250.5'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('sukoon-keypad-submit')));
      await tester.pump();
      expect(submitted, 250.5);
    });

    testWidgets('category and date chips report selection', (tester) async {
      String? category;
      String? date;
      await tester.pumpWidget(
        _wrap(
          SukoonKeypadComposer(
            initialAmount: '90',
            onCategoryChanged: (c) => category = c,
            onDateChanged: (d) => date = d,
          ),
        ),
      );
      await tester.tap(find.text('مواصلات'));
      await tester.tap(find.text('أمس'));
      await tester.pump();
      expect(category, 'مواصلات');
      expect(date, 'أمس');
    });
  });

  testWidgets('balance eye toggle hides and shows', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const SukoonFinanceBalanceCard(
          accountName: 'حسابك الرئيسي',
          maskedNumber: '•••• ٤٨٢١',
          balance: 46380,
        ),
      ),
    );
    expect(find.textContaining('46,380'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sukoon-balance-eye')));
    await tester.pump();
    expect(find.text('••••••'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sukoon-balance-eye')));
    await tester.pump();
    expect(find.textContaining('46,380'), findsOneWidget);
  });

  testWidgets('owed actions fire remind / received callbacks', (tester) async {
    SukoonOwedEntry? reminded;
    SukoonOwedEntry? received;
    await tester.pumpWidget(
      _wrap(
        SukoonOwedLedger(
          entries: SukoonFinanceSamples.owed,
          onRemind: (e) => reminded = e,
          onMarkReceived: (e) => received = e,
        ),
      ),
    );
    expect(find.text('تم الاستلام'), findsWidgets);
    expect(find.text('مدفوع'), findsOneWidget);
    expect(find.text('مستحق'), findsNWidgets(2));
    await tester.tap(find.text('تذكير').first);
    await tester.pump();
    expect(reminded?.name, 'أحمد سامي');
    // First «تم الاستلام» in tree order is row 1's action chip;
    // the settled row's status pill comes later.
    await tester.tap(find.text('تم الاستلام').first);
    await tester.pump();
    expect(received?.name, 'أحمد سامي');
  });

  testWidgets('activity segmented filters income and spend', (tester) async {
    await tester.pumpWidget(
      _wrap(const SukoonActivityLedger(entries: SukoonFinanceSamples.activity)),
    );
    expect(find.text('مرتب يناير'), findsOneWidget);
    expect(find.text('سوبر ماركت'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sukoon-activity-segment-1')));
    await tester.pump();
    expect(find.text('مرتب يناير'), findsOneWidget);
    expect(find.text('سوبر ماركت'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('sukoon-activity-segment-2')));
    await tester.pump();
    expect(find.text('مرتب يناير'), findsNothing);
    expect(find.text('سوبر ماركت'), findsOneWidget);
  });

  test('arc gauge progress clamps 0..1', () {
    expect(
      const SukoonArcGauge(progress: 1.7, centerLabel: 'x').clampedProgress,
      1.0,
    );
    expect(
      const SukoonArcGauge(progress: -0.4, centerLabel: 'x').clampedProgress,
      0.0,
    );
    expect(
      const SukoonArcGauge(progress: 0.62, centerLabel: 'x').clampedProgress,
      0.62,
    );
  });

  test('finance theme text pairs meet WCAG AA', () {
    const th = SukoonFinanceTheme.deep;
    for (final bg in [th.background, th.surface, th.surfaceRaised]) {
      expect(
        SukoonFinanceTheme.contrastRatio(th.ink, bg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        SukoonFinanceTheme.contrastRatio(th.muted, bg),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        SukoonFinanceTheme.contrastRatio(th.faint, bg),
        greaterThanOrEqualTo(4.5),
      );
    }
    expect(
      SukoonFinanceTheme.contrastRatio(th.accent, th.background),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      SukoonFinanceTheme.contrastRatio(th.onAccent, th.accent),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      SukoonFinanceTheme.contrastRatio(th.positive, th.background),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      SukoonFinanceTheme.contrastRatio(th.negative, th.background),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('amount formatting groups thousands, drops whole decimals', () {
    expect(SukoonFinanceTheme.formatAmount(8420), '8,420');
    expect(SukoonFinanceTheme.formatAmount(12345.5), '12,345.50');
    expect(SukoonFinanceTheme.formatAmount(-300), '-300');
  });

  testWidgets('finance app home has exactly one hero number', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar'),
        home: Scaffold(body: SukoonFinanceApp()),
      ),
    );
    await tester.pump();
    expect(find.byType(SukoonSafeSpendHero), findsOneWidget);
    expect(find.text('آمن للصرف'), findsOneWidget);
  });

  group('wallet shell', () {
    testWidgets('four actions + shield fire callbacks', (tester) async {
      final actions = <SukoonWalletAction>[];
      var shield = 0;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          home: Scaffold(
            body: SukoonWalletShell(
              userName: 'أحمد سامي',
              onAction: actions.add,
              onShield: () => shield++,
            ),
          ),
        ),
      );
      await tester.pump();
      for (final a in SukoonWalletAction.values) {
        await tester.tap(
          find.byKey(ValueKey('sukoon-wallet-action-${a.name}')),
        );
        await tester.pump();
      }
      expect(actions, SukoonWalletAction.values);
      await tester.tap(find.byKey(const ValueKey('sukoon-wallet-shield')));
      await tester.pump();
      expect(shield, 1);
      expect(find.text('حماية'), findsOneWidget);
    });

    testWidgets('guard passes the locked wallet shell', (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('ar'),
          home: Scaffold(
            body: SukoonCompositionGuard(
              child: SukoonWalletShell(userName: 'أحمد سامي'),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('sukoon-guard-banner')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('guard banners a bad composition (assert off)', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('ar'),
          home: Scaffold(
            body: SukoonCompositionGuard(
              assertOnViolation: false,
              input: SukoonCompositionInputV2(
                primaryCount: 3,
                equalCardStack: 4,
                hasGradient: true,
                hasGlow: true,
                emojiIcons: 2,
              ),
              child: SizedBox.expand(),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('sukoon-guard-banner')), findsOneWidget);
    });

    testWidgets('guard assert fails loudly on bad composition', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('ar'),
          home: Scaffold(
            body: SukoonCompositionGuard(
              input: SukoonCompositionInputV2(primaryCount: 3),
              child: SizedBox.expand(),
            ),
          ),
        ),
      );
      await tester.pump();
      final ex = tester.takeException();
      expect(ex, isA<AssertionError>());
    });
  });

  testWidgets('pay sheet renders real QR and confirm fires', (tester) async {
    var confirmed = 0;
    await tester.pumpWidget(
      _wrap(
        SukoonWalletPaySheet(
          merchantName: 'أمازون مصر',
          amount: 1250,
          brand: SukoonBrand.amazon,
          qrPayload: 'sukoon-pay:amazon-eg:1250.00:EGP:demo',
          onConfirm: () => confirmed++,
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('sukoon-pay-qr')), findsOneWidget);
    expect(find.byType(SukoonQrCodeView), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sukoon-pay-confirm')));
    await tester.pump();
    expect(confirmed, 1);
  });
}
