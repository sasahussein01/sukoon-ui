import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v55 demo — controls generation 16. Six-room
// live island (six transitions in one black island, long
// names abbreviated on the row), export bundle that
// describes itself with an Arabic README and CHANGELOG
// beside CSV + Markdown + manifest, schedule merge that
// learns per room (each room's confidence and history
// separate, explained in Arabic), eight-stage compact
// undo swipe preview with abbreviated action labels.
// Remaining textual hubs recomposed with controls:
// messages, fitness, weather (dark) — none recomposed in
// v50–v54. Solid calm surfaces, functional glass only
// island/sheet, one sage accent, gold seed micro, no
// glow/gradient/emoji icons. Arabic RTL, body line-height
// 1.8 via the type scale. Sample data declared in place;
// counts derived.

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

/// Six rooms, every ramp live at ٨:٣٠ (minute ٥١٠): starts
/// ٤٨٠/٤٩٥/٤٧٠/٥٠٠/٤٨٥/٤٩٠ with lengths ٦٠/٤٥/٨٠/٥٠/٧٠/٥٥.
List<SukoonRoomSceneV55> _rooms(
  String a,
  String b,
  String c,
  String d,
  String e,
  String f,
) => <SukoonRoomSceneV55>[
  SukoonRoomSceneV55(
    name: a,
    fromScene: 'صباح',
    toScene: 'عمل',
    fromTemp: 20,
    toTemp: 23,
    startMinute: 480,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV55(
    name: b,
    fromScene: 'هدوء',
    toScene: 'قراءة',
    fromTemp: 21,
    toTemp: 22.5,
    startMinute: 495,
    durationMinutes: 45,
  ),
  SukoonRoomSceneV55(
    name: c,
    fromScene: 'نوم',
    toScene: 'صحيان',
    fromTemp: 19,
    toTemp: 22,
    startMinute: 470,
    durationMinutes: 80,
  ),
  SukoonRoomSceneV55(
    name: d,
    fromScene: 'طبخ',
    toScene: 'عشاء',
    fromTemp: 24,
    toTemp: 21.5,
    startMinute: 500,
    durationMinutes: 50,
  ),
  SukoonRoomSceneV55(
    name: e,
    fromScene: 'لعب',
    toScene: 'مذاكرة',
    fromTemp: 20.5,
    toTemp: 22,
    startMinute: 485,
    durationMinutes: 70,
  ),
  SukoonRoomSceneV55(
    name: f,
    fromScene: 'سكون',
    toScene: 'ضيوف',
    fromTemp: 20,
    toTemp: 21.5,
    startMinute: 490,
    durationMinutes: 55,
  ),
];

const List<SukoonScheduleSlotV55> _sourceSlots = <SukoonScheduleSlotV55>[
  SukoonScheduleSlotV55(label: 'صباحًا', minute: 420, enabled: true, temp: 22),
  SukoonScheduleSlotV55(label: 'شغل', minute: 540, enabled: true, temp: 20.5),
  SukoonScheduleSlotV55(label: 'مساءً', minute: 1140, enabled: false, temp: 21),
  SukoonScheduleSlotV55(label: 'نوم', minute: 1380, enabled: true, temp: 19),
];
const List<SukoonScheduleSlotV55> _targetSlots = <SukoonScheduleSlotV55>[
  SukoonScheduleSlotV55(label: 'صباحًا', minute: 420, enabled: false, temp: 23),
  SukoonScheduleSlotV55(label: 'شغل', minute: 540, enabled: true, temp: 22),
  SukoonScheduleSlotV55(label: 'مساءً', minute: 1140, enabled: true, temp: 21),
];

List<SukoonPeriodDataV49> _periods() => <SukoonPeriodDataV49>[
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

Widget _sixCard(
  BuildContext context, {
  required String title,
  required String caption,
  required List<SukoonRoomSceneV55> rooms,
  bool dark = false,
}) {
  final state = sukoonSixRoomTransitionV55(rooms: rooms, nowMinute: 510);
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
        SukoonSixRoomLiveIslandV55(
          rooms: rooms,
          nowMinute: 510,
          dark: dark,
          onRoomTap: (i) => _snack(
            context,
            '${rooms[i].name}: ${_arDec(state.states[i].currentTemp)}° دلوقتي',
          ),
        ),
        _note('الغرف الست ومشاهدها بيانات تجريبية معلنة.', dark: dark),
      ],
    ),
  );
}

