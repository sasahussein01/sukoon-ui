import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {bool islandHost = true}) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: islandHost
        ? SukoonIslandHost(child: Scaffold(body: child))
        : Scaffold(body: child),
  );
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

SukoonNotification _n(
  String id, {
  String category = 'الرسائل',
  DateTime? time,
  bool read = false,
  SukoonNotifyPriority priority = SukoonNotifyPriority.normal,
}) {
  return SukoonNotification(
    id: id,
    title: 'إشعار $id',
    body: 'نص الإشعار $id',
    category: category,
    time: time,
    read: read,
    priority: priority,
  );
}

void main() {
  group('notify center store', () {
    test('add sorts newest first, replaces same id, unread count', () {
      final SukoonNotifyCenter center = SukoonNotifyCenter();
      final DateTime now = DateTime(2026, 12, 24, 12);
      center.add(_n('a', time: now.subtract(const Duration(hours: 2))));
      center.add(_n('b', time: now));
      center.add(
        _n('c', time: now.subtract(const Duration(hours: 1)), read: true),
      );
      expect(center.notifications.map((n) => n.id), <String>['b', 'c', 'a']);
      expect(center.unreadCount, 2);
      center.add(_n('b', time: now, read: true)); // progress-update replace
      expect(center.length, 3);
      expect(center.unreadCount, 1);
    });

    test('markRead / markAllRead / remove / insert undo / clear', () {
      final SukoonNotifyCenter center = SukoonNotifyCenter(<SukoonNotification>[
        _n('a'),
        _n('b', category: 'الطلبات'),
        _n('c', category: 'الطلبات'),
      ]);
      center.markRead('a');
      expect(center.byId('a')!.read, isTrue);
      expect(center.unreadCount, 2);
      center.markAllRead(category: 'الطلبات');
      expect(center.unreadCount, 0);
      center.markUnread('b');
      expect(center.unreadCount, 1);

      final int index = center.indexOf('b');
      final SukoonNotification? removed = center.remove('b');
      expect(removed?.id, 'b');
      expect(center.byId('b'), isNull);
      expect(center.remove('missing'), isNull);
      center.insert(index, removed!);
      expect(center.indexOf('b'), index);

      center.clear(onlyRead: true);
      expect(center.notifications.map((n) => n.id), <String>['b']);
      center.clear();
      expect(center.isEmpty, isTrue);
    });

    test('grouping by category and by day', () {
      final DateTime now = DateTime(2026, 12, 24, 12);
      final SukoonNotifyCenter center = SukoonNotifyCenter(<SukoonNotification>[
        _n('today-msg', time: now),
        _n('today-order', category: 'الطلبات', time: now),
        _n('yesterday', time: now.subtract(const Duration(days: 1))),
        _n(
          'old',
          category: 'النظام',
          time: now.subtract(const Duration(days: 9)),
        ),
      ]);
      final Map<String, List<SukoonNotification>> byCategory = center
          .groupedByCategory();
      expect(
        byCategory.keys,
        containsAll(<String>['الرسائل', 'الطلبات', 'النظام']),
      );
      expect(byCategory['الرسائل']!.length, 2);

      final Map<String, List<SukoonNotification>> byDay = center.groupedByDay(
        now: now,
      );
      expect(byDay['اليوم']!.length, 2);
      expect(byDay['أمس']!.single.id, 'yesterday');
      expect(byDay['أقدم']!.single.id, 'old');
      expect(center.grouped(SukoonNotifyGrouping.none)['']!.length, 4);
    });
  });

  group('quiet hours', () {
    const SukoonQuietHours day = SukoonQuietHours(
      start: TimeOfDay(hour: 9, minute: 0),
      end: TimeOfDay(hour: 17, minute: 0),
    );
    const SukoonQuietHours overnight = SukoonQuietHours(
      start: TimeOfDay(hour: 23, minute: 0),
      end: TimeOfDay(hour: 7, minute: 0),
    );

    test('inside / outside a same-day window', () {
      expect(day.isQuietAt(DateTime(2026, 1, 1, 9)), isTrue);
      expect(day.isQuietAt(DateTime(2026, 1, 1, 12, 30)), isTrue);
      expect(day.isQuietAt(DateTime(2026, 1, 1, 17)), isFalse);
      expect(day.isQuietAt(DateTime(2026, 1, 1, 8, 59)), isFalse);
    });

    test('overnight window wraps midnight', () {
      expect(overnight.isQuietAt(DateTime(2026, 1, 1, 23, 30)), isTrue);
      expect(overnight.isQuietAt(DateTime(2026, 1, 1, 3)), isTrue);
      expect(overnight.isQuietAt(DateTime(2026, 1, 1, 6, 59)), isTrue);
      expect(overnight.isQuietAt(DateTime(2026, 1, 1, 7)), isFalse);
      expect(overnight.isQuietAt(DateTime(2026, 1, 1, 22, 59)), isFalse);
      expect(overnight.isQuietAt(DateTime(2026, 1, 1, 12)), isFalse);
    });

    test('priority breaks through; disabled never quiets', () {
      final DateTime at = DateTime(2026, 1, 1, 2);
      expect(
        overnight.shouldDeliver(at: at, priority: SukoonNotifyPriority.normal),
        isFalse,
      );
      expect(
        overnight.shouldDeliver(at: at, priority: SukoonNotifyPriority.high),
        isFalse,
      );
      expect(
        overnight.shouldDeliver(
          at: at,
          priority: SukoonNotifyPriority.critical,
        ),
        isTrue,
      );
      expect(sukoonNotifyShouldDeliver(at: at, quietHours: null), isTrue);
      const SukoonQuietHours off = SukoonQuietHours(
        start: TimeOfDay(hour: 0, minute: 0),
        end: TimeOfDay(hour: 0, minute: 0),
        enabled: false,
      );
      expect(off.isQuietAt(at), isFalse);
      const SukoonQuietHours allDay = SukoonQuietHours(
        start: TimeOfDay(hour: 0, minute: 0),
        end: TimeOfDay(hour: 0, minute: 0),
      );
      expect(allDay.isQuietAt(DateTime(2026, 1, 1, 12)), isTrue);
    });

    test('arabic relative time', () {
      final DateTime now = DateTime(2026, 12, 24, 12);
      expect(sukoonRelativeTimeArabic(now, now: now), 'الآن');
      expect(
        sukoonRelativeTimeArabic(
          now.subtract(const Duration(minutes: 5)),
          now: now,
        ),
        'قبل ٥ دقائق',
      );
      expect(
        sukoonRelativeTimeArabic(
          now.subtract(const Duration(hours: 2)),
          now: now,
        ),
        'قبل ساعتين',
      );
      expect(
        sukoonRelativeTimeArabic(
          now.subtract(const Duration(days: 1)),
          now: now,
        ),
        'أمس',
      );
    });
  });

  testWidgets('notification center: swipe dismiss removes, undo restores', (
    tester,
  ) async {
    _phone(tester);
    final SukoonNotifyCenter center = SukoonNotifyCenter(<SukoonNotification>[
      _n('keep'),
      _n('swipe-me'),
    ]);
    await tester.pumpWidget(
      _wrap(SukoonNotificationCenter(controller: center)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('إشعار swipe-me'), findsOneWidget);
    expect(find.text('قراءة الكل'), findsOneWidget);

    // RTL: swipe toward the reading end (leftwards) past the 0.35
    // threshold dismisses the row.
    await tester.drag(find.text('إشعار swipe-me'), const Offset(-320, 0));
    await tester.pumpAndSettle();
    expect(center.byId('swipe-me'), isNull);
    expect(find.text('إشعار swipe-me'), findsNothing);
    expect(find.text('تراجع'), findsOneWidget);

    await tester.tap(find.text('تراجع'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(center.byId('swipe-me'), isNotNull);
    expect(find.text('إشعار swipe-me'), findsOneWidget);
  });

  testWidgets('notification center: tap marks read, empty state', (
    tester,
  ) async {
    _phone(tester);
    final SukoonNotifyCenter center = SukoonNotifyCenter(<SukoonNotification>[
      _n('a'),
    ]);
    await tester.pumpWidget(
      _wrap(SukoonNotificationCenter(controller: center)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('إشعار a'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(center.unreadCount, 0);

    center.clear();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('لا إشعارات بعد'), findsOneWidget);
  });

  testWidgets('SukoonNotify: quiet hours store silently; island falls '
      'back to banner without a host', (tester) async {
    _phone(tester);
    final SukoonNotifyCenter center = SukoonNotifyCenter();
    late BuildContext ctx;
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (BuildContext context) {
            ctx = context;
            return const SizedBox.expand();
          },
        ),
        islandHost: false,
      ),
    );
    final SukoonNotifyChannel held = SukoonNotify.show(
      ctx,
      _n('held'),
      center: center,
      quietHours: SukoonQuietHours.night,
      now: DateTime(2026, 1, 1, 2),
    );
    expect(held, SukoonNotifyChannel.silent);
    expect(center.byId('held'), isNotNull);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(SukoonNotifyBanner), findsNothing);

    final SukoonNotifyChannel used = SukoonNotify.show(
      ctx,
      _n('banner-me'),
      channel: SukoonNotifyChannel.island, // no host -> banner fallback
      center: center,
    );
    expect(used, SukoonNotifyChannel.banner);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SukoonNotifyBanner), findsOneWidget);
    expect(find.text('إشعار banner-me'), findsOneWidget);

    // Swipe up dismisses the banner.
    await tester.drag(find.byType(SukoonNotifyBanner), const Offset(0, -140));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SukoonNotifyBanner), findsNothing);
  });

  testWidgets('wizard next/back with validation gate', (tester) async {
    _phone(tester);
    bool valid = false;
    int? finishedAt;
    await tester.pumpWidget(
      _wrap(
        Padding(
          padding: const EdgeInsets.all(20),
          child: SukoonWizard(
            validateStep: (int step) => step != 0 || valid,
            onFinish: () => finishedAt = 1,
            steps: const <SukoonWizardStep>[
              SukoonWizardStep(
                title: 'البيانات',
                content: Text('محتوى الخطوة الأولى'),
              ),
              SukoonWizardStep(
                title: 'التأكيد',
                content: Text('محتوى الخطوة الثانية'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('محتوى الخطوة الأولى'), findsOneWidget);

    await tester.tap(find.text('التالي'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('محتوى الخطوة الأولى'), findsOneWidget);
    expect(find.text('أكمل هذه الخطوة أولًا للمتابعة.'), findsOneWidget);

    valid = true;
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('محتوى الخطوة الثانية'), findsOneWidget);
    expect(find.text('إنهاء'), findsOneWidget);

    await tester.tap(find.text('رجوع'));
    await tester.pumpAndSettle();
    expect(find.text('محتوى الخطوة الأولى'), findsOneWidget);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إنهاء'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(finishedAt, 1);
  });

  testWidgets('emoji rating selects a face', (tester) async {
    _phone(tester);
    int? picked;
    await tester.pumpWidget(
      _wrap(
        Padding(
          padding: const EdgeInsets.all(20),
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonEmojiRating(
                value: picked,
                onChanged: (int v) => setState(() => picked = v),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('ممتاز'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(picked, 5);
    await tester.tap(find.text('مقبول'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(picked, 3);
  });

  testWidgets('smart search filters suggestions and picks one', (tester) async {
    _phone(tester);
    String? selected;
    await tester.pumpWidget(
      _wrap(
        Padding(
          padding: const EdgeInsets.all(20),
          child: SukoonSmartSearch(
            suggestions: const <String>[
              'محفظة سكون',
              'محفظة أخرى',
              'تقارير شهرية',
            ],
            recent: const <String>['تقارير شهرية'],
            onSelected: (String v) => selected = v,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byType(TextField));
    await tester.pump(const Duration(milliseconds: 300));
    // Empty query -> recent searches.
    expect(find.text('عمليات بحث سابقة'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'محفظة');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('اقتراحات'), findsOneWidget);
    expect(find.text('محفظة سكون'), findsOneWidget);
    expect(find.text('محفظة أخرى'), findsOneWidget);
    expect(find.text('تقارير شهرية'), findsNothing);

    await tester.tap(find.text('محفظة سكون'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(selected, 'محفظة سكون');
  });

  test('search suggestion filter is pure and ranked', () {
    expect(
      SukoonSmartSearch.filterSuggestions('محفظة', const <String>[
        'تقارير',
        'محفظة سكون',
        'محفظة',
        'أخرى محفظة',
      ]),
      <String>['محفظة سكون', 'أخرى محفظة'],
    );
    expect(
      SukoonSmartSearch.filterSuggestions('', const <String>['أ']),
      isEmpty,
    );
  });

  testWidgets('pack smoke: states, filter/sort, avatar, check, steps', (
    tester,
  ) async {
    _phone(tester);
    Set<String> selected = <String>{};
    String? sort;
    await tester.pumpWidget(
      _wrap(
        ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            const SukoonStates.offline(),
            StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return SukoonFilterSortBar(
                  filters: const <String>['الكل', 'المفضلة'],
                  selectedFilters: selected,
                  onFiltersChanged: (Set<String> s) =>
                      setState(() => selected = s),
                  sortOptions: const <SukoonSortOption>[
                    SukoonSortOption(id: 'new', label: 'الأحدث'),
                    SukoonSortOption(id: 'name', label: 'الاسم'),
                  ],
                  selectedSortId: sort,
                  onSortChanged: (String id) => setState(() => sort = id),
                );
              },
            ),
            const Row(
              children: <Widget>[
                SukoonPresenceAvatar(name: 'سارة أحمد'),
                SizedBox(width: 16),
                SukoonAnimatedCheck(),
                SizedBox(width: 16),
                SukoonCopyButton(text: 'sukoon'),
              ],
            ),
            const SukoonProgressSteps(
              labels: <String>['أولى', 'ثانية', 'ثالثة'],
              currentIndex: 1,
            ),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('لا يوجد اتصال'), findsOneWidget);
    await tester.tap(find.text('المفضلة'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(selected, <String>{'المفضلة'});
  });

  testWidgets('detent sheet opens at half with title', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (BuildContext context) => Center(
            child: FilledButton(
              onPressed: () => showSukoonDetentSheet<void>(
                context,
                title: 'تفاصيل',
                builder: (BuildContext context, ScrollController scroll) {
                  return ListView(
                    controller: scroll,
                    children: const <Widget>[Text('محتوى الورقة')],
                  );
                },
              ),
              child: const Text('افتح'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('افتح'));
    await tester.pumpAndSettle();
    expect(find.text('تفاصيل'), findsOneWidget);
    expect(find.text('محتوى الورقة'), findsOneWidget);
  });
}
