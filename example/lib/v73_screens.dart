import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v73 demo — duplicate-bars fix (NO fake system bars in
// the app; the phone draws its own) + practical depth: Arabic
// utilities, zakat/hijri/prayer, poll/leaderboard/receipt,
// notifications inbox, upload/copy/resend. Demo data simulated.

TextStyle _t(double size, Color c, {FontWeight w = FontWeight.w700}) =>
    TextStyle(
      fontFamily: 'SukoonArabic',
      fontSize: size,
      fontWeight: w,
      color: c,
      height: 1.5,
    );

Widget _page(SukoonHueWorld w, String title, String sub, List<Widget> body) {
  return Material(
    color: w.background,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(22, 64, 22, 60),
      children: [
        Text(title, style: _t(29, w.ink, w: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(sub, style: _t(14, w.muted)),
        const SizedBox(height: 24),
        ...body,
      ],
    ),
  );
}

/// 565 — zakat + hijri + prayer ledger.
class V73ZakatScreen extends StatelessWidget {
  const V73ZakatScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.sage;
    final hijri = SukoonHijriDate.fromGregorian(DateTime(2026, 12, 28));
    return _page(
      w,
      'زكاة ومواقيت',
      'حاسبة زكاة حقيقية وتاريخ هجري ومواقيت من المضيف. البيانات تجريبية.',
      [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: w.tint.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(Icons.nightlight_round, color: w.primary, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'اليوم ${hijri.label}',
                  style: _t(16, w.ink, w: FontWeight.w800),
                ),
              ),
              Text('القاهرة', style: _t(13, w.muted)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SukoonZakatCard(initialWealth: 480000, goldPricePerGram: 4200),
        const SizedBox(height: 22),
        Text('مواقيت الصلاة', style: _t(19, w.ink, w: FontWeight.w800)),
        const SizedBox(height: 12),
        const SukoonPrayerTimes(
          nextIndex: 2,
          times: [
            ('الفجر', '٥:١٢ ص'),
            ('الشروق', '٦:٤٧ ص'),
            ('الظهر', '١١:٥٤ ص'),
            ('العصر', '٢:٤٥ م'),
            ('المغرب', '٥:٠١ م'),
            ('العشاء', '٦:٢٤ م'),
          ],
        ),
      ],
    );
  }
}

/// 566 — poll + leaderboard + savings.
class V73SocialScreen extends StatelessWidget {
  const V73SocialScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.sand;
    return _page(
      w,
      'تصويت وترتيب',
      'استطلاع بنتائج حية ولوحة ترتيب دفترية وهدف ادخار.',
      [
        const SukoonPoll(
          question: 'إيه أفضل وقت للتمرين؟',
          options: ['الصبح بدري', 'بعد الشغل', 'بالليل'],
          votes: [482, 356, 211],
          world: SukoonHueWorld.sand,
        ),
        const SizedBox(height: 26),
        Text('الأوائل هذا الأسبوع', style: _t(19, w.ink, w: FontWeight.w800)),
        const SizedBox(height: 6),
        const SukoonLeaderboard(
          world: SukoonHueWorld.sand,
          entries: [
            ('سارة محمود', 4820),
            ('أحمد علي', 4310),
            ('منى سامي', 3985),
            ('كريم حسن', 3540),
          ],
        ),
        const SizedBox(height: 26),
        const SukoonSavingsGoal(
          title: 'هدف: عربية جديدة',
          saved: 92000,
          target: 240000,
          world: SukoonHueWorld.sand,
        ),
      ],
    );
  }
}

