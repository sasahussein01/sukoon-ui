// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v19 — kits v4: bank, health and learning.
///
/// Three full calm-glass screen sections built on the v19 photo-theme
/// extensions: every kit derives its icon duotones, widget accents and
/// drifting backdrop fields from one [SukoonPhotoThemePreset] (pass
/// your own photo preset, or take the sample default), floats the v18
/// multi-activity black island ([SukoonIslandMulti]) at the top, and
/// keeps the house rules — petal corners, gold seed, Arabic RTL
/// first, matte fills and hairlines, **no glow anywhere**.
///
/// Honesty notes, by construction:
///  * All balances, vitals, courses and transactions are *simulated*
///    sample data (marked `SIMULATED` at each data table). Nothing is
///    fetched, stored or sent; every action is a local state change
///    plus an optional `onAction` callback for the real backend.
///  * The backdrop fields are procedural washes from the preset
///    palette — no photo asset is bundled or loaded.
///  * Island activities are visual live-activity states only; wire
///    real timers/calls through `SukoonIslandQueueController`.
library;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_refraction.dart';
import '../glass/sukoon_glass_tokens.dart';
import '../v18/sukoon_island_multi_v18.dart';
import '../v18/sukoon_photo_theme_v18.dart';
import 'sukoon_photo_theme_ext_v19.dart';

// ---------------------------------------------------------------------------
// Shared kit chrome (photo-theme aware)
// ---------------------------------------------------------------------------

/// Resolved per-kit theme bundle: preset + derived icon/widget themes.
class _KitTheme {
  _KitTheme(this.preset, {required this.dark})
    : icons = preset.iconTheme(dark: dark),
      widgets = preset.widgetThemes(darkHome: dark);

  final SukoonPhotoThemePreset preset;
  final bool dark;
  final SukoonPhotoIconTheme icons;
  final SukoonPhotoWidgetThemes widgets;

  Color get ink => dark ? preset.inkDark : preset.inkLight;
  Color get muted => ink.withValues(alpha: 0.66);
  Color get primary => dark ? preset.primaryDark : preset.primary;
  Color get accent => widgets.home.accent;

  TextStyle title([double size = 26]) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w800,
    color: ink,
    height: 1.3,
  );

  TextStyle sub([double size = 14]) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w500,
    color: muted,
    height: 1.45,
  );

  Widget glass({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(18),
    VoidCallback? onTap,
  }) {
    return SukoonGlassRefraction(
      petal: true,
      seedDot: true,
      depthLevel: 2,
      tokens: preset.glassTokens(dark: dark),
      padding: padding,
      onTap: onTap,
      child: child,
    );
  }

  Widget eyebrow(String text) => Row(
    children: <Widget>[
      const SukoonGlassSeed(size: 7),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: primary,
          ),
        ),
      ),
    ],
  );

  Widget chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? primary : ink.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(
                  icon,
                  size: 16,
                  color: selected ? preset.onPrimary : muted,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? preset.onPrimary : ink,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Duotone icon chip from the photo icon theme (role-cycled).
  Widget duotoneIcon(IconData icon, SukoonIconRole role, {double size = 46}) {
    final SukoonDuotonePair pair = icons.pairFor(role);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: pair.background,
        borderRadius: BorderRadius.circular(size * 0.36),
      ),
      child: Icon(icon, size: size * 0.5, color: pair.foreground),
    );
  }

  /// Matte progress track with a gold seed at the filled end.
  /// Tappable when [onTap] is given (progress-tap interaction).
  Widget progress({
    required double value,
    VoidCallback? onTap,
    String? semanticsLabel,
  }) {
    final double clamped = value.clamp(0, 1);
    final Widget bar = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: ink.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              width: width * clamped,
              height: 8,
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            PositionedDirectional(
              start: (width * clamped - 5).clamp(0, width - 10),
              top: -1,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: dark ? preset.surfaceDark : preset.surfaceLight,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    if (onTap == null) return bar;
    return Semantics(
      button: true,
      container: true,
      label: semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: bar,
        ),
      ),
    );
  }

  Widget listRow({
    required IconData icon,
    required SukoonIconRole role,
    required String title,
    required String subtitle,
    required String trailing,
    Color? trailingColor,
    VoidCallback? onTap,
  }) {
    final Widget row = Row(
      children: <Widget>[
        duotoneIcon(icon, role),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: ink,
                  height: 1.3,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: sub(12.5),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          trailing,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: trailingColor ?? ink,
            height: 1.3,
          ),
        ),
      ],
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: row,
      ),
    );
  }
}

