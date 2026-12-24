// Sukoon UI v9 — logo island tests (brand icons, presets, actions,
// expand-on-tap, notify bridge, gallery).
// Imports the new libraries directly (coordinator wires the exports).

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: SukoonLuxury.calmLight(),
    darkTheme: SukoonLuxury.agentDark(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(body: child),
  );
}

void _phone(WidgetTester tester) {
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
  group('logo island presets', () {
    testWidgets('gmail preset builds expanded with brand icon + actions', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      int opened = 0;
      int archived = 0;
      await tester.pumpWidget(
        _wrap(
          Center(
            child: SukoonLogoIsland(
              config: SukoonLogoIslandPresets.gmailNewMail(
                onOpen: () => opened++,
                onArchive: () => archived++,
              ),
              initiallyExpanded: true,
            ),
          ),
        ),
      );
      await _settle(tester);

      // Brand glyph present (tile variant) with its semantic label.
      final Finder brandIcon = find.byWidgetPredicate(
        (Widget w) => w is SukoonBrandIcon && w.brand == SukoonBrand.gmail,
      );
      expect(brandIcon, findsOneWidget);
      expect(find.text('رسالة جديدة من سارة أحمد'), findsOneWidget);
      expect(find.text('فتح البريد'), findsOneWidget);

      await tester.tap(find.text('فتح البريد'));
      await _settle(tester);
      expect(opened, 1);

      await tester.tap(find.text('أرشفة'));
      await _settle(tester);
      expect(archived, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('compact island expands on tap (github preset)', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          Center(
            child: SukoonLogoIsland(
              config: SukoonLogoIslandPresets.githubPrMerged(),
            ),
          ),
        ),
      );
      await _settle(tester);
      expect(find.text('تم دمج طلب السحب'), findsOneWidget);
      expect(find.text('عرض الطلب'), findsNothing);

      await tester.tap(find.text('تم دمج طلب السحب'));
      await _settle(tester);
      expect(find.text('عرض الطلب'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (Widget w) => w is SukoonBrandIcon && w.brand == SukoonBrand.github,
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('spotify preset shows progress and controls', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      int playPause = 0;
      await tester.pumpWidget(
        _wrap(
          Center(
            child: SukoonLogoIsland(
              config: SukoonLogoIslandPresets.spotifyPlaying(
                onPlayPause: () => playPause++,
              ),
              initiallyExpanded: true,
            ),
          ),
        ),
      );
      await _settle(tester);
      expect(
        find.byWidgetPredicate(
          (Widget w) => w is SukoonBrandIcon && w.brand == SukoonBrand.spotify,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('إيقاف مؤقت'));
      await _settle(tester);
      expect(playPause, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('agent done uses seed logo; whatsapp actions tappable', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      int replied = 0;
      await tester.pumpWidget(
        _wrap(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SukoonLogoIsland(
                config: SukoonLogoIslandPresets.agentDone(),
                initiallyExpanded: true,
              ),
              const SizedBox(height: 24),
              SukoonLogoIsland(
                config: SukoonLogoIslandPresets.whatsappMessage(
                  onReply: () => replied++,
                ),
                initiallyExpanded: true,
              ),
            ],
          ),
        ),
      );
      await _settle(tester);
      expect(find.byType(SukoonSeedLogo), findsOneWidget);
      expect(find.text('اكتملت مهمة الوكيل'), findsOneWidget);

      await tester.tap(find.text('رد'));
      await _settle(tester);
      expect(replied, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('logo island controller + notify bridge', () {
    testWidgets('controller show/expand/dismiss morphs', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final SukoonLogoIslandController controller =
          SukoonLogoIslandController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _wrap(
          SukoonLogoIsland(
            controller: controller,
            child: const Center(child: Text('المحتوى')),
          ),
        ),
      );
      await _settle(tester);
      expect(controller.isVisible, isFalse);

      controller.show(SukoonLogoIslandPresets.gmailNewMail());
      await _settle(tester);
      expect(controller.isVisible, isTrue);
      expect(find.textContaining('رسالة جديدة'), findsOneWidget);

      controller.expand();
      await _settle(tester);
      expect(controller.isExpanded, isTrue);
      expect(find.text('فتح البريد'), findsOneWidget);

      controller.dismiss();
      await _settle(tester);
      expect(controller.isVisible, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('SukoonLogoNotify.show works in two lines via scope', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final SukoonLogoIslandController controller =
          SukoonLogoIslandController();
      addTearDown(controller.dispose);
      late BuildContext captured;
      await tester.pumpWidget(
        _wrap(
          SukoonLogoIslandScope(
            controller: controller,
            child: SukoonLogoIsland(
              controller: controller,
              child: Builder(
                builder: (BuildContext context) {
                  captured = context;
                  return const Center(child: Text('الرئيسية'));
                },
              ),
            ),
          ),
        ),
      );
      await _settle(tester);

      SukoonLogoNotify.show(
        captured,
        brand: SukoonBrand.gmail,
        title: 'رسالة جديدة',
        subtitle: 'من سارة',
        autoDismiss: null,
      );
      await _settle(tester);
      expect(controller.isVisible, isTrue);
      expect(find.text('رسالة جديدة'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (Widget w) => w is SukoonBrandIcon && w.brand == SukoonBrand.gmail,
        ),
        findsOneWidget,
      );

      controller.dismiss();
      await _settle(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('custom leading and avatar initials render', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SukoonLogoIsland(
                config: SukoonLogoIslandConfig(
                  title: 'تنبيه مخصص',
                  subtitle: 'بأيقونة من عندك',
                  leading: Icon(Icons.rocket_launch_rounded, size: 30),
                ),
              ),
              SizedBox(height: 24),
              SukoonLogoIsland(
                config: SukoonLogoIslandConfig(
                  title: 'أحمد حسين',
                  subtitle: 'أرسل ملفًا',
                  avatarInitials: 'أح',
                ),
              ),
            ],
          ),
        ),
      );
      await _settle(tester);
      expect(find.byIcon(Icons.rocket_launch_rounded), findsOneWidget);
      expect(find.text('أح'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('gallery', () {
    testWidgets('all logo islands stacked without overflow', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<String> actions = <String>[];
      await tester.pumpWidget(
        _wrap(SukoonIslandLogoGallery(onAction: actions.add)),
      );
      await _settle(tester);

      expect(find.text('جزيرة الشعارات'), findsOneWidget);
      expect(find.byType(SukoonLogoIsland), findsNWidgets(5));
      expect(find.byType(SukoonBrandIcon), findsNWidgets(4));
      expect(find.byType(SukoonSeedLogo), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Gmail action is reachable at the top of the gallery.
      await tester.tap(find.text('فتح البريد'));
      await _settle(tester);
      expect(actions, contains('gmail-open'));
    });
  });
}
