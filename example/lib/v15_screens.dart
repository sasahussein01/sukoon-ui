import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v15 flagship screens — Glass Island, deeper.
// Stronger refraction/contrast (no glow), Island v5 states, completed
// glass component set, flagship glass kits. Arabic RTL, calm frosted
// glass, black island, petal + gold seed.

const _ink = Color(0xFF15231A);
const _sage = Color(0xFF3E5C48);

TextStyle _t(double size, {FontWeight w = FontWeight.w600, Color? c}) =>
    TextStyle(fontSize: size, fontWeight: w, color: c ?? _ink, height: 1.4);

Widget _title(String eyebrow, String title, String sub) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Row(
      children: [
        const SukoonGlassSeed(size: 7),
        const SizedBox(width: 8),
        Text(
          eyebrow,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
            color: _sage,
          ),
        ),
      ],
    ),
    const SizedBox(height: 8),
    Text(title, style: _t(27, w: FontWeight.w800)),
    const SizedBox(height: 4),
    Text(sub, style: _t(14.5, w: FontWeight.w500, c: const Color(0xFF5A6A5C))),
  ],
);

class V15HubScreen extends StatelessWidget {
  const V15HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonBackdrop(
      preset: SukoonGlassPreset.ivoryGlass,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 56, 20, 110),
          children: [
            Center(
              child: SukoonIslandV5(
                data: SukoonIslandRecipes.agentWorking(
                  step: 'يبني شاشتك الزجاجية…',
                  progress: 0.72,
                ),
                expanded: true,
              ),
            ),
            const SizedBox(height: 26),
            _title('سكون v15', 'زجاج أعمق، هدوء أكمل', 'انكسار أوضح وجزيرة أذكى وحزم زجاجية كاملة'),
            const SizedBox(height: 20),
            SukoonGlassStagger(
              children: [
                SukoonGlassRefraction(
                  petal: true,
                  seedDot: true,
                  depthLevel: 2,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('انكسار الزجاج', style: _t(18, w: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text(
                        'حافة شعرية مضيئة من فوق وخافتة من تحت، وتشبع خلفية محسوب — عمق حقيقي من غير أي توهج.',
                        style: _t(14, w: FontWeight.w500),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const SukoonGlassProgress.ring(value: 0.72, label: '٧٢٪'),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('تباين مقاس WCAG', style: _t(14.5, w: FontWeight.w700)),
                                const SizedBox(height: 4),
                                const SukoonGlassProgress(value: 0.88, label: 'AA'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const _HubRow(
                  icon: Icons.call_rounded,
                  title: 'جزيرة v5',
                  sub: 'مكالمة ومؤقت وشحن وملاحة ووكيل يعمل',
                ),
                const _HubRow(
                  icon: Icons.music_note_rounded,
                  title: 'حزم زجاجية رائدة',
                  sub: 'موسيقى وصحة ومنزل ذكي وبنك واجتماعي وتعلّم',
                ),
                const _HubRow(
                  icon: Icons.widgets_rounded,
                  title: 'عناصر زجاجية مكتملة',
                  sub: 'بحث ومجزّأ وتقدم وصور وقوائم وشارات',
                ),
                const _HubRow(
                  icon: Icons.animation_rounded,
                  title: 'حركة هادئة',
                  sub: 'تحوّل عناصر مشتركة وقاعدة مكبّرة بهدوء',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HubRow extends StatelessWidget {
  const _HubRow({required this.icon, required this.title, required this.sub});
  final IconData icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) => SukoonGlassRefraction(
    padding: const EdgeInsets.all(16),
    child: Row(
      children: [
        SukoonGlassAvatar(icon: icon, seedDot: true),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: _t(16, w: FontWeight.w800)),
              Text(sub, style: _t(13.5, w: FontWeight.w500, c: const Color(0xFF5A6A5C))),
            ],
          ),
        ),
        const Icon(Icons.chevron_left_rounded, color: _sage),
      ],
    ),
  );
}

class V15IslandGalleryScreen extends StatelessWidget {
  const V15IslandGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final states = <(String, SukoonIslandV5Data)>[
      ('مكالمة', SukoonIslandRecipes.call(name: 'سارة', timerText: '٠٢:١٤')),
      ('مؤقّت', SukoonIslandRecipes.timer(remaining: '٠٤:٣٠', progress: 0.62)),
      ('شحن', SukoonIslandRecipes.charging(percent: 82)),
      ('فتح الوجه', SukoonIslandRecipes.faceUnlock()),
      ('مشاركة', SukoonIslandRecipes.share(device: 'آيفون أحمد', progress: 0.45)),
      ('تسجيل', SukoonIslandRecipes.recording(durationText: '٠٠:٤٧')),
      ('ملاحة', SukoonIslandRecipes.navigation(instruction: 'انعطف يمينًا', distance: '٢٠٠ م')),
      ('رياضة', SukoonIslandRecipes.sports(home: 'الأهلي', away: 'الزمالك', homeScore: 2, awayScore: 1, clock: '٧٨′')),
      ('عملات', SukoonIslandRecipes.crypto(symbol: 'BTC', price: '٩٧٬٤٠٠ دولار', changePercent: 2.4)),
      ('وكيل', SukoonIslandRecipes.agentWorking(step: 'يراجع الملفات…', progress: 0.4)),
      ('موسيقى', SukoonIslandRecipes.music(title: 'ليل هادئ', artist: 'فرقة سكون', progress: 0.55)),
    ];
    return SukoonBackdrop(
      preset: SukoonGlassPreset.sageGlass,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 30, 20, 40),
          children: [
            _title('جزيرة سكون v5', 'حالات الجزيرة', 'كل حالة بتحوّل نابض هادئ، اسحب للإخفاء والمس للتوسيع'),
            const SizedBox(height: 22),
            for (final (label, data) in states) ...[
              Row(
                children: [
                  SizedBox(
                    width: 64,
                    child: Text(label, style: _t(13, w: FontWeight.w700, c: _sage)),
                  ),
                  Expanded(
                    child: Center(
                      child: SukoonIslandV5(data: data, expanded: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }
}

class V15ComponentsScreen extends StatefulWidget {
  const V15ComponentsScreen({super.key});

  @override
  State<V15ComponentsScreen> createState() => _V15ComponentsScreenState();
}

class _V15ComponentsScreenState extends State<V15ComponentsScreen> {
  int _segment = 0;
  int _count = 3;

  @override
  Widget build(BuildContext context) {
    return SukoonBackdrop(
      preset: SukoonGlassPreset.ivoryGlass,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 56, 20, 40),
          children: [
            Center(child: SukoonIslandV5(data: SukoonIslandRecipes.compact())),
            const SizedBox(height: 24),
            _title('عناصر v15', 'الزجاج مكتمل', 'كل عنصر أساسي له نسخة زجاجية هادئة'),
            const SizedBox(height: 20),
            const SukoonGlassSearchField(hint: 'ابحث في سكون…'),
            const SizedBox(height: 14),
            SukoonGlassSegmented<int>(
              segments: const [
                SukoonGlassSegment(value: 0, label: 'اليوم'),
                SukoonGlassSegment(value: 1, label: 'الأسبوع'),
                SukoonGlassSegment(value: 2, label: 'الشهر'),
              ],
              selected: _segment,
              onChanged: (v) => setState(() => _segment = v),
            ),
            const SizedBox(height: 14),
            SukoonGlassRefraction(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SukoonGlassListTile(
                    title: 'الإشعارات الهادئة',
                    subtitle: 'جزيرة فقط، بلا إزعاج',
                    icon: Icons.notifications_outlined,
                    trailing: const SukoonGlassBadge(count: 3),
                  ),
                  const SukoonGlassDivider(),
                  SukoonGlassListTile(
                    title: 'سارة أحمد',
                    subtitle: 'متصلة الآن',
                    leading: const SukoonGlassAvatar(label: 'س', seedDot: true),
                    trailingText: 'الآن',
                  ),
                  const SukoonGlassDivider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('عدد الضيوف', style: _t(15, w: FontWeight.w700)),
                      SukoonGlassStepper(
                        value: _count,
                        min: 1,
                        max: 12,
                        onChanged: (v) => setState(() => _count = v),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const SukoonGlassDateChip(weekday: 'الخميس', day: '٢٥', selected: true, isToday: true),
                const SizedBox(width: 10),
                const SukoonGlassBadge(label: 'جديد'),
                const Spacer(),
                SukoonGlassFab(
                  icon: Icons.add_rounded,
                  label: 'إضافة',
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Flagship kit screens: the kit widget owns backdrop + island padding.
class V15MusicScreen extends StatelessWidget {
  const V15MusicScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonGlassMusicKit();
}

class V15HealthScreen extends StatelessWidget {
  const V15HealthScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonGlassHealthKit();
}

class V15HomeKitScreen extends StatelessWidget {
  const V15HomeKitScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonGlassHomeKit();
}

class V15BankingScreen extends StatelessWidget {
  const V15BankingScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonGlassBankingKit();
}

class V15SocialScreen extends StatelessWidget {
  const V15SocialScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonGlassSocialKit();
}

class V15LearningScreen extends StatelessWidget {
  const V15LearningScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonGlassLearningKit();
}