/// Scaffold shared by the three kits: animated calm backdrop from the
/// preset, multi-island mini on top, scrolling glass content.
class _KitScaffold extends StatelessWidget {
  const _KitScaffold({
    required this.theme,
    required this.controller,
    required this.animateBackdrop,
    required this.now,
    required this.children,
  });

  final _KitTheme theme;
  final SukoonIslandQueueController controller;
  final bool animateBackdrop;
  final DateTime? now;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SukoonAnimatedCalmBackdrop(
      preset: theme.preset,
      dark: theme.dark,
      animate: animateBackdrop,
      now: now,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 48),
          children: <Widget>[
            Center(child: SukoonIslandMulti(controller: controller)),
            const SizedBox(height: 22),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Base state: owns the island controller, resolves the preset once.
abstract class _KitState<T extends StatefulWidget> extends State<T> {
  SukoonPhotoThemePreset get presetOrDefault;
  bool get dark;
  List<SukoonLiveActivity> get islandActivities;

  late SukoonIslandQueueController islandController;
  late _KitTheme theme;

  @override
  void initState() {
    super.initState();
    islandController = SukoonIslandQueueController(initial: islandActivities);
    theme = _KitTheme(presetOrDefault, dark: dark);
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    theme = _KitTheme(presetOrDefault, dark: dark);
  }

  @override
  void dispose() {
    islandController.dispose();
    super.dispose();
  }
}

// ---------------------------------------------------------------------------
// Bank kit v4
// ---------------------------------------------------------------------------

/// Bank kit v4: balance glass card (hide/show), quick actions in
/// photo duotones, category-filtered transactions, a tappable savings
/// goal, and the home/lock widget preview in the same photo theme.
///
/// SIMULATED data throughout — see the file header.
class SukoonBankKitV19 extends StatefulWidget {
  const SukoonBankKitV19({
    super.key,
    this.preset,
    this.dark = false,
    this.animateBackdrop = true,
    this.now,
    this.onAction,
  });

  /// Photo preset; defaults to the olive-coast sample palette.
  final SukoonPhotoThemePreset? preset;
  final bool dark;

  /// Drift the backdrop fields (reduced motion still wins).
  final bool animateBackdrop;

  /// Clock override for the day-phase wash (demos/tests).
  final DateTime? now;

  /// Receives taps such as `transfer`, `tx:سوبر ماركت`, `goal:+500`.
  final ValueChanged<String>? onAction;

  @override
  State<SukoonBankKitV19> createState() => _SukoonBankKitV19State();
}

class _SukoonBankKitV19State extends _KitState<SukoonBankKitV19> {
  bool _balanceVisible = true;
  int _tab = 0;
  String _category = 'الكل';
  double _goalSaved = 18400; // SIMULATED savings progress (ج.م).

  static const double _goalTarget = 30000; // SIMULATED goal target.

  // SIMULATED transactions: (title, subtitle, amount, category, icon).
  static const List<(String, String, String, String, IconData)> _txs =
      <(String, String, String, String, IconData)>[
        (
          'سوبر ماركت النيل',
          'اليوم • بطاقة •• ٤٢١٨',
          '−٤٨٦ ج.م',
          'مشتريات',
          Icons.shopping_basket_rounded,
        ),
        (
          'تحويل إلى سارة',
          'أمس • إنستاباي',
          '−١٬٢٠٠ ج.م',
          'تحويلات',
          Icons.swap_horiz_rounded,
        ),
        (
          'فاتورة الكهرباء',
          'أمس • خصم تلقائي',
          '−٣٤٠ ج.م',
          'فواتير',
          Icons.bolt_rounded,
        ),
        (
          'راتب الشهر',
          '١ ديسمبر • تحويل وارد',
          '+٢٤٬٥٠٠ ج.م',
          'تحويلات',
          Icons.account_balance_wallet_rounded,
        ),
        (
          'مقهى الزيتون',
          '٣٠ نوفمبر • بطاقة •• ٤٢١٨',
          '−١٨٥ ج.م',
          'مشتريات',
          Icons.local_cafe_rounded,
        ),
        (
          'اشتراك الإنترنت',
          '٢٩ نوفمبر • خصم تلقائي',
          '−٤٥٠ ج.م',
          'فواتير',
          Icons.wifi_rounded,
        ),
      ];

  @override
  SukoonPhotoThemePreset get presetOrDefault =>
      widget.preset ?? SukoonPhotoThemeSamples.oliveCoast.preset;

  @override
  bool get dark => widget.dark;

  @override
  List<SukoonLiveActivity> get islandActivities => <SukoonLiveActivity>[
    const SukoonLiveActivity(
      id: 'bank-transfer',
      kind: SukoonLiveActivityKind.timer,
      title: 'تحويل مجدول لسارة',
      subtitle: 'يتنفذ بعد ساعة',
      progress: 0.62,
      valueText: '٦٠ د',
      icon: Icons.schedule_rounded,
    ),
    const SukoonLiveActivity(
      id: 'bank-call',
      kind: SukoonLiveActivityKind.call,
      title: 'مكالمة خدمة العملاء',
      valueText: '٠٢:١٤',
      icon: Icons.call_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final _KitTheme t = theme;
    const List<String> tabs = <String>['الحساب', 'البطاقات', 'التحويلات'];
    const List<String> categories = <String>[
      'الكل',
      'مشتريات',
      'تحويلات',
      'فواتير',
    ];
    final List<(String, String, String, String, IconData)> visible = _txs
        .where(
          ((String, String, String, String, IconData) tx) =>
              _category == 'الكل' || tx.$4 == _category,
        )
        .toList();

    return _KitScaffold(
      theme: t,
      controller: islandController,
      animateBackdrop: widget.animateBackdrop,
      now: widget.now,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('أهلاً، أحمد', style: t.title()),
                  Text('حسابك هادئ اليوم • ${t.preset.name}', style: t.sub()),
                ],
              ),
            ),
            const SukoonGlassSeed(size: 10),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (int i = 0; i < tabs.length; i++)
              t.chip(
                label: tabs[i],
                selected: _tab == i,
                onTap: () {
                  setState(() => _tab = i);
                  widget.onAction?.call('tab:${tabs[i]}');
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        // Balance card: widget-theme accent for the amount, eye toggle.
        t.glass(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: Text('الرصيد المتاح', style: t.sub(13))),
                  Semantics(
                    button: true,
                    label: _balanceVisible ? 'إخفاء الرصيد' : 'إظهار الرصيد',
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _balanceVisible = !_balanceVisible),
                      child: Icon(
                        _balanceVisible
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                        size: 20,
                        color: t.muted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _balanceVisible ? '٨٤٬٢٦٠٫٥٠ ج.م' : '•••••• ج.م',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: t.ink,
                  height: 1.25,
                ),
              ),
              Text(
                'حساب جارٍ •• ٤٢١٨ • آخر حركة اليوم ٠٩:٤١',
                style: t.sub(12.5),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  for (final (String, IconData, SukoonIconRole) action
                      in <(String, IconData, SukoonIconRole)>[
                        (
                          'تحويل',
                          Icons.swap_horiz_rounded,
                          SukoonIconRole.primary,
                        ),
                        (
                          'دفع فاتورة',
                          Icons.receipt_long_rounded,
                          SukoonIconRole.secondary,
                        ),
                        (
                          'شحن',
                          Icons.phone_iphone_rounded,
                          SukoonIconRole.tertiary,
                        ),
                        (
                          'المزيد',
                          Icons.grid_view_rounded,
                          SukoonIconRole.accent,
                        ),
                      ])
                    Expanded(
                      child: Semantics(
                        button: true,
                        label: action.$1,
                        child: GestureDetector(
                          onTap: () => widget.onAction?.call(action.$1),
                          child: Column(
                            children: <Widget>[
                              t.duotoneIcon(action.$2, action.$3),
                              const SizedBox(height: 6),
                              Text(
                                action.$1,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: t.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        t.eyebrow('هدف الادخار • رحلة الربيع'),
        const SizedBox(height: 10),
        t.glass(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '${_goalSaved.round()} من ${_goalTarget.round()} ج.م',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: t.ink,
                      ),
                    ),
                  ),
                  Text(
                    '${(_goalSaved / _goalTarget * 100).round()}٪',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: t.accent,
                    ),
                  ),
                ],
              ),
              t.progress(
                value: _goalSaved / _goalTarget,
                semanticsLabel: 'إضافة ٥٠٠ جنيه لهدف الادخار',
                onTap: () {
                  setState(() {
                    _goalSaved = (_goalSaved + 500).clamp(0, _goalTarget);
                  });
                  widget.onAction?.call('goal:+500');
                },
              ),
              Text('اضغط الشريط لإضافة ٥٠٠ ج.م (محاكاة)', style: t.sub(12)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        t.eyebrow('آخر الحركات'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final String category in categories)
              t.chip(
                label: category,
                selected: _category == category,
                onTap: () => setState(() => _category = category),
              ),
          ],
        ),
        const SizedBox(height: 12),
        t.glass(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < visible.length; i++) ...<Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: t.listRow(
                    icon: visible[i].$5,
                    role:
                        SukoonIconRole.values[i % SukoonIconRole.values.length],
                    title: visible[i].$1,
                    subtitle: visible[i].$2,
                    trailing: visible[i].$3,
                    trailingColor: visible[i].$3.startsWith('+')
                        ? t.primary
                        : t.ink,
                    onTap: () => widget.onAction?.call('tx:${visible[i].$1}'),
                  ),
                ),
                if (i != visible.length - 1)
                  Container(height: 1, color: t.ink.withValues(alpha: 0.08)),
              ],
              if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text('لا حركات في هذه الفئة', style: t.sub()),
                ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        t.eyebrow('ودجت من نفس الصورة'),
        const SizedBox(height: 10),
        SukoonPhotoWidgetPreview(
          themes: t.widgets,
          title: 'رصيدك',
          value: _balanceVisible ? '٨٤٬٢٦٠ ج.م' : '••••••',
          subtitle: 'هدف الربيع ${(_goalSaved / _goalTarget * 100).round()}٪',
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Health kit v4
// ---------------------------------------------------------------------------

/// Health kit v4: day summary rings-as-bars, tappable water glasses,
/// sleep stages, medication toggles and upcoming appointments — all
/// tinted by the photo icon theme over the drifting calm backdrop.
///
/// SIMULATED vitals throughout; this is a design kit, not a medical
/// device, and nothing here is measured or stored.
class SukoonHealthKitV19 extends StatefulWidget {
  const SukoonHealthKitV19({
    super.key,
    this.preset,
    this.dark = false,
    this.animateBackdrop = true,
    this.now,
    this.onAction,
  });

  /// Photo preset; defaults to the sage-garden sample palette.
  final SukoonPhotoThemePreset? preset;
  final bool dark;
  final bool animateBackdrop;
  final DateTime? now;

  /// Receives taps such as `water:5`, `med:فيتامين د`, `appt:الأسنان`.
  final ValueChanged<String>? onAction;

  @override
  State<SukoonHealthKitV19> createState() => _SukoonHealthKitV19State();
}

class _SukoonHealthKitV19State extends _KitState<SukoonHealthKitV19> {
  int _tab = 0;
  int _waterGlasses = 5; // SIMULATED intake so far today.
  final Set<String> _takenMeds = <String>{'فيتامين د'};

  static const int _waterTarget = 8;

  // SIMULATED day metrics: (label, value, progress, icon, role).
  static const List<(String, String, double, IconData, SukoonIconRole)>
  _metrics = <(String, String, double, IconData, SukoonIconRole)>[
    (
      'الخطوات',
      '٧٬٤٢٠ من ١٠٬٠٠٠',
      0.74,
      Icons.directions_walk_rounded,
      SukoonIconRole.primary,
    ),
    (
      'النوم',
      '٧ س ١٢ د • عميق ١ س ٤٠ د',
      0.90,
      Icons.bedtime_rounded,
      SukoonIconRole.secondary,
    ),
    (
      'نبض الراحة',
      '٦٢ نبضة/دقيقة',
      0.58,
      Icons.favorite_rounded,
      SukoonIconRole.tertiary,
    ),
    (
      'طاقة نشطة',
      '٤١٠ من ٦٠٠ سعرة',
      0.68,
      Icons.local_fire_department_rounded,
      SukoonIconRole.accent,
    ),
  ];

  // SIMULATED sleep stages: (label, fraction, role).
  static const List<(String, double, SukoonIconRole)> _sleepStages =
      <(String, double, SukoonIconRole)>[
        ('عميق', 0.24, SukoonIconRole.primary),
        ('خفيف', 0.46, SukoonIconRole.secondary),
        ('أحلام', 0.20, SukoonIconRole.tertiary),
        ('يقظة قصيرة', 0.10, SukoonIconRole.accent),
      ];

  // SIMULATED medications: (name, schedule).
  static const List<(String, String)> _meds = <(String, String)>[
    ('فيتامين د', 'صباحاً مع الفطار'),
    ('أوميغا ٣', 'بعد الغداء'),
    ('مغنيسيوم', 'قبل النوم بساعة'),
  ];

  @override
  SukoonPhotoThemePreset get presetOrDefault =>
      widget.preset ?? SukoonPhotoThemeSamples.sageGarden.preset;

  @override
  bool get dark => widget.dark;

  @override
  List<SukoonLiveActivity> get islandActivities => <SukoonLiveActivity>[
    const SukoonLiveActivity(
      id: 'health-walk',
      kind: SukoonLiveActivityKind.workout,
      title: 'مشي صباحي',
      subtitle: '٢٫٤ كم • إيقاع هادئ',
      progress: 0.74,
      valueText: '٧٤٪',
      icon: Icons.directions_walk_rounded,
    ),
    const SukoonLiveActivity(
      id: 'health-med',
      kind: SukoonLiveActivityKind.timer,
      title: 'أوميغا ٣ بعد الغداء',
      valueText: '١ س',
      icon: Icons.medication_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final _KitTheme t = theme;
    const List<String> tabs = <String>['اليوم', 'النوم', 'النشاط'];

    return _KitScaffold(
      theme: t,
      controller: islandController,
      animateBackdrop: widget.animateBackdrop,
      now: widget.now,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('صحتك اليوم', style: t.title()),
                  Text('نوم جيد ومشي ثابت • ${t.preset.name}', style: t.sub()),
                ],
              ),
            ),
            const SukoonGlassSeed(size: 10),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (int i = 0; i < tabs.length; i++)
              t.chip(
                label: tabs[i],
                selected: _tab == i,
                onTap: () {
                  setState(() => _tab = i);
                  widget.onAction?.call('tab:${tabs[i]}');
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        // Metric cards, two per row, duotone icon + matte progress.
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double cardWidth = (constraints.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                for (final (String, String, double, IconData, SukoonIconRole)
                    metric
                    in _metrics)
                  SizedBox(
                    width: cardWidth,
                    child: t.glass(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          t.duotoneIcon(metric.$4, metric.$5, size: 42),
                          const SizedBox(height: 10),
                          Text(
                            metric.$1,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: t.ink,
                            ),
                          ),
                          Text(
                            metric.$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.sub(12),
                          ),
                          const SizedBox(height: 8),
                          t.progress(value: metric.$3),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 22),
        t.eyebrow('الماء • اضغط كوباً لتسجيله'),
        const SizedBox(height: 10),
        t.glass(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '$_waterGlasses من $_waterTarget أكواب',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: t.ink,
                      ),
                    ),
                  ),
                  Text(
                    '${(_waterGlasses / _waterTarget * 100).round()}٪',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: t.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  for (int i = 0; i < _waterTarget; i++)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: i < _waterGlasses,
                        label: 'كوب ماء ${i + 1}',
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _waterGlasses = i + 1);
                            widget.onAction?.call('water:${i + 1}');
                          },
                          child: Container(
                            margin: const EdgeInsetsDirectional.only(end: 6),
                            height: 44,
                            decoration: BoxDecoration(
                              color: i < _waterGlasses
                                  ? t.icons
                                        .pairFor(SukoonIconRole.secondary)
                                        .background
                                  : t.ink.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.water_drop_rounded,
                              size: 20,
                              color: i < _waterGlasses
                                  ? t.icons
                                        .pairFor(SukoonIconRole.secondary)
                                        .foreground
                                  : t.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              t.progress(value: _waterGlasses / _waterTarget),
            ],
          ),
        ),
        const SizedBox(height: 22),
        t.eyebrow('مراحل نوم الليلة الماضية'),
        const SizedBox(height: 10),
        t.glass(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: Row(
                  children: <Widget>[
                    for (final (String, double, SukoonIconRole) stage
                        in _sleepStages)
                      Expanded(
                        flex: (stage.$2 * 100).round(),
                        child: Container(
                          height: 14,
                          color: t.icons.tintFor(stage.$3),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: <Widget>[
                  for (final (String, double, SukoonIconRole) stage
                      in _sleepStages)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: t.icons.tintFor(stage.$3),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${stage.$1} ${(stage.$2 * 100).round()}٪',
                          style: t.sub(12.5),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        t.eyebrow('أدوية اليوم'),
        const SizedBox(height: 10),
        t.glass(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < _meds.length; i++) ...<Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: t.listRow(
                    icon: Icons.medication_rounded,
                    role:
                        SukoonIconRole.values[i % SukoonIconRole.values.length],
                    title: _meds[i].$1,
                    subtitle: _meds[i].$2,
                    trailing: _takenMeds.contains(_meds[i].$1)
                        ? 'تم ✓'
                        : 'لم يُؤخذ',
                    trailingColor: _takenMeds.contains(_meds[i].$1)
                        ? t.primary
                        : t.muted,
                    onTap: () {
                      setState(() {
                        if (!_takenMeds.remove(_meds[i].$1)) {
                          _takenMeds.add(_meds[i].$1);
                        }
                      });
                      widget.onAction?.call('med:${_meds[i].$1}');
                    },
                  ),
                ),
                if (i != _meds.length - 1)
                  Container(height: 1, color: t.ink.withValues(alpha: 0.08)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        t.eyebrow('مواعيد قادمة'),
        const SizedBox(height: 10),
        // SIMULATED appointments.
        t.glass(
          child: Column(
            children: <Widget>[
              t.listRow(
                icon: Icons.medical_services_rounded,
                role: SukoonIconRole.primary,
                title: 'طبيب الأسنان',
                subtitle: 'الخميس • ١١:٠٠ صباحاً • مدينة نصر',
                trailing: 'بعد ٣ أيام',
                onTap: () => widget.onAction?.call('appt:الأسنان'),
              ),
              const SizedBox(height: 14),
              t.listRow(
                icon: Icons.science_rounded,
                role: SukoonIconRole.tertiary,
                title: 'تحليل فيتامين د',
                subtitle: 'الأحد • ٠٩:٣٠ صباحاً • صيام ٨ ساعات',
                trailing: 'بعد ٦ أيام',
                onTap: () => widget.onAction?.call('appt:التحليل'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Learning kit v4
// ---------------------------------------------------------------------------

/// Learning kit v4: streak week, lesson-of-the-day, category-filtered
/// courses with tappable progress, and a one-question calm quiz —
/// duotones and backdrop all derived from the photo preset.
///
/// SIMULATED courses/progress throughout; no content is fetched.
class SukoonLearningKitV19 extends StatefulWidget {
  const SukoonLearningKitV19({
    super.key,
    this.preset,
    this.dark = false,
    this.animateBackdrop = true,
    this.now,
    this.onAction,
  });

  /// Photo preset; defaults to the desert-dusk sample palette.
  final SukoonPhotoThemePreset? preset;
  final bool dark;
  final bool animateBackdrop;
  final DateTime? now;

  /// Receives taps such as `course:Flutter`, `quiz:صح`, `day:الأربعاء`.
  final ValueChanged<String>? onAction;

  @override
  State<SukoonLearningKitV19> createState() => _SukoonLearningKitV19State();
}

class _SukoonLearningKitV19State extends _KitState<SukoonLearningKitV19> {
  String _category = 'الكل';
  int _selectedDay = 3;
  bool _lessonStarted = false;
  int? _quizAnswer;

  // SIMULATED course progress (lessons done), mutated by progress taps.
  final Map<String, int> _done = <String, int>{
    'Flutter من الصفر': 18,
    'إنجليزية المحادثة': 9,
    'تصميم واجهات هادئة': 12,
    'أساسيات البيانات': 4,
  };

  // SIMULATED courses: (title, subtitle, total lessons, category, icon).
  static const List<(String, String, int, String, IconData)> _courses =
      <(String, String, int, String, IconData)>[
        (
          'Flutter من الصفر',
          'الدرس التالي: إدارة الحالة بهدوء',
          24,
          'برمجة',
          Icons.phone_iphone_rounded,
        ),
        (
          'إنجليزية المحادثة',
          'الدرس التالي: حجز فندق بثقة',
          30,
          'لغات',
          Icons.translate_rounded,
        ),
        (
          'تصميم واجهات هادئة',
          'الدرس التالي: الزجاج المصنفر',
          16,
          'تصميم',
          Icons.palette_rounded,
        ),
        (
          'أساسيات البيانات',
          'الدرس التالي: الجداول والعلاقات',
          20,
          'برمجة',
          Icons.table_chart_rounded,
        ),
      ];

  static const List<String> _weekDays = <String>[
    'السبت',
    'الأحد',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
  ];

  // SIMULATED streak: minutes studied per day (0 = rest day).
  static const List<int> _weekMinutes = <int>[25, 40, 0, 35, 20, 0, 0];

  @override
  SukoonPhotoThemePreset get presetOrDefault =>
      widget.preset ?? SukoonPhotoThemeSamples.desertDusk.preset;

  @override
  bool get dark => widget.dark;

  @override
  List<SukoonLiveActivity> get islandActivities => <SukoonLiveActivity>[
    const SukoonLiveActivity(
      id: 'learn-audio',
      kind: SukoonLiveActivityKind.music,
      title: 'درس صوتي: محادثة سفر',
      subtitle: 'إنجليزية • مستوى متوسط',
      progress: 0.45,
      valueText: '٠٨ د',
      icon: Icons.headphones_rounded,
    ),
    const SukoonLiveActivity(
      id: 'learn-focus',
      kind: SukoonLiveActivityKind.timer,
      title: 'جلسة تركيز',
      progress: 0.30,
      valueText: '١٧:٣٠',
      icon: Icons.timer_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final _KitTheme t = theme;
    const List<String> categories = <String>['الكل', 'برمجة', 'لغات', 'تصميم'];
    final List<(String, String, int, String, IconData)> visible = _courses
        .where(
          ((String, String, int, String, IconData) course) =>
              _category == 'الكل' || course.$4 == _category,
        )
        .toList();

    return _KitScaffold(
      theme: t,
      controller: islandController,
      animateBackdrop: widget.animateBackdrop,
      now: widget.now,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('تعلّم بهدوء', style: t.title()),
                  Text(
                    'سلسلة ٤ أيام • ٢٥ دقيقة اليوم • ${t.preset.name}',
                    style: t.sub(),
                  ),
                ],
              ),
            ),
            const SukoonGlassSeed(size: 10),
          ],
        ),
        const SizedBox(height: 16),
        // Streak week: tap a day to inspect it.
        t.glass(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  for (int i = 0; i < _weekDays.length; i++)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: _selectedDay == i,
                        label: _weekDays[i],
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _selectedDay = i);
                            widget.onAction?.call('day:${_weekDays[i]}');
                          },
                          child: Column(
                            children: <Widget>[
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: _weekMinutes[i] > 0
                                      ? t.primary
                                      : t.ink.withValues(alpha: 0.07),
                                  shape: BoxShape.circle,
                                  border: _selectedDay == i
                                      ? Border.all(color: t.accent, width: 2)
                                      : null,
                                ),
                                child: Icon(
                                  _weekMinutes[i] > 0
                                      ? Icons.check_rounded
                                      : Icons.remove_rounded,
                                  size: 17,
                                  color: _weekMinutes[i] > 0
                                      ? t.preset.onPrimary
                                      : t.muted,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                _weekDays[i].substring(2, 4),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: t.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                _weekMinutes[_selectedDay] > 0
                    ? '${_weekDays[_selectedDay]}: ${_weekMinutes[_selectedDay]} دقيقة تعلّم'
                    : '${_weekDays[_selectedDay]}: يوم راحة هادئ',
                style: t.sub(13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        t.eyebrow('درس اليوم'),
        const SizedBox(height: 10),
        t.glass(
          child: Row(
            children: <Widget>[
              t.duotoneIcon(
                Icons.play_circle_rounded,
                SukoonIconRole.accent,
                size: 54,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'إدارة الحالة في Flutter بهدوء',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: t.ink,
                        height: 1.35,
                      ),
                    ),
                    Text('١٢ دقيقة • فيديو + تمرين قصير', style: t.sub(12.5)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Semantics(
                button: true,
                label: _lessonStarted ? 'إيقاف الدرس' : 'بدء الدرس',
                child: GestureDetector(
                  onTap: () {
                    setState(() => _lessonStarted = !_lessonStarted);
                    widget.onAction?.call(
                      _lessonStarted ? 'lesson:start' : 'lesson:pause',
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: t.primary,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      _lessonStarted ? 'جارٍ…' : 'ابدأ',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: t.preset.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        t.eyebrow('دوراتك • اضغط شريط التقدم لإكمال درس'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final String category in categories)
              t.chip(
                label: category,
                selected: _category == category,
                onTap: () => setState(() => _category = category),
              ),
          ],
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < visible.length; i++) ...<Widget>[
          Builder(
            builder: (BuildContext context) {
              final (String, String, int, String, IconData) course = visible[i];
              final int done = _done[course.$1] ?? 0;
              return t.glass(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    t.listRow(
                      icon: course.$5,
                      role: SukoonIconRole
                          .values[i % SukoonIconRole.values.length],
                      title: course.$1,
                      subtitle: course.$2,
                      trailing: '$done/${course.$3}',
                      trailingColor: t.accent,
                      onTap: () => widget.onAction?.call('course:${course.$1}'),
                    ),
                    t.progress(
                      value: course.$3 == 0 ? 0 : done / course.$3,
                      semanticsLabel: 'إكمال درس من ${course.$1}',
                      onTap: () {
                        setState(() {
                          _done[course.$1] = (done + 1).clamp(0, course.$3);
                        });
                        widget.onAction?.call('course:+1:${course.$1}');
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
        if (visible.isEmpty)
          t.glass(child: Text('لا دورات في هذه الفئة بعد', style: t.sub())),
        const SizedBox(height: 10),
        t.eyebrow('سؤال سريع'),
        const SizedBox(height: 10),
        // SIMULATED one-question quiz.
        t.glass(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'ما أول خطوة قبل كتابة أي واجهة؟',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: t.ink,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final (int, String) option in <(int, String)>[
                    (0, 'اختيار الألوان'),
                    (1, 'فهم المستخدم وهدفه'),
                    (2, 'كتابة الكود مباشرة'),
                  ])
                    t.chip(
                      label: option.$2,
                      selected: _quizAnswer == option.$1,
                      onTap: () {
                        setState(() => _quizAnswer = option.$1);
                        widget.onAction?.call(
                          option.$1 == 1 ? 'quiz:صح' : 'quiz:حاول مجدداً',
                        );
                      },
                    ),
                ],
              ),
              if (_quizAnswer != null) ...<Widget>[
                const SizedBox(height: 12),
                Text(
                  _quizAnswer == 1
                      ? 'أحسنت — الهدف أولاً، ثم تأتي الألوان بهدوء.'
                      : 'قريب! فكّر في المستخدم وهدفه قبل أي لون أو كود.',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _quizAnswer == 1 ? t.primary : t.accent,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
