import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v54 demo — controls generation 15. Five-room
// live island (five transitions in one black island),
// export bundle that describes itself with an Arabic
// README beside CSV + Markdown + manifest, schedule merge
// that learns from manual conflict choices (explained,
// confidence in permille), seven-stage compact undo swipe
// preview. Remaining textual hubs recomposed with
// controls: notifications, calendar, files (dark). Solid
// calm surfaces, functional glass only island/sheet, one
// sage accent, gold seed micro, no glow/gradient/emoji
// icons. Arabic RTL, body line-height 1.8 via the type
// scale. Sample data declared in place; counts derived.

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
          const SizedBox(width: 12),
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

/// Five rooms, every ramp live at ٨:٣٠ (minute ٥١٠): starts
/// ٤٨٠/٤٩٥/٤٧٠/٥٠٠/٤٨٥ with lengths ٦٠/٤٥/٨٠/٥٠/٧٠.
List<SukoonRoomSceneV54> _rooms(
  String a,
  String b,
  String c,
  String d,
  String e,
) => <SukoonRoomSceneV54>[
  SukoonRoomSceneV54(
    name: a,
    fromScene: 'صباح',
    toScene: 'عمل',
    fromTemp: 20,
    toTemp: 23,
    startMinute: 480,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV54(
    name: b,
    fromScene: 'هدوء',
    toScene: 'قراءة',
    fromTemp: 21,
    toTemp: 22.5,
    startMinute: 495,
    durationMinutes: 45,
  ),
  SukoonRoomSceneV54(
    name: c,
    fromScene: 'نوم',
    toScene: 'صحيان',
    fromTemp: 19,
    toTemp: 22,
    startMinute: 470,
    durationMinutes: 80,
  ),
  SukoonRoomSceneV54(
    name: d,
    fromScene: 'طبخ',
    toScene: 'عشاء',
    fromTemp: 24,
    toTemp: 21.5,
    startMinute: 500,
    durationMinutes: 50,
  ),
  SukoonRoomSceneV54(
    name: e,
    fromScene: 'لعب',
    toScene: 'مذاكرة',
    fromTemp: 20.5,
    toTemp: 22,
    startMinute: 485,
    durationMinutes: 70,
  ),
];

const List<SukoonScheduleSlotV54> _sourceSlots = <SukoonScheduleSlotV54>[
  SukoonScheduleSlotV54(label: 'صباحًا', minute: 420, enabled: true, temp: 22),
  SukoonScheduleSlotV54(label: 'شغل', minute: 540, enabled: true, temp: 20.5),
  SukoonScheduleSlotV54(label: 'مساءً', minute: 1140, enabled: false, temp: 21),
  SukoonScheduleSlotV54(label: 'نوم', minute: 1380, enabled: true, temp: 19),
];
const List<SukoonScheduleSlotV54> _targetSlots = <SukoonScheduleSlotV54>[
  SukoonScheduleSlotV54(label: 'صباحًا', minute: 420, enabled: false, temp: 23),
  SukoonScheduleSlotV54(label: 'شغل', minute: 540, enabled: true, temp: 22),
  SukoonScheduleSlotV54(label: 'مساءً', minute: 1140, enabled: true, temp: 21),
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

Widget _fiveCard(
  BuildContext context, {
  required String title,
  required String caption,
  required List<SukoonRoomSceneV54> rooms,
  bool dark = false,
}) {
  final state = sukoonFiveRoomTransitionV54(rooms: rooms, nowMinute: 510);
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
        SukoonFiveRoomLiveIslandV54(
          rooms: rooms,
          nowMinute: 510,
          dark: dark,
          onRoomTap: (i) => _snack(
            context,
            '${rooms[i].name}: ${_arDec(state.states[i].currentTemp)}° دلوقتي',
          ),
        ),
        _note('الغرف الخمس ومشاهدها بيانات تجريبية معلنة.', dark: dark),
      ],
    ),
  );
}

