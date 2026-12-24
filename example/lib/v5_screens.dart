// Sukoon UI v5 demo screens: Adaptive Intelligence, schema forms,
// shader backgrounds, gamification/habits/focus, kanban/table/signature.
import 'package:sukoon_ui/sukoon_ui.dart';

import 'v4_screens.dart';

// ---------------------------------------------------------------- Adaptive
class AdaptiveScreen extends StatefulWidget {
  const AdaptiveScreen({super.key});

  @override
  State<AdaptiveScreen> createState() => _AdaptiveScreenState();
}

class _AdaptiveScreenState extends State<AdaptiveScreen> {
  final SukoonAdaptiveController _controller = SukoonAdaptiveController();
  final SukoonQuickActionsLearner _learner = SukoonQuickActionsLearner();
  double _battery = 82;

  @override
  void initState() {
    super.initState();
    _controller.battery.setOverride(_battery.round());
    // Seed the learner so the row visibly reorders around habits.
    for (var i = 0; i < 6; i++) {
      _learner.record('music');
    }
    for (var i = 0; i < 3; i++) {
      _learner.record('wallet');
    }
    _learner.record('chat');
  }

  @override
  void dispose() {
    _controller.dispose();
    _learner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final circadian = SukoonCircadian();
    final phase = circadian.phase;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => V4Page(children: [
        const V4Header(
          title: 'ذكاء تكيّفي',
          subtitle: 'واجهة تتنفس مع وقتك وبطاريتك وعاداتك',
        ),
        const SizedBox(height: 18),
        V4Card(
          title: 'إيقاع اليوم — ${phase.arabicLabel}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'الألوان تدفأ مساءً وتبرد صباحًا تلقائيًا، '
                'كأن التطبيق يعرف الوقت.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final p in SukoonCircadianPhase.values)
                    Expanded(
                      child: Container(
                        height: 44,
                        margin: const EdgeInsetsDirectional.only(end: 6),
                        decoration: ShapeDecoration(
                          color: SukoonCircadian(
                                  clock: () => DateTime(2026, 1, 1,
                                      const [6, 9, 13, 17, 20, 23][p.index]))
                              .applyTo(theme.colorScheme)
                              .primary,
                          shape: SukoonPetalBorder(radius: 14, seedRadius: 6),
                        ),
                        alignment: Alignment.center,
                        child: Text(p.arabicLabel,
                            style: theme.textTheme.labelSmall
                                ?.copyWith(color: Colors.white)),
                      ),
                    ),
                ],
              ),
              Material(
                type: MaterialType.transparency,
                child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('تفعيل إيقاع اليوم'),
                value: _controller.circadianEnabled,
                onChanged: (v) => _controller.circadianEnabled = v,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        V4Card(
          title: 'وعي البطارية',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'عند انخفاض البطارية تخفّ التأثيرات والزجاج تلقائيًا '
                'لحماية الشحن. جرّب تحريك المؤشر.',
                style: theme.textTheme.bodyMedium,
              ),
              Row(children: [
                Icon(Icons.battery_charging_full_rounded,
                    color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text('${_battery.round()}% — تأثيرات '
                    '${switch (_controller.battery.effectBudget) {
                      SukoonEffectBudget.full => 'كاملة',
                      SukoonEffectBudget.reduced => 'مخفّضة',
                      SukoonEffectBudget.minimal => 'دنيا',
                    }}'),
              ]),
              Slider(
                value: _battery,
                min: 0,
                max: 100,
                onChanged: (v) => setState(() {
                  _battery = v;
                  _controller.battery.setOverride(v.round());
                }),
              ),
              Text('شدة التأثيرات: '
                  '${(_controller.effectIntensity * 100).round()}%'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        V4Card(
          title: 'إجراءات تتعلم منك',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'الأكثر استخدامًا يتقدم وحده. التعلم محلي بالكامل '
                'على جهازك، بلا أي تتبع.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              SukoonLearnedQuickActions(
                learner: _learner,
                actions: const [
                  SukoonQuickAction(
                      id: 'wallet',
                      label: 'المحفظة',
                      icon: Icons.wallet_rounded),
                  SukoonQuickAction(
                      id: 'chat', label: 'المحادثة', icon: Icons.chat_rounded),
                  SukoonQuickAction(
                      id: 'music',
                      label: 'الموسيقى',
                      icon: Icons.music_note_rounded),
                  SukoonQuickAction(
                      id: 'settings',
                      label: 'الإعدادات',
                      icon: Icons.settings_rounded),
                ],
                onSelected: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        V4Card(
          title: 'وضع اليد الواحدة ولمس أدق',
          child: Column(children: [
            Material(
              type: MaterialType.transparency,
              child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('وضع اليد الواحدة'),
              subtitle: const Text('يُقرّب المحتوى من إبهامك'),
              value: _controller.oneHandMode,
              onChanged: (v) => _controller.oneHandMode = v,
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('لمس دقيق متكيّف'),
              subtitle: const Text('يكبّر أهداف اللمس عند تكرار الإخفاق'),
              value: _controller.precisionTouchEnabled,
              onChanged: (v) => _controller.precisionTouchEnabled = v,
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

// ------------------------------------------------------------------- Forms
class FormsScreen extends StatelessWidget {
  const FormsScreen({super.key});

  static const SukoonFormSchema _schema = SukoonFormSchema(
    title: 'إنشاء حساب',
    fields: [
      SukoonFormField(
          id: 'name', label: 'الاسم الكامل', required: true, step: 1),
      SukoonFormField(
          id: 'email',
          label: 'البريد الإلكتروني',
          type: SukoonFieldType.email,
          required: true,
          step: 1),
      SukoonFormField(
          id: 'phone',
          label: 'رقم الهاتف',
          type: SukoonFieldType.phone,
          required: true,
          step: 1),
      SukoonFormField(
          id: 'password',
          label: 'كلمة المرور',
          type: SukoonFieldType.password,
          required: true,
          min: 8,
          step: 2),
      SukoonFormField(
          id: 'plan',
          label: 'الخطة',
          type: SukoonFieldType.chips,
          options: ['مجانية', 'احترافية', 'فرق'],
          step: 2),
      SukoonFormField(
          id: 'budget',
          label: 'الميزانية الشهرية',
          type: SukoonFieldType.slider,
          min: 0,
          max: 500,
          step: 2),
      SukoonFormField(
          id: 'notify',
          label: 'إشعارات هادئة',
          type: SukoonFieldType.toggle,
          step: 3),
      SukoonFormField(
          id: 'rating',
          label: 'قيّم تجربتك',
          type: SukoonFieldType.rating,
          step: 3),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return V4Page(children: [
      const V4Header(
        title: 'نماذج من مخطط',
        subtitle: 'نموذج كامل متعدد الخطوات من تعريف واحد، بتحقق عربي',
      ),
      const SizedBox(height: 18),
      V4Card(
        title: 'تسجيل جديد',
        child: SukoonSchemaForm(
          schema: _schema,
          submitLabel: 'إنشاء الحساب',
          showIslandSuccess: true,
          successMessage: 'أهلًا بك في سكون',
          onSubmit: (_) {},
        ),
      ),
    ]);
  }
}

// ----------------------------------------------------------------- Shaders
class ShadersScreen extends StatefulWidget {
  const ShadersScreen({super.key});

  @override
  State<ShadersScreen> createState() => _ShadersScreenState();
}

class _ShadersScreenState extends State<ShadersScreen> {
  SukoonShaderKind _kind = SukoonShaderKind.auroraSilk;
  double _intensity = 1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return V4Page(children: [
      const V4Header(
        title: 'خلفيات حيّة',
        subtitle: 'أربع خلفيات شيدر أصلية تتنفس بهدوء خلف محتواك',
      ),
      const SizedBox(height: 18),
      ClipPath(
        clipper: const ShapeBorderClipper(
            shape: SukoonPetalBorder(radius: 32, seedRadius: 12)),
        child: SizedBox(
          height: 340,
          child: SukoonShaderBackground(
            kind: _kind,
            intensity: _intensity,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SukoonSeedDot(size: 14),
                  const SizedBox(height: 12),
                  Text(_kind.arabicLabel,
                      style: theme.textTheme.headlineMedium
                          ?.copyWith(color: Colors.white)),
                  const SizedBox(height: 6),
                  Text('سكون يتنفس',
                      style: theme.textTheme.bodyLarge
                          ?.copyWith(color: Colors.white70)),
                ],
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final kind in SukoonShaderKind.values)
            ChoiceChip(
              label: Text(kind.arabicLabel),
              selected: _kind == kind,
              onSelected: (_) => setState(() => _kind = kind),
            ),
        ],
      ),
      const SizedBox(height: 8),
      Row(children: [
        const Text('الشدة'),
        Expanded(
          child: Slider(
            value: _intensity,
            min: 0.2,
            max: 1.6,
            onChanged: (v) => setState(() => _intensity = v),
          ),
        ),
      ]),
      Text(
        'عند انخفاض البطارية أو تفعيل تقليل الحركة تتحول الخلفية '
        'تلقائيًا إلى تدرّج ثابت هادئ.',
        style: theme.textTheme.bodyMedium
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    ]);
  }
}

// ------------------------------------------------------- Gamification etc.
class GamificationScreen extends StatefulWidget {
  const GamificationScreen({super.key});

  @override
  State<GamificationScreen> createState() => _GamificationScreenState();
}

class _GamificationScreenState extends State<GamificationScreen> {
  late List<SukoonHabit> _habits;
  final SukoonSignatureController _signature = SukoonSignatureController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    Set<DateTime> days(List<int> offsets) =>
        offsets.map((o) => now.subtract(Duration(days: o))).toSet();
    _habits = [
      SukoonHabit(
          id: 'read',
          title: 'قراءة ٢٠ دقيقة',
          icon: Icons.menu_book_rounded,
          doneDays: days([0, 1, 2, 3, 5])),
      SukoonHabit(
          id: 'walk',
          title: 'مشي صباحي',
          icon: Icons.directions_walk_rounded,
          doneDays: days([0, 1, 3, 4, 6])),
      SukoonHabit(
          id: 'meditate',
          title: 'لحظات هدوء',
          icon: Icons.spa_rounded,
          doneDays: days([1, 2, 4])),
    ];
  }

  @override
  void dispose() {
    _signature.dispose();
    super.dispose();
  }

  static const _achievements = [
    SukoonAchievement(
        id: 'first',
        title: 'أول بذرة',
        description: 'أكمل أول عادة',
        icon: Icons.eco_rounded,
        unlocked: true),
    SukoonAchievement(
        id: 'week',
        title: 'أسبوع كامل',
        description: '٧ أيام متتالية',
        icon: Icons.local_fire_department_rounded,
        unlocked: true),
    SukoonAchievement(
        id: 'focus',
        title: 'تركيز عميق',
        description: '١٠ جلسات تركيز',
        icon: Icons.center_focus_strong_rounded,
        progress: 0.6),
    SukoonAchievement(
        id: 'master',
        title: 'سيد السكون',
        description: 'المستوى ٢٠',
        icon: Icons.emoji_events_rounded,
        progress: 0.35),
  ];

  @override
  Widget build(BuildContext context) {
    return V4Page(children: [
      const V4Header(
        title: 'نموّك اليومي',
        subtitle: 'مستويات وعادات وتركيز — تحفيز هادئ بلا ضجيج',
      ),
      const SizedBox(height: 18),
      V4Card(
        title: 'تقدمك',
        child: Row(children: [
          const SukoonLevelRing(level: 12, fraction: 0.68, size: 92),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SukoonXpBar(level: 12, xp: 680, xpForNextLevel: 1000),
                const SizedBox(height: 12),
                const SukoonStreakFlame(count: 12),
              ],
            ),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      V4Card(
        title: 'عادات الأسبوع',
        child: SukoonHabitTracker(
          habits: _habits,
          onToggle: (habit, day) => setState(() {
            _habits = [
              for (final h in _habits)
                if (h.id == habit.id) h.toggled(day) else h,
            ];
          }),
        ),
      ),
      const SizedBox(height: 16),
      V4Card(
        title: 'جلسة تركيز',
        child: const SukoonFocusTimer(),
      ),
      const SizedBox(height: 16),
      V4Card(
        title: 'الإنجازات',
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final a in _achievements) SukoonBadgeChip(achievement: a),
          ],
        ),
      ),
      const SizedBox(height: 16),
      V4Card(
        title: 'توقيعك',
        child: SukoonSignaturePad(controller: _signature),
      ),
    ]);
  }
}

// ------------------------------------------------------------- Kits v5 hub
class KitsV5Screen extends StatefulWidget {
  const KitsV5Screen({super.key});

  @override
  State<KitsV5Screen> createState() => _KitsV5ScreenState();
}

class _KitsV5ScreenState extends State<KitsV5Screen> {
  List<SukoonKanbanColumn> _columns = const [
    SukoonKanbanColumn(id: 'todo', title: 'للتنفيذ', cards: [
      SukoonKanbanCard(
          id: 'c1', title: 'تصميم شاشة الدفع', subtitle: 'أولوية عالية'),
      SukoonKanbanCard(id: 'c2', title: 'مراجعة النصوص العربية'),
    ]),
    SukoonKanbanColumn(id: 'doing', title: 'قيد التنفيذ', cards: [
      SukoonKanbanCard(
          id: 'c3', title: 'جزيرة سكون v2', subtitle: 'أنشطة مباشرة'),
    ]),
    SukoonKanbanColumn(id: 'done', title: 'اكتمل', cards: [
      SukoonKanbanCard(id: 'c4', title: 'إطلاق v4'),
    ]),
  ];

  void _move(
      SukoonKanbanCard card, String fromId, String toId, int index) {
    setState(() {
      _columns = [
        for (final col in _columns)
          SukoonKanbanColumn(
            id: col.id,
            title: col.title,
            accent: col.accent,
            cards: [
              for (final c in col.cards)
                if (c.id != card.id) c,
              if (col.id == toId) card,
            ],
          ),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return V4Page(children: [
      const V4Header(
        title: 'حزم v5',
        subtitle: 'لوحات وجداول وصوت ومزامنة — جاهزة لأي تطبيق',
      ),
      const SizedBox(height: 18),
      Wrap(spacing: 10, runSpacing: 10, children: [
        for (final (label, page) in <(String, Widget)>[
          ('نماذج من مخطط', const FormsScreen()),
          ('خلفيات حيّة', const ShadersScreen()),
          ('نموّك اليومي', const GamificationScreen()),
          ('حزم v4', const KitsHubScreen()),
        ])
          ActionChip(
            label: Text(label),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                    extendBody: true,
                    body: SafeArea(bottom: false, child: page)),
              ),
            ),
          ),
      ]),
      const SizedBox(height: 16),
      const SukoonOfflineBanner(
          status: SukoonSyncStatus.offline, queuedCount: 3),
      const SizedBox(height: 16),
      V4Card(
        title: 'لوحة مهام',
        child: SukoonKanbanBoard(
            columns: _columns, onMove: _move, height: 340),
      ),
      const SizedBox(height: 16),
      V4Card(
        title: 'جدول قابل للفرز',
        child: SukoonSortableTable(
          maxHeight: 300,
          columns: const [
            SukoonTableColumn(label: 'المنتج', flex: 2),
            SukoonTableColumn(label: 'المبيعات', numeric: true),
            SukoonTableColumn(label: 'التقييم', numeric: true),
          ],
          rows: const [
            ['قهوة مختصة', '1,240', '4.9'],
            ['شاي أخضر', '860', '4.7'],
            ['تمر فاخر', '2,310', '5.0'],
            ['عسل طبيعي', '640', '4.8'],
          ],
        ),
      ),
      const SizedBox(height: 16),
      V4Card(
        title: 'رسالة صوتية',
        child: SukoonWaveformPlayer(
          duration: const Duration(seconds: 42),
          amplitudes: const [
            0.3, 0.55, 0.8, 0.45, 0.9, 0.65, 0.4, 0.75, 1.0, 0.5,
            0.35, 0.7, 0.85, 0.6, 0.42, 0.78, 0.52, 0.88, 0.66, 0.38,
            0.72, 0.95, 0.58, 0.44, 0.8, 0.62, 0.36, 0.7, 0.5, 0.82,
          ],
        ),
      ),
    ]);
  }
}
