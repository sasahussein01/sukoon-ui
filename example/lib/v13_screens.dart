import 'package:sukoon_ui/sukoon_ui.dart';

import 'v11_screens.dart';
import 'v12_screens.dart';

// Sukoon UI v13 signature screens. Every screen is built ONLY from
// Identity V2 pieces (petal asymmetry, Living Stone, functional seed,
// seed dock) — no plain white rounded rectangles, no generic list tiles.
// If a screenshot of these could pass for Material/iOS, it has failed.

const _dockItems = <SukoonSigDockItem>[
  SukoonSigDockItem(icon: SukoonSigIconKind.home, label: 'الرئيسية'),
  SukoonSigDockItem(icon: SukoonSigIconKind.wallet, label: 'المحفظة'),
  SukoonSigDockItem(icon: SukoonSigIconKind.agent, label: 'الوكيل'),
  SukoonSigDockItem(icon: SukoonSigIconKind.settings, label: 'الإعدادات'),
];

Color _ink(bool dark) =>
    dark ? SukoonIdentityColors.inkOnOnyx : SukoonIdentityColors.inkOnIvory;
Color _muted(bool dark) =>
    dark ? SukoonIdentityColors.mutedOnOnyx : SukoonIdentityColors.mutedOnIvory;

const _tealGradient = LinearGradient(
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
  colors: [
    Color(0xFF0E8A6D),
    SukoonIdentityColors.teal,
    SukoonIdentityColors.tealDeep,
  ],
);

/// Themed stone scaffold: backdrop + scrolling content + floating seed
/// dock. The dock floats over content; content pads clear of it.
class _SigScaffold extends StatefulWidget {
  const _SigScaffold({
    required this.dark,
    required this.tab,
    required this.children,
    this.centerAction = false,
  });

  final bool dark;
  final int tab;
  final List<Widget> children;
  final bool centerAction;

  @override
  State<_SigScaffold> createState() => _SigScaffoldState();
}

