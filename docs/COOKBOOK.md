# Sukoon UI v6.2 — Cookbook

Copy-paste snippets for everything. Every snippet assumes:

```dart
import 'package:sukoon_ui/sukoon_ui.dart'; // the ONLY import you need
```

…and a `SukoonApp(island: true, …)` ancestor (see
[AI_AGENT_GUIDE.md](../AI_AGENT_GUIDE.md) §3). Snippets marked
**complete** are whole runnable units; others are widget expressions to
drop into a `build()` or statements for a handler. Exact parameters for
every class: [API_REFERENCE.md](API_REFERENCE.md).

---

## 1. App shell (complete)

```dart
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: 'تطبيقي',
      preset: SukoonPreset.sukoon,
      themeMode: ThemeMode.system,
      locale: const Locale('ar'),
      island: true,
      home: const Scaffold(body: Center(child: Text('أهلًا بسكون'))),
    );
  }
}
```

## 2. App shell with glass nav + preset switching (complete)

```dart
class ShellApp extends StatefulWidget {
  const ShellApp({super.key});

  @override
  State<ShellApp> createState() => _ShellAppState();
}

class _ShellAppState extends State<ShellApp> {
  SukoonPreset _preset = SukoonPreset.sukoon;
  ThemeMode _mode = ThemeMode.system;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: 'تطبيقي',
      preset: _preset,
      themeMode: _mode,
      locale: const Locale('ar'),
      island: true,
      home: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: _tab,
          children: <Widget>[
            const Center(child: Text('الرئيسية')),
            // Settings tab: live preset picker + dark toggle.
            ListView(
              padding: const EdgeInsets.all(SukoonSpacing.page),
              children: <Widget>[
                SukoonPresetPicker(
                  selected: _preset,
                  onChanged: (SukoonPreset p) => setState(() => _preset = p),
                ),
                SukoonToggleTile(
                  icon: Icons.dark_mode_rounded,
                  title: 'الوضع الليلي',
                  value: _mode == ThemeMode.dark,
                  onChanged: (bool v) => setState(
                    () => _mode = v ? ThemeMode.dark : ThemeMode.light,
                  ),
                ),
              ],
            ),
          ],
        ),
        bottomNavigationBar: SukoonGlassNavBar(
          selectedIndex: _tab,
          onTabSelected: (int i) => setState(() => _tab = i),
          tabs: const <GlassTab>[
            GlassTab(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'الرئيسية',
            ),
            GlassTab(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings_rounded),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }
}
```

## 3. Adaptive scaffold (phone bar → tablet rail)

```dart
class AdaptiveShell extends StatefulWidget {
  const AdaptiveShell({super.key});

  @override
  State<AdaptiveShell> createState() => _AdaptiveShellState();
}

class _AdaptiveShellState extends State<AdaptiveShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return SukoonAdaptiveScaffold(
      selectedIndex: _index,
      onDestinationSelected: (int i) => setState(() => _index = i),
      destinations: const <SukoonDestination>[
        SukoonDestination(icon: Icons.home_rounded, label: 'الرئيسية'),
        SukoonDestination(icon: Icons.wallet_rounded, label: 'المحفظة'),
        SukoonDestination(icon: Icons.person_rounded, label: 'حسابي'),
      ],
      body: Center(child: Text('شاشة ${_index + 1}')),
    );
  }
}
```

## 4. Page scaffolding

```dart
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لوحة التحكم')),
      body: SukoonPage(
        children: <Widget>[
          SukoonSection(
            title: 'نظرة عامة',
            subtitle: 'آخر تحديث الآن',
            actionLabel: 'الكل',
            onAction: () {},
            child: const SukoonStatCard(
              label: 'الإيرادات',
              value: 4250,
              suffix: ' ج.م',
              delta: '+8%',
              icon: Icons.trending_up_rounded,
              sparkline: <double>[12, 18, 15, 22, 19, 26],
            ),
          ),
          const SukoonSection(
            title: 'النشاط',
            child: SukoonActivityRings(
              rings: <SukoonRingData>[
                SukoonRingData(value: 0.82, label: 'الحركة'),
                SukoonRingData(value: 0.64, label: 'التمرين'),
                SukoonRingData(value: 0.45, label: 'الوقوف'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

## 5. Buttons

```dart
class ButtonsDemo extends StatelessWidget {
  const ButtonsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonStack(
      children: <Widget>[
        FilledButton(onPressed: () {}, child: const Text('أساسي')),
        FilledButton.tonal(onPressed: () {}, child: const Text('ناعم')),
        OutlinedButton(onPressed: () {}, child: const Text('محدّد')),
        TextButton(onPressed: () {}, child: const Text('نصي')),
        FilledButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.send_rounded),
          label: const Text('إرسال'),
        ),
        SukoonGlassButton(
          label: 'زر زجاجي',
          icon: const Icon(Icons.play_arrow_rounded),
          onTap: () {},
        ),
        SukoonPressable(
          onTap: () {},
          child: const SukoonMaterialCard(child: Text('بطاقة قابلة للضغط')),
        ),
        SukoonMagneticButton(onTap: () {}, child: const Text('اسحبني')),
        const FilledButton(onPressed: null, child: Text('معطّل')),
      ],
    );
  }
}
```

## 6. Toggles, sliders, steppers, segmented, chips (complete)

```dart
class ControlsDemo extends StatefulWidget {
  const ControlsDemo({super.key});

  @override
  State<ControlsDemo> createState() => _ControlsDemoState();
}

class _ControlsDemoState extends State<ControlsDemo> {
  bool _dark = false;
  double _brightness = 0.72;
  double _volume = 0.45;
  int _qty = 1;
  String _period = 'week';
  Set<int> _chips = <int>{0};
  double _rangeStart = 20;
  double _rangeEnd = 80;
  double _rating = 4;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      children: <Widget>[
        SukoonGroupedList(
          header: 'عام',
          children: <Widget>[
            SukoonToggleTile(
              icon: Icons.dark_mode_rounded,
              title: 'الوضع الليلي',
              value: _dark,
              onChanged: (bool v) => setState(() => _dark = v),
            ),
            SukoonSliderTile(
              icon: Icons.brightness_6_rounded,
              title: 'السطوع',
              value: _brightness,
              valueLabel: '${(_brightness * 100).round()}٪',
              onChanged: (double v) => setState(() => _brightness = v),
            ),
            SukoonSettingsTile(
              icon: Icons.language_rounded,
              title: 'اللغة',
              subtitle: 'العربية',
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.lg),
        Row(
          children: <Widget>[
            SukoonVerticalSlider(
              value: _volume,
              icon: Icons.volume_up_rounded,
              label: 'الصوت',
              onChanged: (double v) => setState(() => _volume = v),
            ),
            const SizedBox(width: SukoonSpacing.lg),
            Expanded(
              child: SukoonRangeSlider(
                start: _rangeStart,
                end: _rangeEnd,
                min: 0,
                max: 100,
                onChanged: (double start, double end) => setState(() {
                  _rangeStart = start;
                  _rangeEnd = end;
                }),
              ),
            ),
          ],
        ),
        SukoonStepper(
          value: _qty,
          min: 1,
          max: 99,
          onChanged: (int v) => setState(() => _qty = v),
        ),
        SukoonSegmentedControl<String>(
          segments: const <({String value, String label, IconData? icon})>[
            (value: 'day', label: 'يومي', icon: null),
            (value: 'week', label: 'أسبوعي', icon: null),
            (value: 'month', label: 'شهري', icon: null),
          ],
          selected: _period,
          onChanged: (String v) => setState(() => _period = v),
        ),
        SukoonChipGroup(
          labels: const <String>['الكل', 'قهوة', 'منزل'],
          selected: _chips,
          onChanged: (Set<int> v) => setState(() => _chips = v),
        ),
        SukoonRatingStars(
          value: _rating,
          onChanged: (double v) => setState(() => _rating = v),
        ),
        Switch(
          value: _dark,
          onChanged: (bool v) => setState(() => _dark = v),
        ),
        Slider(
          value: _brightness,
          onChanged: (double v) => setState(() => _brightness = v),
        ),
      ],
    );
  }
}
```

## 7. Slide-to-confirm (complete, with controller + reset)

```dart
class ChargeDemo extends StatefulWidget {
  const ChargeDemo({super.key});