/// Merge that learns per room: the host owns one learner,
/// seeded with declared past manual choices in TWO rooms
/// (this room leans use-source, «النوم» leans keep-target)
/// to show the histories never cross; every manual choice
/// in the sheet teaches this room further, and the card
/// re-reads this room's confidence and Arabic explanation
/// after each applied merge.
class _MergeLearnHost extends StatefulWidget {
  const _MergeLearnHost({
    required this.title,
    required this.roomName,
    this.dark = false,
  });
  final String title;
  final String roomName;
  final bool dark;
  @override
  State<_MergeLearnHost> createState() => _MergeLearnHostState();
}

class _MergeLearnHostState extends State<_MergeLearnHost> {
  late final SukoonMergeLearnerPerRoomV55 _learner =
      SukoonMergeLearnerPerRoomV55()
        ..recordManualChoice(
          roomName: widget.roomName,
          label: 'صباحًا',
          minute: 420,
          resolution: SukoonConflictResolutionV55.useSource,
        )
        ..recordManualChoice(
          roomName: widget.roomName,
          label: 'صباحًا',
          minute: 420,
          resolution: SukoonConflictResolutionV55.useSource,
        )
        ..recordManualChoice(
          roomName: widget.roomName,
          label: 'صباحًا',
          minute: 420,
          resolution: SukoonConflictResolutionV55.useSource,
        )
        ..recordManualChoice(
          roomName: widget.roomName,
          label: 'مساءً',
          minute: 1140,
          resolution: SukoonConflictResolutionV55.keepTarget,
        )
        ..recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          resolution: SukoonConflictResolutionV55.keepTarget,
        )
        ..recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          resolution: SukoonConflictResolutionV55.keepTarget,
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
            '${_ar(_learner.confidencePermilleForRoom(widget.roomName))}‰',
            'ثقة دمج «${widget.roomName}» وحدها من اختياراتك '
                'فيها — اتطبّق ${_ar(_applied)} مرة من الشاشة دي، '
                'و«النوم» ثقتها '
                '${_ar(_learner.confidencePermilleForRoom('النوم'))}‰ '
                'في الاتجاه التاني',
            dark: widget.dark,
          ),
          const SizedBox(height: 8),
          Text(
            _learner.explanationArForRoom(widget.roomName),
            style: SukoonTypeScaleV26.body(palette.ink),
          ),
          const SizedBox(height: 12),
          SukoonRoomScheduleMergeLearnPerRoomV55(
            target: _targetSlots,
            source: _sourceSlots,
            learner: _learner,
            roomName: widget.roomName,
            dark: widget.dark,
            onApply: (_) {
              setState(() => _applied++);
              _snack(context, 'اتطبّق الدمج — والاختيار اليدوي علّم الغرفة دي');
            },
          ),
          _note(
            'الاختيارات المزروعة في المتعلّم بيانات تجريبية معلنة، '
            'وكل غرفة تتعلّم من اختياراتها وحدها.',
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
          'حزمة اتصدّرت — جواها README وCHANGELOG بالعربي '
          'بيشرحوا ملفاتها وتغيّرها، وبيانها فيه حجم كل ملف '
          'وبصمته للتحقق',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonRangeCompareBundleReadmeChangelogV55(
          title: title,
          periods: _periods(),
          min: 0,
          max: 70,
          unit: unit,
          dark: dark,
          onExport: (SukoonExportBundleReadmeChangelogV55 bundle) {
            final issues = sukoonVerifyBundleManifestV55(bundle);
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
    return SukoonUndoSwipePreview8V55(
      entries: _entries,
      dark: widget.dark,
      onUndoSteps: (s) => _apply(undo: true, steps: s),
      onRedoSteps: (s) => _apply(undo: false, steps: s),
    );
  }
}

// --- hub ---

class V55HubScreen extends StatelessWidget {
  const V55HubScreen({super.key, required this.onOpenV54});
  final VoidCallback onOpenV54;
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
                  'الجيل السادس عشر — ست غرف في جزيرة',
                  style: SukoonTypeScaleV26.display(palette.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  'حزمة تشرح نفسها وتغيّرها، دمج يتعلّم لكل '
                  'غرفة لوحدها، وتراجع تمن مراحل بالسحب.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('٥٥', style: SukoonTypeScaleV26.display(palette.accent)),
        ],
      ),
      _section('جزيرة الست غرف'),
      _sixCard(
        context,
        title: 'البيت كله بيتحرك',
        caption: 'ست انتقالات في جزيرة سوداء واحدة',
        rooms: _rooms(
          'المعيشة',
          'المكتب',
          'النوم',
          'المطبخ',
          'الأطفال',
          'الاستقبال',
        ),
      ),
      _section('دمج يتعلّم لكل غرفة'),
      const _MergeLearnHost(
        title: 'كل غرفة تتعلّم لوحدها',
        roomName: 'المعيشة',
      ),
      _section('تراجع تمن مراحل'),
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
            'دمج الجدول',
          ],
        ),
      ),
      _section('مراكز معاد تركيبها بالكنترولز'),
      _navRow(
        context,
        '٠١',
        'رسائل',
        '٦ غرف',
        'جزيرة وحزمة وتراجع',
        const V55MessagesScreen(),
      ),
      _navRow(
        context,
        '٠٢',
        'لياقة',
        'لكل غرفة',
        'دمج جداول بثقة لكل غرفة',
        const V55FitnessScreen(),
      ),
      _navRow(
        context,
        '٠٣',
        'طقس — ليلًا',
        'CHANGELOG',
        'حزمة تشرح تغيّرها بالليل',
        const V55WeatherDarkScreen(),
        dark: true,
      ),
      _navRow(
        context,
        '٠٤',
        'كل عناصر الجيل السادس عشر',
        '٤ عناصر',
        'فاتح وداكن وسحب تمن مراحل',
        const V55Gen16Screen(),
      ),
      InkWell(
        onTap: onOpenV54,
        child: const SukoonSpecimenRow(
          index: '٥٤',
          label: 'مركز v54 — الجيل الخامس عشر',
          value: '٥ غرف',
          note: 'الأرشيف كله من هناك',
        ),
      ),
      _note(
        'بيانات الشاشة تجريبية معلنة، والأعداد مشتقة منها. '
        'التصدير من شاشات الرسائل والطقس',
      ),
    ]);
  }
}