class _SigScaffoldState extends State<_SigScaffold> {
  late int _tab = widget.tab;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: widget.dark
          ? SukoonTheme.dark(preset: SukoonPreset.onyxOlive)
          : SukoonTheme.light(preset: SukoonPreset.onyxOlive),
      child: Stack(
        children: [
          Positioned.fill(
            child: SukoonSigBackdrop(
              dark: widget.dark,
              child: const SizedBox.expand(),
            ),
          ),
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 150),
            children: widget.children,
          ),
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            child: SukoonSigDock(
              items: _dockItems,
              selectedIndex: _tab,
              dark: widget.dark,
              centerAction: widget.centerAction ? () {} : null,
              onSelected: (i) => setState(() => _tab = i),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _eyebrow(String text, bool dark) => Row(
  children: [
    const SukoonSigSeed(size: 13, ring: true),
    const SizedBox(width: 9),
    Text(
      text,
      style: TextStyle(
        color: dark ? SukoonIdentityColors.gold : SukoonIdentityColors.goldDeep,
        fontSize: 13,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.4,
      ),
    ),
  ],
);

Widget _title(String text, bool dark, {double size = 30}) => Text(
  text,
  style: TextStyle(
    color: _ink(dark),
    fontSize: size,
    height: 1.25,
    fontWeight: FontWeight.w800,
  ),
);

Widget _sub(String text, bool dark) => Text(
  text,
  style: TextStyle(color: _muted(dark), fontSize: 14.5, height: 1.55),
);

/// Asymmetric offset wrapper: alternate cards lean start/end so the page
/// rhythm itself is petal-like, never a centred column of equal cards.
Widget _lean(Widget child, {bool end = false}) => Padding(
  padding: EdgeInsetsDirectional.only(start: end ? 34 : 0, end: end ? 0 : 34),
  child: child,
);

// ---------------------------------------------------------------------------
// Signature controls showcase
// ---------------------------------------------------------------------------

class SignatureControlsScreen extends StatefulWidget {
  const SignatureControlsScreen({super.key});
  @override
  State<SignatureControlsScreen> createState() =>
      _SignatureControlsScreenState();
}

class _SignatureControlsScreenState extends State<SignatureControlsScreen> {
  bool _toggle = true;
  bool _check = true;
  int _radio = 0;
  int _segment = 1;
  double _slider = 0.62;
  int _chip = 0;

  @override
  Widget build(BuildContext context) {
    const dark = false;
    return _SigScaffold(
      dark: dark,
      tab: 0,
      children: [
        _eyebrow('هوية سكون V2', dark),
        const SizedBox(height: 8),
        _title('عناصر لا تُشبه أحدًا', dark),
        const SizedBox(height: 6),
        _sub(
          'بتلة غير متماثلة، حجر حيّ بحبيبات، وبذرة ذهبية تعمل في كل عنصر.',
          dark,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SukoonSigButton(
                label: 'ابدأ الآن',
                icon: SukoonSigIconKind.agent,
                onPressed: () {},
              ),
            ),
            const SizedBox(width: 12),
            SukoonSigButton(label: 'استكشف', filled: false, onPressed: () {}),
          ],
        ),
        const SizedBox(height: 12),
        _lean(
          SukoonSigCard(
            dark: dark,
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SukoonSigToggle(
                        value: _toggle,
                        label: 'وضع الهدوء',
                        onChanged: (v) => setState(() => _toggle = v),
                      ),
                    ),
                    const SukoonSigLoader(size: 46),
                  ],
                ),
                SukoonSigSlider(
                  value: _slider,
                  label: 'قوة التوهّج',
                  valueLabel: '${(_slider * 100).round()}٪',
                  onChanged: (v) => setState(() => _slider = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 11),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            for (final (i, label) in ['الكل', 'محفظة', 'وكيل', 'صحة'].indexed)
              SukoonSigChip(
                label: label,
                selected: _chip == i,
                onTap: () => setState(() => _chip = i),
              ),
          ],
        ),
        const SizedBox(height: 12),
        const SukoonSigInput(
          label: 'اسمك',
          hint: 'اكتب اسمك هنا…',
          icon: SukoonSigIconKind.search,
        ),
        const SizedBox(height: 12),
        SukoonSigSegmented(
          labels: const ['يوم', 'أسبوع', 'شهر'],
          selectedIndex: _segment,
          onChanged: (i) => setState(() => _segment = i),
        ),
        const SizedBox(height: 11),
        _lean(
          end: true,
          SukoonSigCard(
            dark: dark,
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SukoonSigCheckbox(
                        value: _check,
                        label: 'تذكير',
                        onChanged: (v) => setState(() => _check = v),
                      ),
                    ),
                    SukoonSigRadio<int>(
                      value: 0,
                      groupValue: _radio,
                      label: 'هادئ',
                      onChanged: (v) => setState(() => _radio = v),
                    ),
                    const SizedBox(width: 14),
                    SukoonSigRadio<int>(
                      value: 1,
                      groupValue: _radio,
                      label: 'حيوي',
                      onChanged: (v) => setState(() => _radio = v),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const SukoonSigProgress(value: 0.72, label: 'نموّ هدف الادخار'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Signature home (dark Onyx / light Ivory)
// ---------------------------------------------------------------------------

class SignatureHomeScreen extends StatelessWidget {
  const SignatureHomeScreen({super.key, this.dark = true});
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return _SigScaffold(
      dark: dark,
      tab: 0,
      centerAction: true,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _eyebrow('مساء الهدوء', dark),
                  const SizedBox(height: 6),
                  _title('أهلًا، سارة', dark, size: 28),
                ],
              ),
            ),
            SukoonSigCard(
              dark: dark,
              padding: const EdgeInsets.all(11),
              child: SukoonSigIcon(
                SukoonSigIconKind.bell,
                size: 24,
                color: dark
                    ? SukoonIdentityColors.mint
                    : SukoonIdentityColors.tealDeep,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Hero: petal + seed-notch + aurora edge, leaning end.
        _lean(
          SukoonSigCard(
            hero: true,
            dark: dark,
            gradient: _tealGradient,
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    SukoonSigSeed(size: 14),
                    SizedBox(width: 8),
                    Text(
                      'رصيد المحفظة',
                      style: TextStyle(
                        color: Color(0xFFC9EBDD),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  '٤٨٬٢٥٠ ج.م',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'نمت بذرتك ١٢٪ هذا الشهر',
                  style: TextStyle(color: Color(0xFF9FE8CB), fontSize: 14),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: SukoonSigButton(
                        label: 'حوّل',
                        filled: false,
                        onPressed: () {},
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SukoonSigButton(label: 'اشحن', onPressed: () {}),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        const SukoonSigSectionHeader(
          title: 'يومك في سكون',
          actionLabel: 'الكل',
        ),
        const SizedBox(height: 14),
        SukoonSigTile(
          title: 'الوكيل لخّص بريدك',
          subtitle: '٣ رسائل مهمة، واجتماعك بعد ساعة',
          icon: SukoonSigIconKind.agent,
          selected: true,
          trailing: const SukoonSigSeed(size: 14, ring: true),
        ),
        SukoonSigTile(
          title: 'هدف السفر يقترب',
          subtitle: '٧٢٪ من بذرة الرحلة نمت',
          icon: SukoonSigIconKind.star,
          isLast: true,
        ),
        const SizedBox(height: 4),
        _lean(
          end: true,
          SukoonSigCard(
            dark: dark,
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
            child: const SukoonSigProgress(
              value: 0.72,
              label: 'نموّ بذرة هذا الأسبوع',
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Signature wallet
// ---------------------------------------------------------------------------

class SignatureWalletScreen extends StatefulWidget {
  const SignatureWalletScreen({super.key});
  @override
  State<SignatureWalletScreen> createState() => _SignatureWalletScreenState();
}

class _SignatureWalletScreenState extends State<SignatureWalletScreen> {
  int _segment = 0;
  double _amount = 0.45;

  @override
  Widget build(BuildContext context) {
    const dark = true;
    return _SigScaffold(
      dark: dark,
      tab: 1,
      children: [
        _eyebrow('محفظة سكون', dark),
        const SizedBox(height: 8),
        _title('مالك ينمو بهدوء', dark),
        const SizedBox(height: 14),
        _lean(
          end: true,
          SukoonSigCard(
            hero: true,
            dark: dark,
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color(0xFF2A2110),
                Color(0xFF143327),
                SukoonIdentityColors.tealDeep,
              ],
            ),
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    SukoonSigIcon(
                      SukoonSigIconKind.wallet,
                      size: 24,
                      color: SukoonIdentityColors.gold,
                    ),
                    SizedBox(width: 9),
                    Text(
                      'البطاقة الذهبية',
                      style: TextStyle(
                        color: SukoonIdentityColors.gold,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Spacer(),
                    Text(
                      '•• ٤٢١٧',
                      style: TextStyle(color: Color(0xFF9DB4A6), fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  '١٢٨٬٩٠٠ ج.م',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'متاح للتحويل الفوري',
                  style: TextStyle(color: Color(0xFF9FE8CB), fontSize: 14),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        SukoonSigSegmented(
          labels: const ['تحويل', 'طلب', 'ادخار'],
          selectedIndex: _segment,
          onChanged: (i) => setState(() => _segment = i),
        ),
        const SizedBox(height: 16),
        _lean(
          SukoonSigCard(
            dark: dark,
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
            child: SukoonSigSlider(
              value: _amount,
              label: 'مبلغ التحويل',
              valueLabel: '${(_amount * 10000).round()} ج.م',
              onChanged: (v) => setState(() => _amount = v),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SukoonSigButton(
          label: 'أكّد التحويل',
          icon: SukoonSigIconKind.check,
          expand: true,
          onPressed: () {},
        ),
        const SizedBox(height: 14),
        const SukoonSigSectionHeader(title: 'آخر الحركات'),
        const SizedBox(height: 14),
        SukoonSigTile(
          title: 'راتب الشهر',
          subtitle: 'اليوم · تحويل وارد',
          icon: SukoonSigIconKind.wallet,
          selected: true,
          trailing: const Text(
            '+٤٥٬٠٠٠',
            style: TextStyle(
              color: SukoonIdentityColors.mint,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SukoonSigTile(
          title: 'قهوة الصباح',
          subtitle: 'أمس · بطاقة ذهبية',
          icon: SukoonSigIconKind.heart,
          trailing: const Text(
            '-١٨٠',
            style: TextStyle(
              color: SukoonIdentityColors.gold,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SukoonSigTile(
          title: 'بذرة الادخار الأسبوعية',
          subtitle: 'الاثنين · نمو تلقائي',
          icon: SukoonSigIconKind.star,
          isLast: true,
          trailing: const Text(
            '-٢٬٠٠٠',
            style: TextStyle(
              color: SukoonIdentityColors.gold,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Signature agent
// ---------------------------------------------------------------------------

class SignatureAgentScreen extends StatelessWidget {
  const SignatureAgentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const dark = true;
    return _SigScaffold(
      dark: dark,
      tab: 2,
      children: [
        Row(
          children: [
            const SukoonSigLoader(size: 58),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _eyebrow('وكيل سكون', dark),
                  const SizedBox(height: 4),
                  _title('أنا هنا، بهدوء', dark, size: 24),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        // Agent bubble leans end, user bubble leans start: asymmetry is
        // the conversation rhythm, not two grey rounded rectangles.
        _lean(
          SukoonSigCard(
            hero: true,
            dark: dark,
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Text(
              'صباح الخير. رتّبت يومك: اجتماعك ١٠ صباحًا، وبذرة ادخارك نمت ٧٢٪. أبدأ بتلخيص البريد؟',
              style: TextStyle(color: _ink(dark), fontSize: 15.5, height: 1.6),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _lean(
          end: true,
          SukoonSigCard(
            dark: dark,
            gradient: _tealGradient,
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: const Text(
              'نعم، وذكّرني بتحويل الإيجار',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15.5,
                height: 1.55,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _lean(
          SukoonSigCard(
            dark: dark,
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تم. ٣ رسائل تحتاج ردك، والإيجار يُحوَّل غدًا ٩ صباحًا.',
                  style: TextStyle(
                    color: _ink(dark),
                    fontSize: 15.5,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 10),
                const SukoonSigProgress(value: 0.85, label: 'ثقة الوكيل'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            SukoonSigChip(
              label: 'لخّص البريد',
              icon: SukoonSigIconKind.bell,
              selected: true,
              onTap: () {},
            ),
            SukoonSigChip(label: 'خطّط أسبوعي', onTap: () {}),
            SukoonSigChip(label: 'راجع مصاريفي', onTap: () {}),
          ],
        ),
        const SizedBox(height: 20),
        const SukoonSigInput(
          label: 'اسأل الوكيل',
          hint: 'اكتب بهدوء…',
          icon: SukoonSigIconKind.agent,
        ),
        const SizedBox(height: 16),
        SukoonSigButton(
          label: 'أرسل للوكيل',
          icon: SukoonSigIconKind.agent,
          expand: true,
          onPressed: () {},
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Signature settings
// ---------------------------------------------------------------------------

class SignatureSettingsScreen extends StatefulWidget {
  const SignatureSettingsScreen({super.key});
  @override
  State<SignatureSettingsScreen> createState() =>
      _SignatureSettingsScreenState();
}

class _SignatureSettingsScreenState extends State<SignatureSettingsScreen> {
  bool _calm = true;
  bool _notify = false;
  int _theme = 0;
  double _glow = 0.55;

  @override
  Widget build(BuildContext context) {
    const dark = false;
    return _SigScaffold(
      dark: dark,
      tab: 3,
      children: [
        _eyebrow('إعدادات سكون', dark),
        const SizedBox(height: 8),
        _title('هدوؤك، على ذوقك', dark),
        const SizedBox(height: 20),
        _lean(
          SukoonSigCard(
            hero: true,
            dark: dark,
            gradient: _tealGradient,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: SukoonPetal.resolved(
                      Directionality.of(context),
                      0.62,
                    ),
                    color: Colors.white.withValues(alpha: 0.16),
                    border: Border.all(
                      color: SukoonIdentityColors.gold,
                      width: 1.4,
                    ),
                  ),
                  child: const Center(
                    child: SukoonSigSeed(size: 24, ring: true),
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'سارة الحسيني',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'عضوية البذرة الذهبية',
                        style: TextStyle(
                          color: Color(0xFF9FE8CB),
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        SukoonSigSegmented(
          labels: const ['عاجي', 'أونيكس', 'تلقائي'],
          selectedIndex: _theme,
          onChanged: (i) => setState(() => _theme = i),
        ),
        const SizedBox(height: 16),
        _lean(
          end: true,
          SukoonSigCard(
            dark: dark,
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SukoonSigToggle(
                  value: _calm,
                  label: 'وضع الهدوء الليلي',
                  onChanged: (v) => setState(() => _calm = v),
                ),
                const SizedBox(height: 14),
                SukoonSigToggle(
                  value: _notify,
                  label: 'إشعارات الجزيرة',
                  onChanged: (v) => setState(() => _notify = v),
                ),
                SukoonSigSlider(
                  value: _glow,
                  label: 'توهّج الحواف الشفقية',
                  valueLabel: '${(_glow * 100).round()}٪',
                  onChanged: (v) => setState(() => _glow = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const SukoonSigSectionHeader(title: 'حسابك'),
        const SizedBox(height: 14),
        SukoonSigTile(
          title: 'الأمان والبصمة',
          subtitle: 'قفل البذرة مفعّل',
          icon: SukoonSigIconKind.check,
          selected: true,
        ),
        SukoonSigTile(
          title: 'اللغة والخط',
          subtitle: 'العربية · خط سكون',
          icon: SukoonSigIconKind.settings,
        ),
        SukoonSigTile(
          title: 'المفضلة',
          subtitle: '١٢ عنصرًا محفوظًا',
          icon: SukoonSigIconKind.heart,
          isLast: true,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Lottie gallery (core grid inside identity chrome)
// ---------------------------------------------------------------------------

class LottieGalleryScreenV13 extends StatelessWidget {
  const LottieGalleryScreenV13({super.key});

  @override
  Widget build(BuildContext context) {
    const dark = true;
    return _SigScaffold(
      dark: dark,
      tab: 2,
      children: [
        _eyebrow('حركة سكون', dark),
        const SizedBox(height: 8),
        _title('معرض لوتي', dark),
        const SizedBox(height: 6),
        _sub('١٢ حركة أصلية مرسومة للبذرة والبتلة، جاهزة بسطر واحد.', dark),
        const SizedBox(height: 20),
        const SukoonLottieGalleryGrid(),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// V13 hub — leads with identity, catalog cards lean alternately
// ---------------------------------------------------------------------------

class V13HubScreen extends StatelessWidget {
  const V13HubScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(
      context,
    ).push(SukoonSigPetalRoute<void>(builder: (_) => Scaffold(body: screen)));
  }

  @override
  Widget build(BuildContext context) {
    const dark = true;
    final cards = <(SukoonSigIconKind, String, String, Widget)>[
      (
        SukoonSigIconKind.star,
        'الهوية V2',
        'بتلة وحجر حيّ وبذرة تعمل — العناصر الموقّعة كلها.',
        const SignatureControlsScreen(),
      ),
      (
        SukoonSigIconKind.agent,
        'معرض لوتي',
        '١٢ حركة أصلية + محرّر تحكم كامل.',
        const LottieGalleryScreenV13(),
      ),
      (
        SukoonSigIconKind.bell,
        'Sukoon Smooth',
        'أداء ناعم: عزل إعادة الرسم، فيزياء هادئة، كشف التعليق.',
        const SignatureHomeScreen(dark: true),
      ),
      (
        SukoonSigIconKind.settings,
        'Studio Pro V2',
        'استوديوهات التناسق والتدرج والظل والشكل.',
        const StudioProScreenV11(),
      ),
      (
        SukoonSigIconKind.wallet,
        'مكتبات سكون',
        'خرائط ومستندات وتخزين وبيانات — أضف ما تحتاجه فقط.',
        const LibrariesScreenV12(),
      ),
    ];
    return _SigScaffold(
      dark: dark,
      tab: 0,
      centerAction: true,
      children: [
        _eyebrow('سكون UI · الإصدار ١٣', dark),
        const SizedBox(height: 8),
        _title('هوية لا تُنسى', dark, size: 34),
        const SizedBox(height: 6),
        _sub(
          'ليست Material ولا iOS: بتلة غير متماثلة، حجر حيّ، وبذرة ذهبية تقود كل شاشة.',
          dark,
        ),
        const SizedBox(height: 20),
        _lean(
          SukoonSigCard(
            hero: true,
            dark: dark,
            gradient: _tealGradient,
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    SukoonSigLoader(size: 54),
                    SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'ازرع بذرة…\nفتزهر الواجهة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          height: 1.35,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SukoonSigButton(
                  label: 'جرّب العناصر الموقّعة',
                  icon: SukoonSigIconKind.star,
                  expand: true,
                  onPressed: () =>
                      _open(context, const SignatureControlsScreen()),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        const SukoonSigSectionHeader(title: 'استكشف سكون'),
        const SizedBox(height: 14),
        for (final (i, card) in cards.indexed) ...[
          _lean(
            end: i.isOdd,
            SukoonSigCard(
              dark: dark,
              onTap: () => _open(context, card.$4),
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: SukoonPetal.resolved(
                        Directionality.of(context),
                        0.55,
                      ),
                      gradient: _tealGradient,
                    ),
                    child: Center(
                      child: SukoonSigIcon(
                        card.$1,
                        size: 25,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.$2,
                          style: TextStyle(
                            color: _ink(dark),
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          card.$3,
                          style: TextStyle(
                            color: _muted(dark),
                            fontSize: 13.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SukoonSigSeed(size: 13, ring: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}