  @override
  State<ChargeDemo> createState() => _ChargeDemoState();
}

class _ChargeDemoState extends State<ChargeDemo> {
  final SukoonSlideToConfirmController _controller =
      SukoonSlideToConfirmController();

  Future<void> _charge() async {
    await Future<void>.delayed(const Duration(seconds: 1)); // your API call
    if (!mounted) return;
    SukoonIsland.success(context, 'تم الشحن بنجاح');
    SukoonConfettiShapes.celebration(context);
    _controller.reset(); // re-arm for the next charge
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SukoonSlideToConfirm(
          controller: _controller,
          label: 'اسحب للشحن ٥٠٠ ج.م',
          confirmedLabel: 'تم الشحن',
          style: SukoonSlideToConfirmStyle.matte, // or .glass over imagery
          onConfirmed: _charge,
        ),
        TextButton(
          onPressed: _controller.complete, // programmatic confirm
          child: const Text('تأكيد برمجي'),
        ),
      ],
    );
  }
}
```

## 8. Notifications: SukoonNotify end-to-end (complete)

```dart
class NotifyDemo extends StatefulWidget {
  const NotifyDemo({super.key});

  @override
  State<NotifyDemo> createState() => _NotifyDemoState();
}

class _NotifyDemoState extends State<NotifyDemo> {
  final SukoonNotifyCenter _center = SukoonNotifyCenter(
    <SukoonNotification>[
      SukoonNotification(
        id: 'seed-1',
        title: 'أهلًا بك',
        body: 'هذا أول إشعار في المركز.',
        icon: Icons.spa_rounded,
        category: 'النظام',
      ),
    ],
  );
  bool _quiet = false;

  @override
  void dispose() {
    _center.dispose();
    super.dispose();
  }

  void _send(SukoonNotifyChannel channel) {
    final SukoonNotifyChannel used = SukoonNotify.show(
      context,
      SukoonNotification(
        id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
        title: 'سارة أحمد',
        body: 'وصلت الرسالة الجديدة، ردّ عليّا لما تفضى.',
        icon: Icons.chat_bubble_rounded,
        category: 'الرسائل',
        priority: SukoonNotifyPriority.high,
        actions: <SukoonNotificationAction>[
          SukoonNotificationAction(label: 'رد', onPressed: () {}),
          SukoonNotificationAction(label: 'أرشفة', onPressed: () {}),
        ],
      ),
      channel: channel, // island | banner | toast | silent
      center: _center,
      quietHours: _quiet ? SukoonQuietHours.night : null,
    );
    debugPrint('delivered via $used, unread=${_center.unreadCount}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإشعارات')),
      body: Column(
        children: <Widget>[
          Wrap(
            spacing: SukoonSpacing.sm,
            children: <Widget>[
              FilledButton(
                onPressed: () => _send(SukoonNotifyChannel.island),
                child: const Text('جزيرة'),
              ),
              FilledButton.tonal(
                onPressed: () => _send(SukoonNotifyChannel.banner),
                child: const Text('بانر'),
              ),
              OutlinedButton(
                onPressed: () => _send(SukoonNotifyChannel.toast),
                child: const Text('توست'),
              ),
            ],
          ),
          SukoonToggleTile(
            icon: Icons.bedtime_rounded,
            title: 'ساعات الهدوء (٢٣:٠٠–٠٧:٠٠)',
            value: _quiet,
            onChanged: (bool v) => setState(() => _quiet = v),
          ),
          Expanded(
            child: SukoonNotificationCenter(
              controller: _center,
              grouping: SukoonNotifyGrouping.day, // day | category | none
              onTapNotification: (SukoonNotification n) =>
                  _center.markRead(n.id),
            ),
          ),
        ],
      ),
    );
  }
}
```

## 9. Island presets & live activities

```dart
Future<void> islandMoments(BuildContext context) async {
  SukoonIsland.success(context, 'تم الحفظ');
  SukoonIsland.error(context, 'تعذّر الاتصال');
  SukoonIsland.message(
    context,
    sender: 'سارة',
    preview: 'وصلت؟ أنا عند المدخل',
    onTap: () {},
  );
  SukoonIsland.incomingCall(
    context,
    caller: 'أمي',
    onAccept: () {},
    onDecline: () {},
  );
  SukoonIsland.charging(context, percent: 82);
  SukoonIsland.navigation(
    context,
    instruction: 'انعطف يمينًا',
    distance: '٢٠٠ م',
  );
  SukoonIsland.silentMode(context, on: true);
  SukoonIsland.unlock(context);

  // Persistent live activities: keep the handle to update/dismiss.
  final SukoonLiveActivity music = SukoonIsland.music(
    context,
    title: 'ليالي السكون',
    artist: 'فرقة النور',
    playing: true,
    onPlayPause: () {},
  );
  final SukoonLiveActivity timer = SukoonIsland.timer(
    context,
    duration: const Duration(minutes: 5),
    label: 'المؤقّت',
    onDone: () {},
  );
  final SukoonLiveActivity download = SukoonIsland.download(
    context,
    fileName: 'تقرير.pdf',
    progress: 0.4,
  );
  final SukoonLiveActivity recording = SukoonIsland.recording(context);
  await Future<void>.delayed(const Duration(seconds: 3));
  music.dismiss();
  timer.dismiss();
  download.dismiss();
  recording.dismiss();

  // Custom content:
  SukoonIsland.show(
    context,
    const SukoonIslandContent(
      compact: Text('محتوى مخصص', style: TextStyle(color: Colors.white)),
      expandedHeight: 118,
      priority: SukoonIslandPriority.high,
    ),
  );
  SukoonIsland.expand();
  SukoonIsland.collapse();
  SukoonIsland.dismiss();

  // v2 / v3 presets:
  SukoonIslandPresetsV2.showFaceUnlock(context);
  SukoonIslandPresetsV2.showLowBattery(context, percent: 12);
  SukoonIslandPresetsV2.showFocusMode(
    context,
    remaining: const Duration(minutes: 25),
  );
  SukoonIslandV3.showVpn(context, server: 'القاهرة', connected: true);
  SukoonIslandV3.showHotspot(context, connectedDevices: 2);
}
```

## 10. Dialogs, sheets, menus, toasts

```dart
Future<void> dialogsAndSheets(BuildContext context) async {
  final bool ok = await SukoonDialogs.confirm(
    context,
    title: 'حذف العنصر؟',
    message: 'لا يمكن التراجع عن هذا الإجراء.',
    confirmLabel: 'حذف',
    destructive: true,
  );
  if (!ok || !context.mounted) return;

  await SukoonDialogs.info(
    context,
    title: 'تم',
    message: 'حُفظت تغييراتك بنجاح.',
  );
  if (!context.mounted) return;

  final int? action = await SukoonSheets.actions(
    context,
    title: 'خيارات',
    actions: const <({IconData icon, String label})>[
      (icon: Icons.share_rounded, label: 'مشاركة'),
      (icon: Icons.copy_rounded, label: 'نسخ'),
      (icon: Icons.delete_rounded, label: 'حذف'),
    ],
  );
  debugPrint('action=$action');
  if (!context.mounted) return;

  // Detent sheet: half → near-full. Always pass `scroll` onward.
  await showSukoonDetentSheet<void>(
    context,
    title: 'التفاصيل',
    builder: (BuildContext context, ScrollController scroll) {
      return ListView(
        controller: scroll,
        padding: const EdgeInsets.all(SukoonSpacing.page),
        children: const <Widget>[Text('محتوى قابل للتمرير والسحب')],
      );
    },
  );
  if (!context.mounted) return;

  final int? sheet = await SukoonActionSheet.show(
    context,
    title: 'صورة الملف الشخصي',
    actions: <SukoonMenuAction>[
      SukoonMenuAction(
        icon: Icons.camera_rounded,
        label: 'التقط صورة',
        onTap: () {},
      ),
      SukoonMenuAction(
        icon: Icons.delete_rounded,
        label: 'إزالة',
        destructive: true,
        onTap: () {},
      ),
    ],
  );
  debugPrint('sheet=$sheet');
  if (!context.mounted) return;

  SukoonToast.success(context, 'تم بنجاح');
  SukoonToast.show(
    context,
    'تم الحذف',
    icon: Icons.delete_rounded,
    actionLabel: 'تراجع',
    onAction: () {},
  );
}
```

```dart
// Long-press context menu around any child:
class ContextMenuDemo extends StatelessWidget {
  const ContextMenuDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonContextMenu(
      actions: <SukoonMenuAction>[
        SukoonMenuAction(
          icon: Icons.copy_rounded,
          label: 'نسخ',
          onTap: () {},
        ),
        SukoonMenuAction(
          icon: Icons.share_rounded,
          label: 'مشاركة',
          onTap: () {},
        ),
      ],
      child: const SukoonMaterialCard(child: Text('اضغط مطولًا عليّا')),
    );
  }
}
```

## 11. Forms: fields, OTP, search, schema form (complete)

```dart
class LoginFormDemo extends StatefulWidget {
  const LoginFormDemo({super.key});

