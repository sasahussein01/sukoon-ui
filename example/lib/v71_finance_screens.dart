import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v71 demo — dark finance: calm matte deep olive/ink,
// one lime-sage accent, gold micro-seed. Data is simulated demo
// data (SukoonFinanceSamples), labeled as such in the hub.

/// 545 — finance home: safe-to-spend hero, balance, upcoming, owed.
class V71FinanceHomeScreen extends StatelessWidget {
  const V71FinanceHomeScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonFinanceApp();
}

/// 546 — owed ledger + subscriptions with real brand logos.
class V71FinanceOwedSubsScreen extends StatelessWidget {
  const V71FinanceOwedSubsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const th = SukoonFinanceTheme.deep;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: ColoredBox(color: th.background)),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'بينك وبين الناس',
                  style: TextStyle(
                    fontFamily: 'SukoonArabic',
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: th.ink,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'مين ليه ومين عليه، من غير لف ودوران.',
                  style: TextStyle(
                    fontFamily: 'SukoonArabic',
                    fontSize: 14,
                    color: th.faint,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 26),
                const SukoonOwedLedger(
                  entries: SukoonFinanceSamples.owed,
                  title: null,
                ),
                const SizedBox(height: 34),
                const SukoonSubscriptionsLedger(
                  items: SukoonFinanceSamples.subscriptions,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 547 — activity ledger: segmented filter, month nav, day groups.
class V71FinanceActivityScreen extends StatelessWidget {
  const V71FinanceActivityScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonFinanceApp(initialTab: 1);
}

/// 548 — insights: painted chart + arc gauge + subscriptions.
class V71FinanceInsightsScreen extends StatelessWidget {
  const V71FinanceInsightsScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonFinanceApp(initialTab: 2);
}

/// 549 — keypad-first add spend, preset amount.
class V71FinanceKeypadScreen extends StatelessWidget {
  const V71FinanceKeypadScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const th = SukoonFinanceTheme.deep;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: ColoredBox(color: th.background)),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مصروف جديد',
                  style: TextStyle(
                    fontFamily: 'SukoonArabic',
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: th.ink,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 26),
                const SukoonKeypadComposer(initialAmount: '250'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 550 — wallet home: locked shell, vivid sage band, ledger.
/// Wrapped in SukoonCompositionGuard exactly like the template teaches.
class V71WalletHomeScreen extends StatelessWidget {
  const V71WalletHomeScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonCompositionGuard(
    child: SukoonWalletShell(userName: 'أحمد سامي'),
  );
}

/// 551 — pay sheet over blurred wallet, real QR + barcode.
class V71PaySheetScreen extends StatelessWidget {
  const V71PaySheetScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: SukoonWalletShell(userName: 'أحمد سامي')),
        Positioned.fill(
          child: SukoonBlurredDialogBackdrop(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                child: SukoonWalletPaySheet(
                  merchantName: 'أمازون مصر',
                  amount: 1250,
                  brand: SukoonBrand.amazon,
                  qrPayload: 'sukoon-pay:amazon-eg:1250.00:EGP:demo',
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
