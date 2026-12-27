import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {bool disableAnimations = false}) => MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, built) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: disableAnimations),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: built!,
        ),
      ),
      home: Scaffold(extendBody: true, body: child),
    );

const _items = <SukoonWorkspaceItem>[
  SukoonWorkspaceItem(
      brand: SukoonBrand.google, name: 'مساحة العمل', subtitle: 'workspace.example'),
  SukoonWorkspaceItem(
      brand: SukoonBrand.figma, name: 'تصاميم الفريق', subtitle: 'figma.example'),
  SukoonWorkspaceItem(
      brand: SukoonBrand.flutter, name: 'تصاميم الواجهات', subtitle: 'flutter.example'),
  SukoonWorkspaceItem(
      brand: SukoonBrand.telegram, name: 'قناة الإعلانات', subtitle: 'telegram.example'),
];

void main() {
  group('audit v2', () {
    test('measured hero composer passes stricter gate', () {
      final r = SukoonCompositionAuditV2.audit(
        SukoonCompositionAuditV2.measureFromSizes(
          heroSize: const Size(358, 348),
          screenSize: const Size(390, 844),
          colors: [
            SukoonHueWorld.sage.tint,
            SukoonHueWorld.sage.primary,
            SukoonHueWorld.sage.tintDeep,
          ],
        ),
      );
      expect(r.passes, isTrue, reason: r.findings.join('، '));
      expect(r.score, 0);
      expect(r.toJson()['passes'], isTrue);
      expect(r.toJsonString(), contains('"score":0'));
    });

    test('slop fails hard with Arabic findings', () {
      final r = SukoonCompositionAuditV2.audit(const SukoonCompositionInputV2(
        heroHeight: 120,
        primaryCount: 3,
        colors: [Color(0xFF7B1FA2), Color(0xFF00BCD4), Color(0xFFFF5722)],
        whitespaceRatio: 0.05,
        typeSizes: [15, 14, 13],
        inputCount: 3,
        chipsCount: 8,
        equalCardStack: 3,
        hasGradient: true,
        hasGlow: true,
        emojiIcons: 2,
        questionHeadline: false,
        trustRowRealLogos: false,
        minTapTarget: 32,
      ));
      expect(r.passes, isFalse);
      expect(r.score, greaterThan(10));
      expect(r.findings.length, greaterThan(8));
    });

    test('hue families cluster one world, split rivals', () {
      expect(
          SukoonCompositionAuditV2.hueFamilies([
            SukoonHueWorld.clay.tintDeep,
            SukoonHueWorld.clay.primary,
          ]),
          1);
      expect(
          SukoonCompositionAuditV2.hueFamilies(
              [const Color(0xFF4F6B4C), const Color(0xFF7B1FA2)]),
          2);
      expect(
          SukoonCompositionAuditV2.hueVariance(
              [const Color(0xFF4F6B4C), const Color(0xFF5C7A57)]),
          lessThan(
              SukoonCompositionAuditV2.hueVariance(
                  [const Color(0xFF4F6B4C), const Color(0xFF7B1FA2)])));
    });

    test('hue worlds keep AA contrast', () {
      for (final w in SukoonHueWorld.all) {
        expect(w.inkOnTintAA, isTrue, reason: w.name);
        expect(w.onPrimaryAA, isTrue, reason: w.name);
      }
      for (final style in SukoonMapStyle.values) {
        expect(style.world.inkOnTintAA, isTrue, reason: style.name);
      }
    });

    testWidgets('auditTree counts markers and measures hero',
        (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      late BuildContext captured;
      await tester.pumpWidget(_wrap(Builder(builder: (context) {
        captured = context;
        return const SukoonParcelFlowApp(animationProgress: 1);
      })));
      await tester.pump();
      final r = SukoonCompositionAuditV2.auditTree(captured,
          base: SukoonCompositionInputV2(
              colors: [SukoonHueWorld.sand.primary]));
      expect(r.metrics['primaryCount'], 1);
      expect(r.metrics['heroHeight'], 348);
      expect(r.passes, isTrue, reason: r.findings.join('، '));
    });
  });

  group('hero scene v2', () {
    test('route point travels from origin to destination', () {
      const size = Size(358, 348);
      final start = SukoonHeroSceneV2.routePoint(size, 0);
      final mid = SukoonHeroSceneV2.routePoint(size, 0.5);
      final end = SukoonHeroSceneV2.routePoint(size, 1);
      expect(start.dx, greaterThan(mid.dx));
      expect(mid.dx, greaterThan(end.dx));
      expect(mid.dy, lessThan(start.dy)); // arc rises
    });

    testWidgets('reduced motion renders static complete scene',
        (tester) async {
      await tester.pumpWidget(_wrap(
        const SukoonHeroSceneV2(
          mapStyle: SukoonMapStyle.night,
          appName: 'رحّال',
          appTagline: 'رحلتك',
          statusPill: 'إقلاعك بعد ٣ أيام',
          heroTitle: 'ليلة في الأقصر',
          heroSub: 'فندق على النيل',
          fromLabel: 'القاهرة',
          toLabel: 'الأقصر',
        ),
        disableAnimations: true,
      ));
      await tester.pump();
      expect(find.text('ليلة في الأقصر'), findsOneWidget);
      // No pending timers/controllers under reduced motion.
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('status pill morphs on change and tap fires',
        (tester) async {
      var taps = 0;
      Widget scene(String status) => _wrap(SukoonHeroSceneV2(
            appName: 'واصل',
            appTagline: 'تتبّع',
            statusPill: status,
            heroTitle: 'حذاء',
            heroSub: 'في الطريق',
            fromLabel: 'القاهرة',
            toLabel: 'شنتشن',
            animationProgress: 0.5,
            onStatusTap: () => taps++,
          ));
      await tester.pumpWidget(scene('خرجت من الفرز'));
      await tester.tap(find.text('خرجت من الفرز'));
      expect(taps, 1);
      await tester.pumpWidget(scene('وصلت مدينتك'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('وصلت مدينتك'), findsOneWidget);
    });
  });

  group('hero flow', () {
    testWidgets('home -> detail -> confirm -> island success',
        (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      final steps = <SukoonFlowStep>[];
      await tester.pumpWidget(_wrap(SukoonHeroFlow(
        config: SukoonFlowPresets.parcel,
        animationProgress: 1,
        onStepChanged: steps.add,
      )));
      await tester.pump();
      expect(find.text('فين شحنتي؟'), findsOneWidget);

      await tester.tap(find.text('الصق وتتبّع'));
      await tester.pumpAndSettle();
      expect(find.text('رحلة الشحنة'), findsOneWidget);
      expect(find.text('الوصول المتوقع'), findsOneWidget);

      await tester.tap(find.text('فعّل تنبيه الوصول'));
      await tester.pumpAndSettle();
      expect(find.text('ننبّهك عند الوصول؟'), findsOneWidget);

      await tester.tap(find.text('أيوه، نبّهني'));
      await tester.pumpAndSettle();
      expect(find.text('تمام، هننبّهك'), findsOneWidget);
      expect(find.text('تنبيه الوصول مفعّل'), findsOneWidget);
      expect(steps, contains(SukoonFlowStep.success));

      await tester.tap(find.text('تم، ارجع للبداية'));
      await tester.pumpAndSettle();
      expect(find.text('فين شحنتي؟'), findsOneWidget);
    });

    testWidgets('states render in hue world', (tester) async {
      for (final (state, text) in [
        (SukoonFlowState.loading, 'بنجهّز لك كل حاجة…'),
        (SukoonFlowState.empty, 'لسه مفيش حاجة هنا'),
        (SukoonFlowState.error, 'حصلت مشكلة'),
        (SukoonFlowState.offline, 'مفيش اتصال'),
      ]) {
        await tester.pumpWidget(
            _wrap(SukoonHealthFlowApp(state: state), disableAnimations: true));
        await tester.pump();
        expect(find.text(text), findsWidgets, reason: '$state');
      }
    });
  });

  group('dialog v2', () {
    test('search filter is pure and exact', () {
      expect(SukoonLogoSheetDialogV2.filterIndexes(_items, 'تصاميم'), [1, 2]);
      expect(SukoonLogoSheetDialogV2.filterIndexes(_items, 'figma'), [1]);
      expect(SukoonLogoSheetDialogV2.filterIndexes(_items, ''), [0, 1, 2, 3]);
      expect(SukoonLogoSheetDialogV2.filterIndexes(_items, 'zzz'), isEmpty);
    });

    test('detent snap picks nearest', () {
      expect(SukoonLogoSheetDialogV2.nearestDetent(0.40), 0);
      expect(SukoonLogoSheetDialogV2.nearestDetent(0.60), 1);
      expect(SukoonLogoSheetDialogV2.nearestDetent(0.80), 2);
      expect(SukoonLogoSheetDialogV2.nearestDetent(0.99), 2);
    });

    testWidgets('search field filters, multi-select toggles',
        (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      Set<int>? selection;
      await tester.pumpWidget(_wrap(SukoonLogoSheetDialogV2(
        world: SukoonHueWorld.sand,
        title: 'مساحاتك',
        subtitle: 'بدّل بين مساحات العمل',
        items: _items,
        multiSelect: true,
        onSelectionChanged: (s) => selection = s,
      )));
      await tester.pump();
      expect(find.text('مساحة العمل'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'تصاميم');
      await tester.pump();
      expect(find.text('مساحة العمل'), findsNothing);
      expect(find.text('تصاميم الفريق'), findsOneWidget);
      expect(find.text('تصاميم الواجهات'), findsOneWidget);

      await tester.tap(find.text('تصاميم الفريق'));
      await tester.pump();
      expect(selection, {1});
      await tester.tap(find.text('تصاميم الواجهات'));
      await tester.pump();
      expect(selection, {1, 2});
      expect(find.text('تم اختيار 2'), findsOneWidget);
      await tester.tap(find.text('تصاميم الفريق'));
      await tester.pump();
      expect(selection, {2});
    });

    testWidgets('long press opens context menu', (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      int? pinned;
      await tester.pumpWidget(_wrap(SukoonLogoSheetDialogV2(
        world: SukoonHueWorld.sage,
        title: 'مساحاتك',
        subtitle: 'بدّل',
        items: _items,
        onPin: (i) => pinned = i,
      )));
      await tester.pump();
      await tester.longPress(find.text('قناة الإعلانات'));
      await tester.pumpAndSettle();
      expect(find.text('فتح'), findsOneWidget);
      expect(find.text('حذف'), findsOneWidget);
      await tester.tap(find.text('تثبيت'));
      await tester.pumpAndSettle();
      expect(pinned, 3);
    });
  });
}
