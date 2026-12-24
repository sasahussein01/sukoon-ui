// Sukoon UI v4 demo screens: Studio, Charts, App Kits, searchable catalog.
import 'package:sukoon_ui/sukoon_ui.dart';

class V4Page extends StatelessWidget {
  const V4Page({super.key, required this.children, this.padding = 20});
  final List<Widget> children;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(padding, 56, padding, 120),
      children: children,
    );
  }
}

class V4Header extends StatelessWidget {
  const V4Header({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const SukoonSeedDot(),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: theme.textTheme.headlineMedium)),
        ]),
        const SizedBox(height: 6),
        Text(subtitle,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

class V4Card extends StatelessWidget {
  const V4Card({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: ShapeDecoration(
        color: theme.colorScheme.surfaceBright,
        shape: SukoonPetalBorder(
          radius: 28,
          seedRadius: 10,
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Studio
class StudioScreen extends StatelessWidget {
  const StudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const V4Page(children: [
      V4Header(
        title: 'استوديو سكون',
        subtitle: 'صمّم ثيمك حيًّا وانسخ الكود الجاهز لتطبيقك',
      ),
      SizedBox(height: 18),
      SukoonStudio(),
    ]);
  }
}

// ---------------------------------------------------------------- Charts
class ChartsScreen extends StatelessWidget {
  const ChartsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return V4Page(children: [
      const V4Header(
        title: 'رسوم سكون',
        subtitle: 'بيانات تتنفس بهدوء — اسحب على الرسم لتجربة التلميح',
      ),
      const SizedBox(height: 18),
      V4Card(
        title: 'نشاط الأسبوع',
        child: Column(children: [
          Row(children: [
            SukoonAnimatedCounter(
              value: 12480,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(width: 8),
            Text('خطوة', style: theme.textTheme.bodyMedium),
            const Spacer(),
            Chip(
              label: const Text('+18%'),
              backgroundColor: theme.colorScheme.primaryContainer,
            ),
          ]),
          const SizedBox(height: 10),
          const SukoonLineChart(
            height: 190,
            points: [
              SukoonChartPoint(value: 42, label: 'السبت'),
              SukoonChartPoint(value: 68, label: 'الأحد'),
              SukoonChartPoint(value: 55, label: 'الاثنين'),
              SukoonChartPoint(value: 90, label: 'الثلاثاء'),
              SukoonChartPoint(value: 74, label: 'الأربعاء'),
              SukoonChartPoint(value: 118, label: 'الخميس'),
              SukoonChartPoint(value: 96, label: 'الجمعة'),
            ],
          ),
        ]),
      ),
      const SizedBox(height: 16),
      V4Card(
        title: 'حلقات النشاط',
        child: Row(children: [
          const SukoonActivityRings(
            size: 150,
            centerLabel: 'اليوم',
            rings: [
              SukoonRingData(value: 0.82, label: 'الحركة'),
              SukoonRingData(value: 0.64, label: 'التمرين'),
              SukoonRingData(value: 0.45, label: 'الوقوف'),
            ],
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _legend(context, theme.colorScheme.primary, 'الحركة 82%'),
                _legend(context, theme.colorScheme.tertiary, 'التمرين 64%'),
                _legend(context, theme.colorScheme.secondary, 'الوقوف 45%'),
              ],
            ),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      const V4Card(
        title: 'مصروفات الشهر',
        child: SukoonBarChart(
          height: 180,
          bars: [
            SukoonBarData(value: 30, label: 'طعام'),
            SukoonBarData(value: 52, label: 'نقل'),
            SukoonBarData(value: 24, label: 'ترفيه'),
            SukoonBarData(value: 68, label: 'سكن'),
            SukoonBarData(value: 40, label: 'صحة'),
            SukoonBarData(value: 18, label: 'أخرى'),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Row(children: [
        const Expanded(
          child: V4Card(
            title: 'التوزيع',
            child: Center(
              child: SukoonDonutChart(
                size: 150,
                centerLabel: 'الإجمالي',
                centerValue: '100%',
                segments: [
                  SukoonDonutSegment(value: 45, label: 'أساسي'),
                  SukoonDonutSegment(value: 30, label: 'ذهبي'),
                  SukoonDonutSegment(value: 25, label: 'ثانوي'),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: V4Card(
            title: 'الهدف',
            child: Center(child: SukoonGauge(value: 76, size: 150)),
          ),
        ),
      ]),
    ]);
  }

  Widget _legend(BuildContext context, Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Kits hub
class KitsHubScreen extends StatelessWidget {
  const KitsHubScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(SukoonPetalMorphRoute<void>(
      page: Scaffold(body: page),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final kits = <(IconData, String, String, Widget)>[
      (Icons.rocket_launch_rounded, 'الترحيب', 'Onboarding كامل',
          const OnboardingKitPage()),
      (Icons.workspace_premium_rounded, 'الاشتراك', 'Paywall احترافي',
          const PaywallKitPage()),
      (Icons.lock_rounded, 'قفل PIN', 'رمز + بصمة', const PinKitPage()),
      (Icons.auto_stories_rounded, 'القصص', 'Story viewer',
          const StoryKitPage()),
      (Icons.chat_rounded, 'المحادثة', 'فقاعات وردود وصوت',
          const ChatKitPage()),
      (Icons.shopping_bag_rounded, 'المتجر', 'منتجات وسلة',
          const ShopKitPage()),
      (Icons.account_balance_wallet_rounded, 'البنك', 'رصيد وتحويل',
          const BankingKitPage()),
      (Icons.home_rounded, 'المنزل الذكي', 'أجهزة وثرموستات',
          const SmartHomeKitPage()),
      (Icons.wb_sunny_rounded, 'الطقس', 'ساعات ومنحنى حرارة',
          const WeatherKitPage()),
      (Icons.calendar_month_rounded, 'التقويم والوقت', 'شهر كامل وقرص وقت',
          const CalendarKitPage()),
      (Icons.view_carousel_rounded, 'الحركة', 'ميلان ثلاثي وبطاقات',
          const MotionKitPage()),
      (Icons.search_rounded, 'كتالوج العناصر', 'ابحث في كل المكونات',
          const CatalogScreen()),
    ];
    return V4Page(children: [
      const V4Header(
        title: 'حزم التطبيقات',
        subtitle: 'شاشات جاهزة كاملة — كل حزمة بسطور قليلة في تطبيقك',
      ),
      const SizedBox(height: 18),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.25,
        ),
        itemCount: kits.length,
        itemBuilder: (context, i) {
          final (icon, title, subtitle, page) = kits[i];
          final theme = Theme.of(context);
          return SukoonPressable(
            magnetic: true,
            onTap: () => _open(context, page),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: ShapeDecoration(
                color: theme.colorScheme.surfaceBright,
                shape: SukoonPetalBorder(
                  radius: 26,
                  seedRadius: 9,
                  side:
                      BorderSide(color: theme.colorScheme.outlineVariant),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 30, color: theme.colorScheme.primary),
                  const Spacer(),
                  Text(title, style: theme.textTheme.titleMedium),
                  Text(subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          );
        },
      ),
      const SizedBox(height: 16),
      V4Card(
        title: 'جزيرة منقسمة + نشاط مباشر',
        child: Column(children: [
          const SukoonLiveActivityCard(
            icon: Icons.music_note_rounded,
            title: 'ليلة هادئة — سارة',
            subtitle: 'يُشغَّل الآن',
            progress: 0.62,
            trailingText: '-1:24',
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => SukoonIslandV2.showSplit(
              context,
              start: const SukoonSplitActivity(
                icon: Icons.music_note_rounded,
                label: 'موسيقى',
                progress: 0.62,
              ),
              end: const SukoonSplitActivity(
                icon: Icons.timer_rounded,
                label: '04:32',
                progress: 0.4,
              ),
            ),
            icon: const Icon(Icons.splitscreen_rounded),
            label: const Text('جرّب الجزيرة المنقسمة'),
          ),
        ]),
      ),
    ]);
  }
}

class OnboardingKitPage extends StatelessWidget {
  const OnboardingKitPage({super.key});
  @override
  Widget build(BuildContext context) {
    return SukoonOnboardingKit(
      onFinished: () => Navigator.of(context).maybePop(),
      onSkip: () => Navigator.of(context).maybePop(),
      pages: const [
        SukoonOnboardingPage(
          title: 'أهلًا بك في سكون',
          body: 'لغة تصميم هادئة وفاخرة، مبنية على Material 3 الأحدث '
              'ومدمجة بالزجاج السائل.',
          icon: Icons.spa_rounded,
        ),
        SukoonOnboardingPage(
          title: 'جزيرة حية',
          body: 'إشعارات تتحول بحركة نابضة: مكالمات وموسيقى ومؤقّتات '
              'وأنشطة مباشرة.',
          icon: Icons.waves_rounded,
        ),
        SukoonOnboardingPage(
          title: 'ثيمك في دقيقة',
          body: 'ستة ثيمات جاهزة واستوديو حي يولّد كود الثيم لتطبيقك.',
          icon: Icons.palette_rounded,
        ),
      ],
    );
  }
}

class PaywallKitPage extends StatelessWidget {
  const PaywallKitPage({super.key});
  @override
  Widget build(BuildContext context) {
    return V4Page(children: [
      SukoonPaywallKit(
        subtitle: 'كل الثيمات والجزيرة والحزم بدون حدود',
        features: const [
          '6 ثيمات + استوديو الثيمات',
          'جزيرة سكون بكل الحالات',
          'حزم تطبيقات جاهزة',
          'أنيميشن Lottie وأصوات واجهة',
        ],
        plans: const [
          SukoonPlan(
              id: 'monthly',
              title: 'شهري',
              priceLabel: '49 ج.م',
              periodLabel: '/ شهر'),
          SukoonPlan(
              id: 'yearly',
              title: 'سنوي',
              priceLabel: '399 ج.م',
              periodLabel: '/ سنة',
              subtitle: 'وفّر 32%',
              isRecommended: true),
          SukoonPlan(
              id: 'life', title: 'مدى الحياة', priceLabel: '1,499 ج.م'),
        ],
        onSubscribe: (_) => SukoonIsland.success(context, 'تم الاشتراك — أهلًا بك في سكون برو'),
      ),
    ]);
  }
}

class PinKitPage extends StatelessWidget {
  const PinKitPage({super.key});
  @override
  Widget build(BuildContext context) {
    return V4Page(children: [
      SukoonPinLockKit(
        title: 'مرحبًا بعودتك',
        subtitle: 'أدخل رمزك أو استخدم البصمة',
        onCompleted: (_) => SukoonIslandPresetsV2.showFaceUnlock(context),
        onBiometric: () => SukoonIslandPresetsV2.showFaceUnlock(context),
      ),
    ]);
  }
}

class StoryKitPage extends StatelessWidget {
  const StoryKitPage({super.key});
  @override
  Widget build(BuildContext context) {
    return SukoonStoryViewer(
      onClose: () => Navigator.of(context).maybePop(),
      stories: const [
        SukoonStory(
          authorName: 'سارة أحمد',
          timeLabel: 'قبل ساعة',
          caption: 'مساء السكون 🌿',
          icon: Icons.spa_rounded,
        ),
        SukoonStory(
          authorName: 'عمر خالد',
          timeLabel: 'قبل 3 ساعات',
          caption: 'ثيم المحيط الجديد',
          icon: Icons.waves_rounded,
        ),
        SukoonStory(
          authorName: 'ليلى حسن',
          timeLabel: 'أمس',
          caption: 'جزيرة حية خرافية',
          icon: Icons.auto_awesome_rounded,
        ),
      ],
    );
  }
}

class ChatKitPage extends StatefulWidget {
  const ChatKitPage({super.key});
  @override
  State<ChatKitPage> createState() => _ChatKitPageState();
}

class _ChatKitPageState extends State<ChatKitPage> {
  String? _reaction;
  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Expanded(
        child: V4Page(children: [
          const V4Header(title: 'المحادثة', subtitle: 'حزمة محادثة كاملة'),
          const SizedBox(height: 18),
          const SukoonChatBubble(
            text: 'شفت تحديث سكون الجديد؟ الجزيرة المنقسمة خرافية!',
            isMe: false,
            timeLabel: '9:41 م',
            senderName: 'سارة',
          ),
          const SizedBox(height: 10),
          SukoonChatBubble(
            text: 'أيوه! والاستوديو بيولّد كود الثيم على طول 🎨',
            isMe: true,
            timeLabel: '9:42 م',
            status: SukoonMessageStatus.read,
            reaction: _reaction,
          ),
          const SizedBox(height: 10),
          SukoonVoiceNote(
            duration: const Duration(seconds: 42),
            progress: _playing ? 0.45 : 0,
            isPlaying: _playing,
            isMe: false,
            onPlayPause: () => setState(() => _playing = !_playing),
          ),
          const SizedBox(height: 14),
          SukoonReactionBar(
            selectedReaction: _reaction,
            onReactionSelected: (r) => setState(() => _reaction = r),
          ),
          const SizedBox(height: 14),
          const SukoonTypingIndicator(label: 'سارة تكتب الآن'),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        child: SukoonChatComposer(
          onSend: (_) {},
          onMicTap: () {},
        ),
      ),
    ]);
  }
}

class ShopKitPage extends StatefulWidget {
  const ShopKitPage({super.key});
  @override
  State<ShopKitPage> createState() => _ShopKitPageState();
}

class _ShopKitPageState extends State<ShopKitPage> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    return V4Page(children: [
      const V4Header(title: 'المتجر', subtitle: 'منتجات وسلة ودفع'),
      const SizedBox(height: 18),
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.60,
        children: [
          SukoonProductCard(
            title: 'سماعات سكون برو',
            priceLabel: '2,499 ج.م',
            oldPriceLabel: '3,199 ج.م',
            rating: 4.8,
            ratingCount: 312,
            icon: Icons.headphones_rounded,
            badgeLabel: 'جديد',
            onAdd: () {},
          ),
          SukoonProductCard(
            title: 'ساعة الحجر الحي',
            priceLabel: '4,999 ج.م',
            rating: 4.9,
            ratingCount: 128,
            icon: Icons.watch_rounded,
            onAdd: () {},
          ),
        ],
      ),
      const SizedBox(height: 16),
      V4Card(
        title: 'سلة التسوق',
        child: Column(children: [
          Row(children: [
            const Expanded(child: Text('سماعات سكون برو')),
            SukoonQuantityStepper(
              value: _qty,
              onChanged: (v) => setState(() => _qty = v),
            ),
          ]),
          const SizedBox(height: 12),
          const SukoonCheckoutSummary(
            subtotalValue: '2,499 ج.م',
            deliveryValue: '60 ج.م',
            discountValue: '-200 ج.م',
            totalValue: '2,359 ج.م',
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => SukoonIsland.success(context, 'تم الطلب — سيصلك خلال يومين'),
            child: const Text('إتمام الشراء'),
          ),
        ]),
      ),
    ]);
  }
}

class BankingKitPage extends StatelessWidget {
  const BankingKitPage({super.key});
  @override
  Widget build(BuildContext context) {
    return V4Page(children: [
      const V4Header(title: 'المحفظة', subtitle: 'حزمة بنكية زجاجية'),
      const SizedBox(height: 18),
      const SukoonBalanceCard(
        balanceLabel: '48,250 ج.م',
        holderName: 'AR',
        maskedCardNumber: '•••• •••• •••• 4242',
      ),
      const SizedBox(height: 16),
      const V4Card(
        title: 'آخر المعاملات',
        child: Column(children: [
          SukoonTransactionTile(
            title: 'راتب شهري',
            subtitle: 'اليوم 9:00 ص',
            amountLabel: '+25,000',
            icon: Icons.work_rounded,
            isIncome: true,
          ),
          SukoonTransactionTile(
            title: 'متجر سكون',
            subtitle: 'أمس 6:30 م',
            amountLabel: '-2,359',
            icon: Icons.shopping_bag_rounded,
          ),
          SukoonTransactionTile(
            title: 'تحويل إلى سارة',
            subtitle: 'الاثنين',
            amountLabel: '-1,500',
            icon: Icons.send_rounded,
          ),
        ]),
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: () => showSukoonTransferSheet(
          context,
          recipients: const [
            SukoonTransferRecipient(id: '1', name: 'سارة أحمد'),
            SukoonTransferRecipient(id: '2', name: 'عمر خالد'),
            SukoonTransferRecipient(id: '3', name: 'ليلى حسن'),
          ],
          onTransfer: (r, amount, note) => SukoonIsland.success(context, 'تم التحويل — إلى ${r?.name}'),
        ),
        icon: const Icon(Icons.send_rounded),
        label: const Text('تحويل سريع'),
      ),
    ]);
  }
}

class SmartHomeKitPage extends StatefulWidget {
  const SmartHomeKitPage({super.key});
  @override
  State<SmartHomeKitPage> createState() => _SmartHomeKitPageState();
}

class _SmartHomeKitPageState extends State<SmartHomeKitPage> {
  double _temp = 22;
  final _on = <String, bool>{'إضاءة': true, 'تكييف': true, 'تلفاز': false, 'قفل': true};

  @override
  Widget build(BuildContext context) {
    final devices = <(String, IconData, String)>[
      ('إضاءة', Icons.lightbulb_rounded, 'غرفة المعيشة'),
      ('تكييف', Icons.ac_unit_rounded, 'غرفة النوم'),
      ('تلفاز', Icons.tv_rounded, 'غرفة المعيشة'),
      ('قفل', Icons.lock_rounded, 'الباب الرئيسي'),
    ];
    return V4Page(children: [
      const V4Header(title: 'المنزل الذكي', subtitle: 'تحكم هادئ في بيتك'),
      const SizedBox(height: 18),
      V4Card(
        title: 'الثرموستات',
        child: Center(
          child: SukoonThermostatDial(
            value: _temp,
            onChanged: (v) => setState(() => _temp = v),
            label: 'درجة الحرارة',
            modeLabel: 'تبريد',
          ),
        ),
      ),
      const SizedBox(height: 16),
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.92,
        children: [
          for (final (name, icon, room) in devices)
            SukoonDeviceTile(
              name: name,
              icon: icon,
              roomLabel: room,
              isOn: _on[name]!,
              valueLabel: _on[name]! ? 'يعمل' : 'متوقف',
              onChanged: (v) => setState(() => _on[name] = v),
            ),
        ],
      ),
    ]);
  }
}

class WeatherKitPage extends StatelessWidget {
  const WeatherKitPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const V4Page(children: [
      V4Header(title: 'الطقس', subtitle: 'القاهرة — يوم هادئ مشمس'),
      SizedBox(height: 18),
      SukoonWeatherHeader(
        temperatureLabel: '24°',
        conditionLabel: 'مشمس وهادئ',
        cityLabel: 'القاهرة',
        highLowLabel: 'العظمى 27° · الصغرى 16°',
      ),
      SizedBox(height: 16),
      SukoonHourlyStrip(hours: [
        SukoonHourForecast(timeLabel: 'الآن', temperatureLabel: '24°'),
        SukoonHourForecast(timeLabel: '1 م', temperatureLabel: '26°'),
        SukoonHourForecast(timeLabel: '2 م', temperatureLabel: '27°'),
        SukoonHourForecast(timeLabel: '3 م', temperatureLabel: '26°'),
        SukoonHourForecast(
            timeLabel: '4 م',
            temperatureLabel: '24°',
            icon: Icons.wb_cloudy_rounded),
        SukoonHourForecast(
            timeLabel: '5 م',
            temperatureLabel: '22°',
            icon: Icons.wb_twilight_rounded),
      ]),
      SizedBox(height: 16),
      V4Card(
        title: 'منحنى الحرارة',
        child: SukoonTempCurve(
          temperatures: [16, 19, 22, 24, 27, 26, 22, 18],
          labels: ['6ص', '8ص', '10ص', '12م', '2م', '4م', '6م', '8م'],
        ),
      ),
    ]);
  }
}

class CalendarKitPage extends StatefulWidget {
  const CalendarKitPage({super.key});
  @override
  State<CalendarKitPage> createState() => _CalendarKitPageState();
}

class _CalendarKitPageState extends State<CalendarKitPage> {
  DateTime _day = DateTime(2026, 12, 24);
  double _start = 20, _end = 80;

  @override
  Widget build(BuildContext context) {
    return V4Page(children: [
      const V4Header(title: 'التقويم والوقت', subtitle: 'اختيار عربي أنيق'),
      const SizedBox(height: 18),
      V4Card(
        title: 'ديسمبر 2026',
        child: SukoonMonthCalendar(
          initialMonth: DateTime(2026, 12),
          selectedDate: _day,
          onDateSelected: (d) => setState(() => _day = d),
        ),
      ),
      const SizedBox(height: 16),
      V4Card(
        title: 'نطاق السعر',
        child: SukoonRangeSlider(
          start: _start,
          end: _end,
          min: 0,
          max: 100,
          onChanged: (s, e) => setState(() {
            _start = s;
            _end = e;
          }),
        ),
      ),
      const SizedBox(height: 16),
      V4Card(
        title: 'لوحة من بذور',
        child: SukoonPaletteFromSeeds(
          seeds: const [Color(0xFF0B6552), Color(0xFFB57E24)],
        ),
      ),
    ]);
  }
}

class MotionKitPage extends StatelessWidget {
  const MotionKitPage({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return V4Page(children: [
      const V4Header(title: 'الحركة والفيزياء', subtitle: 'اسحب والمس وجرّب'),
      const SizedBox(height: 18),
      SukoonTiltCard(
        child: Container(
          height: 190,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(colors: [
              theme.colorScheme.primary,
              theme.colorScheme.tertiary,
            ]),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.credit_card_rounded,
                  color: Colors.white, size: 34),
              const Spacer(),
              Text('بطاقة سكون ثلاثية الأبعاد',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(color: Colors.white)),
              Text('اسحبها لتميل مع لمعة زجاجية',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.white70)),
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),
      const V4Card(
        title: 'كومة بطاقات — اسحب لتقليبها',
        child: SizedBox(
          height: 230,
          child: _DeckDemo(),
        ),
      ),
    ]);
  }
}

class _DeckDemo extends StatelessWidget {
  const _DeckDemo();
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cards = <(String, IconData, Color)>[
      ('حجر حي', Icons.spa_rounded, theme.colorScheme.primary),
      ('زجاج سائل', Icons.water_drop_rounded, theme.colorScheme.secondary),
      ('بذرة ذهبية', Icons.auto_awesome_rounded, theme.colorScheme.tertiary),
    ];
    return SukoonSwipeDeck(
      itemCount: cards.length,
      itemBuilder: (context, i) {
        final (title, icon, color) = cards[i];
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
                colors: [color, color.withValues(alpha: 0.65)]),
          ),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, color: Colors.white, size: 52),
              const SizedBox(height: 12),
              Text(title,
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(color: Colors.white)),
            ]),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- Catalog
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _query = '';
  static const _items = <(String, String)>[
    ('زر رئيسي', 'SukoonButton / FilledButton'),
    ('مفتاح تبديل', 'Switch — قطرة تذوب'),
    ('سلايدر', 'Slider — بذرة ذهبية'),
    ('سلايدر نطاق', 'SukoonRangeSlider'),
    ('جزيرة سكون', 'SukoonIsland + Split'),
    ('استوديو الثيمات', 'SukoonStudio'),
    ('رسوم بيانية', 'SukoonLineChart / Donut / Rings'),
    ('تقويم شهري', 'SukoonMonthCalendar'),
    ('قرص الوقت', 'SukoonTimeDial'),
    ('حزمة محادثة', 'SukoonChatBubble'),
    ('حزمة متجر', 'SukoonProductCard'),
    ('حزمة بنكية', 'SukoonBalanceCard'),
    ('منزل ذكي', 'SukoonThermostatDial'),
    ('طقس', 'SukoonWeatherHeader'),
    ('ترحيب', 'SukoonOnboardingKit'),
    ('اشتراك', 'SukoonPaywallKit'),
    ('قفل PIN', 'SukoonPinLockKit'),
    ('قصص', 'SukoonStoryViewer'),
    ('بطاقة مائلة', 'SukoonTiltCard'),
    ('كومة بطاقات', 'SukoonSwipeDeck'),
    ('قبل / بعد', 'SukoonBeforeAfter'),
    ('معرض صور', 'SukoonGalleryViewer'),
    ('لوحة ألوان', 'SukoonPaletteFromSeeds'),
    ('أنيميشن Lottie', 'SukoonLottie'),
    ('أصوات واجهة', 'SukoonSounds'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _items
        .where((e) => e.$1.contains(_query) || e.$2.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return V4Page(children: [
      const V4Header(title: 'كتالوج العناصر', subtitle: 'ابحث في كل مكونات سكون'),
      const SizedBox(height: 16),
      SukoonSearchField(
        hint: 'ابحث عن مكون…',
        onChanged: (v) => setState(() => _query = v),
      ),
      const SizedBox(height: 14),
      for (final (name, api) in filtered)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: ShapeDecoration(
              color: theme.colorScheme.surfaceBright,
              shape: SukoonPetalBorder(
                radius: 20,
                seedRadius: 8,
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: Row(children: [
              const SukoonSeedDot(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: theme.textTheme.titleSmall),
                    Text(api,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 16, color: theme.colorScheme.onSurfaceVariant),
            ]),
          ),
        ),
      if (filtered.isEmpty)
        const SukoonEmptyState(
          title: 'لا نتائج',
          message: 'جرّب كلمة أخرى',
          icon: Icons.search_off_rounded,
        ),
    ]);
  }
}
