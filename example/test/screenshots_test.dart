// Golden screenshot capture of the actual demo app screens at phone
// resolution (390x844 logical, 3x). Run with:
//   flutter test --update-goldens test/screenshots_test.dart
// PNGs are written to test/goldens/.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/main.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Future<void> _loadFonts() async {
  Future<ByteData> asset(String path) => rootBundle.load(path);

  final arabic = FontLoader('SukoonArabic');
  for (final weight in ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']) {
    arabic.addFont(asset(
        'packages/sukoon_ui/assets/fonts/IBMPlexSansArabic-$weight.ttf'));
  }
  await arabic.load();

  final latin = FontLoader('SukoonSans');
  latin.addFont(asset('packages/sukoon_ui/assets/fonts/Inter-Variable.ttf'));
  await latin.load();

  // Material icons font from the Flutter SDK cache (test-only).
  final candidates = [
    '../../toolchains/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ];
  for (final path in candidates) {
    final file = File(path);
    if (file.existsSync()) {
      final icons = FontLoader('MaterialIcons');
      final bytes = await file.readAsBytes();
      icons.addFont(Future.value(ByteData.sublistView(bytes)));
      await icons.load();
      break;
    }
  }
}

Widget _app(Widget screen, {bool dark = false, int tab = 0, bool nav = true, SukoonPreset preset = SukoonPreset.sukoon}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: SukoonTheme.light(preset: preset),
    darkTheme: SukoonTheme.dark(preset: preset),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: SukoonIslandHost(child: Scaffold(
      extendBody: true,
      body: screen,
      bottomNavigationBar: nav
          ? SukoonGlassNavBar(
              selectedIndex: tab,
              onTabSelected: (_) {},
              tabs: const [
                GlassTab(
                    icon: Icon(Icons.home_outlined),
                    activeIcon: Icon(Icons.home_rounded),
                    label: 'الرئيسية'),
                GlassTab(
                    icon: Icon(Icons.widgets_outlined),
                    activeIcon: Icon(Icons.widgets_rounded),
                    label: 'العناصر'),
                GlassTab(
                    icon: Icon(Icons.waves_outlined),
                    activeIcon: Icon(Icons.waves_rounded),
                    label: 'الجزيرة'),
                GlassTab(
                    icon: Icon(Icons.music_note_outlined),
                    activeIcon: Icon(Icons.music_note_rounded),
                    label: 'الموسيقى'),
                GlassTab(
                    icon: Icon(Icons.person_outline_rounded),
                    activeIcon: Icon(Icons.person_rounded),
                    label: 'حسابي'),
              ],
            )
          : null,
    )),
  );
}

Future<void> _shoot(
  WidgetTester tester,
  Widget widget,
  String name, {
  Future<void> Function(WidgetTester)? interact,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  SukoonIsland.dismiss();
  await tester.pumpWidget(widget);
  for (var i = 0; i < 16; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  if (interact != null) {
    await interact(tester);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('01 home', (tester) async {
    await _shoot(tester, const SukoonDemoApp(), '01-home');
  });

  testWidgets('02 components', (tester) async {
    await _shoot(tester, _app(const ComponentsScreen(), tab: 1),
        '02-components');
  });

  testWidgets('03 presets ocean', (tester) async {
    await _shoot(
        tester,
        _app(HomeScreen(onOpenComponents: () {}),
            preset: SukoonPreset.ocean),
        '03-presets');
  });

  testWidgets('04 effects island screen', (tester) async {
    await _shoot(tester, _app(const IslandScreen(), tab: 2), '04-effects');
  });

  testWidgets('05 music', (tester) async {
    await _shoot(tester, _app(const MusicScreen(), tab: 3), '05-music');
  });

  testWidgets('06 island expanded', (tester) async {
    await _shoot(
      tester,
      _app(HomeScreen(onOpenComponents: () {})),
      '06-island',
      interact: (tester) async {
        final context = tester.element(find.byType(HomeScreen));
        SukoonIsland.music(context, title: 'ليلة هادئة', artist: 'سارة');
        await tester.pump(const Duration(milliseconds: 700));
        SukoonIsland.expand();
      },
    );
  });

  testWidgets('07 settings grouped', (tester) async {
    await _shoot(
      tester,
      _app(ProfileScreen(dark: false, onThemeChanged: (_) {}), tab: 4),
      '07-settings',
    );
  });

  testWidgets('08 home dark', (tester) async {
    await _shoot(tester, _app(HomeScreen(onOpenComponents: () {}), dark: true), '08-home-dark');
  });

  testWidgets('09 glass', (tester) async {
    await _shoot(
      tester,
      _app(const ComponentsScreen(), tab: 1),
      '09-glass',
      interact: (tester) async {
        await tester.drag(
            find.byType(ListView).first, const Offset(0, -1750));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.drag(
            find.byType(ListView).first, const Offset(0, -900));
      },
    );
  });

  testWidgets('10 chat', (tester) async {
    await _shoot(tester, _app(const ChatScreen()), '10-chat');
  });

  testWidgets('11 wallet', (tester) async {
    await _shoot(tester, _app(const WalletScreen()), '11-wallet');
  });

  testWidgets('12 login', (tester) async {
    await _shoot(tester, _app(const LoginScreen(), nav: false), '12-login');
  });

  testWidgets('13 sunset dark', (tester) async {
    await _shoot(
        tester,
        _app(HomeScreen(onOpenComponents: () {}),
            dark: true, preset: SukoonPreset.sunset),
        '13-sunset-dark');
  });
}
