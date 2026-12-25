import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v16 flagship screens — calm identity depth, travel/food/
// camera/maps kits, Island Studio v5, refraction live preview.
// Arabic RTL, frosted matte glass, black island, petal + gold seed,
// no glow. Demo is a catalog; the library is the product.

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

class V16HubScreen extends StatelessWidget {
  const V16HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonCalmBackdropV16(
      preset: SukoonCalmBackdropPresetV16.meadow,
      animate: false,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 56, 20, 110),
          children: [
            Center(
              child: SukoonIslandV5(
                data: SukoonIslandRecipes.agentWorking(
                  step: 'يبني هويتك الهادئة…',
                  progress: 0.86,
                ),
                expanded: true,
              ),
            ),
            const SizedBox(height: 26),
            _title('سكون v16', 'هدوء أعمق، هوية أوضح', 'خلفيات مريمية حية وزجاج ملوّن بالبذرة وجزيرة تتفاعل مع التمرير'),
            const SizedBox(height: 20),
            _card('هوية هادئة عميقة', 'غسلة مريمية بطيئة وزجاج بدرجة بذرة آمنة التباين، ووضع زجاج خفيف تلقائي للأداء.', Icons.spa_rounded),
            const SizedBox(height: 14),
            _card('حزم رائدة جديدة', 'سفر وحجز، توصيل طعام بتتبع على الجزيرة، كاميرا زجاجية، وخرائط زجاجية.', Icons.flight_takeoff_rounded),
            const SizedBox(height: 14),
            _card('استوديو الجزيرة v5', 'محرر بصري لحالات الجزيرة مع تصدير وصفة وكود، ومعاينة انكسار حية.', Icons.tune_rounded),
            const SizedBox(height: 14),
            _card('كل المنصات', 'رموز زجاج وجزيرة v5 في الويب وCompose وSwiftUI وReact Native من مصدر واحد.', Icons.devices_rounded),
          ],
        ),
      ),
    );
  }
}

class V16IdentityScreen extends StatefulWidget {
  const V16IdentityScreen({super.key});

  @override
  State<V16IdentityScreen> createState() => _V16IdentityScreenState();
}

class _V16IdentityScreenState extends State<V16IdentityScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SukoonLightGlassAuto(
      child: SukoonCalmBackdropV16(
        preset: SukoonCalmBackdropPresetV16.dawn,
        animate: false,
        child: SafeArea(
          child: SukoonIslandScrollReactor(
            scrollController: _scroll,
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(20, 84, 20, 110),
              children: [
                _title('هوية v16', 'جزيرة تتفاعل مع التمرير', 'مرّر للأسفل: تنكمش الجزيرة وتظهر حلقة التقدم الذهبية'),
                const SizedBox(height: 20),
                SukoonSeedGlassSurface(
                  preset: SukoonCalmBackdropPresetV16.dawn,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text('زجاج ملوّن بالبذرة بتباين آمن WCAG AA', style: _t(16, w: FontWeight.w800)),
                  ),
                ),
                const SizedBox(height: 14),
                SukoonAdaptiveGlassSurfaceV16(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text('زجاج متكيّف: يخفف الضبابية تلقائيًا عند ضغط الإطارات', style: _t(16, w: FontWeight.w800)),
                  ),
                ),
                for (var i = 0; i < 6; i++) ...[
                  const SizedBox(height: 14),
                  _card('بطاقة هادئة ${i + 1}', 'خلفية غسلة مريمية إجرائية بلا توهج، وحواف شعرية فقط.', Icons.eco_rounded),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class V16TravelScreen extends StatelessWidget {
  const V16TravelScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonGlassTravelKit();
}

class V16FoodScreen extends StatelessWidget {
  const V16FoodScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonGlassFoodKit();
}

class V16CameraScreen extends StatelessWidget {
  const V16CameraScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonGlassCameraKit();
}

class V16MapsScreen extends StatelessWidget {
  const V16MapsScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonGlassMapsKit();
}

class V16StudioScreen extends StatelessWidget {
  const V16StudioScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonIslandStudioV5();
}

class V16RefractionScreen extends StatelessWidget {
  const V16RefractionScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonRefractionPreview();
}
