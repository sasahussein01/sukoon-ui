import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v70 demo — composition system. Peek-grade coordination
// (one hue world, hero scene + route arc, one human question, one
// input, ONE primary action, quiet trust row) in Sukoon identity,
// four different domains, Arabic RTL. Data is simulated demo data.

class V70ParcelScreen extends StatelessWidget {
  const V70ParcelScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonHeroApp(
        world: SukoonHueWorld.sand,
        appName: 'واصل',
        appTagline: 'تتبّع أي شحنة',
        statusPill: 'تم التسليم · في صندوق بريدك، ٢:١٢ ظهرًا',
        heroTitle: 'حذاء جديد',
        heroSub: 'تم التسليم اليوم',
        fromLabel: 'القاهرة',
        toLabel: 'شنتشن',
        question: 'فين شحنتي؟',
        questionSub: 'الصق رقمًا أو رابطًا أو رسالة كاملة.',
        hint: 'الصق رقمًا أو رابطًا أو رسالة',
        buttonLabel: 'الصق وتتبّع',
        actionLabel: 'دخول',
        chipsCaption: 'أو خلّي واصل يضيفها بنفسه',
        chips: [
          (Icons.storefront_outlined, 'المتاجر'),
          (Icons.mail_outline, 'البريد'),
          (Icons.chat_bubble_outline, 'المحادثات'),
        ],
        trustCaption: 'نعرف شركة الشحن من الرقم وحده، من البريد المصري إلى شركات العالم',
        trustBrands: [
          SukoonBrand.amazon,
          SukoonBrand.paypal,
          SukoonBrand.visa,
          SukoonBrand.mastercard,
        ],
      );
}

class V70FinanceScreen extends StatelessWidget {
  const V70FinanceScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonHeroApp(
        world: SukoonHueWorld.sage,
        appName: 'سكون باي',
        appTagline: 'تحويل هادئ وآمن',
        statusPill: 'وصل تحويلك · أمس ٩:٤٠ مساءً',
        heroTitle: 'إيجار الشقة',
        heroSub: 'اكتمل التحويل بلا رسوم',
        fromLabel: 'الجيزة',
        toLabel: 'الإسكندرية',
        objectIcon: Icons.account_balance_wallet_outlined,
        question: 'تبعت لمين؟',
        questionSub: 'الصق رقم هاتف أو اسمًا أو رابط دفع.',
        hint: 'رقم الهاتف أو الاسم',
        buttonLabel: 'الصق وحوّل',
        buttonIcon: Icons.send_outlined,
        actionLabel: 'حسابي',
        chipsCaption: 'أو اختر من المعتاد',
        chips: [
          (Icons.people_outline, 'العائلة'),
          (Icons.home_outlined, 'الإيجار'),
          (Icons.receipt_long_outlined, 'الفواتير'),
        ],
        trustCaption: 'مدفوعاتك محمية ومشفرة، وتقدر تراجع كل تحويل قبل تأكيده',
        trustBrands: [
          SukoonBrand.visa,
          SukoonBrand.mastercard,
          SukoonBrand.paypal,
          SukoonBrand.apple,
        ],
      );
}

class V70HealthScreen extends StatelessWidget {
  const V70HealthScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonHeroApp(
        world: SukoonHueWorld.clay,
        appName: 'عافية',
        appTagline: 'مواعيدك الطبية في مكان واحد',
        statusPill: 'موعدك القادم · غدًا ١٠ صباحًا',
        heroTitle: 'كشف أسنان',
        heroSub: 'عيادة النيل · الدور الثالث',
        fromLabel: 'البيت',
        toLabel: 'العيادة',
        objectIcon: Icons.medical_services_outlined,
        question: 'محتاج دكتور إيه؟',
        questionSub: 'اكتب التخصص أو اسم الطبيب أو العرض.',
        hint: 'مثال: طبيب أسنان قريب مني',
        buttonLabel: 'ابحث واحجز',
        buttonIcon: Icons.search_outlined,
        actionLabel: 'مواعيدي',
        chipsCaption: 'تخصصات يكثر حجزها',
        chips: [
          (Icons.favorite_border, 'قلب'),
          (Icons.visibility_outlined, 'عيون'),
          (Icons.child_care_outlined, 'أطفال'),
        ],
        trustCaption: 'أطباء موثّقون، وتقييمات من مرضى حقيقيين بعد كل زيارة',
        trustBrands: [
          SukoonBrand.google,
          SukoonBrand.apple,
          SukoonBrand.whatsapp,
          SukoonBrand.telegram,
        ],
      );
}

