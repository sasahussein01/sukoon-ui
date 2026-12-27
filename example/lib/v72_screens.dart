import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v72 demo — edge-to-edge transparent system bars +
// calm motion v2. STOP — Simulated bars are SCREENSHOT-ONLY
// (--dart-define=SUKOON_SIMULATE_SYSTEM_BARS=true in golden tests):
// in the real app the phone draws its own bars and a drawn copy
// duplicates them (user-reported v72 bug, fixed v72.1/v73).
// On a real phone these screens run behind the actual transparent
// status/navigation bars. Demo data simulated.

const _dockItems = <SukoonEdgeDockItem>[
  SukoonEdgeDockItem(icon: Icons.home_rounded, label: 'الرئيسية'),
  SukoonEdgeDockItem(icon: Icons.account_balance_wallet_rounded, label: 'محفظتي'),
  SukoonEdgeDockItem(icon: Icons.notifications_rounded, label: 'التنبيهات'),
  SukoonEdgeDockItem(icon: Icons.person_rounded, label: 'حسابي'),
];

TextStyle _t(double size, Color c, {FontWeight w = FontWeight.w700}) =>
    TextStyle(
      fontFamily: 'SukoonArabic',
      fontSize: size,
      fontWeight: w,
      color: c,
      height: 1.45,
    );

/// Home content that flows behind the bars: hero tint reaches the
/// very top edge, rows scroll under the status icons, dock floats.
class _EdgeHome extends StatelessWidget {
  const _EdgeHome({required this.world, this.dockIndex = 0, this.morph});
  final SukoonHueWorld world;
  final int dockIndex;
  final double? morph;

  @override
  Widget build(BuildContext context) {
    return SukoonEdgeScaffold(
      world: world,
      dock: SukoonEdgeDock(
        items: _dockItems,
        selectedIndex: dockIndex,
        onSelected: (_) {},
        world: world,
        morphProgress: morph,
        previousIndex: morph == null ? null : 0,
        bottomInsetOverride: 30,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: world.tint,
            padding: const EdgeInsets.fromLTRB(22, 74, 22, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('مساء الخير، أحمد', style: _t(15, world.muted)),
                const SizedBox(height: 8),
                Text('شحنتك وصلت\nلمركز التوزيع', style: _t(31, world.ink, w: FontWeight.w800)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: world.primary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text('تصل بكرة قبل ٢ ظهرًا',
                          style: _t(12.5, world.onPrimary, w: FontWeight.w800)),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                          color: world.seed, shape: BoxShape.circle),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 130),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('آخر الحركات', style: _t(19, world.ink, w: FontWeight.w800)),
                const SizedBox(height: 6),
                for (final (title, sub, value) in const [
                  ('خرجت من المخزن', 'النهاردة ٩:١٥ صباحًا', 'تم'),
                  ('وصلت مركز التوزيع', 'النهاردة ١٢:٤٠ ظهرًا', 'تم'),
                  ('في الطريق إليك', 'بكرة صباحًا', 'قريبًا'),
                  ('التسليم عند الباب', 'بكرة قبل ٢ ظهرًا', 'قريبًا'),
                ]) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: _t(16, world.ink)),
                              Text(sub, style: _t(13, world.muted)),
                            ],
                          ),
                        ),
                        Text(value, style: _t(13.5, world.primary, w: FontWeight.w800)),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: world.tintDeep),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 557 — light home, transparent bars, island merged in status area.
class V72EdgeHomeScreen extends StatelessWidget {
  const V72EdgeHomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return SukoonSimulatedSystemBars(
      islandLabel: 'الشحنة في الطريق',
      child: _EdgeHome(world: SukoonHueWorld.sand),
    );
  }
}

