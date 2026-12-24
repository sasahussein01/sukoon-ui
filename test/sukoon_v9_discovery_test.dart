// Sukoon UI v9 — discovery feed, Island Pro and Guard V2 tests.
// Imports the new libraries directly (coordinator wires the exports).

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? SukoonLuxury.calmLight(),
    darkTheme: SukoonLuxury.agentDark(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(body: child),
  );
}

void _phone(WidgetTester tester) {
  // 390dp wide phone, like the design target.
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

/// Timed settle: island pulse/shimmer animations repeat forever by
/// design, so pumpAndSettle would never return.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 700));
}

void main() {
  group('discovery masonry', () {
    testWidgets('feed builds at 390dp without overflow', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(_wrap(const SukoonDiscoveryFeed()));
      await _settle(tester);

      expect(find.byType(SukoonMasonryGrid), findsOneWidget);
      expect(find.byType(SukoonPinCard), findsWidgets);
      expect(find.byType(SukoonBoardChips), findsOneWidget);
      expect(find.byType(SukoonFloatingPillNav), findsOneWidget);
      expect(find.text('اكتشف'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('masonry distributes pins and pin save tap reports', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<(String, bool)> saves = <(String, bool)>[];
      await tester.pumpWidget(
        _wrap(
          SukoonMasonryGrid(
            pins: SukoonDiscoverySamples.pins.take(4).toList(),
            onSaveChanged: (SukoonPinData pin, bool saved) =>
                saves.add((pin.id, saved)),
          ),
        ),
      );
      await _settle(tester);
      expect(find.byType(SukoonPinCard), findsNWidgets(4));

      // Tap the first visible save pill (حفظ).
      await tester.tap(find.text('حفظ').first);
      await _settle(tester);
      expect(saves, hasLength(1));
      expect(saves.single.$2, isTrue);
      // Uncontrolled card now shows محفوظة.
      expect(find.text('محفوظة'), findsOneWidget);

      // Tap again to unsave.
      await tester.tap(find.text('محفوظة'));
      await _settle(tester);
      expect(saves, hasLength(2));
      expect(saves.last.$2, isFalse);
    });

    testWidgets('board chip filters the feed', (WidgetTester tester) async {
      _phone(tester);
      await tester.pumpWidget(_wrap(const SukoonDiscoveryFeed()));
      await _settle(tester);

      await tester.tap(find.text('ليل').first);
      await _settle(tester);
      expect(find.text('أقواس مضيئة تحت قمر هادئ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('floating pill nav selection moves and reports', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      int selected = 0;
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Align(
                alignment: Alignment.bottomCenter,
                child: SukoonFloatingPillNav(
                  items: SukoonDiscoverySamples.navItems,
                  selectedIndex: selected,
                  onSelected: (int i) => setState(() => selected = i),
                ),
              );
            },
          ),
        ),
      );
      await _settle(tester);
      // Selected label visible, others icon-only.
      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('الرسائل'), findsNothing);

      await tester.tap(find.byIcon(Icons.chat_bubble_outline_rounded));
      await _settle(tester);
      expect(selected, 3);
      expect(find.text('الرسائل'), findsOneWidget);
      expect(find.text('الرئيسية'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('island pro', () {
    testWidgets('agent states morph compact to expanded and dismiss', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final SukoonIslandProController island = SukoonIslandProController();
      addTearDown(island.dispose);
      await tester.pumpWidget(
        _wrap(
          SukoonIslandPro(
            controller: island,
            child: const Center(child: Text('المحتوى')),
          ),
        ),
      );
      await _settle(tester);
      expect(island.isVisible, isFalse);

      island.thinking('أفكّر في خطتك…');
      await _settle(tester);
      expect(find.text('أفكّر في خطتك…'), findsOneWidget);
      expect(find.text('يفكّر'), findsOneWidget);

      island.toolRunning(
        'أفحص المشروع',
        toolName: 'flutter analyze',
        progress: 0.4,
        elapsed: const Duration(seconds: 65),
      );
      await _settle(tester);
      expect(find.text('40٪'), findsOneWidget);

      // Tap expands: tool chip + elapsed appear.
      await tester.tap(find.text('أفحص المشروع'));
      await _settle(tester);
      expect(island.mode, SukoonIslandProMode.expanded);
      expect(find.text('flutter analyze'), findsOneWidget);
      expect(find.text('01:05'), findsOneWidget);

      island.done('تم بناء الشاشة');
      await _settle(tester);
      expect(find.text('تم بناء الشاشة'), findsOneWidget);

      island.dismiss();
      await _settle(tester);
      expect(island.isVisible, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('error auto-expands; live activity card renders', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final SukoonIslandProController island = SukoonIslandProController();
      addTearDown(island.dispose);
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              SukoonIslandPro(controller: island),
              const Padding(
                padding: EdgeInsets.all(16),
                child: SukoonAgentLiveActivityCard(
                  data: SukoonIslandProData(
                    state: SukoonAgentState.toolRunning,
                    title: 'بناء شاشة المحفظة',
                    detail: 'أرتب البطاقات بإيقاع هادئ',
                    toolName: 'flutter analyze',
                    progress: 0.62,
                    elapsed: Duration(minutes: 2, seconds: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      await _settle(tester);
      expect(find.text('بناء شاشة المحفظة'), findsOneWidget);
      expect(find.text('02:14'), findsOneWidget);
      expect(find.text('62٪'), findsOneWidget);

      island.error('تعذّر البناء', detail: 'خطأ في ملف الثيم');
      await _settle(tester);
      expect(island.mode, SukoonIslandProMode.expanded);
      expect(find.text('تعذّر البناء'), findsOneWidget);
      expect(find.text('خطأ في ملف الثيم'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('notch-safe reserves island space', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          const SukoonNotchSafe(
            reserveIsland: true,
            child: Text('تحت الجزيرة بأمان'),
          ),
        ),
      );
      await _settle(tester);
      final Offset top = tester.getTopLeft(find.text('تحت الجزيرة بأمان'));
      expect(top.dy, greaterThanOrEqualTo(SukoonNotchSafe.islandReserve));
    });
  });

  group('luxury + guard v2', () {
    test('both luxury presets pass guard v2 with zero issues', () {
      expect(SukoonGuardV2.checkTheme(SukoonLuxury.calmLight()), isEmpty);
      expect(SukoonGuardV2.checkTheme(SukoonLuxury.agentDark()), isEmpty);
      expect(
        SukoonGuardV2.checkAll(
          SukoonLuxury.calmLight(),
          spacings: const <double>[8, 12, 20, 32],
          iconSizes: const <double>[20, 24],
        ),
        isEmpty,
      );
    });

    test('guard v2 detects low contrast', () {
      final ThemeData bad = SukoonLuxury.calmLight().copyWith(
        colorScheme: SukoonLuxury.calmLight().colorScheme.copyWith(
          onSurface: const Color(0xFFCCCCCC),
          surface: const Color(0xFFFFFFFF),
          onPrimary: const Color(0xFF9AD3BE),
          primary: const Color(0xFFBFE3D4),
        ),
      );
      final List<SukoonGuardIssue> issues = SukoonGuardV2.checkTheme(bad);
      final List<String> codes = issues
          .map((SukoonGuardIssue i) => i.code)
          .toList();
      expect(codes, contains('contrast.surface'));
      expect(codes, contains('contrast.primary'));
      expect(
        issues
            .where(
              (SukoonGuardIssue i) => i.severity == SukoonGuardSeverity.error,
            )
            .length,
        greaterThanOrEqualTo(2),
      );
    });

    test('guard v2 catches spacing, icon and type problems', () {
      final List<SukoonGuardIssue> spacing = SukoonGuardV2.checkSpacing(
        const <double>[8, 13, 27, -4],
      );
      expect(
        spacing.map((SukoonGuardIssue i) => i.code),
        containsAll(<String>['spacing.rhythm', 'spacing.negative']),
      );

      final List<SukoonGuardIssue> icons = SukoonGuardV2.checkIconSizes(
        const <double>[14, 17, 20, 24, 28],
      );
      expect(
        icons.map((SukoonGuardIssue i) => i.code),
        containsAll(<String>[
          'icon.tooSmall',
          'icon.offScale',
          'icon.inconsistent',
        ]),
      );

      const TextTheme flat = TextTheme(
        bodyMedium: TextStyle(fontSize: 11, height: 1.2),
        titleLarge: TextStyle(fontSize: 12),
        headlineMedium: TextStyle(fontSize: 12),
        displaySmall: TextStyle(fontSize: 12),
      );
      final List<String> typeCodes = SukoonGuardV2.checkTypeScale(flat)
          .map((SukoonGuardIssue i) => i.code)
          .toList();
      expect(typeCodes, contains('type.bodyTooSmall'));
      expect(typeCodes, contains('type.order.headline'));
      expect(typeCodes, contains('type.lineHeight'));
    });

    testWidgets('luxury page enforces margins and header', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          const SukoonLuxuryPage(
            eyebrow: 'محفظتي',
            title: 'مساء الهدوء',
            subtitle: 'كل شيء تحت السيطرة',
            children: <Widget>[Text('قسم أول'), Text('قسم ثانٍ')],
          ),
        ),
      );
      await _settle(tester);
      expect(find.text('مساء الهدوء'), findsOneWidget);
      // RTL: the title hugs the right (start) margin.
      final Offset titleTop = tester.getTopRight(find.text('مساء الهدوء'));
      expect(titleTop.dx, closeTo(390 - SukoonRhythm.margin, 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('guard overlay shows issues and expands', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final ThemeData bad = SukoonLuxury.calmLight().copyWith(
        colorScheme: SukoonLuxury.calmLight().colorScheme.copyWith(
          onSurface: const Color(0xFFCCCCCC),
          surface: const Color(0xFFFFFFFF),
        ),
      );
      await tester.pumpWidget(
        _wrap(
          const SukoonGuardV2Overlay(
            enabled: true,
            spacings: <double>[13],
            child: Center(child: Text('شاشة')),
          ),
          theme: bad,
        ),
      );
      await _settle(tester);
      expect(find.textContaining('حارس V2'), findsOneWidget);

      await tester.tap(find.textContaining('حارس V2'));
      await _settle(tester);
      expect(find.textContaining('تباين النص الأساسي'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
