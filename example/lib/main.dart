import 'package:sukoon_ui/sukoon_ui.dart';

import 'v4_screens.dart';
import 'v6_screens.dart';
import 'v61_screens.dart';
import 'v62_gen23_screens.dart';
import 'v63_screens.dart';
import 'v64_screens.dart';
import 'v65_screens.dart';
import 'v66_screens.dart';
import 'v67_screens.dart';
import 'v68_screens.dart';
import 'v69_screens.dart';
import 'v70_screens.dart';
import 'v71_screens.dart';
import 'v72_screens.dart';
import 'v73_screens.dart';
import 'v62_screens.dart';
import 'v7_screens.dart';
import 'v8_screens.dart';
import 'v9_screens.dart';
import 'v10_screens.dart';
import 'v11_screens.dart';
import 'v12_screens.dart';
import 'v13_screens.dart';
import 'v14_screens.dart';
import 'v15_screens.dart';
import 'v16_screens.dart';
import 'v17_screens.dart';
import 'v29_screens.dart';
import 'v30_kits_screens.dart';
import 'v31_screens.dart';
import 'v32_screens.dart';
import 'v33_screens.dart';
import 'v34_screens.dart';
import 'v35_screens.dart';
import 'v36_screens.dart';
import 'v37_screens.dart';
import 'v38_screens.dart';
import 'v39_screens.dart';
import 'v40_screens.dart';
import 'v41_screens.dart';
import 'v42_screens.dart';
import 'v43_screens.dart';
import 'v44_screens.dart';
import 'v45_screens.dart';
import 'v46_screens.dart';
import 'v47_screens.dart';
import 'v48_screens.dart';
import 'v49_screens.dart';
import 'v50_screens.dart';
import 'v51_screens.dart';
import 'v52_screens.dart';
import 'v53_screens.dart';
import 'v54_screens.dart';
import 'v55_screens.dart';
import 'v56_screens.dart';
import 'v57_screens.dart';
import 'v58_screens.dart';
import 'v59_screens.dart';
import 'v60_screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // v72: transparent system bars, content behind them.
  await SukoonSystemBars.apply(SukoonHueWorld.sage.background);
  runApp(const SukoonDemoApp());
}

Widget _v29Row(
  BuildContext context,
  String index,
  String label,
  String value,
  String note,
  Widget screen,
) {
  return InkWell(
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(extendBody: true, body: screen),
      ),
    ),
    child: SukoonSpecimenRow(
      index: index,
      label: label,
      value: value,
      note: note,
    ),
  );
}

class SukoonDemoApp extends StatefulWidget {
  const SukoonDemoApp({super.key});

  @override
  State<SukoonDemoApp> createState() => _SukoonDemoAppState();
}