  @override
  State<LoginFormDemo> createState() => _LoginFormDemoState();
}

class _LoginFormDemoState extends State<LoginFormDemo> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: SukoonStack(
        children: <Widget>[
          TextFormField(
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'البريد الإلكتروني',
              prefixIcon: Icon(Icons.mail_rounded),
            ),
            validator: (String? v) =>
                (v == null || !v.contains('@')) ? 'بريد غير صحيح' : null,
          ),
          TextFormField(
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'كلمة المرور',
              prefixIcon: Icon(Icons.lock_rounded),
            ),
          ),
          FilledButton(
            onPressed: () {
              if (_form.currentState!.validate()) {
                SukoonIsland.success(context, 'أهلًا بعودتك');
              }
            },
            child: const Text('تسجيل الدخول'),
          ),
          SukoonSearchField(
            hint: 'ابحث…',
            onChanged: (String q) => debugPrint(q),
            onSubmitted: (String q) => debugPrint('submit $q'),
          ),
          SukoonOtpInput(
            length: 4,
            onCompleted: (String code) =>
                SukoonToast.success(context, 'الرمز: $code'),
          ),
        ],
      ),
    );
  }
}
```

```dart
// Schema form: declare fields, get stepped validation + island success.
class SchemaFormDemo extends StatelessWidget {
  const SchemaFormDemo({super.key});

