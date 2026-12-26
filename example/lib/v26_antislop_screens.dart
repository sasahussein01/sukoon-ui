import 'package:sukoon_ui/sukoon_ui.dart';
// Direct import until the parent adds v26 to lib/sukoon_ui.dart exports.

// Sukoon UI v26 (part A) — anti-slop flagship redesign + audit screens.
// Arabic RTL, calm frosted glass, black island, petal + gold seed,
// no glow, no emoji icons. The "before" is a deliberate slop mock
// (equal cards, uniform gaps, one radius, gradient tiles, centred
// vague copy) modelled on screenshots 107/198; the "after" rebuilds
// the same wallet/home facts with editorial header, asymmetric spans
// and hairline ledger rows. Demo is a catalog, library is the product.

const _ink = Color(0xFF15231A);
const _sage = Color(0xFF3E5C48);
const _muted = Color(0xFF5A6A5C);
const _deep = Color(0xFF122019);
const _island = Color(0xFF0B0F0C);
const _cream = Color(0xFFF3EFE3);
const _gold = Color(0xFFC9A86A);
const _paper = Color(0xFFF4F1E6);

TextStyle _t(double size, {FontWeight w = FontWeight.w600, Color? c}) =>
    TextStyle(fontSize: size, fontWeight: w, color: c ?? _ink, height: 1.8);

Widget _page(List<Widget> children) => Scaffold(
  backgroundColor: _paper,
  body: SafeArea(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
      children: children,
    ),
  ),
);

// --- The slop mock: everything the audit flags, on purpose. ----------------

Widget _slopCard(String title, String sub) => Container(
  height: 104,
  margin: const EdgeInsets.only(bottom: 16),
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    gradient: const LinearGradient(
      colors: <Color>[Color(0xFF3E5C48), Color(0xFF9DB8A4)],
    ),
    borderRadius: BorderRadius.circular(28),
    boxShadow: const <BoxShadow>[
      BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 8)),
    ],
  ),
  child: Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          title,
          style: _t(17, w: FontWeight.w800, c: _cream),
        ),
        const SizedBox(height: 4),
        Text(sub, style: _t(14, c: _cream)),
      ],
    ),
  ),
);

Widget _beforeMock() => Column(
  children: <Widget>[
    Text(
      'مرحبًا بك في محفظتك',
      textAlign: TextAlign.center,
      style: _t(20, w: FontWeight.w800),
    ),
    const SizedBox(height: 16),
    Text(
      'كل ما تحتاجه في مكان واحد — تجربة رائعة بانتظارك',
      textAlign: TextAlign.center,
      style: _t(15, c: _muted),
    ),
    const SizedBox(height: 16),
    _slopCard('رصيدك', 'اكتشف المزيد'),
    _slopCard('تحويلاتك', 'بكل سهولة'),
    _slopCard('مدخراتك', 'نحو مستقبل أفضل'),
    _slopCard('مكافآتك', 'ميزات قوية'),
  ],
);

// --- The redesign: same facts, editorial composition. ----------------------

Widget _afterFlagship() => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: <Widget>[
    // Black island, one line, specific.
    Container(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 18, 12),
      decoration: BoxDecoration(
        color: _island,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: <Widget>[
          const SukoonSeedMarkV26(size: 8),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'الإيجار ٩٬٠٠٠ ج.م يُحوَّل الخميس ٩ صباحًا',
              style: _t(13.5, w: FontWeight.w700, c: _cream),
            ),
          ),
          Text('الخميس', style: _t(12.5, c: _gold)),
        ],
      ),
    ),
    const SizedBox(height: 28),
    const SukoonEditorialHeader(
      eyebrow: 'المحفظة · الثلاثاء ٢٦',
      title: '٤٨٬٢٥٠ ج.م، منها ٩٬٠٠٠ للإيجار',
      lede: 'راتب الشهر وصل اليوم ٩ صباحًا. بعد الإيجار يتبقى ٣٩٬٢٥٠ حتى ٢٥ الشهر.',
      numeral: '٠١',
    ),
    const SizedBox(height: 20),
    // Asymmetric row: one wide hero + one compact, not 2×2 clones.
    const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          flex: 5,
          child: SukoonAsymmetricTile(
            span: SukoonTileSpan.wide,
            label: 'متاح للتحويل الآن',
            value: '٣٩٬٢٥٠',
            caption: 'جنيه — بعد حجز الإيجار',
            dark: true,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: SukoonAsymmetricTile(
            span: SukoonTileSpan.compact,
            label: 'خطوات اليوم',
            value: '٨٬٤٢٠',
            caption: 'قبل المغرب',
          ),
        ),
      ],
    ),
    const SizedBox(height: 24),
    Row(
      children: <Widget>[
        const SukoonSeedMarkV26(size: 7),
        const SizedBox(width: 8),
        Text('آخر الحركات', style: _t(16, w: FontWeight.w800)),
        const SizedBox(width: 12),
        Expanded(child: Container(height: 1, color: const Color(0xFFD8D2BE))),
      ],
    ),
    // Ledger rows instead of three more cards.
    const SukoonSpecimenRow(
      index: '٠١',
      label: 'راتب الشهر',
      note: 'اليوم ٩ صباحًا · تحويل وارد',
      value: '+٤٥٬٠٠٠',
      valueColor: _sage,
    ),
    const SukoonSpecimenRow(
      index: '٠٢',
      label: 'متجر النور',
      note: 'اليوم · تسوق',
      value: '−٨٤٠',
    ),
    const SukoonSpecimenRow(
      index: '٠٣',
      label: 'عمر خالد',
      note: 'أمس · تحويل وارد',
      value: '+٢٬٥٠٠',
      valueColor: _sage,
    ),
    const SukoonSpecimenRow(
      index: '٠٤',
      label: 'اشتراك سكون برو',
      note: 'يوم ١ الشهر · اشتراكات',
      value: '−١٤٩',
      showHairline: false,
    ),
  ],
);

