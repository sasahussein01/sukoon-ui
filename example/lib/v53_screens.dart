import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v53 demo — controls generation 14. Quad-room
// live island (four transitions in one black island),
// export bundle whose manifest carries byte sizes and
// FNV-1a checksums with a verify function, schedule merge
// with explained automatic conflict rules, six-stage undo
// swipe preview. Remaining textual hubs recomposed with
// controls: search, store, profile (dark). Solid calm
// surfaces, functional glass only island/sheet, one sage
// accent, gold seed micro, no glow/gradient/emoji icons.
// Sample data declared in place; counts derived.

void _push(
  BuildContext context,
  String title,
  Widget screen, {
  bool dark = false,
}) {
  final palette = SukoonV28Palette.of(dark);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        extendBody: true,
        backgroundColor: palette.background,
        appBar: AppBar(
          title: Text(title),
          backgroundColor: palette.background,
          foregroundColor: palette.ink,
          elevation: 0,
        ),
        body: screen,
      ),
    ),
  );
}

void _snack(BuildContext context, String m) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));
}

String _ar(num v) => v.round().toString().replaceAllMapped(
  RegExp(r'\d'),
  (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)],
);

String _arDec(double v) => v
    .toStringAsFixed(1)
    .replaceAll('.', '٫')
    .replaceAllMapped(RegExp(r'\d'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]);

BorderRadiusDirectional _petal(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

Widget _page(List<Widget> children, {bool dark = false}) {
  final palette = SukoonV28Palette.of(dark);
  return ColoredBox(
    color: palette.background,
    child: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
        children: children,
      ),
    ),
  );
}

Widget _card(Widget child, {bool dark = false}) {
  final palette = SukoonV28Palette.of(dark);
  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: palette.surface,
      borderRadius: _petal(30),
      border: Border.all(color: palette.hairline),
    ),
    child: child,
  );
}

Widget _section(String text, {bool dark = false}) {
  final palette = SukoonV28Palette.of(dark);
  return Padding(
    padding: const EdgeInsets.only(top: 32, bottom: 14),
    child: Row(
      children: <Widget>[
        SukoonSeedMarkV26(size: 8, color: palette.seed),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: SukoonTypeScaleV26.eyebrow(palette.muted)),
        ),
      ],
    ),
  );
}

Widget _valueHead(
  String title,
  String value,
  String caption, {
  bool dark = false,
}) {
  final palette = SukoonV28Palette.of(dark);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(title, style: SukoonTypeScaleV26.title(palette.ink)),
          ),
          Text(value, style: SukoonTypeScaleV26.display(palette.accent)),
        ],
      ),
      const SizedBox(height: 4),
      Text(caption, style: SukoonTypeScaleV26.body(palette.muted)),
    ],
  );
}

Widget _note(String text, {bool dark = false}) {
  final palette = SukoonV28Palette.of(dark);
  return Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Text(text, style: SukoonTypeScaleV26.caption(palette.muted)),
  );
}

Widget _navRow(
  BuildContext context,
  String index,
  String label,
  String value,
  String note,
  Widget screen, {
  bool dark = false,
}) {
  return InkWell(
    onTap: () => _push(context, label, screen, dark: dark),
    child: SukoonSpecimenRow(
      index: index,
      label: label,
      value: value,
      note: note,
    ),
  );
}

// --- shared sample data (declared, derived counts) ---

List<SukoonRoomSceneV53> _rooms(String a, String b, String c, String d) =>
    <SukoonRoomSceneV53>[
      SukoonRoomSceneV53(
        name: a,
        fromScene: 'صباح',
        toScene: 'عمل',
        fromTemp: 20,
        toTemp: 23,
        startMinute: 480,
        durationMinutes: 60,
      ),
      SukoonRoomSceneV53(
        name: b,
        fromScene: 'هدوء',
        toScene: 'قراءة',
        fromTemp: 21,
        toTemp: 22.5,
        startMinute: 495,
        durationMinutes: 45,
      ),
      SukoonRoomSceneV53(
        name: c,
        fromScene: 'نوم',
        toScene: 'استيقاظ',
        fromTemp: 19,
        toTemp: 22,
        startMinute: 470,
        durationMinutes: 80,
      ),
      SukoonRoomSceneV53(
        name: d,
        fromScene: 'طبخ',
        toScene: 'عشاء',
        fromTemp: 24,
        toTemp: 21.5,
        startMinute: 500,
        durationMinutes: 50,
      ),
    ];

