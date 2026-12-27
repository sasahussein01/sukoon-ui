import 'package:sukoon_ui/sukoon_ui.dart';

import 'v71_finance_screens.dart';
import 'v71_intelligence_screens.dart';

// Sukoon UI v71 demo — living composition: animated hero scene,
// complete multi-step flows (home -> ledger -> confirm sheet ->
// island success), real states, dialog v2 with search/detents/
// multi-select. Data is simulated demo data, labeled in the hub.

class V71ParcelFlowScreen extends StatelessWidget {
  const V71ParcelFlowScreen({super.key, this.animationProgress});
  final double? animationProgress;
  @override
  Widget build(BuildContext context) =>
      SukoonParcelFlowApp(animationProgress: animationProgress);
}

class V71FinanceFlowScreen extends StatelessWidget {
  const V71FinanceFlowScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonFinanceFlowApp();
}

class V71ParcelDetailScreen extends StatelessWidget {
  const V71ParcelDetailScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const SukoonParcelFlowApp(initialStep: SukoonFlowStep.detail);
}

class V71ParcelConfirmScreen extends StatelessWidget {
  const V71ParcelConfirmScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const SukoonParcelFlowApp(initialStep: SukoonFlowStep.confirm);
}

class V71SuccessIslandScreen extends StatelessWidget {
  const V71SuccessIslandScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const SukoonParcelFlowApp(initialStep: SukoonFlowStep.success);
}

/// Travel dark hero v2 frozen mid-animation (arc half-drawn,
/// seed parcel traveling, pulse rings breathing).
class V71TravelDarkScreen extends StatelessWidget {
  const V71TravelDarkScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const SukoonTravelFlowApp(animationProgress: 0.55);
}

/// Health states: loading / empty / error / offline in clay world.
class V71HealthStatesScreen extends StatefulWidget {
  const V71HealthStatesScreen({super.key});
  @override
  State<V71HealthStatesScreen> createState() => _V71HealthStatesScreenState();
}

class _V71HealthStatesScreenState extends State<V71HealthStatesScreen> {
  SukoonFlowState _state = SukoonFlowState.loading;

  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.clay;
    const tabs = <(SukoonFlowState, String)>[
      (SukoonFlowState.loading, 'تحميل'),
      (SukoonFlowState.empty, 'فراغ'),
      (SukoonFlowState.error, 'خطأ'),
      (SukoonFlowState.offline, 'غير متصل'),
    ];
    return ColoredBox(
      color: w.background,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Row(
                children: [
                  for (final (state, label) in tabs)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: Material(
                        color: _state == state ? w.primary : w.surface,
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () => setState(() => _state = state),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            child: Text(label,
                                style: TextStyle(
                                    fontFamily: 'SukoonArabic',
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color:
                                        _state == state ? w.onPrimary : w.ink)),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: SukoonHealthFlowApp(
                key: ValueKey(_state),
                state: _state,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _workspaceItemsV71 = <SukoonWorkspaceItem>[
  SukoonWorkspaceItem(
      brand: SukoonBrand.google, name: 'مساحة العمل', subtitle: 'workspace.example'),
  SukoonWorkspaceItem(
      brand: SukoonBrand.github, name: 'مشاريع الكود', subtitle: 'github.example'),
  SukoonWorkspaceItem(
      brand: SukoonBrand.figma, name: 'تصاميم الفريق', subtitle: 'figma.example'),
  SukoonWorkspaceItem(
      brand: SukoonBrand.flutter, name: 'تصاميم الواجهات', subtitle: 'flutter.example'),
  SukoonWorkspaceItem(
      brand: SukoonBrand.telegram, name: 'قناة الإعلانات', subtitle: 'telegram.example'),
  SukoonWorkspaceItem(
      brand: SukoonBrand.spotify, name: 'قوائم التركيز', subtitle: 'spotify.example'),
  SukoonWorkspaceItem(
      brand: SukoonBrand.firebase, name: 'بيانات التطبيق', subtitle: 'firebase.example'),
];

/// Dialog v2 with a preset search query filtering to design spaces.
class V71DialogSearchScreen extends StatelessWidget {
  const V71DialogSearchScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
            child: SukoonParcelFlowApp(animationProgress: 1)),
        Positioned.fill(
          child: SukoonBlurredDialogBackdrop(
            child: SukoonLogoSheetDialogV2(
              world: SukoonHueWorld.sand,
              title: 'مساحاتك',
              subtitle: 'دوّر وبدّل بين مساحات العمل',
              items: _workspaceItemsV71,
              initialQuery: 'تصاميم',
              initialDetent: 0,
            ),
          ),
        ),
      ],
    );
  }
}

/// Dialog v2 mid-drag between detents, multi-select with check seeds.
class V71DialogMidDragScreen extends StatelessWidget {
  const V71DialogMidDragScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
            child: SukoonTravelFlowApp(animationProgress: 1)),
        Positioned.fill(
          child: SukoonBlurredDialogBackdrop(
            child: SukoonLogoSheetDialogV2(
              world: SukoonHueWorld.nightSage,
              title: 'مساحاتك',
              subtitle: 'اسحب · اختر أكتر من مساحة',
              items: _workspaceItemsV71,
              multiSelect: true,
              initialSelected: const {0, 2, 5},
              initialDetent: 1,
              dragOffset: 160,
              page: 1,
            ),
          ),
        ),
      ],
    );
  }
}

