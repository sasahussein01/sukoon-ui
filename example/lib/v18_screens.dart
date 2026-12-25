import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v18 flagship screens — island multi live activities with
// priority queue, smart photo backdrop (calm crop + time-of-day wash),
// theme engine from one photo, kits v3 (travel/food/camera/maps),
// visual recipe studio with community recipe files, deeper widgets.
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

Widget _page(List<Widget> children) => SafeArea(
  child: ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
    children: children,
  ),
);

SukoonIslandQueueController _demoQueue() {
  final c = SukoonIslandQueueController(maxVisible: 3);
  c.addAll([
    SukoonLiveActivities.music(title: 'ليل الكورنيش', artist: 'فرقة سكون', progress: 0.42),
    SukoonLiveActivities.delivery(title: 'طلب العشاء', etaText: '١٢ د', progress: 0.68),
    SukoonLiveActivities.timer(label: 'مؤقّت الشاي', remainingText: '٠٣:٢٠', progress: 0.55),
    SukoonLiveActivities.workout(title: 'جري الصباح', valueText: '٤.٢ كم', progress: 0.7),
  ]);
  return c;
}

class V18HubScreen extends StatelessWidget {
  const V18HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rows = <(IconData, String, String)>[
      (Icons.dynamic_form_rounded, 'جزيرة بأنشطة متعددة', 'أولويات وطابور وترقية تلقائية'),
      (Icons.photo_library_rounded, 'خلفية صورة ذكية', 'قصّ هادئ وغسلة وقت اليوم'),
      (Icons.palette_rounded, 'ثيم من صورة واحدة', 'بريست كامل لكل المنصات'),
      (Icons.flight_takeoff_rounded, 'أطقم v3', 'سفر وطعام وكاميرا وخرائط'),
      (Icons.dashboard_customize_rounded, 'استوديو الوصفات', 'سحب وإفلات وملفات مجتمع'),
      (Icons.widgets_rounded, 'ودجت أعمق', 'رئيسية وقفل ووضع استعداد'),
    ];
    return _page([
      Center(child: SukoonIslandMulti(controller: _demoQueue())),
      const SizedBox(height: 26),
      _title('SUKOON UI V18', 'جزيرة حيّة وثيم من صورة', 'هادئ وخرافي ومميز، من غير توهج.'),
      const SizedBox(height: 20),
      for (final (icon, title, sub) in rows) ...[
        SukoonGlassRefraction(
          petal: true,
          seedDot: true,
          depthLevel: 2,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(icon, color: _sage, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: _t(17, w: FontWeight.w800)),
                    Text(sub, style: _t(13.5, w: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    ]);
  }
}

class V18IslandMultiScreen extends StatelessWidget {
  const V18IslandMultiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _page([
      _title('ISLAND MULTI', 'أنشطة حيّة معًا', 'اضغط الجزيرة: الأعلى أولوية يتصدّر والباقي ينتظر دوره.'),
      const SizedBox(height: 22),
      Center(child: SukoonIslandMulti(controller: _demoQueue(), initiallyExpanded: true)),
      const SizedBox(height: 28),
      Text('وضع الانقسام', style: _t(18, w: FontWeight.w800)),
      const SizedBox(height: 12),
      Center(
        child: SukoonIslandMulti(
          controller: _demoQueue(),
          mode: SukoonIslandMultiMode.split,
        ),
      ),
      const SizedBox(height: 28),
      SukoonLockLiveActivityCard(
        activity: SukoonLiveActivities.delivery(
          title: 'طلب العشاء',
          etaText: '١٢ دقيقة',
          progress: 0.68,
        ),
        actions: [
          SukoonLiveAction(label: 'تتبّع', icon: Icons.map_rounded, primary: true, onPressed: () {}),
          SukoonLiveAction(label: 'إلغاء', icon: Icons.close_rounded, destructive: true, onPressed: () {}),
        ],
      ),
    ]);
  }
}

class V18SmartBackdropScreen extends StatelessWidget {
  const V18SmartBackdropScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: SukoonSmartBackdrop(
            palette: SukoonPhotoThemeSamples.oliveCoast.colors,
            now: DateTime(2026, 12, 25, 17, 40),
            child: const SizedBox.expand(),
          ),
        ),
        _page([
          Center(child: SukoonIslandMulti(controller: _demoQueue())),
          const SizedBox(height: 30),
          _title('SMART BACKDROP', 'خلفية تقرأ الصورة', 'أهدأ منطقة للقصّ، وغسلة تتغير مع وقت اليوم.'),
          const SizedBox(height: 20),
          SukoonGlassRefraction(
            petal: true,
            seedDot: true,
            depthLevel: 2,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ساعة ذهبية ٥:٤٠ م', style: _t(19, w: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(
                  'الغسلة دافئة الآن، وتصبح أبرد ليلًا بسلاسة. النص يبقى مقروءًا بفضل طبقة قراءة محسوبة من لمعان الصورة.',
                  style: _t(14.5, w: FontWeight.w500),
                ),
              ],
            ),
          ),
        ]),
      ],
    );
  }
}

class V18PhotoThemeScreen extends StatelessWidget {
  const V18PhotoThemeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _page([
      _title('PHOTO THEME', 'ثيم كامل من صورة', 'أدوار لون مضمونة التباين وتصدير لكل المنصات.'),
      const SizedBox(height: 18),
      SukoonPhotoThemePreview(preset: SukoonPhotoThemeSamples.oliveCoast.preset),
      const SizedBox(height: 22),
      SukoonPhotoThemePreview(preset: SukoonPhotoThemeSamples.desertDusk.preset),
    ]);
  }
}

class V18WidgetsScreen extends StatelessWidget {
  const V18WidgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _page([
      _title('WIDGETS', 'ودجت أعمق', 'شاشة رئيسية وقفل ووضع استعداد بنفس الزجاج الهادئ.'),
      const SizedBox(height: 18),
      SukoonWidgetGallery(
        entries: [
          SukoonWidgetGalleryEntry(
            data: SukoonHomeWidgets.weather(temperature: '٢٤°', condition: 'صافٍ وهادئ'),
          ),
          SukoonWidgetGalleryEntry(
            data: SukoonHomeWidgets.calendar(dayText: 'الجمعة ٢٥', nextEvent: 'قهوة مع الأصدقاء'),
          ),
          SukoonWidgetGalleryEntry(
            data: SukoonHomeWidgets.music(track: 'ليل الكورنيش', artist: 'فرقة سكون'),
            size: SukoonHomeWidgetSize.medium,
          ),
          SukoonWidgetGalleryEntry(
            data: SukoonHomeWidgets.wallet(balance: '١٢٬٤٨٠ ج', ringProgress: 0.72),
            size: SukoonHomeWidgetSize.medium,
          ),
        ],
      ),
      const SizedBox(height: 20),
      SukoonStandByWidget(
        timeText: '٥:٤٠',
        dateText: 'الجمعة ٢٥ ديسمبر',
        activity: SukoonLiveActivities.timer(
          label: 'مؤقّت الشاي',
          remainingText: '٠٣:٢٠',
          progress: 0.55,
        ),
      ),
    ]);
  }
}
