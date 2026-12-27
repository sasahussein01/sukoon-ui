// Sukoon Hero Flow template (v71) — copy, rename, change the words.
// Full journey, one hue world: animated hero home -> ledger detail
// -> confirm sheet -> success island, with loading/empty/error/
// offline states. Read skills/sukoon-composition/SKILL.md before
// changing the layout; pass SukoonCompositionAuditV2 + gate <=5/30.
// ref: v71.0.0
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const HeroFlowApp());

class HeroFlowApp extends StatelessWidget {
  const HeroFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      home: Scaffold(
        // One-liner complete flow. Swap for SukoonFinanceFlowApp /
        // SukoonHealthFlowApp / SukoonTravelFlowApp, or build your
        // own domain with SukoonHeroFlowApp(config: SukoonHeroFlowConfig(
        //   world: SukoonHueWorld.sand, appName: 'اسم تطبيقك', ...))
        // — see SukoonFlowPresets for full config examples.
        body: SukoonParcelFlowApp(),
      ),
    );
  }
}