class V70TravelScreen extends StatelessWidget {
  const V70TravelScreen({super.key});
  @override
  Widget build(BuildContext context) => const SukoonHeroApp(
        world: SukoonHueWorld.nightSage,
        appName: 'رحّال',
        appTagline: 'رحلتك من أول خطوة',
        statusPill: 'إقلاعك بعد ٣ أيام · بوابة ١٢',
        heroTitle: 'ليلة في الأقصر',
        heroSub: 'فندق على النيل · إفطار مشمول',
        fromLabel: 'القاهرة',
        toLabel: 'الأقصر',
        objectIcon: Icons.flight_outlined,
        question: 'رايح فين؟',
        questionSub: 'الصق حجزك أو اكتب مدينة وتاريخًا.',
        hint: 'مدينة أو رابط حجز',
        buttonLabel: 'الصق وخطّط',
        buttonIcon: Icons.map_outlined,
        actionLabel: 'رحلاتي',
        chipsCaption: 'أو ابدأ من وجهة جاهزة',
        chips: [
          (Icons.flight_takeoff_outlined, 'طيران'),
          (Icons.hotel_outlined, 'فنادق'),
          (Icons.directions_car_outlined, 'سيارات'),
        ],
        trustCaption: 'أسعار نهائية بلا مفاجآت، وإلغاء مجاني على أغلب الحجوزات',
        trustBrands: [
          SukoonBrand.google,
          SukoonBrand.visa,
          SukoonBrand.mastercard,
          SukoonBrand.amazon,
        ],
      );
}

class V70HubScreen extends StatelessWidget {
  const V70HubScreen({super.key, required this.onOpenV69});
  final VoidCallback onOpenV69;

  @override
  Widget build(BuildContext context) {
    void open(Widget s) => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(extendBody: true, body: s),
          ),
        );
    const items = <(String, String, Widget)>[
      ('شحنة', 'عالم رملي دافئ · سؤال واحد وزر واحد', V70ParcelScreen()),
      ('تحويل', 'عالم مريمية · هوية سكون الأم', V70FinanceScreen()),
      ('موعد طبي', 'عالم طيني هادئ', V70HealthScreen()),
      ('رحلة ليلية', 'مريمية ليلية داكنة', V70TravelScreen()),
      ('حوار المساحات', 'عائم فوق خلفية مموّهة · شعارات حقيقية', V70DialogScreen()),
      ('حوار داكن شبكي', 'عرض شبكي فوق رحلة ليلية', V70DialogDarkScreen()),
    ];
    return Material(
      color: SukoonHueWorld.sage.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: [
            const Text('تنسيق بلا سلوب',
                style: TextStyle(
                    fontFamily: 'SukoonArabic',
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1C241B),
                    height: 1.3)),
            const SizedBox(height: 6),
            const Text(
                'بطل ملوّن واحد، مشهد بخط سير، سؤال بشري كبير، حقل واحد، زر أساسي واحد، وصف ثقة هادئ. أربعة مجالات بنفس النظام.',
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
              title: const Text('حزمة مهارات الوكلاء v69',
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
              onTap: onOpenV69,
            ),
          ],
        ),
      ),
    );
  }
}

const _workspaceItems = <SukoonWorkspaceItem>[
  SukoonWorkspaceItem(
      brand: SukoonBrand.google, name: 'مساحة العمل', subtitle: 'workspace.example'),
  SukoonWorkspaceItem(
      brand: SukoonBrand.github, name: 'مشاريع الكود', subtitle: 'github.example'),
  SukoonWorkspaceItem(
      brand: SukoonBrand.figma, name: 'تصاميم الفريق', subtitle: 'figma.example'),
  SukoonWorkspaceItem(
      brand: SukoonBrand.telegram, name: 'قناة الإعلانات', subtitle: 'telegram.example'),
  SukoonWorkspaceItem(
      brand: SukoonBrand.spotify, name: 'قوائم التركيز', subtitle: 'spotify.example'),
];

/// Dialog floating over a blurred home (light).
class V70DialogScreen extends StatelessWidget {
  const V70DialogScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: V70ParcelScreen()),
        Positioned.fill(
          child: SukoonBlurredDialogBackdrop(
            child: SukoonLogoSheetDialog(
              world: SukoonHueWorld.sand,
              title: 'مساحاتك',
              subtitle: 'بدّل بين مساحات العمل',
              items: _workspaceItems,
            ),
          ),
        ),
      ],
    );
  }
}

/// Dialog floating over a blurred home (dark, grid view).
class V70DialogDarkScreen extends StatelessWidget {
  const V70DialogDarkScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: V70TravelScreen()),
        Positioned.fill(
          child: SukoonBlurredDialogBackdrop(
            child: SukoonLogoSheetDialog(
              world: SukoonHueWorld.nightSage,
              title: 'مساحاتك',
              subtitle: 'بدّل بين مساحات العمل',
              items: _workspaceItems,
              initialGrid: true,
              page: 1,
            ),
          ),
        ),
      ],
    );
  }
}