/// Merge that learns: the host owns one learner, seeded
/// with declared past manual choices, and hands it to the
/// control; every manual choice in the sheet teaches it
/// further, and the card re-reads its confidence and its
/// Arabic explanation after each applied merge.
class _MergeLearnHost extends StatefulWidget {
  const _MergeLearnHost({required this.title, this.dark = false});
  final String title;
  final bool dark;
  @override
  State<_MergeLearnHost> createState() => _MergeLearnHostState();
}

class _MergeLearnHostState extends State<_MergeLearnHost> {
  late final SukoonMergeLearnerV54 _learner = SukoonMergeLearnerV54()
    ..recordManualChoice(
      label: 'صباحًا',
      minute: 420,
      resolution: SukoonConflictResolutionV54.useSource,
    )
    ..recordManualChoice(
      label: 'صباحًا',
      minute: 420,
      resolution: SukoonConflictResolutionV54.useSource,
    )
    ..recordManualChoice(
      label: 'صباحًا',
      minute: 420,
      resolution: SukoonConflictResolutionV54.useSource,
    )
    ..recordManualChoice(
      label: 'مساءً',
      minute: 1140,
      resolution: SukoonConflictResolutionV54.keepTarget,
    );
  int _applied = 0;

  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(widget.dark);
    return _card(
      dark: widget.dark,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _valueHead(
            widget.title,
            '${_ar(_learner.confidencePermille)}‰',
            'ثقة الدمج المتعلّم من اختياراتك اليدوية — '
                'اتطبّق ${_ar(_applied)} مرة من الشاشة دي',
            dark: widget.dark,
          ),
          const SizedBox(height: 8),
          Text(
            _learner.explanationAr,
            style: SukoonTypeScaleV26.body(palette.ink),
          ),
          const SizedBox(height: 12),
          SukoonRoomScheduleMergeLearnV54(
            target: _targetSlots,
            source: _sourceSlots,
            learner: _learner,
            dark: widget.dark,
            onApply: (_) {
              setState(() => _applied++);
              _snack(context, 'اتطبّق الدمج — والاختيار اليدوي علّمه');
            },
          ),
          _note(
            'الاختيارات المزروعة في المتعلّم بيانات تجريبية معلنة، '
            'وكل اختيار يدوي جديد يزوّد ثقته أو يصحّحها.',
            dark: widget.dark,
          ),
        ],
      ),
    );
  }
}