/// Flagship before/after: slop mock vs redesigned home/wallet.
class V26AntiSlopScreen extends StatelessWidget {
  const V26AntiSlopScreen({super.key});

  @override
  Widget build(BuildContext context) => _page(<Widget>[
    const SukoonEditorialHeader(
      eyebrow: 'سكون v26 · ضد السلوب',
      title: 'نفس المحفظة، من غير قالب',
      lede: 'بدّل بين قبل وبعد: نفس الأرقام، لكن التكوين بقى تحريريًا — بطل واحد، إيقاع متفاوت، وسطور دفتر بدل أكوام كروت.',
      numeral: '٢٦',
    ),
    const SizedBox(height: 24),
    SukoonBeforeAfterCard(
      before: _beforeMock(),
      after: _afterFlagship(),
      rationaleAr: 'قبل: أربع كروت متساوية وتدرّجات ونص ينفع لأي تطبيق. بعد: رقم واحد بطل، جزيرة سوداء بسطر محدد، وحركات كسطور دفتر بأرقامها ومواعيدها.',
    ),
  ]);
}

/// Audit screen: runs [SukoonSlopAudit] on the v14-home fixture and
/// the v26 flagship fixture and lists findings as ledger rows.
class V26AuditScreen extends StatelessWidget {
  const V26AuditScreen({super.key});

  Widget _verdict(String title, SukoonSlopAuditResult r, {bool dark = false}) {
    final Color ink = dark ? _cream : _ink;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 18, 8),
      decoration: BoxDecoration(
        color: dark ? _deep : const Color(0xFFFBF8EE),
        borderRadius: const BorderRadiusDirectional.only(
          topStart: Radius.circular(30),
          topEnd: Radius.circular(30),
          bottomStart: Radius.circular(30),
          bottomEnd: Radius.circular(9),
        ),
        border: Border.all(
          color: dark ? const Color(0x33F3EFE3) : const Color(0xFFD8D2BE),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                '${r.totalPoints}',
                style: SukoonTypeScaleV26.display(r.passed ? _sage : _gold),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '/ ٣٠ نقطة · ${r.gradeAr}',
                    style: _t(12.5, w: FontWeight.w700, c: ink),
                  ),
                ),
              ),
            ],
          ),
          Text(
            title,
            style: _t(15, w: FontWeight.w800, c: ink),
          ),
          const SizedBox(height: 8),
          if (r.findings.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'مفيش ملاحظات — التكوين والنص عدّوا القواعد الاثنتي عشرة.',
                style: _t(13.5, c: dark ? _cream : _muted),
              ),
            )
          else
            for (int i = 0; i < r.findings.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: r.findings[i].messageAr,
                note: '${r.findings[i].ruleId} · ${r.findings[i].evidence}',
                value: r.findings[i].severity.labelAr,
                dark: dark,
                showHairline: i != r.findings.length - 1,
              ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonSlopAuditResult before = SukoonSlopAudit.check(
      SukoonSlopAudit.slopFixtureV14Home,
    );
    final SukoonSlopAuditResult after = SukoonSlopAudit.check(
      SukoonSlopAudit.flagshipFixtureV26,
    );
    return _page(<Widget>[
      const SukoonEditorialHeader(
        eyebrow: 'مدقق السلوب · SukoonSlopAudit',
        title: 'نقاط سلوب، مش انطباع',
        lede: 'المدقق بيحكم على أرقام التخطيط والنص اللي بتغذيه بيها — مش على البكسلات. بوابة الشحن: المجموع ٥ أو أقل من ٣٠، و٦ فأكثر يعني إعادة تصميم.',
        numeral: '١٢',
      ),
      const SizedBox(height: 24),
      _verdict('قبل — نمط رئيسية v14 (لقطة ١٠٧)', before, dark: true),
      const SizedBox(height: 12),
      _verdict('بعد — رئيسية/محفظة v26', after),
      const SizedBox(height: 20),
      Text(
        'القاعدة العملية: شغّل المدقق على وصف شاشتك قبل ما تبنيها. '
        'لو المجموع ٦ فأكثر أعد التكوين، واصلح بالترتيب: مسافات ثم لون ثم خط ثم أيقونات ثم نص ثم حالات. '
        'مش بس غيّر الألوان. التفاصيل في docs/ANTI_SLOP.md.',
        style: _t(14, c: _muted),
      ),
    ]);
  }
}
