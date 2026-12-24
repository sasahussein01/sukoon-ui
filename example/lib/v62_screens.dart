import 'package:sukoon_ui/sukoon_ui.dart';

/// Sukoon UI v6.2 demo screens: notification center + feature pack.
/// Reached from the bottom bar (الإشعارات) and the More grid (حزمة v6.2).

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final SukoonNotifyCenter _center = SukoonNotifyCenter();
  bool _quiet = false;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _center.addAll(<SukoonNotification>[
      SukoonNotification(
        id: 'seed-1',
        title: 'تم استلام تحويل',
        body: 'وصلك 1,500 ج.م من سارة',
        icon: Icons.arrow_downward_rounded,
        category: 'المحفظة',
        appName: 'سكون',
        time: now.subtract(const Duration(minutes: 12)),
        priority: SukoonNotifyPriority.high,
        actions: <SukoonNotificationAction>[
          SukoonNotificationAction(label: 'عرض', onPressed: () {}),
        ],
      ),
      SukoonNotification(
        id: 'seed-2',
        title: 'جارٍ تنزيل التحديث',
        body: 'Sukoon UI v6.2 — إصلاح السحب وإشعارات جديدة',
        icon: Icons.download_rounded,
        category: 'النظام',
        time: now.subtract(const Duration(minutes: 40)),
        progress: 0.68,
      ),
      SukoonNotification(
        id: 'seed-3',
        title: 'أكملت هدف اليوم',
        body: 'أحسنت! سلسلة ٧ أيام متتالية',
        icon: Icons.local_fire_department_rounded,
        category: 'النشاط',
        time: now.subtract(const Duration(hours: 3)),
        read: true,
      ),
      SukoonNotification(
        id: 'seed-4',
        title: 'رسالة من فريق سكون',
        body: 'جرّب مركز الإشعارات الجديد واسحب أي إشعار لأرشفته',
        icon: Icons.chat_bubble_outline_rounded,
        category: 'الرسائل',
        time: now.subtract(const Duration(days: 1, hours: 2)),
      ),
    ]);
  }

  @override
  void dispose() {
    _center.dispose();
    super.dispose();
  }

  void _send(SukoonNotifyChannel channel) {
    _seq++;
    final SukoonNotification n = SukoonNotification(
      id: 'live-$_seq',
      title: 'إشعار تجريبي $_seq',
      body: 'وصل عبر ${switch (channel) {
        SukoonNotifyChannel.island => 'الجزيرة',
        SukoonNotifyChannel.banner => 'البانر',
        SukoonNotifyChannel.toast => 'التوست',
        SukoonNotifyChannel.silent => 'الصامت',
      }} — اسحبه في المركز لأرشفته أو حذفه',
      icon: Icons.notifications_active_rounded,
      category: 'تجريبي',
      priority: SukoonNotifyPriority.high,
      actions: <SukoonNotificationAction>[
        SukoonNotificationAction(label: 'تمام', onPressed: () {}),
      ],
    );
    SukoonNotify.show(
      context,
      n,
      channel: channel,
      center: _center,
      quietHours: _quiet
          ? const SukoonQuietHours(
              start: TimeOfDay(hour: 0, minute: 0),
              end: TimeOfDay(hour: 0, minute: 0),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text('الإشعارات', style: theme.textTheme.headlineMedium),
                    const SizedBox(width: 8),
                    const SukoonSeedDot(size: 9),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'مركز موحّد: جزيرة وبانر وتوست، واسحب للأرشفة أو الحذف',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    FilledButton.tonalIcon(
                      onPressed: () => _send(SukoonNotifyChannel.island),
                      icon: const Icon(Icons.waves_rounded, size: 18),
                      label: const Text('جزيرة'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _send(SukoonNotifyChannel.banner),
                      icon: const Icon(Icons.view_agenda_outlined, size: 18),
                      label: const Text('بانر'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _send(SukoonNotifyChannel.toast),
                      icon: const Icon(Icons.chat_bubble_outline_rounded,
                          size: 18),
                      label: const Text('توست'),
                    ),
                    FilterChip(
                      label: const Text('وضع الهدوء'),
                      avatar: const Icon(Icons.bedtime_outlined, size: 18),
                      selected: _quiet,
                      onSelected: (bool v) => setState(() => _quiet = v),
                    ),
                  ],
                ),
                if (_quiet)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'وضع الهدوء مفعّل: الإشعارات تُحفظ بصمت في المركز',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SukoonNotificationCenter(
              controller: _center,
              showHeader: false,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
            ),
          ),
        ],
      ),
    );
  }
}

/// v6.2 feature pack showcase: slide-to-confirm (fixed), states, search,
/// filter/sort, wizard, emoji rating, steps, presence, check, copy, sheet.
class V62PackScreen extends StatefulWidget {
  const V62PackScreen({super.key});

  @override
  State<V62PackScreen> createState() => _V62PackScreenState();
}

class _V62PackScreenState extends State<V62PackScreen> {
  final SukoonSlideToConfirmController _slide =
      SukoonSlideToConfirmController();
  int _rating = 4;
  Set<String> _filters = <String>{'الكل'};
  String? _sort = 'new';