/// 558 — dark finance, white icons over matte deep surface.
class V72EdgeFinanceScreen extends StatelessWidget {
  const V72EdgeFinanceScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.nightSage;
    return SukoonSimulatedSystemBars(
      dark: true,
      navMode: SukoonNavMode.threeButton,
      child: SukoonEdgeScaffold(
        world: w,
        dock: SukoonEdgeDock(
          items: _dockItems,
          selectedIndex: 1,
          onSelected: (_) {},
          world: w,
          bottomInsetOverride: 44,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(22, 76, 22, 140),
          children: [
            Text('رصيدك الكلي', style: _t(15, w.muted)),
            const SizedBox(height: 6),
            Text('٤٨٬٢٥٠ ج.م', style: _t(44, w.ink, w: FontWeight.w800)),
            const SizedBox(height: 10),
            Text('آمن للصرف هذا الأسبوع ٦٬٤٠٠ ج.م',
                style: _t(14.5, w.primary, w: FontWeight.w800)),
            const SizedBox(height: 30),
            Text('حركة اليوم', style: _t(19, w.ink, w: FontWeight.w800)),
            for (final (title, sub, value) in const [
              ('راتب شهري', 'تحويل وارد', '+٣٢٬٠٠٠'),
              ('سوبر ماركت', 'بطاقة · ١:٢٠ ظهرًا', '−٨٤٠'),
              ('اشتراك موسيقى', 'تجديد تلقائي', '−١٢٠'),
              ('تحويل لسارة', 'محفظة', '−٢٬٥٠٠'),
            ]) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: _t(16, w.ink)),
                          Text(sub, style: _t(13, w.muted)),
                        ],
                      ),
                    ),
                    Text(value, style: _t(15, w.ink, w: FontWeight.w800)),
                  ],
                ),
              ),
              Divider(height: 1, color: w.tintDeep),
            ],
          ],
        ),
      ),
    );
  }
}

/// 556 — before/after: opaque ugly bars vs transparent edge-to-edge.
class V72BeforeAfterScreen extends StatelessWidget {
  const V72BeforeAfterScreen({super.key});