  static const SukoonFormSchema _schema = SukoonFormSchema(
    title: 'إنشاء حساب',
    fields: <SukoonFormField>[
      SukoonFormField(id: 'name', label: 'الاسم', required: true),
      SukoonFormField(
        id: 'email',
        label: 'البريد الإلكتروني',
        type: SukoonFieldType.email,
        required: true,
      ),
      SukoonFormField(
        id: 'pass',
        label: 'كلمة المرور',
        type: SukoonFieldType.password,
        required: true,
      ),
      SukoonFormField(
        id: 'plan',
        label: 'الخطة',
        type: SukoonFieldType.chips,
        options: <String>['أساسي', 'احترافي', 'فرق'],
      ),
      SukoonFormField(
        id: 'notify',
        label: 'تنبيهات البريد',
        type: SukoonFieldType.toggle,
        initialValue: true,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return SukoonSchemaForm(
      schema: _schema,
      fieldsPerStep: 3,
      showIslandSuccess: true,
      submitLabel: 'إنشاء الحساب',
      onSubmit: (Map<String, Object?> values) async {
        debugPrint('submit $values'); // your API call
      },
    );
  }
}
```

## 12. Date / time / calendar

```dart
Future<void> pickers(BuildContext context) async {
  final DateTime? date = await showSukoonDateSheet(context);
  if (!context.mounted) return;
  final DateTimeRange? range = await showSukoonDateRangeSheet(context);
  if (!context.mounted) return;
  final TimeOfDay? time = await showSukoonTimeSheet(context);
  debugPrint('date=$date range=$range time=$time');
}

class CalendarDemo extends StatefulWidget {
  const CalendarDemo({super.key});

  @override
  State<CalendarDemo> createState() => _CalendarDemoState();
}

class _CalendarDemoState extends State<CalendarDemo> {
  DateTime _day = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SukoonWeekCalendarStrip(
          selected: _day,
          onChanged: (DateTime d) => setState(() => _day = d),
        ),
        SukoonMonthCalendar(
          mode: SukoonCalendarMode.single, // or .range
          selectedDate: _day,
          onDateSelected: (DateTime d) => setState(() => _day = d),
        ),
        SukoonTimeDial(
          initialTime: const TimeOfDay(hour: 9, minute: 0),
          onChanged: (TimeOfDay t) => debugPrint('$t'),
        ),
      ],
    );
  }
}
```

## 13. Charts

```dart
class ChartsDemo extends StatelessWidget {
  const ChartsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      children: <Widget>[
        const SukoonAnimatedCounter(value: 4250, suffix: ' ج.م'),
        const SukoonLineChart(
          points: <SukoonChartPoint>[
            SukoonChartPoint(value: 42, label: 'السبت'),
            SukoonChartPoint(value: 68, label: 'الأحد'),
            SukoonChartPoint(value: 55, label: 'الاثنين'),
            SukoonChartPoint(value: 90, label: 'الثلاثاء'),
            SukoonChartPoint(value: 74, label: 'الأربعاء'),
          ],
        ),
        const SukoonBarChart(
          bars: <SukoonBarData>[
            SukoonBarData(value: 30, label: 'طعام'),
            SukoonBarData(value: 52, label: 'نقل'),
            SukoonBarData(value: 24, label: 'ترفيه'),
            SukoonBarData(value: 68, label: 'سكن'),
          ],
        ),
        const SukoonDonutChart(
          centerLabel: 'الأصول',
          centerValue: '٣',
          segments: <SukoonDonutSegment>[
            SukoonDonutSegment(value: 46, label: 'نقدي'),
            SukoonDonutSegment(value: 38, label: 'أصول رقمية'),
            SukoonDonutSegment(value: 16, label: 'مكافآت'),
          ],
        ),
        const SukoonGauge(value: 76, label: 'الأداء', unit: '%'),
        const SukoonSparkline(data: <double>[12, 18, 15, 22, 19, 26]),
        const SukoonProgressRing(value: 0.68, center: Text('٦٨٪')),
      ],
    );
  }
}
```

## 14. Cards, materials, glass, icons, avatars

```dart
class SurfacesDemo extends StatelessWidget {
  const SurfacesDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonStack(
      children: <Widget>[
        const SukoonMaterialCard(
          material: SukoonMaterial.matte, // matte | frosted | pearl | glossy
          child: Text('سطح مطفي — الافتراضي للمحتوى'),
        ),
        const SukoonMaterialCard(
          material: SukoonMaterial.frosted,
          child: Text('زجاج مصنفر'),
        ),
        SukoonGlassCard(onTap: () {}, child: const Text('بطاقة زجاجية')),
        const SukoonGlassSurface(
          child: Padding(
            padding: EdgeInsets.all(SukoonSpacing.lg),
            child: Text('سطح زجاجي'),
          ),
        ),
        Row(
          children: <Widget>[
            SukoonIconContainer(
              variant: SukoonIconContainerVariant.gradient,
              child: const Icon(Icons.wallet_rounded),
            ),
            const SizedBox(width: SukoonSpacing.md),
            const SukoonIcon(SukoonIconName.wallet, size: 28),
            const SukoonIcon(SukoonIconName.island, size: 28, filled: true),
            const SukoonSeedDot(size: 10),
          ],
        ),
        const Row(
          children: <Widget>[
            SukoonAvatar(name: 'سارة أحمد', online: true, badgeCount: 2),
            SizedBox(width: SukoonSpacing.md),
            SukoonAvatarStack(names: <String>['سارة', 'عمر', 'ليلى', 'نور']),
          ],
        ),
        Container(
          decoration: ShapeDecoration(
            color: context.colors.primaryContainer,
            shape: const SukoonPetalBorder(),
          ),
          padding: const EdgeInsets.all(SukoonSpacing.lg),
          child: const Text('زاوية البتلة المميزة'),
        ),
      ],
    );
  }
}
```

## 15. States, loading, empty, pull-to-refresh, swipe

```dart
class StatesDemo extends StatelessWidget {
  const StatesDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: <Widget>[
        const SukoonSkeletonList(count: 3),
        const SukoonSeedLoader(),
        SukoonStates.empty(
          title: 'لا عناصر بعد',
          message: 'أضف أول عنصر لتبدأ.',
          actionLabel: 'إضافة',
          onAction: () {},
        ),
        SukoonStates.error(onAction: () {}),
        SukoonStates.offline(onAction: () {}),
        SukoonStates.noResults(
          actionLabel: 'مسح الفلاتر',
          onAction: () {},
        ),
        const SukoonEmptyState(
          title: 'هادئ هنا',
          message: 'لا شيء لعرضه الآن.',
          icon: Icons.spa_outlined,
        ),
        const SukoonOfflineBanner(
          status: SukoonSyncStatus.offline, // synced|syncing|offline|failed
          queuedCount: 3,
        ),
      ],
    );
  }
}
```

```dart
class RefreshListDemo extends StatelessWidget {
  const RefreshListDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonPullToRefresh(
      onRefresh: () async {
        await Future<void>.delayed(const Duration(milliseconds: 700));
      },
      child: ListView.builder(
        itemCount: 20,
        itemBuilder: (BuildContext context, int i) {
          return SukoonSwipeAction(
            onSwipeStart: () => SukoonToast.show(context, 'أُرشف $i'),
            onSwipeEnd: () => SukoonToast.error(context, 'حُذف $i'),
            child: ListTile(title: Text('عنصر ${i + 1}')),
          );
        },
      ),
    );
  }
}
```

## 16. Search + filter/sort + product grid (shop core)

```dart
class ShopCoreDemo extends StatefulWidget {
  const ShopCoreDemo({super.key});

  @override
  State<ShopCoreDemo> createState() => _ShopCoreDemoState();
}

class _ShopCoreDemoState extends State<ShopCoreDemo> {
  String _query = '';
  Set<String> _filters = <String>{};
  String? _sortId = 'new';

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      children: <Widget>[
        SukoonSmartSearch(
          hint: 'ابحث عن منتج…',
          suggestions: const <String>['قهوة سكون', 'شمعة البذرة'],
          recent: const <String>['قهوة'],
          onChanged: (String q) => setState(() => _query = q),
          onSelected: (String q) => setState(() => _query = q),
        ),
        const SizedBox(height: SukoonSpacing.md),
        SukoonFilterSortBar(
          filters: const <String>['قهوة', 'منزل', 'إكسسوارات'],
          selectedFilters: _filters,
          onFiltersChanged: (Set<String> f) =>
              setState(() => _filters = f),
          sortOptions: const <SukoonSortOption>[
            SukoonSortOption(id: 'new', label: 'الأحدث'),
            SukoonSortOption(id: 'cheap', label: 'الأرخص'),
          ],
          selectedSortId: _sortId,
          onSortChanged: (String? id) => setState(() => _sortId = id),
        ),
        const SizedBox(height: SukoonSpacing.lg),
        if (_query == 'لا شيء')
          SukoonStates.noResults(
            actionLabel: 'مسح',
            onAction: () => setState(() => _query = ''),
          )
        else
          SukoonProductCard(
            title: 'قهوة سكون المختصة',
            priceLabel: '٢٤٠ ج.م',
            oldPriceLabel: '٣٠٠ ج.م',
            rating: 4.8,
            ratingCount: 128,
            badgeLabel: 'قهوة',
            onAdd: () => SukoonIsland.success(context, 'أُضيف إلى السلة'),
            onTap: () {},
          ),
      ],
    );
  }
}
```

## 17. Cart + checkout

```dart
Future<void> openCart(BuildContext context) async {
  await showSukoonCartSheet(
    context,
    items: const <SukoonCartItem>[
      SukoonCartItem(
        id: 'p1',
        title: 'قهوة سكون',
        priceLabel: '٢٤٠ ج.م',
        quantity: 2,
      ),
    ],
    subtotalValue: '٤٨٠ ج.م',
    deliveryValue: '٤٠ ج.م',
    totalValue: '٥٢٠ ج.م',
    onQuantityChanged: (SukoonCartItem item, int qty) {},
    onRemove: (SukoonCartItem item) {},
    onCheckout: () => Navigator.of(context).pop(),
  );
}

class CheckoutDemo extends StatelessWidget {
  const CheckoutDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const SukoonCheckoutSummary(
          subtotalValue: '٤٨٠ ج.م',
          deliveryValue: '٤٠ ج.م',
          discountValue: '٢٠ ج.م',
          totalValue: '٥٠٠ ج.م',
        ),
        const SizedBox(height: SukoonSpacing.lg),
        SukoonSlideToConfirm(
          label: 'اسحب لتأكيد الطلب',
          confirmedLabel: 'تم استلام طلبك',
          style: SukoonSlideToConfirmStyle.glass,
          onConfirmed: () {
            SukoonConfettiShapes.celebration(context);
            SukoonNotify.show(
              context,
              SukoonNotification(
                id: 'order-1',
                title: 'طلبك في الطريق',
                body: 'سيصلك خلال يومين.',
                icon: Icons.local_shipping_rounded,
                category: 'الطلبات',
                progress: 0.25,
              ),
            );
          },
        ),
      ],
    );
  }
}
```

## 18. Wizard + progress steps + emoji rating + presence + copy

```dart
class WizardDemo extends StatefulWidget {
  const WizardDemo({super.key});

