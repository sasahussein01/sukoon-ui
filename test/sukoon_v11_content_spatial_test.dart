// Sukoon UI v11 — content/documents + spatial/wow tests.
// Imports the new libraries directly (coordinator wires the exports).

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {bool reduceMotion = false}) {
  return MaterialApp(
    theme: SukoonLuxury.calmLight(),
    darkTheme: SukoonLuxury.agentDark(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(
      body: reduceMotion
          ? MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: child,
            )
          : child,
    ),
  );
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

void _web(WidgetTester tester) {
  tester.view.physicalSize = const Size(2560, 1600);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

Future<void> _pump(WidgetTester tester, [int ms = 400]) async {
  await tester.pump();
  await tester.pump(Duration(milliseconds: ms));
}

void main() {
  group('documents', () {
    test('invoice totals are computed (subtotal/discount/tax/balance)', () {
      const SukoonInvoiceData invoice = SukoonInvoiceData(
        number: 'T-1',
        issuer: 'سكون',
        client: 'عميل',
        issuedLabel: 'اليوم',
        dueLabel: 'غدًا',
        taxRate: 0.15,
        discount: 100,
        paidAmount: 500,
        items: <SukoonInvoiceItem>[
          SukoonInvoiceItem(description: 'أ', quantity: 2, unitPrice: 300),
          SukoonInvoiceItem(description: 'ب', unitPrice: 400),
        ],
      );
      expect(invoice.subtotal, 1000);
      expect(invoice.taxableBase, 900);
      expect(invoice.taxAmount, closeTo(135, 0.001));
      expect(invoice.total, closeTo(1035, 0.001));
      expect(invoice.balanceDue, closeTo(535, 0.001));
      expect(invoice.isPaid, isFalse);
      expect(invoice.effectiveStatus, 'بانتظار السداد');
      expect(SukoonDocFormat.amount(1234567.5), '1,234,567.50');
      expect(SukoonDocFormat.money(49, 'ر.س'), '49.00 ر.س');
    });

    testWidgets('invoice/report/certificate render at phone width', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          const SingleChildScrollView(
            child: Column(
              children: <Widget>[
                SukoonInvoiceDoc(data: SukoonContentSamples.invoice),
                SizedBox(height: 24),
                SukoonReportDoc(data: SukoonContentSamples.report),
                SizedBox(height: 24),
                SukoonCertificateDoc(data: SukoonContentSamples.certificate),
              ],
            ),
          ),
        ),
      );
      await _pump(tester);
      expect(find.byType(SukoonInvoiceDoc), findsOneWidget);
      expect(find.byType(SukoonReportDoc), findsOneWidget);
      expect(find.byType(SukoonCertificateDoc), findsOneWidget);
      expect(find.byType(SukoonQrPlaceholder), findsNWidgets(3));
      expect(find.byType(SukoonDocumentSeal), findsWidgets);
      expect(find.text('INV-1042'.replaceAll('INV', '#INV')), findsOneWidget);
      expect(find.text('سارة الحربي'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('email templates render all three kinds', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      int cta = 0;
      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: Column(
              children: <Widget>[
                SukoonEmailTemplateKit(
                  data: SukoonContentSamples.welcomeEmail,
                  onCta: () => cta++,
                ),
                SukoonEmailTemplateKit(data: SukoonContentSamples.receiptEmail),
                SukoonEmailTemplateKit(
                  data: SukoonContentSamples.newsletterEmail,
                ),
              ],
            ),
          ),
        ),
      );
      await _pump(tester);
      expect(find.byType(SukoonEmailTemplateKit), findsNWidgets(3));
      expect(find.text('٣٢٤ ر.س'), findsOneWidget);
      await tester.tap(find.text('ابدأ رحلتك'));
      await _pump(tester);
      expect(cta, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('landing + storefront', () {
    testWidgets('pricing toggle changes displayed price', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<bool> billing = <bool>[];
      final List<(String, bool)> chosen = <(String, bool)>[];
      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: SukoonLandingPricing(
              plans: SukoonContentSamples.pricingPlans,
              onBillingChanged: billing.add,
              onPlanSelected: (SukoonPricingPlan p, bool y) =>
                  chosen.add((p.name, y)),
            ),
          ),
        ),
      );
      await _pump(tester);
      expect(find.text('49'), findsOneWidget);
      expect(find.text('149'), findsOneWidget);
      await tester.tap(find.text('سنوي'));
      await _pump(tester, 500);
      expect(billing, <bool>[true]);
      expect(find.text('39'), findsOneWidget);
      expect(find.text('119'), findsOneWidget);
      expect(find.text('49'), findsNothing);
      // Choose the highlighted plan.
      await tester.ensureVisible(find.text('الأكثر اختيارًا'));
      await _pump(tester);
      await tester.tap(find.text('ابدأ الآن').at(1));
      await _pump(tester);
      expect(chosen, <(String, bool)>[('الاحترافية', true)]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('one-liner landing page builds full luxury page (web)', (
      WidgetTester tester,
    ) async {
      _web(tester);
      await tester.pumpWidget(
        _wrap(
          const SukoonLandingPage(
            brand: 'سكون',
            headline: 'تصميم هادئ… يليق بمنتجك',
          ),
        ),
      );
      await _pump(tester, 600);
      expect(find.byType(SukoonLandingHero), findsOneWidget);
      expect(find.byType(SukoonLandingFeatures), findsOneWidget);
      expect(find.byType(SukoonLandingPricing), findsOneWidget);
      expect(find.byType(SukoonLandingTestimonials), findsOneWidget);
      expect(find.byType(SukoonLandingFaq), findsOneWidget);
      expect(find.byType(SukoonLandingFooter), findsOneWidget);
      expect(find.text('تصميم هادئ… يليق بمنتجك'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('one-liner landing page fits phone without overflow', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          const SukoonLandingPage(
            brand: 'سكون',
            headline: 'تصميم هادئ… يليق بمنتجك',
          ),
        ),
      );
      await _pump(tester, 600);
      expect(find.byType(SukoonLandingPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('storefront grid reports add-to-cart, discount math', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<String> cart = <String>[];
      await tester.pumpWidget(
        _wrap(
          SukoonStorefront(
            brand: 'متجر سكون',
            headline: 'قطع هادئة… تُقتنى',
            products: SukoonContentSamples.storeProducts,
            onAddToCart: (SukoonStoreProduct p) => cart.add(p.id),
          ),
        ),
      );
      await _pump(tester, 600);
      expect(find.byType(SukoonStoreProductCard), findsNWidgets(4));
      expect(
        SukoonContentSamples.storeProducts.first.discountFraction,
        closeTo(1 - 349 / 449, 0.001),
      );
      await tester.ensureVisible(find.text('مصباح البذرة الذهبية'));
      await _pump(tester);
      await tester.tap(find.byIcon(Icons.shopping_bag_rounded).first);
      await _pump(tester);
      expect(cart, <String>['lamp']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('faq accordion opens another answer', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          const SingleChildScrollView(
            child: SukoonLandingFaq(items: SukoonContentSamples.faq),
          ),
        ),
      );
      await _pump(tester, 600);
      await tester.tap(find.text('هل أحتاج صورًا خارجية للبدء؟'));
      await _pump(tester, 600);
      expect(find.textContaining('كل الفن إجرائي'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('readers', () {
    test('article estimated minutes from word count', () {
      final SukoonArticleData a = SukoonArticleData(
        title: 't',
        author: 'a',
        dateLabel: 'd',
        paragraphs: <String>[List<String>.filled(360, 'كلمة').join(' ')],
      );
      expect(a.wordCount, 360);
      expect(a.estimatedMinutes, 2);
    });

    testWidgets('article progress advances on scroll, font controls work', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<double> progress = <double>[];
      final List<double> scales = <double>[];
      await tester.pumpWidget(
        _wrap(
          Padding(
            padding: const EdgeInsets.all(20),
            child: SukoonArticleReader(
              data: SukoonContentSamples.article,
              onProgressChanged: progress.add,
              onFontScaleChanged: scales.add,
            ),
          ),
        ),
      );
      await _pump(tester, 600);
      expect(find.textContaining('دقائق قراءة · 0٪'), findsOneWidget);
      await tester.tap(find.text('A+'));
      await _pump(tester);
      expect(scales, <double>[1.1]);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -900),
      );
      await _pump(tester, 600);
      expect(progress, isNotEmpty);
      expect(progress.last, greaterThan(0.1));
      expect(find.textContaining('دقائق قراءة · 0٪'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('book next button, swipe and bookmark', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<int> pages = <int>[];
      final List<(int, bool)> bookmarks = <(int, bool)>[];
      await tester.pumpWidget(
        _wrap(
          Padding(
            padding: const EdgeInsets.all(20),
            child: SukoonBookReader(
              data: SukoonContentSamples.book,
              onPageChanged: pages.add,
              onBookmarkChanged: (int p, bool b) => bookmarks.add((p, b)),
            ),
          ),
        ),
      );
      await _pump(tester, 600);
      expect(find.text('صفحة 1 من 4 · 25٪'), findsOneWidget);
      await tester.tap(find.text('التالي'));
      await _pump(tester, 700);
      expect(pages.last, 1);
      expect(find.text('صفحة 2 من 4 · 50٪'), findsOneWidget);
      // Swipe to the next page (RTL: drag rightwards advances).
      await tester.drag(find.byType(PageView), const Offset(420, 0));
      await _pump(tester, 700);
      expect(pages.last, 2);
      expect(find.text('صفحة 3 من 4 · 75٪'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
      await _pump(tester);
      expect(bookmarks, <(int, bool)>[(2, true)]);
      expect(tester.takeException(), isNull);
    });
  });

  group('spatial', () {
    test('tilt math: identity at zero, rotates with input', () {
      final Matrix4 zero = SukoonTiltMath.matrixFor(Offset.zero, 11);
      expect(zero.storage[0], closeTo(1, 0.0001));
      final Matrix4 tilted = SukoonTiltMath.matrixFor(
        const Offset(0.8, -0.5),
        11,
      );
      expect(tilted.storage, isNot(equals(zero.storage)));
      expect(
        SukoonTiltMath.specularAlignment(const Offset(1, 1)),
        const Alignment(0.9, 0.9),
      );
      expect(
        SukoonTiltMath.layerOffset(const Offset(1, 0), 0.5),
        const Offset(7, 0),
      );
    });

    testWidgets('tilt card transforms with controlled input + layers', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: SizedBox(
              width: 300,
              height: 200,
              child: SukoonTiltCardV2(
                tilt: Offset(0.8, -0.5),
                child: ColoredBox(color: Color(0xFF0B6552)),
                layers: <SukoonTiltLayer>[
                  SukoonTiltLayer(
                    depth: 1,
                    child: Center(child: Text('طبقة عائمة')),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await _pump(tester);
      expect(find.text('طبقة عائمة'), findsOneWidget);
      final Iterable<Transform> transforms = tester.widgetList<Transform>(
        find.descendant(
          of: find.byType(SukoonTiltCardV2),
          matching: find.byType(Transform),
        ),
      );
      final bool hasPerspective = transforms.any(
        (Transform t) => t.transform.storage[11] != 0,
      );
      expect(hasPerspective, isTrue);
      final bool layerShifted = transforms.any(
        (Transform t) => t.transform.storage[12] > 5,
      );
      expect(layerShifted, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('particle field animates; reduced motion is static', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      SukoonParticlePainter painterOf() {
        final CustomPaint paint = tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .firstWhere((CustomPaint p) => p.painter is SukoonParticlePainter);
        return paint.painter! as SukoonParticlePainter;
      }

      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            height: 300,
            child: SukoonParticleField(mode: SukoonParticleMode.fireflies),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(painterOf().timeSeconds, greaterThan(0));

      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            height: 300,
            child: SukoonParticleField(mode: SukoonParticleMode.snow),
          ),
          reduceMotion: true,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(painterOf().timeSeconds, 0);
      expect(tester.takeException(), isNull);
    });

    test('particle positions are deterministic and bounded', () {
      final Offset a = SukoonParticleMath.positionAt(
        mode: SukoonParticleMode.seed,
        seed: 7,
        index: 3,
        timeSeconds: 5,
      );
      final Offset b = SukoonParticleMath.positionAt(
        mode: SukoonParticleMode.seed,
        seed: 7,
        index: 3,
        timeSeconds: 5,
      );
      expect(a, b);
      expect(a.dx, inInclusiveRange(0, 1));
      expect(a.dy, inInclusiveRange(0, 1));
    });

    testWidgets('aurora, morph, glass, parallax and cover flow render', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: Column(
              children: <Widget>[
                const SizedBox(
                  height: 180,
                  child: SukoonAuroraV2(child: Center(child: Text('شفق'))),
                ),
                const SizedBox(
                  height: 160,
                  child: SukoonLiquidMorph(progress: 0.5, child: Text('مورف')),
                ),
                const SizedBox(
                  height: 160,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      ColoredBox(color: Color(0xFF14493C)),
                      SukoonGlassRefractionCard(child: Text('زجاج منكسر')),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 140,
                  child: SukoonParallaxLayers(
                    offset: Offset(0.5, -0.2),
                    layers: <SukoonParallaxLayer>[
                      SukoonParallaxLayer(
                        depth: 0.2,
                        child: ColoredBox(color: Color(0xFFD9EADF)),
                      ),
                      SukoonParallaxLayer(
                        depth: 1,
                        child: Center(child: Text('بارالاكس')),
                      ),
                    ],
                  ),
                ),
                const SukoonCoverFlow(
                  items: SukoonSpatialSamples.coverItems,
                  height: 240,
                ),
              ],
            ),
          ),
        ),
      );
      await _pump(tester, 600);
      expect(find.text('شفق'), findsOneWidget);
      expect(find.text('مورف'), findsOneWidget);
      expect(find.text('زجاج منكسر'), findsOneWidget);
      expect(find.text('بارالاكس'), findsOneWidget);
      expect(find.text('حديقة الهدوء'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('dock magnification is Gaussian and monotonic', () {
      final double center = SukoonMagneticDock.scaleFor(
        distance: 0,
        influence: 80,
        maxScale: 1.65,
      );
      final double near = SukoonMagneticDock.scaleFor(
        distance: 40,
        influence: 80,
        maxScale: 1.65,
      );
      final double far = SukoonMagneticDock.scaleFor(
        distance: 240,
        influence: 80,
        maxScale: 1.65,
      );
      expect(center, closeTo(1.65, 0.001));
      expect(near, lessThan(center));
      expect(near, greaterThan(far));
      expect(far, closeTo(1, 0.01));
    });

    testWidgets('dock hover shows label and tap selects', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<int> selected = <int>[];
      await tester.pumpWidget(
        _wrap(
          Center(
            child: SukoonMagneticDock(
              items: SukoonSpatialSamples.dockItems,
              onSelected: selected.add,
            ),
          ),
        ),
      );
      await _pump(tester);
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(
        location: tester.getCenter(find.byIcon(Icons.explore_rounded)),
      );
      await mouse.moveTo(tester.getCenter(find.byIcon(Icons.explore_rounded)));
      await _pump(tester, 300);
      expect(find.text('اكتشف'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.explore_rounded));
      await _pump(tester, 300);
      expect(selected, <int>[1]);
      await mouse.removePointer();
      expect(tester.takeException(), isNull);
    });

    testWidgets('orbit menu expands, selects and collapses', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<int> selected = <int>[];
      final List<bool> expanded = <bool>[];
      await tester.pumpWidget(
        _wrap(
          Center(
            child: SukoonOrbitMenu(
              items: SukoonSpatialSamples.orbitItems,
              onSelected: selected.add,
              onExpandedChanged: expanded.add,
            ),
          ),
        ),
      );
      await _pump(tester);
      await tester.tap(find.byIcon(Icons.add_rounded));
      await _pump(tester, 800);
      expect(expanded, <bool>[true]);
      // First item blooms to the top of the orbit.
      await tester.tap(find.byIcon(Icons.photo_camera_rounded));
      await _pump(tester, 800);
      expect(selected, <int>[0]);
      expect(expanded, <bool>[true, false]);
      expect(tester.takeException(), isNull);
    });
  });
}
