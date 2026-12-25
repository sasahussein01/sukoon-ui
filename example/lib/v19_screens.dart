import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v19 flagship screens — island that learns priorities from
// usage + context + schedule, photo theme extended to icons/widgets/
// animated calm backdrops, recipe studio generating real Flutter/web
// code with platform previews, kits v4 (bank/health/learning), glass
// motion engine v2 (one traveling element island->widget->lock).
// Arabic RTL, frosted matte glass, black island, petal + gold seed,
// no glow. Demo is a catalog; the library is the product.

const _ink = Color(0xFF15231A);
const _sage = Color(0xFF3E5C48);
const _muted = Color(0xFF5A6A5C);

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
    Text(sub, style: _t(14.5, w: FontWeight.w500, c: _muted)),
  ],
);

Widget _page(List<Widget> children) => SafeArea(
  child: ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
    children: children,
  ),
);

SukoonCommunityRecipe _demoRecipe() {
  SukoonRecipeBlock b(
    String id,
    SukoonRecipeBlockType type,
    String label, {
    String? variant,
    double value = 0.62,
  }) => SukoonRecipeBlock(
    id: id,
    type: type,
    props: <String, Object?>{
      'label': label,
      'variant': variant ?? type.variants.first,
      'radius': 26,
      'tint': 0.4,
      'value': value,
    },
  );
  return SukoonCommunityRecipe(
    name: 'صباح سكون',
    author: 'مجتمع سكون',
    tags: const <String>['هادئ'],
    version: '1.0.0',
    blocks: <SukoonRecipeBlock>[
      b('hero', SukoonRecipeBlockType.hero, 'صباح هادئ'),
      b('island', SukoonRecipeBlockType.island, 'أغنية الصباح'),
      b('card', SukoonRecipeBlockType.card, 'رصيد الهدوء'),
      b('toggle', SukoonRecipeBlockType.toggle, 'الوضع الليلي', value: 1),
      b('slider', SukoonRecipeBlockType.slider, 'إضاءة الشاشة', value: 0.5),
      b('list', SukoonRecipeBlockType.list, 'مهام اليوم', variant: 'checks'),
    ],
  );
}

class V19HubScreen extends StatelessWidget {
  const V19HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rows = <(IconData, String, String)>[
      (Icons.psychology_rounded, 'جزيرة تتعلم', 'أولويات من استخدامك وسياقك وجدولك'),
      (Icons.swap_horiz_rounded, 'حركة زجاجية v2', 'عنصر واحد يسافر: جزيرة، ودجت، قفل'),
      (Icons.photo_filter_rounded, 'ثيم صورة ممتد', 'أيقونات وودجت وخلفيات هادئة متحركة'),
      (Icons.account_balance_rounded, 'أطقم v4', 'بنك وصحة وتعليم بثيم صورة'),
      (Icons.code_rounded, 'وصفات تولّد كودًا', 'Flutter وويب حقيقيان ومعاينة منصات'),
    ];
    return _page([
      const SukoonIslandWidgetLockMorph(height: 300),
      const SizedBox(height: 18),
      _title(
        'SUKOON UI V19',
        'جزيرة تتعلّم وثيم يمتد',
        'هادئ وخرافي ومميز، من غير توهج.',
      ),
      const SizedBox(height: 20),
      for (final (icon, title, sub) in rows) ...[
        SukoonGlassCard(
          child: Row(
            children: [
              Icon(icon, color: _sage),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: _t(16.5, w: FontWeight.w700)),
                    Text(sub, style: _t(13.5, w: FontWeight.w500, c: _muted)),
                  ],
                ),
              ),
              const SukoonGlassSeed(size: 6),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    ]);
  }
}