  Widget _title(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 12),
        child: Row(
          children: <Widget>[
            const SukoonSeedDot(size: 7),
            const SizedBox(width: 8),
            Text(text, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SafeArea(
      bottom: false,
      child: SukoonPullToRefresh(
        onRefresh: () async =>
            Future<void>.delayed(const Duration(milliseconds: 900)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
          children: <Widget>[
            Row(
              children: <Widget>[
                Text('حزمة v6.2', style: theme.textTheme.headlineMedium),
                const SizedBox(width: 8),
                const SukoonSeedDot(size: 9),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'سحب حقيقي يتبع إصبعك، وحالات وبحث ومعالج والمزيد',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            _title(context, 'اسحب للتأكيد — جرّبه بإصبعك'),
            SukoonSlideToConfirm(
              controller: _slide,
              label: 'اسحب لتأكيد الشحن',
              confirmedLabel: 'تم الشحن بنجاح',
              onConfirmed: () {
                SukoonNotify.show(
                  context,
                  SukoonNotification(
                    id: 'charge-${DateTime.now().millisecondsSinceEpoch}',
                    title: 'تم شحن المحفظة',
                    body: 'أُضيف 500 ج.م إلى رصيدك',
                    icon: Icons.account_balance_wallet_rounded,
                    category: 'المحفظة',
                    priority: SukoonNotifyPriority.high,
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _slide.reset,
                icon: const Icon(Icons.replay_rounded, size: 18),
                label: const Text('إعادة تعيين السحب'),
              ),
            ),
            _title(context, 'بحث ذكي وتصفية'),
            SukoonSmartSearch(
              hint: 'ابحث في سكون…',
              suggestions: const <String>[
                'المحفظة',
                'الشحن',
                'الإشعارات',
                'الجزيرة',
                'الاستوديو',
                'الثيمات',
                'الودجت',
              ],
              recent: const <String>['المحفظة', 'الثيمات'],
              onSelected: (_) {},
            ),
            const SizedBox(height: 12),
            SukoonFilterSortBar(
              filters: const <String>['الكل', 'مالي', 'اجتماعي', 'نظام'],
              selectedFilters: _filters,
              onFiltersChanged: (Set<String> v) =>
                  setState(() => _filters = v),
              sortOptions: const <SukoonSortOption>[
                SukoonSortOption(id: 'new', label: 'الأحدث'),
                SukoonSortOption(id: 'old', label: 'الأقدم'),
                SukoonSortOption(id: 'name', label: 'الاسم'),
              ],
              selectedSortId: _sort,
              onSortChanged: (String? v) => setState(() => _sort = v),
            ),
            _title(context, 'تقييم وخطوات وحضور'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: <Widget>[
                    SukoonEmojiRating(
                      value: _rating,
                      onChanged: (int v) => setState(() => _rating = v),
                    ),
                    const SizedBox(height: 18),
                    const SukoonProgressSteps(
                      labels: <String>['الحساب', 'الدفع', 'التأكيد'],
                      currentIndex: 1,
                    ),
                    const SizedBox(height: 18),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        SukoonPresenceAvatar(
                            name: 'سارة', presence: SukoonPresence.online),
                        SizedBox(width: 14),
                        SukoonPresenceAvatar(
                            name: 'عمر', presence: SukoonPresence.away),
                        SizedBox(width: 14),
                        SukoonPresenceAvatar(
                            name: 'ليان', presence: SukoonPresence.busy),
                        SizedBox(width: 18),
                        SukoonAnimatedCheck(size: 44),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const SukoonCopyButton(text: 'SUKOON-2026'),
                  ],
                ),
              ),
            ),
            _title(context, 'معالج خطوات'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: SukoonWizard(
                  steps: const <SukoonWizardStep>[
                    SukoonWizardStep(
                      title: 'أهلًا بك',
                      subtitle: 'خطوة أولى هادئة',
                      content: Text('سنجهّز حسابك في ثلاث خطوات قصيرة.'),
                    ),
                    SukoonWizardStep(
                      title: 'اختر هويتك',
                      subtitle: 'ألوان تناسبك',
                      content: Text('يمكنك تغيير الثيم لاحقًا من الاستوديو.'),
                    ),
                    SukoonWizardStep(
                      title: 'كل شيء جاهز',
                      subtitle: 'ابدأ الاستكشاف',
                      content: Text('محفظتك وإشعاراتك وجزيرتك بانتظارك.'),
                    ),
                  ],
                  onFinish: () {},
                ),
              ),
            ),
            _title(context, 'حالات فارغة وخطأ وانقطاع'),
            const SukoonStates.empty(compact: true),
            const SizedBox(height: 12),
            const SukoonStates.offline(compact: true),
            _title(context, 'لوحة سفلية بمستويين'),
            FilledButton.tonalIcon(
              onPressed: () => showSukoonDetentSheet<void>(
                context,
                title: 'تفاصيل هادئة',
                builder: (BuildContext context, ScrollController scroll) =>
                    ListView(
                  controller: scroll,
                  padding: const EdgeInsets.all(20),
                  children: const <Widget>[
                    Text('اسحب اللوحة لأعلى لتوسيعها، ولأسفل لإغلاقها.'),
                    SizedBox(height: 16),
                    SukoonStates.noResults(compact: true),
                  ],
                ),
              ),
              icon: const Icon(Icons.vertical_align_top_rounded),
              label: const Text('افتح اللوحة'),
            ),
          ],
        ),
      ),
    );
  }
}
