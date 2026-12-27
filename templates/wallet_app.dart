// Sukoon Wallet template (v71) — DUMB-AGENT PROOF.
//
// Copy this file, change ONLY the data below (name, balance, words,
// entries, callbacks). Do NOT change layout, spacing, colors or
// type: SukoonWalletShell locks the composition (one hero balance,
// 4 action tiles, vivid sage shield band, activity ledger) so a
// data-only edit cannot produce slop. SukoonCompositionGuard audits
// the live tree in debug and fails loudly if composition rules are
// broken. Read skills/sukoon-composition/SKILL.md →
// "Dumb-agent proof" before touching anything else.
// (The older simulated SukoonWalletScreen kit still exists in the
// library; this template is the locked-composition path.)
// ref: v71.0.0
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const WalletApp());

class WalletApp extends StatelessWidget {
  const WalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(
        extendBody: true,
        body: Builder(
          builder: (context) => SukoonCompositionGuard(
            child: SukoonWalletShell(
              // ── DATA ONLY below this line ──────────────────
              userName: 'أحمد سامي',
              greeting: 'مساء الخير',
              balance: 46380,
              currency: 'جنيه',
              alertTitle: 'حسابك محتاج حماية أقوى',
              alertBody: 'فعّل التحقق بخطوتين وخلي فلوسك في أمان.',
              entries: SukoonFinanceSamples.activity,
              onAction: (action) {
                if (action == SukoonWalletAction.pay) {
                  showSukoonWalletPaySheet(
                    context,
                    merchantName: 'أمازون مصر',
                    amount: 1250,
                    brand: SukoonBrand.amazon,
                    qrPayload: 'your-real-payment-payload',
                  );
                }
                // Wire receive/send/swap to your backend here.
              },
              onShield: () {
                // Open your security settings here.
              },
            ),
          ),
        ),
      ),
    );
  }
}