  @override
  State<WizardDemo> createState() => _WizardDemoState();
}

class _WizardDemoState extends State<WizardDemo> {
  int _mood = 3;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const SukoonProgressSteps(
          labels: <String>['الحساب', 'العنوان', 'الدفع'],
          currentIndex: 1,
        ),
        Expanded(
          child: SukoonWizard(
            steps: const <SukoonWizardStep>[
              SukoonWizardStep(
                title: 'بياناتك',
                icon: Icons.person_rounded,
                content: Text('نموذج الخطوة الأولى'),
              ),
              SukoonWizardStep(
                title: 'التأكيد',
                content: SukoonAnimatedCheck(),
              ),
            ],
            validateStep: (int i) => true,
            onFinish: () => SukoonConfettiShapes.celebration(context),
          ),
        ),
        SukoonEmojiRating(
          value: _mood,
          onChanged: (int v) => setState(() => _mood = v),
        ),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SukoonPresenceAvatar(
              name: 'سارة أحمد',
              presence: SukoonPresence.online,
            ),
            SizedBox(width: SukoonSpacing.md),
            SukoonPresenceAvatar(
              name: 'عمر خالد',
              presence: SukoonPresence.away,
            ),
            SizedBox(width: SukoonSpacing.md),
            SukoonCopyButton(text: 'SUKOON-2026'),
          ],
        ),
      ],
    );
  }
}
```

## 19. Wallet: whole screen + pieces

```dart
class WalletDemo extends StatelessWidget {
  const WalletDemo({super.key});

  @override
  Widget build(BuildContext context) {
    // Whole flagship screen (simulated data by default):
    return const SukoonWalletScreen(
      balanceUsd: 2847.16,
      initialCurrency: SukoonCurrency.egp, // usd | egp | sar | eur
      arabicDigits: false,
    );
  }
}

class WalletPiecesDemo extends StatelessWidget {
  const WalletPiecesDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      children: <Widget>[
        const SukoonBalanceHero(
          balanceUsd: 2847.16,
          change24h: 0.024,
          currency: SukoonCurrency.usd,
        ),
        SukoonWalletActions(
          onAdd: () {},
          onSend: () {},
          onRefer: () {},
          onConvert: () {},
          onMore: () {},
        ),
        const SukoonEarnCard(earnedUsd: 120, apy: 0.085),
        SukoonRewardsCard(
          rewardsUsd: 22.59,
          onClaim: () =>
              SukoonWalletIsland.rewardsClaimed(context, 22.59),
        ),
        for (final SukoonWalletAsset asset in sukoonWalletDemoAssets)
          SukoonAssetTile(asset: asset, onTap: () {}),
        const SukoonReferCard(code: 'SUKOON-2026'),
        OutlinedButton(
          onPressed: () =>
              SukoonWalletIsland.priceAlert(context, 'SKN', 0.064),
          child: const Text('تنبيه سعر'),
        ),
        OutlinedButton(
          onPressed: () =>
              SukoonWalletIsland.transfer(context, 50, 'سارة'),
          child: const Text('تحويل تجريبي'),
        ),
      ],
    );
  }
}
```

## 20. AI chat: whole screen + pieces

```dart
class AiChatDemo extends StatelessWidget {
  const AiChatDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonAIChatScreen(
      userName: 'مصطفى',
      style: SukoonAIStyle.calmLight, // or SukoonAIStyle.warmDark
      credits: 15000,
      initialMessages: const <SukoonAIMessage>[
        SukoonAIMessage(text: 'أهلًا! كيف أقدر أساعدك؟', isUser: false),
      ],
      onSend: (String text) {
        // TODO: send to your backend. The screen streams a simulated
        // reply meanwhile; replace with real streaming for production.
      },
    );
  }
}

class AiPiecesDemo extends StatelessWidget {
  const AiPiecesDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const SukoonMarkdownText(text: 'هذا **نص** بتنسيق ماركداون.'),
        const SukoonCodeBlock(
          code: "void main() => runApp(const MyApp());",
          language: 'dart',
        ),
        const SukoonThinkingIndicator(),
        SukoonAIComposer(
          modelName: 'سكون تلقائي',
          initialMode: SukoonAIMode.chat, // chat|search|deepThink|voice
          onSend: (String text) {},
          onModelTap: () {},
          onAttach: () {},
        ),
      ],
    );
  }
}
```

## 21. Chat (social) primitives

```dart
class ChatDemo extends StatelessWidget {
  const ChatDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                SukoonChatBubble(
                  text: 'أهلًا! وصلت؟',
                  isMe: false,
                  senderName: 'سارة',
                  timeLabel: '٩:٤٠',
                ),
                SukoonChatBubble(
                  text: 'أيوه، أنا عند المدخل',
                  isMe: true,
                  timeLabel: '٩:٤١',
                  status: SukoonMessageStatus.read, // sent|delivered|read
                ),
                SukoonVoiceNote(
                  duration: Duration(seconds: 42),
                  progress: 0.3,
                  isMe: true,
                ),
                SukoonTypingIndicator(showLabel: true),
              ],
            ),
          ),
        ),
        SukoonReactionBar(onReactionSelected: (String r) {}),
        SukoonChatComposer(
          onSend: (String text) {},
          onMicTap: () {},
          onAttachTap: () {},
        ),
      ],
    );
  }
}
```

## 22. Home widgets, control center, lock screen, pay, camera

```dart
class ElevationDemo extends StatelessWidget {
  const ElevationDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      children: <Widget>[
        const SukoonWidgetStack(
          children: <Widget>[
            SukoonMusicWidget(size: SukoonWidgetSize.medium),
            SukoonWeatherWidget(size: SukoonWidgetSize.medium),
            SukoonActivityWidget(size: SukoonWidgetSize.medium),
          ],
        ),
        const SukoonWidgetGrid(
          children: <Widget>[
            SukoonWeatherWidget(),
            SukoonBatteryWidget(percent: 82),
            SukoonClockWidget(city: 'القاهرة'),
            SukoonRemindersWidget(),
          ],
        ),
        SukoonControlCenter(
          initialBrightness: 0.72,
          initialVolume: 0.45,
          onWifiChanged: (bool v) {},
          onBrightnessChanged: (double v) {},
          onFlashlightChanged: (bool v) {},
        ),
        const SukoonStandBy(mode: SukoonStandByMode.clock, height: 380),
        const SukoonLockScreen(
          height: 560,
          liveActivities: <Widget>[SukoonIslandClock(compact: true)],
        ),
        SukoonPaySheet(
          amount: 84.50,
          currency: 'ج.م',
          merchant: 'مقهى السكون',
          onSuccess: () => SukoonToast.success(context, 'تم الدفع'),
        ),
        const SukoonPassStack(
          passes: <SukoonWalletPass>[
            SukoonWalletPass(
              kind: SukoonPassKind.boarding,
              title: 'رحلة القاهرة ← دبي',
              holder: 'مصطفى',
              fields: <SukoonPassField>[
                SukoonPassField(label: 'الرحلة', value: 'SK 204'),
              ],
            ),
            SukoonWalletPass(kind: SukoonPassKind.ticket, title: 'حفل النور'),
          ],
        ),
        SukoonCameraKit(
          height: 520,
          initialMode: SukoonCameraMode.photo,
          onCapture: (SukoonCameraMode mode) {},
          onModeChanged: (SukoonCameraMode m) {},
        ),
      ],
    );
  }
}
```

## 23. Onboarding, paywall, PIN, stories

```dart
class FlowDemo extends StatelessWidget {
  const FlowDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonOnboardingKit(
      pages: const <SukoonOnboardingPage>[
        SukoonOnboardingPage(
          title: 'أهلًا بسكون',
          body: 'واجهات هادئة ومميزة لتطبيقك.',
          icon: Icons.spa_rounded,
        ),
        SukoonOnboardingPage(
          title: 'جزيرة حية',
          body: 'إشعارات وأنشطة حية في كبسولة عائمة.',
          icon: Icons.notifications_rounded,
        ),
      ],
      onFinished: () {},
      onSkip: () {},
    );
  }
}