class _SukoonDemoAppState extends State<SukoonDemoApp> {
  ThemeMode _mode = ThemeMode.light;
  SukoonPreset _preset = SukoonPreset.sukoon;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      // v68 leads: controls generation 29 showcase; v67 hub
      // reachable from it, archive below. (The v62_screens.dart
      // import above is the legacy v6.2 pack.)
      // v71 leads: living composition; v70 hub reachable
      // from it, archive chain below intact.
      V73HubScreen(
        onOpenV72: () => Navigator.of(context).push(
          SukoonPageRoute<void>(
            builder: (_) => Scaffold(
              extendBody: true,
              body: V72HubScreen(
                onOpenV71: () => Navigator.of(context).push(
                  SukoonPageRoute<void>(
                    builder: (_) => Scaffold(
                      extendBody: true,
                      body: V71HubScreen(
                        onOpenV70: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => Scaffold(
                              extendBody: true,
                              body: V70HubScreen(
                                onOpenV69: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => Scaffold(
                                      extendBody: true,
                                      body: V69HubScreen(
                                        onOpenV68: () => Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => Scaffold(
                                              extendBody: true,
                                              body: V68HubScreen(
                                                onOpenV67: () => Navigator.of(context).push(
                                                  MaterialPageRoute<void>(
                                                    builder: (_) => Scaffold(
                                                      extendBody: true,
                                                      body: V67HubScreen(
                                                        onOpenV66: () => Navigator.of(context).push(
                                                          MaterialPageRoute<
                                                            void
                                                          >(
                                                            builder: (_) => Scaffold(
                                                              extendBody: true,
                                                              body: V66HubScreen(
                                                                onOpenV65: () => Navigator.of(context).push(
                                                                  MaterialPageRoute<
                                                                    void
                                                                  >(
                                                                    builder: (_) => Scaffold(
                                                                      extendBody:
                                                                          true,
                                                                      body: V65HubScreen(
                                                                        onOpenV64: () => Navigator.of(context).push(
                                                                          MaterialPageRoute<
                                                                            void
                                                                          >(
                                                                            builder: (_) => Scaffold(
                                                                              extendBody: true,
                                                                              body: V64HubScreen(
                                                                                onOpenV63: () => Navigator.of(context).push(
                                                                                  MaterialPageRoute<void>(
                                                                                    builder: (_) => Scaffold(
                                                                                      extendBody: true,
                                                                                      body: V63HubScreen(
                                                                                        onOpenV62: () => Navigator.of(context).push(
                                                                                          MaterialPageRoute<void>(
                                                                                            builder: (_) => Scaffold(
                                                                                              extendBody: true,
                                                                                              body: V62HubScreen(
                                                                                                onOpenV61: () => Navigator.of(context).push(
                                                                                                  MaterialPageRoute<void>(
                                                                                                    builder: (_) => Scaffold(
                                                                                                      extendBody: true,
                                                                                                      body: V61HubScreen(
                                                                                                        onOpenV60: () => Navigator.of(context).push(
                                                                                                          MaterialPageRoute<void>(
                                                                                                            builder: (_) => Scaffold(
                                                                                                              extendBody: true,
                                                                                                              body: V60HubScreen(
                                                                                                                onOpenV59: () => Navigator.of(context).push(
                                                                                                                  MaterialPageRoute<void>(
                                                                                                                    builder: (_) => Scaffold(
                                                                                                                      extendBody: true,
                                                                                                                      body: V59HubScreen(
                                                                                                                        onOpenV58: () => Navigator.of(context).push(
                                                                                                                          MaterialPageRoute<void>(
                                                                                                                            builder: (_) => Scaffold(
                                                                                                                              extendBody: true,
                                                                                                                              body: V58HubScreen(
                                                                                                                                onOpenV57: () => Navigator.of(context).push(
                                                                                                                                  MaterialPageRoute<void>(
                                                                                                                                    builder: (_) => Scaffold(
                                                                                                                                      extendBody: true,
                                                                                                                                      body: V57HubScreen(
                                                                                                                                        onOpenV56: () => Navigator.of(context).push(
                                                                                                                                          MaterialPageRoute<void>(
                                                                                                                                            builder: (_) => Scaffold(
                                                                                                                                              extendBody: true,
                                                                                                                                              body: V56HubScreen(
                                                                                                                                                onOpenV55: () => Navigator.of(context).push(
                                                                                                                                                  MaterialPageRoute<void>(
                                                                                                                                                    builder: (_) => Scaffold(
                                                                                                                                                      extendBody: true,
                                                                                                                                                      body: V55HubScreen(
                                                                                                                                                        onOpenV54: () => Navigator.of(context).push(
                                                                                                                                                          MaterialPageRoute<void>(
                                                                                                                                                            builder: (_) => Scaffold(
                                                                                                                                                              extendBody: true,
                                                                                                                                                              body: V54HubScreen(
                                                                                                                                                                onOpenV53: () => Navigator.of(context).push(
                                                                                                                                                                  MaterialPageRoute<void>(
                                                                                                                                                                    builder: (_) => Scaffold(
                                                                                                                                                                      extendBody: true,
                                                                                                                                                                      body: V53HubScreen(
                                                                                                                                                                        onOpenV52: () => Navigator.of(context).push(
                                                                                                                                                                          MaterialPageRoute<void>(
                                                                                                                                                                            builder: (_) => Scaffold(
                                                                                                                                                                              extendBody: true,
                                                                                                                                                                              body: V52HubScreen(
                                                                                                                                                                                onOpenV51: () => Navigator.of(context).push(
                                                                                                                                                                                  MaterialPageRoute<void>(
                                                                                                                                                                                    builder: (_) => Scaffold(
                                                                                                                                                                                      extendBody: true,
                                                                                                                                                                                      body: V51HubScreen(
                                                                                                                                                                                        onOpenV50: () => Navigator.of(context).push(
                                                                                                                                                                                          MaterialPageRoute<void>(
                                                                                                                                                                                            builder: (_) => Scaffold(
                                                                                                                                                                                              extendBody: true,
                                                                                                                                                                                              body: V50HubScreen(
                                                                                                                                                                                                onOpenV49: () => Navigator.of(context).push(
                                                                                                                                                                                                  MaterialPageRoute<void>(
                                                                                                                                                                                                    builder: (_) => Scaffold(
                                                                                                                                                                                                      extendBody: true,
                                                                                                                                                                                                      body: V49HubScreen(
                                                                                                                                                                                                        onOpenV48: () => Navigator.of(context).push(
                                                                                                                                                                                                          MaterialPageRoute<void>(
                                                                                                                                                                                                            builder: (_) => Scaffold(
                                                                                                                                                                                                              extendBody: true,
                                                                                                                                                                                                              body: V48HubScreen(
                                                                                                                                                                                                                onOpenV47: () => Navigator.of(context).push(
                                                                                                                                                                                                                  MaterialPageRoute<void>(
                                                                                                                                                                                                                    builder: (_) => Scaffold(
                                                                                                                                                                                                                      extendBody: true,
                                                                                                                                                                                                                      body: V47HubScreen(
                                                                                                                                                                                                                        onOpenV46: () => Navigator.of(context).push(
                                                                                                                                                                                                                          MaterialPageRoute<void>(
                                                                                                                                                                                                                            builder: (_) => Scaffold(
                                                                                                                                                                                                                              extendBody: true,
                                                                                                                                                                                                                              body: V46HubScreen(
                                                                                                                                                                                                                                onOpenV45: () => Navigator.of(context).push(
                                                                                                                                                                                                                                  MaterialPageRoute<void>(
                                                                                                                                                                                                                                    builder: (_) => Scaffold(
                                                                                                                                                                                                                                      extendBody: true,
                                                                                                                                                                                                                                      body: V45HubScreen(
                                                                                                                                                                                                                                        onOpenV44: () => Navigator.of(context).push(
                                                                                                                                                                                                                                          MaterialPageRoute<void>(
                                                                                                                                                                                                                                            builder: (_) => Scaffold(
                                                                                                                                                                                                                                              extendBody: true,
                                                                                                                                                                                                                                              body: V44HubScreen(
                                                                                                                                                                                                                                                onOpenV43: () => Navigator.of(context).push(
                                                                                                                                                                                                                                                  MaterialPageRoute<void>(
                                                                                                                                                                                                                                                    builder: (_) => Scaffold(
                                                                                                                                                                                                                                                      extendBody: true,
                                                                                                                                                                                                                                                      body: V43HubScreen(
                                                                                                                                                                                                                                                        extraTiles: [
                                                                                                                                                                                                                                                          _v29Row(
                                                                                                                                                                                                                                                            context,
                                                                                                                                                                                                                                                            '12',
                                                                                                                                                                                                                                                            'مركز v42 — عناصر الجيل التالت',
                                                                                                                                                                                                                                                            'v42',
                                                                                                                                                                                                                                                            'فقاعة موحدة وقرص مزدوج وبذرة تطير للجزيرة',
                                                                                                                                                                                                                                                            V42HubScreen(
                                                                                                                                                                                                                                                              extraTiles: [
                                                                                                                                                                                                                                                                _v29Row(
                                                                                                                                                                                                                                                                  context,
                                                                                                                                                                                                                                                                  '11',
                                                                                                                                                                                                                                                                  'مركز v41 — عناصر الجيل التاني',
                                                                                                                                                                                                                                                                  'v41',
                                                                                                                                                                                                                                                                  'نافذة مدى ومفتاح ثلاثي وقرص حرارة وجزيرة بذرة',
                                                                                                                                                                                                                                                                  V41HubScreen(
                                                                                                                                                                                                                                                                    extraTiles: [
                                                                                                                                                                                                                                                                      _v29Row(context, '10', 'مركز v40 — عناصر تحكم لمسية', 'v40', 'أزرار وبذرة وقرص وإصلاح قص الجزيرة', const V40HubScreen()),
                                                                                                                                                                                                                                                                      _v29Row(context, '10', 'مركز v39 — سينما وكتب ومتاحف', 'v39', 'خريطة ٢٧ من ٢٧ وتوقيت صبح وتصويت جمهور', const V39HubScreen()),
                                                                                                                                                                                                                                                                      _v29Row(context, '09', 'مركز v38 — ألعاب وبودكاست وخرائط اجتماعية', 'v38', 'خريطة ٢٤ من ٢٤ وقناة صبح وكاراوكي حي', const V38HubScreen()),
                                                                                                                                                                                                                                                                      _v29Row(context, '09', 'مركز v37 — سفر جماعي ولغة ومطبخ', 'v37', 'خريطة ٢١ من ٢١ وخطة صبح وأدوار كاراوكي', const V37HubScreen()),
                                                                                                                                                                                                                                                                      _v29Row(context, '09', 'مركز v36 — صحة نفسية وعادات ويوميات', 'v36', 'خريطة ١٨ من ١٨ ونافذة صوت وتسعير بموافقة', const V36HubScreen()),
                                                                                                                                                                                                                                                                      _v29Row(context, '09', 'مركز v35 — ذكاء محلي وخصوصية وأوفلاين', 'v35', 'خريطة ١٥ من ١٥ وخطة صبح وتسعير ديناميكي', const V35HubScreen()),
                                                                                                                                                                                                                                                                      _v29Row(context, '09', 'مركز v34 — قوالب مالية وإنتاجية', 'v34', 'خريطة ١٢ من ١٢ وصبح مربوط وكاراوكي مقاس', const V34HubScreen()),
                                                                                                                                                                                                                                                                      _v29Row(context, '07', 'مركز v33 — أخبار ورياضة وعقارات', 'v33', 'خريطة كيتس وصبح يتعلم وكاراوكي وخريطة مقاعد', const V33HubScreen()),
                                                                                                                                                                                                                                                                      _v29Row(context, '09', 'مركز v32 — اجتماعي وتجارة وإعلام', 'v32', 'دفاتر تفاعلية وصبح مرتبط بالنوم وتذاكر مقاعد', const V32HubScreen()),
                                                                                                                                                                                                                                                                      _v29Row(context, '10', 'مركز v31 — تعليم ومالية وإنتاجية', 'v31', 'دفاتر تفاعلية وصبح شخصي ودويتو بالأجزاء', const V31HubScreen()),
                                                                                                                                                                                                                                                                      _v29Row(context, '11', 'مركز v30 — كيتس صحة وسفر وطعام', 'v30', 'دفاتر تفاعلية وفرق سلوب وقوالب متجر وتعليم ووكيل', const V30KitsHubScreen()),
                                                                                                                                                                                                                                                                      _v29Row(context, '12', 'مركز v29 — صفر تكوين قديم', 'v29', 'إعدادات وملف وبحث ومتجر بدفتر تحريري', const V29HubScreen()),
                                                                                                                                                                                                                                                                    ],
                                                                                                                                                                                                                                                                  ),
                                                                                                                                                                                                                                                                ),
                                                                                                                                                                                                                                                              ],
                                                                                                                                                                                                                                                            ),
                                                                                                                                                                                                                                                          ),
                                                                                                                                                                                                                                                        ],
                                                                                                                                                                                                                                                      ),
                                                                                                                                                                                                                                                    ),
                                                                                                                                                                                                                                                  ),
                                                                                                                                                                                                                                                ),
                                                                                                                                                                                                                                              ),
                                                                                                                                                                                                                                            ),
                                                                                                                                                                                                                                          ),
                                                                                                                                                                                                                                        ),
                                                                                                                                                                                                                                      ),
                                                                                                                                                                                                                                    ),
                                                                                                                                                                                                                                  ),
                                                                                                                                                                                                                                ),
                                                                                                                                                                                                                              ),
                                                                                                                                                                                                                            ),
                                                                                                                                                                                                                          ),
                                                                                                                                                                                                                        ),
                                                                                                                                                                                                                      ),
                                                                                                                                                                                                                    ),
                                                                                                                                                                                                                  ),
                                                                                                                                                                                                                ),
                                                                                                                                                                                                              ),
                                                                                                                                                                                                            ),
                                                                                                                                                                                                          ),
                                                                                                                                                                                                        ),
                                                                                                                                                                                                      ),
                                                                                                                                                                                                    ),
                                                                                                                                                                                                  ),
                                                                                                                                                                                                ),
                                                                                                                                                                                              ),
                                                                                                                                                                                            ),
                                                                                                                                                                                          ),
                                                                                                                                                                                        ),
                                                                                                                                                                                      ),
                                                                                                                                                                                    ),
                                                                                                                                                                                  ),
                                                                                                                                                                                ),
                                                                                                                                                                              ),
                                                                                                                                                                            ),
                                                                                                                                                                          ),
                                                                                                                                                                        ),
                                                                                                                                                                      ),
                                                                                                                                                                    ),
                                                                                                                                                                  ),
                                                                                                                                                                ),
                                                                                                                                                              ),
                                                                                                                                                            ),
                                                                                                                                                          ),
                                                                                                                                                        ),
                                                                                                                                                      ),
                                                                                                                                                    ),
                                                                                                                                                  ),
                                                                                                                                                ),
                                                                                                                                              ),
                                                                                                                                            ),
                                                                                                                                          ),
                                                                                                                                        ),
                                                                                                                                      ),
                                                                                                                                    ),
                                                                                                                                  ),
                                                                                                                                ),
                                                                                                                              ),
                                                                                                                            ),
                                                                                                                          ),
                                                                                                                        ),
                                                                                                                      ),
                                                                                                                    ),
                                                                                                                  ),
                                                                                                                ),
                                                                                                              ),
                                                                                                            ),
                                                                                                          ),
                                                                                                        ),
                                                                                                      ),
                                                                                                    ),
                                                                                                  ),
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      const WalletFlagshipTab(),
      const AIChatTab(),
      const ComponentsScreen(),
      const NotificationsScreen(),
      ProfileScreen(
        dark: _mode == ThemeMode.dark,
        preset: _preset,
        onPresetChanged: (preset) => setState(() => _preset = preset),
        onThemeChanged: (dark) =>
            setState(() => _mode = dark ? ThemeMode.dark : ThemeMode.light),
      ),
    ];
    return SukoonApp(
      title: 'Sukoon UI',
      preset: _preset,
      island: true,
      themeMode: _mode,
      home: Scaffold(
        extendBody: true,
        body: IndexedStack(index: _tab, children: screens),
        bottomNavigationBar: SukoonGlassNavBar(
          selectedIndex: _tab,
          onTabSelected: (i) => setState(() => _tab = i),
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
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared pieces
// ---------------------------------------------------------------------------

class _Page extends StatelessWidget {
  const _Page({required this.children});
  final List<Widget> children;
  final EdgeInsets padding = const EdgeInsets.fromLTRB(20, 18, 20, 130);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(padding: padding, children: children),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, this.subtitle, this.action});
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(title, style: theme.textTheme.headlineMedium),
                  const SizedBox(width: 8),
                  const SukoonSeedDot(size: 9),
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.trailing});
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 12),
      child: Row(
        children: [
          const SukoonSeedDot(size: 7),
          const SizedBox(width: 8),
          Text(title, style: theme.textTheme.titleMedium),
          const Spacer(),
          if (trailing != null)
            Text(
              trailing!,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
        ],
      ),
    );
  }
}

class _SeedArt extends StatelessWidget {
  const _SeedArt({this.height = 210, this.child});
  final double height;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: SukoonRadius.petalLarge,
      child: Container(
        height:
            height * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.45),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF2A7D64), Color(0xFF14493C), Color(0xFF0D2E26)],
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: _SeedPainter())),
            ?child,
          ],
        ),
      ),
    );
  }
}

class _SeedPainter extends CustomPainter {
  const _SeedPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke;
    for (var i = 0; i < 5; i++) {
      paint
        ..color = Colors.white.withValues(alpha: 0.10 - i * 0.014)
        ..strokeWidth = 1.4;
      canvas.drawCircle(
        Offset(size.width * 0.16, size.height * 1.02),
        60.0 + i * 52,
        paint,
      );
    }
    canvas.drawCircle(
      Offset(size.width * 0.16, size.height * 1.02),
      13,
      Paint()..color = const Color(0xFFE4B96E),
    );
    canvas.drawCircle(
      Offset(size.width * 0.86, size.height * 0.2),
      54,
      Paint()..color = Colors.white.withValues(alpha: 0.07),
    );
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.62),
      26,
      Paint()..color = const Color(0xFFE4B96E).withValues(alpha: 0.20),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Avatar extends StatelessWidget {
  const _Avatar({this.size = 52, this.initials = 'أ ر'});
  final double size;
  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFF2A7D64), Color(0xFF14493C)],
        ),
      ),
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.34,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Home
// ---------------------------------------------------------------------------

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    this.onOpenComponents,
    this.onOpenNotifications,
  });
  final VoidCallback? onOpenComponents;
  final VoidCallback? onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _Page(
      children: [
        SukoonBloomIn(
          child: _Header(
            title: 'مساء السكون',
            subtitle: 'أهلًا بك في لغة تصميم سكون',
            action: Badge(
              label: const Text('3'),
              child: IconButton.filledTonal(
                onPressed: onOpenNotifications,
                icon: const Icon(Icons.notifications_none_rounded),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        SukoonBloomIn(
          index: 1,
          child: _SeedArt(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Text(
                      'حجر حيّ · إزهار البذرة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'واجهات هادئة\nتتنفس بهدوء',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'مبنية على Material 3 الأحدث، بزجاج سائل وحركة مميزة',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const SukoonBloomIn(
          index: 2,
          child: SukoonWidgetStack(
            height: 186,
            children: [
              SukoonMusicWidget(size: SukoonWidgetSize.medium),
              SukoonWeatherWidget(size: SukoonWidgetSize.medium),
              SukoonActivityWidget(size: SukoonWidgetSize.medium),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SukoonBloomIn(
          index: 2,
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onOpenComponents,
                  icon: const Icon(Icons.widgets_rounded),
                  label: const Text('العناصر'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('شاهد الحركة'),
                ),
              ),
            ],
          ),
        ),
        const _SectionTitle('إجراءات سريعة'),
        SukoonBloomIn(
          index: 3,
          child: Row(
            children: [
              for (final item in const [
                (Icons.account_balance_wallet_outlined, 'المحفظة'),
                (Icons.music_note_outlined, 'الموسيقى'),
                (Icons.chat_bubble_outline_rounded, 'الرسائل'),
                (Icons.settings_outlined, 'الإعدادات'),
              ]) ...[
                Expanded(
                  child: _QuickAction(icon: item.$1, label: item.$2),
                ),
                if (item.$2 != 'الإعدادات') const SizedBox(width: 12),
              ],
            ],
          ),
        ),
        const _SectionTitle('المزيد من سكون'),
        SukoonBloomIn(
          index: 3,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final item in <(IconData, String, Widget)>[
                (
                  Icons.auto_awesome_rounded,
                  'هدوء أكبر v17',
                  const V17HubScreen(),
                ),
                (
                  Icons.photo_library_rounded,
                  'خلفية من صورتك',
                  const V17PhotoBackdropScreen(),
                ),
                (
                  Icons.account_balance_rounded,
                  'بنك v2',
                  const SukoonBankingKitV17(),
                ),
                (
                  Icons.account_balance_wallet_rounded,
                  'محفظة v2',
                  const SukoonWalletKitV17(),
                ),
                (Icons.favorite_rounded, 'صحة v2', const SukoonHealthKitV17()),
                (Icons.bedtime_rounded, 'نوم هادئ', const SukoonSleepKitV17()),
                (
                  Icons.school_rounded,
                  'تعلّم v2',
                  const SukoonLearningKitV17(),
                ),
                (
                  Icons.people_rounded,
                  'اجتماعي v2',
                  const SukoonSocialKitV17(),
                ),
                (
                  Icons.palette_rounded,
                  'استوديو ثيمات v17',
                  const V17ThemeStudioScreen(),
                ),
                (
                  Icons.share_rounded,
                  'معرض الوصفات',
                  const V17RecipeGalleryScreen(),
                ),
                (
                  Icons.blur_on_rounded,
                  'انكسار الشيدر',
                  const V17RefractionScreen(),
                ),
                (Icons.spa_rounded, 'هدوء أعمق v16', const V16HubScreen()),
                (
                  Icons.eco_rounded,
                  'هوية وجزيرة تمرير',
                  const V16IdentityScreen(),
                ),
                (
                  Icons.flight_takeoff_rounded,
                  'سفر وحجز زجاجي',
                  const V16TravelScreen(),
                ),
                (
                  Icons.delivery_dining_rounded,
                  'توصيل طعام زجاجي',
                  const V16FoodScreen(),
                ),
                (
                  Icons.photo_camera_rounded,
                  'كاميرا زجاجية',
                  const V16CameraScreen(),
                ),
                (Icons.map_rounded, 'خرائط زجاجية', const V16MapsScreen()),
                (
                  Icons.tune_rounded,
                  'استوديو الجزيرة v5',
                  const V16StudioScreen(),
                ),
                (Icons.blur_on_rounded, 'زجاج أعمق v15', const V15HubScreen()),
                (
                  Icons.call_rounded,
                  'جزيرة v5',
                  const V15IslandGalleryScreen(),
                ),
                (
                  Icons.widgets_rounded,
                  'عناصر زجاجية v15',
                  const V15ComponentsScreen(),
                ),
                (
                  Icons.music_note_rounded,
                  'موسيقى زجاجية',
                  const V15MusicScreen(),
                ),
                (Icons.favorite_rounded, 'صحة زجاجية', const V15HealthScreen()),
                (
                  Icons.home_rounded,
                  'منزل ذكي زجاجي',
                  const V15HomeKitScreen(),
                ),
                (
                  Icons.account_balance_rounded,
                  'بنك زجاجي',
                  const V15BankingScreen(),
                ),
                (
                  Icons.people_rounded,
                  'اجتماعي زجاجي',
                  const V15SocialScreen(),
                ),
                (
                  Icons.school_rounded,
                  'تعلّم زجاجي',
                  const V15LearningScreen(),
                ),
                (Icons.blur_on_rounded, 'زجاج سكون v14', const V14HubScreen()),
                (Icons.auto_awesome_rounded, 'هوية v13', const V13HubScreen()),
                (
                  Icons.font_download_rounded,
                  'خطوط ومكتبات v12',
                  const V12HubScreen(),
                ),
                (
                  Icons.text_fields_rounded,
                  'استوديو الخطوط',
                  const FontsScreenV12(),
                ),
                (Icons.auto_awesome_rounded, 'فخامة v11', const V11HubScreen()),
                (
                  Icons.extension_outlined,
                  'التكاملات',
                  const IntegrationsScreenV10(),
                ),
                (
                  Icons.fingerprint_rounded,
                  'تكاملات حية',
                  const IntegrationsShowcaseV10(),
                ),
                (Icons.smart_toy_outlined, 'الوكيل', const AgentScreenV9()),
                (
                  Icons.interests_outlined,
                  'العلامات',
                  const BrandIconsScreenV9(),
                ),
                (Icons.link_rounded, 'ربط الحسابات', const ConnectScreenV9()),
                (Icons.grid_view_rounded, 'اكتشف', const MasonryScreenV9()),
                (
                  Icons.notifications_active_outlined,
                  'جزيرة الشعارات',
                  const IslandLogosScreenV9(),
                ),
                (Icons.devices_rounded, 'المنصات', const PlatformsScreen()),
                (Icons.hub_outlined, 'وحدات v7', const V7HubScreen()),
                (Icons.waves_rounded, 'الجزيرة', const IslandScreen()),
                (Icons.palette_outlined, 'الاستوديو', const StudioScreen()),
                (
                  Icons.auto_awesome_motion_outlined,
                  'الارتقاء',
                  const ElevationScreen(),
                ),
                (Icons.bolt_outlined, 'حزمة v6.2', const V62PackScreen()),
                (Icons.bar_chart_rounded, 'الرسوم', const ChartsScreen()),
                (Icons.grid_view_rounded, 'الحزم', const KitsHubScreen()),
                (Icons.search_rounded, 'الكتالوج', const CatalogScreen()),
                (Icons.music_note_outlined, 'الموسيقى', const MusicScreen()),
                (
                  Icons.chat_bubble_outline_rounded,
                  'المحادثة',
                  const ChatScreen(),
                ),
                (Icons.login_rounded, 'تسجيل الدخول', const LoginScreen()),
              ])
                ActionChip(
                  avatar: Icon(item.$1, size: 18),
                  label: Text(item.$2),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        extendBody: true,
                        appBar: AppBar(title: Text(item.$2)),
                        body: item.$3,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const _SectionTitle('هدف اليوم', trailing: '75%'),
        SukoonBloomIn(
          index: 4,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: SukoonRadius.petalSmall,
                        ),
                        child: Icon(
                          Icons.spa_outlined,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'لحظات هدوء',
                              style: theme.textTheme.titleSmall,
                            ),
                            Text(
                              'أكملت 15 من 20 دقيقة اليوم',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '15 د',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const LinearProgressIndicator(value: 0.75),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Chip(
                        avatar: const Icon(
                          Icons.local_fire_department_rounded,
                          size: 18,
                        ),
                        label: const Text('سلسلة 12 يوم'),
                        onDeleted: null,
                      ),
                      const SizedBox(width: 8),
                      const Chip(label: Text('تركيز عميق')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const _SectionTitle('قائمة اليوم', trailing: 'الكل'),
        SukoonBloomIn(
          index: 5,
          child: Card(
            child: Column(
              children: [
                ListTile(
                  leading: const _Avatar(size: 46, initials: 'س'),
                  title: const Text('جلسة تصميم مع سارة'),
                  subtitle: const Text('9:00 صباحًا · مكالمة فيديو'),
                  trailing: Icon(
                    Icons.chevron_left_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                  onTap: () {},
                ),
                const Divider(indent: 80, endIndent: 20),
                ListTile(
                  leading: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: scheme.tertiaryContainer,
                      borderRadius: SukoonRadius.petalSmall,
                    ),
                    child: Icon(
                      Icons.wb_sunny_outlined,
                      color: scheme.onTertiaryContainer,
                    ),
                  ),
                  title: const Text('نزهة وقت الغروب'),
                  subtitle: const Text('6:30 مساءً · الكورنيش'),
                  trailing: Icon(
                    Icons.chevron_left_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SukoonPressable(
      onTap: () {},
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
          child: Column(
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 26),
              const SizedBox(height: 8),
              Text(label, style: theme.textTheme.labelMedium, maxLines: 1),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Components gallery
// ---------------------------------------------------------------------------

class ComponentsScreen extends StatefulWidget {
  const ComponentsScreen({super.key});

  @override
  State<ComponentsScreen> createState() => _ComponentsScreenState();
}

class _ComponentsScreenState extends State<ComponentsScreen> {
  bool _toggle = true;
  bool _toggle2 = false;
  double _slider = 0.62;
  double _slider2 = 0.35;
  int _segment = 0;
  bool _check = true;
  int _radio = 0;
  int _rating = 4;
  final Set<String> _chips = {'هادئ'};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _Page(
      children: [
        const _Header(
          title: 'العناصر',
          subtitle: 'كل مكوّنات سكون في مكان واحد',
        ),
        const _SectionTitle('الأزرار'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton(onPressed: () {}, child: const Text('زر رئيسي')),
            FilledButton.tonal(onPressed: () {}, child: const Text('زر ناعم')),
            ElevatedButton(onPressed: () {}, child: const Text('مرتفع')),
            OutlinedButton(onPressed: () {}, child: const Text('محدّد')),
            TextButton(onPressed: () {}, child: const Text('نصي')),
            FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة'),
            ),
            const FilledButton(onPressed: null, child: Text('معطّل')),
            IconButton.filled(
              onPressed: () {},
              icon: const Icon(Icons.favorite_rounded, color: Colors.white),
            ),
            IconButton.filledTonal(
              onPressed: () {},
              icon: const Icon(Icons.share_outlined),
            ),
            IconButton.outlined(
              onPressed: () {},
              icon: const Icon(Icons.bookmark_border_rounded),
            ),
          ],
        ),
        const _SectionTitle('التوجل والسلايدر'),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('الوضع الليلي التلقائي'),
                  subtitle: const Text('يتبع إعدادات الجهاز'),
                  value: _toggle,
                  onChanged: (v) => setState(() => _toggle = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('إشعارات هادئة'),
                  subtitle: const Text('بدون اهتزاز مزعج'),
                  value: _toggle2,
                  onChanged: (v) => setState(() => _toggle2 = v),
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    Icon(
                      Icons.volume_down_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                    Expanded(
                      child: Slider(
                        value: _slider,
                        divisions: 10,
                        label: '${(_slider * 100).round()}%',
                        onChanged: (v) => setState(() => _slider = v),
                      ),
                    ),
                    Icon(Icons.volume_up_rounded, color: scheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      '${(_slider * 100).round()}%',
                      style: theme.textTheme.labelLarge,
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(
                      Icons.brightness_low_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                    Expanded(
                      child: Slider(
                        value: _slider2,
                        onChanged: (v) => setState(() => _slider2 = v),
                      ),
                    ),
                    Icon(Icons.brightness_high_rounded, color: scheme.tertiary),
                  ],
                ),
              ],
            ),
          ),
        ),
        const _SectionTitle('الاختيار'),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(
              value: 0,
              label: Text('يومي'),
              icon: Icon(Icons.today_outlined),
            ),
            ButtonSegment(value: 1, label: Text('أسبوعي')),
            ButtonSegment(value: 2, label: Text('شهري')),
          ],
          selected: {_segment},
          onSelectionChanged: (s) => setState(() => _segment = s.first),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final label in ['هادئ', 'مركّز', 'مبدع', 'نشيط', 'متوازن'])
              FilterChip(
                label: Text(label),
                selected: _chips.contains(label),
                onSelected: (sel) => setState(() {
                  sel ? _chips.add(label) : _chips.remove(label);
                }),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              CheckboxListTile(
                title: const Text('تفعيل حركة إزهار البذرة'),
                subtitle: const Text('الحركة المميزة لسكون'),
                value: _check,
                onChanged: (v) => setState(() => _check = v ?? false),
              ),
              RadioGroup<int>(
                groupValue: _radio,
                onChanged: (v) => setState(() => _radio = v ?? 0),
                child: const Column(
                  children: [
                    RadioListTile<int>(
                      title: Text('زجاج سائل للتنقّل'),
                      value: 0,
                    ),
                    RadioListTile<int>(title: Text('تنقّل حجري صلب'), value: 1),
                  ],
                ),
              ),
            ],
          ),
        ),
        const _SectionTitle('الإدخال'),
        const SearchBar(
          hintText: 'ابحث عن مكوّن…',
          leading: Icon(Icons.search_rounded),
          trailing: [Icon(Icons.mic_none_rounded)],
        ),
        const SizedBox(height: 14),
        const TextField(
          decoration: InputDecoration(
            labelText: 'البريد الإلكتروني',
            hintText: 'name@example.com',
            prefixIcon: Icon(Icons.mail_outline_rounded),
          ),
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 14),
        const TextField(
          obscureText: true,
          decoration: InputDecoration(
            labelText: 'كلمة المرور',
            prefixIcon: Icon(Icons.lock_outline_rounded),
            suffixIcon: Icon(Icons.visibility_outlined),
          ),
        ),
        const _SectionTitle('التقييم والتقدّم'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    for (var i = 1; i <= 5; i++)
                      IconButton(
                        onPressed: () => setState(() => _rating = i),
                        icon: Icon(
                          i <= _rating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: scheme.tertiary,
                          size: 30,
                        ),
                      ),
                    const Spacer(),
                    Text('$_rating من 5', style: theme.textTheme.titleSmall),
                  ],
                ),
                const SizedBox(height: 12),
                const LinearProgressIndicator(value: 0.68),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(width: 18),
                    const SukoonSeedLoader(),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Text(
                        'مؤشر التحميل البذري المميز لسكون',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const _SectionTitle('الزجاج السائل'),
        _SeedArt(
          height: 190,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'سطح زجاجي فوق المحتوى',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'ضبابية حقيقية ولمعة حافة وفيزياء هلامية',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13.5,
                  ),
                ),
                const Spacer(),
                SukoonSlideToConfirm(
                  label: 'اسحب للتأكيد',
                  confirmedLabel: 'تم التأكيد',
                  style: SukoonSlideToConfirmStyle.glass,
                  onConfirmed: () {},
                ),
              ],
            ),
          ),
        ),
        const _SectionTitle('النوافذ والتنبيهات'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.tonal(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  icon: const SukoonSeedDot(size: 12),
                  title: const Text('حوار سكون'),
                  content: const Text(
                    'زوايا بتلة وحركة إزهار هادئة، مع وضوح كامل للنص.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('إلغاء'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('تمام'),
                    ),
                  ],
                ),
              ),
              child: const Text('افتح حوارًا'),
            ),
            FilledButton.tonal(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (context) => Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'لوحة سفلية',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'تنزلق بهدوء وتتفتح كالبتلة.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('حسنًا'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              child: const Text('لوحة سفلية'),
            ),
            FilledButton.tonal(
              onPressed: () => ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('تم الحفظ بهدوء'))),
              child: const Text('تنبيه'),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Music
// ---------------------------------------------------------------------------

class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  bool _playing = true;
  double _progress = 0.42;
  bool _liked = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _Page(
      children: [
        _Header(
          title: 'الموسيقى',
          subtitle: 'قائمة هدوء المساء',
          action: IconButton.filledTonal(
            onPressed: () {},
            icon: const Icon(Icons.queue_music_rounded),
          ),
        ),
        const SizedBox(height: 22),
        SukoonBloomIn(
          child: _SeedArt(
            height: 320,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text(
                          'يُشغَّل الآن',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      SukoonGlassIconButton(
                        icon: Icon(
                          _liked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: Colors.white,
                        ),
                        onTap: () => setState(() => _liked = !_liked),
                        size: 44,
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Text(
                    'نسيم الفجر',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ليان الحكيم · ألبوم سكون',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Slider(
          value: _progress,
          onChanged: (v) => setState(() => _progress = v),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: [
              Text('1:48', style: theme.textTheme.bodySmall),
              const Spacer(),
              Text('4:12', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.shuffle_rounded),
            ),
            const SizedBox(width: 10),
            IconButton.filledTonal(
              onPressed: () {},
              iconSize: 30,
              icon: const Icon(Icons.skip_next_rounded),
            ),
            const SizedBox(width: 14),
            SukoonPressable(
              onTap: () => setState(() => _playing = !_playing),
              child: Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: SukoonRadius.petal,
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.28),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: scheme.onPrimary,
                  size: 38,
                ),
              ),
            ),
            const SizedBox(width: 14),
            IconButton.filledTonal(
              onPressed: () {},
              iconSize: 30,
              icon: const Icon(Icons.skip_previous_rounded),
            ),
            const SizedBox(width: 10),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.repeat_rounded),
            ),
          ],
        ),
        const _SectionTitle('التالي في القائمة'),
        Card(
          child: Column(
            children: [
              for (final (i, track) in const [
                ('مطر خفيف', 'فرقة الأفق · 3:45'),
                ('حجر وبحر', 'نور الدين · 4:02'),
                ('بتلة ذهبية', 'ليان الحكيم · 3:18'),
              ].indexed) ...[
                ListTile(
                  leading: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          [
                            const Color(0xFF2A7D64),
                            const Color(0xFFC98F3D),
                            const Color(0xFF5B7268),
                          ][i],
                          const Color(0xFF14493C),
                        ],
                      ),
                      borderRadius: SukoonRadius.petalSmall,
                    ),
                    child: const Icon(
                      Icons.music_note_rounded,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(track.$1),
                  subtitle: Text(track.$2),
                  trailing: Icon(
                    Icons.more_horiz_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                  onTap: () {},
                ),
                if (i < 2) const Divider(indent: 84, endIndent: 20),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Chat
// ---------------------------------------------------------------------------

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            child: Row(
              children: [
                const _Avatar(size: 50, initials: 'س'),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('سارة النجار', style: theme.textTheme.titleMedium),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF2E9E6B),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text('متصلة الآن', style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () {},
                  icon: const Icon(Icons.call_outlined),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () {},
                  icon: const Icon(Icons.videocam_outlined),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              children: const [
                _Bubble(
                  text: 'أهلًا! شفت تصميم سكون الجديد؟ شكله هادئ جدًا ومختلف عن كل حاجة.',
                  mine: false,
                  time: '9:41 ص',
                ),
                _Bubble(
                  text: 'أيوه، الزر والسلايدر والتوجل حركتهم مميزة فعلًا. والزجاج في شريط التنقّل تحفة.',
                  mine: true,
                  time: '9:43 ص',
                ),
                _Bubble(
                  text: 'أكتر حاجة عجبتني إن الخط العربي واضح والألوان مريحة للعين حتى بالليل.',
                  mine: false,
                  time: '9:44 ص',
                ),
                _Bubble(
                  text: 'هنستخدمه في التطبيق كله. المكتبة مبنية على Material 3 الأحدث فكل العناصر جاهزة.',
                  mine: true,
                  time: '9:46 ص',
                ),
                _Bubble(
                  text: 'ممتاز، ابعت لي صور من التطبيق نفسه لما تجهز النسخة.',
                  mine: false,
                  time: '9:47 ص',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 118),
            child: Row(
              children: [
                IconButton.filledTonal(
                  onPressed: () {},
                  icon: const Icon(Icons.add_rounded),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'اكتب رسالة…',
                      suffixIcon: Icon(Icons.emoji_emotions_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: SukoonRadius.petalSmall,
                  ),
                  child: Icon(Icons.send_rounded, color: scheme.onPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.mine, required this.time});
  final String text;
  final bool mine;
  final String time;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 292),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(18, 13, 18, 10),
        decoration: BoxDecoration(
          color: mine ? scheme.primary : scheme.surfaceContainerLow,
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(24),
            topEnd: const Radius.circular(24),
            bottomEnd: Radius.circular(mine ? 8 : 24),
            bottomStart: Radius.circular(mine ? 24 : 8),
          ),
          border: mine ? null : Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: mine ? scheme.onPrimary : scheme.onSurface,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: theme.textTheme.labelSmall?.copyWith(
                color: mine
                    ? scheme.onPrimary.withValues(alpha: 0.75)
                    : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Profile + settings + wallet
// ---------------------------------------------------------------------------

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.dark,
    required this.onThemeChanged,
    this.preset = SukoonPreset.sukoon,
    this.onPresetChanged,
  });
  final bool dark;
  final ValueChanged<bool> onThemeChanged;
  final SukoonPreset preset;
  final ValueChanged<SukoonPreset>? onPresetChanged;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notifications = true;
  bool _haptics = true;
  double _brightness = 0.7;
  bool _sound = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _Page(
      children: [
        const _Header(title: 'حسابي', subtitle: 'الملف الشخصي والإعدادات'),
        const SizedBox(height: 20),
        SukoonBloomIn(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const _Avatar(size: 68, initials: 'أ'),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('أحمد رضا', style: theme.textTheme.titleLarge),
                        Text(
                          'ahmed@example.com',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        Chip(
                          avatar: const Icon(
                            Icons.workspace_premium_rounded,
                            size: 18,
                          ),
                          label: const Text('عضو ذهبي'),
                          backgroundColor: scheme.tertiaryContainer,
                          side: BorderSide.none,
                        ),
                      ],
                    ),
                  ),
                  IconButton.outlined(
                    onPressed: () {},
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SukoonBloomIn(index: 1, child: const WalletCard()),
        const _SectionTitle('هوية الألوان'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ست هويات كاملة، فاتح وداكن — بدّل بضغطة',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                SukoonPresetPicker(
                  selected: widget.preset,
                  onChanged: (p) {
                    widget.onPresetChanged?.call(p);
                    SukoonIsland.success(context, 'هوية ${p.arabicLabel}');
                  },
                ),
              ],
            ),
          ),
        ),
        const _SectionTitle('الإعدادات'),
        SukoonGroupedList(
          header: 'المظهر والصوت',
          children: [
            SukoonToggleTile(
              icon: Icons.dark_mode_outlined,
              title: 'الوضع الليلي',
              subtitle: 'ألوان حجرية عميقة مريحة',
              value: widget.dark,
              onChanged: widget.onThemeChanged,
            ),
            SukoonToggleTile(
              icon: Icons.notifications_none_rounded,
              title: 'الإشعارات',
              value: _notifications,
              onChanged: (v) => setState(() => _notifications = v),
              iconColor: scheme.tertiary,
            ),
            SukoonToggleTile(
              icon: Icons.volume_up_outlined,
              title: 'أصوات الواجهة',
              subtitle: 'نغمات هادئة مصنوعة لسكون',
              value: _sound,
              onChanged: (v) {
                setState(() => _sound = v);
                SukoonSounds.instance.enabled = v;
                if (v) SukoonSounds.instance.success();
              },
            ),
            SukoonToggleTile(
              icon: Icons.vibration_rounded,
              title: 'الاهتزاز اللمسي',
              subtitle: 'نبضة خفيفة مع حركة البذرة',
              value: _haptics,
              onChanged: (v) => setState(() => _haptics = v),
            ),
            SukoonSliderTile(
              icon: Icons.brightness_6_outlined,
              title: 'سطوع الواجهة',
              value: _brightness,
              valueLabel: '${(_brightness * 100).round()}%',
              onChanged: (v) => setState(() => _brightness = v),
            ),
          ],
        ),
        const _SectionTitle('عام'),
        Card(
          child: Column(
            children: [
              for (final item in const [
                (Icons.language_rounded, 'اللغة', 'العربية'),
                (Icons.lock_outline_rounded, 'الخصوصية والأمان', ''),
                (Icons.palette_outlined, 'المظهر والألوان', 'سكون'),
                (Icons.help_outline_rounded, 'المساعدة والدعم', ''),
              ]) ...[
                ListTile(
                  leading: Icon(item.$1, color: scheme.primary),
                  title: Text(item.$2),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.$3.isNotEmpty)
                        Text(item.$3, style: theme.textTheme.bodySmall),
                      Icon(
                        Icons.chevron_left_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  onTap: () {},
                ),
                if (item.$2 != 'المساعدة والدعم')
                  const Divider(indent: 64, endIndent: 20),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.logout_rounded),
          label: const Text('تسجيل الخروج'),
          style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
        ),
      ],
    );
  }
}

class WalletCard extends StatelessWidget {
  const WalletCard({super.key});

  @override
  Widget build(BuildContext context) {
    return _SeedArt(
      height: 232,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'رصيد المحفظة',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const Spacer(),
                Icon(
                  Icons.contactless_rounded,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              '12,480 ج.م',
              style: TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                const Text(
                  '•••• 4281',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const Spacer(),
                SukoonPressable(
                  onTap: () => SukoonNotify.show(
                    context,
                    SukoonNotification(
                      id: 'charge-card-${DateTime.now().millisecondsSinceEpoch}',
                      title: 'شحن المحفظة',
                      body: 'اسحب زر التأكيد في حزمة v6.2 لإتمام الشحن',
                      icon: Icons.account_balance_wallet_rounded,
                      category: 'المحفظة',
                    ),
                  ),
                  child: SukoonGlassSurface(
                    radius: 99,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded, color: Colors.white, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'شحن',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _Page(
      children: [
        _Header(
          title: 'المحفظة',
          subtitle: 'أموالك بهدوء وأمان',
          action: IconButton.filledTonal(
            onPressed: () {},
            icon: const Icon(Icons.more_horiz_rounded),
          ),
        ),
        const SizedBox(height: 20),
        const WalletCard(),
        const SizedBox(height: 18),
        Row(
          children: [
            for (final item in const [
              (Icons.arrow_upward_rounded, 'إرسال'),
              (Icons.arrow_downward_rounded, 'استلام'),
              (Icons.qr_code_scanner_rounded, 'مسح'),
              (Icons.receipt_long_outlined, 'فواتير'),
            ]) ...[
              Expanded(
                child: _QuickAction(icon: item.$1, label: item.$2),
              ),
              if (item.$2 != 'فواتير') const SizedBox(width: 12),
            ],
          ],
        ),
        const _SectionTitle('أحدث المعاملات', trailing: 'الكل'),
        Card(
          child: Column(
            children: [
              for (final (i, tx) in const [
                (
                  'اشتراك الموسيقى',
                  'اليوم · 9:30 ص',
                  '-99 ج.م',
                  Icons.music_note_outlined,
                ),
                (
                  'تحويل من سارة',
                  'أمس · 6:15 م',
                  '+1,500 ج.م',
                  Icons.person_outline_rounded,
                ),
                (
                  'قهوة الصباح',
                  'أمس · 8:05 ص',
                  '-85 ج.م',
                  Icons.coffee_outlined,
                ),
                (
                  'شحن المحفظة',
                  'الاثنين',
                  '+5,000 ج.م',
                  Icons.account_balance_outlined,
                ),
              ].indexed) ...[
                ListTile(
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: SukoonRadius.petalSmall,
                    ),
                    child: Icon(tx.$4, color: scheme.primary),
                  ),
                  title: Text(tx.$1),
                  subtitle: Text(tx.$2),
                  trailing: Text(
                    tx.$3,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: tx.$3.startsWith('+')
                          ? scheme.primary
                          : scheme.onSurface,
                    ),
                  ),
                  onTap: () {},
                ),
                if (i < 3) const Divider(indent: 84, endIndent: 20),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Login
// ---------------------------------------------------------------------------

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _remember = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 36, 24, 40),
        children: [
          Center(
            child: Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2A7D64), Color(0xFF14493C)],
                ),
                borderRadius: SukoonRadius.petalLarge,
              ),
              child: const Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.spa_rounded, color: Colors.white, size: 44),
                  Positioned(
                    bottom: 18,
                    left: 22,
                    child: SukoonSeedDot(size: 10),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'أهلًا بعودتك',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'سجّل دخولك لتكمل بهدوء',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 36),
          const TextField(
            decoration: InputDecoration(
              labelText: 'البريد الإلكتروني',
              hintText: 'name@example.com',
              prefixIcon: Icon(Icons.mail_outline_rounded),
            ),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          const TextField(
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'كلمة المرور',
              prefixIcon: Icon(Icons.lock_outline_rounded),
              suffixIcon: Icon(Icons.visibility_outlined),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Checkbox(
                value: _remember,
                onChanged: (v) => setState(() => _remember = v ?? false),
              ),
              Text('تذكّرني', style: theme.textTheme.bodyMedium),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: const Text('نسيت كلمة المرور؟'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {},
              child: const Text('تسجيل الدخول'),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.fingerprint_rounded),
              label: const Text('الدخول بالبصمة'),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text('أو', style: theme.textTheme.bodySmall),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('ليس لديك حساب؟ ', style: theme.textTheme.bodyMedium),
              TextButton(onPressed: () {}, child: const Text('أنشئ حسابًا')),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sukoon Island + effects + Lottie showcase (v3)
// ---------------------------------------------------------------------------

class IslandScreen extends StatefulWidget {
  const IslandScreen({super.key});

  @override
  State<IslandScreen> createState() => _IslandScreenState();
}

class _IslandScreenState extends State<IslandScreen> {
  final SukoonLottieController _heart = SukoonLottieController();
  double _download = 0.35;

  Widget _presetButton(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return SukoonPressable(
      magnetic: true,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: ShapeDecoration(
          color: Theme.of(context).colorScheme.surfaceBright,
          shape: SukoonPetalBorder(
            radius: 20,
            seedRadius: 9,
            side: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 19, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(label, style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _Page(
      children: [
        const _Header(
          title: 'جزيرة سكون',
          subtitle: 'إشعارات حية تتحول بحركة نابضة',
        ),
        const SizedBox(height: 18),
        SukoonBloomIn(
          child: SukoonGradientMesh(
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: ShapeDecoration(
                shape: SukoonPetalBorder(
                  radius: 32,
                  seedRadius: 14,
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const SukoonSeedDot(),
                      const SizedBox(width: 8),
                      Text('جرّب الجزيرة', style: theme.textTheme.titleLarge),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'اضغط أي زر، ثم المس الجزيرة لتوسيعها، واسحبها لأعلى لإخفائها.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _presetButton(
                        context,
                        Icons.call_rounded,
                        'مكالمة واردة',
                        () => SukoonIsland.incomingCall(
                          context,
                          caller: 'سارة أحمد',
                        ),
                      ),
                      _presetButton(
                        context,
                        Icons.music_note_rounded,
                        'الموسيقى',
                        () => SukoonIsland.music(
                          context,
                          title: 'ليلة هادئة',
                          artist: 'سارة',
                        ),
                      ),
                      _presetButton(
                        context,
                        Icons.timer_rounded,
                        'مؤقّت',
                        () => SukoonIsland.timer(
                          context,
                          duration: const Duration(minutes: 5),
                        ),
                      ),
                      _presetButton(
                        context,
                        Icons.chat_bubble_rounded,
                        'رسالة',
                        () => SukoonIsland.message(
                          context,
                          sender: 'ليان',
                          preview: 'التصميم الجديد خرافي! شفت الجزيرة؟',
                        ),
                      ),
                      _presetButton(
                        context,
                        Icons.check_circle_rounded,
                        'نجاح',
                        () => SukoonIsland.success(context, 'تم الحفظ بنجاح'),
                      ),
                      _presetButton(
                        context,
                        Icons.bolt_rounded,
                        'شحن',
                        () => SukoonIsland.charging(context, percent: 82),
                      ),
                      _presetButton(
                        context,
                        Icons.download_rounded,
                        'تنزيل',
                        () {
                          setState(
                            () => _download = (_download + 0.2).clamp(0, 1),
                          );
                          SukoonIsland.download(
                            context,
                            fileName: 'sukoon-ui-v3.zip',
                            progress: _download,
                          );
                        },
                      ),
                      _presetButton(
                        context,
                        Icons.turn_right_rounded,
                        'ملاحة',
                        () => SukoonIsland.navigation(
                          context,
                          instruction: 'انعطف يمينًا نحو شارع النيل',
                          distance: '200 م',
                        ),
                      ),
                      _presetButton(
                        context,
                        Icons.mic_rounded,
                        'تسجيل',
                        () => SukoonIsland.recording(context),
                      ),
                      _presetButton(
                        context,
                        Icons.lock_open_rounded,
                        'فتح القفل',
                        () => SukoonIsland.unlock(context),
                      ),
                      _presetButton(
                        context,
                        Icons.ios_share_rounded,
                        'مشاركة',
                        () => SukoonIsland.share(
                          context,
                          from: 'عمر',
                          item: 'ملف التصميم الجديد',
                        ),
                      ),
                      _presetButton(
                        context,
                        Icons.notifications_off_rounded,
                        'الصامت',
                        () => SukoonIsland.silentMode(context, on: true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const _SectionTitle('التأثيرات'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: () {
                SukoonConfetti.burst(context);
                SukoonIsland.success(context, 'أحسنت! اكتمل الهدف');
              },
              icon: const Icon(Icons.celebration_rounded),
              label: const Text('احتفال البذور'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => SukoonToast.success(context, 'تم إرسال الإشعار'),
              icon: const Icon(Icons.notifications_active_rounded),
              label: const Text('تنبيه'),
            ),
            OutlinedButton.icon(
              onPressed: () => SukoonDialogs.confirm(
                context,
                title: 'حذف العنصر؟',
                message: 'لا يمكن التراجع عن هذا الإجراء.',
              ),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('حوار تأكيد'),
            ),
            OutlinedButton.icon(
              onPressed: () => SukoonActionSheet.show(
                context,
                title: 'خيارات سريعة',
                actions: [
                  SukoonMenuAction(
                    icon: Icons.share_rounded,
                    label: 'مشاركة',
                    onTap: () {},
                  ),
                  SukoonMenuAction(
                    icon: Icons.bookmark_rounded,
                    label: 'حفظ',
                    onTap: () {},
                  ),
                  SukoonMenuAction(
                    icon: Icons.delete_rounded,
                    label: 'حذف',
                    destructive: true,
                    onTap: () {},
                  ),
                ],
              ),
              icon: const Icon(Icons.more_horiz_rounded),
              label: const Text('ورقة إجراءات'),
            ),
          ],
        ),
        const _SectionTitle('أنيميشن Lottie'),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    const SukoonSuccessAnimation(size: 92),
                    Text('نجاح', style: theme.textTheme.labelMedium),
                  ],
                ),
                Column(
                  children: [
                    SukoonPressable(
                      onTap: () => _heart.play(),
                      child: SukoonHeartBurst(size: 92, controller: _heart),
                    ),
                    Text('اضغط القلب', style: theme.textTheme.labelMedium),
                  ],
                ),
                Column(
                  children: [
                    const SukoonLoadingAnimation(size: 92),
                    Text('تحميل', style: theme.textTheme.labelMedium),
                  ],
                ),
              ],
            ),
          ),
        ),
        const _SectionTitle('مكونات جديدة'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SukoonSearchWithCancel(),
                const SizedBox(height: 18),
                const SukoonOtpInput(length: 4),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const SukoonRatingStars(value: 4),
                    const Spacer(),
                    SukoonStepper(value: 3, onChanged: (_) {}),
                  ],
                ),
                const SizedBox(height: 18),
                SukoonWeekCalendarStrip(
                  selected: DateTime.now(),
                  onChanged: (_) {},
                ),
                const SizedBox(height: 18),
                const SukoonAvatarStack(
                  names: ['سارة', 'عمر', 'ليان', 'يوسف', 'نور', 'كريم'],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: SukoonStatCard(
                label: 'خطوات اليوم',
                value: 8432,
                delta: '+12%',
                icon: Icons.directions_walk_rounded,
                sparkline: const [2, 4, 3, 6, 5, 8, 7, 10],
              ),
            ),
            const SizedBox(width: 14),
            const SukoonProgressRing(value: 0.75, size: 104),
          ],
        ),
        const SizedBox(height: 16),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: SukoonTimeline(
              items: [
                (title: 'تم إنشاء الحساب', subtitle: 'قبل يومين', done: true),
                (title: 'تأكيد البريد', subtitle: 'أمس', done: true),
                (
                  title: 'إكمال الملف الشخصي',
                  subtitle: 'الخطوة الحالية',
                  done: false,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
