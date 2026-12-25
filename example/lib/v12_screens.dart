import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v12 catalog screens. Demo = catalog only; real capability lives
// in the library (fonts in core, maps/docs/store/data/media adapters).

Widget _page(BuildContext context, String title, String sub, List<Widget> children) {
  final scheme = Theme.of(context).colorScheme;
  return ListView(
    padding: const EdgeInsets.fromLTRB(20, 64, 20, 130),
    children: [
      Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text(sub, style: TextStyle(color: scheme.onSurfaceVariant, height: 1.5)),
      const SizedBox(height: 20),
      ...children,
    ],
  );
}

Widget _card(BuildContext context, IconData icon, String title, String body, {String? chip}) {
  final scheme = Theme.of(context).colorScheme;
  return Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(backgroundColor: scheme.primaryContainer, child: Icon(icon, color: scheme.onPrimaryContainer)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
            if (chip != null) Chip(label: Text(chip), visualDensity: VisualDensity.compact),
          ]),
          const SizedBox(height: 4),
          Text(body, style: TextStyle(color: scheme.onSurfaceVariant, height: 1.5)),
        ])),
      ]),
    ),
  );
}

class V12HubScreen extends StatelessWidget {
  const V12HubScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(context, 'سكون v12', 'خطوط كثيرة، مكتبات أكثر، واحترافية أعلى — للهاتف والموقع.', [
        _card(context, Icons.font_download_rounded, 'استوديو الخطوط', '٢٠ عائلة عربية ولاتينية وعرض وأحادية + خط آيفون نظامي/مشابه.', chip: 'جديد'),
        _card(context, Icons.map_rounded, 'sukoon_maps', 'خرائط هادئة فاتحة/داكنة، دبابيس بذرة، مسارات وتجميع.'),
        _card(context, Icons.picture_as_pdf_rounded, 'sukoon_docs', 'فاتورة وتقرير PDF عربي حقيقي، Excel وCSV وZip.'),
        _card(context, Icons.storage_rounded, 'sukoon_store', 'تخزين محلي وخزنة آمنة وحقن تبعيات بسطر واحد.'),
        _card(context, Icons.extension_rounded, 'بيانات ووسائط أوسع', 'Bloc وترجمة ووقت عربي، معرض وتقويم ورسوم fl_chart وOTP.'),
        _card(context, Icons.verified_rounded, 'احترافية', 'CI وDependabot وقوالب وميزانيات أداء وقوائم أمان ووصول.'),
      ]);
}

class FontsScreenV12 extends StatefulWidget {
  const FontsScreenV12({super.key});
  @override
  State<FontsScreenV12> createState() => _FontsScreenV12State();
}

class _FontsScreenV12State extends State<FontsScreenV12> {
  String _selected = SukoonFonts.iphoneId;
  @override
  Widget build(BuildContext context) => _page(context, 'استوديو الخطوط', '٢٠ عائلة حقيقية مرخّصة OFL. خط آيفون: على أجهزة آبل يظهر خط النظام الحقيقي قانونيًا، وغيرها أقرب بديل مفتوح.', [
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final p in SukoonFonts.pairings) Chip(label: Text(p.nameAr)),
        ]),
        const SizedBox(height: 16),
        SukoonFontPicker(selectedId: _selected, onChanged: (id) => setState(() => _selected = id), maxHeight: 560),
      ]);
}

class LibrariesScreenV12 extends StatelessWidget {
  const LibrariesScreenV12({super.key});
  @override
  Widget build(BuildContext context) => _page(context, 'مكتبات v12', 'حزم اختيارية خفيفة فوق النواة — أضف ما تحتاجه فقط.', [
        _card(context, Icons.map_rounded, 'sukoon_maps', 'flutter_map: بلاطات CARTO/OSM، دبابيس، مسارات، تجميع، بطاقة مكان.', chip: 'جديد'),
        _card(context, Icons.picture_as_pdf_rounded, 'sukoon_docs', 'PDF عربي مضمّن الخط، طباعة ومشاركة، Excel/CSV/Zip.', chip: 'جديد'),
        _card(context, Icons.lock_rounded, 'sukoon_store', 'Hive CE + خزنة آمنة + get_it + كاش TTL وإعدادات.', chip: 'جديد'),
        _card(context, Icons.account_tree_rounded, 'sukoon_data+', 'Bloc هادئ، ترجمة ar/en، وقت نسبي عربي، عملات ومناطق زمنية.'),
        _card(context, Icons.photo_library_rounded, 'sukoon_media+', 'معرض photo_view، تقويم عربي، fl_chart، OTP، دول، هياكل تحميل.'),
        _card(context, Icons.devices_rounded, 'الجهاز والخلفية', 'sukoon_device وsukoon_backend كما في v10.'),
      ]);
}