  Widget _mini({required bool solid, required String label}) {
    final w = SukoonHueWorld.sage;
    return Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            // Miniature phone illustration inside content (not at the
            // screen edges) — the one legitimate in-app simulation.
            child: SukoonSimulatedSystemBars(
              enabled: true,
              solid: solid,
              child: ColoredBox(
                color: w.background,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      color: w.tint,
                      padding: const EdgeInsets.fromLTRB(14, 60, 14, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('مساء الخير', style: _t(12, w.muted)),
                          const SizedBox(height: 4),
                          Text('شحنتك في الطريق',
                              style: _t(17, w.ink, w: FontWeight.w800)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final s in const ['خرجت من المخزن', 'مركز التوزيع', 'في الطريق إليك', 'التسليم عند الباب', 'إشعار الوصول'])
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(s, style: _t(13, w.ink)),
                            ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 44),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 9),
                        decoration: BoxDecoration(
                          color: w.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text('تتبّع الشحنة',
                            style: _t(12.5, w.onPrimary, w: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(label, style: _t(15, const Color(0xFF1C241B), w: FontWeight.w800)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.sage;
    return Material(
      color: w.background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الشريط اللي كان بيبوّظ الشكل',
                  style: _t(26, w.ink, w: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(
                  'قبل: أشرطة سوداء صلبة تقطع التصميم. بعد: المحتوى ماشي ورا أشرطة شفافة والأيقونات بتتظبط لوحدها.',
                  style: _t(14, w.muted)),
              const SizedBox(height: 20),
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: _mini(solid: false, label: 'بعد · سكون v72')),
                    const SizedBox(width: 14),
                    Expanded(child: _mini(solid: true, label: 'قبل · أشرطة صلبة')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 559 — page transition frozen mid-flight (seed bloom).
class V72PageMidScreen extends StatelessWidget {
  const V72PageMidScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.sage;
    return SukoonSimulatedSystemBars(
      child: Stack(
        children: [
          Positioned.fill(child: _EdgeHome(world: SukoonHueWorld.sand)),
          Positioned.fill(
            child: sukoonPageTransitionFrame(
              kind: SukoonCalmTransition.seedBloom,
              t: 0.55,
              rtl: true,
              child: Material(
                color: w.background,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 84, 22, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('تفاصيل الشحنة', style: _t(28, w.ink, w: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text('التنقّل بيفتح زي البذرة: ظهور هادئ وصعود بسيط في ٣٢٠ مللي ثانية.',
                          style: _t(14.5, w.muted)),
                      const SizedBox(height: 26),
                      for (final (a, b) in const [
                        ('رقم التتبع', 'SK-٤٨٢١'),
                        ('الوزن', '١٫٨ كجم'),
                        ('الوصول المتوقع', 'بكرة قبل ٢ ظهرًا'),
                      ]) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          child: Row(
                            children: [
                              Expanded(child: Text(a, style: _t(15.5, w.ink))),
                              Text(b, style: _t(15.5, w.primary, w: FontWeight.w800)),
                            ],
                          ),
                        ),
                        Divider(height: 1, color: w.tintDeep),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 560 — sheet frozen mid-exit over blurred home.
class V72SheetMidExitScreen extends StatelessWidget {
  const V72SheetMidExitScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.sand;
    return SukoonSimulatedSystemBars(
      child: SukoonSheetFrame(
        t: 0.48,
        background: _EdgeHome(world: w),
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 46),
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
          decoration: BoxDecoration(
            color: w.surface,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 14,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: w.tintDeep,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text('تأكيد الاستلام', style: _t(22, w.ink, w: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('الشيت بينزل بنفس هدوء طلوعه، والخلفية بتفك تمويهها تدريجيًا.',
                  style: _t(14, w.muted)),
              const SizedBox(height: 20),
              Container(
                height: 54,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: w.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text('أكّد الاستلام',
                    style: _t(16, w.onPrimary, w: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 561 — island + dock morph frozen mid-flight.
class V72IslandMorphScreen extends StatelessWidget {
  const V72IslandMorphScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return SukoonSimulatedSystemBars(
      child: Stack(
        children: [
          Positioned.fill(
            child: _EdgeHome(world: SukoonHueWorld.sage, dockIndex: 1, morph: 0.55),
          ),
          const Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: Center(
              child: SukoonStatusIsland(
                label: 'وصلت الشحنة لمركز التوزيع',
                morphProgress: 0.58,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 562 — predictive back frozen mid-exit.
class V72PredictiveBackScreen extends StatelessWidget {
  const V72PredictiveBackScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.clay;
    return SukoonSimulatedSystemBars(
      child: ColoredBox(
        color: const Color(0xFF14181A),
        child: SukoonPredictiveBackFrame(
          progress: 0.52,
          previous: _EdgeHome(world: SukoonHueWorld.sand),
          child: Material(
            color: w.background,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 84, 22, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('موعدك بكرة', style: _t(28, w.ink, w: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text('اسحب للرجوع: الشاشة بتصغر وحوافها بتدور واللي وراها بيبان بهدوء قبل ما تسيب صباعك.',
                      style: _t(14.5, w.muted)),
                  const SizedBox(height: 26),
                  for (final (a, b) in const [
                    ('الطبيب', 'د. منى سامي'),
                    ('المعاد', 'بكرة ١٠:٣٠ صباحًا'),
                    ('المكان', 'عيادة النيل، الدور التالت'),
                  ]) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        children: [
                          Expanded(child: Text(a, style: _t(15.5, w.ink))),
                          Text(b, style: _t(15, w.primary, w: FontWeight.w800)),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: w.tintDeep),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 563 — motion gallery: stagger + toggle travel + press sink.
class V72MotionGalleryScreen extends StatefulWidget {
  const V72MotionGalleryScreen({super.key});
  @override
  State<V72MotionGalleryScreen> createState() => _V72MotionGalleryScreenState();
}

class _V72MotionGalleryScreenState extends State<V72MotionGalleryScreen> {
  bool _on = true;
  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.sage;
    return SukoonSimulatedSystemBars(
      child: Material(
        color: w.background,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 76, 22, 60),
          children: [
            Text('حركة هادية في كل حاجة',
                style: _t(27, w.ink, w: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('١٢٠–٣٢٠ مللي ثانية، منحنى واحد، وبلا قفز ولا توهج.',
                style: _t(14, w.muted)),
            const SizedBox(height: 24),
            for (var i = 0; i < 5; i++)
              SukoonStagger(
                index: i,
                progress: 0.72,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: i == 0 ? w.seed : w.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          const [
                            'قائمة بتدخل بتدرّج هادئ',
                            'زر بيغوص زي الطين عند اللمس',
                            'مفتاح بيتدحرج ويستقر',
                            'جزيرة بتتمدد في مكانها',
                            'خروج بيرجع بنفس الهدوء',
                          ][i],
                          style: _t(16, w.ink),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(child: Text('تنبيهات الشحنة', style: _t(16, w.ink))),
                SukoonCalmToggle(
                  value: _on,
                  world: w,
                  travel: 0.55,
                  onChanged: (v) => setState(() => _on = v),
                ),
              ],
            ),
            const SizedBox(height: 30),
            SukoonCalmPress(
              pressed: true,
              onTap: () {},
              child: Container(
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: w.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text('زر في منتصف الضغطة',
                    style: _t(16, w.onPrimary, w: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class V72HubScreen extends StatelessWidget {
  const V72HubScreen({super.key, required this.onOpenV71});
  final VoidCallback onOpenV71;

  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.sage;
    void open(Widget s) => Navigator.of(context).push(
          SukoonPageRoute<void>(
            builder: (_) => Scaffold(extendBody: true, body: s),
          ),
        );
    const items = <(String, String, Widget)>[
      ('قبل وبعد الأشرطة', 'الصلب القبيح مقابل الشفاف من الحافة للحافة',
          V72BeforeAfterScreen()),
      ('رئيسية بلا أشرطة', 'محتوى ورا شريط الحالة وجزيرة مدمجة ودوك عائم',
          V72EdgeHomeScreen()),
      ('مالية داكنة بلا أشرطة', 'أيقونات بيضاء تلقائيًا وأزرار تنقّل كلاسيكية شفافة',
          V72EdgeFinanceScreen()),
      ('تنقّل منتصف الحركة', 'إزهار البذرة بين الشاشات', V72PageMidScreen()),
      ('شيت منتصف الخروج', 'نزول هادئ فوق خلفية بتفك تمويهها',
          V72SheetMidExitScreen()),
      ('جزيرة ودوك بيتحولوا', 'تمدد الجزيرة وتحوّل الدوك في منتصف الحركة',
          V72IslandMorphScreen()),
      ('رجوع تنبؤي', 'الشاشة بتصغر وتدور وانت بتسحب للرجوع',
          V72PredictiveBackScreen()),
      ('معرض الحركة', 'تدرّج قائمة ومفتاح وضغطة زر', V72MotionGalleryScreen()),
    ];
    return SukoonSimulatedSystemBars(
      islandLabel: 'سكون v72',
      child: Material(
        color: w.background,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 78, 22, 120),
          children: [
            Text('بلا أشرطة قبيحة', style: _t(32, w.ink, w: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(
                'شريط الحالة وشريط التنقّل بقوا شفافين والمحتوى ماشي وراهم، وكل حركة — تنقّل وخروج وشيتات وجزيرة — هادية واحترافية. البيانات تجريبية.',
                style: _t(14.5, w.muted)),
            const SizedBox(height: 18),
            for (final (title, sub, screen) in items)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(title, style: _t(17.5, w.ink, w: FontWeight.w800)),
                subtitle: Text(sub, style: _t(13, w.muted)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => open(screen),
              ),
            const Divider(height: 36),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('ذكاء التصميم v71', style: _t(16, w.ink)),
              subtitle: Text('الأرشيف السابق', style: _t(13, w.muted)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: onOpenV71,
            ),
          ],
        ),
      ),
    );
  }
}
