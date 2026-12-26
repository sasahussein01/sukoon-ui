// Golden screenshot capture of the actual demo app screens at phone
// resolution (390x844 logical, 3x). Run with:
//   flutter test --update-goldens test/screenshots_test.dart
// PNGs are written to test/goldens/.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/main.dart';
import 'package:sukoon_demo/v4_screens.dart';
import 'package:sukoon_demo/v5_screens.dart';
import 'package:sukoon_demo/v6_screens.dart';
import 'package:sukoon_demo/v61_screens.dart';
import 'package:sukoon_demo/v62_screens.dart';
import 'package:sukoon_demo/v7_screens.dart';
import 'package:sukoon_demo/v8_screens.dart';
import 'package:sukoon_demo/v9_screens.dart';
import 'package:sukoon_demo/v10_screens.dart';
import 'package:sukoon_demo/v11_screens.dart';
import 'package:sukoon_demo/v12_screens.dart';
import 'package:sukoon_demo/v13_screens.dart';
import 'package:sukoon_demo/v14_screens.dart';
import 'package:sukoon_demo/v15_screens.dart';
import 'package:sukoon_demo/v16_screens.dart';
import 'package:sukoon_demo/v17_screens.dart';
import 'package:sukoon_demo/v18_screens.dart';
import 'package:sukoon_demo/v19_screens.dart';
import 'package:sukoon_demo/v20_screens.dart';
import 'package:sukoon_demo/v21_screens.dart';
import 'package:sukoon_demo/v22_screens.dart';
import 'package:sukoon_demo/v23_screens.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Future<void> _loadFonts() async {
  Future<ByteData> asset(String path) => rootBundle.load(path);

  final arabic = FontLoader('SukoonArabic');
  for (final weight in ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']) {
    arabic.addFont(
      asset('packages/sukoon_ui/assets/fonts/IBMPlexSansArabic-$weight.ttf'),
    );
  }
  await arabic.load();

  for (final e in <String, String>{
    'packages/sukoon_ui/SukoonCairo': 'Cairo-Variable.ttf',
    'packages/sukoon_ui/SukoonTajawal': 'Tajawal-Regular.ttf',
    'packages/sukoon_ui/SukoonAlmarai': 'Almarai-Regular.ttf',
    'packages/sukoon_ui/SukoonReadexPro': 'ReadexPro-Variable.ttf',
    'packages/sukoon_ui/SukoonAmiri': 'Amiri-Regular.ttf',
    'packages/sukoon_ui/SukoonPlayfairDisplay': 'PlayfairDisplay-Variable.ttf',
    'packages/sukoon_ui/SukoonJetBrainsMono': 'JetBrainsMono-Variable.ttf',
  }.entries) {
    final loader = FontLoader(e.key);
    loader.addFont(asset('packages/sukoon_ui/assets/fonts/${e.value}'));
    await loader.load();
  }

  final pkgArabic = FontLoader('packages/sukoon_ui/SukoonArabic');
  pkgArabic.addFont(asset('packages/sukoon_ui/assets/fonts/IBMPlexSansArabic-Regular.ttf'));
  await pkgArabic.load();
  final pkgLatin = FontLoader('packages/sukoon_ui/SukoonSans');
  pkgLatin.addFont(asset('packages/sukoon_ui/assets/fonts/Inter-Variable.ttf'));
  await pkgLatin.load();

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

