import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v7 demo screens: the fourteen mega modules (commerce, social,
// food, travel, health, education, finance, productivity, media pro, auth,
// dataviz, motion, smart, a11y/i18n) as calm Arabic RTL gallery pages.
// Every screen is a body-only scrollable page (bottom padding 130 clears
// the glass nav bar); the hub wraps pushed screens in a Scaffold + AppBar.

/// Shared page scaffold: headline + seed dot, subtitle, then sections.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
        children: [
          Row(
            children: [
              Flexible(
                child: Text(title, style: theme.textTheme.headlineMedium),
              ),
              const SizedBox(width: 8),
              const SukoonSeedDot(size: 9),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }
}

/// Section heading with a small seed dot and an optional subtitle.
class _Section extends StatelessWidget {
  const _Section(this.title, [this.subtitle]);

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SukoonSeedDot(size: 7),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 15),
              child: Text(
                subtitle!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Clips a full-height module surface (product page, cart, login…) into a
/// rounded card with a bounded height so it can live inside the page list.
class _Framed extends StatelessWidget {
  const _Framed({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(28), child: child),
    );
  }
}

void _push(BuildContext context, String title, Widget screen) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        extendBody: true,
        appBar: AppBar(title: Text(title)),
        body: screen,
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Hub
// ---------------------------------------------------------------------------

class _ModuleEntry {
  const _ModuleEntry(this.icon, this.title, this.description, this.screen);
  final IconData icon;
  final String title;
  final String description;
  final Widget screen;
}

const List<_ModuleEntry> _v7Modules = [
  _ModuleEntry(
    Icons.storefront_outlined,
    'التجارة',
    'منتجات وسلة ودفع وتتبّع طلبات',
    CommerceScreenV7(),
  ),
  _ModuleEntry(
    Icons.people_outline_rounded,
    'اجتماعي',
    'قصص ومنشورات وملف شخصي وتعليقات',
    SocialScreenV7(),
  ),
  _ModuleEntry(
    Icons.restaurant_outlined,
    'الطعام',
    'مطاعم وقوائم وتتبّع توصيل',
    FoodScreenV7(),
  ),
  _ModuleEntry(
    Icons.flight_outlined,
    'السفر',
    'رحلات ومقاعد وفنادق وبطاقة صعود',
    TravelScreenV7(),
  ),
  _ModuleEntry(
    Icons.favorite_border_rounded,
    'الصحة',
    'نشاط ونوم ونبض وماء ومؤشر كتلة',
    HealthScreenV7(),
  ),
  _ModuleEntry(
    Icons.school_outlined,
    'التعليم',
    'دورات واختبارات وبطاقات وشهادات',
    EducationScreenV7(),
  ),
  _ModuleEntry(
    Icons.account_balance_wallet_outlined,
    'المالية',
    'ميزانية وادخار وقروض وفواتير',
    FinanceScreenV7(),
  ),
  _ModuleEntry(
    Icons.check_circle_outline_rounded,
    'الإنتاجية',
    'مهام وتقويم وملاحظات وتركيز وملفات',
    ProductivityScreenV7(),
  ),
  _ModuleEntry(
    Icons.play_circle_outline_rounded,
    'الوسائط برو',
    'فيديو ومعادل صوت ومحرر صور ومعرض',
    MediaProScreenV7(),
  ),
  _ModuleEntry(
    Icons.lock_outline_rounded,
    'الحساب والأمان',
    'دخول ورقم سري وبصمة وأجهزة وتحقق',
    AuthScreenV7(),
  ),
  _ModuleEntry(
    Icons.bar_chart_rounded,
    'الرسوم البيانية',
    'سبعة رسوم: حرارة وقمع ورادار وأكثر',
    DataVizScreenV7(),
  ),
  _ModuleEntry(
    Icons.auto_awesome_motion_outlined,
    'الحركة',
    '٣٢ تأثيرًا وانتقالات صفحات هادئة',
    MotionScreenV7(),
  ),
  _ModuleEntry(
    Icons.extension_outlined,
    'المكونات الذكية',
    'إكمال ووسوم وألوان وشجرة وترقيم',
    SmartScreenV7(),
  ),
  _ModuleEntry(
    Icons.accessibility_new_rounded,
    'إمكانية الوصول',
    'منسّقات وألوان وحجم خط وتدقيق RTL',
    A11yScreenV7(),
  ),
];

class V7HubScreen extends StatelessWidget {
  const V7HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _Page(
      title: 'وحدات v7',
      subtitle: 'أربع عشرة وحدة متكاملة لبناء أي تطبيق بهدوء واحتراف',
      children: [
        const SizedBox(height: 12),
        SukoonMaterialCard(
          material: SukoonMaterial.glossy,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'من المتجر إلى الصحة، كل شيء جاهز',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'مكونات عربية RTL أولًا، ببيانات نموذجية حقيقية وتفاعلات كاملة',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final label in const [
                    '١٤ وحدة',
                    'RTL أولًا',
                    'تفاعلي بالكامل',
                  ])
                    Chip(
                      label: Text(label),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ),
        ),
        const _Section('كل الوحدات', 'اضغط أي وحدة لاستكشاف مكوناتها'),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _v7Modules.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.94,
          ),
          itemBuilder: (context, i) {
            final entry = _v7Modules[i];
            return SukoonMaterialCard(
              material: SukoonMaterial.frosted,
              padding: const EdgeInsets.all(16),
              onTap: () => _push(context, entry.title, entry.screen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SukoonIconContainer(
                    variant: SukoonIconContainerVariant.gradient,
                    child: Icon(entry.icon, size: 24),
                  ),
                  const SizedBox(height: 12),
                  Text(entry.title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(
                      entry.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.arrow_outward_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Commerce
// ---------------------------------------------------------------------------

class CommerceScreenV7 extends StatefulWidget {
  const CommerceScreenV7({super.key});

  @override
  State<CommerceScreenV7> createState() => _CommerceScreenV7State();
}

class _CommerceScreenV7State extends State<CommerceScreenV7> {
  List<SukoonCommerceCartLine> _lines = [
    const SukoonCommerceCartLine(
      product: SukoonCommerceSamples.heroProduct,
      quantity: 1,
    ),
    SukoonCommerceCartLine(
      product: SukoonCommerceSamples.catalogue[1],
      quantity: 2,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final flashEnds = DateTime.now().add(
      const Duration(hours: 5, minutes: 42, seconds: 18),
    );
    return _Page(
      title: 'التجارة',
      subtitle: 'متجر كامل: عرض خاطف، منتجات، سلة، كوبون وتتبّع طلب',
      children: [
        const SizedBox(height: 12),
        SukoonCommerceFlashSaleTimer(endsAt: flashEnds),
        const _Section('منتجات مختارة', 'بطاقات بألوان ومقاسات وشارات'),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 4,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.58,
          ),
          itemBuilder: (context, i) => SukoonCommerceProductCard(
            product: SukoonCommerceSamples.catalogue[i],
            wishlisted: i == 0,
            onTap: () {},
            onAddToCart: () {},
            onToggleWishlist: (_) {},
          ),
        ),
        const _Section('صفحة المنتج', 'معرض وألوان ومقاسات ومقارنة أسعار'),
        _Framed(
          height: 740,
          child: SukoonCommerceProductPage(
            product: SukoonCommerceSamples.heroProduct,
            offers: SukoonCommerceSamples.offers,
            flashSaleEndsAt: flashEnds,
            onAddToCart: (_) {},
            onBuyNow: (_) {},
            onToggleWishlist: (_) {},
          ),
        ),
        const _Section('السلة والكوبون', 'جرّب كود SUKOON10'),
        _Framed(
          height: 600,
          child: SukoonCommerceCartView(
            lines: _lines,
            onLinesChanged: (next) => setState(() => _lines = next),
            onCheckout: (_) {},
          ),
        ),
        const SizedBox(height: 16),
        const SukoonCommerceFreeShippingProgress(
          subtotal: 1899,
          threshold: 2500,
        ),
        const _Section('تتبّع الطلب'),
        SukoonCommerceOrderTracking(
          steps: SukoonCommerceSamples.orderSteps,
          currentStage: SukoonCommerceOrderStage.shipped,
          orderId: 'SKN-٧٤٢١',
          etaLabel: 'يصل غدًا قبل الظهر',
        ),
        const _Section('آراء المشترين'),
        SukoonCommerceReviews(
          reviews: SukoonCommerceSamples.reviews,
          onWriteReview: () {},
        ),
        const _Section('قائمة الأمنيات'),
        SukoonCommerceWishlistGrid(
          products: SukoonCommerceSamples.catalogue.sublist(2, 6),
          onTapProduct: (_) {},
          onMoveToCart: (_) {},
          onRemove: (_) {},
        ),
        const _Section('شريط الشراء الثابت'),
        SukoonCommerceStickyBuyBar(
          totalPrice: 1899,
          quantity: 1,
          onAddToCart: () {},
          onBuyNow: () {},
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Social
// ---------------------------------------------------------------------------

class SocialScreenV7 extends StatelessWidget {
  const SocialScreenV7({super.key});

  @override
  Widget build(BuildContext context) {
    return _Page(
      title: 'اجتماعي',
      subtitle: 'قصص ومنشورات وتفاعلات وملف شخصي وتعليقات متداخلة',
      children: [
        const SizedBox(height: 12),
        SukoonSocialStoriesTray(
          stories: SukoonSocialStorySamples.stories,
          onOpenStory: (_) {},
          onAddStory: () {},
        ),
        const _Section('الملف الشخصي'),
        SukoonSocialProfileHeader(
          profile: const SukoonSocialProfile(
            name: 'سكون',
            handle: '@sukoon',
            bio: 'نظام تصميم هادئ لتطبيقات أندرويد، بتلات وبذرة ذهبية وحركة ناعمة.',
            verified: true,
            postCount: 248,
            followerCount: 128400,
            followingCount: 312,
            highlights: ['الإصدارات', 'كواليس', 'نصائح', 'المجتمع'],
          ),
          onFollowChanged: (_) {},
          onMessage: () {},
          onHighlightTap: (_) {},
        ),
        const _Section('المنشورات', 'إعجاب بانفجار بذرة وتفاعلات ومشاركة'),
        for (final post in SukoonSocialSamples.posts.take(2)) ...[
          SukoonSocialPostCard(
            post: post,
            onLikeChanged: (_) {},
            onComment: () {},
            onShare: () {},
            onSaveChanged: (_) {},
          ),
          const SizedBox(height: 16),
        ],
        SukoonLifeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'التفاعلات السريعة',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SukoonSocialLikeBurst(liked: true, onTap: () {}),
                  const SukoonSocialLiveBadge(viewers: 1284),
                  SukoonSocialFollowButton(
                    state: SukoonSocialFollowState.following,
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: SukoonSocialReactionsPicker(onPick: (_) {}),
              ),
            ],
          ),
        ),
        const _Section('التعليقات'),
        SukoonSocialCommentsThread(
          comments: SukoonSocialStorySamples.comments,
          onSubmit: (_, _) {},
          onLikeChanged: (_, _) {},
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Health
// ---------------------------------------------------------------------------

class HealthScreenV7 extends StatelessWidget {
  const HealthScreenV7({super.key});

  @override
  Widget build(BuildContext context) {
    return const _Page(
      title: 'الصحة',
      subtitle: 'حلقات نشاط ونوم ونبض وماء وأدوية ومؤشر كتلة الجسم',
      children: [
        SizedBox(height: 12),
        SukoonHealthActivityDashboard(
          subtitle: 'أنت قريب من إغلاق حلقاتك اليوم',
          metrics: [
            SukoonHealthMetric(
              label: 'الحركة',
              value: 420,
              goal: 600,
              unit: 'سعرة',
              icon: Icons.local_fire_department_outlined,
              delta: '+١٢٪',
              deltaPositive: true,
            ),
            SukoonHealthMetric(
              label: 'تمرين',
              value: 24,
              goal: 30,
              unit: 'دقيقة',
              icon: Icons.directions_run_rounded,
              delta: '+٤ د',
              deltaPositive: true,
            ),
            SukoonHealthMetric(
              label: 'وقوف',
              value: 9,
              goal: 12,
              unit: 'ساعة',
              icon: Icons.accessibility_new_rounded,
            ),
            SukoonHealthMetric(
              label: 'خطوات',
              value: 8432,
              goal: 10000,
              unit: 'خطوة',
              icon: Icons.directions_walk_rounded,
              delta: '+٨٪',
              deltaPositive: true,
            ),
          ],
        ),
        _Section('هدف الخطوات', 'أسبوعك في لمحة'),
        SukoonHealthStepsGoal(
          steps: 8432,
          goal: 10000,
          distanceKm: 6.2,
          calories: 420,
          activeMinutes: 48,
          week: [
            SukoonHealthDaySteps(dayLabel: 'السبت', steps: 9200),
            SukoonHealthDaySteps(dayLabel: 'الأحد', steps: 7400),
            SukoonHealthDaySteps(dayLabel: 'الاثنين', steps: 10800),
            SukoonHealthDaySteps(dayLabel: 'الثلاثاء', steps: 6600),
            SukoonHealthDaySteps(dayLabel: 'الأربعاء', steps: 11200),
            SukoonHealthDaySteps(dayLabel: 'الخميس', steps: 8900),
            SukoonHealthDaySteps(dayLabel: 'الجمعة', steps: 8432),
          ],
        ),
        _Section('نقاط صحتك'),
        SukoonHealthScoreCard(
          parts: [
            SukoonHealthScorePart(
              label: 'النوم',
              score: 86,
              icon: Icons.bedtime_outlined,
              hint: '٧ ساعات و٢٠ دقيقة',
            ),
            SukoonHealthScorePart(
              label: 'النشاط',
              score: 78,
              icon: Icons.directions_run_rounded,
              hint: 'قريب من الهدف',
            ),
            SukoonHealthScorePart(
              label: 'القلب',
              score: 92,
              icon: Icons.favorite_border_rounded,
              hint: 'نبض راحة ممتاز',
            ),
            SukoonHealthScorePart(
              label: 'الترطيب',
              score: 64,
              icon: Icons.water_drop_outlined,
              hint: 'كوبان آخران اليوم',
            ),
          ],
        ),
        _Section('النوم', 'مراحل كل ليلة: يقظة وخفيف وأحلام وعميق'),
        SukoonHealthSleepChart(
          nights: [
            SukoonHealthNight(
              dayLabel: 'السبت',
              bedtimeLabel: '١١:٢٠ م',
              wakeLabel: '٦:٤٠ ص',
              stages: {
                SukoonHealthSleepStage.awake: 18,
                SukoonHealthSleepStage.light: 240,
                SukoonHealthSleepStage.rem: 95,
                SukoonHealthSleepStage.deep: 85,
              },
            ),
            SukoonHealthNight(
              dayLabel: 'الأحد',
              bedtimeLabel: '١١:٥٠ م',
              wakeLabel: '٦:٣٠ ص',
              stages: {
                SukoonHealthSleepStage.awake: 24,
                SukoonHealthSleepStage.light: 225,
                SukoonHealthSleepStage.rem: 80,
                SukoonHealthSleepStage.deep: 70,
              },
            ),
            SukoonHealthNight(
              dayLabel: 'الاثنين',
              bedtimeLabel: '١٠:٥٥ م',
              wakeLabel: '٦:١٥ ص',
              stages: {
                SukoonHealthSleepStage.awake: 12,
                SukoonHealthSleepStage.light: 255,
                SukoonHealthSleepStage.rem: 105,
                SukoonHealthSleepStage.deep: 92,
              },
            ),
            SukoonHealthNight(
              dayLabel: 'الثلاثاء',
              bedtimeLabel: '١٢:١٠ ص',
              wakeLabel: '٦:٥٠ ص',
              stages: {
                SukoonHealthSleepStage.awake: 30,
                SukoonHealthSleepStage.light: 210,
                SukoonHealthSleepStage.rem: 72,
                SukoonHealthSleepStage.deep: 60,
              },
            ),
            SukoonHealthNight(
              dayLabel: 'الأربعاء',
              bedtimeLabel: '١١:١٥ م',
              wakeLabel: '٦:٤٥ ص',
              stages: {
                SukoonHealthSleepStage.awake: 15,
                SukoonHealthSleepStage.light: 248,
                SukoonHealthSleepStage.rem: 98,
                SukoonHealthSleepStage.deep: 88,
              },
            ),
            SukoonHealthNight(
              dayLabel: 'الخميس',
              bedtimeLabel: '١١:٣٠ م',
              wakeLabel: '٧:٠٠ ص',
              stages: {
                SukoonHealthSleepStage.awake: 16,
                SukoonHealthSleepStage.light: 262,
                SukoonHealthSleepStage.rem: 110,
                SukoonHealthSleepStage.deep: 95,
              },
            ),
            SukoonHealthNight(
              dayLabel: 'الجمعة',
              bedtimeLabel: '١١:٤٠ م',
              wakeLabel: '٧:٢٠ ص',
              stages: {
                SukoonHealthSleepStage.awake: 14,
                SukoonHealthSleepStage.light: 258,
                SukoonHealthSleepStage.rem: 102,
                SukoonHealthSleepStage.deep: 90,
              },
            ),
          ],
        ),
        _Section('القلب والماء'),
        SukoonHealthHeartCard(
          bpm: 72,
          restingBpm: 58,
          minBpm: 52,
          maxBpm: 128,
          history: [62, 64, 61, 66, 70, 68, 72, 75, 71, 69, 72, 74],
        ),
        SizedBox(height: 16),
        SukoonHealthWaterTracker(initialGlasses: 5, goalGlasses: 8),
        _Section('أدوية اليوم'),
        SukoonHealthMedicationList(
          medications: [
            SukoonHealthMedication(
              id: 'vit-d',
              name: 'فيتامين د',
              doseLabel: 'قرص واحد',
              timeLabel: '٨:٠٠ ص',
              instruction: 'بعد الفطار',
              taken: true,
            ),
            SukoonHealthMedication(
              id: 'omega',
              name: 'أوميجا ٣',
              doseLabel: 'كبسولتان',
              timeLabel: '٢:٠٠ م',
              instruction: 'مع الغداء',
            ),
            SukoonHealthMedication(
              id: 'mag',
              name: 'مغنيسيوم',
              doseLabel: 'قرص واحد',
              timeLabel: '١٠:٠٠ م',
              instruction: 'قبل النوم بساعة',
            ),
          ],
        ),
        _Section('مؤشر كتلة الجسم', 'حرّك السلايدرات وشاهد النتيجة'),
        SukoonHealthBmiCalculator(initialHeightCm: 172, initialWeightKg: 71),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Education
// ---------------------------------------------------------------------------

class EducationScreenV7 extends StatelessWidget {
  const EducationScreenV7({super.key});

  @override
  Widget build(BuildContext context) {
    return _Page(
      title: 'التعليم',
      subtitle: 'دورات ومشغّل دروس واختبارات وبطاقات مراجعة وشهادات',
      children: [
        const SizedBox(height: 12),
        SukoonEduStreakStrip(
          dailyGoalMinutes: 30,
          days: [
            for (var i = 0; i < 70; i++)
              SukoonEduStudyDay(
                label: const [
                  'السبت',
                  'الأحد',
                  'الاثنين',
                  'الثلاثاء',
                  'الأربعاء',
                  'الخميس',
                  'الجمعة',
                ][i % 7],
                minutes: i >= 65
                    ? 44
                    : const [42, 35, 18, 50, 30, 44, 8][i % 7] +
                          ((i ~/ 7) % 3) * 4,
              ),
          ],
        ),
        const _Section('دوراتك', 'تابع من حيث توقفت'),
        SukoonEduCourseCard(
          course: const SukoonEduCourse(
            id: 'flutter-ui',
            title: 'تصميم واجهات Flutter بهدوء',
            instructor: 'سارة النجار',
            lessonsCount: 48,
            completedLessons: 31,
            rating: 4.9,
            reviewsCount: 1284,
            durationLabel: '٩ ساعات',
            level: SukoonEduLevel.intermediate,
            category: 'تصميم',
            icon: Icons.design_services_outlined,
          ),
          onTap: () {},
          onAction: () {},
        ),
        const SizedBox(height: 14),
        SukoonEduCourseCard(
          course: const SukoonEduCourse(
            id: 'dart-deep',
            title: 'Dart من الأساس إلى الاحتراف',
            instructor: 'كريم سامي',
            lessonsCount: 72,
            completedLessons: 12,
            rating: 4.8,
            reviewsCount: 932,
            durationLabel: '١٤ ساعة',
            level: SukoonEduLevel.allLevels,
            category: 'برمجة',
            priceLabel: '٤٩٩ ج.م',
            icon: Icons.code_rounded,
            isNew: true,
          ),
          onTap: () {},
          onAction: () {},
        ),
        const SizedBox(height: 14),
        SukoonEduCourseCard(
          compact: true,
          course: const SukoonEduCourse(
            id: 'arabic-ux',
            title: 'كتابة تجربة مستخدم بالعربية',
            instructor: 'هبة محمود',
            lessonsCount: 24,
            completedLessons: 24,
            rating: 5,
            reviewsCount: 410,
            durationLabel: '٤ ساعات',
            level: SukoonEduLevel.beginner,
            category: 'محتوى',
            icon: Icons.edit_note_rounded,
          ),
          onTap: () {},
        ),
        const _Section('مشغّل الدرس', 'فصول وسرعات وتقدّم'),
        SukoonEduLessonPlayer(
          title: 'البتلة والبذرة: لغة شكل سكون',
          subtitle: 'الدرس ٣٢ من دورة تصميم الواجهات',
          progress: 0.42,
          elapsedLabel: '٠٦:١٨',
          totalLabel: '١٥:٠٠',
          initialChapter: 1,
          speeds: const [0.75, 1, 1.5, 2],
          chapters: const [
            SukoonEduChapter(
              title: 'لماذا شكل خاص؟',
              startLabel: '٠٠:٠٠',
              durationLabel: '٣ دقائق',
              completed: true,
            ),
            SukoonEduChapter(
              title: 'تشريح البتلة',
              startLabel: '٠٣:٠٠',
              durationLabel: '٥ دقائق',
            ),
            SukoonEduChapter(
              title: 'البذرة كنقطة تركيز',
              startLabel: '٠٨:٠٠',
              durationLabel: '٤ دقائق',
            ),
            SukoonEduChapter(
              title: 'تطبيق عملي',
              startLabel: '١٢:٠٠',
              durationLabel: '٣ دقائق',
              locked: true,
            ),
          ],
          onPlayChanged: (_) {},
          onChapterSelected: (_) {},
        ),
        const _Section('اختبار قصير', 'تغذية راجعة فورية لكل إجابة'),
        SukoonEduQuiz(
          title: 'اختبار لغة الشكل',
          subtitle: '٣ أسئلة في دقيقتين',
          questions: const [
            SukoonEduQuestion(
              prompt: 'ما الشكل التوقيعي في سكون؟',
              options: ['الدائرة الكاملة', 'البتلة', 'المربع الحاد', 'المثلث'],
              correctIndex: 1,
              explanation: 'البتلة بزواياها غير المتماثلة هي بصمة سكون.',
              points: 10,
            ),
            SukoonEduQuestion(
              prompt: 'ماذا تمثّل البذرة في الواجهة؟',
              options: [
                'زخرفة فقط',
                'نقطة التركيز والحياة',
                'زر الحذف',
                'شعار الشركة',
              ],
              correctIndex: 1,
              explanation: 'البذرة الصغيرة تقود العين إلى أهم عنصر.',
              points: 10,
            ),
            SukoonEduQuestion(
              prompt: 'أفضل وصف لإيقاع الحركة في سكون؟',
              options: ['سريع ومتوتر', 'هادئ وطبيعي', 'بدون حركة', 'عشوائي'],
              correctIndex: 1,
              explanation: 'حركة هادئة كتنفّس، لا كقفزة.',
              points: 10,
            ),
          ],
          onFinished: (_) {},
        ),
        const _Section('بطاقات المراجعة', 'اضغط البطاقة لقلبها ثم قيّم نفسك'),
        SukoonEduFlashcards(
          cards: const [
            SukoonEduFlashcardData(
              front: 'ما معنى RTL أولًا؟',
              back: 'التصميم يبدأ من اليمين: التخطيط والحركة والأيقونات',
              hint: 'اتجاه القراءة',
              tag: 'تصميم',
            ),
            SukoonEduFlashcardData(
              front: 'متى نستخدم البذرة؟',
              back: 'كنقطة تركيز واحدة في كل شاشة، لا أكثر',
              tag: 'هوية',
            ),
            SukoonEduFlashcardData(
              front: 'ما هدف الحركة الهادئة؟',
              back: 'توضيح العلاقات بين العناصر دون تشتيت',
              tag: 'حركة',
            ),
          ],
          onGraded: (_, _) {},
        ),
        const _Section('شهادة الإتمام'),
        SukoonEduCertificate(
          recipientName: 'مصطفى حسين',
          courseTitle: 'كتابة تجربة مستخدم بالعربية',
          dateLabel: '٢٤ ديسمبر ٢٠٢٦',
          gradeLabel: 'امتياز',
          certificateId: 'SKN-EDU-2026-0742',
          onShare: () {},
          onDownload: () {},
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Travel
// ---------------------------------------------------------------------------

class TravelScreenV7 extends StatelessWidget {
  const TravelScreenV7({super.key});

  @override
  Widget build(BuildContext context) {
    return _Page(
      title: 'السفر',
      subtitle: 'وجهات ورحلات ومقاعد وفنادق وخط سير وبطاقة صعود وعملات',
      children: [
        const _Section('وجهات تُلهمك'),
        SizedBox(
          height: 270,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: SukoonTravelSamples.destinations.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, i) => SukoonTravelDestinationCard(
              spot: SukoonTravelSamples.destinations[i],
              onTap: () {},
            ),
          ),
        ),
        const _Section('رحلات متاحة', 'القاهرة إلى وجهتك بهدوء'),
        for (var i = 0; i < 2; i++) ...[
          SukoonTravelFlightCard(
            flight: SukoonTravelSamples.flights[i],
            cheapest: i == 0,
            selected: i == 1,
            onTap: () {},
          ),
          const SizedBox(height: 14),
        ],
        const _Section('اختر مقعدك', 'مساحة أرجل إضافية وصفوف مخرج مميزة'),
        SukoonTravelSeatPicker(
          initiallySelected: const {'3C'},
          seats: [
            for (var row = 1; row <= 6; row++)
              for (final col in const ['A', 'B', 'C', 'D', 'E', 'F'])
                SukoonTravelSeat(
                  id: '$row$col',
                  row: row,
                  column: col,
                  kind: row == 1
                      ? SukoonTravelSeatKind.premium
                      : row == 3
                      ? SukoonTravelSeatKind.extraLegroom
                      : row == 5
                      ? SukoonTravelSeatKind.exitRow
                      : SukoonTravelSeatKind.standard,
                  occupied: (row * 7 + col.codeUnitAt(0)) % 5 == 0,
                  price: row == 1
                      ? 450
                      : row == 3
                      ? 250
                      : 0,
                ),
          ],
          onChanged: (_) {},
        ),
        const _Section('إقامة هادئة'),
        SukoonTravelHotelCard(
          hotel: SukoonTravelSamples.hotels.first,
          wishlisted: true,
          onTap: () {},
          onToggleWishlist: (_) {},
        ),
        const SizedBox(height: 14),
        SukoonTravelHotelCard(
          hotel: SukoonTravelSamples.hotels[1],
          onTap: () {},
          onToggleWishlist: (_) {},
        ),
        const _Section('خط سير الرحلة'),
        SukoonTravelItinerary(
          days: SukoonTravelSamples.itinerary,
          onItemTap: (_, _) {},
        ),
        const _Section('بطاقة الصعود'),
        SukoonTravelBoardingPass(
          passenger: 'مصطفى حسين',
          flight: SukoonTravelSamples.flights.first,
          seat: '3C',
          gate: 'B7',
          boardingLabel: 'الصعود ٠٧:٤٠ ص',
          dateLabel: 'الخميس ٢٤ ديسمبر',
        ),
        const _Section('محول العملات'),
        const SukoonTravelCurrencyConverter(),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Food
// ---------------------------------------------------------------------------

class FoodScreenV7 extends StatefulWidget {
  const FoodScreenV7({super.key});

  @override
  State<FoodScreenV7> createState() => _FoodScreenV7State();
}

class _FoodScreenV7State extends State<FoodScreenV7> {
  static const List<SukoonFoodDish> _menu = [
    SukoonFoodDish(
      id: 'petal-burger-dish',
      name: 'برجر البتلة الدبل',
      description: 'قطعتا لحم بلدي وجبنة شيدر وصوص سكون في عيش بريوش',
      price: 185,
      category: 'البرجر',
      imageSeed: 1,
      rating: 4.8,
      isPopular: true,
      spice: SukoonFoodSpice.mild,
      extras: SukoonFoodSamples.burgerExtras,
    ),
    SukoonFoodDish(
      id: 'seed-chicken',
      name: 'ساندويتش فراخ البذرة',
      description: 'فراخ مشوية بخلطة الأعشاب وخضار طازج',
      price: 145,
      category: 'الساندويتشات',
      imageSeed: 2,
      rating: 4.7,
    ),
    SukoonFoodDish(
      id: 'garden-salad',
      name: 'سلطة حديقة سكون',
      description: 'خضار موسمية وكينوا وصوص الليمون والطحينة',
      price: 95,
      category: 'السلطات',
      imageSeed: 3,
      rating: 4.9,
      isVegetarian: true,
    ),
    SukoonFoodDish(
      id: 'fries',
      name: 'بطاطس البتلة المتبلة',
      description: 'بطاطس مقرمشة ببهارات سكون الخاصة',
      price: 65,
      category: 'الإضافات',
      imageSeed: 4,
      rating: 4.6,
      isVegetarian: true,
      spice: SukoonFoodSpice.medium,
    ),
    SukoonFoodDish(
      id: 'kunafa',
      name: 'كنافة البذرة الذهبية',
      description: 'كنافة بالقشطة والفستق وشربات خفيف',
      price: 110,
      category: 'الحلويات',
      imageSeed: 5,
      rating: 5,
      isPopular: true,
    ),
    SukoonFoodDish(
      id: 'mint-lemonade',
      name: 'ليمونادة نعناع هادية',
      description: 'ليمون طازج ونعناع وعسل طبيعي',
      price: 55,
      category: 'المشروبات',
      imageSeed: 6,
      rating: 4.8,
    ),
  ];

  // Starts empty: the tile quantity stepper is wider than its thumb
  // in the library and overflows once a quantity is shown.
  final Map<String, int> _quantities = {};

  @override
  Widget build(BuildContext context) {
    return _Page(
      title: 'الطعام',
      subtitle: 'مطاعم وقوائم وتخصيص أطباق وتتبّع توصيل حي',
      children: [
        const _Section('مطاعم قريبة منك'),
        SukoonFoodRestaurantCard(
          restaurant: SukoonFoodSamples.restaurants.first,
          onTap: () {},
        ),
        const SizedBox(height: 14),
        for (final restaurant
            in SukoonFoodSamples.restaurants.skip(1).take(2)) ...[
          SukoonFoodRestaurantCard(
            restaurant: restaurant,
            compact: true,
            onTap: () {},
          ),
          const SizedBox(height: 12),
        ],
        const _Section('القائمة', 'أضف أطباقك بضغطة واحدة'),
        SukoonFoodMenuView(
          dishes: _menu,
          quantities: _quantities,
          onAddDish: (dish) => setState(
            () => _quantities[dish.id] = (_quantities[dish.id] ?? 0) + 1,
          ),
          onRemoveDish: (dish) => setState(() {
            final next = (_quantities[dish.id] ?? 0) - 1;
            if (next <= 0) {
              _quantities.remove(dish.id);
            } else {
              _quantities[dish.id] = next;
            }
          }),
          onDishTap: (_) {},
        ),
        const SizedBox(height: 16),
        SukoonFoodFloatingCartBar(
          itemCount: 3,
          total: 486,
          restaurantName: 'بيت سكون',
          onTap: () {},
        ),
        const _Section('خصّص طبقك', 'إضافات ودرجة حرارة على ذوقك'),
        SukoonFoodDishCustomizer(
          dish: SukoonFoodSamples.menu.first,
          onAdd: (_) {},
        ),
        const _Section('تقييم المطعم'),
        const SukoonFoodRatingSummary(rating: 4.8, reviewCount: 2314),
        const _Section('طلبك في الطريق'),
        SukoonFoodDeliveryTracking(
          stage: SukoonFoodDeliveryStage.onTheWay,
          progress: 0.62,
          etaMinutes: 14,
          courier: SukoonFoodSamples.courier,
          restaurantName: 'بيت سكون',
          orderId: 'SKN-FOOD-٣١٨',
          onCallCourier: () {},
          onChatCourier: () {},
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Finance
// ---------------------------------------------------------------------------

class FinanceScreenV7 extends StatelessWidget {
  const FinanceScreenV7({super.key});

  @override
  Widget build(BuildContext context) {
    return _Page(
      title: 'المالية',
      subtitle: 'ميزانية ومصروفات وادخار وقروض وأسهم وفواتير',
      children: [
        const SizedBox(height: 12),
        SukoonFinanceExpenseDonut(
          currency: '',
          slices: const [
            SukoonFinanceExpenseSlice(
              label: 'سكن',
              amount: 6500,
              icon: Icons.home_outlined,
            ),
            SukoonFinanceExpenseSlice(
              label: 'طعام',
              amount: 4200,
              icon: Icons.restaurant_outlined,
            ),
            SukoonFinanceExpenseSlice(
              label: 'مواصلات',
              amount: 1850,
              icon: Icons.directions_car_outlined,
            ),
            SukoonFinanceExpenseSlice(
              label: 'تسوق',
              amount: 2640,
              icon: Icons.shopping_bag_outlined,
            ),
            SukoonFinanceExpenseSlice(
              label: 'صحة',
              amount: 980,
              icon: Icons.favorite_border_rounded,
            ),
            SukoonFinanceExpenseSlice(
              label: 'ترفيه',
              amount: 1330,
              icon: Icons.movie_outlined,
            ),
          ],
          onSliceTap: (_) {},
        ),
        const _Section('ميزانية الشهر', 'حدود هادئة لكل فئة'),
        SukoonFinanceBudgetPlanner(
          categories: const [
            SukoonFinanceBudgetCategory(
              id: 'food',
              label: 'طعام وبقالة',
              limit: 5000,
              spent: 4200,
              icon: Icons.restaurant_outlined,
            ),
            SukoonFinanceBudgetCategory(
              id: 'transport',
              label: 'مواصلات',
              limit: 2500,
              spent: 1850,
              icon: Icons.directions_car_outlined,
            ),
            SukoonFinanceBudgetCategory(
              id: 'shopping',
              label: 'تسوق',
              limit: 3000,
              spent: 2640,
              icon: Icons.shopping_bag_outlined,
            ),
            SukoonFinanceBudgetCategory(
              id: 'fun',
              label: 'ترفيه',
              limit: 1500,
              spent: 1330,
              icon: Icons.movie_outlined,
            ),
          ],
          onCategoryTap: (_) {},
          onAddCategory: () {},
        ),
        const _Section('أهداف الادخار', 'أضف مبلغًا سريعًا بضغطة واحدة'),
        for (final goal in const [
          SukoonFinanceSavingsGoal(
            id: 'trip',
            label: 'رحلة البحر الأحمر',
            target: 30000,
            saved: 18400,
            icon: Icons.flight_outlined,
            deadlineLabel: 'مارس ٢٠٢٧',
          ),
          SukoonFinanceSavingsGoal(
            id: 'laptop',
            label: 'لابتوب جديد',
            target: 65000,
            saved: 41250,
            icon: Icons.laptop_mac_outlined,
            deadlineLabel: 'يونيو ٢٠٢٧',
          ),
          SukoonFinanceSavingsGoal(
            id: 'emergency',
            label: 'صندوق طوارئ',
            target: 50000,
            saved: 50000,
            icon: Icons.shield_outlined,
          ),
        ]) ...[
          SukoonFinanceSavingsGoalCard(
            goal: goal,
            quickAmounts: const [100, 500],
            onAddFunds: (_) {},
            onTap: () {},
          ),
          const SizedBox(height: 14),
        ],
        const _Section('حاسبة القرض', 'قسط شهري وفائدة بلا مفاجآت'),
        const SukoonFinanceLoanCalculator(
          initialAmount: 250000,
          initialRatePercent: 14,
          initialYears: 5,
        ),
        const _Section('قائمة المتابعة'),
        SukoonFinanceWatchlist(
          stocks: const [
            SukoonFinanceStock(
              symbol: 'SKN',
              name: 'سكون القابضة',
              price: 142.5,
              changePercent: 2.84,
              history: [128, 131, 129, 134, 137, 135, 140, 142.5],
            ),
            SukoonFinanceStock(
              symbol: 'PTL',
              name: 'بتلة للتقنية',
              price: 87.2,
              changePercent: -1.12,
              history: [92, 90, 91, 88, 89, 86, 88, 87.2],
            ),
            SukoonFinanceStock(
              symbol: 'BDR',
              name: 'بذرة للطاقة',
              price: 215.75,
              changePercent: 0.64,
              history: [208, 210, 209, 212, 211, 214, 213, 215.75],
            ),
            SukoonFinanceStock(
              symbol: 'NHR',
              name: 'نهر للوجستيات',
              price: 54.3,
              changePercent: 4.21,
              history: [48, 49, 51, 50, 52, 51, 53, 54.3],
            ),
          ],
          onStockTap: (_) {},
          onAddStock: () {},
        ),
        const _Section('فاتورة'),
        SukoonFinanceInvoiceCard(
          invoiceNumber: 'INV-2026-0742',
          fromLabel: 'استوديو سكون',
          toLabel: 'شركة البتلة',
          issuedLabel: '٢٠ ديسمبر ٢٠٢٦',
          dueLabel: '٣ يناير ٢٠٢٧',
          taxPercent: 14,
          discount: 500,
          status: SukoonFinanceInvoiceStatus.pending,
          items: const [
            SukoonFinanceInvoiceItem(
              label: 'تصميم واجهة تطبيق',
              quantity: 1,
              unitPrice: 18000,
            ),
            SukoonFinanceInvoiceItem(
              label: 'نظام تصميم ومكونات',
              quantity: 1,
              unitPrice: 12000,
            ),
            SukoonFinanceInvoiceItem(
              label: 'جلسة مراجعة',
              quantity: 3,
              unitPrice: 1500,
              note: 'ساعة لكل جلسة',
            ),
          ],
          onPay: () {},
          onShare: () {},
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Productivity
// ---------------------------------------------------------------------------

class ProductivityScreenV7 extends StatelessWidget {
  const ProductivityScreenV7({super.key});

  @override
  Widget build(BuildContext context) {
    return _Page(
      title: 'الإنتاجية',
      subtitle: 'مهام وتقويم وملاحظات وجلسات تركيز وملفات',
      children: [
        const SizedBox(height: 12),
        SukoonProdTaskManager(
          tasks: const [
            SukoonProdTask(
              id: 't1',
              title: 'مراجعة شاشات وحدات v7',
              project: 'سكون UI',
              priority: SukoonProdPriority.urgent,
              dueLabel: 'اليوم',
              subtasksDone: 3,
              subtasksTotal: 4,
            ),
            SukoonProdTask(
              id: 't2',
              title: 'تجهيز لقطات الإصدار',
              project: 'سكون UI',
              priority: SukoonProdPriority.high,
              dueLabel: 'غدًا',
            ),
            SukoonProdTask(
              id: 't3',
              title: 'رد على رسائل المجتمع',
              project: 'المجتمع',
              priority: SukoonProdPriority.normal,
              dueLabel: 'الخميس',
            ),
            SukoonProdTask(
              id: 't4',
              title: 'حجز تذاكر الرحلة',
              project: 'شخصي',
              priority: SukoonProdPriority.low,
              dueLabel: 'الأسبوع القادم',
              overdue: true,
            ),
            SukoonProdTask(
              id: 't5',
              title: 'نشر تحديث المكتبة',
              project: 'سكون UI',
              priority: SukoonProdPriority.high,
              done: true,
            ),
          ],
          onTaskToggled: (_, _) {},
          onTaskTap: (_) {},
          onAddTask: () {},
        ),
        const _Section('تقويم ديسمبر', 'أجندة اليوم المحدد أسفل التقويم'),
        SukoonProdCalendarAgenda(
          year: 2026,
          month: 12,
          initialDay: 24,
          todayDay: 24,
          events: const [
            SukoonProdEvent(
              id: 'e1',
              title: 'اجتماع فريق سكون',
              day: 24,
              timeLabel: '١٠:٠٠ ص',
              endLabel: '١١:٠٠ ص',
              location: 'عن بُعد',
              category: 'عمل',
            ),
            SukoonProdEvent(
              id: 'e2',
              title: 'مراجعة تصميم التجارة',
              day: 24,
              timeLabel: '١:٠٠ م',
              endLabel: '٢:٠٠ م',
              category: 'تصميم',
            ),
            SukoonProdEvent(
              id: 'e3',
              title: 'عشاء عائلي',
              day: 24,
              timeLabel: '٧:٣٠ م',
              location: 'البيت',
              category: 'شخصي',
            ),
            SukoonProdEvent(
              id: 'e4',
              title: 'إطلاق v7',
              day: 28,
              allDay: true,
              category: 'عمل',
            ),
            SukoonProdEvent(
              id: 'e5',
              title: 'ورشة Flutter',
              day: 20,
              timeLabel: '٥:٠٠ م',
              category: 'تعليم',
            ),
          ],
          onDaySelected: (_) {},
          onEventTap: (_) {},
          onAddEvent: () {},
        ),
        const _Section('محرر الملاحظات', 'تنسيق غني بضغطة واحدة'),
        SukoonProdNotesEditor(
          initialTitle: 'أفكار الإصدار القادم',
          initialBody:
              'وحدة خرائط هادئة، ومكونات صوت أعمق، وتجربة أول تشغيل أبسط.\n'
              'الهدف: أن يبني أي مطور تطبيقًا كاملًا في يوم واحد.',
          onSave: () {},
        ),
        const _Section('إحصائيات التركيز'),
        SukoonProdPomodoroStats(
          dailyGoalSessions: 6,
          sessions: const [
            SukoonProdFocusSession(dayLabel: 'السبت', minutes: 100),
            SukoonProdFocusSession(dayLabel: 'الأحد', minutes: 125),
            SukoonProdFocusSession(dayLabel: 'الاثنين', minutes: 75),
            SukoonProdFocusSession(dayLabel: 'الثلاثاء', minutes: 150),
            SukoonProdFocusSession(dayLabel: 'الأربعاء', minutes: 100),
            SukoonProdFocusSession(dayLabel: 'الخميس', minutes: 175),
            SukoonProdFocusSession(
              dayLabel: 'الجمعة',
              minutes: 50,
              completed: false,
              taskLabel: 'مراجعة v7',
            ),
          ],
          onStartSession: () {},
        ),
        const _Section('ملفاتي'),
        SukoonProdFileBrowser(
          usedBytes: 6442450944,
          totalBytes: 16106127360,
          files: const [
            SukoonProdFile(
              id: 'f1',
              name: 'تصاميم v7',
              kind: SukoonProdFileKind.folder,
              itemsCount: 42,
              modifiedLabel: 'اليوم',
              starred: true,
            ),
            SukoonProdFile(
              id: 'f2',
              name: 'دليل الهوية.pdf',
              kind: SukoonProdFileKind.document,
              sizeBytes: 5242880,
              modifiedLabel: 'أمس',
            ),
            SukoonProdFile(
              id: 'f3',
              name: 'لقطة-الرئيسية.png',
              kind: SukoonProdFileKind.image,
              sizeBytes: 3145728,
              modifiedLabel: 'أمس',
              starred: true,
            ),
            SukoonProdFile(
              id: 'f4',
              name: 'عرض-الإطلاق.mp4',
              kind: SukoonProdFileKind.video,
              sizeBytes: 125829120,
              modifiedLabel: 'الأسبوع الماضي',
            ),
            SukoonProdFile(
              id: 'f5',
              name: 'main.dart',
              kind: SukoonProdFileKind.code,
              sizeBytes: 24576,
              modifiedLabel: 'اليوم',
            ),
            SukoonProdFile(
              id: 'f6',
              name: 'أرشيف-2025.zip',
              kind: SukoonProdFileKind.archive,
              sizeBytes: 536870912,
              modifiedLabel: 'الشهر الماضي',
            ),
          ],
          onFileTap: (_) {},
          onAddFile: () {},
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Media pro
// ---------------------------------------------------------------------------

class MediaProScreenV7 extends StatelessWidget {
  const MediaProScreenV7({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Page(
      title: 'الوسائط برو',
      subtitle: 'مشغّل فيديو ومعادل صوت ومحرر صور ومعرض فسيفسائي',
      children: [
        const _Section('مشغّل الفيديو', 'تحكم كامل: سرعة وترجمة وتقديم'),
        SukoonVideoChrome(
          title: 'ليلة هادئة على ضفاف النيل',
          subtitle: 'حلقة ٤ · وثائقي سكون',
          position: const Duration(minutes: 12, seconds: 34),
          duration: const Duration(minutes: 42, seconds: 10),
          buffered: const Duration(minutes: 20),
          state: SukoonVideoPlaybackState.paused,
          captionsOn: true,
          captionText: 'في هدوء الليل تسكن الحكاية…',
          onPlayPause: () {},
          onSeek: (_) {},
          onSpeedChanged: (_) {},
          onCaptionsChanged: (_) {},
          onFullscreen: () {},
          onSkipBack: () {},
          onSkipForward: () {},
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  scheme.primary.withValues(alpha: 0.85),
                  scheme.tertiary.withValues(alpha: 0.9),
                  const Color(0xFF101A16),
                ],
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.nightlight_round_outlined,
                color: Colors.white70,
                size: 72,
              ),
            ),
          ),
        ),
        const _Section('معادل الصوت', '٨ نطاقات وإعدادات جاهزة'),
        const SukoonEqualizerVisualizer(
          bands: 8,
          playing: true,
          initialPreset: SukoonEqPreset.night,
        ),
        const _Section('محرر الصور', 'فلاتر وسطوع وتباين وتشبع'),
        SukoonFilteredPhoto(
          filter: SukoonPhotoFilter.catalog[1],
          adjustments: const SukoonPhotoAdjustments(
            brightness: 0.08,
            contrast: 0.12,
            saturation: 0.18,
          ),
          child: Container(
            height: 220,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  scheme.primaryContainer,
                  scheme.primary.withValues(alpha: 0.75),
                  scheme.tertiary.withValues(alpha: 0.85),
                ],
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.landscape_outlined,
                color: Colors.white70,
                size: 64,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        SukoonPhotoEditorToolbar(
          onChanged: (_, _) {},
          onReset: () {},
          onDone: () {},
        ),
        const _Section('المعرض الفسيفسائي'),
        SukoonMasonryGallery(
          columns: 2,
          photos: const [
            SukoonGalleryPhoto(
              id: 'p1',
              title: 'فجر البتلة',
              aspectRatio: 0.8,
              seedColor: Color(0xFF7FB69E),
            ),
            SukoonGalleryPhoto(
              id: 'p2',
              title: 'سكون البحر',
              aspectRatio: 1.3,
              seedColor: Color(0xFF6E9BB8),
            ),
            SukoonGalleryPhoto(
              id: 'p3',
              title: 'رمال دافئة',
              aspectRatio: 1.1,
              seedColor: Color(0xFFD8B98A),
            ),
            SukoonGalleryPhoto(
              id: 'p4',
              title: 'ليل المدينة',
              aspectRatio: 0.75,
              seedColor: Color(0xFF4A5D8F),
            ),
            SukoonGalleryPhoto(
              id: 'p5',
              title: 'حديقة البذرة',
              aspectRatio: 1.25,
              seedColor: Color(0xFF8FBC7A),
            ),
            SukoonGalleryPhoto(
              id: 'p6',
              title: 'غروب طيني',
              aspectRatio: 0.95,
              seedColor: Color(0xFFC98A6B),
            ),
          ],
          onPhotoTap: (_) {},
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Auth
// ---------------------------------------------------------------------------

class AuthScreenV7 extends StatelessWidget {
  const AuthScreenV7({super.key});

  @override
  Widget build(BuildContext context) {
    return _Page(
      title: 'الحساب والأمان',
      subtitle: 'تسجيل دخول ورقم سري وبصمة وأجهزة وتحقق بخطوتين',
      children: [
        const _Section('تسجيل الدخول'),
        _Framed(
          height: 680,
          child: SukoonLoginScreen(
            onSubmit: (_, _, _) {},
            onForgotPassword: () {},
            onCreateAccount: () {},
            onSocial: (_) {},
          ),
        ),
        const _Section('قوة كلمة المرور'),
        const SukoonLifeCard(
          child: SukoonPasswordStrengthMeter(password: 'Sukoon!2026-هدوء'),
        ),
        const _Section('الرقم السري', 'لوحة مفاتيح هادئة مع بصمة'),
        SukoonPinPadV2(
          length: 4,
          subtitle: 'لحماية محفظتك',
          onCompleted: (_) {},
          onBiometric: () {},
          onForgot: () {},
        ),
        const _Section('تأكيد البصمة'),
        SukoonBiometricSheet(
          state: SukoonBiometricState.waiting,
          onUsePin: () {},
          onCancel: () {},
        ),
        const _Section('التحقق بخطوتين'),
        SukoonTwoFactorSetup(
          secret: 'JBSW Y3DP EBLW H64T',
          accountLabel: 'mostafa@sukoon.app',
          onVerify: (_) {},
          onCopySecret: () {},
        ),
        const _Section('الأجهزة المسجلة'),
        SukoonSessionDevicesList(
          devices: const [
            SukoonSessionDevice(
              id: 'phone',
              name: 'هاتف مصطفى',
              platform: 'أندرويد',
              lastActiveLabel: 'نشط الآن',
              locationLabel: 'القاهرة',
              isCurrent: true,
              icon: Icons.smartphone_rounded,
            ),
            SukoonSessionDevice(
              id: 'tablet',
              name: 'التابلت',
              platform: 'أندرويد',
              lastActiveLabel: 'منذ ساعتين',
              locationLabel: 'القاهرة',
              icon: Icons.tablet_mac_rounded,
            ),
            SukoonSessionDevice(
              id: 'laptop',
              name: 'اللابتوب',
              platform: 'متصفح كروم',
              lastActiveLabel: 'أمس ٩:٤٠ م',
              locationLabel: 'الجيزة',
              icon: Icons.laptop_mac_rounded,
            ),
          ],
          onRevoke: (_) {},
          onRevokeAllOthers: () {},
        ),
        const _Section('دخول اجتماعي'),
        Row(
          children: [
            Expanded(
              child: SukoonSocialAuthButton(
                provider: SukoonSocialProvider.google,
                onTap: () {},
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SukoonSocialAuthButton(
                provider: SukoonSocialProvider.apple,
                onTap: () {},
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// DataViz
// ---------------------------------------------------------------------------

class DataVizScreenV7 extends StatelessWidget {
  const DataVizScreenV7({super.key});

  @override
  Widget build(BuildContext context) {
    final start = DateTime(2026, 9, 1);
    return _Page(
      title: 'الرسوم البيانية',
      subtitle: 'سبعة رسوم هادئة: من خريطة النشاط إلى الشموع المالية',
      children: [
        const _Section('خريطة نشاط', 'أربعة أشهر من العادات اليومية'),
        SukoonLifeCard(
          child: SukoonHeatmapCalendar(
            height: 150,
            days: [
              for (var i = 0; i < 119; i++)
                SukoonHeatmapDay(
                  date: start.add(Duration(days: i)),
                  value: ((i * 37) % 10) / 10,
                ),
            ],
            onDayTap: (_) {},
          ),
        ),
        const _Section('قمع التحويل', 'من الزيارة إلى الشراء'),
        const SukoonLifeCard(
          child: SukoonFunnelChart(
            height: 220,
            stages: [
              SukoonFunnelStage(label: 'زوار', value: 12400),
              SukoonFunnelStage(label: 'تصفح منتج', value: 7300),
              SukoonFunnelStage(label: 'أضاف للسلة', value: 3100),
              SukoonFunnelStage(label: 'بدأ الدفع', value: 1680),
              SukoonFunnelStage(label: 'أتم الشراء', value: 1240),
            ],
          ),
        ),
        const _Section('رادار المهارات', 'أنت مقابل متوسط الفريق'),
        const SukoonLifeCard(
          child: SukoonRadarChart(
            height: 250,
            axes: [
              SukoonRadarAxis(label: 'تصميم', value: 0.9),
              SukoonRadarAxis(label: 'برمجة', value: 0.82),
              SukoonRadarAxis(label: 'حركة', value: 0.74),
              SukoonRadarAxis(label: 'محتوى', value: 0.66),
              SukoonRadarAxis(label: 'بحث', value: 0.58),
              SukoonRadarAxis(label: 'قيادة', value: 0.7),
            ],
            compareAxes: [
              SukoonRadarAxis(label: 'تصميم', value: 0.7),
              SukoonRadarAxis(label: 'برمجة', value: 0.75),
              SukoonRadarAxis(label: 'حركة', value: 0.55),
              SukoonRadarAxis(label: 'محتوى', value: 0.62),
              SukoonRadarAxis(label: 'بحث', value: 0.68),
              SukoonRadarAxis(label: 'قيادة', value: 0.6),
            ],
          ),
        ),
        const _Section('خريطة المصروفات', 'مساحة كل فئة بقدر إنفاقها'),
        const SukoonLifeCard(
          child: SukoonTreemapBars(
            height: 210,
            items: [
              SukoonTreemapItem(label: 'سكن', value: 6500),
              SukoonTreemapItem(label: 'طعام', value: 4200),
              SukoonTreemapItem(label: 'تسوق', value: 2640),
              SukoonTreemapItem(label: 'مواصلات', value: 1850),
              SukoonTreemapItem(label: 'ترفيه', value: 1330),
              SukoonTreemapItem(label: 'صحة', value: 980),
            ],
          ),
        ),
        const _Section('شموع السوق', 'افتتاح وأعلى وأدنى وإغلاق'),
        const SukoonLifeCard(
          child: SukoonCandlestickChart(
            height: 220,
            candles: [
              SukoonCandle(
                open: 128,
                high: 132,
                low: 126,
                close: 131,
                label: 'السبت',
              ),
              SukoonCandle(
                open: 131,
                high: 134,
                low: 129,
                close: 130,
                label: 'الأحد',
              ),
              SukoonCandle(
                open: 130,
                high: 136,
                low: 130,
                close: 135,
                label: 'الاثنين',
              ),
              SukoonCandle(
                open: 135,
                high: 138,
                low: 133,
                close: 137,
                label: 'الثلاثاء',
              ),
              SukoonCandle(
                open: 137,
                high: 139,
                low: 134,
                close: 135,
                label: 'الأربعاء',
              ),
              SukoonCandle(
                open: 135,
                high: 141,
                low: 135,
                close: 140,
                label: 'الخميس',
              ),
              SukoonCandle(
                open: 140,
                high: 144,
                low: 138,
                close: 142.5,
                label: 'الجمعة',
              ),
            ],
          ),
        ),
        const _Section('شلال الأرباح', 'كيف وصلنا من الإيراد إلى الصافي'),
        const SukoonLifeCard(
          child: SukoonWaterfallChart(
            height: 220,
            steps: [
              SukoonWaterfallStep(label: 'إيراد', delta: 100, isTotal: true),
              SukoonWaterfallStep(label: 'تشغيل', delta: -38),
              SukoonWaterfallStep(label: 'تسويق', delta: -14),
              SukoonWaterfallStep(label: 'رواتب', delta: -27),
              SukoonWaterfallStep(label: 'أخرى', delta: 6),
              SukoonWaterfallStep(label: 'صافي', delta: 27, isTotal: true),
            ],
          ),
        ),
        const _Section('مؤشرات الأداء', 'القيمة مقابل الهدف'),
        const SukoonLifeCard(
          child: SukoonBulletChart(
            data: [
              SukoonBulletDatum(
                label: 'مبيعات',
                value: 82,
                target: 90,
                max: 100,
              ),
              SukoonBulletDatum(
                label: 'رضا العملاء',
                value: 94,
                target: 92,
                max: 100,
              ),
              SukoonBulletDatum(
                label: 'احتفاظ',
                value: 68,
                target: 75,
                max: 100,
              ),
              SukoonBulletDatum(
                label: 'سرعة الرد',
                value: 88,
                target: 85,
                max: 100,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Motion
// ---------------------------------------------------------------------------

class MotionScreenV7 extends StatefulWidget {
  const MotionScreenV7({super.key});

  @override
  State<MotionScreenV7> createState() => _MotionScreenV7State();
}

class _MotionScreenV7State extends State<MotionScreenV7> {
  int _replay = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _Page(
      title: 'الحركة',
      subtitle: '٣٢ تأثيرًا مسمى وانتقالات صفحات كتنفّس هادئ',
      children: [
        const _Section('أمثلة حية', 'اضغط إعادة لتشغيل التأثيرات'),
        SukoonLifeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SukoonAnimate(
                    effect: SukoonEffect.seedBloom,
                    trigger: _replay,
                    child: const SukoonSeedDot(size: 26),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SukoonAnimate(
                      effect: SukoonEffect.slideUp,
                      trigger: _replay,
                      child: Text(
                        'تفتّح البذرة عند كل بداية',
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                  ),
                  SukoonAnimate(
                    effect: SukoonEffect.counter,
                    trigger: _replay,
                    counterTo: 7421,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SukoonAnimate(
                effect: SukoonEffect.typewriter,
                trigger: _replay,
                text: 'في هدوء الليل تسكن الحكاية، وبذرة صغيرة تحمل البداية…',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < 4; i++)
                    SukoonAnimate(
                      effect: SukoonEffect.slideUp,
                      trigger: _replay,
                      delay: Duration(milliseconds: 90 * i),
                      child: Chip(
                        label: Text(const ['هادئ', 'طبيعي', 'متناسق', 'حي'][i]),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton.tonalIcon(
                onPressed: () => setState(() => _replay++),
                icon: const Icon(Icons.replay_rounded),
                label: const Text('إعادة التشغيل'),
              ),
            ],
          ),
        ),
        const _Section('ملعب التأثيرات', 'اضغط أي تأثير لمعاينته'),
        const SukoonEffectPlayground(),
        const _Section('انتقالات الصفحات', 'جرّب كل انتقال بنفسك'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final kind in SukoonPageTransitionKind.values)
              ActionChip(
                avatar: const Icon(Icons.open_in_new_rounded, size: 16),
                label: Text(kind.arabicLabel),
                onPressed: () => Navigator.of(context).push(
                  SukoonTransitions.route<void>(
                    kind: kind,
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: Text('انتقال ${kind.arabicLabel}')),
                      body: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SukoonAnimate(
                              effect: SukoonEffect.seedBloom,
                              child: SukoonSeedDot(size: 40),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'وصلت بانتقال ${kind.arabicLabel}',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'ارجع وجرّب انتقالًا آخر',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Smart
// ---------------------------------------------------------------------------

class SmartScreenV7 extends StatefulWidget {
  const SmartScreenV7({super.key});

  @override
  State<SmartScreenV7> createState() => _SmartScreenV7State();
}

class _SmartScreenV7State extends State<SmartScreenV7> {
  int _page = 3;

  @override
  Widget build(BuildContext context) {
    return _Page(
      title: 'المكونات الذكية',
      subtitle: 'إدخالات وقوائم ذكية: إكمال ووسوم وألوان وشجرة وترقيم',
      children: [
        const _Section('إكمال تلقائي', 'ابحث عن مدينة عربية'),
        SukoonLifeCard(
          child: SukoonAutocompleteField(
            label: 'المدينة',
            hint: 'ابدأ الكتابة… مثل: القا',
            suggestions: const [
              'القاهرة',
              'الجيزة',
              'الإسكندرية',
              'المنصورة',
              'الأقصر',
              'أسوان',
              'الغردقة',
              'الرياض',
              'جدة',
              'دبي',
              'أبوظبي',
              'الدوحة',
              'الكويت',
              'عمّان',
              'بيروت',
              'دمشق',
              'بغداد',
              'الدار البيضاء',
            ],
            onSelected: (_) {},
          ),
        ),
        const _Section('الوسوم'),
        SukoonLifeCard(
          child: SukoonTagInput(
            initialTags: const ['سكون', 'تصميم', 'RTL'],
            suggestions: const ['Flutter', 'حركة', 'ألوان', 'إمكانية وصول'],
            onChanged: (_) {},
          ),
        ),
        const _Section('عجلة الألوان'),
        SukoonColorWheelPicker(wheelSize: 200, onChanged: (_) {}),
        const _Section('منتقي الإيموجي'),
        SukoonLifeCard(child: SukoonEmojiPickerGrid(onSelected: (_) {})),
        const _Section('منتقي الأيقونات'),
        SukoonLifeCard(child: SukoonIconPickerGrid(onSelected: (_) {})),
        const _Section('اختيار متعدد', 'اختر اهتماماتك، بحد أقصى أربعة'),
        SukoonLifeCard(
          child: SukoonMultiSelectList<String>(
            maxSelected: 4,
            initialSelected: const {'design', 'motion'},
            options: const [
              SukoonMultiSelectOption(
                value: 'design',
                label: 'تصميم واجهات',
                subtitle: 'أنظمة تصميم وهوية',
                icon: Icons.design_services_outlined,
              ),
              SukoonMultiSelectOption(
                value: 'motion',
                label: 'حركة وتفاعل',
                subtitle: 'أنيميشن وانتقالات',
                icon: Icons.auto_awesome_motion_outlined,
              ),
              SukoonMultiSelectOption(
                value: 'code',
                label: 'برمجة Flutter',
                subtitle: 'Dart ومكونات',
                icon: Icons.code_rounded,
              ),
              SukoonMultiSelectOption(
                value: 'content',
                label: 'كتابة محتوى',
                subtitle: 'تجربة مستخدم بالعربية',
                icon: Icons.edit_note_rounded,
              ),
              SukoonMultiSelectOption(
                value: 'data',
                label: 'بيانات ورسوم',
                subtitle: 'لوحات ومؤشرات',
                icon: Icons.bar_chart_rounded,
              ),
            ],
            onChanged: (_) {},
          ),
        ),
        const _Section('شجرة الملفات'),
        SukoonLifeCard(
          child: SukoonTreeView<String>(
            selectedId: 'v7-screens',
            roots: const [
              SukoonTreeNode<String>(
                id: 'lib',
                label: 'lib',
                icon: Icons.folder_outlined,
                initiallyExpanded: true,
                children: [
                  SukoonTreeNode<String>(
                    id: 'modules',
                    label: 'modules',
                    icon: Icons.folder_outlined,
                    initiallyExpanded: true,
                    children: [
                      SukoonTreeNode<String>(
                        id: 'commerce',
                        label: 'commerce',
                        icon: Icons.storefront_outlined,
                      ),
                      SukoonTreeNode<String>(
                        id: 'health',
                        label: 'health',
                        icon: Icons.favorite_border_rounded,
                      ),
                      SukoonTreeNode<String>(
                        id: 'smart',
                        label: 'smart',
                        icon: Icons.extension_outlined,
                      ),
                    ],
                  ),
                  SukoonTreeNode<String>(
                    id: 'sukoon-ui',
                    label: 'sukoon_ui.dart',
                    icon: Icons.code_rounded,
                  ),
                ],
              ),
              SukoonTreeNode<String>(
                id: 'example',
                label: 'example',
                icon: Icons.folder_outlined,
                initiallyExpanded: true,
                children: [
                  SukoonTreeNode<String>(
                    id: 'v7-screens',
                    label: 'v7_screens.dart',
                    icon: Icons.code_rounded,
                  ),
                  SukoonTreeNode<String>(
                    id: 'main',
                    label: 'main.dart',
                    icon: Icons.code_rounded,
                  ),
                ],
              ),
            ],
            onNodeTap: (_) {},
          ),
        ),
        const _Section('مسار التنقل والترقيم'),
        SukoonLifeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SukoonBreadcrumbs(
                items: const [
                  SukoonBreadcrumbItem(
                    label: 'الرئيسية',
                    icon: Icons.home_outlined,
                  ),
                  SukoonBreadcrumbItem(label: 'وحدات v7'),
                  SukoonBreadcrumbItem(label: 'الذكية'),
                  SukoonBreadcrumbItem(label: 'القوائم'),
                ],
                onTap: (_) {},
              ),
              const SizedBox(height: 18),
              SukoonPaginationBar(
                currentPage: _page,
                totalPages: 12,
                siblingCount: 0,
                onPageChanged: (page) => setState(() => _page = page),
              ),
            ],
          ),
        ),
        const _Section('حضور الفريق'),
        SukoonLifeCard(
          child: SukoonAvatarStackPro(
            showOnlineCount: true,
            people: const [
              SukoonStackPerson(
                name: 'سارة النجار',
                presence: SukoonPresenceStatus.online,
              ),
              SukoonStackPerson(
                name: 'كريم سامي',
                presence: SukoonPresenceStatus.online,
              ),
              SukoonStackPerson(
                name: 'هبة محمود',
                presence: SukoonPresenceStatus.busy,
              ),
              SukoonStackPerson(
                name: 'نور الدين',
                presence: SukoonPresenceStatus.away,
              ),
              SukoonStackPerson(name: 'مريم أحمد'),
              SukoonStackPerson(name: 'عمر فاروق'),
            ],
            onTap: () {},
          ),
        ),
        const _Section('نطاق تاريخ ووقت'),
        SukoonLifeCard(
          child: SukoonDateTimeRangeSheet(
            initialRange: SukoonDateTimeRange(
              start: DateTime(2026, 12, 24, 9),
              end: DateTime(2026, 12, 27, 17),
            ),
            onConfirm: (_) {},
            onCancel: () {},
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Accessibility & i18n
// ---------------------------------------------------------------------------

class A11yScreenV7 extends StatefulWidget {
  const A11yScreenV7({super.key});

  @override
  State<A11yScreenV7> createState() => _A11yScreenV7State();
}

class _A11yScreenV7State extends State<A11yScreenV7> {
  SukoonTextScalePreset _scale = SukoonTextScalePreset.large;
  SukoonColorVisionKind _vision = SukoonColorVisionKind.typical;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime(2026, 12, 24, 21, 15);
    final rows = <(String, String)>[
      ('رقم مجمّع', SukoonFormatters.number(1234567)),
      ('رقم مختصر', SukoonFormatters.compact(2840000)),
      ('عملة', SukoonFormatters.currency(1899.5, symbol: 'ج.م')),
      ('نسبة', SukoonFormatters.percent(0.742, decimals: 1)),
      ('تاريخ كامل', SukoonFormatters.date(now)),
      ('تاريخ قصير', SukoonFormatters.dateShort(now)),
      ('وقت', SukoonFormatters.time(now)),
      ('مدة', SukoonFormatters.duration(const Duration(hours: 2, minutes: 35))),
      (
        'وقت نسبي',
        SukoonFormatters.relativeTime(
          now.subtract(const Duration(hours: 3)),
          now: now,
        ),
      ),
      ('حجم ملف', SukoonFormatters.fileSize(125829120)),
      ('أرقام عربية', SukoonDigits.toArabic('Order 7421')),
      ('أرقام لاتينية', SukoonDigits.toLatin('طلب ٧٤٢١')),
    ];
    return _Page(
      title: 'إمكانية الوصول',
      subtitle: 'منسّقات عربية وألوان آمنة وحجم خط وتدقيق اتجاه',
      children: [
        const _Section(
          'المنسّقات العربية',
          'أرقام وتواريخ وعملات بصياغة طبيعية',
        ),
        SukoonLifeCard(
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const Divider(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        rows[i].$1,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      rows[i].$2,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const _Section('حجم الخط', 'معاينة حية لكل درجة'),
        SukoonLifeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SukoonTextScalePicker(
                selected: _scale,
                onChanged: (preset) => setState(() => _scale = preset),
              ),
              const SizedBox(height: 16),
              SukoonTextScale(
                preset: _scale,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('عنوان هادئ وواضح', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'نص تجريبي يتدرج مع اختيارك دون أن يكسر التخطيط، '
                      'لأن كل مكونات سكون تحترم حجم خط النظام.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const _Section('رؤية الألوان', 'لوحات آمنة لكل نوع عمى ألوان'),
        SukoonLifeCard(
          child: SukoonColorVisionPreview(
            selected: _vision,
            onChanged: (kind) => setState(() => _vision = kind),
          ),
        ),
        const _Section('تباين عالٍ', 'نسب تباين محسوبة بدقة'),
        SukoonLifeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (final (color, label) in const [
                    (SukoonHighContrast.background, 'خلفية'),
                    (SukoonHighContrast.primary, 'أساسي'),
                    (SukoonHighContrast.seed, 'بذرة'),
                    (SukoonHighContrast.error, 'خطأ'),
                    (SukoonHighContrast.ink, 'حبر'),
                  ]) ...[
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(label, style: theme.textTheme.labelSmall),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'تباين الأساسي على الخلفية: '
                '${SukoonHighContrast.contrastRatio(SukoonHighContrast.primary, SukoonHighContrast.background).toStringAsFixed(1)}:١ '
                '— ${SukoonHighContrast.passesAA(SukoonHighContrast.primary, SukoonHighContrast.background) ? 'يجتاز AA' : 'لا يجتاز AA'}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const _Section('تدقيق الاتجاه', 'فحص حي لاتجاه الواجهة واللغة'),
        const SukoonRtlAuditCard(),
      ],
    );
  }
}
