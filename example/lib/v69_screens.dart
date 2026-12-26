import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v69 demo — skills pack. The strongest famous agent
// skills embedded inside the library (superpowers, mattpocock,
// addyosmani, hallmark, official Flutter/Dart, google DESIGN.md)
// beside design-director-pro, with mandatory entry points so any
// AI agent reads plan -> design -> build -> verify -> anti-slop
// gate before building an app with Sukoon. Solid calm surfaces,
// one sage accent, gold seed micro, no glow. Arabic RTL.

class _Pack {
  const _Pack(this.name, this.stars, this.license, this.role);
  final String name;
  final String stars;
  final String license;
  final String role;
}

const _packs = <_Pack>[
  _Pack('superpowers', '٣٤٤ ألف نجمة', 'MIT', 'عصف ذهني، خطة، TDD، تصحيح منهجي، تحقق قبل الإعلان'),
  _Pack('mattpocock', '٣٥٧ ألف نجمة', 'MIT', 'استجواب المتطلبات، نموذج مجال، مواصفة، مراجعة كود'),
  _Pack('addyosmani', '١٢٧ ألف نجمة', 'MIT', 'هندسة واجهة، إتاحة، أداء، إطلاق'),
  _Pack('hallmark', '٧٣ ألف نجمة', 'MIT', 'بوابات ضد السلوب، يرفض شكل الذكاء الاصطناعي'),
  _Pack('design-director-pro', 'مدمجة من قبل', 'تراخيصها داخلها', 'قلب مكافحة السلوب، بوابة ٥ من ٣٠'),
  _Pack('flutter + dart الرسمية', 'رسمية', 'BSD-3', 'معمارية، تجاوب، إصلاح تخطيط، اختبارات'),
  _Pack('google DESIGN.md', '٣٠ ألف نجمة', 'Apache-2.0', 'توكنز تصميم مقروءة للوكيل مع مبرراتها'),
];

Widget _row(_Pack p, SukoonV28Palette palette) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.only(top: 8),
          decoration: BoxDecoration(color: palette.seed, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(p.name, style: SukoonTypeScaleV26.title(palette.ink)),
              const SizedBox(height: 2),
              Text(p.role, style: SukoonTypeScaleV26.body(palette.muted)),
              const SizedBox(height: 2),
              Text('${p.stars} · ${p.license}',
                  style: SukoonTypeScaleV26.caption(palette.accent)),
            ],
          ),
        ),
      ],
    ),
  );
}

class V69SkillsScreen extends StatelessWidget {
  const V69SkillsScreen({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(dark);
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('حزمة المهارات — أقوى سكيلز الوكلاء جوه سكون',
                          style: SukoonTypeScaleV26.display(palette.ink)),
                      const SizedBox(height: 8),
                      Text(
                        'أي وكيل ياخد المكتبة يقرأ الدليل والكتالوج بترتيب '
                        'إلزامي: خطة، تصميم، بناء، تحقق، بوابة ضد السلوب.',
                        style: SukoonTypeScaleV26.body(palette.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text('٦٩', style: SukoonTypeScaleV26.display(palette.accent)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.island,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(10),
                ),
              ),
              child: Text(
                'بوابة الشحن: درجة سلوب ٥ من ٣٠ أو أقل، وإلا إعادة تصميم',
                style: SukoonTypeScaleV26.title(palette.onIsland),
              ),
            ),
            const SizedBox(height: 8),
            for (final p in _packs) ...[
              _row(p, palette),
              Divider(height: 1, color: palette.hairline),
            ],
            const SizedBox(height: 16),
            Text(
              'التراخيص محفوظة مع كل حزمة ومصدرها وكوميتها في SOURCE.md. '
              'اللي ترخيصه مش واضح رابط فقط، مش منسوخ.',
              style: SukoonTypeScaleV26.body(palette.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class V69HubScreen extends StatelessWidget {
  const V69HubScreen({super.key, required this.onOpenV68});
  final VoidCallback onOpenV68;
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: [
            Text('سكون ٦٩ — مهارات الوكلاء',
                style: SukoonTypeScaleV26.display(palette.ink)),
            const SizedBox(height: 8),
            Text(
              'أقوى مهارات مشهورة على الإنترنت مدمجة بتراخيصها، '
              'عشان أي وكيل يبني برنامج هادي بمستوى عالمي بسكون.',
              style: SukoonTypeScaleV26.body(palette.muted),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(
                      extendBody: true, body: V69SkillsScreen()),
                ),
              ),
              child: const Text('كتالوج المهارات'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(
                      extendBody: true, body: V69SkillsScreen(dark: true)),
                ),
              ),
              child: const Text('الكتالوج داكنًا'),
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: onOpenV68, child: const Text('مركز v68')),
          ],
        ),
      ),
    );
  }
}