const List<SukoonScheduleSlotV53> _sourceSlots = <SukoonScheduleSlotV53>[
  SukoonScheduleSlotV53(label: 'صباحًا', minute: 420, enabled: true, temp: 22),
  SukoonScheduleSlotV53(label: 'شغل', minute: 540, enabled: true, temp: 20.5),
  SukoonScheduleSlotV53(label: 'مساءً', minute: 1140, enabled: false, temp: 21),
  SukoonScheduleSlotV53(label: 'نوم', minute: 1380, enabled: true, temp: 19),
];
const List<SukoonScheduleSlotV53> _targetSlots = <SukoonScheduleSlotV53>[
  SukoonScheduleSlotV53(label: 'صباحًا', minute: 420, enabled: false, temp: 23),
  SukoonScheduleSlotV53(label: 'شغل', minute: 540, enabled: true, temp: 22),
  SukoonScheduleSlotV53(label: 'مساءً', minute: 1140, enabled: true, temp: 21),
];

List<SukoonPeriodDataV49> _periods(String unit) => <SukoonPeriodDataV49>[
  SukoonPeriodDataV49(
    label: 'الأسبوع ده',
    values: const [12, 18, 24, 31, 42, 55, 61],
  ),
  SukoonPeriodDataV49(
    label: 'الأسبوع اللي فات',
    values: const [9, 15, 21, 28, 36, 44],
  ),
  SukoonPeriodDataV49(label: 'من أسبوعين', values: const [7, 13, 19, 25, 33]),
  SukoonPeriodDataV49(label: 'من ثلاثة', values: const [5, 11, 17, 22, 29, 38]),
];

Widget _quadCard(
  BuildContext context, {
  required String title,
  required String caption,
  required List<SukoonRoomSceneV53> rooms,
  bool dark = false,
}) {
  final state = sukoonQuadRoomTransitionV53(rooms: rooms, nowMinute: 510);
  final warmest = state.states
      .map((s) => s.currentTemp)
      .reduce((a, b) => a > b ? a : b);
  return _card(
    dark: dark,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _valueHead(
          title,
          '${_arDec(warmest)}°',
          '$caption — ${state.summary}، وأقرب غرفة تخلص: '
              '${state.finishingSoonest?.room.name ?? 'لا واحدة'}',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonQuadRoomLiveIslandV53(
          rooms: rooms,
          nowMinute: 510,
          dark: dark,
          onRoomTap: (i) => _snack(
            context,
            '${rooms[i].name}: ${_arDec(state.states[i].currentTemp)}° دلوقتي',
          ),
        ),
        _note('الغرف الأربع ومشاهدها بيانات تجريبية معلنة.', dark: dark),
      ],
    ),
  );
}

Widget _autoMergeCard(
  BuildContext context, {
  required String title,
  bool dark = false,
}) {
  final auto = sukoonScheduleMergeAutoV53(
    source: _sourceSlots,
    target: _targetSlots,
  );
  final palette = SukoonV28Palette.of(dark);
  return _card(
    dark: dark,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _valueHead(
          title,
          _ar(auto.autoResolvedCount),
          'تعارض اتحل بقواعد معلنة — المفعّل يكسب، وبعده الأبرد، '
          'وكل قرار مكتوب سببه تحت',
          dark: dark,
        ),
        const SizedBox(height: 8),
        for (final d in auto.decisions)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              '${d.conflict.label}: ${d.reasonAr} ← '
              '${d.conflict.resolvedSlot.line}',
              style: SukoonTypeScaleV26.body(palette.ink),
            ),
          ),
        const SizedBox(height: 8),
        SukoonRoomScheduleMergeConflictsV53(
          sourceName: 'المصدر',
          targetName: 'الهدف',
          source: _sourceSlots,
          target: _targetSlots,
          dark: dark,
          onMerged: (r) => _snack(
            context,
            'اتدمج: اتضاف ${_ar(r.addedCount)} واتغيّر ${_ar(r.changedCount)}',
          ),
        ),
        _note(
          'الاختيار اليدوي في الشيت بيكسب القواعد التلقائية دايمًا.',
          dark: dark,
        ),
      ],
    ),
  );
}

Widget _bundleCard(
  BuildContext context, {
  required String title,
  required String unit,
  required int exported,
  required ValueChanged<SukoonExportBundleJsonV53> onExport,
  bool dark = false,
}) {
  return _card(
    dark: dark,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _valueHead(
          title,
          _ar(exported),
          'حزمة اتصدّرت — بيانها فيه حجم كل ملف وبصمته، '
          'والتحقق منها بيرجع فاضي لو سليمة',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonRangeCompareBundleJsonV53(
          title: title,
          periods: _periods(unit),
          min: 0,
          max: 70,
          unit: unit,
          dark: dark,
          onExport: (bundle) {
            final issues = sukoonVerifyBundleManifestV53(bundle);
            onExport(bundle);
            _snack(
              context,
              issues.isEmpty
                  ? 'حزمة سليمة: ${bundle.joinedNames}'
                  : 'مشاكل: ${issues.join('، ')}',
            );
          },
        ),
        _note('أرقام الفترات بيانات تجريبية معلنة.', dark: dark),
      ],
    ),
  );
}