Widget _app(
  Widget screen, {
  bool dark = false,
  int tab = 0,
  bool nav = true,
  SukoonPreset preset = SukoonPreset.sukoon,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: SukoonTheme.light(preset: preset),
    darkTheme: SukoonTheme.dark(preset: preset),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: SukoonIslandHost(
      child: Scaffold(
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
                    label: 'الرئيسية',
                  ),
                  GlassTab(
                    icon: Icon(Icons.account_balance_wallet_outlined),
                    activeIcon: Icon(Icons.account_balance_wallet_rounded),
                    label: 'المحفظة',
                  ),
                  GlassTab(
                    icon: Icon(Icons.auto_awesome_outlined),
                    activeIcon: Icon(Icons.auto_awesome_rounded),
                    label: 'سكون AI',
                  ),
                  GlassTab(
                    icon: Icon(Icons.widgets_outlined),
                    activeIcon: Icon(Icons.widgets_rounded),
                    label: 'العناصر',
                  ),
                  GlassTab(
                    icon: Icon(Icons.notifications_none_rounded),
                    activeIcon: Icon(Icons.notifications_rounded),
                    label: 'الإشعارات',
                  ),
                  GlassTab(
                    icon: Icon(Icons.person_outline_rounded),
                    activeIcon: Icon(Icons.person_rounded),
                    label: 'حسابي',
                  ),
                ],
              )
            : null,
      ),
    ),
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
    await _shoot(
      tester,
      _app(const ComponentsScreen(), tab: 1),
      '02-components',
    );
  });

  testWidgets('03 presets ocean', (tester) async {
    await _shoot(
      tester,
      _app(HomeScreen(onOpenComponents: () {}), preset: SukoonPreset.ocean),
      '03-presets',
    );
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
      _app(ProfileScreen(dark: false, onThemeChanged: (_) {}), tab: 5),
      '07-settings',
    );
  });

  testWidgets('08 home dark', (tester) async {
    await _shoot(
      tester,
      _app(HomeScreen(onOpenComponents: () {}), dark: true),
      '08-home-dark',
    );
  });

  testWidgets('09 glass', (tester) async {
    await _shoot(
      tester,
      _app(const ComponentsScreen(), tab: 1),
      '09-glass',
      interact: (tester) async {
        await tester.drag(find.byType(ListView).first, const Offset(0, -1750));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.drag(find.byType(ListView).first, const Offset(0, -900));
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
      _app(
        HomeScreen(onOpenComponents: () {}),
        dark: true,
        preset: SukoonPreset.sunset,
      ),
      '13-sunset-dark',
    );
  });

  testWidgets('14 studio', (tester) async {
    await _shoot(tester, _app(const StudioScreen(), tab: 5), '14-studio');
  });

  testWidgets('15 charts', (tester) async {
    await _shoot(tester, _app(const ChartsScreen(), tab: 4), '15-charts');
  });

  testWidgets('16 kits hub', (tester) async {
    await _shoot(tester, _app(const KitsHubScreen(), tab: 4), '16-kits');
  });

  testWidgets('17 onboarding kit', (tester) async {
    await _shoot(
      tester,
      _app(const OnboardingKitPage(), nav: false),
      '17-onboarding',
    );
  });

  testWidgets('18 paywall kit', (tester) async {
    await _shoot(
      tester,
      _app(const PaywallKitPage(), nav: false),
      '18-paywall',
    );
  });

  testWidgets('19 chat kit', (tester) async {
    await _shoot(tester, _app(const ChatKitPage(), nav: false), '19-chatkit');
  });

  testWidgets('20 shop kit', (tester) async {
    await _shoot(tester, _app(const ShopKitPage(), nav: false), '20-shop');
  });

  testWidgets('21 smart home kit', (tester) async {
    await _shoot(
      tester,
      _app(const SmartHomeKitPage(), nav: false),
      '21-smarthome',
    );
  });

  testWidgets('22 island split', (tester) async {
    await _shoot(
      tester,
      _app(HomeScreen(onOpenComponents: () {})),
      '22-island-split',
      interact: (tester) async {
        final context = tester.element(find.byType(HomeScreen));
        SukoonIslandV2.showSplit(
          context,
          start: const SukoonSplitActivity(
            icon: Icons.music_note_rounded,
            label: 'موسيقى',
            progress: 0.62,
          ),
          end: const SukoonSplitActivity(
            icon: Icons.timer_rounded,
            label: '04:32',
            progress: 0.4,
          ),
        );
        await tester.pump(const Duration(milliseconds: 700));
      },
    );
  });

  testWidgets('23 catalog search', (tester) async {
    await _shoot(tester, _app(const CatalogScreen(), tab: 1), '23-catalog');
  });

  testWidgets('24 text scale 1.3 home', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _shoot(
      tester,
      _app(HomeScreen(onOpenComponents: () {})),
      '24-textscale',
    );
  });

  testWidgets('25 adaptive', (tester) async {
    await _shoot(tester, _app(const AdaptiveScreen(), tab: 3), '25-adaptive');
  });

  testWidgets('26 forms', (tester) async {
    await _shoot(tester, _app(const FormsScreen(), tab: 4), '26-forms');
  });

  testWidgets('27 shaders', (tester) async {
    await _shoot(tester, _app(const ShadersScreen(), tab: 4), '27-shaders');
  });

  testWidgets('28 gamification', (tester) async {
    await _shoot(
      tester,
      _app(const GamificationScreen(), tab: 4),
      '28-gamification',
    );
  });

  testWidgets('29 kits v5 kanban', (tester) async {
    await _shoot(tester, _app(const KitsV5Screen(), tab: 4), '29-kitsv5');
  });

  Widget scroll(Widget child) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
    children: [child],
  );

  testWidgets('30 elevation hub', (tester) async {
    await _shoot(tester, _app(const ElevationScreen(), tab: 3), '30-elevation');
  });

  testWidgets('31 home widgets', (tester) async {
    await _shoot(
      tester,
      _app(
        scroll(
          Column(
            children: [
              const SukoonWidgetStack(
                height: 186,
                children: [
                  SukoonMusicWidget(size: SukoonWidgetSize.medium),
                  SukoonWeatherWidget(size: SukoonWidgetSize.medium),
                ],
              ),
              const SizedBox(height: 20),
              SukoonWidgetGrid(
                children: [
                  const SukoonWeatherWidget(),
                  const SukoonActivityWidget(),
                  const SukoonBatteryWidget(),
                  // Fixed time: a live clock makes this golden flaky.
                  SukoonClockWidget(time: DateTime(2026, 12, 24, 21, 15)),
                ],
              ),
            ],
          ),
        ),
        tab: 3,
      ),
      '31-widgets',
    );
  });

  testWidgets('32 standby', (tester) async {
    await _shoot(
      tester,
      _app(
        scroll(
          SukoonStandBy(height: 560, time: DateTime(2026, 12, 24, 21, 15)),
        ),
        tab: 3,
      ),
      '32-standby',
    );
  });

  testWidgets('33 control center', (tester) async {
    await _shoot(
      tester,
      _app(scroll(const SukoonControlCenter()), tab: 3),
      '33-control',
    );
  });

  testWidgets('34 lock screen', (tester) async {
    await _shoot(
      tester,
      _app(
        SukoonLockScreen(height: 844, time: DateTime(2026, 12, 24, 21, 15)),
        nav: false,
      ),
      '34-lockscreen',
    );
  });

  testWidgets('35 pay sheet', (tester) async {
    await _shoot(
      tester,
      _app(
        scroll(
          const Column(
            children: [
              SukoonPaySheet(amount: 84.50),
              SizedBox(height: 24),
              SukoonPassStack(
                passes: [
                  SukoonWalletPass(
                    kind: SukoonPassKind.boarding,
                    title: 'رحلة الرياض',
                  ),
                  SukoonWalletPass(
                    kind: SukoonPassKind.ticket,
                    title: 'حفل النور',
                  ),
                ],
              ),
            ],
          ),
        ),
        tab: 3,
      ),
      '35-pay',
    );
  });

  testWidgets('36 camera', (tester) async {
    await _shoot(
      tester,
      _app(scroll(const SukoonCameraKit(height: 700)), tab: 3),
      '36-camera',
    );
  });

  testWidgets('37 lyrics', (tester) async {
    await _shoot(
      tester,
      _app(
        scroll(
          const Column(
            children: [
              SukoonLyricsView(
                lines: [
                  'في هدوء الليل تسكن الحكاية',
                  'بذرة صغيرة تحمل البداية',
                  'نور يفيض على ضفاف الروح',
                  'وسكون يهمس: كل شيء يروح',
                  'ثم يزهر القلب من جديد',
                ],
                activeIndex: 2,
              ),
              SizedBox(height: 20),
              SukoonPodcastPlayer(),
            ],
          ),
        ),
        tab: 3,
      ),
      '37-lyrics',
    );
  });

  testWidgets('38 aurora home', (tester) async {
    await _shoot(
      tester,
      _app(HomeScreen(onOpenComponents: () {}), preset: SukoonPreset.aurora),
      '38-aurora',
    );
  });

  testWidgets('39 midnight dark home', (tester) async {
    await _shoot(
      tester,
      _app(
        HomeScreen(onOpenComponents: () {}),
        preset: SukoonPreset.midnight,
        dark: true,
      ),
      '39-midnight',
    );
  });

  testWidgets('40 radar compass', (tester) async {
    await _shoot(
      tester,
      _app(
        scroll(
          const Column(
            children: [
              SukoonRadarKit(),
              SizedBox(height: 20),
              SukoonCompassKit(),
            ],
          ),
        ),
        tab: 3,
      ),
      '40-radar',
    );
  });

  // ---- v6.1 Wallet Flagship + AI Chat ----
  testWidgets('41 wallet dark hero', (tester) async {
    await _shoot(
      tester,
      _app(
        const WalletFlagshipTab(),
        tab: 1,
        dark: true,
        preset: SukoonPreset.onyxOlive,
      ),
      '41-wallet-dark',
    );
  });

  testWidgets('42 wallet light', (tester) async {
    await _shoot(
      tester,
      _app(
        const SafeArea(bottom: false, child: SukoonWalletScreen()),
        tab: 1,
        preset: SukoonPreset.onyxOlive,
      ),
      '42-wallet-light',
    );
  });

  testWidgets('43 asset sheet', (tester) async {
    await _shoot(
      tester,
      _app(
        const WalletFlagshipTab(),
        tab: 1,
        dark: true,
        preset: SukoonPreset.onyxOlive,
      ),
      '43-asset-sheet',
      interact: (tester) async {
        await tester.scrollUntilVisible(
          find.text('عملة سكون'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump(const Duration(milliseconds: 600));
        await tester.tap(find.text('عملة سكون').first);
        await tester.pump(const Duration(milliseconds: 700));
      },
    );
  });

  testWidgets('44 send flow', (tester) async {
    await _shoot(
      tester,
      _app(
        const WalletFlagshipTab(),
        tab: 1,
        dark: true,
        preset: SukoonPreset.onyxOlive,
      ),
      '44-send-flow',
      interact: (tester) async {
        await tester.tap(find.text('إرسال').first);
        await tester.pump(const Duration(milliseconds: 700));
      },
    );
  });

  testWidgets('45 earn rewards', (tester) async {
    await _shoot(
      tester,
      _app(
        scroll(
          const Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: SukoonEarnCard(earnedUsd: 128.40)),
                  SizedBox(width: 12),
                  Expanded(child: SukoonRewardsCard()),
                ],
              ),
              SizedBox(height: 16),
              SukoonReferCard(),
            ],
          ),
        ),
        tab: 1,
        dark: true,
        preset: SukoonPreset.onyxOlive,
      ),
      '45-earn-rewards',
    );
  });

  testWidgets('46 transactions', (tester) async {
    await _shoot(
      tester,
      _app(
        const WalletFlagshipTab(),
        tab: 1,
        dark: true,
        preset: SukoonPreset.onyxOlive,
      ),
      '46-transactions',
      interact: (tester) async {
        await tester.drag(find.byType(ListView).first, const Offset(0, -2600));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      },
    );
  });

  testWidgets('47 ai greeting light', (tester) async {
    await _shoot(
      tester,
      _app(const AIChatTab(), tab: 2),
      '47-ai-greeting-light',
    );
  });

  testWidgets('48 ai chat dark', (tester) async {
    await _shoot(
      tester,
      _app(
        const SukoonAIChatScreen(
          userName: 'مصطفى',
          style: SukoonAIStyle.warmDark,
          initialMessages: [
            SukoonAIMessage(
              text: 'ازاي أبني تطبيق محفظة شكله احترافي؟',
              isUser: true,
            ),
            SukoonAIMessage(
              text: 'ابدأ من **النتيجة**: رصيد واضح، إجراءات سريعة، ومكافآت ذهبية.\n# الخطوات\n- بطاقة رصيد ضخمة بأرقام جدولية\n- صف إجراءات: إضافة، إرسال، دعوة، تحويل\n- جزيرة إشعارات حية للتأكيدات\nجرّب `SukoonWalletScreen` وستحصل على كل هذا فورًا.',
              isUser: false,
              code: 'void main() => runApp(\n  const SukoonWalletApp(),\n);',
              codeLanguage: 'dart',
            ),
          ],
        ),
        tab: 2,
        dark: true,
      ),
      '48-ai-chat-dark',
    );
  });

  testWidgets('49 ai model picker', (tester) async {
    await _shoot(
      tester,
      _app(const AIChatTab(), tab: 2),
      '49-ai-model-picker',
      interact: (tester) async {
        await tester.tap(find.text('سكون تلقائي').first);
        await tester.pump(const Duration(milliseconds: 700));
      },
    );
  });

  testWidgets('50 ai history', (tester) async {
    await _shoot(
      tester,
      _app(const SukoonAIHistoryDrawer(userName: 'مصطفى'), tab: 2),
      '50-ai-history',
    );
  });

  testWidgets('51 ai settings', (tester) async {
    await _shoot(
      tester,
      _app(const SukoonAISettingsScreen(userName: 'مصطفى'), tab: 2, dark: true),
      '51-ai-settings',
    );
  });

  testWidgets('52 notifications center', (tester) async {
    await _shoot(
      tester,
      _app(const NotificationsScreen(), tab: 4),
      '52-notifications',
    );
  });

  testWidgets('53 v62 pack slide confirm', (tester) async {
    await _shoot(tester, _app(const V62PackScreen(), tab: 3), '53-v62-pack');
  });

  testWidgets('54 account wallet card fixed', (tester) async {
    await _shoot(
      tester,
      _app(ProfileScreen(dark: false, onThemeChanged: (_) {}), tab: 5),
      '54-account-fixed',
    );
  });

  // ---- v7 mega modules ----
  testWidgets('55 v7 hub', (tester) async {
    await _shoot(tester, _app(const V7HubScreen(), tab: 3), '55-v7-hub');
  });

  testWidgets('56 commerce', (tester) async {
    await _shoot(tester, _app(const CommerceScreenV7(), tab: 3), '56-commerce');
  });

  testWidgets('57 social', (tester) async {
    await _shoot(tester, _app(const SocialScreenV7(), tab: 3), '57-social');
  });

  testWidgets('58 health', (tester) async {
    await _shoot(tester, _app(const HealthScreenV7(), tab: 3), '58-health');
  });

  testWidgets('59 education', (tester) async {
    await _shoot(
      tester,
      _app(const EducationScreenV7(), tab: 3),
      '59-education',
    );
  });

  testWidgets('60 travel', (tester) async {
    await _shoot(tester, _app(const TravelScreenV7(), tab: 3), '60-travel');
  });

  testWidgets('61 food', (tester) async {
    await _shoot(tester, _app(const FoodScreenV7(), tab: 3), '61-food');
  });

  testWidgets('62 finance', (tester) async {
    await _shoot(tester, _app(const FinanceScreenV7(), tab: 3), '62-finance');
  });

  testWidgets('63 dataviz', (tester) async {
    await _shoot(tester, _app(const DataVizScreenV7(), tab: 3), '63-dataviz');
  });

  testWidgets('64 motion', (tester) async {
    await _shoot(tester, _app(const MotionScreenV7(), tab: 3), '64-motion');
  });

  // ---- v8 multi-platform ----
  testWidgets('65 platforms', (tester) async {
    await _shoot(tester, _app(const PlatformsScreen(), tab: 3), '65-platforms');
  });

  // ---- v9 agent + brand icons + island logos ----
  testWidgets('66 agent thread dark', (tester) async {
    await _shoot(tester, _app(const AgentScreenV9(), tab: 2, nav: false), '66-agent-thread-dark');
  });
  testWidgets('67 brand icons', (tester) async {
    await _shoot(tester, _app(const BrandIconsScreenV9(), tab: 3), '67-brand-icons');
  });
  testWidgets('68 connect buttons', (tester) async {
    await _shoot(tester, _app(const ConnectScreenV9(), tab: 3), '68-connect-buttons');
  });
  testWidgets('69 masonry', (tester) async {
    await _shoot(tester, _app(const MasonryScreenV9(), tab: 0, nav: false), '69-masonry');
  });
  testWidgets('70 island logos', (tester) async {
    await _shoot(tester, _app(const IslandLogosScreenV9(), tab: 4, dark: true), '70-island-logos');
  });
  testWidgets('71 agent summary', (tester) async {
    await _shoot(tester, _app(const AgentSummaryScreenV9(), tab: 2, dark: true), '71-agent-summary');
  });
  testWidgets('72 language chips', (tester) async {
    await _shoot(tester, _app(const LanguageChipsScreenV9(), tab: 3), '72-language-chips');
  });

  // ---- v10 integrations ----
  testWidgets('73 integrations', (tester) async {
    await _shoot(tester, _app(const IntegrationsScreenV10(), tab: 3), '73-integrations');
  });
  testWidgets('74 integrations showcase', (tester) async {
    await _shoot(tester, _app(const IntegrationsShowcaseV10(), tab: 3), '74-integrations-showcase');
  });

  // ---- v11 library-first luxury (phone + web) ----
  testWidgets('75 studio pro', (tester) async {
    await _shoot(tester, _app(const StudioProScreenV11(), tab: 3), '75-studio-pro');
  });
  testWidgets('76 command palette', (tester) async {
    await _shoot(tester, _app(const PaletteScreenV11(), tab: 3, dark: true), '76-command-palette');
  });
  testWidgets('77 collaboration', (tester) async {
    await _shoot(tester, _app(const CollabScreenV11(), tab: 0), '77-collaboration');
  });
  testWidgets('78 adaptive', (tester) async {
    await _shoot(tester, _app(const AdaptiveScreenV11(), tab: 3), '78-adaptive');
  });
  testWidgets('79 analytics', (tester) async {
    await _shoot(tester, _app(const AnalyticsScreenV11(), tab: 3), '79-analytics');
  });
  testWidgets('80 spatial', (tester) async {
    await _shoot(tester, _app(const SpatialScreenV11(), tab: 3, dark: true), '80-spatial');
  });
  testWidgets('81 voice', (tester) async {
    await _shoot(tester, _app(const VoiceScreenV11(), tab: 2, dark: true), '81-voice');
  });
  testWidgets('82 landing kit', (tester) async {
    await _shoot(tester, _app(const LandingScreenV11(), tab: 0, nav: false), '82-landing-kit');
  });
  testWidgets('83 sync', (tester) async {
    await _shoot(tester, _app(const SyncScreenV11(), tab: 4), '83-sync');
  });
  testWidgets('84 emoji picker', (tester) async {
    await _shoot(
      tester,
      _app(const EmojiScreenV11(), tab: 2, dark: true, nav: false),
      '84-emoji-picker',
      interact: (tester) async {
        await tester.runAsync(() async {
          final ctx = tester.element(find.byType(EmojiScreenV11));
          for (final e in SukoonEmojiRegistry.all.take(96)) {
            await precacheImage(
              AssetImage(e.assetPath, package: 'sukoon_ui'),
              ctx,
            );
          }
          await Future<void>.delayed(const Duration(milliseconds: 300));
        });
      },
    );
  });
  testWidgets('85 v11 hub', (tester) async {
    await _shoot(tester, _app(const V11HubScreen(), tab: 0), '85-v11-hub');
  });

  // ---- v12 fonts + libraries + professional ----
  testWidgets('86 fonts studio', (tester) async {
    await _shoot(tester, _app(const FontsScreenV12(), tab: 3), '86-fonts-studio');
  });
  testWidgets('87 libraries v12', (tester) async {
    await _shoot(tester, _app(const LibrariesScreenV12(), tab: 3), '87-libraries-v12');
  });
  testWidgets('88 maps docs', (tester) async {
    await _shoot(tester, _app(const MapsDocsScreenV12(), tab: 3), '88-maps-docs');
  });
  testWidgets('89 calendar otp', (tester) async {
    await _shoot(tester, _app(const CalendarOtpScreenV12(), tab: 3), '89-calendar-otp');
  });
  testWidgets('90 storage vault', (tester) async {
    await _shoot(tester, _app(const StorageScreenV12(), tab: 4, dark: true), '90-storage-vault');
  });
  testWidgets('91 professional', (tester) async {
    await _shoot(tester, _app(const ProfessionalScreenV12(), tab: 3), '91-professional');
  });
  testWidgets('92 v12 hub', (tester) async {
    await _shoot(tester, _app(const V12HubScreen(), tab: 0), '92-v12-hub');
  });

  testWidgets('93 ai providers', (tester) async {
    await _shoot(tester, _app(const AiProvidersScreenV12(), tab: 2, dark: true), '93-ai-providers');
  });
  testWidgets('94 payments ads', (tester) async {
    await _shoot(tester, _app(const PaymentsScreenV12(), tab: 1), '94-payments-ads');
  });
  testWidgets('95 voice plus', (tester) async {
    await _shoot(tester, _app(const VoicePlusScreenV12(), tab: 2), '95-voice-plus');
  });
  testWidgets('96 browser device', (tester) async {
    await _shoot(tester, _app(const BrowserDeviceScreenV12(), tab: 3), '96-browser-device');
  });
  testWidgets('97 analytics crash', (tester) async {
    await _shoot(tester, _app(const AnalyticsScreenV12(), tab: 3, dark: true), '97-analytics-crash');
  });

  // ---- v13 Identity V2 signature screens (own seed dock, no glass nav) ----
  testWidgets('98 signature controls', (tester) async {
    await _shoot(tester, _app(const SignatureControlsScreen(), nav: false), '98-signature-controls');
  });
  testWidgets('99 signature home dark', (tester) async {
    await _shoot(tester, _app(const SignatureHomeScreen(dark: true), nav: false, dark: true), '99-signature-home-dark');
  });
  testWidgets('100 signature home light', (tester) async {
    await _shoot(tester, _app(const SignatureHomeScreen(dark: false), nav: false), '100-signature-home-light');
  });
  testWidgets('101 signature wallet', (tester) async {
    await _shoot(tester, _app(const SignatureWalletScreen(), nav: false, dark: true), '101-signature-wallet');
  });
  testWidgets('102 signature agent', (tester) async {
    await _shoot(tester, _app(const SignatureAgentScreen(), nav: false, dark: true), '102-signature-agent');
  });
  testWidgets('103 lottie gallery', (tester) async {
    await _shoot(tester, _app(const LottieGalleryScreenV13(), nav: false, dark: true), '103-lottie-gallery');
  });
  testWidgets('104 v13 hub', (tester) async {
    await _shoot(tester, _app(const V13HubScreen(), nav: false, dark: true), '104-v13-hub');
  });

  // ---- v14 Sukoon Glass flagship (own backdrop + island + dock) ----
  testWidgets('105 v14 hub', (tester) async {
    await _shoot(tester, _app(const V14HubScreen(), nav: false), '105-v14-hub');
  });
  testWidgets('106 glass controls', (tester) async {
    await _shoot(tester, _app(const V14GlassControlsScreen(), nav: false), '106-glass-controls');
  });
  testWidgets('107 glass home', (tester) async {
    await _shoot(tester, _app(const V14HomeGlassScreen(), nav: false), '107-glass-home');
  });
  testWidgets('108 glass lock', (tester) async {
    await _shoot(tester, _app(const V14LockGlassScreen(), nav: false, dark: true), '108-glass-lock');
  });
  testWidgets('109 glass wallet', (tester) async {
    await _shoot(tester, _app(const V14WalletGlassScreen(), nav: false, dark: true), '109-glass-wallet');
  });
  testWidgets('110 glass agent', (tester) async {
    await _shoot(tester, _app(const V14AgentGlassScreen(), nav: false), '110-glass-agent');
  });
  testWidgets('111 glass settings', (tester) async {
    await _shoot(tester, _app(const V14SettingsGlassScreen(), nav: false), '111-glass-settings');
  });
  testWidgets('112 glass studio', (tester) async {
    await _shoot(tester, _app(const V14StudioScreen(), nav: false), '112-glass-studio');
  });

  // ---- v15 Glass Island deeper ----
  testWidgets('113 v15 hub', (tester) async {
    await _shoot(tester, _app(const V15HubScreen(), nav: false), '113-v15-hub');
  });
  testWidgets('114 island v5 gallery', (tester) async {
    await _shoot(tester, _app(const V15IslandGalleryScreen(), nav: false), '114-island-v5');
  });
  testWidgets('115 glass components v15', (tester) async {
    await _shoot(tester, _app(const V15ComponentsScreen(), nav: false), '115-glass-components');
  });
  testWidgets('116 glass music kit', (tester) async {
    await _shoot(tester, _app(const V15MusicScreen(), nav: false, dark: true), '116-glass-music');
  });
  testWidgets('117 glass health kit', (tester) async {
    await _shoot(tester, _app(const V15HealthScreen(), nav: false), '117-glass-health');
  });
  testWidgets('118 glass home kit', (tester) async {
    await _shoot(tester, _app(const V15HomeKitScreen(), nav: false), '118-glass-home-kit');
  });
  testWidgets('119 glass banking kit', (tester) async {
    await _shoot(tester, _app(const V15BankingScreen(), nav: false, dark: true), '119-glass-banking');
  });
  testWidgets('120 glass social kit', (tester) async {
    await _shoot(tester, _app(const V15SocialScreen(), nav: false), '120-glass-social');
  });
  testWidgets('121 glass learning kit', (tester) async {
    await _shoot(tester, _app(const V15LearningScreen(), nav: false), '121-glass-learning');
    await _shoot(tester, _app(const V16HubScreen(), nav: false), '122-v16-hub');
    await _shoot(tester, _app(const V16IdentityScreen(), nav: false), '123-v16-identity');
    await _shoot(tester, _app(const V16TravelScreen(), nav: false), '124-glass-travel');
    await _shoot(tester, _app(const V16FoodScreen(), nav: false), '125-glass-food');
    await _shoot(tester, _app(const V16CameraScreen(), nav: false), '126-glass-camera');
    await _shoot(tester, _app(const V16MapsScreen(), nav: false), '127-glass-maps');
    await _shoot(tester, _app(const V16StudioScreen(), nav: false), '128-island-studio-v5');
    await _shoot(tester, _app(const V16RefractionScreen(), nav: false), '129-refraction-preview');
  });

  // ---- v17 photo wash, audio island, flagship kits v2 ----
  testWidgets('130 v17 hub', (tester) async {
    await _shoot(tester, _app(const V17HubScreen(), nav: false), '130-v17-hub');
  });
  testWidgets('131 photo backdrop', (tester) async {
    await _shoot(tester, _app(const V17PhotoBackdropScreen(), nav: false), '131-photo-backdrop');
  });
  testWidgets('132 banking v2', (tester) async {
    await _shoot(tester, _app(const SukoonBankingKitV17(), nav: false, dark: true), '132-banking-v2');
  });
  testWidgets('133 wallet v2', (tester) async {
    await _shoot(tester, _app(const SukoonWalletKitV17(), nav: false, dark: true), '133-wallet-v2');
  });
  testWidgets('134 health v2', (tester) async {
    await _shoot(tester, _app(const SukoonHealthKitV17(), nav: false), '134-health-v2');
  });
  testWidgets('135 sleep kit', (tester) async {
    await _shoot(tester, _app(const SukoonSleepKitV17(), nav: false, dark: true), '135-sleep-kit');
  });
  testWidgets('136 learning v2', (tester) async {
    await _shoot(tester, _app(const SukoonLearningKitV17(), nav: false), '136-learning-v2');
  });
  testWidgets('137 social v2', (tester) async {
    await _shoot(tester, _app(const SukoonSocialKitV17(), nav: false), '137-social-v2');
  });
  testWidgets('138 theme studio v17', (tester) async {
    await _shoot(tester, _app(const V17ThemeStudioScreen(), nav: false), '138-theme-studio-v17');
  });
  testWidgets('139 recipe gallery', (tester) async {
    await _shoot(tester, _app(const V17RecipeGalleryScreen(), nav: false), '139-recipe-gallery');
  });
  testWidgets('140 refraction shader', (tester) async {
    await _shoot(tester, _app(const V17RefractionScreen(), nav: false), '140-refraction-shader');
  });

  // ---- v18 island multi, smart backdrop, photo theme, kits v3 ----
  testWidgets('141 v18 hub', (tester) async {
    await _shoot(tester, _app(const V18HubScreen(), nav: false), '141-v18-hub');
  });
  testWidgets('142 island multi', (tester) async {
    await _shoot(tester, _app(const V18IslandMultiScreen(), nav: false), '142-island-multi');
  });
  testWidgets('143 smart backdrop', (tester) async {
    await _shoot(tester, _app(const V18SmartBackdropScreen(), nav: false), '143-smart-backdrop');
  });
  testWidgets('144 photo theme', (tester) async {
    await _shoot(tester, _app(const V18PhotoThemeScreen(), nav: false), '144-photo-theme');
  });
  testWidgets('145 travel v3', (tester) async {
    await _shoot(tester, _app(const SukoonTravelKitV18(), nav: false), '145-travel-v3');
  });
  testWidgets('146 food v3', (tester) async {
    await _shoot(tester, _app(const SukoonFoodKitV18(), nav: false), '146-food-v3');
  });
  testWidgets('147 camera v3', (tester) async {
    await _shoot(tester, _app(const SukoonCameraKitV18(), nav: false, dark: true), '147-camera-v3');
  });
  testWidgets('148 maps v3', (tester) async {
    await _shoot(tester, _app(const SukoonMapsKitV18(), nav: false), '148-maps-v3');
  });
  testWidgets('149 recipe studio', (tester) async {
    await _shoot(tester, _app(const SukoonRecipeStudio(), nav: false), '149-recipe-studio');
  });
  testWidgets('150 widgets live', (tester) async {
    await _shoot(tester, _app(const V18WidgetsScreen(), nav: false), '150-widgets-live');
  });

  // ---- v19 learning island, traveling glass, photo ext, kits v4 ----
  testWidgets('151 v19 hub', (tester) async {
    await _shoot(tester, _app(const V19HubScreen(), nav: false), '151-v19-hub');
  });
  testWidgets('152 island learns', (tester) async {
    await _shoot(tester, _app(const V19IslandLearningScreen(), nav: false), '152-island-learns');
  });
  testWidgets('153 traveling morph', (tester) async {
    await _shoot(tester, _app(const SukoonIslandWidgetLockMorph(), nav: false), '153-traveling-morph');
  });
  testWidgets('154 photo theme ext', (tester) async {
    await _shoot(tester, _app(const V19PhotoExtScreen(), nav: false), '154-photo-theme-ext');
  });
  testWidgets('155 bank v4', (tester) async {
    await _shoot(tester, _app(const SukoonBankKitV19(), nav: false), '155-bank-v4');
  });
  testWidgets('156 health v4', (tester) async {
    await _shoot(tester, _app(const SukoonHealthKitV19(), nav: false), '156-health-v4');
  });
  testWidgets('157 learning v4', (tester) async {
    await _shoot(tester, _app(const SukoonLearningKitV19(), nav: false), '157-learning-v4');
  });
  testWidgets('158 recipe codegen', (tester) async {
    await _shoot(tester, _app(const V19RecipeCodegenScreen(), nav: false), '158-recipe-codegen');
  });

  // ---- v20 weekly island, photo pack, recipe studio, kits v5 ----
  testWidgets('159 v20 hub', (tester) async {
    await _shoot(tester, _app(const V20HubScreen(), nav: false), '159-v20-hub');
  });
  testWidgets('160 island weekly', (tester) async {
    await _shoot(tester, _app(const V20WeeklyScreen(), nav: false), '160-island-weekly');
  });
  testWidgets('161 photo icon pack', (tester) async {
    await _shoot(tester, _app(const V20PhotoPackScreen(), nav: false), '161-photo-icon-pack');
  });
  testWidgets('162 lock wallpaper', (tester) async {
    await _shoot(tester, _app(const V20LockWallpaperScreen(), nav: false), '162-lock-wallpaper');
  });
  testWidgets('163 recipe studio live', (tester) async {
    await _shoot(tester, _app(const V20RecipeStudioScreen(), nav: false), '163-recipe-studio-live');
  });
  testWidgets('164 traveling screens', (tester) async {
    await _shoot(tester, _app(const V20TravelingScreen(), nav: false), '164-traveling-screens');
  });
  testWidgets('165 social v5', (tester) async {
    await _shoot(tester, _app(const SukoonSocialKitV20(animateBackdrop: false), nav: false), '165-social-v5');
  });
  testWidgets('166 travel v5', (tester) async {
    await _shoot(tester, _app(const SukoonTravelKitV20(animateBackdrop: false), nav: false), '166-travel-v5');
  });

  testWidgets('167 lock music square', (tester) async {
    await _shoot(tester, _app(const V20LockMusicScreen(), nav: false), '167-lock-music-square');
  });
  testWidgets('168 media notification', (tester) async {
    await _shoot(tester, _app(const V20MediaNotificationScreen(), nav: false), '168-media-notification');
  });
  testWidgets('169 rich notifications', (tester) async {
    await _shoot(tester, _app(const V20RichNotificationsScreen(), nav: false), '169-rich-notifications');
  });
  // ---- v21 media + system notifications ----
  testWidgets('170 v21 hub', (tester) async {
    await _shoot(tester, _app(const V21HubScreen(), nav: false), '170-v21-hub');
  });
  testWidgets('171 notification designer', (tester) async {
    await _shoot(tester, _app(const V21DesignerScreen(), nav: false), '171-notification-designer');
  });
  testWidgets('172 notification center', (tester) async {
    await _shoot(tester, _app(const V21CenterScreen(), nav: false), '172-notification-center');
  });
  testWidgets('173 channels badges', (tester) async {
    await _shoot(tester, _app(const V21ChannelsScreen(), nav: false), '173-channels-badges');
  });
  testWidgets('174 now playing v21', (tester) async {
    await _shoot(tester, _app(const SukoonNowPlayingV21(dark: false), nav: false), '174-now-playing-v21');
  });
  testWidgets('175 podcast kit', (tester) async {
    await _shoot(tester, _app(const SukoonPodcastKitV21(animateBackdrop: false), nav: false), '175-podcast-kit');
  });
  testWidgets('176 radio kit', (tester) async {
    await _shoot(tester, _app(const SukoonRadioKitV21(animateBackdrop: false), nav: false), '176-radio-kit');
  });
  testWidgets('177 audiobook kit', (tester) async {
    await _shoot(tester, _app(const SukoonAudiobookKitV21(animateBackdrop: false), nav: false), '177-audiobook-kit');
  });
  // ---- v22 smart notifications + music app ----
  testWidgets('178 v22 hub', (tester) async {
    await _shoot(tester, _app(const V22HubScreen(), nav: false), '178-v22-hub');
  });
  testWidgets('179 music app', (tester) async {
    await _shoot(tester, _app(const V22MusicAppScreen(), nav: false), '179-music-app');
  });
  testWidgets('180 smart center', (tester) async {
    await _shoot(tester, _app(const V22SmartCenterScreen(), nav: false), '180-smart-center');
  });
  testWidgets('181 live island multi', (tester) async {
    await _shoot(tester, _app(const V22LiveIslandScreen(), nav: false), '181-live-island-multi');
  });
  testWidgets('182 notification studio native', (tester) async {
    await _shoot(tester, _app(const V22StudioScreen(), nav: false), '182-notification-studio-native');
  });
  // ---- v23 learning notifications + morning + lyrics + live ----
  testWidgets('183 v23 hub', (tester) async {
    await _shoot(tester, _app(const V23HubScreen(), nav: false), '183-v23-hub');
  });
  testWidgets('184 smart learning', (tester) async {
    await _shoot(tester, _app(const V23LearningScreen(), nav: false), '184-smart-learning');
  });
  testWidgets('185 morning summary', (tester) async {
    await _shoot(tester, _app(const V23MorningScreen(), nav: false), '185-morning-summary');
  });
  testWidgets('186 synced lyrics', (tester) async {
    await _shoot(tester, _app(const V23LyricsScreen(), nav: false), '186-synced-lyrics');
  });
  testWidgets('187 music share', (tester) async {
    await _shoot(tester, _app(const V23ShareScreen(), nav: false), '187-music-share');
  });
  testWidgets('188 live context', (tester) async {
    await _shoot(tester, _app(const V23LiveContextScreen(), nav: false), '188-live-context');
  });
  testWidgets('189 system bundle', (tester) async {
    await _shoot(tester, _app(const V23BundleScreen(), nav: false), '189-system-bundle');
  });
}