class PaywallDemo extends StatelessWidget {
  const PaywallDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonPaywallKit(
      plans: const <SukoonPlan>[
        SukoonPlan(
          id: 'monthly',
          title: 'شهري',
          priceLabel: '٩٩ ج.م',
          periodLabel: '/شهر',
        ),
        SukoonPlan(
          id: 'yearly',
          title: 'سنوي',
          priceLabel: '٧٩٩ ج.م',
          periodLabel: '/سنة',
          isRecommended: true,
        ),
      ],
      features: const <String>['كل الثيمات', 'إشعارات ذكية', 'دعم أولوية'],
      onSubscribe: (SukoonPlan plan) {},
      onRestore: () {},
    );
  }
}

class PinDemo extends StatelessWidget {
  const PinDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonPinLockKit(
      length: 4,
      onCompleted: (String pin) =>
          SukoonIsland.success(context, 'تم الفتح'),
      onBiometric: () {},
    );
  }
}
```

## 24. Gamification, habits, focus, kanban, table, signature

```dart
class ProductivityDemo extends StatelessWidget {
  const ProductivityDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      children: <Widget>[
        const SukoonXpBar(level: 12, xp: 640, xpForNextLevel: 1000),
        const Row(
          children: <Widget>[
            SukoonLevelRing(level: 12, fraction: 0.68),
            SizedBox(width: SukoonSpacing.lg),
            SukoonStreakFlame(count: 21),
          ],
        ),
        SukoonHabitTracker(
          habits: const <SukoonHabit>[
            SukoonHabit(id: 'read', title: 'قراءة', icon: Icons.book_rounded),
            SukoonHabit(id: 'run', title: 'جري', icon: Icons.directions_run_rounded),
          ],
          onToggle: (SukoonHabit habit, DateTime day) {},
        ),
        SukoonFocusTimer(
          onPhaseComplete: (SukoonPomodoroPhase phase) =>
              SukoonIsland.success(context, 'انتهت الجلسة'),
        ),
        SukoonKanbanBoard(
          columns: const <SukoonKanbanColumn>[
            SukoonKanbanColumn(
              id: 'todo',
              title: 'للتنفيذ',
              cards: <SukoonKanbanCard>[
                SukoonKanbanCard(id: 'c1', title: 'تصميم الشاشة'),
              ],
            ),
            SukoonKanbanColumn(id: 'done', title: 'تم'),
          ],
          onMove: (SukoonKanbanCard card, String from, String to, int i) {},
        ),
        const SukoonSortableTable(
          columns: <SukoonTableColumn>[
            SukoonTableColumn(label: 'الاسم'),
            SukoonTableColumn(label: 'النقاط', numeric: true),
          ],
          rows: <List<String>>[
            <String>['سارة', '٩٨'],
            <String>['عمر', '٨٧'],
          ],
        ),
        SukoonSignaturePad(controller: SukoonSignatureController()),
      ],
    );
  }
}
```

## 25. Life kits: balance, transactions, transfer, smart home, weather

```dart
class LifeDemo extends StatelessWidget {
  const LifeDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      children: <Widget>[
        const SukoonBalanceCard(
          balanceLabel: '١٢٬٤٥٠ ج.م',
          holderName: 'مصطفى',
          maskedCardNumber: '•••• ٤٢٤٢',
        ),
        const SukoonTransactionTile(
          title: 'راتب شهري',
          amountLabel: '+١٬٨٥٠',
          subtitle: 'اليوم',
          isIncome: true,
        ),
        const SukoonTransactionTile(
          title: 'قهوة سكون',
          amountLabel: '-٦٤',
          subtitle: 'أمس',
          icon: Icons.coffee_rounded,
        ),
        FilledButton(
          onPressed: () => showSukoonTransferSheet(
            context,
            recipients: const <SukoonTransferRecipient>[
              SukoonTransferRecipient(id: '1', name: 'سارة أحمد'),
              SukoonTransferRecipient(id: '2', name: 'عمر خالد'),
            ],
            onTransfer: (SukoonTransferRecipient? r, String amount, String note) {
              SukoonIsland.success(context, 'تم تحويل $amount');
            },
          ),
          child: const Text('تحويل سريع'),
        ),
        SukoonDeviceTile(
          name: 'إضاءة الصالة',
          icon: Icons.lightbulb_rounded,
          isOn: true,
          roomLabel: 'الصالة',
          onChanged: (bool v) {},
        ),
        SukoonThermostatDial(value: 22, onChanged: (double v) {}),
        const SukoonWeatherHeader(
          temperatureLabel: '٢٨°',
          conditionLabel: 'مشمس غالبًا',
          cityLabel: 'القاهرة',
          highLowLabel: '٣١° / ١٩°',
        ),
        const SukoonHourlyStrip(
          hours: <SukoonHourForecast>[
            SukoonHourForecast(timeLabel: 'الآن', temperatureLabel: '٢٨°'),
            SukoonHourForecast(timeLabel: '١م', temperatureLabel: '٣٠°'),
            SukoonHourForecast(
              timeLabel: '٢م',
              temperatureLabel: '٣١°',
              icon: Icons.cloud_rounded,
            ),
          ],
        ),
      ],
    );
  }
}
```

## 26. System kits (v6b): radar, notes, mail, dialer, maps…

```dart
class SystemKitsDemo extends StatelessWidget {
  const SystemKitsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: <Widget>[
        const SukoonRadarKit(),
        const SukoonCompassKit(),
        const SukoonScreenTimeDashboard(),
        const SukoonBatteryHealthDashboard(),
        SukoonFocusModesPicker(
          onModeChanged: (SukoonFocusMode mode, bool enabled) {},
        ),
        SukoonAppLibrary(onAppSelected: (SukoonLibraryApp app) {}),
        const SukoonMemoriesCarousel(),
        const SukoonNotesKit(),
        const SukoonRemindersKit(),
        SukoonMailKit(
          onMailAction: (SukoonMailMessage mail, SukoonMailAction action) {},
        ),
        const SukoonFilesKit(),
        SukoonTranslateKit(
          onTranslate: (String text, String from, String to) => text,
        ),
        SukoonDialerKit(onCall: (String number) {}),
        const SukoonContactsKit(),
        SukoonMapsSheetKit(onPlaceSelected: (SukoonMapPlace place) {}),
        SukoonShortcutsBuilder(
          onChanged: (List<SukoonShortcutBlock> blocks) {},
          onRunComplete: () {},
        ),
      ],
    );
  }
}
```

## 27. Motion, effects, shaders, Lottie

```dart
class MotionDemo extends StatelessWidget {
  const MotionDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      children: <Widget>[
        SukoonShaderBackground(
          kind: SukoonShaderKind.auroraSilk, // auroraSilk | liquidMetal |
          // grainGradient | seedConstellation
          borderRadius: BorderRadius.circular(SukoonRadius.xl),
          child: const Padding(
            padding: EdgeInsets.all(SukoonSpacing.xl),
            child: Text('خلفية شيدر حية'),
          ),
        ),
        const SukoonGradientMesh(
          child: Padding(
            padding: EdgeInsets.all(SukoonSpacing.xl),
            child: Text('شبكة تدرّج تتنفس'),
          ),
        ),
        for (int i = 0; i < 3; i++)
          SukoonBloomIn(
            index: i,
            child: ListTile(title: Text('عنصر يدخل بإزهار ${i + 1}')),
          ),
        SukoonTiltCard(
          onTap: () {},
          child: const Padding(
            padding: EdgeInsets.all(SukoonSpacing.xl),
            child: Text('بطاقة تميل مع إصبعك'),
          ),
        ),
        const SukoonSuccessAnimation(size: 120),
        const SukoonLoadingAnimation(size: 96),
        const SukoonEmptyAnimation(size: 150),
        const SukoonOnboardingAnimation(size: 200),
        FilledButton(
          onPressed: () => SukoonConfetti.burst(context),
          child: const Text('قصاصات احتفالية'),
        ),
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).push<void>(
            SukoonBloomRoute<void>(
              page: const Scaffold(body: Center(child: Text('صفحة جديدة'))),
            ),
          ),
          child: const Text('تنقّل بإزهار البذرة'),
        ),
      ],
    );
  }
}
```

## 28. Sounds & haptics

```dart
Future<void> soundAndHaptics() async {
  // Sounds are OFF by default — enable only from a user-facing toggle,
  // and implement the Android host channel (AI_AGENT_GUIDE.md §10).
  SukoonSounds.instance.enabled = true;
  SukoonSounds.instance.volume = 0.55;
  await SukoonSounds.instance.success();
  await SukoonSounds.instance.play(SukoonSound.bloom);
  // SukoonSound: tap, toggleOn, toggleOff, success, error, bloom, tick

  await SukoonSoundComposer.play(SukoonSoundPackV2.coin);
  await SukoonSoundComposer.chain(SukoonSoundComposer.levelUpSequence);
  // SukoonSoundPackV2: islandPop, shutter, coin, levelUp, heartbeat

  await SukoonHaptics.success();
  await SukoonHaptics.seedBloom();
  await SukoonHaptics.islandPop();
  SukoonHaptics.enabled = true; // respect the user's setting
}
```

## 29. Studio + token exports + contrast

```dart
class StudioDemo extends StatelessWidget {
  const StudioDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonStudio(
      initialConfig: const SukoonStudioConfig(preset: SukoonPreset.ocean),
      onChanged: (SukoonStudioConfig config) {
        debugPrint(config.toDartCode());
      },
    );
  }
}

