// Sukoon UI v11 — adaptive shell + growth kits tests.
// Imports the new libraries directly (coordinator wires the exports).

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {bool scroll = false}) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(body: scroll ? SingleChildScrollView(child: child) : child),
  );
}

void _surface(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

const List<SukoonShellDestination> _destinations = <SukoonShellDestination>[
  SukoonShellDestination(
    icon: Icons.home_rounded,
    label: 'الرئيسية',
    badgeCount: 3,
  ),
  SukoonShellDestination(icon: Icons.wallet_rounded, label: 'المحفظة'),
  SukoonShellDestination(icon: Icons.person_rounded, label: 'حسابي'),
];

void main() {
  group('form factor breakpoints (pure logic)', () {
    test('classifies every device class', () {
      expect(formFactorForSize(const Size(198, 242)), SukoonFormFactor.watch);
      expect(formFactorForSize(const Size(390, 844)), SukoonFormFactor.phone);
      expect(
        formFactorForSize(const Size(673, 841)),
        SukoonFormFactor.foldable,
      );
      expect(formFactorForSize(const Size(820, 1180)), SukoonFormFactor.tablet);
      expect(
        formFactorForSize(const Size(1440, 900)),
        SukoonFormFactor.desktop,
      );
      expect(formFactorForSize(const Size(1920, 1080)), SukoonFormFactor.tv);
    });

    test('ultrawide desktop is not a TV, tvHint forces TV', () {
      expect(
        formFactorForSize(const Size(2560, 1080)),
        SukoonFormFactor.desktop,
      );
      expect(
        formFactorForSize(const Size(1280, 720), tvHint: true),
        SukoonFormFactor.tv,
      );
    });

    test('breakpoint edges', () {
      expect(formFactorForSize(const Size(599, 900)), SukoonFormFactor.phone);
      expect(
        formFactorForSize(const Size(600, 900)),
        SukoonFormFactor.foldable,
      );
      expect(formFactorForSize(const Size(720, 1000)), SukoonFormFactor.tablet);
      expect(
        formFactorForSize(const Size(1200, 800)),
        SukoonFormFactor.desktop,
      );
      // هاتف صغير ليس ساعة.
      expect(formFactorForSize(const Size(320, 640)), SukoonFormFactor.phone);
    });
  });

  group('adaptive shell layouts', () {
    testWidgets('phone width shows bottom pill nav, tap reports', (
      WidgetTester tester,
    ) async {
      _surface(tester, 390, 844);
      int selected = 0;
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonAdaptiveShell(
                destinations: _destinations,
                selectedIndex: selected,
                onDestinationSelected: (int i) => setState(() => selected = i),
                body: Center(child: Text('صفحة $selected')),
              );
            },
          ),
        ),
      );
      await _settle(tester);

      expect(
        find.byKey(const ValueKey<String>('sukoon-shell-bottom-nav')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('sukoon-shell-rail')),
        findsNothing,
      );
      expect(find.text('الرئيسية'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.wallet_rounded));
      await _settle(tester);
      expect(selected, 1);
      expect(find.text('صفحة 1'), findsOneWidget);
      expect(find.text('المحفظة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tablet width shows navigation rail', (
      WidgetTester tester,
    ) async {
      _surface(tester, 820, 1180);
      await tester.pumpWidget(
        _wrap(
          SukoonAdaptiveShell(
            destinations: _destinations,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            bodies: const <Widget>[
              Center(child: Text('أ')),
              Center(child: Text('ب')),
              Center(child: Text('ج')),
            ],
          ),
        ),
      );
      await _settle(tester);

      expect(
        find.byKey(const ValueKey<String>('sukoon-shell-rail')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('sukoon-shell-bottom-nav')),
        findsNothing,
      );
      expect(find.text('المحفظة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('desktop shows sidebar, TV shows focusable top tiles', (
      WidgetTester tester,
    ) async {
      _surface(tester, 1440, 900);
      await tester.pumpWidget(
        _wrap(
          SukoonAdaptiveShell(
            destinations: _destinations,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            title: 'سكون برو',
            body: const Center(child: Text('محتوى')),
          ),
        ),
      );
      await _settle(tester);
      expect(
        find.byKey(const ValueKey<String>('sukoon-shell-sidebar')),
        findsOneWidget,
      );
      expect(find.text('سكون برو'), findsOneWidget);

      int tvSelected = -1;
      await tester.pumpWidget(
        _wrap(
          SukoonAdaptiveShell(
            destinations: _destinations,
            selectedIndex: 0,
            onDestinationSelected: (int i) => tvSelected = i,
            formFactorOverride: SukoonFormFactor.tv,
            body: const Center(child: Text('تلفاز')),
          ),
        ),
      );
      await _settle(tester);
      expect(
        find.byKey(const ValueKey<String>('sukoon-shell-tv-bar')),
        findsOneWidget,
      );
      expect(find.byType(SukoonFocusRing), findsNWidgets(3));
      await tester.tap(find.text('المحفظة'));
      await _settle(tester);
      expect(tvSelected, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('watch override shows compact vertical list', (
      WidgetTester tester,
    ) async {
      _surface(tester, 390, 844);
      await tester.pumpWidget(
        _wrap(
          SukoonAdaptiveShell(
            destinations: _destinations,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            formFactorOverride: SukoonFormFactor.watch,
            body: const Center(child: Text('ساعة')),
          ),
        ),
      );
      await _settle(tester);
      expect(
        find.byKey(const ValueKey<String>('sukoon-shell-watch-list')),
        findsOneWidget,
      );
      expect(find.text('حسابي'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('two-pane + device frame + dashboard shell', () {
    testWidgets('two-pane collapses on phone and expands on tablet', (
      WidgetTester tester,
    ) async {
      _surface(tester, 390, 844);
      bool back = false;
      Widget pane({required bool showSecondary}) => _wrap(
        SukoonTwoPane(
          primary: const Center(child: Text('القائمة')),
          secondary: const Center(child: Text('التفاصيل')),
          showSecondary: showSecondary,
          onBack: () => back = true,
        ),
      );

      await tester.pumpWidget(pane(showSecondary: false));
      await _settle(tester);
      expect(find.text('القائمة'), findsOneWidget);
      expect(find.text('التفاصيل'), findsNothing);

      await tester.pumpWidget(pane(showSecondary: true));
      await _settle(tester);
      expect(find.text('التفاصيل'), findsOneWidget);
      expect(find.text('القائمة'), findsNothing);
      await tester.tap(find.text('رجوع'));
      expect(back, isTrue);

      _surface(tester, 1024, 768);
      await tester.pumpWidget(pane(showSecondary: false));
      await _settle(tester);
      expect(
        find.byKey(const ValueKey<String>('sukoon-two-pane-wide')),
        findsOneWidget,
      );
      expect(find.text('القائمة'), findsOneWidget);
      expect(find.text('التفاصيل'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('device frame makes inner shell react to framed device', (
      WidgetTester tester,
    ) async {
      _surface(tester, 1400, 1000);
      await tester.pumpWidget(
        _wrap(
          Center(
            child: SukoonDeviceFrame(
              formFactor: SukoonFormFactor.phone,
              maxHeight: 800,
              child: SukoonAdaptiveShell(
                destinations: _destinations,
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                body: const Center(child: Text('داخل الإطار')),
              ),
            ),
          ),
        ),
      );
      await _settle(tester);
      // رغم أن النافذة سطح مكتب، القشرة داخل إطار الهاتف تعرض حبّة سفلية.
      expect(
        find.byKey(const ValueKey<String>('sukoon-shell-bottom-nav')),
        findsOneWidget,
      );
      expect(find.textContaining('هاتف'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dashboard shell: sidebar+topbar on desktop, pill on phone', (
      WidgetTester tester,
    ) async {
      _surface(tester, 1440, 900);
      await tester.pumpWidget(
        _wrap(
          SukoonDashboardShell(
            destinations: _destinations,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            title: 'لوحة النمو',
            subtitle: 'نظرة شاملة',
            content: const Center(child: Text('رسوم')),
          ),
        ),
      );
      await _settle(tester);
      expect(
        find.byKey(const ValueKey<String>('sukoon-dashboard-topbar')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('sukoon-shell-sidebar')),
        findsOneWidget,
      );

      _surface(tester, 390, 844);
      await tester.pumpWidget(
        _wrap(
          SukoonDashboardShell(
            destinations: _destinations,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            title: 'لوحة النمو',
            content: const Center(child: Text('رسوم')),
          ),
        ),
      );
      await _settle(tester);
      expect(
        find.byKey(const ValueKey<String>('sukoon-shell-bottom-nav')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('coach tour', () {
    testWidgets('next advances, skip and finish report', (
      WidgetTester tester,
    ) async {
      _surface(tester, 390, 844);
      bool skipped = false;
      bool finished = false;
      const List<SukoonCoachStep> steps = <SukoonCoachStep>[
        SukoonCoachStep(
          title: 'الخطوة الأولى',
          body: 'هنا محفظتك',
          targetRect: Rect.fromLTWH(24, 80, 160, 90),
        ),
        SukoonCoachStep(
          title: 'الخطوة الثانية',
          body: 'وهنا الإعدادات',
          targetRect: Rect.fromLTWH(200, 80, 140, 90),
        ),
      ];

      await tester.pumpWidget(
        _wrap(
          SukoonCoachTour(
            steps: steps,
            onSkip: () => skipped = true,
            onFinish: () => finished = true,
            child: const Center(child: Text('الشاشة')),
          ),
        ),
      );
      await _settle(tester);
      expect(find.text('الخطوة الأولى'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('sukoon-coach-spotlight')),
        findsOneWidget,
      );

      await tester.tap(find.text('التالي'));
      await _settle(tester);
      expect(find.text('الخطوة الثانية'), findsOneWidget);
      expect(find.text('ابدأ الآن'), findsOneWidget);

      await tester.tap(find.text('ابدأ الآن'));
      await _settle(tester);
      expect(finished, isTrue);
      expect(skipped, isFalse);

      // جولة جديدة: التخطي.
      await tester.pumpWidget(
        _wrap(
          SukoonCoachTour(
            steps: steps,
            onSkip: () => skipped = true,
            child: const Center(child: Text('الشاشة')),
          ),
        ),
      );
      await _settle(tester);
      await tester.tap(find.text('تخطي الجولة'));
      await _settle(tester);
      expect(skipped, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('flags + A/B', () {
    testWidgets('flag toggle and variant chip report callbacks', (
      WidgetTester tester,
    ) async {
      _surface(tester, 500, 1000);
      final List<(String, bool)> toggles = <(String, bool)>[];
      final List<(String, String)> variants = <(String, String)>[];
      await tester.pumpWidget(
        _wrap(
          SukoonFeatureFlagsPanel(
            flags: SukoonGrowthSamples.flags,
            onFlagChanged: (SukoonFeatureFlag f, bool v) =>
                toggles.add((f.id, v)),
            onVariantChanged: (SukoonFeatureFlag f, String v) =>
                variants.add((f.id, v)),
          ),
          scroll: true,
        ),
      );
      await _settle(tester);
      expect(find.text('المحفظة الجديدة'), findsOneWidget);
      expect(find.text('متغير ب'), findsOneWidget);

      // بدّل علم «سمة الزيتوني الداكن» (الثالث، معطّل).
      await tester.tap(find.bySemanticsLabel('تبديل سمة الزيتوني الداكن'));
      await _settle(tester);
      expect(toggles, <(String, bool)>[('dark_olive', true)]);

      await tester.tap(find.text('متغير أ'));
      await _settle(tester);
      expect(variants, <(String, String)>[('wallet_v2', 'أ')]);

      // مرشح «معطّلة» يخفي المفعّلة.
      await tester.tap(find.textContaining('معطّلة'));
      await _settle(tester);
      expect(find.text('مساعد الذكاء'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('A/B switcher reports variant and shows winner', (
      WidgetTester tester,
    ) async {
      _surface(tester, 500, 900);
      SukoonABVariant? chosen;
      await tester.pumpWidget(
        _wrap(
          SukoonABTestSwitcher(
            variants: SukoonGrowthSamples.abVariants,
            selectedId: 'a',
            onChanged: (SukoonABVariant v) => chosen = v,
          ),
          scroll: true,
        ),
      );
      await _settle(tester);
      expect(find.text('الأفضل حتى الآن'), findsOneWidget);
      expect(find.text('23.1%'), findsOneWidget);

      await tester.tap(find.text('ب — الجديد'));
      await _settle(tester);
      expect(chosen?.id, 'b');
      expect(tester.takeException(), isNull);
    });
  });

  group('analytics + crash', () {
    testWidgets('analytics dashboard renders all four sections', (
      WidgetTester tester,
    ) async {
      _surface(tester, 1100, 1400);
      await tester.pumpWidget(
        _wrap(
          const SukoonAnalyticsDashboard(
            kpis: SukoonGrowthSamples.kpis,
            funnel: SukoonGrowthSamples.funnel,
            retention: SukoonGrowthSamples.retention,
            cohorts: SukoonGrowthSamples.cohorts,
            retentionLabels: <String>['أسبوع 0', 'أسبوع 7'],
            cohortPeriodLabels: <String>['أ0', 'أ1', 'أ2', 'أ3', 'أ4'],
          ),
          scroll: true,
        ),
      );
      await _settle(tester);
      expect(find.text('المستخدمون النشطون'), findsOneWidget);
      expect(find.text('قمع التحويل'), findsOneWidget);
      expect(find.text('منحنى الاحتفاظ'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('sukoon-retention-curve')),
        findsOneWidget,
      );
      expect(find.text('خريطة الأفواج الحرارية'), findsOneWidget);
      expect(find.text('فوج يناير'), findsOneWidget);
      expect(find.text('71%'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('crash card expands stack and sends', (
      WidgetTester tester,
    ) async {
      _surface(tester, 500, 1000);
      SukoonCrashReport? sent;
      await tester.pumpWidget(
        _wrap(
          SukoonCrashReportCard(
            report: const SukoonCrashReport(
              title: 'Null check operator used on a null value',
              message: 'حدث أثناء فتح المحفظة',
              stackTrace:
                  '#0 Wallet.open (wallet.dart:42)\n'
                  '#1 Home.build (home.dart:18)\n'
                  '#2 Element.rebuild (framework.dart:1)\n'
                  '#3 ComponentElement.mount (framework.dart:2)\n'
                  '#4 RootElement.mount (framework.dart:3)',
              appVersion: '11.0.0',
              device: 'Samsung SM-A725F',
              fatal: true,
            ),
            onSend: (SukoonCrashReport r) => sent = r,
          ),
          scroll: true,
        ),
      );
      await _settle(tester);
      expect(find.text('انهيار'), findsOneWidget);
      expect(find.textContaining('RootElement'), findsNothing);

      await tester.tap(find.text('عرض التتبع كاملًا'));
      await _settle(tester);
      expect(find.textContaining('RootElement'), findsOneWidget);

      await tester.tap(find.text('إرسال التقرير'));
      await _settle(tester);
      expect(sent?.appVersion, '11.0.0');
      expect(find.text('تم الإرسال، شكرًا لك'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('feedback + whats new + rating', () {
    testWidgets('feedback sheet: face, annotation stroke, submit', (
      WidgetTester tester,
    ) async {
      _surface(tester, 500, 1400);
      SukoonFeedbackResult? result;
      await tester.pumpWidget(
        _wrap(
          SukoonFeedbackSheet(onSubmit: (SukoonFeedbackResult r) => result = r),
          scroll: true,
        ),
      );
      await _settle(tester);

      await tester.tap(find.byIcon(Icons.sentiment_satisfied_rounded));
      await _settle(tester);
      expect(find.text('راضٍ'), findsOneWidget);

      await tester.drag(
        find.byKey(const ValueKey<String>('sukoon-annotation-canvas')),
        const Offset(70, 36),
      );
      await _settle(tester);
      expect(find.textContaining('تم تحديد'), findsOneWidget);

      await tester.tap(find.text('إرسال الملاحظات'));
      await _settle(tester);
      expect(result?.rating, 4);
      expect(result?.annotationStrokes, hasLength(1));
      expect(find.text('وصلت ملاحظاتك، شكرًا لك'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets("what's new lists entries and done reports", (
      WidgetTester tester,
    ) async {
      _surface(tester, 500, 1000);
      bool done = false;
      await tester.pumpWidget(
        _wrap(
          SukoonWhatsNewSheet(
            version: '11.0.0',
            entries: const <SukoonChangelogEntry>[
              SukoonChangelogEntry(
                title: 'قشرة تكيفية لكل الأجهزة',
                body: 'ساعة وهاتف وتابلت وتلفاز وويب بواجهة واحدة',
                icon: Icons.devices_rounded,
                tag: 'جديد',
              ),
              SukoonChangelogEntry(
                title: 'أدوات نمو',
                body: 'جولات تعريفية وتحليلات واختبارات A/B',
                tag: 'جديد',
              ),
            ],
            onDone: () => done = true,
          ),
          scroll: true,
        ),
      );
      await _settle(tester);
      expect(find.text('ما الجديد'), findsOneWidget);
      expect(find.text('الإصدار 11.0.0'), findsOneWidget);
      expect(find.text('قشرة تكيفية لكل الأجهزة'), findsOneWidget);

      await tester.tap(find.text('رائع، لنبدأ'));
      await _settle(tester);
      expect(done, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('rating prompt branches: high stars to store', (
      WidgetTester tester,
    ) async {
      _surface(tester, 500, 900);
      int? storeRating;
      await tester.pumpWidget(
        _wrap(
          SukoonRatingPrompt(
            onRateInStore: (int r) => storeRating = r,
            onFeedback: (int r, String? reason) {},
          ),
          scroll: true,
        ),
      );
      await _settle(tester);

      await tester.tap(
        find.byKey(const ValueKey<String>('sukoon-rating-star-5')),
      );
      await _settle(tester);
      expect(find.text('قيّم في المتجر'), findsOneWidget);
      expect(find.text('إرسال ملاحظاتي'), findsNothing);

      await tester.tap(find.text('قيّم في المتجر'));
      await _settle(tester);
      expect(storeRating, 5);
      expect(find.text('شكرًا من القلب'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('rating prompt branches: low stars to feedback', (
      WidgetTester tester,
    ) async {
      _surface(tester, 500, 900);
      (int, String?)? feedback;
      await tester.pumpWidget(
        _wrap(
          SukoonRatingPrompt(
            onRateInStore: (int r) {},
            onFeedback: (int r, String? reason) => feedback = (r, reason),
          ),
          scroll: true,
        ),
      );
      await _settle(tester);

      await tester.tap(
        find.byKey(const ValueKey<String>('sukoon-rating-star-2')),
      );
      await _settle(tester);
      expect(find.text('قيّم في المتجر'), findsNothing);
      expect(find.text('إرسال ملاحظاتي'), findsOneWidget);

      await tester.tap(find.text('بطيء أحيانًا'));
      await _settle(tester);
      await tester.tap(find.text('إرسال ملاحظاتي'));
      await _settle(tester);
      expect(feedback, (2, 'بطيء أحيانًا'));
      expect(tester.takeException(), isNull);
    });
  });
}