Widget _bundleCard(
  BuildContext context, {
  required String title,
  required String unit,
  required int exported,
  required VoidCallback onExported,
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
          'حزمة اتصدّرت — جواها README عربي بيشرح ملفاتها، '
          'وبيانها فيه حجم كل ملف وبصمته للتحقق',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonRangeCompareBundleReadmeV54(
          title: title,
          periods: _periods(unit),
          min: 0,
          max: 70,
          unit: unit,
          dark: dark,
          onExport: (SukoonExportBundleReadmeV54 bundle) {
            final issues = sukoonVerifyBundleManifestV54(bundle);
            onExported();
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

class _BundleHost extends StatefulWidget {
  const _BundleHost({
    required this.title,
    required this.unit,
    this.dark = false,
  });
  final String title;
  final String unit;
  final bool dark;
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
    dark: widget.dark,
    exported: _exported,
    onExported: () => setState(() => _exported++),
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
    return SukoonUndoSwipePreview7V54(
      entries: _entries,
      dark: widget.dark,
      onUndoSteps: (s) => _apply(undo: true, steps: s),
      onRedoSteps: (s) => _apply(undo: false, steps: s),
    );
  }
}

// --- hub ---

class V54HubScreen extends StatelessWidget {
  const V54HubScreen({super.key, required this.onOpenV53});
  final VoidCallback onOpenV53;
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
                  'الجيل الخامس عشر — خمس غرف في جزيرة',
                  style: SukoonTypeScaleV26.display(palette.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  'حزمة تشرح نفسها، دمج يتعلّم من اختيارك، '
                  'وتراجع سبع مراحل بالسحب.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('٥٤', style: SukoonTypeScaleV26.display(palette.accent)),
        ],
      ),
      _section('جزيرة الخمس غرف'),
      _fiveCard(
        context,
        title: 'البيت كله بيتحرك',
        caption: 'خمس انتقالات في جزيرة سوداء واحدة',
        rooms: _rooms('المعيشة', 'المكتب', 'النوم', 'المطبخ', 'الأطفال'),
      ),
      _section('دمج يتعلّم منك'),
      const _MergeLearnHost(title: 'اختيارك اليدوي بيعلّم الدمج'),
      _section('تراجع سبع مراحل'),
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
            'تصدير الحزمة',
          ],
        ),
      ),
      _section('مراكز معاد تركيبها بالكنترولز'),
      _navRow(
        context,
        '٠١',
        'إشعارات',
        '٥ غرف',
        'جزيرة وحزمة وتراجع',
        const V54NotificationsScreen(),
      ),
      _navRow(
        context,
        '٠٢',
        'تقويم',
        'يتعلّم',
        'دمج جداول بثقة معلنة',
        const V54CalendarScreen(),
      ),
      _navRow(
        context,
        '٠٣',
        'ملفات — ليلًا',
        'README',
        'حزمة تشرح نفسها بالليل',
        const V54FilesDarkScreen(),
        dark: true,
      ),
      _navRow(
        context,
        '٠٤',
        'كل عناصر الجيل الخامس عشر',
        '٤ عناصر',
        'فاتح وداكن وسحب سبع مراحل',
        const V54Gen15Screen(),
      ),
      InkWell(
        onTap: onOpenV53,
        child: const SukoonSpecimenRow(
          index: '٥٣',
          label: 'مركز v53 — الجيل الرابع عشر',
          value: '٤ غرف',
          note: 'الأرشيف كله من هناك',
        ),
      ),
      _note(
        'بيانات الشاشة تجريبية معلنة، والأعداد مشتقة منها. '
        'التصدير من شاشات الإشعارات والملفات',
      ),
    ]);
  }
}

class V54NotificationsScreen extends StatelessWidget {
  const V54NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'إشعارات تهدى، ما تزعجش',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'خمس قنوات بتتجهز، وملخص يتصدّر بحزمة تشرح نفسها.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('قنوات بتتجهز'),
      _fiveCard(
        context,
        title: 'خمس قنوات قريبة',
        caption: 'حالتها بتتغير دلوقتي',
        rooms: _rooms('البريد', 'الرسائل', 'المهام', 'التقويم', 'التنبيهات'),
      ),
      _section('مقارنة إشعارات الأسابيع'),
      const _BundleHost(title: 'إشعارات لكل أسبوع', unit: 'إشعار'),
      _section('خطوات الإشعارات — تراجع سبع مراحل'),
      _card(
        const _UndoDemo(
          labels: [
            'كتم قناة',
            'تأجيل تنبيه',
            'تجميع الرسائل',
            'تثبيت مهمة',
            'إخفاء معاينة',
            'جدولة ملخص',
            'أرشفة إشعار',
            'إرسال الرد',
          ],
        ),
      ),
    ]);
  }
}

class V54CalendarScreen extends StatelessWidget {
  const V54CalendarScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'تقويم يتعلم مواعيدك',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'جداول تندمج بثقة معلنة، وكل اختيار يدوي درس جديد.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('مواعيد بتتجهز'),
      _fiveCard(
        context,
        title: 'خمسة مواعيد',
        caption: 'انتقالاتها شغالة دلوقتي',
        rooms: _rooms('الاجتماع', 'الدرس', 'التمرين', 'الزيارة', 'السفر'),
      ),
      _section('دمج جداول التقويم'),
      const _MergeLearnHost(title: 'جدولان يندمجوا — والدمج يتعلّم'),
      _section('مقارنة أسابيع التقويم'),
      const _BundleHost(title: 'مواعيد لكل أسبوع', unit: 'موعد'),
    ]);
  }
}