class V71HubScreen extends StatelessWidget {
  const V71HubScreen({super.key, required this.onOpenV70});
  final VoidCallback onOpenV70;

  @override
  Widget build(BuildContext context) {
    void open(Widget s) => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(extendBody: true, body: s),
          ),
        );
    const items = <(String, String, Widget)>[
      ('تدفق شحنة كامل', 'بطل متحرّك ← دفتر ← تأكيد ← جزيرة نجاح',
          V71ParcelFlowScreen()),
      ('تدفق تحويل', 'عالم مريمية · دفتر مبالغ تحريري', V71FinanceFlowScreen()),
      ('مالية داكنة هادية',
          'آمن للصرف · دفتر مستحقات · نظرة · لوحة مفاتيح — بيانات تجريبية',
          V71FinanceHomeScreen()),
      ('مستحقات واشتراكات', 'ليك وعليك بشعارات حقيقية وإجمالي الشهر',
          V71FinanceOwedSubsScreen()),
      ('حركة الفلوس', 'الكل ودخل وصرف · مجمّعة بالأيام',
          V71FinanceActivityScreen()),
      ('نظرة وخطة ادخار', 'مخطط مرسوم وقوس خطة ببذرة ذهبية',
          V71FinanceInsightsScreen()),
      ('إضافة مصروف', 'لوحة مفاتيح أولًا · زر إضافة طويل واحد',
          V71FinanceKeypadScreen()),
      ('محفظة مقفولة التصميم',
          'رصيد ضخم · شريط حماية مريمي · دفتر حركة — بيانات فقط',
          V71WalletHomeScreen()),
      ('شيت دفع QR', 'شعار تاجر حقيقي ورمز QR فعلي فوق تمويه',
          V71PaySheetScreen()),
      ('حالات عافية', 'تحميل وفراغ وخطأ وغير متصل بنفس العالم اللوني',
          V71HealthStatesScreen()),
      ('رحلة ليلية متحرّكة', 'قوس بيتترسم وبذرة مسافرة · منتصف الحركة',
          V71TravelDarkScreen()),
      ('حوار بحث', 'بحث يفلتر المساحات فوق خلفية مموّهة', V71DialogSearchScreen()),
      ('حوار سحب واختيار متعدد', 'ثلاث محطات سحب · بذور تأكيد ذهبية',
          V71DialogMidDragScreen()),
      ('جزيرة النجاح', 'بذرة تطير من زر التأكيد للجزيرة السوداء',
          V71SuccessIslandScreen()),
      ('رفوف موسيقى داكنة', 'ذكاء تصميم: رفوف ودوك عائم وإيقاع مقفول',
          V71MusicDarkScreen()),
      ('شفافية وكيل', 'ملخص تفكير وشجرة أدوات وأشرطة فروق بمريمية',
          V71AgentTransparencyScreen()),
      ('موسيقى فاتحة وحارس', 'شارة درجة سلوب في وضع التطوير',
          V71MusicLightGuardScreen()),
    ];
    return Material(
      color: SukoonHueWorld.sage.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: [
            const Text('تنسيق حيّ',
                style: TextStyle(
                    fontFamily: 'SukoonArabic',
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1C241B),
                    height: 1.3)),
            const SizedBox(height: 6),
            const Text(
                'المشهد بيتحرك، والتدفق بيكمل لحد جزيرة النجاح، والحوار بيبحث وبيتسحب وبيختار. البيانات المعروضة تجريبية للمحاكاة.',
                style: TextStyle(
                    fontFamily: 'SukoonArabic',
                    fontSize: 14.5,
                    color: Color(0xFF5F6B5C),
                    height: 1.7)),
            const SizedBox(height: 18),
            for (final (title, sub, screen) in items)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(title,
                    style: const TextStyle(
                        fontFamily: 'SukoonArabic',
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1C241B))),
                subtitle: Text(sub,
                    style: const TextStyle(
                        fontFamily: 'SukoonArabic',
                        fontSize: 13,
                        color: Color(0xFF5F6B5C),
                        height: 1.6)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => open(screen),
              ),
            const Divider(height: 36),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('تنسيق بلا سلوب v70',
                  style: TextStyle(
                      fontFamily: 'SukoonArabic',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1C241B))),
              subtitle: const Text('الأرشيف السابق',
                  style: TextStyle(
                      fontFamily: 'SukoonArabic',
                      fontSize: 13,
                      color: Color(0xFF5F6B5C))),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: onOpenV70,
            ),
          ],
        ),
      ),
    );
  }
}