void exportTokens() {
  const SukoonStudioConfig config = SukoonStudioConfig(
    preset: SukoonPreset.sukoon,
    radiusScale: 1.0,
    glassIntensity: 0.5,
  );
  debugPrint(config.toDartCode()); // Flutter
  debugPrint(config.toFigmaTokensJson()); // W3C design tokens
  debugPrint(config.toCssVariables()); // CSS
  debugPrint(config.toComposeKotlin()); // Jetpack Compose
  debugPrint(config.toSwiftUI()); // SwiftUI
  debugPrint(config.toReactNativeTs()); // React Native

  final double ratio = SukoonContrast.ratio(
    SukoonColors.lightInk,
    SukoonColors.lightBackground,
  );
  debugPrint('contrast $ratio ${SukoonContrast.rating(ratio)}');
}
```

## 30. Adaptive: circadian, auto theme, battery, one-hand, learned actions

```dart
class AdaptiveDemo extends StatefulWidget {
  const AdaptiveDemo({super.key});

  @override
  State<AdaptiveDemo> createState() => _AdaptiveDemoState();
}

class _AdaptiveDemoState extends State<AdaptiveDemo> {
  final SukoonAdaptiveController _adaptive = SukoonAdaptiveController();
  final SukoonQuickActionsLearner _learner = SukoonQuickActionsLearner();
  bool _oneHand = false;