class _UndoDemo extends StatefulWidget {
  const _UndoDemo({
    required this.labels,
    this.dark = false,
    this.presetUndone = false,
  });
  final List<String> labels;
  final bool dark;
  final bool presetUndone;
  @override
  State<_UndoDemo> createState() => _UndoDemoState();
}

class _UndoDemoState extends State<_UndoDemo> {
  late List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    for (int i = 0; i < widget.labels.length; i++)
      SukoonUndoEntryV49(
        label: widget.labels[i],
        undone: widget.presetUndone && i == widget.labels.length - 1,
      ),
  ];

  void _apply({required bool undo, required int steps}) {
    setState(() {
      int left = steps;
      final next = List<SukoonUndoEntryV49>.of(_entries);
      for (int i = next.length - 1; i >= 0 && left > 0; i--) {
        if (next[i].undone != undo) {
          next[i] = next[i].copyWith(undone: undo);
          left--;
        }
      }
      _entries = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SukoonUndoSwipePreview6V53(
      entries: _entries,
      onUndoSteps: (s) => _apply(undo: true, steps: s),
      onRedoSteps: (s) => _apply(undo: false, steps: s),
    );
  }
}

// --- hub ---

class V53HubScreen extends StatefulWidget {
  const V53HubScreen({super.key, required this.onOpenV52});
  final VoidCallback onOpenV52;
  @override
  State<V53HubScreen> createState() => _V53HubScreenState();
}

class _V53HubScreenState extends State<V53HubScreen> {
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'الجيل الرابع عشر — أربع غرف في جزيرة',
                  style: SukoonTypeScaleV26.display(palette.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  'بيان حزمة ببصمات، دمج بقواعد معلنة، '
                  'وتراجع ست مراحل بالسحب.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          Text('٥٣', style: SukoonTypeScaleV26.display(palette.accent)),
        ],
      ),
      _section('جزيرة الأربع غرف'),
      _quadCard(
        context,
        title: 'البيت كله بيتحرك',
        caption: 'أربع انتقالات في جزيرة سوداء واحدة',
        rooms: _rooms('المعيشة', 'المكتب', 'النوم', 'المطبخ'),
      ),
      _section('دمج بقواعد معلنة'),
      _autoMergeCard(context, title: 'تعارضات تتحل لوحدها — بسبب مكتوب'),
      _section('تراجع ست مراحل'),
      _card(
        const _UndoDemo(
          labels: [
            'تفعيل مشهد الصباح',
            'تأجيل التذكير',
            'حفظ البحث',
            'إضافة للسلة',
            'تثبيت المصروف',
            'إرسال الرد',
            'أرشفة الرسالة',
          ],
        ),
      ),
      _section('مراكز معاد تركيبها بالكنترولز'),
      _navRow(
        context,
        '٠١',
        'بحث واكتشاف',
        '٤ غرف',
        'جزيرة ومدى وتراجع',
        const V53SearchScreen(),
      ),
      _navRow(
        context,
        '٠٢',
        'متجر',
        'بيان',
        'حزمة ببصمات تحقق',
        const V53StoreScreen(),
      ),
      _navRow(
        context,
        '٠٣',
        'ملف شخصي — ليلًا',
        'قواعد',
        'دمج تلقائي معلن',
        const V53ProfileDarkScreen(),
        dark: true,
      ),
      _navRow(
        context,
        '٠٤',
        'كل عناصر الجيل الرابع عشر',
        '٤ عناصر',
        'فاتح وداكن وسحب ست مراحل',
        const V53Gen14Screen(),
      ),
      InkWell(
        onTap: widget.onOpenV52,
        child: const SukoonSpecimenRow(
          index: '٥٢',
          label: 'مركز v52 — الجيل الثالث عشر',
          value: '٣ غرف',
          note: 'الأرشيف كله من هناك',
        ),
      ),
      _note(
        'بيانات الشاشة تجريبية معلنة، والأعداد مشتقة منها. '
        'التصدير من شاشات البحث والمتجر',
      ),
    ]);
  }
}

class V53SearchScreen extends StatelessWidget {
  const V53SearchScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'بحث يلاقي قبل ما تكتب',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'نتائج حية ومدى أسعار وتراجع عن كل خطوة.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('أماكن بتتجهز'),
      _quadCard(
        context,
        title: 'أربع أماكن قريبة',
        caption: 'حالتها بتتغير دلوقتي',
        rooms: _rooms('المقهى', 'المكتبة', 'الحديقة', 'السوق'),
      ),
      _section('مقارنة نتائج البحث'),
      _BundleHost(title: 'نتائج لكل أسبوع', unit: 'نتيجة'),
      _section('خطوات البحث — تراجع ست مراحل'),
      _card(
        const _UndoDemo(
          labels: [
            'بحث عن مقاهي',
            'تصفية بالمسافة',
            'ترتيب بالتقييم',
            'حفظ مكان',
            'مشاركة النتيجة',
            'مسح التصفية',
            'بحث جديد',
          ],
        ),
      ),
    ]);
  }
}

