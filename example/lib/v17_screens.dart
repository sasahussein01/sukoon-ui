import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v17 flagship screens — photo-wash backdrop, audio island,
// flagship kits v2, theme studio export, recipe gallery, refraction
// shader. Arabic RTL, frosted matte glass, black island, petal + gold
// seed, no glow. Demo is a catalog; the library is the product.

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

Widget _card(String title, String body, IconData icon) => SukoonGlassRefraction(
  petal: true,
  seedDot: true,
  depthLevel: 2,
  padding: const EdgeInsets.all(18),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: _sage, size: 26),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: _t(17, w: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(body, style: _t(13.5, w: FontWeight.w500)),
          ],
        ),
      ),
    ],
  ),
);

class V17HubScreen extends StatelessWidget {
  const V17HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonCalmBackdropV16(
      preset: SukoonCalmBackdropPresetV16.meadow,
      animate: false,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
          children: [
            Center(
              child: SukoonIslandAudio(
                source: SukoonStreamLevelSource(const Stream<double>.empty()),
                title: 'ليالي هادئة',
                subtitle: 'الجزيرة تسمع الموسيقى',
                expanded: true,
              ),
            ),
            const SizedBox(height: 28),
            _title(
              'SUKOON V17',
              'هدوء أكبر، بصمة أوضح',
              'خلفية من صورتك، جزيرة تسمع، أطقم رائدة جديدة، وتصدير لكل المنصات.',
            ),
            const SizedBox(height: 22),
            _card(
              'خلفية من صورتك',
              'ألوان صورتك تتحول لغسلة هادئة مطفية يقف عليها الزجاج.',
              Icons.photo_library_rounded,
            ),
            const SizedBox(height: 12),
            _card(
              'أطقم رائدة v2',
              'بنك ومحفظة وصحة ونوم وتعلّم واجتماعي بجودة v16.',
              Icons.auto_awesome_rounded,
            ),
            const SizedBox(height: 12),
            _card(
              'استوديو ثيمات كامل',
              'صدّر ثيمك إلى Flutter والويب وCompose وSwiftUI وReact Native.',
              Icons.palette_rounded,
            ),
            const SizedBox(height: 12),
            _card(
              'وصفات قابلة للمشاركة',
              'انسخ وصفة جزيرة وزجاج والصقها في أي تطبيق.',
              Icons.share_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

class V17PhotoBackdropScreen extends StatelessWidget {
  const V17PhotoBackdropScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SukoonCalmWash wash = SukoonCalmWashExtractor.fromSamples(
      const <Color>[
        Color(0xFF7A9B76),
        Color(0xFFD8BE8A),
        Color(0xFF4A6B6B),
        Color(0xFFF2E8CF),
      ],
    );
    return SukoonPhotoBackdrop(
      wash: wash,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
          children: [
            const Center(
              child: SukoonIslandAudio(
                source: _EmptyLevels(),
                title: 'خلفية من صورتك',
                subtitle: 'غسلة هادئة بلا توهج',
                expanded: true,
              ),
            ),
            const SizedBox(height: 28),
            _title(
              'خلفية الصورة',
              'صورتك تصبح هدوءًا',
              'نستخرج ألوان صورتك ونهدّئها: تشبّع محدود، إضاءة عاجية، وحبر مقروء.',
            ),
            const SizedBox(height: 22),
            SukoonGlassRefraction(
              petal: true,
              seedDot: true,
              depthLevel: 2,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('لوحة الغسلة المستخرجة', style: _t(17, w: FontWeight.w800)),
                  const SizedBox(height: 14),
                  SukoonCalmWashSwatches(wash: wash),
                  const SizedBox(height: 14),
                  Text(
                    'الزجاج فوقها يبقى مقروءًا دائمًا، والصورة نفسها لا تنافس النص.',
                    style: _t(13.5, w: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _card(
              'اختر صورة',
              'من المعرض أو الكاميرا، والباقي على المكتبة.',
              Icons.add_photo_alternate_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyLevels implements SukoonAudioLevelSource {
  const _EmptyLevels();

  @override
  Stream<double> get levels => const Stream<double>.empty();
}

class V17ThemeStudioScreen extends StatelessWidget {
  const V17ThemeStudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonCalmBackdropV16(
      preset: SukoonCalmBackdropPresetV16.dawn,
      animate: false,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
          children: [
            _title(
              'استوديو الثيمات',
              'ثيم واحد، كل المنصات',
              'عدّل الزجاج والبتلة والخط، ثم صدّر الكود جاهزًا للصق.',
            ),
            const SizedBox(height: 22),
            const SukoonThemeStudioV17(),
          ],
        ),
      ),
    );
  }
}

class V17RecipeGalleryScreen extends StatelessWidget {
  const V17RecipeGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonCalmBackdropV16(
      preset: SukoonCalmBackdropPresetV16.ivory,
      animate: false,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
          children: [
            _title(
              'معرض الوصفات',
              'جزيرة وزجاج للمشاركة',
              'انسخ أي وصفة والصقها في تطبيق آخر، أو الصق وصفة صديقك هنا.',
            ),
            const SizedBox(height: 22),
            const SukoonRecipeGallery(),
          ],
        ),
      ),
    );
  }
}

class V17RefractionScreen extends StatelessWidget {
  const V17RefractionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonCalmBackdropV16(
      preset: SukoonCalmBackdropPresetV16.meadow,
      animate: false,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
          children: [
            _title(
              'انكسار الزجاج',
              'شيدر اختياري، بديل آمن',
              'الغسلة تنحني قرب حافة البتلة. لو الجهاز لا يدعمه، يعود الزجاج المصنفر فورًا.',
            ),
            const SizedBox(height: 22),
            SukoonRefractionGlass(
              strength: 0.8,
              animate: false,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('سطح انكسار حي', style: _t(18, w: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(
                    'ضوء ينحني بهدوء عند الحواف، والمنتصف صافٍ للنص.',
                    style: _t(14, w: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const SukoonRefractionGlass(
              enabled: false,
              padding: EdgeInsets.all(20),
              child: Text(
                'البديل المصنفر — نفس الهدوء بلا شيدر',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
