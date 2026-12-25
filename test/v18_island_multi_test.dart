import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/icons.dart';
import 'package:sukoon_ui/src/sukoon/v18/sukoon_island_multi_v18.dart';
import 'package:sukoon_ui/src/sukoon/v18/sukoon_widgets_live_v18.dart';

Widget _app(Widget child, {bool reduced = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduced),
  child: Directionality(
    textDirection: TextDirection.rtl,
    child: Center(child: SizedBox(width: 380, child: child)),
  ),
);

SukoonLiveActivity _a(
  String id, {
  SukoonActivityPriority priority = SukoonActivityPriority.normal,
  DateTime? startedAt,
  DateTime? expiresAt,
}) => SukoonLiveActivity(
  id: id,
  kind: SukoonLiveActivityKind.music,
  title: 'نشاط $id',
  priority: priority,
  startedAt: startedAt,
  expiresAt: expiresAt,
);

void main() {
  group('SukoonIslandQueueController ordering', () {
    test('sorts by priority, then start time, then insertion', () {
      final DateTime t0 = DateTime(2026, 12, 25, 18);
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        initial: <SukoonLiveActivity>[
          _a('flight', priority: SukoonActivityPriority.low),
          _a('music', startedAt: t0.add(const Duration(minutes: 5))),
          _a('workout', startedAt: t0),
          _a('delivery', priority: SukoonActivityPriority.high),
          _a('call', priority: SukoonActivityPriority.critical),
        ],
      );
      expect(c.activities.map((SukoonLiveActivity a) => a.id), <String>[
        'call',
        'delivery',
        'workout',
        'music',
        'flight',
      ]);
      expect(c.primary!.id, 'call');
      c.dispose();
    });

    test('maxVisible splits visible and overflow', () {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        maxVisible: 2,
        initial: <SukoonLiveActivity>[_a('a'), _a('b'), _a('c'), _a('d')],
      );
      expect(c.visible.length, 2);
      expect(c.overflow.map((SukoonLiveActivity a) => a.id), <String>[
        'c',
        'd',
      ]);
      c.dispose();
    });

    test('critical add preempts and takes focus, displaced stays', () {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        initial: <SukoonLiveActivity>[
          SukoonLiveActivities.music(title: 'أغنية'),
        ],
      );
      expect(c.primary!.id, 'music');
      final bool visible = c.add(SukoonLiveActivities.call(name: 'سارة'));
      expect(visible, isTrue);
      expect(c.primary!.id, 'call');
      expect(c.contains('music'), isTrue);
      expect(c.lastPreemption!.incomingId, 'call');
      expect(c.lastPreemption!.displacedId, 'music');
      expect(c.lastPreemption!.sequence, 1);
      c.dispose();
    });

    test('low priority add does not preempt', () {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        initial: <SukoonLiveActivity>[
          SukoonLiveActivities.music(title: 'أغنية'),
        ],
      );
      c.add(SukoonLiveActivities.flight(route: 'القاهرة ← دبي'));
      expect(c.primary!.id, 'music');
      expect(c.lastPreemption, isNull);
      c.dispose();
    });

    test('priority raise via update preempts', () {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        initial: <SukoonLiveActivity>[_a('a'), _a('b')],
      );
      c.update(_a('b', priority: SukoonActivityPriority.critical));
      expect(c.primary!.id, 'b');
      expect(c.lastPreemption!.displacedId, 'a');
      c.dispose();
    });

    test('add with same id replaces and records history', () {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        initial: <SukoonLiveActivity>[_a('a')],
      );
      c.add(_a('a'));
      expect(c.length, 1);
      expect(c.history.single.reason, SukoonActivityEndReason.replaced);
      c.dispose();
    });
  });

  group('promotion, focus, pin', () {
    test('removing visible promotes first overflow activity', () {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        maxVisible: 2,
        initial: <SukoonLiveActivity>[_a('a'), _a('b'), _a('c')],
      );
      expect(c.remove('a'), isTrue);
      expect(c.visible.map((SukoonLiveActivity a) => a.id), <String>['b', 'c']);
      expect(c.lastPromotedId, 'c');
      expect(c.history.single.activity.id, 'a');
      expect(c.remove('missing'), isFalse);
      c.dispose();
    });

    test('complete records completed reason', () {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        initial: <SukoonLiveActivity>[_a('a')],
      );
      c.complete('a');
      expect(c.isEmpty, isTrue);
      expect(c.history.single.reason, SukoonActivityEndReason.completed);
      c.dispose();
    });

    test('cycleFocus rotates through visible only', () {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        maxVisible: 2,
        initial: <SukoonLiveActivity>[_a('a'), _a('b'), _a('c')],
      );
      expect(c.primary!.id, 'a');
      expect(c.cycleFocus()!.id, 'b');
      expect(c.cycleFocus()!.id, 'a');
      c.dispose();
    });

    test('promote pins to top regardless of priority', () {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        initial: <SukoonLiveActivity>[
          _a('call', priority: SukoonActivityPriority.critical),
          _a('flight', priority: SukoonActivityPriority.low),
        ],
      );
      c.promote('flight');
      expect(c.activities.first.id, 'flight');
      expect(c.primary!.id, 'flight');
      expect(c.pinnedId, 'flight');
      c.pin(null);
      expect(c.activities.first.id, 'call');
      c.dispose();
    });

    test('focused removal falls back to top', () {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        initial: <SukoonLiveActivity>[_a('a'), _a('b')],
      );
      c.focus('b');
      expect(c.primary!.id, 'b');
      c.remove('b');
      expect(c.primary!.id, 'a');
      c.dispose();
    });
  });

  group('expiry', () {
    test('tick expires, records history, promotes overflow', () {
      DateTime now = DateTime(2026, 12, 25, 18);
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        maxVisible: 1,
        now: () => now,
        initial: <SukoonLiveActivity>[
          _a(
            'timer',
            priority: SukoonActivityPriority.high,
            expiresAt: now.add(const Duration(minutes: 5)),
          ),
          _a('music'),
        ],
      );
      expect(c.primary!.id, 'timer');
      now = now.add(const Duration(minutes: 6));
      final List<SukoonLiveActivity> expired = c.tick();
      expect(expired.map((SukoonLiveActivity a) => a.id), <String>['timer']);
      expect(c.primary!.id, 'music');
      expect(c.lastPromotedId, 'music');
      expect(c.history.single.reason, SukoonActivityEndReason.expired);
      expect(c.tick(), isEmpty);
      c.dispose();
    });

    test('open-ended activities never expire', () {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        initial: <SukoonLiveActivity>[_a('call')],
      );
      expect(c.tick(DateTime(2030)), isEmpty);
      expect(c.length, 1);
      c.dispose();
    });

    test('history is capped at historyLimit, newest first', () {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        historyLimit: 2,
        initial: <SukoonLiveActivity>[_a('a'), _a('b'), _a('c')],
      );
      c.clear();
      expect(c.history.length, 2);
      expect(c.history.first.activity.id, 'c');
      c.dispose();
    });

    test('updateProgress patches in place and notifies', () {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        initial: <SukoonLiveActivity>[
          SukoonLiveActivities.delivery(title: 'طلبك', progress: 0.2),
        ],
      );
      int notifications = 0;
      c.addListener(() => notifications++);
      c.updateProgress('delivery', progress: 0.8, valueText: '٥ د');
      expect(c.byId('delivery')!.progress, 0.8);
      expect(c.byId('delivery')!.valueText, '٥ د');
      expect(notifications, 1);
      c.updateProgress('missing', progress: 1);
      expect(notifications, 1);
      c.dispose();
    });
  });

  group('SukoonIslandMulti widget', () {
    testWidgets('empty queue shows compact pill', (tester) async {
      final SukoonIslandQueueController c = SukoonIslandQueueController();
      await tester.pumpWidget(_app(SukoonIslandMulti(controller: c)));
      expect(
        find.byKey(const ValueKey<String>('island-multi-empty')),
        findsOneWidget,
      );
      c.dispose();
    });

    testWidgets('stacked shows primary plus mini stack, tap opens list', (
      tester,
    ) async {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        initial: <SukoonLiveActivity>[
          SukoonLiveActivities.music(title: 'ليلة هادية', progress: 0.4),
          SukoonLiveActivities.delivery(title: 'طلب العشاء', etaText: '١٢ د'),
          SukoonLiveActivities.flight(route: 'القاهرة ← دبي'),
        ],
      );
      await tester.pumpWidget(_app(SukoonIslandMulti(controller: c)));
      await tester.pumpAndSettle();
      // Delivery (high) is primary, music title not expanded yet.
      expect(find.text('طلب العشاء'), findsOneWidget);
      expect(find.text('ليلة هادية'), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey<String>('island-multi-stacked')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('island-multi-list')),
        findsOneWidget,
      );
      expect(find.text('الأنشطة المباشرة (3)'), findsOneWidget);
      expect(find.text('ليلة هادية'), findsOneWidget);
      expect(find.text('القاهرة ← دبي'), findsOneWidget);

      // Tapping a row focuses it and collapses the panel.
      await tester.tap(find.text('ليلة هادية'));
      await tester.pumpAndSettle();
      expect(c.primary!.id, 'music');
      expect(find.text('ليلة هادية'), findsOneWidget);
      c.dispose();
    });

    testWidgets('split mode shows two activities side by side', (tester) async {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        initial: <SukoonLiveActivity>[
          SukoonLiveActivities.music(title: 'أغنية'),
          SukoonLiveActivities.timer(remainingText: '05:00', progress: 0.5),
          SukoonLiveActivities.flight(route: 'رحلة'),
        ],
      );
      await tester.pumpWidget(
        _app(
          SukoonIslandMulti(controller: c, mode: SukoonIslandMultiMode.split),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('island-multi-split')),
        findsOneWidget,
      );
      expect(find.text('المؤقّت'), findsOneWidget);
      expect(find.text('أغنية'), findsOneWidget);
      expect(find.text('+1'), findsOneWidget);
      c.dispose();
    });

    testWidgets('preemption swaps primary in the UI', (tester) async {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        initial: <SukoonLiveActivity>[
          SukoonLiveActivities.music(title: 'أغنية'),
        ],
      );
      await tester.pumpWidget(_app(SukoonIslandMulti(controller: c)));
      await tester.pumpAndSettle();
      expect(find.text('أغنية'), findsOneWidget);
      c.add(SukoonLiveActivities.call(name: 'سارة'));
      await tester.pumpAndSettle();
      expect(find.text('سارة'), findsOneWidget);
      expect(find.text('مكالمة واردة'), findsOneWidget);
      c.dispose();
    });

    testWidgets('reduced motion renders instantly', (tester) async {
      final SukoonIslandQueueController c = SukoonIslandQueueController(
        initial: <SukoonLiveActivity>[
          SukoonLiveActivities.music(title: 'أغنية'),
        ],
      );
      await tester.pumpWidget(
        _app(SukoonIslandMulti(controller: c), reduced: true),
      );
      expect(find.text('أغنية'), findsOneWidget);
      c.dispose();
    });
  });

  group('home widgets & live cards', () {
    testWidgets('home widget sizes render weather/calendar/music/wallet', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SukoonHomeWidget(
                  data: SukoonHomeWidgets.weather(
                    temperature: '٢٤°',
                    condition: 'مشمس، أقصى ٢٨°',
                  ),
                ),
                SukoonHomeWidget(
                  size: SukoonHomeWidgetSize.medium,
                  data: SukoonHomeWidgets.calendar(
                    dayText: 'الخميس ٢٥',
                    nextEvent: 'اجتماع بعد ساعة',
                    events: const <String>['١٠:٠٠ اجتماع الفريق'],
                  ),
                ),
                SukoonHomeWidget(
                  size: SukoonHomeWidgetSize.large,
                  dark: true,
                  data: SukoonHomeWidgets.wallet(
                    balance: '٤٬٢٥٠ ج',
                    detail: 'هدف الشهر',
                    ringProgress: 0.65,
                    rows: const <String>['راتب +٥٬٠٠٠'],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('٢٤°'), findsOneWidget);
      expect(find.text('الخميس ٢٥'), findsOneWidget);
      expect(find.text('٤٬٢٥٠ ج'), findsOneWidget);
      expect(find.byType(SukoonWalletRing), findsOneWidget);
    });

    testWidgets('lock card shows progress, times and actions', (tester) async {
      int pauses = 0;
      final DateTime start = DateTime(2026, 12, 25, 18);
      await tester.pumpWidget(
        _app(
          SukoonLockLiveActivityCard(
            activity: SukoonLiveActivities.delivery(
              title: 'طلب العشاء',
              progress: 0.6,
              etaText: '١٢ د',
            ).copyWith(startedAt: start),
            now: start.add(const Duration(minutes: 8)),
            actions: <SukoonLiveAction>[
              SukoonLiveAction(
                label: 'إيقاف مؤقت',
                icon: Icons.pause_rounded,
                onPressed: () => pauses++,
              ),
              const SukoonLiveAction(
                label: 'اتصال',
                icon: Icons.call_rounded,
                primary: true,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('طلب العشاء'), findsOneWidget);
      expect(find.text('08:00'), findsOneWidget);
      expect(find.text('60٪'), findsOneWidget);
      await tester.tap(find.text('إيقاف مؤقت'));
      expect(pauses, 1);
    });

    testWidgets('standby shows clock and activity', (tester) async {
      await tester.pumpWidget(
        _app(
          SukoonStandByWidget(
            timeText: '٠٩:٤١',
            dateText: 'الخميس ٢٥ ديسمبر',
            activity: SukoonLiveActivities.timer(
              remainingText: '04:32',
              progress: 0.7,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('٠٩:٤١'), findsOneWidget);
      expect(find.text('04:32'), findsOneWidget);
    });

    testWidgets('gallery and expanded grid render entries', (tester) async {
      SukoonWidgetGalleryEntry? selected;
      SukoonLiveActivity? tapped;
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SukoonWidgetGallery(
                entries: <SukoonWidgetGalleryEntry>[
                  SukoonWidgetGalleryEntry(
                    data: SukoonHomeWidgets.weather(temperature: '٢٤°'),
                  ),
                  SukoonWidgetGalleryEntry(
                    size: SukoonHomeWidgetSize.medium,
                    data: SukoonHomeWidgets.music(
                      track: 'ليلة هادية',
                      artist: 'فنان',
                      progress: 0.3,
                    ),
                  ),
                ],
                onSelect: (SukoonWidgetGalleryEntry e) => selected = e,
              ),
              SukoonIslandExpandedGrid(
                activities: <SukoonLiveActivity>[
                  SukoonLiveActivities.call(name: 'سارة'),
                  SukoonLiveActivities.music(title: 'أغنية', progress: 0.2),
                ],
                onActivityTap: (SukoonLiveActivity a) => tapped = a,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('معرض الأدوات'), findsOneWidget);
      expect(find.text('الطقس • صغيرة'), findsOneWidget);
      expect(find.text('سارة'), findsOneWidget);
      await tester.tap(find.text('سارة'));
      expect(tapped!.id, 'call');
      await tester.tap(find.text('٢٤°'));
      expect(selected!.data.kind, SukoonHomeWidgetKind.weather);
    });

    testWidgets('expanded grid empty state', (tester) async {
      await tester.pumpWidget(
        _app(
          const SukoonIslandExpandedGrid(activities: <SukoonLiveActivity>[]),
        ),
      );
      expect(find.text('لا أنشطة مباشرة الآن'), findsOneWidget);
    });
  });
}