/// 567 — receipt + copy field + offline queue.
class V73ReceiptScreen extends StatelessWidget {
  const V73ReceiptScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.clay;
    return _page(
      w,
      'فاتورة ونسخ',
      'إيصال دفتري وحقل نسخ بلمسة ومؤشر إجراءات معلقة.',
      [
        const SukoonReceipt(
          title: 'مقهى سكون — فاتورة ٤٨٢١',
          world: SukoonHueWorld.clay,
          lines: [
            ('قهوة مختصة', 95),
            ('كيك تمر', 140),
            ('عصير برتقال', 80),
            ('خدمة', 31.50),
          ],
        ),
        const SizedBox(height: 18),
        const SukoonCopyField(
          label: 'كود الدعوة',
          value: 'SK-4821-EG',
          world: SukoonHueWorld.clay,
        ),
        const SizedBox(height: 14),
        const SukoonCopyField(
          label: 'رقم الحساب IBAN',
          value: 'EG38 0019 0005 0000 0000 2631 8000 2',
          world: SukoonHueWorld.clay,
        ),
        const SizedBox(height: 20),
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: SukoonOfflineQueueBadge(
            pending: 3,
            world: SukoonHueWorld.clay,
          ),
        ),
      ],
    );
  }
}

/// 568 — notification inbox.
class V73InboxScreen extends StatelessWidget {
  const V73InboxScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.sage;
    return Material(
      color: w.background,
      child: Padding(
        padding: const EdgeInsets.only(top: 44),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
              child: Text(
                'التنبيهات',
                style: _t(29, w.ink, w: FontWeight.w800),
              ),
            ),
            const Expanded(
              child: SukoonNotificationInbox(
                groups: [
                  (
                    'اليوم',
                    [
                      (
                        'شحنتك خرجت للتوصيل',
                        'قبل ٢٠ دقيقة · تصل قبل ٢ ظهرًا',
                        true,
                      ),
                      ('تم استلام تحويل', 'قبل ساعة · ٥٬٠٠٠ ج.م من سارة', true),
                      (
                        'تذكير بموعدك',
                        'بكرة ١٠:٣٠ صباحًا · عيادة النيل',
                        false,
                      ),
                    ],
                  ),
                  (
                    'أمس',
                    [
                      (
                        'اكتمل هدف الادخار الأسبوعي',
                        'أمس · أحسنت، استمر',
                        false,
                      ),
                      ('فاتورة الكهرباء جاهزة', 'أمس · ٤٨٢ ج.م', false),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 569 — upload + resend + update banner + whats new.
class V73FormsScreen extends StatelessWidget {
  const V73FormsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.nightSage;
    return _page(
      w,
      'نماذج هادية',
      'رفع ملف بحالات واضحة وإعادة إرسال كود وتنبيه تحديث.',
      [
        SukoonUpdateBanner(
          message: 'إصدار جديد متاح بمميزات أسرع.',
          world: w,
          onUpdate: () {},
          onDismiss: () {},
        ),
        const SizedBox(height: 18),
        SukoonFileUploadField(
          label: 'صورة البطاقة',
          fileName: 'national-id.jpg',
          state: SukoonUploadState.uploading,
          progress: 0.64,
          world: w,
          onPick: () {},
          onRemove: () {},
        ),
        const SizedBox(height: 14),
        SukoonFileUploadField(
          label: 'عقد الإيجار',
          fileName: 'contract.pdf',
          state: SukoonUploadState.done,
          world: w,
          onPick: () {},
          onRemove: () {},
        ),
        const SizedBox(height: 22),
        Text('كود التحقق', style: _t(17, w.ink, w: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('بعتناه على ٠١٠٠ ١٢٣ ٤٥٦٧', style: _t(13.5, w.muted)),
        const SizedBox(height: 10),
        SukoonResendCodeButton(onResend: () {}, world: w),
        const SizedBox(height: 26),
        SukoonWhatsNew(
          version: 'v73',
          world: w,
          notes: const [
            'إصلاح ازدواجية أشرطة النظام نهائيًا',
            'مهارات وكلاء ومكتبات تكامل جديدة',
            'حاسبة زكاة وتاريخ هجري ومدققات عربية',
          ],
        ),
      ],
    );
  }
}

/// 570 — Arabic utilities showcase (validators/plural/relative).
class V73ArabicScreen extends StatelessWidget {
  const V73ArabicScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.sage;
    final now = DateTime(2026, 12, 28, 12);
    final rows = <(String, String)>[
      ('أرقام عربية', SukoonArabicText.money(1234567)),
      (
        'جمع صحيح',
        SukoonArabicText.counted(
          3,
          one: 'رسالة واحدة',
          two: 'رسالتان',
          few: 'رسائل',
          many: 'رسالة',
        ),
      ),
      (
        'جمع صحيح',
        SukoonArabicText.counted(
          15,
          one: 'رسالة واحدة',
          two: 'رسالتان',
          few: 'رسائل',
          many: 'رسالة',
        ),
      ),
      (
        'وقت نسبي',
        SukoonArabicText.relativeTime(
          now.subtract(const Duration(minutes: 5)),
          now: now,
        ),
      ),
      (
        'وقت نسبي',
        SukoonArabicText.relativeTime(
          now.subtract(const Duration(hours: 2)),
          now: now,
        ),
      ),
      ('موبايل مصري', SukoonArabicText.egyptianPhone('01001234567')),
      (
        'اتجاه قبله من القاهرة',
        '${SukoonArabicText.digits(sukoonQiblaBearing(30.0444, 31.2357).round())}°',
      ),
      ('تاريخ هجري', SukoonHijriDate.fromGregorian(now).label),
    ];
    return _page(
      w,
      'عربي صح',
      'أرقام وجمع ووقت نسبي ومدققات حقيقية بلا مكتبات خارجية.',
      [
        for (final (label, value) in rows) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              children: [
                Expanded(child: Text(label, style: _t(15, w.muted))),
                Text(value, style: _t(16.5, w.ink, w: FontWeight.w800)),
              ],
            ),
          ),
          Divider(height: 1, color: w.tintDeep.withValues(alpha: 0.6)),
        ],
      ],
    );
  }
}

class V73HubScreen extends StatelessWidget {
  const V73HubScreen({super.key, required this.onOpenV72});
  final VoidCallback onOpenV72;

  @override
  Widget build(BuildContext context) {
    final w = SukoonHueWorld.sage;
    void open(Widget s) => Navigator.of(context).push(
      SukoonPageRoute<void>(
        builder: (_) => Scaffold(extendBody: true, body: s),
      ),
    );
    const items = <(String, String, Widget)>[
      ('زكاة ومواقيت', 'حاسبة زكاة وتاريخ هجري ومواقيت صلاة', V73ZakatScreen()),
      ('تصويت وترتيب', 'استطلاع ولوحة أوائل وهدف ادخار', V73SocialScreen()),
      ('فاتورة ونسخ', 'إيصال وحقول نسخ وإجراءات معلقة', V73ReceiptScreen()),
      ('التنبيهات', 'صندوق مجمّع بالأيام ونقط غير مقروء', V73InboxScreen()),
      ('نماذج هادية', 'رفع ملفات وكود تحقق وتحديث', V73FormsScreen()),
      ('عربي صح', 'أرقام وجمع ووقت نسبي وقبلة', V73ArabicScreen()),
    ];
    return Material(
      color: w.background,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 64, 22, 120),
        children: [
          Text('سكون v73', style: _t(32, w.ink, w: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(
            'إصلاح ازدواجية أشرطة النظام: مفيش أشرطة مرسومة جوه التطبيق، الهاتف بيرسم أشرطته الشفافة بنفسه. وفوق ده مهارات ومكتبات ومميزات عملية جديدة. البيانات تجريبية.',
            style: _t(14.5, w.muted),
          ),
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
            title: Text('أشرطة شفافة وحركة v72', style: _t(16, w.ink)),
            subtitle: Text('الأرشيف السابق', style: _t(13, w.muted)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: onOpenV72,
          ),
        ],
      ),
    );
  }
}