class MapsDocsScreenV12 extends StatelessWidget {
  const MapsDocsScreenV12({super.key});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _page(context, 'خرائط ومستندات', 'معاينة كتالوج — الحزم الفعلية في packages/sukoon_maps وsukoon_docs.', [
      Container(
        height: 300,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), gradient: LinearGradient(colors: [scheme.primaryContainer, scheme.surfaceContainerHighest])),
        child: Stack(children: [
          const Center(child: Icon(Icons.map_rounded, size: 72)),
          Positioned(top: 60, right: 70, child: Icon(Icons.location_on_rounded, color: scheme.primary, size: 36)),
          Positioned(bottom: 70, left: 80, child: Icon(Icons.location_on_rounded, color: scheme.tertiary, size: 30)),
          Positioned(bottom: 16, right: 16, left: 16, child: Card(child: ListTile(leading: const Icon(Icons.place_rounded), title: const Text('وسط البلد، القاهرة'), subtitle: const Text('٢٫٤ كم • مسار هادئ'), trailing: FilledButton(onPressed: () {}, child: const Text('الاتجاهات'))))),
        ]),
      ),
      const SizedBox(height: 16),
      _card(context, Icons.receipt_long_rounded, 'فاتورة PDF عربية', 'A4 RTL بخط IBM Plex Sans Arabic مضمّن، جاهزة للطباعة والمشاركة.'),
      _card(context, Icons.table_chart_rounded, 'Excel وCSV وZip', 'تصدير عربي بورقة RTL وUTF-8 BOM وأرشيف مضغوط.'),
    ]);
  }
}

class CalendarOtpScreenV12 extends StatelessWidget {
  const CalendarOtpScreenV12({super.key});
  @override
  Widget build(BuildContext context) => _page(context, 'تقويم وتحقق ومعرض', 'من sukoon_media الموسّعة في v12.', [
        _card(context, Icons.calendar_month_rounded, 'تقويم عربي', 'ديسمبر ٢٠٢٦، عطلة جمعة/سبت، علامات بذرة ذهبية للأحداث.'),
        _card(context, Icons.pin_rounded, 'رمز تحقق OTP', 'حقول هادئة مع منتقي دول: ٥٢ دولة، العربية أولًا ومصر في المقدمة.'),
        _card(context, Icons.photo_library_rounded, 'معرض صور', 'سحب وتكبير photo_view مع عدّاد عربي وتعليق.'),
        _card(context, Icons.show_chart_rounded, 'رسوم fl_chart', 'خطوط وأعمدة بألوان سكون وتسميات عربية.'),
        _card(context, Icons.crop_rounded, 'قصّ صور', 'مغلّف محروس مع توثيق إعداد المنصة.'),
      ]);
}

class StorageScreenV12 extends StatelessWidget {
  const StorageScreenV12({super.key});
  @override
  Widget build(BuildContext context) => _page(context, 'تخزين وخزنة', 'من sukoon_store — إعداد بسطر واحد.', [
        _card(context, Icons.storage_rounded, 'SukoonStore', 'قيم مكتوبة الأنواع على Hive CE مع بديل ذاكرة للاختبار والويب.'),
        _card(context, Icons.lock_rounded, 'SukoonSecureVault', 'أسرار في تخزين المنصة الآمن، محروسة لا تنهار بدون إعداد.'),
        _card(context, Icons.cached_rounded, 'كاش TTL', 'انتهاء صلاحية مع بقاء البيانات القديمة عند خطأ الشبكة.'),
        _card(context, Icons.settings_rounded, 'إعدادات محفوظة', 'SukoonSetting<T> يربط الواجهة بالتخزين تلقائيًا.'),
        _card(context, Icons.hub_rounded, 'حقن تبعيات', 'SukoonDI على get_it بتسجيل آمن متكرر.'),
      ]);
}

class ProfessionalScreenV12 extends StatelessWidget {
  const ProfessionalScreenV12({super.key});
  @override
  Widget build(BuildContext context) => _page(context, 'احترافية v12', 'ما يجعل المكتبة جاهزة لفريق وإنتاج حقيقي.', [
        _card(context, Icons.fact_check_rounded, 'CI تلقائي', 'تحليل واختبارات النواة وكل الحزم وTypeScript للويب.'),
        _card(context, Icons.update_rounded, 'Dependabot', 'تحديثات مجمّعة أسبوعيًا لـ pub وnpm وActions.'),
        _card(context, Icons.speed_rounded, 'ميزانيات أداء وحجم', 'أداة bundle_report وقوائم وصول وأمان OWASP وإصدار.'),
        _card(context, Icons.handshake_rounded, 'حوكمة', 'CONTRIBUTING وSECURITY وCODE_OF_CONDUCT وقوالب Issues/PR.'),
        _card(context, Icons.workspace_premium_rounded, 'Melos', 'سكربتات مونوريبو: bootstrap وanalyze وtest.'),
      ]);
}