class V54FilesDarkScreen extends StatelessWidget {
  const V54FilesDarkScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(true);
    return _page(dark: true, [
      Text(
        'ملفاتك بالليل، مرتبة',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'حزم تشرح نفسها وجداول تتعلم وتراجع — من غير زحمة.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('مجلداتك الخمسة', dark: true),
      _fiveCard(
        context,
        title: 'الملفات بتهدى',
        caption: 'انتقالات الليل شغالة',
        rooms: _rooms('المستندات', 'الصور', 'الفيديو', 'الصوتيات', 'الأرشيف'),
        dark: true,
      ),
      _section('تصدير مقارنة الملفات', dark: true),
      const _BundleHost(title: 'ملفات لكل أسبوع', unit: 'ملف', dark: true),
      _section('إجراءات الملفات — تراجع سبع مراحل', dark: true),
      _card(
        dark: true,
        const _UndoDemo(
          dark: true,
          labels: [
            'نقل مجلد',
            'إعادة تسمية',
            'ضغط أرشيف',
            'حذف نسخة',
            'مشاركة ملف',
            'تثبيت مستند',
            'تصدير حزمة',
            'أرشفة صور',
          ],
        ),
      ),
    ]);
  }
}

class V54Gen15Screen extends StatelessWidget {
  const V54Gen15Screen({
    super.key,
    this.dark = false,
    this.presetUndone = false,
  });
  final bool dark;
  final bool presetUndone;
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(dark);
    final otherDark = !dark;
    return _page(dark: dark, [
      Text(
        'عناصر الجيل الخامس عشر',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      _section('جزيرة الخمس غرف', dark: dark),
      _fiveCard(
        context,
        title: 'خمس انتقالات معًا',
        caption: 'جزيرة واحدة سوداء',
        rooms: _rooms('المعيشة', 'المكتب', 'النوم', 'المطبخ', 'الأطفال'),
        dark: dark,
      ),
      _section('حزمة تشرح نفسها بـREADME', dark: dark),
      _BundleHost(title: 'مقارنة الفترات', unit: 'قيمة', dark: dark),
      _section('دمج يتعلّم من الاختيار اليدوي', dark: dark),
      _MergeLearnHost(title: 'ثقة المتعلّم وشرحه', dark: dark),
      _section('تراجع سبع مراحل — اسحب الجزيرة', dark: dark),
      _card(
        dark: dark,
        _UndoDemo(
          dark: dark,
          presetUndone: presetUndone,
          labels: const [
            'إجراء أول',
            'إجراء تاني',
            'إجراء تالت',
            'إجراء رابع',
            'إجراء خامس',
            'إجراء سادس',
            'إجراء سابع',
            'إجراء تامن',
          ],
        ),
      ),
      _section(
        dark ? 'الجيل الخامس عشر — فاتح' : 'الجيل الخامس عشر — داكن',
        dark: dark,
      ),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SukoonV28Palette.of(otherDark).background,
          borderRadius: _petal(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _fiveCard(
              context,
              title: dark ? 'خمس غرف بالنهار' : 'خمس غرف بالليل',
              caption: 'نفس الجزيرة، أرضية تانية',
              rooms: _rooms('المعيشة', 'المكتب', 'النوم', 'المطبخ', 'الأطفال'),
              dark: otherDark,
            ),
            const SizedBox(height: 16),
            _card(
              dark: otherDark,
              _UndoDemo(
                dark: otherDark,
                labels: const [
                  'خطوة أولى',
                  'خطوة تانية',
                  'خطوة تالتة',
                  'خطوة رابعة',
                  'خطوة خامسة',
                  'خطوة سادسة',
                  'خطوة سابعة',
                  'خطوة تامنة',
                ],
              ),
            ),
          ],
        ),
      ),
      _note('كل البيانات تجريبية معلنة، والكنترولز هي المحتوى.', dark: dark),
    ]);
  }
}