class _BundleHost extends StatefulWidget {
  const _BundleHost({required this.title, required this.unit});
  final String title;
  final String unit;
  @override
  State<_BundleHost> createState() => _BundleHostState();
}

class _BundleHostState extends State<_BundleHost> {
  int _exported = 0;
  @override
  Widget build(BuildContext context) => _bundleCard(
    context,
    title: widget.title,
    unit: widget.unit,
    exported: _exported,
    onExport: (_) => setState(() => _exported++),
  );
}

class V53StoreScreen extends StatelessWidget {
  const V53StoreScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'متجر هادي، أرقامه واضحة',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'أسعار تقارن وحزمة تتصدّر ببيان يتحقق منه.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('أقسام بتتجهز'),
      _quadCard(
        context,
        title: 'أربع أقسام',
        caption: 'عروضها بتبدأ دلوقتي',
        rooms: _rooms('الخضار', 'المخبز', 'الألبان', 'القهوة'),
      ),
      _section('مقارنة مبيعات'),
      _BundleHost(title: 'طلبات لكل أسبوع', unit: 'طلب'),
      _section('دمج جداول التوصيل'),
      _autoMergeCard(context, title: 'جدولان يندمجوا بقواعد معلنة'),
    ]);
  }
}

class V53ProfileDarkScreen extends StatelessWidget {
  const V53ProfileDarkScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(true);
    return _page(dark: true, [
      Text(
        'ملفك بالليل، من غير زحمة',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'خصوصية وجداول وتراجع — كل حاجة بسببها مكتوب.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('غرفك الأربع', dark: true),
      _quadCard(
        context,
        title: 'البيت بيهدى',
        caption: 'انتقالات الليل شغالة',
        rooms: _rooms('المعيشة', 'المكتب', 'النوم', 'المطبخ'),
        dark: true,
      ),
      _section('دمج جداول الخصوصية', dark: true),
      _autoMergeCard(context, title: 'قواعد معلنة، اختيارك يكسب', dark: true),
      _section('إجراءات الملف — تراجع ست مراحل', dark: true),
      _card(
        dark: true,
        const _UndoDemo(
          dark: true,
          labels: [
            'إخفاء الرقم',
            'تفعيل القفل',
            'حذف صورة',
            'تغيير الاسم',
            'ربط حساب',
            'إيقاف المشاركة',
            'تصدير البيانات',
          ],
        ),
      ),
    ]);
  }
}

class V53Gen14Screen extends StatelessWidget {
  const V53Gen14Screen({super.key, this.presetUndone = false});
  final bool presetUndone;
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'عناصر الجيل الرابع عشر',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      _section('جزيرة الأربع غرف'),
      _quadCard(
        context,
        title: 'أربع انتقالات معًا',
        caption: 'جزيرة واحدة سوداء',
        rooms: _rooms('المعيشة', 'المكتب', 'النوم', 'المطبخ'),
      ),
      _section('حزمة ببيان وبصمات'),
      _BundleHost(title: 'مقارنة الفترات', unit: 'قيمة'),
      _section('دمج تلقائي معلن'),
      _autoMergeCard(context, title: 'قواعد الدمج'),
      _section('تراجع ست مراحل — اسحب الجزيرة'),
      _card(
        _UndoDemo(
          presetUndone: presetUndone,
          labels: const [
            'إجراء أول',
            'إجراء تاني',
            'إجراء تالت',
            'إجراء رابع',
            'إجراء خامس',
            'إجراء سادس',
            'إجراء سابع',
          ],
        ),
      ),
      _section('الجيل الرابع عشر — داكن', dark: true),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SukoonV28Palette.of(true).background,
          borderRadius: _petal(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _quadCard(
              context,
              title: 'أربع غرف بالليل',
              caption: 'نفس الجزيرة، أرضية داكنة',
              rooms: _rooms('المعيشة', 'المكتب', 'النوم', 'المطبخ'),
              dark: true,
            ),
            const SizedBox(height: 16),
            _card(
              dark: true,
              const _UndoDemo(
                dark: true,
                labels: [
                  'خطوة أولى',
                  'خطوة تانية',
                  'خطوة تالتة',
                  'خطوة رابعة',
                  'خطوة خامسة',
                  'خطوة سادسة',
                  'خطوة سابعة',
                ],
              ),
            ),
          ],
        ),
      ),
      _note('كل البيانات تجريبية معلنة، والكنترولز هي المحتوى.'),
    ]);
  }
}
