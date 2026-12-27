// v72: transparent system bars + calm motion tokens.
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  group('SukoonSystemBars', () {
    test('both bars fully transparent, contrast enforcement off', () {
      final style = SukoonSystemBars.styleFor(SukoonHueWorld.sand.background);
      expect(style.statusBarColor, const Color(0x00000000));
      expect(style.systemNavigationBarColor, const Color(0x00000000));
      expect(style.systemStatusBarContrastEnforced, isFalse);
      expect(style.systemNavigationBarContrastEnforced, isFalse);
    });

    test('icon brightness follows surface luminance', () {
      expect(
        SukoonSystemBars.iconBrightnessFor(const Color(0xFFFBF7EE)),
        Brightness.dark,
      );
      expect(
        SukoonSystemBars.iconBrightnessFor(const Color(0xFF101410)),
        Brightness.light,
      );
      final dark = SukoonSystemBars.styleFor(SukoonHueWorld.nightSage.background);
      expect(dark.statusBarIconBrightness, Brightness.light);
      expect(dark.systemNavigationBarIconBrightness, Brightness.light);
    });

    test('bottom surface can differ from top', () {
      final style = SukoonSystemBars.styleFor(
        const Color(0xFFFFFFFF),
        bottomSurface: const Color(0xFF000000),
      );
      expect(style.statusBarIconBrightness, Brightness.dark);
      expect(style.systemNavigationBarIconBrightness, Brightness.light);
    });
  });

  group('SukoonCalmMotion', () {
    test('durations stay in the calm 120-320ms band', () {
      expect(SukoonCalmMotion.micro.inMilliseconds, 120);
      expect(SukoonCalmMotion.large.inMilliseconds, 320);
      expect(
        SukoonCalmMotion.clamp(const Duration(seconds: 2)),
        SukoonCalmMotion.large,
      );
      expect(
        SukoonCalmMotion.clamp(const Duration(milliseconds: 10)),
        SukoonCalmMotion.micro,
      );
    });

    testWidgets('reduced motion resolves to zero', (tester) async {
      late Duration resolved;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              resolved =
                  SukoonCalmMotion.resolve(context, SukoonCalmMotion.large);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(resolved, Duration.zero);
    });
  });

  group('simulated bars never duplicate real system bars', () {
    testWidgets('default (real app): no fake clock/wifi/battery/nav',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SukoonSimulatedSystemBars(
            islandLabel: 'الشحنة في الطريق',
            child: SizedBox.expand(),
          ),
        ),
      );
      // Real island still renders; fake system chrome does not.
      expect(find.byType(SukoonStatusIsland), findsOneWidget);
      expect(find.text('9:41'), findsNothing);
      expect(find.byIcon(Icons.wifi), findsNothing);
      expect(find.byIcon(Icons.signal_cellular_alt), findsNothing);
      expect(find.byIcon(Icons.change_history), findsNothing);
      expect(find.byIcon(Icons.crop_square), findsNothing);
      expect(sukoonSimulateSystemBarsForScreenshots, isFalse);
    });

    testWidgets('enabled (screenshots only): fake bars render',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SukoonSimulatedSystemBars(
            enabled: true,
            navMode: SukoonNavMode.threeButton,
            child: SizedBox.expand(),
          ),
        ),
      );
      expect(find.text('9:41'), findsOneWidget);
      expect(find.byIcon(Icons.wifi), findsOneWidget);
      expect(find.byIcon(Icons.change_history), findsOneWidget);
    });
  });

  group('edge widgets', () {
    testWidgets('dock floats above nav inset, island merges', (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: SukoonSimulatedSystemBars(
            islandLabel: 'الشحنة في الطريق',
            child: SukoonEdgeScaffold(
              world: SukoonHueWorld.sand,
              dock: SukoonEdgeDock(
                items: const [
                  SukoonEdgeDockItem(icon: Icons.home_rounded, label: 'الرئيسية'),
                  SukoonEdgeDockItem(icon: Icons.person_rounded, label: 'حسابي'),
                ],
                selectedIndex: 0,
                onSelected: (_) {},
                world: SukoonHueWorld.sand,
              ),
              body: const SizedBox.expand(),
            ),
          ),
        ),
      );
      expect(find.byType(SukoonStatusIsland), findsOneWidget);
      expect(find.byType(SukoonEdgeDock), findsOneWidget);
      // Dock pill center sits well above the bottom nav area.
      final dockCenter = tester.getCenter(find.byType(SukoonEdgeDock)).dy;
      expect(dockCenter, lessThan(820));
    });

    testWidgets('page route transitions calmly and exits', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                SukoonPageRoute<void>(
                  builder: (_) => const Scaffold(body: Text('تفاصيل')),
                ),
              ),
              child: const Text('افتح'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('افتح'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));
      expect(find.text('تفاصيل'), findsOneWidget);
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('تفاصيل'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('افتح'), findsOneWidget);
    });
  });
}