class V55MessagesScreen extends StatelessWidget {
  const V55MessagesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'رسائل تهدى، ما تزحمش',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'ست محادثات بتتجهز، وملخص يتصدّر بحزمة تشرح نفسها '
        'وتغيّرها.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('محادثات بتتجهز'),
      _sixCard(
        context,
        title: 'ست محادثات قريبة',
        caption: 'حالتها بتتغير دلوقتي',
        rooms: _rooms(
          'العيلة',
          'الشغل',
          'الأصدقاء',
          'المدرسة',
          'الجيران',
          'النادي',
        ),
      ),
      _section('مقارنة رسائل الأسابيع'),
      const _BundleHost(title: 'رسائل لكل أسبوع', unit: 'رسالة'),
      _section('خطوات الرسائل — تراجع تمن مراحل'),
      _card(
        const _UndoDemo(
          labels: [
            'كتم محادثة',
            'تثبيت رسالة',
            'أرشفة محادثة',
            'حذف نسخة',
            'إرسال الرد',
            'جدولة إرسال',
            'تمييز كمقروءة',
            'تصدير الملخص',
            'دمج المحادثات',
          ],
        ),
      ),
    ]);
  }
}

class V55FitnessScreen extends StatelessWidget {
  const V55FitnessScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'لياقة على مهلك، كل يوم',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'جداول تمرين تندمج بثقة لكل غرفة، وكل اختيار يدوي '
        'درس للغرفة دي بس.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('أنشطة بتتجهز'),
      _sixCard(
        context,
        title: 'ستة أنشطة',
        caption: 'انتقالاتها شغالة دلوقتي',
        rooms: _rooms(
          'المشي',
          'الجري',
          'السباحة',
          'الدراجة',
          'اليوجا',
          'الأثقال',
        ),
      ),
      _section('دمج جداول التمرين'),
      const _MergeLearnHost(
        title: 'جدولان يندمجوا — وكل غرفة تتعلّم',
        roomName: 'صالة التمرين',
      ),
      _section('مقارنة أسابيع اللياقة'),
      const _BundleHost(title: 'خطوات لكل أسبوع', unit: 'ألف خطوة'),
    ]);
  }
}

