// Sukoon UI v6.2 — Wallet starter app (single file).
// v14 Glass Island: default identity is calm frosted matte glass over a
// sage/ivory wash + black island + glass dock (docs/IDENTITY_V3.md).
// Prefer SukoonGlassSurface/Button/Toggle/Slider/Input/Chip/Dock and
// SukoonIslandV4 (compact/expanded/split); presets: ivory/sage/
// onyx-olive/midnight glass. No glow, no aurora, no neon.
//
// Copy this file to `lib/main.dart` of a Flutter app that depends on
// sukoon_ui (see AI_AGENT_GUIDE.md §2), then `flutter run`.
//
// The flagship [SukoonWalletScreen] is a complete simulated wallet:
// animated balance, currency switcher (USD/EGP/SAR/EUR), assets with
// sparklines, send/convert/add sheets, rewards, and Island integration.
// All data is simulated — wire your own balances via its parameters and
// replace the sheet flows with your backend calls for production.
//
// One import only; never add package:flutter/material.dart beside it.
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const WalletStarterApp());

class WalletStarterApp extends StatefulWidget {
  const WalletStarterApp({super.key});

  @override
  State<WalletStarterApp> createState() => _WalletStarterAppState();
}

class _WalletStarterAppState extends State<WalletStarterApp> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: 'محفظة سكون',
      // Onyx Olive: the premium dark-fintech preset built for money apps.
      preset: SukoonPreset.onyxOlive,
      themeMode: ThemeMode.dark,
      locale: const Locale('ar'),
      island: true, // price alerts / transfer progress live here
      home: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: _tab,
          children: const <Widget>[
            // 1) The complete wallet. Pass your own data like:
            //    SukoonWalletScreen(balanceUsd: 1250.5, assets: [...],
            //      transactions: [...], initialCurrency: SukoonCurrency.egp)
            SukoonWalletScreen(),
            // 2) Charts + slide-to-confirm charge flow (new in v6.2).
            _InsightsScreen(),
            // 3) Pay sheet + wallet passes.
            _PayScreen(),
          ],
        ),
        bottomNavigationBar: SukoonGlassNavBar(
          selectedIndex: _tab,
          onTabSelected: (int i) => setState(() => _tab = i),
          tabs: const <GlassTab>[
            GlassTab(
              icon: Icon(Icons.account_balance_wallet_outlined),
              activeIcon: Icon(Icons.account_balance_wallet_rounded),
              label: 'المحفظة',
            ),
            GlassTab(
              icon: Icon(Icons.insights_outlined),
              activeIcon: Icon(Icons.insights_rounded),
              label: 'تحليلات',
            ),
            GlassTab(
              icon: Icon(Icons.contactless_outlined),
              activeIcon: Icon(Icons.contactless_rounded),
              label: 'الدفع',
            ),
          ],
        ),
      ),
    );
  }
}

class _InsightsScreen extends StatefulWidget {
  const _InsightsScreen();

  @override
  State<_InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<_InsightsScreen> {
  final SukoonSlideToConfirmController _charge =
      SukoonSlideToConfirmController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تحليلات')),
      body: ListView(
        padding: const EdgeInsets.all(SukoonSpacing.page),
        children: <Widget>[
          const SukoonStatCard(
            label: 'إجمالي الإنفاق هذا الشهر',
            value: 4250,
            suffix: ' ج.م',
            delta: '+٨٪',
            icon: Icons.trending_up_rounded,
            sparkline: <double>[12, 18, 15, 22, 19, 26, 24],
          ),
          const SizedBox(height: SukoonSpacing.lg),
          const SukoonSectionHeader(title: 'الإنفاق الأسبوعي'),
          const SukoonBarChart(
            bars: <SukoonBarData>[
              SukoonBarData(value: 30, label: 'طعام'),
              SukoonBarData(value: 52, label: 'نقل'),
              SukoonBarData(value: 24, label: 'ترفيه'),
              SukoonBarData(value: 68, label: 'سكن'),
              SukoonBarData(value: 40, label: 'صحة'),
            ],
          ),
          const SizedBox(height: SukoonSpacing.lg),
          const SukoonSectionHeader(title: 'توزيع المحفظة'),
          const SukoonDonutChart(
            centerLabel: 'الأصول',
            centerValue: '٣',
            segments: <SukoonDonutSegment>[
              SukoonDonutSegment(value: 46, label: 'نقدي'),
              SukoonDonutSegment(value: 38, label: 'أصول رقمية'),
              SukoonDonutSegment(value: 16, label: 'مكافآت'),
            ],
          ),
          const SizedBox(height: SukoonSpacing.xl),
          // v6.2: real drag thumb, RTL-aware (starts right, drag left),
          // springs back below the threshold, confirms exactly once.
          SukoonSlideToConfirm(
            controller: _charge,
            label: 'اسحب للشحن ٥٠٠ ج.م',
            confirmedLabel: 'تم الشحن',
            style: SukoonSlideToConfirmStyle.matte, // or .glass
            onConfirmed: () {
              SukoonIsland.success(context, 'تم شحن المحفظة');
              SukoonConfettiShapes.celebration(context);
              // Re-arm after your async charge finishes/fails:
              Future<void>.delayed(
                const Duration(seconds: 2),
                _charge.reset,
              );
            },
          ),
          const SizedBox(height: SukoonSpacing.md),
          OutlinedButton(
            onPressed: () =>
                SukoonWalletIsland.priceAlert(context, 'SKN', 0.064),
            child: const Text('جرّب تنبيه سعر عبر الجزيرة'),
          ),
        ],
      ),
    );
  }
}

class _PayScreen extends StatelessWidget {
  const _PayScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الدفع والبطاقات')),
      body: ListView(
        padding: const EdgeInsets.all(SukoonSpacing.page),
        children: <Widget>[
          // Face-confirm pay sheet (simulated verification).
          SukoonPaySheet(
            amount: 84.50,
            currency: 'ج.م',
            merchant: 'مقهى السكون',
            onSuccess: () => SukoonToast.success(context, 'تم الدفع'),
          ),
          const SizedBox(height: SukoonSpacing.xl),
          const SukoonSectionHeader(title: 'بطاقاتي'),
          const SukoonPassStack(
            passes: <SukoonWalletPass>[
              SukoonWalletPass(
                kind: SukoonPassKind.boarding,
                title: 'رحلة القاهرة ← دبي',
                subtitle: 'بوابة ٤ · مقعد 12A',
                holder: 'مصطفى',
                fields: <SukoonPassField>[
                  SukoonPassField(label: 'الرحلة', value: 'SK 204'),
                  SukoonPassField(label: 'الإقلاع', value: '٠٩:٣٠'),
                ],
              ),
              SukoonWalletPass(kind: SukoonPassKind.ticket, title: 'حفل النور'),
              SukoonWalletPass(
                kind: SukoonPassKind.loyalty,
                title: 'نقاط سكون',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