  @override
  void dispose() {
    _adaptive.dispose();
    _learner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SukoonPreset auto = SukoonAutoTheme.pick(
      now: DateTime.now(),
      content: SukoonAutoContent.wallet,
    );
    return SukoonAdaptiveScope(
      controller: _adaptive,
      child: SukoonCircadianTheme(
        child: SukoonOneHandMode(
          enabled: _oneHand,
          onChanged: (bool v) => setState(() => _oneHand = v),
          child: ListView(
            padding: const EdgeInsets.all(SukoonSpacing.page),
            children: <Widget>[
              Text('الثيم التلقائي الآن: ${auto.arabicLabel}'),
              SukoonLearnedQuickActions(
                actions: const <SukoonQuickAction>[
                  SukoonQuickAction(
                    id: 'pay',
                    label: 'ادفع',
                    icon: Icons.payments_rounded,
                  ),
                  SukoonQuickAction(
                    id: 'send',
                    label: 'حوّل',
                    icon: Icons.send_rounded,
                  ),
                ],
                learner: _learner,
                onSelected: (String actionId) {},
              ),
              SukoonToggleTile(
                icon: Icons.back_hand_rounded,
                title: 'وضع اليد الواحدة',
                value: _oneHand,
                onChanged: (bool v) => setState(() => _oneHand = v),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

## 31. Settings screen (complete recipe)

```dart
class SettingsDemo extends StatefulWidget {
  const SettingsDemo({super.key});

  @override
  State<SettingsDemo> createState() => _SettingsDemoState();
}

class _SettingsDemoState extends State<SettingsDemo> {
  bool _dark = false;
  bool _sounds = false;
  bool _haptics = true;
  bool _quiet = true;
  SukoonPreset _preset = SukoonPreset.sukoon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(SukoonSpacing.page),
        children: <Widget>[
          const SukoonSectionHeader(title: 'الثيم'),
          SukoonPresetPicker(
            selected: _preset,
            onChanged: (SukoonPreset p) => setState(() => _preset = p),
          ),
          const SizedBox(height: SukoonSpacing.lg),
          SukoonGroupedList(
            header: 'عام',
            children: <Widget>[
              SukoonToggleTile(
                icon: Icons.dark_mode_rounded,
                title: 'الوضع الليلي',
                value: _dark,
                onChanged: (bool v) => setState(() => _dark = v),
              ),
              SukoonToggleTile(
                icon: Icons.volume_up_rounded,
                title: 'أصوات الواجهة',
                value: _sounds,
                onChanged: (bool v) {
                  setState(() => _sounds = v);
                  SukoonSounds.instance.enabled = v;
                },
              ),
              SukoonToggleTile(
                icon: Icons.vibration_rounded,
                title: 'الاهتزاز',
                value: _haptics,
                onChanged: (bool v) {
                  setState(() => _haptics = v);
                  SukoonHaptics.enabled = v;
                },
              ),
              SukoonToggleTile(
                icon: Icons.bedtime_rounded,
                title: 'ساعات الهدوء',
                subtitle: '٢٣:٠٠ – ٠٧:٠٠',
                value: _quiet,
                onChanged: (bool v) => setState(() => _quiet = v),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

## 32. Tokens & context helpers

```dart
class TokensDemo extends StatelessWidget {
  const TokensDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: SukoonRadius.petal,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('عنوان', style: context.textTheme.titleLarge),
          Text(
            context.isDark ? 'الوضع الليلي' : 'الوضع النهاري',
            style: context.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          if (context.isPhone) const Text('هاتف'),
          if (context.isTablet) const Text('تابلت'),
          if (context.isDesktop) const Text('سطح مكتب'),
          AnimatedContainer(
            duration: SukoonMotion.bloom,
            curve: SukoonMotion.bloomCurve,
            height: 8,
            decoration: BoxDecoration(
              color: colors.tertiary, // golden seed role
              borderRadius: BorderRadius.circular(SukoonRadius.pill),
            ),
          ),
        ],
      ),
    );
  }
}
```


## Sukoon v7 mega modules — مقتطفات الموديولات

```dart
// Commerce: product page + cart + coupon
SukoonCommerceProductPage(product: SukoonCommerceSamples.heroProduct)
SukoonCommerceCartView(lines: SukoonCommerceSamples.cart)
SukoonCommerceCouponField(subtotal: 850, onResult: (r) {})

// Social: stories + feed + profile
SukoonSocialStoriesTray(stories: SukoonSocialStorySamples.stories)
SukoonSocialPostCard(post: SukoonSocialSamples.posts.first)

// Health / Education / Finance
SukoonHealthBmiCalculator()
SukoonHealthWaterTracker()
SukoonEduFlashcards(cards: cards)
SukoonFinanceLoanCalculator()
SukoonFinanceBudgetPlanner(categories: categories)

// Travel / Food
SukoonTravelCurrencyConverter()
SukoonFoodDeliveryTracking(stage: SukoonFoodDeliveryStage.onTheWay)

// Motion library: 32 named effects
SukoonAnimate(effect: SukoonEffect.seedBloom, child: card)
SukoonEffectPlayground()

// Smart + a11y/i18n
SukoonTagInput(initialTags: const ['سكون'])
SukoonFormatters.currency(1250.5) // formatted Arabic currency string
SukoonDigits.toArabic('2026')     // ٢٠٢٦
```


## v9: Agent app in one line

```dart
void main() => runApp(const SukoonAgentApp(userName: 'أحمد'));
```

## v9: Logo inside island notification

```dart
SukoonLogoNotify.show(context,
    brand: SukoonBrand.github,
    title: 'تم دمج طلب السحب',
    subtitle: 'sukoon-ui · v9');
```

## v9: Connect button with automatic logo

```dart
SukoonConnectButton(brand: SukoonBrand.gmail, onPressed: () {})
SukoonLanguageChip.forFile('main.py')
```


## v11 — فخامة بسطر واحد

```dart
// تطبيق هاتف فاخر كامل
runApp(const SukoonLuxuryApp(title: 'تطبيقي', home: HomePage()));

// صفحة هبوط / متجر / لوحة
SukoonLandingPage(brand: 'سكون', headline: 'تصميم فاخر تلقائيًا');
SukoonStorefront(brand: 'متجري', headline: 'تشكيلة الموسم', products: items);
SukoonDashboardShell(destinations: dests, selectedIndex: i,
    onDestinationSelected: (v) {}, content: page);

// لوحة أوامر عربية ⌘K
final cmd = await showSukoonCommandPalette(context, commands: commands);

// إيموجي فاخر حقيقي
SukoonEmojiButton(onPick: (e) => insert(e.unicode));
SukoonEmojiText('أحب سكون ❤️🔥');

// موقع فاخر: انسخ templates/web/landing.html واربط sukoon.css
```

## v12 — الخطوط والمكتبات الجديدة

```dart
// منتقي خطوط + تطبيق تنسيق فاخر
SukoonFontPicker(selectedId: 'cairo', onChanged: (id) {/* احفظ id */});
final theme = SukoonFontTheme.applyPairing(SukoonTheme.light(), SukoonFonts.luxury);
// مظهر آيفون: خط النظام على أجهزة آبل، بديل مفتوح غيرها
final iphone = SukoonFontTheme.applyPairing(SukoonTheme.light(), SukoonFonts.iphoneLike);
```

حزم اختيارية: `sukoon_maps` (خرائط)، `sukoon_docs` (PDF/Excel/CSV)،
`sukoon_store` (تخزين/خزنة) — راجع README كل حزمة للإعداد.

## v13 — هوية وLottie وسلاسة

```dart
SukoonSigButton(label: 'ابدأ الآن', onPressed: () {})
SukoonSigToggle(value: calm, onChanged: (v) {})
SukoonSigSlider(value: glow, onChanged: (v) {})
SukoonSigDock(items: tabs, selectedIndex: i, onSelected: (_) {})
SukoonLottie.bundled(SukoonLottieGallery.success, speed: 1.2)
await SukoonSmooth.apply();
```

## v15 — Glass Island, deeper

```dart
// Hero glass with refraction depth (no glow)
SukoonGlassRefraction(
  petal: true, seedDot: true, depthLevel: 2,
  padding: const EdgeInsets.all(18),
  child: const Text('زجاج هادئ بعمق حقيقي'),
)

// Island v5 recipe
SukoonIslandV5(
  data: SukoonIslandRecipes.charging(percent: 82),
  expanded: true,
)

// Flagship kit screen
const SukoonGlassBankingKit()
```

## v16 glass kits & identity
```dart
runApp(const SukoonGlassTravelApp()); // or Food/Camera/Maps one-liners
SukoonLightGlassAuto(child: SukoonCalmBackdropV16(
  preset: SukoonCalmBackdropPresetV16.meadow,
  child: SukoonIslandScrollReactor(
    scrollController: sc,
    child: ListView(controller: sc, children: [/* glass cards */]),
  ),
))
const SukoonIslandStudioV5();      // design island, export recipe code
const SukoonRefractionPreview();   // tune glass, export tokens
```


## v24 delivery prediction & evening
```dart
final predictor = SukoonDeliveryPredictor();
predictor.recordOpen(appId: 'shop', channelId: 'promo');
final decision = predictor.decideDelivery(
  const SukoonIncomingNotificationV24(
    id: 'n1', appId: 'shop', channelId: 'promo', title: 'عرض'),
);
// decision.action: deliverNow / holdUntil / digest (urgent never held)
SukoonEveningSummaryCard(summary: SukoonEveningSummary.sample())
final png = SukoonPngIconGenerator.generate(512); // real PNG bytes
```

## v25 explainable delivery & connected night
```dart
final learner = SukoonDeliveryCorrectionLearner();
final result = learner.explainWithCorrections(
  predictor: SukoonDeliveryPredictor(),
  notification: const SukoonIncomingNotificationV24(
    id: 'n1', appId: 'shop', channelId: 'promo', title: 'عرض'),
);
SukoonDeliveryExplainCard(explanation: result.explanation)
// user override teaches the learner:
learner.recordOverrideFor(notification,
    override: SukoonDeliveryOverrideV25.deliverNow);
final pkg = const SukoonProjectPackageBuilder().build();
final zip = pkg.zipBytes; // real downloadable project ZIP
```