class V55WeatherDarkScreen extends StatelessWidget {
  const V55WeatherDarkScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(true);
    return _page(dark: true, [
      Text('طقس الليلة، بهدوء', style: SukoonTypeScaleV26.display(palette.ink)),
      const SizedBox(height: 8),
      Text(
        'ست مدن بتتبدل وحزم تشرح تغيّرها وتراجع — من غير زحمة.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('مدنك الست', dark: true),
      _sixCard(
        context,
        title: 'الطقس بيهدى',
        caption: 'انتقالات الليل شغالة',
        rooms: _rooms(
          'القاهرة',
          'السويس',
          'الجيزة',
          'المنصورة',
          'أسيوط',
          'الأقصر',
        ),
        dark: true,
      ),
      _section('تصدير مقارنة الطقس', dark: true),
      const _BundleHost(title: 'مطر لكل أسبوع', unit: 'مم مطر', dark: true),
      _section('إجراءات الطقس — تراجع تمن مراحل', dark: true),
      _card(
        dark: true,
        const _UndoDemo(
          dark: true,
          labels: [
            'تثبيت مدينة',
            'تنبيه مطر',
            'تغيير الوحدات',
            'حذف مدينة',
            'مشاركة التوقع',
            'جدولة تنبيه',
            'تصدير الحزمة',
            'أرشفة التوقع',
            'دمج المدن',
          ],
        ),
      ),
    ]);
  }
}

class V55Gen16Screen extends StatelessWidget {
  const V55Gen16Screen({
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
        'عناصر الجيل السادس عشر',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      _section('جزيرة الست غرف', dark: dark),
      _sixCard(
        context,
        title: 'ست انتقالات معًا',
        caption: 'جزيرة واحدة سوداء',
        rooms: _rooms(
          'المعيشة',
          'المكتب',
          'النوم',
          'المطبخ',
          'الأطفال',
          'الاستقبال',
        ),
        dark: dark,
      ),
      _section('حزمة بـREADME وCHANGELOG', dark: dark),
      _BundleHost(title: 'مقارنة الفترات', unit: 'قيمة', dark: dark),
      _section('دمج يتعلّم لكل غرفة', dark: dark),
      _MergeLearnHost(
        title: 'ثقة كل غرفة وشرحها',
        roomName: 'المعيشة',
        dark: dark,
      ),
      _section('تراجع تمن مراحل — اسحب الجزيرة', dark: dark),
      _card(
        dark: dark,
        _UndoDemo(
          dark: dark,
          presetUndone: presetUndone,
          labels: const [
            'إنشاء',
            'نقل',
            'حذف',
            'تسمية',
            'ضغط',
            'أرشفة',
            'تصدير',
            'حفظ',
            'دمج',
          ],
        ),
      ),
      _section(
        dark ? 'الجيل السادس عشر — فاتح' : 'الجيل السادس عشر — داكن',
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
            _sixCard(
              context,
              title: dark ? 'ست غرف بالنهار' : 'ست غرف بالليل',
              caption: 'نفس الجزيرة، أرضية تانية',
              rooms: _rooms(
                'المعيشة',
                'المكتب',
                'النوم',
                'المطبخ',
                'الأطفال',
                'الاستقبال',
              ),
              dark: otherDark,
            ),
            const SizedBox(height: 16),
            _card(
              dark: otherDark,
              _UndoDemo(
                dark: otherDark,
                labels: const [
                  'فتح',
                  'إغلاق',
                  'تثبيت',
                  'كتم',
                  'مشاركة',
                  'جدولة',
                  'تأجيل',
                  'إرسال',
                  'استلام',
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