class V19IslandLearningScreen extends StatelessWidget {
  const V19IslandLearningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = SukoonIslandUsageProfile();
    for (var i = 0; i < 9; i++) {
      profile.recordOpen(SukoonLiveActivityKind.delivery);
      profile.recordComplete(SukoonLiveActivityKind.delivery);
    }
    for (var i = 0; i < 6; i++) {
      profile.recordDismiss(SukoonLiveActivityKind.music);
    }
    final scheduler = SukoonIslandScheduler.withQuietHours(profile: profile);
    final ctx = SukoonIslandContext(
      now: DateTime(2026, 12, 25, 19, 30),
      isDriving: true,
      locationTag: SukoonIslandLocationTag.commute,
    );
    final ranked = scheduler.rank(<SukoonLiveActivity>[
      SukoonLiveActivities.music(title: 'ليل الكورنيش', progress: 0.42),
      SukoonLiveActivities.delivery(
        title: 'طلب العشاء',
        etaText: '١٢ د',
        progress: 0.68,
      ),
      SukoonLiveActivities.timer(
        label: 'مؤقّت الشاي',
        remainingText: '٠٣:٢٠',
        progress: 0.55,
      ),
    ], ctx);
    return _page([
      _title(
        'ISLAND LEARNS',
        'لماذا ظهر هذا أولًا؟',
        'الجزيرة تتعلم من فتحك وإغلاقك، وتقرأ سياقك وجدولك.',
      ),
      const SizedBox(height: 18),
      SukoonIslandScoreExplanationCard(
        score: ranked.first,
        contextSummaryAr: ctx.summaryAr,
      ),
      const SizedBox(height: 16),
      for (final s in ranked) ...[
        SukoonGlassCard(
          child: Row(
            children: [
              const SukoonGlassSeed(size: 6),
              const SizedBox(width: 10),
              Expanded(
                child: Text(s.activity.title, style: _t(15.5, w: FontWeight.w700)),
              ),
              Text(
                s.total.toStringAsFixed(0),
                style: _t(15.5, w: FontWeight.w800, c: _sage),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
      Text(
        'ساعات الهدوء لا تحجب نشاطًا عاجلًا، وكل نقطة مفسّرة بالعربية.',
        style: _t(13.5, w: FontWeight.w500, c: _muted),
      ),
    ]);
  }
}

class V19PhotoExtScreen extends StatelessWidget {
  const V19PhotoExtScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final preset = SukoonPhotoThemeSamples.oliveCoast.preset;
    return Stack(
      children: [
        Positioned.fill(
          child: SukoonAnimatedCalmBackdrop(
            preset: preset,
            now: DateTime(2026, 12, 25, 17, 0),
            child: const SizedBox.expand(),
          ),
        ),
        _page([
          _title(
            'PHOTO THEME+',
            'من صورة إلى أيقونات وودجت',
            'خلفية هادئة متحركة ببطء، وتباين WCAG AA مضمون.',
          ),
          const SizedBox(height: 18),
          SukoonPhotoIconThemePreview(theme: preset.iconTheme()),
          const SizedBox(height: 16),
          SukoonPhotoWidgetPreview(themes: preset.widgetThemes()),
        ]),
      ],
    );
  }
}

class V19RecipeCodegenScreen extends StatelessWidget {
  const V19RecipeCodegenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final recipe = _demoRecipe();
    final code = SukoonRecipeCodeGenerator.generateFlutter(recipe);
    final lines = code.split('\n').take(14).join('\n');
    return _page([
      _title(
        'RECIPE → CODE',
        'وصفة تولّد كودًا حقيقيًا',
        'ملف Flutter كامل وReact للويب، بمعاينة هاتف وتابلت وويب.',
      ),
      const SizedBox(height: 18),
      SukoonRecipePlatformPreview(recipe: recipe, maxPreviewHeight: 430),
      const SizedBox(height: 16),
      SukoonGlassCard(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            lines,
            style: const TextStyle(
              fontFamily: 'SukoonSans',
              fontFamilyFallback: <String>['SukoonArabic'],
              fontSize: 11.5,
              height: 1.45,
              color: _ink,
            ),
          ),
        ),
      ),
    ]);
  }
}