class AiProvidersScreenV12 extends StatelessWidget {
  const AiProvidersScreenV12({super.key});
  @override
  Widget build(BuildContext context) => _page(context, 'مزوّدو ذكاء اصطناعي', 'من sukoon_plus: بثّ حي موصول بمحادثة سكون، وضع تجريبي بدون مفتاح.', [
        _card(context, Icons.smart_toy_rounded, 'OpenAI', 'بثّ SSE ونماذج قابلة للاستبدال، المفتاح من خزنة آمنة.', chip: 'بثّي'),
        _card(context, Icons.psychology_rounded, 'Anthropic Claude', 'بثّ رسائل مع محلّل أحداث مختبَر بفيكستشرز.', chip: 'بثّي'),
        _card(context, Icons.auto_awesome_rounded, 'Google Gemini', 'بثّ توليد عربي وإنجليزي بنفس واجهة المحادثة.', chip: 'بثّي'),
        _card(context, Icons.shield_rounded, 'أمان المفاتيح', 'لا مفاتيح مكتوبة في الكود؛ للإنتاج وكيل خادمي عبر baseUrlOverride.'),
      ]);
}

class PaymentsScreenV12 extends StatelessWidget {
  const PaymentsScreenV12({super.key});
  @override
  Widget build(BuildContext context) => _page(context, 'مدفوعات وإعلانات', 'جسور محروسة: تعمل تجريبيًا فورًا، وحقيقيًا بعد إعداد الحساب.', [
        _card(context, Icons.workspace_premium_rounded, 'مشتريات داخل التطبيق', 'جدار دفع هادئ وآلة حالة شراء مختبَرة، متجر تجريبي افتراضيًا.'),
        _card(context, Icons.credit_card_rounded, 'Stripe', 'ورقة دفع Payment Sheet محروسة، الخادم على المضيف.'),
        _card(context, Icons.ads_click_rounded, 'AdMob', 'بانر وإعلان أصلي ببطاقة سكون عند الإعداد.'),
        _card(context, Icons.lock_rounded, 'تحقق خادمي', 'منح المزايا بدون تحقق خادمي للتجربة فقط — موثّق بوضوح.'),
      ]);
}

class VoicePlusScreenV12 extends StatelessWidget {
  const VoicePlusScreenV12({super.key});
  @override
  Widget build(BuildContext context) => _page(context, 'صوت عربي', 'نطق وتعرّف على الكلام موصولان بكرة استماع سكون.', [
        _card(context, Icons.record_voice_over_rounded, 'نطق عربي TTS', 'قراءة الردود بصوت عربي مع تحكم بالسرعة.'),
        _card(context, Icons.mic_rounded, 'تعرّف على الكلام STT', 'إملاء عربي حي داخل المحادثة والبحث.'),
        _card(context, Icons.play_circle_rounded, 'فيديو وصوت خلفي', 'مشغّل Chewie بثيم سكون وهيكل audio_service.'),
        _card(context, Icons.nfc_rounded, 'NFC وبلوتوث', 'قارئ NFC حقيقي وماسح BLE تجريبي بواجهة توصيل موثّقة.'),
      ]);
}

class BrowserDeviceScreenV12 extends StatelessWidget {
  const BrowserDeviceScreenV12({super.key});
  @override
  Widget build(BuildContext context) => _page(context, 'متصفح وجهاز', 'متصفح داخل التطبيق ومعلومات جهاز وروابط وترميز جغرافي.', [
        _card(context, Icons.language_rounded, 'متصفح سكون', 'WebView بشريط جزيرة هادئ وتقدّم تحميل.'),
        _card(context, Icons.phone_android_rounded, 'معلومات الجهاز والتطبيق', 'طراز ونظام وإصدار وواي فاي ببطاقات نظيفة.'),
        _card(context, Icons.link_rounded, 'روابط خارجية', 'فتح آمن للروابط والبريد والهاتف.'),
        _card(context, Icons.place_rounded, 'ترميز جغرافي واتجاهات', 'عناوين وإحداثيات وبطاقة خطوات ووقت وصول.'),
        _card(context, Icons.widgets_rounded, 'ودجت واختصارات', 'home_widget وquick_actions وخدمة خلفية محروسة.'),
      ]);
}

class AnalyticsScreenV12 extends StatelessWidget {
  const AnalyticsScreenV12({super.key});
  @override
  Widget build(BuildContext context) => _page(context, 'تحليلات وأعطال', 'قياس هادئ وتقارير أعطال بدون إزعاج المستخدم.', [
        _card(context, Icons.insights_rounded, 'تحليلات وقمع', 'أحداث وقمع تحويل بمصارف ذاكرة وكونسول وFirebase.'),
        _card(context, Icons.bug_report_rounded, 'Sentry', 'تهيئة محروسة وفتات خبز سياقية عند وجود DSN.'),
        _card(context, Icons.filter_alt_rounded, 'Mixpanel', 'مصرف مخصّص بمثال توصيل كامل في التوثيق.'),
        _card(context, Icons.privacy_tip_rounded, 'خصوصية', 'لا تتبّع افتراضيًا؛ كل شيء اختياري وموثّق.'),
      ]);
}
